#!/usr/bin/env bash
# The Lua tool's checks and the macro checks, one step per command:
#
#   syntax    every tools/*.lua compiles under luac5.1
#   globals   tools/*.lua write no globals (everything is local)
#   tests     every tools/*_test.lua passes under lua5.1
#   coverage  those tests run at least COVERAGE_MIN percent (default 90) of each tool file
#   macros    every classes/*/*.macro passes tools/macros.lua, and the pages and
#             Playbook's data files (PlaybookData, PlaybookTalentData, PlaybookTrainerData and
#             PlaybookSteps.lua in addons/Playbook/) match them
#   docs      rewrite classes/*/README.md, races/*.md and those data files from the macros and data/
#
# Usage: scripts/macro_checks.sh [--root DIR] <syntax|globals|tests|coverage|macros|docs>
# Environment: LUA (default lua5.1), LUAC (default luac5.1), COVERAGE_MIN (default 90)
set -euo pipefail

SCRIPTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$SCRIPTS")"
LUA="${LUA:-lua5.1}"
LUAC="${LUAC:-luac5.1}"

if [[ "${1:-}" == "--root" ]]; then
    ROOT="$(cd "$2" && pwd)"
    shift 2
fi
cd "$ROOT"

#######################################
# List the tool files (not their tests), one per line, sorted.
# Outputs:
#   Writes paths relative to ROOT to stdout.
#######################################
tool_files() {
    find tools -maxdepth 1 -name '*.lua' ! -name '*_test.lua' | sort
}

#######################################
# List every macro file, sorted, relative to ROOT.
# Outputs:
#   Writes paths to stdout.
#######################################
macro_files() {
    find classes -mindepth 2 -maxdepth 2 -name '*.macro' 2>/dev/null | sort
}

#######################################
# Run tools/macros.lua with every macro file.
# Arguments:
#   check or docs.
# Returns:
#   The tool's exit status.
#######################################
run_macros() {
    local -a files=()
    mapfile -t files < <(macro_files)
    "$LUA" tools/macros.lua "$1" . "${files[@]}"
}

case "${1:-}" in
    syntax)
        while IFS= read -r file; do
            "$LUAC" -p -o /dev/null "$file"
        done < <(find tools -maxdepth 1 -name '*.lua' | sort)
        ;;
    globals)
        bad=0
        while IFS= read -r file; do
            if "$LUAC" -p -l -o /dev/null "$file" | grep -q 'SETGLOBAL'; then
                echo "$file: writes a global; make it local" >&2
                bad=1
            fi
        done < <(tool_files)
        [[ $bad -eq 0 ]]
        ;;
    tests)
        for test in tools/*_test.lua; do
            if ! out="$("$LUA" "$test" 2>&1)"; then
                printf '%s\n' "$out" | grep -E '^FAIL|rror' || printf '%s\n' "$out"
                echo "$test: failed" >&2
                exit 1
            fi
            echo "$test: $(tail -n 1 <<<"$out")"
        done
        ;;
    coverage)
        mkdir -p .check-tmp
        hits="$(mktemp .check-tmp/coverage.XXXXXX)"
        trap 'rm -f "$hits"' EXIT
        for test in tools/*_test.lua; do
            "$LUA" "$SCRIPTS/lua_coverage.lua" run "$hits" "$test" >/dev/null
        done
        mapfile -t files < <(tool_files)
        LUAC="$LUAC" "$LUA" "$SCRIPTS/lua_coverage.lua" report "${COVERAGE_MIN:-90}" "$hits" "${files[@]}"
        ;;
    macros) run_macros check ;;
    docs)
        while IFS= read -r class; do
            mkdir -p "classes/$class"
        done < <(grep -v -E '^[[:space:]]*(#|$)' data/classes.txt | cut -d'|' -f1)
        mkdir -p races addons/Playbook classes/any
        run_macros docs
        ;;
    *)
        echo "usage: scripts/macro_checks.sh [--root DIR] <syntax|globals|tests|coverage|macros|docs>" >&2
        exit 2
        ;;
esac
