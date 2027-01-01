#!/usr/bin/env bash
# Recheck the repo's class data against Wowhead's Forever data, by hand, after a Forever patch.
#
# Fetches Wowhead's Forever talent data file (live talent trees and each class's spell list by
# level) and the spell tooltips it needs into a cache folder outside the repo, then runs
# tools/forever_audit.lua, which prints PROBLEM and NOTE lines (see that file for the checks).
# The data file is fetched on every run; a tooltip only when it isn't cached yet, unless
# --refresh. Needs the network, so it isn't part of scripts/check.sh (its tests are).
#
# Usage: scripts/forever_audit.sh [--cache DIR] [--refresh] [--root DIR]
#   --cache DIR  where fetched files go (default $FOREVER_AUDIT_CACHE, else
#                $HOME/tmp/claude/wow-forever-macros/forever-data)
#   --refresh    fetch every tooltip again (names can change in a patch)
#   --root DIR   the repo to check (default: this script's repo)
# Environment: LUA (default lua5.1), CURL (default curl), SLEEP between fetches in seconds
# (default 0.5), FOREVER_BASE_URL (default https://nether.wowhead.com/forever).
# Exit status: 0 no problems, 1 problems found, 2 bad use or a failed fetch.
set -euo pipefail

SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPTS
readonly TOOL="${SCRIPTS%/*}/tools/forever_audit.lua"
readonly USER_AGENT="Mozilla/5.0 (X11; Linux x86_64; rv:133.0) Gecko/20100101 Firefox/133.0"
readonly MARKER='WH.setPageData("wow.talentCalcClassic.classicplus.data",'
LUA="${LUA:-lua5.1}"
CURL="${CURL:-curl}"
SLEEP="${SLEEP:-0.5}"
BASE_URL="${FOREVER_BASE_URL:-https://nether.wowhead.com/forever}"
cache="${FOREVER_AUDIT_CACHE:-$HOME/tmp/claude/wow-forever-macros/forever-data}"
root="${SCRIPTS%/*}"
refresh=0

#######################################
# Print usage to stderr and exit 2.
# Outputs:
#   Writes the usage line to stderr.
#######################################
usage() {
    echo "usage: scripts/forever_audit.sh [--cache DIR] [--refresh] [--root DIR]" >&2
    exit 2
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --cache) [[ $# -ge 2 ]] || usage; cache="$2"; shift 2 ;;
        --root) [[ $# -ge 2 ]] || usage; root="$2"; shift 2 ;;
        --refresh) refresh=1; shift ;;
        *) usage ;;
    esac
done

#######################################
# Fetch one URL into a file, through a temporary file so a failed fetch leaves no half file.
# Arguments:
#   The URL.
#   The file to write.
# Returns:
#   0 when the fetch worked and gave a non-empty file, 1 otherwise.
#######################################
fetch() {
    local tmp="$2.part"
    if "$CURL" -sS --fail -A "$USER_AGENT" -o "$tmp" "$1" && [[ -s "$tmp" ]]; then
        mv "$tmp" "$2"
        return 0
    fi
    [[ ! -e "$tmp" ]] || rm "$tmp"
    return 1
}

mkdir -p "$cache/tooltips"
data="$cache/talents-classic.js"
if ! fetch "$BASE_URL/data/talents-classic" "$data"; then
    echo "couldn't fetch $BASE_URL/data/talents-classic" >&2
    exit 2
fi
if ! grep -qF "$MARKER" "$data"; then
    echo "$data: no talent data in it (a bot-check page, or Wowhead changed the file)" >&2
    exit 2
fi

fetched=0
failed=0
while IFS= read -r id; do
    tip="$cache/tooltips/$id.json"
    if [[ $refresh -eq 1 || ! -s "$tip" ]]; then
        if fetch "$BASE_URL/tooltip/spell/$id" "$tip"; then
            fetched=$((fetched + 1))
        else
            echo "couldn't fetch the tooltip for spell $id" >&2
            failed=$((failed + 1))
        fi
        sleep "$SLEEP"
    fi
done < <("$LUA" "$TOOL" ids "$data")
echo "Fetched the talent data and $fetched tooltip(s) into $cache."
if [[ $failed -gt 0 ]]; then
    echo "$failed tooltip(s) failed; run it again to retry them." >&2
    exit 2
fi

"$LUA" "$TOOL" audit "$root" "$data" "$cache/tooltips"
