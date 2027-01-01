# Priest key plan

Back to [all classes](../README.md#classes). The macros themselves: [classes/priest](../classes/priest/README.md).

A leveling priest who quests solo and heals dungeons, on **13 keys with no Shift or Ctrl**: 1 to 6 and the key left of 1, plus Q, E, R, T, F and G, next to W A S D. Page 1 of the main bar is for solo play and page 2 for healing; the letter keys stay the same on both.

The macros are new and **not tested in game yet**. Each one's page says when it has been.

## The plan

The key table lives on the priest page, made from `classes/priest/keys.txt`: [Key plan: 13 keys, no modifiers](../classes/priest/README.md#key-plan-13-keys-no-modifiers). Playbook's **Key Plans** screen shows it on a keyboard, follows your bar page, and lets you change any key.

## How to play each role

Playbook's **How to Play** screen has short steps for each build: healing a dungeon, playing alone, and Shadow damage in a dungeon. The same steps are on the [priest page](../classes/priest/README.md#how-to-play).

**Shielding a warrior or druid tank is fine in Forever.** Some guides still say it costs them rage. Blizzard's [priest and warrior notes](https://news.blizzard.com/en-us/article/24301514) say absorbed damage gives rage all the same.

## Healing without clicking much

Every heal, Shield, Renew and dispel macro picks who to cast on in this order:

1. the friend you have **selected** (click the tank's party frame once and keep them selected);
2. else, with an **enemy** selected, whoever that enemy is **attacking** (usually the tank);
3. else **you** (solo, an enemy hitting you heals you the same way).

Nothing goes by where your mouse is: in a busy fight the cursor drifts over other players, and a mouseover heal would land on them instead of the tank.

## How to use each macro

- **Solo Main (page 1; Disc Main in the Discipline plan).** Press it on a new enemy **until your wand starts, then stop**: Mind Blast, Shadow Word: Pain, Smite, then the wand. Let the wand finish the enemy; press Mind Blast (4; Penance from 30) when it's ready again. From 20, Holy Fire opens instead of Mind Blast. In Discipline, Penance opens from 30 and Smite drops out; from 41, Holy Fire opens again, then Penance and two Smites. It starts over on each new target.
- **Renew (2 on page 2 until 30, and F).** Your most used heal early on, so it starts on the easiest key of the heal page. F keeps it on both pages for solo play.
- **Quick Heal (3, page 2).** Lesser Heal for small damage; from 20 it turns into Flash Heal, for someone about to die. Playbook offers the update once you've trained it.
- **Heal (4, page 2, from 16).** Your main heal once you've trained it.
- **Wand (1, page 2)** and **Shadow Word: Pain (R, both pages).** Healing and the group has it under control? Dot up the pack: R, Tab, R, Tab. Then select the lowest enemy and wand it with 1. Low on mana, or an enemy running away? Just the wand. While an enemy is selected, your heal keys go to whoever it's attacking.
- **Dispel (5, both pages, from 18).** Magic debuffs don't wear off on their own. Cure Disease (Abolish Disease from 32) is rarer, so it sits on 6 on both pages, out of the way (page 1 only from 30).
- **Shield (Q, both pages).** Before a pull: Shield on the tank (solo: on you). While the shield holds, damage can't push back your casts.
- **Fortitude and Inner Fire.** Not on a plan key: they last a long time, so any spare key works (the player this plan is for uses - and =). The Buffs macro casts either from one button if you'd rather.

At **30** three keys change, each as an Update in Playbook:

- **2 on page 2: Penance** in place of Renew (still on F). Press it whenever it's ready (12-second cooldown), then Heal in between. It heals over 2 seconds, so let it finish before you press another heal.
- **6 on page 2: Prayer of Healing** in place of Cure Disease (still on 6 of page 1). It heals your whole party, slowly and for a lot of mana, so keep it for a bad pull.
- **4 on page 1: Penance** in place of Mind Blast. It damages the enemy you selected; with no enemy selected, it heals you. Disc Main (2) opens with Penance too, so 4 is for when it's ready again. If other players are after the same enemy, open with Shadow Word: Pain (R): it's instant.

Page 1 has no direct heal before 30; Shield and Renew (Q and F) cover solo play, and Heal is one page turn away.

## Priest basics the plan is built on

- **The five-second rule:** mana only comes back after five seconds without casting. Shooting your wand doesn't reset that timer, so the wand is free damage while your mana refills. That's why Shoot is on key 1 of page 1, and on page 2 too. Shadow Word: Pain costs mana, so it does pause your regeneration for those five seconds.
- **Solo:** shield before the pull, open with Mind Blast (Holy Fire from 20, Penance from 30), Shadow Word: Pain, one Smite if the enemy still has a lot of health, then wand. Cast Mind Blast again whenever it's ready (Penance from 30).
- **Dungeons:** Renew on the tank before the pull, Heal as the main heal (with Penance whenever it's ready from 30), Flash Heal when Heal would be too slow, and drink between pulls when you're not near full.
- **Threat:** healing makes a lot of threat. Fade drops it for 10 seconds. Psychic Scream (G) can pull more enemies in a dungeon, so save it.

## Talents: Discipline now, Holy later

Wowhead's Forever guides say most priests level as **Discipline**, which also heals dungeons well, and respec to **Holy** once dungeon healing is the main job (the **Holy, for healing dungeons** build). The Discipline leveling build starts like this. **+2** means put 2 points in that talent, and the total is how many points you've spent once it's done:

| Add | Talent | Total |
| --- | --- | --- |
| +2 | Wand Specialization 2/2 | 2 |
| +3 | Power in Light 3/5 | 5 |
| +1 | Holy Precision 1/3 | 6 |
| +4 | Mental Strength 4/5 | 10 |
| +3 | Meditation 3/3 (mana keeps coming back while you cast) | 13 |
| +2 | Improved Power Word: Shield 2/3 | 15 |
| +3 | Improved Inner Fire 3/3 | 18 |
| +1 | Improved Power Word: Shield 3/3 | 19 |
| +1 | Soul Warding 1/1 | 20 |
| +1 | **Penance** 1/1, Discipline's key heal | 21 |

Then Twilight Focus 3, Holy Specialization 2, Divine Fury 5, Holy Nova and Spirit Tap 5. Inner Focus (a free spell every few minutes) waits for the last point, at 60, for raids. Playbook's Talents screen also has a **Holy** plan (leveling with friends) and a **Shadow** plan (mostly questing alone, Shadowform at 33 points), each from Wowhead's leveling guide for that tree: pick one in the build list. Switching later means paying the trainer to reset your talents. Playbook's **Talents** screen has every point with why it's there, and its **Trainer** screen what to buy at each level. Both are also on the [priest page](../classes/priest/README.md#talent-plan). The guides have the full builds and the Holy one for later:

- [Discipline leveling guide](https://www.wowhead.com/forever/guide/classes/priest/discipline/healer-leveling-tips)
- [Discipline talent builds](https://www.wowhead.com/forever/guide/classes/priest/discipline/talent-builds-pve-healer)
- [Holy leveling guide](https://www.wowhead.com/forever/guide/classes/priest/holy/healer-leveling-tips)
- [Holy talent builds](https://www.wowhead.com/forever/guide/classes/priest/holy/talent-builds-pve-healer)
- [Holy rotation and healing](https://www.wowhead.com/forever/guide/classes/priest/holy/rotation-cooldowns-pve-healer)
- [Shadow leveling guide](https://www.wowhead.com/forever/guide/classes/priest/shadow/dps-leveling-tips)

The key plan is built for Discipline. Pick Holy or Shadow on the **Talents** screen and **Key Plans** follows it:

- **Holy:** the solo page stays as it is: Wowhead's Holy solo opener is what Solo Main casts. On the heal page, key 2 is the Tank Heal macro: Renew until you take Prayer of Mending (about 43), then an Update to it. Renew stays on F. Key 6 of the heal page becomes Prayer of Healing at 30, as for Discipline. Greater Heal and Holy Nova have no key: Heal covers leveling.
- **Shadow:** the solo page gets Shadow Main on 2 (Mind Blast, Pain, Smite, wand; no Holy Fire, and no Smite from 22), the Flay macro on 3 (Smite until Mind Flay, about 22) and Devouring Plague on 6 in place of Cure Disease (Cure Disease stays on 6 of the heal page). F is Renew until Vampiric Embrace at about 30, which heals you as you do damage; Renew stays on 2 of the heal page. From 22, on a new enemy: 2 until Pain is up, then 6, 3 while mana allows, and 2 again for the wand. Cast Shadowform from the spellbook, like your buffs; Silence (57) has no key. No heal works while you're in Shadowform, so leave it before you heal.

### Dungeon builds

The same build list has one dungeon build per tree, each from Wowhead's Forever talent pages. They keep their tree's keys, except where it says so.

- **Discipline, for healing dungeons.** Penance still comes at 30, so every key works the same. After that it goes for healing instead of solo damage: Renewed Hope, Holy Specialization, Inspiration, Divine Aegis and Power Infusion (58, no key). Shield the tank first: your heals then crit more on them. Inner Focus is still the last point.
- **Holy, for healing dungeons.** Wowhead's dungeon build has no Prayer of Mending. So key 2 of the heal page is Renew until 40, then an Update to **Greater Heal**, for big hits on the tank. Heal stays on 4 for everything smaller, and Renew stays on F. Penance comes late (58) and has no key; put it on a spare one in Key Plans. From 49, switching between different heals gives some mana back.
- **Shadow, for dungeons.** The same keys as the leveling plan. On a pack that will live a while, put Pain (R) on each enemy, then Devouring Plague (6) and Mind Flay (3) on the main target. If you pull threat, Fade (E). The points go into Shadow first, so Mind Flay comes at 22 and Shadowform at 41: Wowhead's order would make you wait until 36 and 55.

Shadow Word: Death (32) is in Wowhead's Shadow rotation, but it hurts you for 30% of your health when the target lives, so it has no key and the Trainer screen says skip.

For **raids**, Wowhead's Holy builds take Prayer of Mending, as the Holy leveling plan does. Its Discipline raid build drops the wand talent, and its Shadow raid build has no Spirit Tap. Wowhead has no AoE farming build for the priest, so Playbook has none.

- [Discipline rotation and healing](https://www.wowhead.com/forever/guide/classes/priest/discipline/rotation-cooldowns-pve-healer)
- [Shadow talent builds](https://www.wowhead.com/forever/guide/classes/priest/shadow/talent-builds-pve-dps)
- [Shadow rotation](https://www.wowhead.com/forever/guide/classes/priest/shadow/rotation-cooldowns-pve-dps)

## Undead extras

- **Touch of Weakness** (level 10): the next enemy that hits you in melee takes Shadow damage and hits weaker. Wowhead's Shadow guide says Undead priests should keep it up. It isn't in the plan; put it on a spare key in Key Plans if you like.
- **Dark Sacrifice** (level 20): trade some health for mana. Aelthalyste in the Undercity teaches it.
- **Cannibalize:** after a kill, next to the body, it brings back health and mana. It isn't in the plan; put it on a spare key in Key Plans if you like.

## Still to check in game

- **Disc Main from 30.** While Penance is on cooldown, does a press still cast Shadow Word: Pain, then the wand? Does pressing again during Penance leave it alone? If not, use 4, then R, then 1. Its icon may show Penance's cooldown while the other steps still work.
- **Disc Main from 41.** Does pressing again during Holy Fire's cast start a second one?
- **Does Playbook see your wand?** If Solo Main shows "Train it" and key 1 shows "Learn", Playbook's spell check doesn't find Shoot. That's Playbook's fault, not a missing skill. `/dump C_Spell.GetSpellInfo("Shoot")` in chat tells.
- Whether a macro can start the wand (Solo Main), and whether one more press leaves the wand running.
- Mind Blast becomes rank 2 at 16: does Solo Main still move past it? (A Forever bug report says a rank-2+ first step can stick.)
- Whether Key Plans follows the bar page when you press the bar's arrows.
- That a heal key with an enemy selected heals whoever that enemy is attacking (you, when solo), not the enemy.
- Shadow: whether Shadowform swaps the main bar to a bar of its own. If it does, the solo page's keys need copying onto it.
- Discipline: Penance (4 on page 1) with nothing selected heals you.
- Group Heal (6 on page 2) from 30: Prayer of Healing reaches your selected friend's party, or yours with nobody selected.

Sources: the Wowhead Forever priest guides above (Holy leveling modified 2026-12-09, Holy talents 2026-12-17, Discipline leveling 2026-11-18, Discipline talents 2026-11-23; read 2026-12-22; all three leveling guides, and the rotation and level 30 pages for each, read 2026-12-27 for the build keys and the level 30 changes; the three talent build pages read 2026-12-28 for the dungeon builds), Wowhead Forever spell tooltips and talent data (read 2026-12-24), and warcraft.wiki.gg's Priest abilities (Forever) page.
