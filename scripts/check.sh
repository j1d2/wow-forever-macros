#!/usr/bin/env bash
# Every gate, in order. The git hooks and CI run exactly this; run it yourself before pushing.
#
#   1. tools      lua5.1, luac5.1, shellcheck, zip and unzip are installed
#   2. hygiene    whitespace, final newline, line endings, conflict markers, file size
#   3. privacy    no personal or machine details, no secrets (scripts/privacy_scan.sh)
#   4. links      every link between the repo's pages reaches a real file and heading
#   5. shellcheck every script and hook (following sourced files, -x)
#   6. self-tests the check scripts' own tests
#   7. tool       the Lua tool compiles and writes no globals (scripts/macro_checks.sh)
#   8. tests      tools/*_test.lua under lua5.1
#   9. coverage   those tests run at least 90% of the lines in each tool file
#  10. macros     every macro passes the checker, and the pages and Playbook's data file match them
#  11. addons     each addon under addons/ parses, stays under Lua's limits, writes only allowed
#                 globals, lists its files in its .toc, follows RULES.md's policy, and has a
#                 version with CHANGELOG notes (scripts/addon_checks.sh)
#  12. addon tests and coverage: addons/*/*_test.lua pass and run at least 90% of each file
#
# Usage: scripts/check.sh
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

#######################################
# Print a step heading.
# Arguments:
#   The step's name, as one or more words.
# Outputs:
#   Writes a blank line and "==> name" to stdout.
#######################################
step() { printf '\n==> %s\n' "$*"; }

step "tools"
missing=0
for tool in "${LUA:-lua5.1}" "${LUAC:-luac5.1}" shellcheck zip unzip; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "missing tool: $tool (install it with the system package manager)" >&2
        missing=1
    fi
done
[[ $missing -eq 0 ]] || exit 1
echo "lua5.1, luac5.1, shellcheck, zip and unzip found."

step "hygiene"
scripts/hygiene_check.sh

step "privacy and secret scan"
scripts/privacy_scan.sh

step "links between pages"
scripts/link_check.sh

step "shellcheck"
shellcheck --severity=style -x scripts/*.sh .githooks/*
echo "shellcheck passed."

step "check-script self-tests"
# On success print the last line; on failure print every FAIL line, so CI and the hooks name
# the broken checks instead of only the count.
for test in scripts/*_test.sh; do
    printf '%s: ' "$test"
    if out="$("$test" 2>&1)"; then
        tail -n 1 <<<"$out"
    else
        echo "failed"
        grep -E '^FAIL' <<<"$out" || printf '%s\n' "$out"
        exit 1
    fi
done

step "tool: syntax and globals"
for check in syntax globals; do
    scripts/macro_checks.sh "$check"
    printf '%s passed.\n' "$check"
done

step "tool tests (lua5.1)"
scripts/macro_checks.sh tests

step "line coverage (at least ${COVERAGE_MIN:-90}% of each tool file)"
scripts/macro_checks.sh coverage

step "macros and pages"
scripts/macro_checks.sh macros

step "addons: syntax, limits, globals, toc, policy, version"
for check in syntax limits globals toc policy version; do
    scripts/addon_checks.sh "$check"
    printf '%s passed.\n' "$check"
done

step "addon tests and line coverage (lua5.1, at least ${COVERAGE_MIN:-90}% of each addon file)"
scripts/addon_checks.sh tests
scripts/addon_checks.sh coverage

printf '\nAll checks passed.\n'
