# Releasing Playbook

For the maintainer. Each release is a tag such as `Playbook-v0.6.0` on `main`.

1. In a pull request, set `## Version:` in `addons/Playbook/Playbook.toc`, and move the changelog's Unreleased notes under `## [X.Y.Z] - date`. Write them for players: CurseForge shows them.
2. Merge it, then tag that commit: `git tag Playbook-vX.Y.Z <commit>` and `git push origin Playbook-vX.Y.Z`.
3. `.github/workflows/release.yml` runs the full gate, builds the zip, signs where it came from, and publishes the GitHub release. Then it uploads the same zip to CurseForge, for WoW Forever only.

A published release can't be changed. A mistake gets a new PATCH version.

- **Try the build without publishing:** `scripts/package_addon.sh Playbook-vX.Y.Z dist`
- **Check a downloaded zip:** `gh attestation verify Playbook-X.Y.Z.zip --repo j1d2/wow-forever-macros`

## CurseForge

- The project's number is `## X-Curse-Project-ID` in the `.toc`. A site with no ID line there (Wago, for now) is skipped.
- The upload needs a [CurseForge API token](https://authors.curseforge.com/#/settings/api-tokens) in the repo's `stores` environment, which only release tags can use. Paste it when asked, so it stays out of your shell history:

  ```bash
  gh secret set CURSEFORGE_API_TOKEN --env stores --repo j1d2/wow-forever-macros
  ```

- The repo variable `CURSEFORGE_MANUAL_RELEASE` decides whether a file waits for you to release it on CurseForge (`true`, the default) or goes live once approved (`false`).
