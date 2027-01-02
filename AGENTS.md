# Agent notes

Rules for any AI coding agent working on this repository, whoever runs it. They are the same standards human contributors follow in [CONTRIBUTING.md](CONTRIBUTING.md). Keep your agent's own config (for example `CLAUDE.md` or `.claude/`) local; git ignores those names.

This repository holds macros for World of Warcraft: Forever, one `.macro` file each under `classes/<class>/`, a Lua 5.1 checker in `tools/`, the data it trusts in `data/`, and the Playbook addon in `addons/Playbook/`.

## Do

- Run `scripts/check.sh` before every commit, and install the hooks once per clone with `scripts/install_hooks.sh`. The hooks and CI run the same gate.
- Follow [RULES.md](RULES.md): one key press, at most one ability on the global cooldown; no `/run` or `/script`.
- Use only names Forever has. Forever is its own game: Classic or Retail spells, talents and racials are often wrong for it. Check spell names against `data/spells/` and racials against `data/racials.txt`, and say where any new name came from.
- Check how old a source is. Compare its date with [docs/forever-changes.md](docs/forever-changes.md), Blizzard's changes by date, and don't use what a later change made wrong. Write the source's date next to it.
- Mark a macro `status: untested` unless the maintainer or a contributor says it worked in game on a named build.
- Rebuild the pages and Playbook's data files (`PlaybookData.lua`, `PlaybookTalentData.lua`, `PlaybookTrainerData.lua` and `PlaybookSteps.lua` in `addons/Playbook/`) with `scripts/macro_checks.sh docs` after changing a macro, a class's `.txt` files or `data/`. Never edit those by hand.
- Addon code follows the Playbook section of [RULES.md](RULES.md). Each addon file shares code through the `ns` table its `.toc` passes in, writes only the globals in `scripts/allowed-globals.txt`, and is tested offline with a faked game API (`addons/Playbook/playbook_test.lua`).
- Write the failing test first when changing `tools/`. Give every function a doc comment (LDoc in Lua, Google Shell Style Guide headers in bash).
- Say what you verified (read, ran or tested) and what you inferred. Say "I don't know" rather than guess.
- Use conventional commits (`feat:`, `fix:`, `docs:`, `refactor:`, `test:`, `chore:`) that explain why. Stage files by name. Open a pull request into `main`.
- Ask the maintainer before anything destructive or public: deleting files, publishing, or changing repository settings.

## Do not

- Copy macros from guide sites, videos or other collections.
- Add character, guild, realm or account names, emails, IP addresses, or a home path, in files or commit messages.
- Read or print `.env` files, keys or credentials.
- Add a third-party library, package or tool without the maintainer's OK.
- Skip a check (`--no-verify`), amend a pushed commit, force-push, `git reset --hard`, or commit straight to `main`.
- Add a second license. This repository is Apache License 2.0.
