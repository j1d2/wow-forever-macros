#!/usr/bin/env bash
# Offline checks for scripts/macro_checks.sh on a copy of the repo's tool and data, with
# made-up macros. Fixtures live in .check-tmp/macro-checks-test/ (git ignores .check-tmp),
# removed on exit.
#
# Usage: scripts/macro_checks_test.sh
# No -e: each check reports its own result, and a failed one must not stop the rest.
set -uo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1

readonly REPO="$PWD"
readonly ROOT="$PWD/.check-tmp/macro-checks-test"
failed=0

#######################################
# Remove this test's fixture folder, if it exists. Runs on exit.
# Globals:
#   ROOT
#######################################
cleanup() { [[ ! -d "$ROOT" ]] || rm -r "$ROOT"; }
trap cleanup EXIT

#######################################
# Record one result.
# Globals:
#   failed (incremented on a failure)
# Arguments:
#   The check's name.
#   Its status: 0 = passed, anything else = failed.
# Outputs:
#   Writes "ok  name" or "FAIL  name" to stdout.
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
# Make a fresh fixture: the real scripts, tool and data (Charge is a real warrior spell), no pages.
# Globals:
#   ROOT (the fixture folder; replaced), REPO
#######################################
fresh() {
    cleanup
    mkdir -p "$ROOT"
    cp -r "$REPO/scripts" "$REPO/tools" "$REPO/data" "$ROOT/"
}

#######################################
# Write a macro file into the fixture.
# Globals:
#   ROOT
# Arguments:
#   The file's path under classes/, such as warrior/charge.macro; its folder is the class.
#   The macro's body (one line).
#######################################
macro() {
    mkdir -p "$ROOT/classes/${1%/*}"
    local base="${1##*/}"
    local extra="icon: INV_Drink_07"
    [[ "${1%%/*}" != any ]] || extra+=$'\ncategory: party'
    printf 'name: Test %s\nbutton: %s\nclass: %s\nraces: any\nlevel: 4\ntree: any\n%s\nuse: leveling\nstatus: untested\nabout: A test.\n---\n%s\n' \
        "$base" "${base%.macro}" "${1%%/*}" "$extra" "$2" >"$ROOT/classes/$1"
}

#######################################
# Run macro_checks.sh on the fixture.
# Globals:
#   ROOT
# Arguments:
#   The command and its arguments.
# Returns:
#   The script's exit status; its output goes nowhere.
#######################################
run() { "$ROOT/scripts/macro_checks.sh" --root "$ROOT" "$@" >/dev/null 2>&1; }

fresh
macro warrior/charge.macro '/cast Charge'
run docs
check "docs writes every class and race page" "$([[ -f "$ROOT/classes/mage/README.md" && -f "$ROOT/races/orc.md" ]] && echo 0 || echo 1)"
grep -q '### Test charge.macro' "$ROOT/classes/warrior/README.md"
check "docs puts the macro on its class page" $?
grep -q '"Charge", 4, "trainer"' "$ROOT/addons/Playbook/PlaybookData.lua"
check "docs writes Playbook's data file" $?
run macros
check "macros passes once the pages are written" $?

macro any/drinking.macro '/p Drinking, back in 20 seconds'
macro any/mark.macro '/tm [@mouseover,exists] !8'
macro any/flare.macro '/wm [@cursor] 1'
macro any/pull.macro '/countdown 10'
macro any/ping.macro '/ping [@target,exists] 1'
run docs && run macros && grep -q '### Test drinking.macro' "$ROOT/classes/any/README.md"
check "group macros pass with the real data, on the group page" $?

macro warrior/charge.macro '/cast [nocombat] Charge'
! run macros
check "macros fails when a page is out of date" $?

fresh
macro warrior/bad.macro '/run print(1)'
! run docs && [[ ! -f "$ROOT/classes/warrior/README.md" ]]
check "docs refuses to write pages for a bad macro" $?
! run macros
check "macros fails on /run" $?

fresh
cp -r "$REPO/classes" "$ROOT/" # macro_press_test.lua presses the real macros
run syntax
check "syntax passes on the real tool" $?
run globals
check "globals passes on the real tool" $?
run tests
check "tests pass on the real tool" $?
run coverage
check "coverage passes on the real tool" $?

printf 'oops = 1\n' >"$ROOT/tools/leak.lua"
! run globals
check "globals catches a global write" $?
printf 'local = \n' >"$ROOT/tools/broken.lua"
! run syntax
check "syntax catches a file that doesn't compile" $?

"$ROOT/scripts/macro_checks.sh" --root "$ROOT" nonsense >/dev/null 2>&1
[[ $? -eq 2 ]]
check "an unknown command is a usage error" $?

if [[ $failed -gt 0 ]]; then
    echo "$failed failed"
    exit 1
fi
echo "all passed"
