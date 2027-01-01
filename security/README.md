# Security and privacy checks

How this repo stays safe to share. The policy for reporting a problem is in [SECURITY.md](../SECURITY.md).

## Automatic scans (every commit, push and PR)

`scripts/check.sh` runs these. The git hooks and CI run the same script.

| Check | Script | What it stops |
| --- | --- | --- |
| Privacy | `scripts/privacy_scan.sh` | Home, mount and Wine paths, WoW account folders, email addresses, private IP addresses, plus any name in your local denylist |
| Secrets | `scripts/privacy_scan.sh` | Private keys, AWS keys, GitHub, Slack and API tokens, hard-coded passwords |
| Commit messages | `.githooks/commit-msg` | The same privacy and secret rules, run on the message text |
| Macros | `scripts/macro_checks.sh macros` | `/run` and `/script`, unknown commands, and macros over the game's limit (see [RULES.md](../RULES.md)) |
| Globals | `scripts/macro_checks.sh globals` | Global variables in the Lua tool |
| File hygiene | `scripts/hygiene_check.sh` | Big files (over 500 KB), conflict markers, mixed line endings |

The scans print only the file, line and rule, never the matched text, so CI logs don't leak anything either.

**Your own names:** copy `privacy-denylist.example` to `privacy-denylist.local` (git ignores it) and list your account, character and realm names. The local checks then block them too.

**Git history:** `scripts/privacy_scan.sh --history` reports matches in old commits. It never fails, because this repo never rewrites history.

## Supply chain

- No third-party packages. The checks are plain bash plus our own Lua 5.1 tool.
- CI installs only Ubuntu's own `lua5.1`, `shellcheck`, `zip` and `unzip` packages, on a GitHub-hosted runner.
- Only GitHub's own actions are used (`actions/checkout`, and `actions/attest-build-provenance` for releases), pinned to a full commit SHA. Dependabot proposes updates after a 14-day cooldown.
