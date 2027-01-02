# Contributing

Thanks for helping. Every macro here is written for World of Warcraft: Forever, checked by the gate, and marked when it has been tried in game.

## Before you start

- Read [RULES.md](RULES.md). A macro that breaks it won't be merged.
- **Original macros only.** Write your own. Don't paste macros from guide sites, videos or other collections: we can't check where they came from or license them. Reading them to learn is fine.
- **Forever, not Classic or Retail.** Forever changed spells, talents and racials. Check names in your own spellbook.
- Be kind: [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) covers issues and pull requests.
- Using an AI coding agent? Point it at [AGENTS.md](AGENTS.md). Keep its own config (`CLAUDE.md`, `.claude/` and the like) local; git ignores those names.

## Setup

You need `bash`, `git`, `lua5.1`, `luac5.1` and `shellcheck` (Linux, macOS, or WSL 2 on Windows). Then:

```bash
scripts/install_hooks.sh   # once per clone: pre-commit, commit-msg and pre-push hooks
scripts/check.sh           # the full gate: what the hooks and CI run
lua5.1 addons/Playbook/playbook_test.lua   # one addon test file
scripts/addon_checks.sh policy             # one addon check: syntax|limits|globals|toc|policy|version|tests|coverage
```

## Add a macro

1. Make `classes/<class>/<name>.macro`, where `<name>` uses lowercase letters, digits and hyphens. Macros every class can use (pings, markers, pull timers, "Drinking") go in `classes/any/` with `class: any` and a `category:`.
2. Write the header, a line with only `---`, then the macro exactly as it goes into the game:

   ```text
   name: Stance swap
   button: Stance Swap
   class: warrior
   races: any
   level: 10
   tree: any
   use: leveling, dungeons
   status: untested
   about: Battle Stance to Defensive Stance and back.
   ---
   #showtooltip
   /cast [stance:1] Defensive Stance; Battle Stance
   ```

   A macro that gets better as you level keeps one file: after its text, a line `--- level N` starts the version it upgrades to at level N, and more can follow, each at a higher level. Each version is checked against its own level. Playbook offers the highest version whose spells the character knows, as an Update that rewrites the macro in place, so it stays on the same key.

   ```text
   ---
   #showtooltip Thunder Clap
   /cast Thunder Clap
   --- level 14
   #showtooltip
   /castsequence reset=combat Thunder Clap, Demoralizing Shout
   ```

   | Key | What it holds |
   | --- | --- |
   | `name` | A short title, unique within the class (40 characters at most). |
   | `button` | The macro's name in game, 16 characters at most (the game's macro window keeps 16), unique among the class's macros and the every-class ones. |
   | `class` | The class folder it's in, such as `warrior`, or `any` for a macro every class can use. |
   | `category` | Only for `class: any`, and then required: `party` (Party & raid), `professions` or `general` (`data/categories.txt`). Playbook shows each as a line in its left menu. |
   | `races` | `any`, or the races it's for, such as `orc, tauren` (a macro that uses a racial must name its race). |
   | `level` | The lowest character level it works at. |
   | `tree` | `any`, or the talent trees it's for, such as `arms` or `arms, fury` (slugs from `data/classes.txt`). Every-class macros use `any`. |
   | `icon` | Needed when the macro casts no spell (so `#showtooltip` has nothing to show): an icon name from `data/icons.txt`, such as `INV_Misc_Bone_HumanSkull_01`. |
   | `use` | `leveling`, `dungeons`, `raids`, `pvp` or `any` (several with commas). |
   | `status` | `untested`, or `verified <build>` once you used it in game, such as `verified 1.60.1.71542`. `/dump GetBuildInfo()` in chat shows the version and the build number; join them with a dot. It shows on the class page only: Playbook and its changelog never carry notes about testing, and the check fails if they do. |
   | `about` | One short sentence on what it does (140 characters at most). |

3. Every spell it names must be in `data/spells/<class>.txt` (or be an active racial of every race it lists, from `data/racials.txt`), and `level` must be at least each spell's learn level. Add a missing spell with its exact spellbook name and where you found it.
4. Run `scripts/macro_checks.sh docs` to rebuild the class and race pages, then `scripts/check.sh`.

**What the gate checks:** 255 characters at most (the game's limit), `#showtooltip`/`#show` only on the first line, known slash commands (`data/commands.txt`), conditions and units (`data/conditionals.txt`, `data/units.txt`) with or without a value as each needs, matching brackets, `/castsequence` resets, the values of `/ping` (1-6), `/tm` (0-8, with `!` or `~`), `/wm` (1-8), `/cwm` (1-8 or `all`) and `/countdown` (1-3600 seconds, no conditions), one chat line with no conditions, spell names, the header, and that the pages are current. A spell that stays dark until something happens (Victory Rush, Revenge, Overpower, Execute, Mongoose Bite, or Judgement without a seal...) may only be on the last cast line: while it's dark, it stops the lines under it.

**What it can't check:** whether the macro works in a fight. That's what `status: verified <build>` says, and a verified macro may only use names marked `checked` in `data/`.

## Add or change a key plan

A key plan says which ability goes on which key, for a class: `classes/<class>/keys.txt`. The class page's Key plan table and Playbook's Key Plans screen are made from it. Rows, one per line (`#` starts a comment):

| Row | Fields | What it says |
| --- | --- | --- |
| `plan` | slug, label | A plan, such as `ten` and `13 keys, no modifiers`. |
| `ease` | plan, keys | Its keys, easiest to press first (the first three are drawn green, the next three blue, the rest gold). |
| `move` | plan, keys | Keys it leaves for moving, such as `W,A,S,D`. |
| `bar` | plan, keys | Keys on the main action bar, which changes with the stance. |
| `role` | slug, label, switch | What the player is doing, and how the main bar switches to it: `stance:N` (that stance's own bar), `page:N` (the bar's page arrows) or `none`. |
| `key` | plan, role, key, kind, name, races, how | What goes on a key: role is a role slug or `all`; kind is `macro` (name = a `.macro` file in the folder) or `spell` (a name from `data/spells` or a racial); races is `any` or a list; how is one sentence for a spell (a macro uses its `about:`). |
| `key` | plan, role, key, kind, name, races, how, builds | The same for some talent builds only (slugs from `talents.txt`, comma-separated): it replaces the usual row on that key, in the roles and races they share. |

Keys are the left side of a keyboard: F1 to F5, the number row to 6, Q W E R T, A S D F G, Z X C V B. The gate fails a key row on a movement key, a role-only row off the main bar (other bars don't change with the stance), two abilities on one key, or one ability on two keys in the same role. It checks each talent build's keys (its own rows plus the usual rows they leave) the same way, and fails a talent's spell on a key for a build that doesn't take that talent: give that build its own row for the key. Playbook's Key Plans screen shows the keys of the build picked on the Talents screen, and keeps a player's changes for each build with keys of its own apart. A build that gets keys of its own later starts from the changes the player made before, and its Reset leaves them out.

## Add or change a talent plan

A talent plan is the order to spend a class's talent points in: `classes/<class>/talents.txt`. The class page's Talent plan table and Playbook's Talents screen are made from it. Rows, one per line (`#` starts a comment):

| Row | Fields | What it says |
| --- | --- | --- |
| `build` | slug, label | A build, such as `protection` and `Protection, for leveling`. |
| `step` | build, talent, rank, why | Raise a talent to that rank, in the order the points are spent. Why is one short sentence in your own words. |

The gate checks every point against the class's trees in `data/talents/<class>.txt`: the talent exists, its row is open (5 points in its tree per row above it), the talent it needs comes first, no rank goes past the talent's ranks, and a build spends 51 points at most.

## Add or change a trainer list

A trainer list says what to buy from a class's trainer: `classes/<class>/trainer.txt`. The class page's Trainer table and Playbook's Trainer screen are made from it. One row per spell (`#` starts a comment):

| Row | Fields | What it says |
| --- | --- | --- |
| `spell` | name, `train` or `skip`, why | Buy every rank, or leave the spell. Why is one short sentence in your own words. |
| `spell` | name, `train` or `skip`, why, builds | The same for some talent builds only (slugs from `talents.txt`, comma-separated), in place of the spell's usual row. |

The gate checks it against `data/trainer/<class>.txt`: every spell the trainer teaches has a row, every row is a spell it teaches, rank 1 comes at the level `data/spells/<class>.txt` gives, and a spell on a key in `keys.txt` or in one of the class's macros is `train` (for a key row of some builds, in those builds; a macro on a key counts only for the builds that have it there, not for a build whose own row replaced it). Rank 1 of a spell you start with, or get from a class quest or a book, shows as that, whatever the verdict. A spell's ranks may share a level, never go down one, and a spell with extra IDs (such as Penance's healing and damage ticks) lists only the one you cast. A talent's spell shows in game only for a build that takes the talent. A row for some builds needs the spell's usual row too, names only builds the class's `talents.txt` has, and names each build once per spell; it's checked against keys and macros like any row.

## Add or change how-to-play steps

Short steps for a role and a situation: `classes/<class>/play.txt`. The class page's How to play section and Playbook's How to Play screen are made from it. Rows, one per line (`#` starts a comment):

| Row | Fields | What it says |
| --- | --- | --- |
| `role` | slug, label, key roles, builds | What the player is doing, the `keys.txt` roles its keys are looked up in (first one first), and the talent builds it's for. |
| `when` | roles, slug, label, goal | A situation, for one or more roles, and its goal in one sentence. |
| `tip` | roles, when, kind, name, races, text | One step, in order. Kind is `macro` (a `.macro` file in the folder), `spell` (from `data/spells`, or a racial with its races), `avoid` (a spell to leave alone) or `do` (name is a short title). |

Don't write a step's key: it's looked up in the key plan. The gate checks that every name exists, that every build of a role takes a talent its steps name, that every build has a role, that a situation has 1 to 7 steps for each race (the ones for any race, plus that race's own), and that a step has 140 letters at most. Say in the file's header which Forever guides the steps come from, and which are your own advice. Write them in your own words.

## Data files

`data/` holds what the checker trusts. Every file says where its lines came from.

- `races.txt`, `classes.txt`: Forever's races and the classes each can be, from Blizzard's own announcement; each class's three talent trees, from Wowhead's Forever class guides.
- `racials.txt`: each race's four racials (two active, two passive), from the Forever sections of warcraft.wiki.gg, and Forever's tooltips where the wiki is behind.
- `commands.txt`: slash commands, from Blizzard's Forever interface code; every word was seen in game by Playbook's test scan.
- `categories.txt`: the categories for `class: any` macros, in Playbook's menu order.
- `icons.txt`: icons a macro may name with `icon:` (files under `Interface\Icons\`), checked once seen in game.
- `conditionals.txt`, `units.txt`: macro conditions and units, from warcraft.wiki.gg (general WoW; Forever may differ).
- `talents/<class>.txt`: each talent tree's talents, rows, ranks, spell IDs, icons and what each needs, from Forever's talent data as Wowhead's Forever talent calculator lists it. Forever changed the trees from Classic's.
- `trainer/<class>.txt`: every rank a class trainer teaches, with its level, spell ID and icon, from Wowhead's Forever data (the talent calculator's spell list and its spell tooltips). A talent's spell starts at rank 2.
- `spells/<class>.txt`: spell names, the level each is learned at, and how (trainer, quest, book, talent, pet), from warcraft.wiki.gg's "<Class> abilities (Forever)" pages. The gate fails a macro whose `level` is below a spell's learn level.

**Check a source's date.** Before you take anything from a guide, compare the date it was last changed with the class's row in [docs/forever-changes.md](docs/forever-changes.md). Older than a change that matters? Check that part against the game's tooltip or a newer page, or leave it out. Write the date next to the source, as the `#` lines in `classes/` do.

A line's `checked` column says `no` until someone has seen it in game, then `yes <build>`. To mark one checked, say in the PR how you saw it (a spellbook screenshot, `/dump`, or a macro that worked).

## After a Forever patch: run scripts/forever_audit.sh

Start with [docs/forever-changes.md](docs/forever-changes.md): add what Blizzard changed since the "Covered" line, and search `classes/` for the spells it names.

A patch can change talent trees, trainer levels or spell names. `scripts/forever_audit.sh` fetches Wowhead's Forever talent data file and the spell tooltips it needs into a cache outside the repo (`$HOME/tmp/claude/wow-forever-macros/forever-data` unless you give `--cache` or set `FOREVER_AUDIT_CACHE`), then runs `tools/forever_audit.lua`. It checks, for every class:

- `data/talents/<class>.txt` against the live trees: tree, row, column, ranks, spell ID, icon and what each talent needs, none missing or extra.
- `data/trainer/<class>.txt` against the class's spell list: each rank's level, spell ID and tooltip name.
- That every spell in that list but not in the trainer data is named in the trainer file's header, by spell ID or name.
- That `data/spells/<class>.txt` gives a trainer spell its trainer rank 1 level, and marks Forever's talents `talent`.
- That every spell on a key or in a macro is a Forever talent, class spell, racial, pet spell or Shoot.

It prints PROBLEM lines, then NOTE lines, and exits 1 on any problem. Tooltips are cached; `--refresh` fetches them all again (a patch can rename a spell). It needs the network, so the gate runs only its tests, never the audit itself.

## How we work

- **Tests first** for the tools. They run offline under `lua5.1`, and must run at least 90% of each tool's lines.
- **Press a macro without the game:** `tools/macro_sim.lua` follows the client's macro rules (which clause is picked, how a `/castsequence` steps and resets, what a dark spell stops). `tools/macro_press_test.lua` presses every macro in `classes/` with it. If yours has a sequence or several cast lines, add a line there that says what each press should cast. What nobody has seen in game yet, such as whether a line under a cast also goes off, comes back as maybe or unknown, and the top of the file says where each rule comes from.
- Bash scripts each have a `*_test.sh`.
- **Comments** explain why, not what. Lua functions get an [LDoc](https://lunarmodules.github.io/ldoc/manual/manual.md) comment (`---` summary, `-- @param`, `-- @return`); bash functions get the header from [Google's Shell Style Guide](https://google.github.io/styleguide/shellguide.html#function-comments).
- **Style:** Lua 5.1, `local` everywhere (the gate fails a global). Bash per Google's style guide: `set -euo pipefail`, quoted variables, `[[ ]]`, clean `shellcheck`.
- **No third-party code or packages.** Write it yourself.

## Privacy

The repo is public, so no file or commit message may hold personal or machine details: no home folder paths, account, character, guild or realm names, or emails. Name macros by class and race, never by character. The privacy scan enforces the patterns; put your own names in `security/privacy-denylist.local` (git ignores it) so it blocks those too.

## Commits and pull requests

- Conventional commits: `feat:`, `fix:`, `docs:`, `refactor:`, `test:`, `chore:`. The message says why. The `commit-msg` hook checks the subject (72 characters at most).
- Never skip a hook (`--no-verify`), amend a pushed commit, or force-push. If a hook fails, fix it and make a new commit.
- Open a PR into `main`. `main` is protected: every change lands through a PR, and CI (`scripts/check.sh`) must pass first. Say whether each macro was tried in game, on which build, and on which class and race.
- On your first merged PR, add your GitHub handle to [CONTRIBUTORS.md](CONTRIBUTORS.md). Handles only.

## License

By contributing, you agree that your work is licensed under the [Apache License 2.0](LICENSE), the same as the rest of the project (section 5 of the license).
