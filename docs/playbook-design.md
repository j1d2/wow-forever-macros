# Playbook: design

**Built (0.1.0, 2026-12-21):** the window below, in `addons/Playbook/` (`PlaybookData.lua` generated, `PlaybookRules.lua` pure and tested, `Playbook.lua` the window). Choices made while building it:

- A macro Playbook made that later leaves the data is forgotten on load: it stays in the game as the player's own, never deleted for them.
- Two character macros with Playbook's stored name, neither with its stored text: the row says "Name taken" and Playbook changes neither.
- Statuses added from the data: Quest (a class quest spell) and Pet (a pet's spell). The spellbook decides Ready; the data only explains a missing spell.
- **Left menu (0.2.0, mockups approved 2026-12-21):** the class, then each category of `class: any` macros that has some (`data/categories.txt`: Party & raid, later Professions and General), then Turned on (everything on the character, tagged; Update all lives there too). Each line counts its macros, gold ^N for updates waiting. The Show dropdown is Everything or Ready now; the Tree dropdown shows only on the class line, once the class has a tree-specific macro. Switching resets the scroll and the selection. Window 600 wide.
- **Versions (0.3.0, 2026-12-22):** a `.macro` file can add `--- level N` sections, each a better version for level N. `R.Current` picks the highest version whose level is reached and whose spells the character knows; Playbook compares the made macro against that text, so a new version is an Update that rewrites it in place with `EditMacro` (same index, so the same bar button). The details line says what the next version waits for. One file, one `button:` and one saved entry per macro, so nothing else changes.
- **Key Plans (0.4.0, mockup approved 2026-12-22):** a menu line under the class, shown when `classes/<class>/keys.txt` exists. That file (checked by `tools/macros.lua`, made into the class page's Key plan table and `PlaybookData.keyPlans`) lists plans (`plan|slug|label`), each plan's keys easiest first (`ease|`), movement keys (`move|`), main-bar keys that follow the stance (`bar|`), roles and how the bar switches to each (`role|slug|label|stance:N, page:N or none`; Key Plans follows the stance or `C_ActionBar.GetActionBarPage`, 0.5.0), and `key|plan|role|key|kind|name|races|how` rows. `PlaybookKeys.lua` draws the left side of a keyboard (F1-F5 to Ctrl/Alt/Space) in a 720x660 window; the Stance box starts on the current stance (`GetShapeshiftFormInfo`). A key shows its ability's icon, greyed with the reason when not usable yet. Click: how to use it, Turn on (macros), Put on bar (`PutOnBar` / `C_Spell.PickupSpell`, never in combat). Change key (right-click) lists the class's macros, spells by level and the race's racials (passives and unknown talents left out); a choice already on another key swaps with it (`R.Assign`). Edits are saved per character in `PlaybookCharDB.keys.edits[plan][role or "all"][key]`: a main-bar key's edit is for the shown role, another key's for every role. Reset plan clears them. Read-only toward the game: Playbook never sets bindings or places actions.
- **Talents and Trainer:** two more menu lines, made from `classes/<class>/talents.txt` and `trainer.txt`. Talents lists each build's points in order with why, ticks the ones already spent, and those placed in the game's talent window but not applied yet (a grey-green tick), and opens at the next. Trainer lists every rank by level with train or skip and why, and opens at the character's level. The build picked on Talents is saved per character, and Trainer and Key Plans follow it. Both only read: Playbook never spends points or trains.
- **How to Play (2026-12-31):** a menu line made from `classes/<class>/play.txt` (generated into `PlaybookSteps.lua`, apart from `PlaybookData.lua` for the 500 KB file limit): roles (each for some talent builds), situations with a goal, and 1 to 7 short steps for each (counted as one race sees them). One page per role, scrolled: a heading per situation, then its steps in the order written (`R.PlayRows`). The first version had a situation dropdown and bare key letters; in game, the letters read as step numbers in the wrong order, so keys are drawn as boxes, and rows without one say "Tip", "Don't" or "No key" (2026-12-31). A click opens the key in Key Plans. A step names a macro, a spell, a spell to avoid, or a plain "do". Its key is never written down: `R.PlaySteps` looks it up in the Key Plans view, so it follows the build and the player's own changes. A spell with no key of its own counts on the key of a macro that casts it. Steps not usable yet are dimmed with the level. The line is hidden for a build with no steps. It's a page to read between fights: it never reads the fight.
- **Keys per talent build (2026-12-27):** a `key|` row in `keys.txt` can end with build slugs. It replaces the usual row on that key, for the roles and races they share (`R.KeyPlanForBuild`, matching `M.KeyPlanForBuild` in `tools/macros.lua`). The class's first build uses the usual rows. A build with keys of its own keeps its own edits (saved under `plan@build`, `R.KeyEditsSlot`), starting from the changes made to the plan before. Which spell gets a key: the one pressed most for the build's purpose; long cooldowns and hour-long buffs give way first.
- **Key Plans, later phases:** (2) more starting plans to pick from: "Shift and Ctrl layers" (1-5 three times, with a Layer box) and "Big reach" (F1-F4 on top of the 13 keys; Z X C V B stay with the game); the plan file and screen already take several plans. (3) Read the player's real bindings and bars (`GetBindingKey`, action slots per bar and stance page, out of combat) to show what's on each key now and tick the keys that match the plan; needs the binding names and stance pages confirmed in game first.
- **Icons:** every macro has one (RULES.md). A macro that casts a spell is made with the question mark, so `#showtooltip` shows the spell's icon; one that doesn't names `icon:` from `data/icons.txt`, which Playbook turns into a file ID with `GetFileIDFromPath`, falling back to the question mark (and saying so in the details) when the game doesn't have it.
- The Playbook button is on screen on its own, not tied to the bags (first in-game test): drag it anywhere, right-click puts it back just above Unmaker's default spot, and the window's "Playbook button" checkbox or `/playbook button` hides it. `/pb` is free (test scan), so it's an alias.
- The race comes from UnitRace's token (`data/races.txt`, "Scourge" for Undead); both Skyborne races share a token, so the faction picks.

Approved 2026-12-21, with the mockups in [playbook-mockups.html](playbook-mockups.html) as drawn (draft 2, the left menu, replaced draft 1 the same day). Playbook lives in this repo, in `addons/Playbook/`. The in-game test build answered its questions on 2026-12-21 (Spike results, below).

Playbook puts the repo's macros on your character in one click, and keeps them up to date as you level. It is the in-game side of wow-forever-macros: the same `.macro` files feed the class guide pages and Playbook's data, so the two can never disagree.

## Goals

- **Quick:** open it, tick a macro, drag it to a bar. No typing, no copying text.
- **Honest:** everything you can't use yet is greyed with the reason ("Level 24", "Talent", "Orc only").
- **Safe:** it only ever touches macros it made. Your own macros are never changed.
- **Simple to change:** turning a macro off removes it; turning it on again brings it back. "Update" refreshes the ones it made.

Not goals (v1): a macro editor, sharing, account-wide macros, automatic tree detection, anything in combat.

## Who sees what

Playbook reads three things from the game and one from you:

| Input | From | Used for |
| --- | --- | --- |
| Class, race, level | `UnitClass`, `UnitRace`, `UnitLevel` | which macros are listed, and the "Level N" / "Orc only" greys |
| Known spells | the live spellbook: `C_Spell.GetSpellInfo(name)`, then `C_SpellBook.IsSpellKnown(spellID)`, else a learned slot by name from `C_SpellBook.FindSpellBookSlotForSpell(name, true, true, false, true)` (all in Forever's API docs). Not `IsSpellKnownOrInSpellBook`: by the API docs it also counts spells that are only present in the spellbook, and the spellbook has a `FutureSpell` item type. Not yet seen to matter in game. On 2026-12-22 a level 13 warrior that had done the level 10 class quest knew Defensive Stance (spell 71): `IsSpellKnown`, `IsPlayerSpell` and the slot lookup all said yes, and the quest did teach Defensive Stance, Sunder Armor and Taunt, as `data/spells/warrior.txt` says | Ready, or not. Name lookup finds spells you know, so the reason a spell is missing (Level N, Train it, Quest, Talent) comes from our data |
| Your tree | a dropdown you pick (Any, Arms, Fury, Protection...), saved per character | hides macros for other trees |

Forever's talents use the modern trait system (`C_Traits`, `C_SpecializationInfo` in Blizzard's Camelot talent frame), so reading the tree is left for later; a dropdown is simpler and never wrong.

## The window

One window, about 460 x 520, like Unmaker's. Open it with `/playbook` (alias `/pb` if no other addon uses it) or the small Playbook button by the bags (same pattern as Unmaker's and HouseLedger's: draggable, right-click resets, a setting hides it).

From top to bottom:

1. **Title bar:** "Playbook", the close button.
2. **Who line:** "Tauren Warrior, level 10" (read only).
3. **Filters row:** Tree dropdown (Any / Arms / Fury / Protection), and a Show dropdown (Everything / Ready now / On). Two dropdowns, both Blizzard `DropdownButton` like our other addons.
4. **List**, two groups with headings: **Your class** and **Group** (pings, markers, announcements, consumables). Each row:
   - a checkbox: ticked = the macro is on your character;
   - the macro's icon (the question mark until the game shows the spell's icon);
   - its name, and its one-line "about" under it in small grey text;
   - a status on the right, one of:

| Status | Look | Meaning |
| --- | --- | --- |
| Ready | white | you can turn it on |
| On | green check | it's on your character and current |
| Update | gold | it's on, and the repo has a newer version |
| Edited | orange | it's on, but you changed it in the macro window; Update would overwrite your change, so it asks first |
| Level 24 | grey | a spell it uses comes at 24 |
| Train it | grey | you're the level for it, but haven't bought it from your trainer yet |
| Quest | grey | you're the level for it, but it comes from a class quest you haven't done; the details name the quest's level |
| Talent | grey | a talent spell you don't have |
| Orc only | grey | another race's racial |

   Greyed rows can't be ticked. A macro that's On but now greyed (you respecced away from its talent) can still be unticked. Hovering any row shows the macro text and the reason in a tooltip.
5. **Details** (when a row is clicked): the macro text in a box, and two buttons: **Put on bar** (picks the macro up on the cursor, like Unmaker's action bar icon) and **Turn off**.
6. **Footer:** "Character macros 6 of 30" (warns at 27), an **Update 2** button (only shown when some need it). (The Problems link in mockup 4 is dropped: the game can't tell a wrong name from a spell you haven't learned, see spike results.)

Everything greys out in combat with "In combat: changes wait until the fight ends." The game blocks macro changes in combat anyway.

## What a click does

| Action | Calls | Rule |
| --- | --- | --- |
| Tick a row | `CreateMacro(name, "INV_MISC_QUESTIONMARK", body, true)` (character macro) | refused if 30 character macros are used, or if a macro of that name already exists that Playbook didn't make ("Name in use") |
| Untick | `DeleteMacro(index)` | only if Playbook made it and you haven't edited it; an Edited macro asks first. The action bar button goes with it, so the tooltip says so |
| Update / Update all | `EditMacro(index, nil, nil, body)` | in place, so bar buttons stay; an Edited macro asks first |
| Put on bar | `PickupMacro(index)` | same as Unmaker |

Each call has a `-- reviewed:` note, runs only on the player's click, and never in combat (`InCombatLockdown()`). Nothing runs at login or `/reload` except reading.

**Knowing which macros are Playbook's:** saved per character, `PlaybookCharDB.made[key] = { name = "...", body = "<the text Playbook wrote>" }` (key = the repo's file id, such as `warrior/charge-or-heroic-strike`). A name isn't an identity (two macros can share a name, and account macros come first), so Playbook looks only in the character macro range (from `MAX_ACCOUNT_MACROS + 1`, like Unmaker's own lookup), for a macro with that name **and** the stored body, and looks again on every click because indexes move when macros are added or deleted. Compared with line endings made "\n" and newlines at the end dropped (the game adds one when it saves macros, spike results):

- in-game body = stored body = current data: **On**;
- in-game body = stored body, but current data differs: **Update**;
- in-game body differs from the stored body: **Edited** (you changed it; Update and Turn off ask first);
- no such macro: **Off** (Playbook forgets it).

**Names:** each macro gets a short in-game name (16 characters at most: the game's own macro window caps names at 16, though `CreateMacro` kept 20; see spike results), from a new `button:` header field, so "Charge or Heroic Strike" becomes "Charge/HS".

## Before any window: a spike

Unmaker proves only `CreateMacro` and `PickupMacro` from addon code in Forever. So the first Playbook build (0.0.1, `addons/Playbook/PlaybookSpike.lua`) is a test build with no window. You type one step at a time:

| Step | Does | Answers |
| --- | --- | --- |
| `/playbook test scan` | reads only | the game mode (`C_GameRules.GetActiveGameMode`, which decides the slash commands Forever adds, from Blizzard's `COMMANDS_BY_GAME_MODE`), macro limits and counts, other addons' `/pb`, and a lookup of every spell in this class's data and every racial: found or not, known or not, and the game's learn level (`C_Spell.GetSpellLevelLearned`) against ours. Also a made-up name and another class's spell |
| `/playbook test make` | creates the "PB test" character macro | is its index above `MAX_ACCOUNT_MACROS`, and does `GetMacroInfo` give back the same text byte for byte (On / Update / Edited rest on that) |
| `/reload`, then `scan` again | | did the text survive a reload |
| `/playbook test edit` | `EditMacro(index, nil, nil, text)` on it, as Blizzard's macro window does | name, icon and index kept |
| `/playbook test name` | creates a macro with a 20-letter name | how many letters the game keeps |
| `/playbook test delete` | deletes one test macro per step | found again by name and text, character range only, just before the call |

Nothing runs at load or in combat, and it refuses at 30 character macros. Results go to chat and to `PlaybookDB.spike`, read from the saved file after a `/reload`. Blizzard's API docs say `C_Spell.GetSpellInfo` "returns nil if spell is not found"; whether an unlearned spell counts as found is what the scan shows.

### Spike results (2026-12-21, build 1.60.1.71542)

Run on five characters: Tauren Warrior 12, Orc Warlock 29, Undead Mage 31, Undead Priest 14, Orc Shaman 7.

| Question | Answer | So |
| --- | --- | --- |
| `CreateMacro(..., true)` from addon code | works; index 121, the first character slot (above `MAX_ACCOUNT_MACROS` 120); text read back byte for byte | Playbook can make character macros |
| Text after `/reload` | the game adds `"\n"` at the end | compare with newlines at the end dropped (0.0.4) |
| Name length | `CreateMacro` kept a 20-letter name whole, also after a `/reload`, but the game's macro window caps names at 16 (`IconSelectorEditBox letters="16"` in `SharedUIPanelTemplates.xml`) | `button:` up to 16, so editing in the macro window never cuts a name |
| `DeleteMacro` from addon code | works | |
| `EditMacro(index, nil, nil, text)` | works (rerun on 0.0.4): same index (121), name and icon kept, new text read back byte for byte; after a `/reload` it gains the same end newline and is still found | Update in place keeps bar buttons |
| Game mode | `Standard`: every slash command category | |
| Slash words | every `SLASH_<KEY><n>` saved: `/ping`, `/pingspell`, `/pingitem`, `/tm` (`/targetmarker`), `/wm`, `/cwm`, `/countdown` (`/cd`), `/castsequence`, `/castrandom`, `/p`, `/raid`, `/i`, `/rw`... | `data/commands.txt` marked checked |
| `/pb` | no other addon uses it | free for an alias |
| `C_Spell.GetSpellInfo(name)` | finds only spells the character knows: 91 names across five classes, 3 of them Voidwalker spells (found, but not in the player's spellbook). Unlearned spells, other classes' spells and a made-up name all return nil | no "Not found" status, no Problems view; reasons come from data. Found names are marked checked in `data/` |
| `C_Spell.GetSpellLevelLearned(id)` | the level of the rank you have (Fireball 30 on a level 31 mage), not the first-learn level | not used; the wiki's first-learn levels stay |
| Racials | all four names for Orc, Tauren and Undead found | marked checked |
| Faction spells | the wiki lists Alliance mage teleports for every mage | `data/` needs a faction note (later) |
| Unresolved | Study: the game says level 6, our data 20. Banish, Create Firestone, Drain Mana and Eye of Kilrogg: not found on a level 29 warlock though our data says trainer at 22-28 (not bought yet, or wrong names) | check at a trainer before a macro uses them; they stay unchecked |

## Data

**Step 0, the checker (done):** `class: any` (`classes/any/`), the `button:` (16 letters, unique across a class and the group macros) and `tree:` fields, the values of `/ping`, `/tm` (with `!` and `~`), `/wm`, `/cwm` and `/countdown`, and one party/raid/instance/raid-warning chat line with no conditions (RULES.md), each with tests.

`tools/macros.lua` also writes `addons/Playbook/PlaybookData.lua`. Today that holds every class's spells and every race's racials (for the spike); after Step 0 it adds, from the `.macro` files: for each macro its key, button name, class, races, level, use, tree, family, about, body, status and the spells it names. The gate fails if `PlaybookData.lua` is out of date, exactly like the class pages. Two new header fields:

- `button:` the in-game macro name (16 characters at most);
- `tree:` `any` or one of the class's trees (Arms, Fury, Protection...), with the tree names in `data/classes.txt`.

`family:` (for "replace your Opener at 30") is for the guide pages and can come later; Playbook shows the newest version you qualify for automatically: within a family, the highest level you've reached is Ready and older ones show "Replaced by X" (later).

Macros for every class live in `classes/any/` with `class: any` and a `category:`.

## Files

Same shape as our other addons: `PlaybookData.lua` (generated; since 2026-12-31 the talents and trainer lists are in `PlaybookTalentData.lua` and `PlaybookTrainerData.lua`, for the 500 KB file limit), `PlaybookRules.lua` (pure: statuses, filtering, name and version checks, no game calls, tested under plain lua5.1), `Playbook.lua` (window, events, the macro calls), `playbook_test.lua` with a fake macro API, spellbook and combat. Saved variables `PlaybookDB` (account: button position, settings) and `PlaybookCharDB` (character: tree, made macros).

## Rules (added to RULES.md)

- Macro create, edit, delete and pickup only on the player's click, out of combat, only for macros Playbook made.
- No chat, no network, nothing at login beyond reading.
- Playbook never casts anything itself; the macros do, from the player's key press.

## Open questions

1. CurseForge publishing later: the release workflow comes over from wow-addons then. The repo goes public before anyone else gets Playbook (Blizzard's addon policy wants addon code viewable).
