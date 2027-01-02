# Rogue key plan

Back to [all classes](../README.md#classes). The macros themselves: [classes/rogue](../classes/rogue/README.md).

A starting plan for a leveling Combat rogue on **13 keys with no Shift or Ctrl**: 1 to 6 and the key left of 1, plus Q, E, R, T, F and G, next to W A S D. Nobody has played it yet: it follows Wowhead's Forever guides, and every macro is **not tested in game yet**.

## The plan

The key table lives on the rogue page, made from `classes/rogue/keys.txt`: [Key plan: 13 keys, no modifiers](../classes/rogue/README.md#key-plan-13-keys-no-modifiers). Playbook's **Key Plans** screen shows it on a keyboard and lets you change any key.

## Two bars: fighting and Stealth

Stealth has its own bar, like a warrior's stance: keys 1 to 5 hold your openers in Stealth and your fighting moves out of it. The letter keys stay the same. Playbook's Key Plans follows Stealth for you.

## How to use the macros

- **Opener (2, in Stealth).** Sinister Strike, then Cheap Shot from 26, the best opener once you have it.
- **SS Mutilate (2, Assassination).** Sinister Strike, then Mutilate once you take it at 40; Playbook offers the Update on the same key.
- **SS Hemo (2, Subtlety).** Sinister Strike, then Hemorrhage once you take it at about 34, the same way.

## Combat basics (Wowhead's Forever Combat leveling guide)

- Spam Sinister Strike; spend combo points on Eviscerate when the mob is nearly dead, or on Slice and Dice when another mob is close by.
- **Shank** (24): use it every time it's ready, for its Energy back.
- **Low on Energy:** Gouge the mob, step away, and come back once your Energy is full. Always start a fight with full Energy.
- **Way out:** Evasion (8), Vanish (22), Sprint.
- **Poisons:** from the class quest around 20. Instant Poison on both weapons while leveling.
- Forever changes: Energy comes back smoothly, combo points stay on the old target, Sap no longer breaks Stealth, Stealth has a 10-second cooldown, and Shank and Poised are new.

## Talents

Every guide we read (Wowhead, Icy Veins, Method, Timesaver, Warcraft Tavern) calls Combat the easy way to level alone, and the key plan is built for it.

Playbook's **Talents** screen has six plans, point by point with why each talent is there. Pick one in the build list, and the **Trainer** screen follows it. The same lists are on the [rogue page](../classes/rogue/README.md#talent-plan).

- **Combat** (the default), from Wowhead's Combat guide: questing alone. 16 Assassination, 35 Combat. Efficient Strikes and Remorseless Attacks first, Riposte at 22, Blade Flurry at 32, Adrenaline Rush at 42.
- **Assassination**, from Icy Veins' guide: daggers and poisons. 31 Assassination, 15 Combat, 5 Subtlety, with Mutilate at 40. Trainer adds Backstab and Rupture. Wowhead calls it the hardest of the three to level, and its own Assassination build takes no Mutilate.
- **Subtlety**, from Wowhead's Subtlety guide: big openers from Stealth (Ambush or Garrote), then Hemorrhage from 34 and Death Mark at 44. 7 Assassination, 13 Combat, 31 Subtlety. Trainer adds Rupture.
- **Assassination, for dungeons and raids**: better poisons, and you miss less often. Mutilate at 40. Same keys as Assassination.
- **Combat, for dungeons and raids**: the same Blade Flurry and Adrenaline Rush, with no Riposte, and a Sprint that frees you. Q is only Stealth, and 3 is Eviscerate with Cold Blood (at 60).
- **Subtlety, for dungeons and raids**: the same levels up to Death Mark at 44. F is Gouge, then from 29 Ghostly Strike and Garrote, to put Garrote back in the middle of a fight. In a fight, 6 is Gouge, and Blind has no key.

The three group plans are from Wowhead's dungeon and raid builds.

The key plan is built for Combat. Pick Assassination or Subtlety on the **Talents** screen and **Key Plans** follows it: Assassination puts the SS Mutilate macro on 2 and Cold Blood with Eviscerate on 3 (Cold Blood from about 25); Subtlety puts the SS Hemo macro on 2. Stealth does nothing in combat, so Subtlety's Q there is Rupture (from 26). Subtlety also turns Slice and Dice on 4 into Death Mark at about 44, and Pick Pocket on 3 of the Stealth bar into Premeditation at about 27. The ` key is Backstab for Assassination (until 40) and Preparation for Subtlety. Ghostly Strike has no key: it's too situational. Switching later means paying the trainer to reset your talents.

- [Combat leveling guide](https://www.wowhead.com/forever/guide/classes/rogue/combat/dps-leveling-tips)
- [Assassination leveling guide (Icy Veins)](https://www.icy-veins.com/wow-forever/assassination-rogue-leveling)
- [Subtlety leveling guide](https://www.wowhead.com/forever/guide/classes/rogue/subtlety/dps-leveling-tips)

## Still to check in game

- That Stealth flips keys 1-5 to the Stealth bar (`/dump GetShapeshiftForm()` in Stealth should say 1).
- Subtlety: Q out of combat is Stealth; in a fight it's Rupture (26).
- Assassination: while Cold Blood is on cooldown, key 3 still casts Eviscerate.
- Pick Cheap (3 of the Stealth bar, from 26): on a humanoid, Pick Pocket and Cheap Shot in one press.
- Subtlety: Premeditation (Stealth bar, 3) from Stealth, before Cheap Shot.

Sources: Wowhead's Forever rogue guides above (Combat leveling modified 2026-12-27, Subtlety 2026-12-24; read 2026-12-27; Assassination and Subtlety rotation pages read 2026-12-27; talent builds pages for Assassination and Combat modified 2026-11-24, Subtlety 2026-12-27, read 2026-12-29), Icy Veins' Forever Assassination leveling guide (updated 2026-11-30), Wowhead Forever spell tooltips and talent data, and warcraft.wiki.gg.
