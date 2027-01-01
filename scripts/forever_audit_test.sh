#!/usr/bin/env bash
# Offline checks for scripts/forever_audit.sh: it fetches the data file every run, a tooltip only
# when it isn't cached (all of them with --refresh), stops on a bot-check page or a failed fetch,
# and passes on the audit's exit status. A fake curl stands in for the network. Fixtures live in
# .check-tmp/ (git ignores it), removed on exit.
#
# Usage: scripts/forever_audit_test.sh
# No -e: each check reports its own result, and a failed one must not stop the rest.
set -uo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1

readonly ROOT="$PWD/.check-tmp/forever-audit-test"
readonly MARKER='WH.setPageData("wow.talentCalcClassic.classicplus.data",'
failed=0

cleanup() { [[ ! -d "$ROOT" ]] || rm -r "$ROOT"; }
trap cleanup EXIT

#######################################
# Record one result.
# Globals:
#   failed (counts failures)
# Arguments:
#   Check name.
#   0 if it passed, anything else if it failed.
# Outputs:
#   Writes "ok  <name>" or "FAIL  <name>" to stdout.
#######################################
check() {
    if [[ "$2" -eq 0 ]]; then
        printf 'ok  %s\n' "$1"
    else
        printf 'FAIL  %s\n' "$1"
        failed=$((failed + 1))
    fi
}

#######################################
# Make a fresh fixture: a one-class repo, Wowhead's data file and a fake curl that serves them
# and logs every URL it's asked for.
# Globals:
#   ROOT, MARKER
# Outputs:
#   Writes files under $ROOT.
#######################################
fresh() {
    cleanup
    mkdir -p "$ROOT/repo/data" "$ROOT/bin" "$ROOT/cache"
    printf 'mage|Mage|Arcane,Fire,Frost\n' >"$ROOT/repo/data/classes.txt"
    printf '%s%s);\n' "$MARKER" \
        '{"trees":{"41":{"description":"MageFire"}},"talents":{"41":{}},"abilities":{"8":[{"id":300,"level":1}]}}' \
        >"$ROOT/data.js"
    printf '<html>Please verify you are human</html>\n' >"$ROOT/bot.js"
    cat >"$ROOT/bin/curl" <<'EOF'
#!/usr/bin/env bash
# Fake curl: -o FILE and the URL last; FAKE_DATA picks the data file, FAKE_FAIL a spell ID to fail.
out=""
while [[ $# -gt 1 ]]; do
    if [[ "$1" == "-o" ]]; then out="$2"; shift; fi
    shift
done
echo "$1" >>"$FAKE_LOG"
case "$1" in
    */data/talents-classic) cat "$FAKE_DATA" >"$out" ;;
    */tooltip/spell/"${FAKE_FAIL:-none}") exit 22 ;;
    */tooltip/spell/300) printf '{"name":"Fireball"}' >"$out" ;;
    */tooltip/spell/5019) printf '{"name":"Shoot"}' >"$out" ;;
    *) exit 22 ;;
esac
EOF
    chmod +x "$ROOT/bin/curl"
    : >"$ROOT/log"
}

#######################################
# Run the audit script against the fixture.
# Globals:
#   ROOT; sets out (its output) and status (its exit status)
# Arguments:
#   Extra arguments for the script.
#######################################
run_audit() {
    out="$(CURL="$ROOT/bin/curl" SLEEP=0 FAKE_LOG="$ROOT/log" FAKE_DATA="${FAKE_DATA:-$ROOT/data.js}" \
        FAKE_FAIL="${FAKE_FAIL:-}" FOREVER_BASE_URL="https://example.test/forever" \
        scripts/forever_audit.sh --root "$ROOT/repo" --cache "$ROOT/cache" "$@" 2>&1)"
    status=$?
}

#######################################
# How many URLs the fake curl was asked for.
# Globals:
#   ROOT
# Outputs:
#   Writes the count to stdout.
#######################################
fetches() { wc -l <"$ROOT/log" | tr -d ' '; }

fresh
run_audit
if [[ $status -eq 0 && "$out" == *"Fetched the talent data and 2 tooltip(s)"* && "$out" == *"0 problem(s)"*
    && -s "$ROOT/cache/tooltips/300.json" && -s "$ROOT/cache/tooltips/5019.json" && $(fetches) -eq 3 ]]; then
    rc=0
else rc=1; fi
check "a first run fetches the data file and every tooltip, then audits" "$rc"

: >"$ROOT/log"
run_audit
if [[ $status -eq 0 && "$out" == *"and 0 tooltip(s)"* && $(fetches) -eq 1 ]]; then rc=0; else rc=1; fi
check "a second run fetches only the data file" "$rc"

: >"$ROOT/log"
run_audit --refresh
if [[ $status -eq 0 && "$out" == *"and 2 tooltip(s)"* && $(fetches) -eq 3 ]]; then rc=0; else rc=1; fi
check "--refresh fetches every tooltip again" "$rc"

mkdir -p "$ROOT/repo/data/talents"
printf 'talent|fire|0|0|1|1|i|Not In Forever|\n' >"$ROOT/repo/data/talents/mage.txt"
run_audit
if [[ $status -eq 1 && "$out" == *"PROBLEM mage: talent Not In Forever is not in Forever's mage trees"* ]]; then
    rc=0
else rc=1; fi
check "a problem in the repo exits 1" "$rc"

fresh
FAKE_DATA="$ROOT/bot.js" run_audit
if [[ $status -eq 2 && "$out" == *"no talent data in it"* ]]; then rc=0; else rc=1; fi
check "a bot-check page instead of the data file stops it" "$rc"

fresh
FAKE_FAIL=300 run_audit
if [[ $status -eq 2 && "$out" == *"couldn't fetch the tooltip for spell 300"* && "$out" == *"1 tooltip(s) failed"*
    && ! -e "$ROOT/cache/tooltips/300.json" && ! -e "$ROOT/cache/tooltips/300.json.part" ]]; then
    rc=0
else rc=1; fi
check "a failed tooltip fetch stops it and leaves no half file" "$rc"

fresh
FAKE_DATA="$ROOT/missing.js" run_audit
if [[ $status -eq 2 && "$out" == *"couldn't fetch https://example.test/forever/data/talents-classic"* ]]; then
    rc=0
else rc=1; fi
check "a failed data file fetch stops it" "$rc"

run_audit --nope
if [[ $status -eq 2 && "$out" == *"usage:"* ]]; then rc=0; else rc=1; fi
check "an unknown option prints the usage" "$rc"

if [[ $failed -gt 0 ]]; then
    printf '%d forever audit test(s) failed.\n' "$failed" >&2
    exit 1
fi
echo "all passed"
