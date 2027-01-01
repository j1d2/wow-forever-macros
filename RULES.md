# Rules for these macros

What a macro in this repo may and may not do. Blizzard's rules come first; this repo adds a few of its own, marked **(repo rule)**.

Sources:

- Blizzard End User License Agreement: no bots, cheats or programs that play for you (as checked for the sister repo wow-addons' RULES.md on 2026-11-09).
- [Policy update for input broadcasting software](https://worldofwarcraft.blizzard.com/en-us/news/23558957/policy-update-for-input-broadcasting-software) (read 2026-12-21): software that mirrors one key press to several game clients is an actionable offense.
- The game itself: the macro window takes 255 characters (`Blizzard_MacroUI.xml` on the Forever branch of Blizzard's interface code).

"One key press, one press's worth of actions" is this repo's rule **(repo rule)**: a press may use at most one ability that triggers the global cooldown (the short lockout after most abilities), plus any number that don't, such as Bloodrage or Blood Fury on their own lines before the main spell. That is what the game itself lets one press do, and it keeps every macro clearly within the rules above: nothing repeats, waits or plays on its own.

## Allowed

- Any macro made in the game's own macro window and run by your key press or click.
- Conditions (`[combat]`, `[mod:shift]`, `[@mouseover,harm]`) that pick which one action a press does.
- `/castsequence` and `/castrandom`: each press still does one step.
- Several commands in one macro when at most one of them uses an ability on the global cooldown that press (for example `/startattack` with a `/cast`, or `/cast Blood Fury` then `/cast Shadow Bolt`). If an ability you expected to skip the global cooldown turns out to trigger it in Forever, the next line won't cast: test it before marking the macro verified.
- One chat line per macro to your own group: party (`/p`), raid (`/raid`), instance (`/i`) or raid warning (`/rw`) **(repo rule)**, such as "Drinking" next to the drink. The game sends the line as typed, so it can't have conditions.
- Pings (`/ping`), target markers (`/tm`), world markers (`/wm`, `/cwm`) and pull timers (`/countdown`).

Every macro has an icon **(repo rule)**: either its first line is `#showtooltip` and it casts a spell (the bar shows that spell's icon), or its header names one with `icon:` from `data/icons.txt`. No macro is left as the red question mark.

## Not allowed

- Anything that plays for you, repeats by itself, or needs another program: key repeaters, macro programs outside the game, or input broadcasting to other game windows.
- `/run` and `/script` lines **(repo rule)**. They run Lua that players can't easily read, and the checker can't check them.
- Public chat (`/say`, `/yell`, numbered channels) and more than one chat line in a macro **(repo rule)**: a key you press often must not spam people outside your group.
- Macros copied from guide sites, videos or other collections **(repo rule)**. Write your own (see [CONTRIBUTING.md](CONTRIBUTING.md)).
- Character, guild, realm or account names anywhere in a macro or file **(repo rule)**.

The gate (`scripts/check.sh`) enforces the 255-character limit, the slash commands and conditions in `data/`, the values `/ping`, `/tm`, `/wm`, `/cwm` and `/countdown` take, the chat-line rules, and the `/run` and `/script` ban.

## Playbook (the addon)

Playbook, in `addons/Playbook/`, puts these macros on your character. It follows Blizzard's addon policy and these rules (design: [docs/playbook-design.md](docs/playbook-design.md)):

- It makes, edits, deletes or picks up a macro only on your click or typed command, never at load and never in combat, and only a macro it made itself.
- Its Key Plans screen can pick up a spell from your spellbook (`C_Spell.PickupSpell`) on your click, out of combat, for you to drop on a button. It never sets key bindings or places anything on a bar itself.
- It never casts, uses items, sends chat or addon messages, or talks to anything outside the game. Your key press on the macro does the action.
- The gate's `policy` check (`scripts/addon_checks.sh`) fails any call that runs code from text (`loadstring`, `RunScript`), `RunMacro`, `setfenv`/`getfenv`, the `debug` library, a casting or item call, or an auction or mail action. Any use of `CreateMacro`, `EditMacro`, `DeleteMacro`, chat, keybinding or setting calls needs a `-- reviewed: <why>` note on the same line.
