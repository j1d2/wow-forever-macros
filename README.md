# wow-forever-macros

Macros for World of Warcraft: Forever, by class, with each race's racials where they help. Forever changed classes and racials from Classic, so every macro here is written for Forever, checked offline, and marked when someone has tried it in game.

Found a macro that doesn't work, or have one to share? [Open an issue](https://github.com/j1d2/wow-forever-macros/issues/new/choose) or read [CONTRIBUTING.md](CONTRIBUTING.md).

## Use a macro

1. In game, type `/macro` (or open the game menu and choose **Macros**).
2. Click **New**, pick an icon (the question mark lets `#showtooltip` show the spell's own icon), and give it a name.
3. Copy the macro text from its class page and paste it into the box. The game takes up to 255 characters.
4. Drag the macro's icon onto an action bar.

Each macro says the lowest level it works at, what it's for, and whether it has been **tested in game** (and on which game build) or is **not tested yet**.

## Classes

| Class | Macros | Key plan |
| --- | --- | --- |
| Druid | [classes/druid](classes/druid/README.md) | [Druid key plan](guides/druid.md) |
| Hunter | [classes/hunter](classes/hunter/README.md) | [Hunter key plan](guides/hunter.md) |
| Mage | [classes/mage](classes/mage/README.md) | [Mage key plan](guides/mage.md) |
| Paladin | [classes/paladin](classes/paladin/README.md) | [Paladin key plan](guides/paladin.md) |
| Priest | [classes/priest](classes/priest/README.md) | [Priest key plan](guides/priest.md) |
| Rogue | [classes/rogue](classes/rogue/README.md) | [Rogue key plan](guides/rogue.md) |
| Shaman | [classes/shaman](classes/shaman/README.md) | [Shaman key plan](guides/shaman.md) |
| Warlock | [classes/warlock](classes/warlock/README.md) | [Warlock key plan](guides/warlock.md) |
| Warrior | [classes/warrior](classes/warrior/README.md) | [Warrior key plan](guides/warrior.md) |
| Every class: Party & raid (pings, marks, pull timer, group calls) | [classes/any](classes/any/README.md) | |

## Races

Each race page lists its four racials (two you can use, two always on) and the macros that use them.

| Alliance | Horde |
| --- | --- |
| [Dwarf](races/dwarf.md) | [Orc](races/orc.md) |
| [Gnome](races/gnome.md) | [Tauren](races/tauren.md) |
| [Human](races/human.md) | [Troll](races/troll.md) |
| [Night Elf](races/night-elf.md) | [Undead](races/undead.md) |
| [Skyborne (High Order)](races/skyborne-high-order.md) | [Skyborne (Windshaper)](races/skyborne-windshaper.md) |

## Playbook (addon)

Playbook puts these macros on your character in one click. Open it with `/playbook` (or `/pb`), or the Playbook button on your screen (drag it anywhere; a checkbox in the window hides it):

- A menu on the left: your class, **Party & raid** (pings, marks, pull timer, Drinking), and **Turned on** (everything on this character).
- Tick a row to put the macro on this character; untick to delete it. **Put on bar** drops it on an action bar.
- Anything you can't use yet is greyed with the reason: Level N, Train it, Quest, Talent, or another race's racial.
- **Key Plans** shows which ability goes on which key, on a picture of your keyboard: up to 13 keys, with no Shift or Ctrl, plus F1 for an orc's, troll's, gnome's or night elf's damage racial (an orc warlock's is on 5). (Put it on a bar button, then give that button F1 in the game's keybindings. That replaces what F1 did before.) Change any key you like. The plan follows your talent build and your stance or bar page.
- **Talents** has builds for your class, for leveling and for most specs also for groups, point by point, with why each talent is there. Pick the one you're playing.
- **Trainer** lists what to buy at each level, and what to skip, for that build.
- **How to Play** has short steps for your build: tank, healer, damage or solo, before the pull, on a pack, and when it goes wrong. Each step shows your own key for it. All nine classes have them.
- When a macro gets better, **Update** rewrites it in place, so your bar buttons stay.
- It only changes macros it made, only on your click, never in combat, and asks before touching one you edited.

<p align="center">
  <img src="docs/screenshots/playbook-how-to-play.png" alt="How to Play, for a tank in dungeons: what to press before the pull and on a pack, each step with its key" width="600">
</p>

<p align="center">
  <img src="docs/screenshots/playbook-key-plans.png" alt="Key Plans: a keyboard with each ability on its key, for a warrior in Battle Stance" width="600">
</p>

<p align="center">
  <img src="docs/screenshots/playbook-talents.png" alt="Talents: the points in order with why each one is there, ticked as you spend them" width="600">
</p>

<p align="center">
  <img src="docs/screenshots/playbook-trainer.png" alt="Trainer: what to train and what to skip at each level, and why" width="600">
</p>

<p align="center">
  <img src="docs/screenshots/playbook-macros.png" alt="The warrior's macros: tick one to put it on your character" width="600">
</p>

### Install Playbook

1. Download the latest `Playbook` zip from [Releases](https://github.com/j1d2/wow-forever-macros/releases) and unzip it. You get a `Playbook` folder.
2. Quit the game.
3. Move the `Playbook` folder into the game's AddOns folder: `World of Warcraft/_forever_/Interface/AddOns`. If `Interface` or `AddOns` isn't there yet, create it.
   - **Windows:** usually `C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns`
   - **macOS:** usually `/Applications/World of Warcraft/_forever_/Interface/AddOns`
   - **Linux:** the same path inside your Wine prefix
4. Start the game. On the character screen, click **AddOns** and make sure Playbook is ticked. In game, type `/pb`.

To update by hand, quit the game and replace the folder. Your settings are kept.

Something wrong, or know a better way to play your class? [Tell us](https://github.com/j1d2/wow-forever-macros/issues/new/choose).

The design is in [docs/playbook-design.md](docs/playbook-design.md), how a release is made is in [docs/releasing.md](docs/releasing.md), and what Blizzard changed in Forever, by date, is in [docs/forever-changes.md](docs/forever-changes.md).

## What the macros do not do

Every macro follows [RULES.md](RULES.md): one key press does what one press can do in the game, at most one ability on the global cooldown. Nothing here plays for you, repeats on its own, or needs another program.

## Development

Each macro is a small text file checked by our own Lua 5.1 tool: the game's 255-character limit, the slash commands and conditions Forever has, and spell names from the game's spellbook. [CONTRIBUTING.md](CONTRIBUTING.md) covers the format and the checks.

## Trademarks and copyright

These are unofficial player macros. They are not affiliated with, endorsed by, or sponsored by Blizzard Entertainment or Microsoft.

World of Warcraft, WoW, Warcraft, Battle.net, and Blizzard are trademarks or registered trademarks of Blizzard Entertainment, Inc. in the U.S. and/or other countries. Other names are the property of their respective owners. Spell and ability names are the game's own, used so players can find them. What each racial does is summed up from [warcraft.wiki.gg](https://warcraft.wiki.gg/wiki/World_of_Warcraft:_Forever) (CC BY-SA 4.0).

## License

[Apache License 2.0](LICENSE). A pull request is a contribution under that license.

One exception: what each racial does (the effect column of `data/racials.txt`, and the racials tables in `races/`) is summed up from [warcraft.wiki.gg](https://warcraft.wiki.gg/wiki/World_of_Warcraft:_Forever), and for some from Forever's own tooltips, and shared under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/), as that site's text is. Spell and ability names are the game's own.
