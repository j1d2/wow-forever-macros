# Warrior key plan

Back to [all classes](../README.md#classes). The macros themselves: [classes/warrior](../classes/warrior/README.md).

A warrior gets a lot of buttons fast. This plan fits a leveling warrior, solo and tank, onto **13 keys with no Shift or Ctrl**: 1 to 6 and the key left of 1, plus Q, E, R, T, F and G, next to W A S D. The most-pressed abilities get the easiest keys, and a few one-button macros do the work of several keys.

The macros are new and **not tested in game yet**. Each one's page says when it has been.

## Your keys, easiest first

The plan assumes you move with W A S D. Keys in the order they're easiest to press:

| Group | Keys | Gets |
| --- | --- | --- |
| Most used | 2, 3, 4 | What you press all fight |
| Next | 1, E, F | Every pack, or fast reactions |
| Least used | Q, R, G, 5 | Now and then |

If other keys are easier for you, keep the order of the abilities and move them to your keys.

## Playing alone

**Protection with a shield is the usual pick for questing until about 35 to 40.** You kill a little slower than Arms or Fury, but you sit down to eat far less.

- **Until 25, use two stances.** Charge in Battle Stance, swap to Defensive Stance (Q), and fight there until the enemy is dead. Then swap back for the next Charge.
- **From 25, stay in Defensive Stance.** The Vanguard talent lets you Charge there.
- **Arms** stays in Battle Stance, and from 36 swaps to Berserker Stance just for Whirlwind.
- **Fury** uses Battle Stance too. From 36, fight two or more in Berserker Stance, and stay there for the fight: a swap keeps only 10 rage until about 59.

Playbook's **How to Play** screen has the steps, with your keys: pick "Solo: leveling".

## Stances switch your keys for you

When you change stance, the game swaps your **main action bar** (the bar keys 1 to 5 sit on) to that stance's own bar. So keys 1 to 5 can do solo damage in Battle Stance and tanking in Defensive Stance (and burst in Berserker Stance, for Arms and Fury from 30), and you never touch the bar's page arrows. Stay on bar page 1: on another page, the stance bar doesn't take over.

Keys on your other bars (Q, E, R, F, G here) stay the same in every stance, so this plan gives them jobs you want in both.

If the stance bar doesn't flip in Forever, use bar page 1 for solo and page 2 for tanking with the bar's arrows instead. Every macro here works either way.

Defensive Stance, Sunder Armor and Taunt come from the warrior's level 10 class quest. Your class trainer starts it.

## The plan

The key table lives on the warrior page, made from `classes/warrior/keys.txt`, so it can't drift from the macros: [Key plan: 13 keys, no modifiers](../classes/warrior/README.md#key-plan-13-keys-no-modifiers). Playbook's **Key Plans** screen shows the same plan on a keyboard, and you can change any key there.

Keys 1 and 5 are free in Battle Stance until 20, when Victory Rush (1) and Cleave (5) take them. Retaliation (20) is on 6 there, and Shield Wall (28) is on `. Execute (24) has no key; add it in Key Plans if you like.

### How to use each macro

- **Solo Main (Battle Stance).** Spam it. Out of combat it Charges. Then it casts Rend once on each new target, and waits for Overpower, which lights up after the enemy dodges. While it waits, your weapon keeps swinging: use Heroic Strike (3) when rage is high.
- **Victory Rush (Battle Stance 1, from 20).** Lights up for 20 seconds after a kill: a free hit that heals you. Press it on the next enemy. It has its own key because a line for it inside Solo Main left that button stuck (seen in game).
- **Tank Main (Defensive Stance).** Spam it. It uses Sunder Armor, which makes a lot of threat (it does no damage). From 16 it also raises Shield Block whenever it's ready; Shield Block costs no global cooldown, so it goes on the same press as Sunder. Pull with Solo Main's Charge in Battle Stance, then swap.
- **Revenge Block (Defensive Stance 3, from 14).** Keep pressing it. It raises Shield Block when that's ready (from 16, with a shield on), then uses Revenge, which lights up for a few seconds after you block, dodge or parry. From 25, with the Vanguard talent, it also Charges before the fight when you're alone.
- **Taunt Rush (Defensive Stance 1).** Taunt in a group. From 20, when you're alone, it's Victory Rush, which works in every stance.
- **Rage Dump (Defensive Stance).** Heroic Strike, and Cleave from 20 (most dungeon pulls are packs). Only when rage is about 30 or more.
- **Thunder Shout.** At the start of every pack. From 14, press it twice: Thunder Clap, then Demoralizing Shout. Both cut the enemies' damage. Wowhead's leveling guide calls them some of the most rage-efficient things you can do on a pack.
- **Bloodrage Shout.** Before a pull, press it twice: Bloodrage, then Battle Shout. One press isn't enough, as Bloodrage's rage arrives a moment later (tested in game).
- **Stance Swap.** Battle Stance to Defensive Stance and back.
- **Ham Challenge (R, Protection).** Hamstring, for an enemy that runs. It only works in Battle Stance, so from 26 the same key is Challenging Shout in Defensive Stance: every enemy within 10 yards attacks you for 6 seconds. It has a 10 minute cooldown, so keep it for when several enemies are loose.

Playbook (the addon) puts these on your character, and **upgrades Tank Main, Thunder Shout and Rage Dump in place** as you level: when you've trained the new spell, the macro shows Update, and one click rewrites it on the same key.

## How to play each role

Playbook's **How to Play** screen has short steps for each build: tank, damage in a dungeon, and solo. The same steps are on the [warrior page](../classes/warrior/README.md#how-to-play).

## Warrior basics the plan is built on

- **Rage comes from hitting and being hit,** so you start each fight with little. Bloodrage gives some before a pull.
- **Heroic Strike replaces your next swing,** and that swing then gives no rage. So it costs more than it shows. Press it only when rage is high (about 30 or more). A macro can't see your rage, so it's never inside the spam buttons.
- **Overpower** only works for a few seconds after the enemy dodges, and only in Battle Stance.
- **Charge** works only out of combat and from 8 to 25 yards away. Too close, and the macro's next line starts the fight instead.
- **One press, one ability on the global cooldown.** Abilities off the global cooldown, such as Bloodrage and Shield Block, can share the press.
- **Execute** (24) is strong at low health, but Wowhead's Arms leveling guide says it's usually better to save the rage for the next mob while leveling.

## Trainer

Playbook's **Trainer** screen lists what to buy at each level, rank by rank, with train or skip and why. It opens at your level. The same list is on the [warrior page](../classes/warrior/README.md#trainer). In short: buy everything your keys and macros use, plus Tactical Mastery (14), Disarm (18), Retaliation (20), and Challenging Shout (26) and Shield Wall (28) for emergencies. Intimidating Shout (22) is for getting away when you're alone: never use it in a dungeon. Skip the Berserker Stance spells (Arms and Fury buy theirs), Mocking Blow and Slam while you level as a shield tank.

## Talents

Wowhead's Forever guides suggest leveling as **Protection to about level 35 to 40**, even if you want Arms or Fury later, because Forever made Protection strong for leveling. It gets much stronger with Revenge at 14 and Shield Block at 16. The first talents to aim for: Shield Specialization, Improved Revenge and Master of Defense.

Playbook's **Talents** screen has the full order, point by point, with why each talent is there. It also has an **Arms** plan (a two-handed weapon) and a **Fury** plan (two weapons), each from Wowhead's leveling guide for that tree: pick one in the build list, and the Trainer and **Key Plans** screens follow it. The same list is on the [warrior page](../classes/warrior/README.md#talent-plan).

Arms and Fury keep the same 1 to 5 in Defensive Stance, so tanking stays the same. In Battle Stance, key 3 holds Heroic Strike until 40, then an Update makes it Mortal Strike (Arms) or Bloodthirst (Fury), pressed whenever it's ready; Cleave on 5 stays your rage dump for packs. Key 1 is Victory Rush, as in the Protection plan. Two talents from about 25 are used every 15 seconds: Spearing Strike (Arms, an Update on key 4 of Battle Stance in place of Thunder Shout) gives you 15 rage; Reckless Swings (Fury, key 4 of Berserker Stance, so from 30; until then, or to use it in Battle Stance too, put it on a spare key) gives rage for a quarter of your base health (your health without gear), so only above 30% health.

- **Arms:** G is Sweeping Strikes from about 32, for packs, in Battle Stance only. R is Hamstring until Improved Slam at about 39, then Slam.
- **Fury:** R is Hamstring until 24, then Execute. G is Death Wish from about 30, for a hard mob or two at once, in any stance.
- **Tauren:** War Stomp loses its key in both builds. Click it from the spellbook in an emergency, or swap it back in Key Plans.

**Berserker Stance** (from 30) gives Arms and Fury a third set of 1 to 5. You crit 3% more there, but take 10% more damage.

Whirlwind (36) goes on 2. The macro on 3 is the same as in Battle Stance. Victory Rush (1) and Cleave (5) are the same as in Battle Stance too. Key 4 is Intercept for Arms and Reckless Swings for Fury. Recklessness (50) has no key while leveling as Arms; put it on a spare one in Key Plans. Every key is on the [warrior page](../classes/warrior/README.md#key-plan-13-keys-no-modifiers).

- **Stance Dance (Q)** takes the place of Stance Swap. With a shield on, it goes to Defensive Stance and back, as before. Without one, it goes from Battle to Berserker Stance and back.
- **Interrupt (E)** is Shield Bash until 38. Then it's Pummel in Berserker Stance, or Shield Bash with a shield on. In Battle Stance without a shield, the first press swaps to Berserker Stance and the second is Pummel. In Defensive Stance it needs a shield.
- **Arms visits.** Charge, Rend, Overpower and Sweeping Strikes need Battle Stance, so fight there. On a pack: Sweeping Strikes, Q, Whirlwind, then Q back. Improved Tactical Mastery (about 19) lets you keep 25 rage in the swap, just what Whirlwind costs.
- **Fury moves in later.** Until Whirlwind (36), Battle Stance is home: Solo Main's Rend and Overpower are there. From 36, and more so with Bloodthirst at 40, open with Charge in Battle Stance, then swap and stay. You keep only 10 rage in a swap until about 59, so don't swap back and forth for one attack.
- Thunder Clap doesn't work in Berserker Stance, so Thunder Shout has no key there. Arms has it on 4 of Defensive Stance only from 25.

### Dungeon builds

The same build list has one dungeon build per tree, each from Wowhead's Forever talent pages. They keep the keys above, except where it says so.

- **Protection, for tanking dungeons.** Close to the leveling plan, so there's no hurry to switch. It skips Improved Bloodrage, Booming Voice, Piercing Howl and Blood Craze for more dodge, parry and rage. On a pack, Thunder Shout (4) first, then Tank Main (2) and Revenge (3) whenever it lights up. **Shield Slam** (40) takes over T from Disarm in both Protection plans: press it right after Revenge.
- **Arms, for dungeons and raids.** Sweeping Strikes comes at 30. Key 5 in Battle Stance is **Execute** from 24: in a group, use it on every enemy under 20% health. Key 1 is Cleave. In Berserker Stance, 1 is Cleave and 5 is Recklessness (50). Spearing Strike (47) is on T. Victory Rush and Reckless Swings (58) have no key; put them on spare ones in Key Plans. On a pack, stop pressing Cleave a few seconds before Sweeping Strikes is ready, so you have the rage for it.
- **Fury, for dungeons.** The same keys as the leveling plan. Save Death Wish (G) for a big pack, or for the last 20% of a boss. The points go into Fury first, so Bloodthirst still comes at 40: Wowhead's order starts with Arms and would make you wait until 54.

For **raids**, Wowhead's Protection build takes 3 more points of Anticipation instead of Improved Thunder Clap, and its Fury build takes Improved Berserker Rage 2/2 and Spearing Strike instead of Lingering Rage and 2 points of Enrage. Wowhead has no AoE farming build for the warrior, so Playbook has none.

- [Protection leveling guide](https://www.wowhead.com/forever/guide/classes/warrior/protection/tank-leveling-tips)
- [Protection talent builds](https://www.wowhead.com/forever/guide/classes/warrior/protection/talent-builds-pve-tank)
- [Protection rotation](https://www.wowhead.com/forever/guide/classes/warrior/protection/rotation-cooldowns-pve-tank)
- [Arms leveling guide](https://www.wowhead.com/forever/guide/classes/warrior/arms/dps-leveling-tips)
- [Fury leveling guide](https://www.wowhead.com/forever/guide/classes/warrior/fury/dps-leveling-tips)
- [Arms talent builds](https://www.wowhead.com/forever/guide/classes/warrior/arms/talent-builds-pve-dps) and [rotation](https://www.wowhead.com/forever/guide/classes/warrior/arms/rotation-cooldowns-pve-dps)
- [Fury talent builds](https://www.wowhead.com/forever/guide/classes/warrior/fury/talent-builds-pve-dps) and [rotation](https://www.wowhead.com/forever/guide/classes/warrior/fury/rotation-cooldowns-pve-dps)

## Still to check in game

- Charge from too close: does Rend, the next line, go off on the same press? (A line waiting on its cooldown lets the next one cast. A spell that's dark until something happens stops it: seen in game with Victory Rush, and with Revenge.)
- Each castsequence moves past Rend, including on a mob immune to bleeding.
- Whether Bloodrage puts you in combat. If it does, Charge first, then Bloodrage Shout.
- From 16: when Sunder can't cast, whether Shield Block after it still does.
- Shield Block in Tank Main spends 10 rage each time it's ready. Watch for running short of rage.
- On a long solo fight, Rend can run out before the next Overpower. Switching target and back restarts the sequence.
- Revenge Block with less than 10 rage: Shield Block can't be paid for. Does Revenge (5 rage) still go off?
- Revenge Block and Charge in Defensive Stance from 25, with Vanguard.
- Taunt Rush: Taunt in a group, Victory Rush alone after a kill, in Defensive Stance.
- Ham Challenge from 26: Challenging Shout in Defensive Stance, Hamstring in Battle Stance.
- Retaliation stays on after you go back to Defensive Stance (Method's guide says it does).
- The stance bar flips keys 1 to 5 in Forever as it does in other versions, in Berserker Stance too.
- Stance Dance and Interrupt pick the right line with a shield on, with a two-hander and with two weapons.
- Arms: Sweeping Strikes, swap, Whirlwind. Is there enough rage left?
- Interrupt (E) in Defensive Stance with no shield, from 38: nothing happens and you stay in Defensive Stance.
- Arms and Fury, tauren: G is Sweeping Strikes or Death Wish, not War Stomp.

Sources: the Wowhead Forever warrior guides above (Protection modified 2026-11-06, Arms 2026-12-13, Fury 2026-12-19; read 2026-12-21 and 2026-12-22; the Arms and Fury guides and rotation pages read 2026-12-27 for the build keys; all three talent build pages read 2026-12-28 for the dungeon builds), spell tooltips and the trainer's spell list on Wowhead Forever (read 2026-12-24; Revenge is level 14 there, as on warcraft.wiki.gg), and Blizzard's Forever interface code (`ActionBarController.lua`, build 1.60.1.71542) for the stance bar.
