# Druid key plan

Back to [all classes](../README.md#classes). The macros themselves: [classes/druid](../classes/druid/README.md).

A starting plan for a leveling Feral druid on **13 keys with no Shift or Ctrl**: 1 to 6 and the key left of 1, plus Q, E, R, T, F and G, next to W A S D. Nobody has played it yet: it follows Wowhead's Forever guides, and every macro is **not tested in game yet**.

## The plan

The key table lives on the druid page, made from `classes/druid/keys.txt`: [Key plan: 13 keys, no modifiers](../classes/druid/README.md#key-plan-13-keys-no-modifiers). Playbook's **Key Plans** screen shows it on a keyboard and lets you change any key.

## Three bars: caster, Bear and Cat

Each form has its own bar: keys 1 to 5 hold your caster spells, your Bear moves or your Cat moves, and change when you shift (E for Bear, F for Cat). The letter keys stay the same in every form. Playbook's Key Plans follows your form.

## How to use the macros

- **Healing Touch (1, caster), Rejuvenation (Q), Regrowth (R):** on the friend you selected; with an enemy selected, on whoever it's attacking; else you. Nothing goes by the mouse. Q and R work from any form: they drop it first, so leave them alone while you tank as a Bear.
- **Swiftmend (E, Restoration from 30), Wild Growth (F, Restoration from 45):** the same: your friend, else the enemy's target, else you.
- **Buffs (G):** Mark of the Wild on the friend you selected (select yourself for yours); with no friend, Thorns on you.

## Feral basics (Wowhead's Forever Feral guides)

- **1-10, caster:** pull with Wrath from range, Entangling Roots, Wrath again.
- **10-20, Bear:** Demoralizing Roar on the mobs you fight, Maul as your rage spender, Swipe on several mobs (16), Enrage before a pull.
- **20+, Cat:** keep Rake up (24) on mobs that live 6 seconds or more, a 5-combo-point Rip, Shred when Clearcasting is up, else Claw; Ferocious Bite (24) to finish.
- **Heal between pulls:** shift out and heal when you need to; your mana comes back while you fight in Bear or Cat Form.
- Forever changes: powershifting is gone (Furor was reworked); Omen of Clarity is trained at 20; Nature's Grasp at 10; Feral Charge works in Cat Form too.

## Talents

Playbook's **Talents** screen has seven plans: four from Wowhead's Forever leveling guides, and three from its dungeon and raid builds. Pick one in the build list; the **Trainer** screen follows it. The same plans are on the [druid page](../classes/druid/README.md#talent-plan).

- **Feral, for questing alone in Cat Form** (the key plan's build): Ferocity, Feral Swiftness by 16, Feral Charge at 20, Lacerate and Leader of the Pack by 30, Rend and Tear, Shifting Power and Primal Bite by 41, then Restoration for mana and Swiftmend.
- **Feral tank, for tanking while you level:** the same core with Furor (Rage when you shift into Bear Form) in place of Feral Instinct and Brutal Impact. Trainer adds Challenging Roar.
- **Balance, for casting and DoTs: questing and groups** (Wowhead's dungeon build is the same one): Starlight Wrath first, Insect Swarm by 25, Moonkin Form at 40. The guide's 44-point core, then Improved Entangling Roots, Overgrowth and Improved Starfire. Trainer adds Starfire and Hurricane.
- **Restoration, for leveling by healing, and for raids:** Starlight Wrath for questing, then the Restoration tree to Wild Growth at 45. Trainer adds Starfire, Abolish Poison and Tranquility.
- **Feral, for damage in dungeons and raids:** Shred costs less Energy, so stand behind the enemy. Feral tree first (Shifting Power at 41), then crit and hit from Balance. Same keys as Feral.
- **Feral tank, for dungeons and raids, with cat damage:** Thick Hide for armor, Lacerate at 25, Primal Bite at 40, then crit and hit from Balance, so your Growl misses less. Same keys as Feral tank.
- **Restoration, for healing dungeons:** the same up to Wild Growth at 45, then cheaper damage spells in place of Nature's Focus. Same keys as Restoration. Insect Swarm comes with the last point, at 60, and has no key yet.

Method and Timesaver call Feral the leveling pick, and Warcraft Tavern advises against leveling as a healer. The key plan is built for Feral. Pick another build on the **Talents** screen and **Key Plans** follows it:

- **Feral tank:** Bear key 1 is a macro: Enrage until you take Primal Bite (40), then Primal Bite whenever it's ready, and Growl, your taunt, takes Bear key 5 (Bash's).
- **Balance:** Insect Swarm on F, Starfire on caster key 5, and E is Bear Form for packs until Moonkin Form at 40. G is still your buffs out of combat, and Hurricane in combat from 40, for packs of 4 or more.
- **Restoration:** caster key 5 is Tranquility (30), then from 35 Healing Touch with Nature's Swiftness: your emergency heal, instant when Nature's Swiftness is ready (every 3 minutes). E and F stay Bear and Cat Form until Swiftmend (30) and Wild Growth (45) take them.

Switching later means paying the trainer to reset your talents.

- [Feral leveling guide](https://www.wowhead.com/forever/guide/classes/druid/feral/dps-leveling-tips)
- [Feral tank leveling guide](https://www.wowhead.com/forever/guide/classes/druid/feral/tank-leveling-tips)
- [Balance leveling guide](https://www.wowhead.com/forever/guide/classes/druid/balance/dps-leveling-tips)
- [Restoration leveling guide](https://www.wowhead.com/forever/guide/classes/druid/restoration/healer-leveling-tips)

## Still to check in game

- Which `[stance:N]` number each form has: the plan assumes Bear 1 and Cat 3 (Aquatic Form, learned at 16, would be 2). Check with `/dump GetShapeshiftForm()` in each form.
- Balance: G in combat from 40 is Hurricane, in Moonkin Form too, and your buffs out of combat. Does Moonkin Form change the main bar?
- Restoration: Swift Touch (caster 5) from 35. With Nature's Swiftness ready, is Healing Touch instant in one press, or does it take two?

Sources: Wowhead's Forever druid guides above (Feral DPS leveling modified 2026-12-02, Feral tank 2026-12-07, Balance 2026-12-19, Restoration 2026-12-13; read 2026-12-27; Balance and Restoration rotation pages read 2026-12-27; talent builds pages for Feral modified 2026-12-02 and 2026-12-06, Restoration 2026-12-21, read 2026-12-29), Wowhead Forever spell tooltips and talent data, and warcraft.wiki.gg.
