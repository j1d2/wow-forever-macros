# Changelog

All notable changes to Playbook are listed here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

- New talent builds for groups, from Forever guides, each with its keys, trainer list and How to Play steps. Your own build and keys stay as they are:
  - Paladin: Protection for tanking dungeons, and Protection for AoE farming, with its own How to Play page.
  - Druid: Feral damage, Feral tank and Restoration, each for groups.
  - Shaman: Enhancement and Restoration for groups. Enhancement gets three new macros: Shock Bolt, Fire Totem and Shock Rage.
  - Warlock: Affliction, Demonology and Destruction for groups. New macros: Bane Bolts, Bane Burn, Funnel Burn and Funnel Fire.
  - Hunter: Beast Mastery, Marksmanship and Survival for groups.
  - Rogue: Assassination, Combat and Subtlety for groups. Subtlety gets one new macro: Ghost Garrote.
  - Paladin tanks: Tank Main, Bulwark and Blessing's Swift Judgement now update as soon as you have the talent, at any level.
- Key plans now use up to 13 keys, still with no Shift or Ctrl: 6, T and the key left of 1 join the ten. Nothing on the ten moved for them. They hold long waits, emergencies and spells no macro can fold in. 6 can differ in each stance or form.
  - Warrior: 6 is Retaliation in Battle Stance and Last Stand in Defensive Stance, T is Disarm and then Shield Slam at 40, and the key left of 1 is Shield Wall. Arms and Fury have their own.
  - Rogue, Combat: Blade Flurry with Adrenaline Rush is on the key left of 1. Shaman, Elemental: Magma Totem is on 6.
  - Every other class: open Key Plans to see the three. T may be Reply in your game: bind it in the game's key bindings first.
- New: How to Play, a page of short steps for your class, build and role. Pick a role (tank, damage or solo) and scroll: each part of a fight (before the pull, a pack, a boss, when it goes wrong) has what to press, in order, with the key from your Key Plans drawn beside it. Click a step to see its key in Key Plans. Steps you can't use yet are dimmed with their level. Warrior first, for Protection, Arms and Fury. Restart the game once to see it.
- Keys and macros for abilities that had none. Most share a key that does nothing in a fight, such as Stealth or a blessing. Most are new macros: turn them on from Key Plans. If you have Tank Main or Bolt, click Update:
  - Druid: Shred has a key, 1 in Cat Form (Prowl before a fight, Shred in it); Ferocious Bite is on 5. As a tank in Bear Form: E is Bash, and in a fight G is Feral Charge, Q is Barkskin and R is Frenzied Regeneration.
  - Shaman: in a fight, F is Fire Nova for Enhancement and Elemental (drop Searing Totem first). Elemental's imbue stays Flametongue after 30.
  - Rogue, Combat: in a fight, Q is Riposte.
  - Hunter: in a fight, Beast Mastery's Q is Summon Hawk and 5 is Bestial Wrath with Rapid Fire. Survival's 5 is Rapid Fire.
  - Warlock: Destruction's main button also sends your demon. T is Death Coil. Races other than orcs have Howl of Terror on 5.
  - Paladin: Tank Main no longer spends Judgement and Swift Judgement on one press. In a fight, G is Swift Judgement for tanks and Hammer of Wrath for Retribution.
  - Mage, AoE farming: F is Fire Blast until you have Ice Lance.
- Playbook's data is now in three files, so updating to this version needs a full game restart, not `/reload`.
- Paladin: How to Play steps for Retribution, Protection and Holy: damage, tanking and healing in a dungeon, and playing alone.
- Hunter: How to Play steps for Beast Mastery, Marksmanship and Survival: damage in a dungeon, and playing alone with your pet, from level 1.
- Rogue: How to Play steps for Combat, Assassination and Subtlety: damage in a dungeon, and playing alone, with the Stealth keys marked.
- Shaman: How to Play steps for Enhancement, Elemental and Restoration: damage, healing and early tanking in a dungeon, and playing alone.
- Druid: How to Play steps for Feral, bear tanking, Balance and Restoration: each role in a dungeon, and playing alone, with the form each key needs.
- Warlock: How to Play steps for Affliction, Demonology and Destruction: damage in a dungeon, your demon, and playing alone.
- Mage: How to Play steps for Frost, Arcane and Fire: damage in a dungeon, playing alone, and AoE farming for the Frost farming build.
- How to Play: a step names its stance, form or page, but not your normal bar ("Frostbolt", not "Frostbolt in Damage").
- Priest: How to Play steps for Discipline, Holy and Shadow: healing a dungeon, Shadow damage in a dungeon, and playing alone.
- Warrior: How to Play has more for playing alone: which stance to be in, one enemy before and after level 25, hard enemies and casters, and what to do between fights.
- Warrior, Defensive Stance: 3 is now Revenge Block (Shield Block, then Revenge; from 25 it also Charges when you're alone, with Vanguard). 1 is now Taunt Rush: Taunt in a group, and from 20 Victory Rush when you're alone.
- Warrior, Protection: key R is a new macro, Ham Challenge: Hamstring, and from 26 Challenging Shout while you're in Defensive Stance. Trainer now says to buy Intimidating Shout, for getting away when you're alone.
- Paladin: Solo Main and Tank Main keep casting Holy Strike when your seal runs out. Judgement is now the last line, as it's dark without a seal. Click Update.
- Hunter, Survival: the Melee macro no longer gets stuck when Mongoose Bite or Counterattack is dark. It's Raptor Strike, with Strider Kick from 30. Mongoose Bite is on 4 in place of Concussive Shot. Click Update on Melee.
- Warrior: Solo Main no longer gets stuck from level 20. Its Victory Rush line stopped Rend and Overpower, so Victory Rush now has its own key, 1 in Battle Stance, and Cleave is on 5. Click Update on Solo Main. Arms: Spearing Strike moves to 4 in Battle Stance (a new Thunder Spear macro: Thunder Shout, then Spearing Strike at 25). Arms and Fury: Berserker Stance also has Victory Rush on 1 and Cleave on 5. Fury: Reckless Swings is on 4 there only (from 30).
- Macros checked against Forever macro guides and Blizzard's own macro code. Click Update on the ones you have:
  - Warlock: DoT Main starts at Bane of Agony, and Corruption stays on G. Forever has a sword named Corruption, and a cast sequence could try to equip it. Pressing again no longer cuts Drain Life short. Destruction's G is Bane of Agony.
  - Priest: one press too many after the wand starts should no longer restart Solo Main, Disc Main or Shadow Main. A second press no longer cuts Mind Flay short.
  - Hunter: Solo Main and Surv Main keep Auto Shot on and no longer mark and sting again after a few shots. A second press keeps Aspect of the Cheetah on (key 5 is a macro now). F is a new Pet macro: heal, call or revive.
  - Shaman: Solo Main is Lightning Bolt out of combat and Earth Shock in combat. A second press no longer drops Ghost Wolf (key 5 is a macro now). Restoration's F keeps the weapon imbue out of combat after 30.
  - Rogue: a second press no longer drops Stealth (Q is a macro now). Assassination's 3 is Cold Blood with Eviscerate. Key 3 of the Stealth bar is Pick Pocket with Cheap Shot from 26.
  - Warrior: a new Revenge Block macro (Shield Block when it's ready, and Revenge) is in the list. Tank Main is unchanged.
  - Druid: Healing Touch, Regrowth and Rejuvenation drop your form first, so they work from Bear and Cat Form.
  - Mage: Blink and Ice Block stop your cast first.
  - Gone, since the plain ability does the same or no key used them: Break Fear, Shatter Curse, War Stomp, both Fury Bolts, Pain + Wand and Stealth Cold. If you made one, it stays in your macro list as your own.
- Warrior: a dungeon build for each tree. Protection and Fury keep their keys. Arms (dungeons and raids) has Execute on 5 in Battle Stance and Cleave on 1.
- Priest: a dungeon build for each tree. Discipline and Shadow keep their keys. Holy's key 2 on the heal page is a new Renew Greater macro: Renew, then Greater Heal at 40.
- Warrior and priest: the first builds are now named for leveling, so they're easy to tell from the dungeon ones. Their points haven't changed.
- Mage: Arcane and Fire builds for dungeons and raids, with keys of their own. Arcane casts Arcane Blast on 2, Arcane Missiles on 3 and Arcane Wrath on R. Fire casts Fireball on 2, Scorch on 3 and Pyroblast on R. Three new macros change spell as you level: Bolt Blast (Frostbolt, then Arcane Blast), Wand Pyro and Wand Missiles.
- Mage: two more Frost builds with keys of their own. Frost for dungeons and raids makes less threat, reaches farther, and spends Fingers of Frost on Ice Lance (key 3). Frost for AoE farming slows packs with Blizzard.
- Mage: key 5 is plain Evocation. The Cannibalize/Evo macro is gone: out of combat it did nothing without a humanoid or undead body beside you. If you made it, it stays in your macro list as your own.
- Talents: talents tick as you place points in the game's talent window, and untick when you take them back. The tick is grey-green until you click Apply, then green, and the line by the build picker reminds you to click it.
- Build keys filled in from Forever guides, so a build's main spells no longer wait for you to place them:
  - Arms: Sweeping Strikes on G, Slam on R from 39.
  - Fury: Reckless Swings on Berserker 4, Execute on R from 24, Death Wish on G, and Victory Rush on Berserker 1.
  - Arms and Fury: Interrupt on E no longer takes you out of Defensive Stance. A tauren's War Stomp gives up G in these two builds.
  - Subtlety: Rupture on Q in combat, Death Mark on 4 and Premeditation on 3 of the Stealth bar.
  - Discipline priest: from 30, Penance on 2 of the heal page and 4 of the solo page, and Prayer of Healing on 6 of the heal page. Its own Solo Main opens with Penance from 30, and with Holy Fire then Penance from 41.
  - Holy priest: Prayer of Healing on 6 of the heal page. Shadow: Vampiric Embrace on F.
  - Restoration druid: Nature's Swiftness with Healing Touch on caster 5. Balance: Hurricane on G in combat.
  - Holy paladin: Seal of Wisdom on F from 38 (Trainer now buys it), Light's Vigil on G in combat from 52.
  - Restoration shaman: Mana Tide Totem on 5 in combat.
- Warrior: Arms and Fury get Berserker Stance keys (from 30): Whirlwind on 2, their Mortal Strike or Bloodthirst macro on 3, Victory Rush on 1, Cleave on 5, and Intercept (Arms) or Reckless Swings (Fury) on 4. A new Stance Dance macro on Q goes to Berserker Stance, or to Defensive Stance with a shield on, and a new Interrupt macro on E is Shield Bash, then Pummel at 38. Arms is told to buy Pummel and Intercept.
- Trainer: "used by" no longer names a macro your talent build replaced with another on its key. A Shadow priest is now told to skip Holy Fire, which none of its keys cast.
- Survival hunter: Multi-Shot on 3 says that Strider Kick shares its cooldown. Restoration shaman: Swift Heal's description says Healing Wave is instant only when Nature's Swiftness is ready.
- Druid: Regrowth on R is now a macro for every build, like Healing Touch and Rejuvenation: your friend, else the enemy's target, else you. It was a plain spell outside Restoration.
- Shaman key plans for Elemental (a new Bolt Main macro on 2: Lightning Bolt, with Lightning Mastery when it's ready; tips for Flame Shock, Chain Lightning and Earthbind Totem) and Restoration (a Shield macro on 4: Lightning Shield, then Water Shield; Flame Shock, then Riptide on E; the weapon imbue, then Nature's Swiftness with Healing Wave on F; a new Chain Heal macro on Q).
- Hunter key plans for Marksmanship (a new Cheetah Rapid macro on 5: Rapid Fire in combat from 26) and Survival (a new Melee macro on 1; Surv Main on 2 without Aimed Shot; Immolation Trap on E).
- Rogue key plans for Assassination (a new SS Mutilate macro on 2: Sinister Strike, then Mutilate at 40) and Subtlety (a new SS Hemo macro on 2: Sinister Strike, then Hemorrhage).
- Paladin key plans for Protection (a new Tank Main on 2 with Swift Judgement and Holy Shield, Seal of Fury on 3, Righteous Fury on F, a new Bulwark on 5) and Holy (a new Cleanse macro on Q, a new Shock macro on E: Exorcism, then a Holy Shock heal at 42).
- Warrior key plans for Arms and Fury, in Battle Stance only: a new Strike macro on 3 (Heroic Strike, then Mortal Strike or Bloodthirst at 40).
- Druid key plans for Feral tank (a Bear key 1 macro: Enrage, then Primal Bite, Growl on Bear key 5), Balance (Insect Swarm on F, Starfire on caster 5, Bear Form then Moonkin Form on E) and Restoration (Regrowth, Swiftmend and Wild Growth macros on your target, the enemy's target or you; Tranquility on caster 5).
- Priest key plans for Holy (heal page key 2: a new Tank Heal macro, Renew until you take Prayer of Mending, then an Update to it) and Shadow (solo page: a new Shadow Main on 2 without Holy Fire, a new Flay macro on 3 (Smite, then Mind Flay), and Devouring Plague on 6 of the solo page).
- Key Plans: when a talent build gets keys of its own, your earlier changes to the key plan carry over to it instead of going missing. Reset on that build puts its own keys back.
- Warlock key plans for Demonology (Searing Pain on Q) and Destruction (a new Bolt macro on 2: Shadow Bolt, then Incinerate; Conflagrate on F, Shadowburn on R, DoT Main on G).
- Mage key plans for Arcane and Fire, as a player picked them: Arcane Missiles on 2 and Frostbolt on 4 for Arcane, a new Blast macro on E (Fire Blast until you take Arcane Blast, then an Update to it), and Fire keeps Cone of Cold on F.
- Key Plans follows your talent build: a build can have keys of its own. Mage Arcane and Fire get their spells (Arcane Missiles, Arcane Blast and Arcane Wrath; Fireball, Pyroblast and Arcane Missiles), Protection and Holy paladins their own seal on F, and Elemental and Restoration shamans Chain Lightning on Q in place of Stormstrike. Your changes to a build's keys are kept for that build.
- Warrior talents: the Protection plan now follows Wowhead's point order exactly (Last Stand at 14, Bastion before the second Improved Shield Wall, Cruelty before Booming Voice). Same talents at 60.
- Druid: Talents and Trainer screens with four plans to pick from, each from Wowhead's Forever leveling guides: Feral (questing in Cat Form), Feral tank (dungeons in Bear Form), Balance and Restoration. Trainer follows the plan: the tank buys Challenging Roar, Balance Starfire and Hurricane, Restoration Starfire, Abolish Poison and Tranquility.
- Paladin: Talents plans (Retribution, Protection and Holy, each from Wowhead's Forever leveling guide; Retribution is the default) and a Trainer list of what to buy at each level. Trainer follows the plan: Protection buys Righteous Fury, Seal of Fury and Holy Wrath, Holy buys Seal of Light.
- Hunter: Talents and Trainer screens with three plans to pick from, each from Wowhead's Forever leveling guide: Beast Mastery (questing alone), Marksmanship (your own shots) and Survival (melee and traps). Trainer follows the plan: Survival buys every creature tracking spell.
- Rogue: Talents and Trainer screens with three plans to pick from: Combat (questing alone, from Wowhead's Forever guide), Assassination (daggers and poisons, Mutilate at 40, from Icy Veins' guide) and Subtlety (openers from Stealth, from Wowhead's guide). Trainer follows the plan: Assassination buys Backstab, Assassination and Subtlety buy Rupture.
- Shaman: a Talents plan (Enhancement, for questing alone) and two more to pick from, Elemental (dungeons and area damage) and Restoration (healing dungeons), each from Wowhead's Forever leveling guide for that tree, plus a Trainer list of what to buy at each level. Elemental and Restoration buy Chain Lightning and Magma Totem; Restoration also buys its group heals. Quest totems say so.
- Warlock: Talents and Trainer screens with three plans to pick from, each from Wowhead's Forever leveling guide: Affliction (leveling alone), Demonology (a strong demon) and Destruction (dungeons). Trainer follows the plan: Demonology buys Searing Pain, Demonology and Destruction a Firestone.
- Mage: Talents plans (Frost, Arcane and Fire, each from Wowhead's Forever leveling guide; Frost is the default) and a Trainer list of what to buy at each level. Trainer follows the plan: Fire buys Fireball's ranks, Frost skips Arcane Missiles.
- Warrior talents: two more plans to pick from, Arms (a two-handed weapon) and Fury (two weapons), each from Wowhead's Forever leveling guide. Trainer follows the plan: Arms and Fury buy Whirlwind, Arms Slam and Recklessness, Fury Berserker Rage and Pummel.
- Trainer follows your talent build where it matters: a Shadow priest is told to buy Devouring Plague.
- Priest talents: two more plans to pick from in the build list, Holy (mostly dungeons, or leveling with friends) and Shadow (mostly questing alone), each from Wowhead's Forever leveling guide for that tree.
- Priest talents: Inner Focus moves to the last point (60, for raids). Its early point goes to Improved Power Word: Shield, and Soul Warding now comes just before Penance, which stays at 21 points.
- Priest heal page: key 1 is the plain wand again (save mana, finish a runner, wand the lowest enemy). Shadow Word: Pain moves to R on both pages for dotting a pack, Psychic Scream to G, Dispel to 5 and Cure Disease to 6 on both pages. Cannibalize leaves the plan.
- Heals, shields, dispels and buffs (Priest, Paladin, Druid, Shaman, Mage) no longer go by the mouse: in a busy fight the cursor drifts over other players and the heal landed on them. They cast on the friend you selected; with an enemy selected, heals go to whoever it's attacking; else you. Click Update on each to get the new version. Priest's Mouseover Renew and Mouseover Shield are now Renew and Shield.
- Update gives a macro its new name when Playbook's name for it changed, unless another macro already has that name. A renamed macro stays Playbook's: before, it could show as off afterwards, and turning it on said the name was taken.
- Talents: the talents you've already spent points in are ticked and dimmed, and the list opens at your next one. Lines by the build picker say what's next and how many points you've spent, and counts any points outside the plan. A partly done talent shows only the points still to add. Playbook reads the game's talent window and waits for Apply Changes; it never spends points.
- Talents: each row now says how many points to put in (+2) and the total spent once it's done, instead of point numbers like 3-5. The class pages' talent tables match.
- Priest: the heal page (bar page 2) follows how a player heals: Renew on 2, a Quick Heal on 3 (Lesser Heal, then Flash Heal from 20), Heal on 4 from 16, Dispel on 5, and a Pain + Wand macro on 1 (Shadow Word: Pain, then the wand). Shield moves to Q, Fade to E, Psychic Scream to R and Cure Disease to G. Renew stays on F for solo play.
- Priest: a Talents plan (Discipline, for leveling and dungeon healing, from Forever's own trees) and a Trainer list of what to buy at each level. Spells from a class quest or a book say so.
- Trainer: a new menu line shows what to buy from your class trainer, rank by rank in level order, with train or skip and why. It opens at your level, and a talent's spell shows only if your talent build takes it. Hover a spell for the game's own tooltip. Warrior first. Restart the game (not just /reload) the first time, for the new file.
- Talents: a new menu line shows your class's talent plan, the order to spend your points in, with why each talent is there. Hover a talent for the game's own tooltip. Warrior first: Protection for leveling and dungeons, from Forever's own trees. You need to restart the game (not just /reload) the first time, for the new file.
- Party & raid: a Square macro puts the blue square, the usual crowd control mark, on the unit under your mouse, else your target.
- Warrior: Tank Main is Sunder Armor only, with Shield Block after it from 16, so nothing comes before Sunder. Revenge gets its own key (3 in Defensive Stance), and a Rage Dump macro on 5 casts Heroic Strike, then Cleave from 20. Tank Main no longer tries Charge, which only works in Battle Stance.
- Drag a key from Key Plans, or a row from the macro list, straight onto an action bar button. It works like Put on bar (which stays): a macro you haven't turned on yet is turned on first, and something you can't use yet says why in chat.
- A spell counts as known only once you've learned it, not when your spellbook just lists it.
- A spell from a class quest now says which level's quest teaches it ("Taunt comes from your level 10 class quest."). Key Plans says it too, and says when a key's spell is a talent or waits at your trainer.
- Druid, Hunter, Paladin and Rogue: starting key plans and a few macros each (hover heals for Paladin and Druid, a Hunter and a Paladin main button, a Rogue opener, a Druid buffs button). The Rogue plan follows Stealth, and the Druid plan follows Bear and Cat Form.
- Shaman: a key plan for leveling Enhancement, a solo main button (Lightning Bolt, then Earth Shock) and a weapon imbue button that upgrades at 10 and 30. Healing Wave no longer needs Shift.
- Mage: a key plan for leveling Frost. Cannibalize/Evocation no longer needs Shift (Evocation in combat, Cannibalize out of it), and a Buffs button casts Arcane Intellect on a friend or your armor on you.
- Warlock: a key plan for leveling Affliction, and a DoT main button (your demon in, Corruption, Bane of Agony, then your wand; Drain Life from 30).

## [0.5.0] - not released yet

- Priest: a key plan for solo play (bar page 1) and dungeon healing (page 2). Heal, Flash Heal, Dispel, Cure Disease (Abolish Disease at 32) and Prayer of Healing heal the party member under your mouse, else the friend you clicked, else you; Shield and Renew now work the same way with no Shift. A solo main button (Mind Blast, Shadow Word: Pain, Smite, then your wand) and a Buffs button.
- Key Plans follows your main bar's page for classes that switch roles with the bar's arrows, as it follows a warrior's stance.

## [0.4.0] - not released yet

- **Key Plans:** a keyboard (the left side, F1 to Shift and Ctrl) showing which ability your class's key plan puts on each key, coloured by how easy the key is to press. Keys 1 to 6 follow your stance; switch the Stance box to see the other one.
- Click a key for how to use it, Turn on its macro, or Put on bar to drop it on a button. Right-click (or Change key) lists your macros and spells: picking one already on another key swaps the two. Reset plan brings the plan back. Your changes are saved for this character.
- The window is bigger (720 by 660), and the list shows 11 rows.

## [0.3.0] - not released yet

- Macros that grow with you: a macro can have a better version for a later level. Once you've trained its new spell, it shows Update, and one click rewrites it on the same key. Its details say what's next ("Gets better at level 14", or "Learn Revenge for its next version").
- Warrior: a solo main button (Charge, Rend, Overpower), a tank main button (Sunder Armor, then Revenge, Shield Block and Victory Rush as you level), Thunder Clap with Demoralizing Shout, and a stance swap. The old Charge or Heroic Strike and Overpower macros are gone; if you had them on, they stay in your macro window as your own.

## [0.2.0] - not released yet

- A menu on the left: your class, **Party & raid**, and **Turned on** (everything Playbook put on this character, from every line, with Update all). Each line counts its macros; a gold ^N means updates are waiting.
- Eleven Party & raid macros: pings, skull and cross marks, clearing a mark, a pull timer, Drinking and Low mana calls, and ground markers.
- Every macro has an icon: a spell macro shows its spell's icon; the others their own.
- A macro's details no longer say whether it was tested in game: that's for the repo's pages, not the window.
- On Turned on, where each macro is from leads its description, so long names stay on one line.
- The Show dropdown is Everything or Ready now; the Tree dropdown shows only once your class has macros for some trees. The window is 600 wide.

## [0.1.0] - not released yet

- The Playbook window (`/playbook` or `/pb`, or the Playbook button: on screen, drag it anywhere, right-click puts it back, and a checkbox in the window or `/playbook button` hides it): your class's macros and the group ones in one list. Tick a row to put the macro on this character, untick to delete it, Update to get a newer version in place (your bar buttons stay), Put on bar to drop it on an action bar.
- Rows you can't use yet are greyed with the reason: Level N, Train it, Quest, Talent, or another race's racial. Tree and Show dropdowns filter the list.
- Playbook only changes macros it made, only on your click, and never in combat. A macro you changed in the macro window shows Edited, and Playbook asks before it overwrites or deletes it.
- The test build's `/playbook test` commands are gone, and its saved results are cleared.

## [0.0.4] - test build, not released

- `scan` also records the long-name test macro's name, to see whether it survives a `/reload`.
- Test macros are still found after a `/reload`: the game adds a newline at the end of a saved macro, so text is compared without newlines at the end.

## [0.0.3] - test build, not released

- An icon in the game's AddOn List: an open book of plays, a gold arrow from a red X to a green O. Restart the game once after updating (a new file).

## [0.0.2] - test build, not released

- `scan` also saves every slash command word the game has (`SLASH_<KEY><n>`), by command key, and the keys with a non-secure handler.

## [0.0.1] - test build, not released

- `/playbook test scan|make|edit|name|delete`: one-off checks of the game's macro and spell calls (see `docs/playbook-design.md`, "Spike").
