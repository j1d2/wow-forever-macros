-- Made by tools/macros.lua from classes/<class>/play.txt. Don't edit it; run
-- scripts/macro_checks.sh docs.
-- play: per class, roles { slug, label, keyRoles, builds, whens = { slug, label, goal, tips = { kind, name,
--   races, text } } }: kind is macro, spell, avoid or do
-- steps: per class, each different step once; roles share them, so don't change one in game
local _, ns = ...
ns = ns or {}
ns.Data = ns.Data or {}
local steps = {
    druid = {
        { kind = "macro", name = "druid/buffs", races = { }, text = "Mark of the Wild on each friend: select one, press it. It lasts an hour. With no friend selected it's Thorns on you." }, -- 1
        { kind = "spell", name = "Cat Form", races = { }, text = "From 20: your damage form. Shifting costs a lot of mana, so stay in it for the whole fight." }, -- 2
        { kind = "spell", name = "Bear Form", races = { }, text = "Until 20 you fight in this one: Maul, and from 16 Swipe on a pack. Groups need tanks, so you can offer to be one." }, -- 3
        { kind = "spell", name = "Prowl", races = { }, text = "From 20, before the fight: enemies hardly see you. Walk behind Skull while the tank pulls. No time? Leave it out." }, -- 4
        { kind = "do", name = "Give the tank 3 seconds", races = { }, text = "Let the tank hit everything first. Hit early, and the enemies turn to you." }, -- 5
        { kind = "do", name = "Hit Skull", races = { }, text = "Attack the marked enemy, or the tank's target. That's the one the tank holds best." }, -- 6
        { kind = "do", name = "Stand behind it", races = { }, text = "Shred only works from there. And some bosses hit everyone in front of them." }, -- 7
        { kind = "spell", name = "Rake", races = { }, text = "From 24, first, if it will live 6 seconds or more. Put it back when it runs out, not before." }, -- 8
        { kind = "spell", name = "Shred", races = { }, text = "From behind: your strongest way to get combo points. Best when Clearcasting shows (from 20): then it's free." }, -- 9
        { kind = "spell", name = "Claw", races = { }, text = "When you can't get behind it. Each hit gives a combo point, up to 5. You spend them all at once, on Rip or a Bite." }, -- 10
        { kind = "spell", name = "Rip", races = { }, text = "At 5 combo points, if it will live 6 seconds or more. A big bleed for 12 seconds. Not while the last one still runs." }, -- 11
        { kind = "spell", name = "Ferocious Bite", races = { }, text = "From 24, at 4 or 5 combo points, when it's nearly dead: all the damage comes at once." }, -- 12
        { kind = "spell", name = "Shifting Power", races = { }, text = "A talent, from about 40: gives you 40 energy for some of your mana. Wait until you're under 50 energy. Watch your mana." }, -- 13
        { kind = "spell", name = "Rake", races = { }, text = "From 24, on Skull first. Right after a Rip or a Bite, Tab: Rake each of the others once, if it will live 6 seconds." }, -- 14
        { kind = "spell", name = "Claw", races = { }, text = "Back on Skull, build your points with this in front of it. Behind it, use Shred: it hits harder." }, -- 15
        { kind = "do", name = "Points don't move", races = { }, text = "Combo points belong to one enemy. Rake or Claw another one, and they're lost. So spend them before you Tab." }, -- 16
        { kind = "spell", name = "Ferocious Bite", races = { }, text = "From 24, on Skull at 4 or 5 combo points. In a pack it often dies before Rip has done its work." }, -- 17
        { kind = "spell", name = "Rip", races = { }, text = "At 5 combo points, only on a strong one that will live a while. From 20 to 24 it's the only way to spend them." }, -- 18
        { kind = "spell", name = "Elune's Light", races = { "night-elf" }, text = "10% more crit chance for 15 seconds. For a boss, or a big pack. 3 minute wait." }, -- 19
        { kind = "macro", name = "druid/regrowth", races = { }, text = "From 12: someone is low, and the healer is busy? Click them, press it. It drops your form. Then shift back." }, -- 20
        { kind = "macro", name = "druid/rejuvenation", races = { }, text = "For someone who lost a little health. It's instant, and heals for 12 seconds." }, -- 21
        { kind = "spell", name = "Remove Curse", races = { }, text = "From 24, out of form: takes a curse off a friend. Cure Poison (from 14) does the same for a poison." }, -- 22
        { kind = "spell", name = "Innervate", races = { }, text = "From 40, on a healer who is low on mana: a lot comes back in 20 seconds. You leave your form for it. 6 minute wait." }, -- 23
        { kind = "do", name = "Walk to the tank", races = { }, text = "An enemy on you? Stop hitting and bring it to the tank. If you run away, the tank can't reach it." }, -- 24
        { kind = "spell", name = "Bear Form", races = { }, text = "Still being hit, or the tank is down? Much more health and armor. Growl takes an enemy off someone else." }, -- 25
        { kind = "spell", name = "Demoralizing Roar", races = { }, text = "In Bear Form, with two or more on you: they all hit softer for 30 seconds." }, -- 26
        { kind = "spell", name = "Bash", races = { }, text = "From 14, in Bear Form: stuns one enemy for 2 seconds or more, and stops its spell. It needs 10 rage. 1 minute wait." }, -- 27
        { kind = "spell", name = "Entangling Roots", races = { }, text = "From 8, out of form: holds one loose enemy in place. Works inside too. Damage can set it free." }, -- 28
        { kind = "spell", name = "Rebirth", races = { }, text = "From 20, out of form: brings a dead friend back in the fight. The healer or the tank. It uses a seed. 30 minute wait." }, -- 29
        { kind = "spell", name = "Wrath", races = { }, text = "Start with two, from 30 yards. Until 10, keep casting it until your mana is low, then hit with your weapon." }, -- 30
        { kind = "spell", name = "Moonfire", races = { }, text = "From 4, as it comes close: a hit, then damage over time. It's instant, so also good to be first on an enemy." }, -- 31
        { kind = "spell", name = "Bear Form", races = { }, text = "From 10, when it reaches you: more health and armor. It comes from a class quest, so do that right at 10." }, -- 32
        { kind = "spell", name = "Enrage", races = { }, text = "From 12, in Bear Form: 30 rage over 10 seconds. You have less armor while it lasts. 1 minute wait." }, -- 33
        { kind = "spell", name = "Demoralizing Roar", races = { }, text = "In Bear Form, on a strong enemy or on two: they hit softer for 30 seconds." }, -- 34
        { kind = "spell", name = "Maul", races = { }, text = "Your damage in Bear Form: 15 rage or less, and it goes out with your next swing. Press it until the enemy is dead." }, -- 35
        { kind = "macro", name = "druid/rejuvenation", races = { }, text = "From 4: on you, after the fight or when you're hurt. It drops your form, so heal first and shift later." }, -- 36
        { kind = "macro", name = "druid/buffs", races = { }, text = "With no friend selected it's Thorns on you: 10 minutes. Select yourself and it's Mark of the Wild: an hour." }, -- 37
        { kind = "spell", name = "Cat Form", races = { }, text = "From 20, by a class quest: the best form for one enemy, and you run faster in it. Shift before the fight." }, -- 38
        { kind = "spell", name = "Prowl", races = { }, text = "From 20: enemies hardly see you. Walk up behind one, or past those you don't need. For an easy one, leave it out." }, -- 39
        { kind = "spell", name = "Shred", races = { }, text = "Your first hit out of Prowl, on the same key. It only works from behind, so alone you mostly get one. Then go on with Rake or Claw." }, -- 40
        { kind = "spell", name = "Faerie Fire", races = { }, text = "Or bring it to you: from 18, before you shift, from 30 yards. It also takes away armor for 40 seconds." }, -- 41
        { kind = "spell", name = "Rake", races = { }, text = "From 24, first, if it will live 6 seconds or more. It's a bleed: damage over time. Again only when it has run out." }, -- 42
        { kind = "spell", name = "Claw", races = { }, text = "Your main button. Each hit gives a combo point, up to 5. When Clearcasting shows (from 20), the next one is free." }, -- 43
        { kind = "spell", name = "Rip", races = { }, text = "At 4 or 5 combo points, if it will live 6 seconds or more: a big bleed for 12 seconds." }, -- 44
        { kind = "spell", name = "Shifting Power", races = { }, text = "A talent, from about 40: mana into 40 energy, when you're under 50. Not every time: keep mana for your heals." }, -- 45
        { kind = "macro", name = "druid/regrowth", races = { }, text = "From 12, when you've lost a lot of health: you leave your form, and get a heal. Then shift back." }, -- 46
        { kind = "macro", name = "druid/rejuvenation", races = { }, text = "On yourself first, before you shift: it heals you for 12 seconds while you fight as a bear." }, -- 47
        { kind = "spell", name = "Bear Form", races = { }, text = "Then shift, and stay in it for the whole fight. Each shift costs a lot of mana." }, -- 48
        { kind = "spell", name = "Enrage", races = { }, text = "From 12, at the start: 30 rage over 10 seconds. You have less armor while it lasts." }, -- 49
        { kind = "spell", name = "Demoralizing Roar", races = { }, text = "Early: every enemy near you hits softer for 30 seconds." }, -- 50
        { kind = "spell", name = "Swipe", races = { }, text = "From 16, again and again: it hits 3 enemies near you. Until 16, and for the last one, use Maul." }, -- 51
        { kind = "spell", name = "Elune's Light", races = { "night-elf" }, text = "10% more crit chance for 15 seconds, to kill the first one sooner. 3 minute wait." }, -- 52
        { kind = "macro", name = "druid/healing-touch", races = { }, text = "Leave your form first, as this key does something else in it. A big heal, when nothing is hitting you." }, -- 53
        { kind = "do", name = "Mana comes back", races = { }, text = "It does that while you fight as a cat or a bear. So heal, shift, and go on. Drink only when you can't heal any more." }, -- 54
        { kind = "spell", name = "Read Leyline", races = { "skyborne-high-order" }, text = "Your health and mana come back faster for 15 seconds, twice as fast near a ley line. 2 minute wait." }, -- 55
        { kind = "do", name = "Keep your weapon new", races = { }, text = "A bear and a cat hit harder with a better weapon, even if you don't see it. It's your best upgrade." }, -- 56
        { kind = "do", name = "Eat cooked food", races = { }, text = "The food buff gives 5% more experience from kills." }, -- 57
        { kind = "spell", name = "Bash", races = { }, text = "From 14, in Bear Form: stuns one enemy for 2 seconds or more. Time for a heal, or a head start. It needs 10 rage." }, -- 58
        { kind = "spell", name = "Entangling Roots", races = { }, text = "From 8, out of form: holds one enemy in place. Walk away, or heal. Don't hit it, as damage can set it free." }, -- 59
        { kind = "spell", name = "Cat Form", races = { }, text = "From 20: a shift frees you from a root or a slow, and with Feral Swiftness you run 30% faster." }, -- 60
        { kind = "spell", name = "Travel Form", races = { }, text = "From 30, outside only: 40% faster. A shift into this one is cheap, and frees you from a root or a slow too." }, -- 61
        { kind = "spell", name = "Barkskin", races = { }, text = "From 44, in any form: 20% less damage from hits for 15 seconds, and they don't slow your heals. 1 minute wait." }, -- 62
        { kind = "do", name = "Run early", races = { }, text = "Run back the way you came, where the enemies are dead already. Not deeper in." }, -- 63
        { kind = "do", name = "Mark a target", races = { }, text = "Put Skull on the enemy that should die first: a healer or caster if there is one. The group hits that one." }, -- 64
        { kind = "macro", name = "druid/buffs-or-charge", races = { }, text = "With no friend selected it's Thorns on you: whatever hits you gets hurt. Lasts 10 minutes, so look before each pull." }, -- 65
        { kind = "spell", name = "Faerie Fire", races = { }, text = "From 18, before you shift: it hits one enemy from 30 yards, and the pack comes to you. Until then, use Wrath." }, -- 66
        { kind = "spell", name = "Bear Form", races = { }, text = "Then be a bear before they reach you. With the Furor talent you can get 10 rage. From 40, train Dire Bear Form: more armor." }, -- 67
        { kind = "macro", name = "druid/enrage-then-primal-bite", races = { }, text = "Until 40 it's Enrage (from 12): 30 rage over 10 seconds, but less armor. Press it as they run to you. From 40 it's Primal Bite." }, -- 68
        { kind = "do", name = "Use a corner", races = { }, text = "Casters stay back and shoot. Step behind a corner, and they have to walk up to you." }, -- 69
        { kind = "spell", name = "Demoralizing Roar", races = { }, text = "First, once they're all close: every enemy near you hits softer for 30 seconds. Then put it back when it runs out." }, -- 70
        { kind = "spell", name = "Swipe", races = { }, text = "From 16, your main button: it hits 3 enemies near you. More than 3? Tab to one that got no hits yet." }, -- 71
        { kind = "spell", name = "Primal Bite", races = { }, text = "A talent, from 40: big threat, every 6 seconds. Use it on the enemy you're about to lose." }, -- 72
        { kind = "spell", name = "Maul", races = { }, text = "Until 16: Tab, and give each enemy one. After that, only above about 50 rage, so there's enough for Swipe." }, -- 73
        { kind = "spell", name = "Growl", races = { }, text = "For an enemy that's hitting someone else. It does nothing to one that's already on you. Ready again after 8 seconds." }, -- 74
        { kind = "spell", name = "Feral Charge", races = { }, text = "A talent, from 20: a caster that stays back. From 8 to 25 yards you charge it, hold it and stop its spell." }, -- 75
        { kind = "do", name = "Watch the group", races = { }, text = "Look at who the enemies face, not only at your target. A loose one often runs to the healer." }, -- 76
        { kind = "spell", name = "Primal Bite", races = { }, text = "A talent, from 40: whenever it's ready, before anything else. Always keep enough rage for it." }, -- 77
        { kind = "spell", name = "Lacerate", races = { }, text = "A talent, from 25: a bleed (damage over time) with big threat. Up to 5 on the boss, and don't let them run out." }, -- 78
        { kind = "spell", name = "Maul", races = { }, text = "Your main hit until 25. After that, only above about 35 rage. It goes out with your next swing." }, -- 79
        { kind = "spell", name = "Demoralizing Roar", races = { }, text = "Keep it on the boss: it hits softer. It lasts 30 seconds." }, -- 80
        { kind = "spell", name = "Barkskin", races = { }, text = "From 44, and it works in Bear Form: 20% less damage from hits for 15 seconds. Just before the big ones. 1 minute wait." }, -- 81
        { kind = "do", name = "Turn it around", races = { }, text = "Face the boss away from the group. Some hit everyone in front of them." }, -- 82
        { kind = "spell", name = "Elune's Light", races = { "night-elf" }, text = "10% more crit chance for 15 seconds. More damage is more threat. 3 minute wait." }, -- 83
        { kind = "spell", name = "Growl", races = { }, text = "One loose enemy: Growl at it, then hit it so it stays. Ready again after 8 seconds." }, -- 84
        { kind = "spell", name = "Challenging Roar", races = { }, text = "From 28, many loose enemies: all near you attack you for 6 seconds. Swipe them while it lasts. 10 minute wait." }, -- 85
        { kind = "spell", name = "Frenzied Regeneration", races = { }, text = "From 36: your rage turns into health for 10 seconds, so have some first. Don't wait until you're nearly dead. 3 minute wait." }, -- 86
        { kind = "spell", name = "Bash", races = { }, text = "From 14, a caster next to you: stuns it for 2 seconds or more, and stops its spell. It needs 10 rage. 1 minute wait." }, -- 87
        { kind = "spell", name = "Swipe", races = { }, text = "More enemies than you meant to pull? Stand in the middle and keep pressing it, so they all stay on you." }, -- 88
        { kind = "avoid", name = "Regrowth", races = { }, text = "Not while they hit you: until 36 it drops Bear Form, and your armor goes with it. Healing you is the healer's job now." }, -- 89
        { kind = "macro", name = "druid/regrowth-or-frenzied", races = { }, text = "From 12: heal yourself when nothing is on you. It drops Bear Form by itself. The healer keeps more mana that way." }, -- 90
        { kind = "macro", name = "druid/rejuvenation-or-barkskin", races = { }, text = "A little hurt? This is cheaper: it heals over 12 seconds, while you walk to the next pull." }, -- 91
        { kind = "macro", name = "druid/buffs-or-charge", races = { }, text = "Select a friend, then press it: Mark of the Wild, for an hour. Do everyone once, and anyone who came back to life." }, -- 92
        { kind = "spell", name = "Innervate", races = { }, text = "From 40, on the healer: a lot of mana back in 20 seconds. Not while you tank, as you must leave Bear Form. 6 minute wait." }, -- 93
        { kind = "do", name = "Look at the healer's mana", races = { }, text = "Wait until the healer has enough. A pull with no heals is how groups die." }, -- 94
        { kind = "macro", name = "druid/enrage-then-primal-bite", races = { }, text = "From 12, in Bear Form, it's Enrage: 30 rage over 10 seconds. You have less armor while it lasts." }, -- 95
        { kind = "macro", name = "druid/rejuvenation-or-barkskin", races = { }, text = "From 4: on you, after the fight or when you're hurt. It drops your form, so heal first and shift later." }, -- 96
        { kind = "macro", name = "druid/buffs-or-charge", races = { }, text = "With no friend selected it's Thorns on you: 10 minutes. Select yourself and it's Mark of the Wild: an hour." }, -- 97
        { kind = "macro", name = "druid/regrowth-or-frenzied", races = { }, text = "From 12, when you've lost a lot of health: you leave Cat Form, and get a heal. A bear in a fight gets Frenzied Regeneration from 36." }, -- 98
        { kind = "macro", name = "druid/rejuvenation-or-barkskin", races = { }, text = "On yourself first, before you shift: it heals you for 12 seconds while you fight as a bear." }, -- 99
        { kind = "macro", name = "druid/enrage-then-primal-bite", races = { }, text = "Until 40 it's Enrage, for rage at the start. From 40 it's Primal Bite: a hard hit, whenever it's ready." }, -- 100
        { kind = "spell", name = "Barkskin", races = { }, text = "From 44, as a bear in a fight: 20% less damage from hits for 15 seconds. In another form this key heals. 1 minute wait." }, -- 101
        { kind = "macro", name = "druid/buffs-or-hurricane", races = { }, text = "Out of a fight: select a friend, press it: Mark of the Wild, for an hour. With no friend selected it's Thorns on you." }, -- 102
        { kind = "spell", name = "Moonkin Form", races = { }, text = "A talent, from 40: turn it on and stay in it. 10% more damage, and more crits for your party, but you can't heal in it." }, -- 103
        { kind = "spell", name = "Insect Swarm", races = { }, text = "A talent, from 25: first. Damage over time, and the enemy misses more. Put it back when it runs out, not before." }, -- 104
        { kind = "spell", name = "Moonfire", races = { }, text = "Second: a hit, then damage over time. It costs a lot of mana, so leave it out on an enemy that's nearly dead." }, -- 105
        { kind = "spell", name = "Wrath", races = { }, text = "Your main spell, again and again. From about 33 (Eclipse), one Wrath makes your next two Starfires faster." }, -- 106
        { kind = "spell", name = "Starfire", races = { }, text = "From about 33: two after each Wrath, then Wrath again. Before Eclipse it's too slow, so leave it alone." }, -- 107
        { kind = "do", name = "Clearcasting", races = { }, text = "From 20, when it shows, your next spell is free. Wrath doesn't use it up, so spend it on Starfire or Moonfire." }, -- 108
        { kind = "spell", name = "Elune's Light", races = { "night-elf" }, text = "10% more crit chance for 15 seconds. Best on a boss. 3 minute wait." }, -- 109
        { kind = "spell", name = "Insect Swarm", races = { }, text = "A talent, from 25: on each enemy that will live a while. One enemy at a time: this, then Moonfire, then Tab." }, -- 110
        { kind = "spell", name = "Moonfire", races = { }, text = "After Insect Swarm on the same enemy. Low on mana? Then only on Skull." }, -- 111
        { kind = "spell", name = "Wrath", races = { }, text = "Then stay on Skull with this, or with one Wrath and two Starfires from about 33." }, -- 112
        { kind = "spell", name = "Hurricane", races = { }, text = "From 40, only in a fight: for 4 or more, once the tank has them. Stand still for its 10 seconds." }, -- 113
        { kind = "do", name = "Free Hurricane", races = { }, text = "It costs a lot of mana. Best when Clearcasting shows: then it's free." }, -- 114
        { kind = "macro", name = "druid/rejuvenation", races = { }, text = "Someone is hurt, and the healer is busy? Click them, press it. Instant, and it heals for 12 seconds or more." }, -- 115
        { kind = "macro", name = "druid/regrowth", races = { }, text = "From 12, for someone who is low: 2 seconds. Both heals drop Moonkin Form, so turn it back on after." }, -- 116
        { kind = "spell", name = "Entangling Roots", races = { }, text = "From 8: holds a caster or a runner away from the fight. Works inside too. Tell the group: damage can set it free." }, -- 117
        { kind = "spell", name = "Remove Curse", races = { }, text = "From 24: takes a curse off a friend. Cure Poison (from 14) does the same for a poison. Click the friend first." }, -- 118
        { kind = "spell", name = "Rebirth", races = { }, text = "From 20: brings a dead friend back in the fight. The healer or the tank. It uses a seed. 30 minute wait." }, -- 119
        { kind = "spell", name = "Wrath", races = { }, text = "Low? Cast only this. The Starlight Wrath talent makes it cost half, so it keeps you going." }, -- 120
        { kind = "spell", name = "Innervate", races = { }, text = "From 40: on yourself when you're nearly out, or on the healer if they need it more. 20 seconds. 6 minute wait." }, -- 121
        { kind = "do", name = "Drink between pulls", races = { }, text = "Whenever you're not near full. Say so in chat, and the tank will wait. Fill your bags with water before you go in." }, -- 122
        { kind = "do", name = "Walk to the tank", races = { }, text = "An enemy on you? Stop casting and bring it to the tank. If you run away, the tank can't reach it." }, -- 123
        { kind = "spell", name = "Entangling Roots", races = { }, text = "The tank is busy? Hold it with this, then step away from it. Don't hit it." }, -- 124
        { kind = "spell", name = "War Stomp", races = { "tauren" }, text = "Enemies on you? It stuns up to 5 near you for 2 seconds. Time for the tank to get them. 1.5 minute wait." }, -- 125
        { kind = "macro", name = "druid/bear-then-moonkin", races = { }, text = "Until 40 it's Bear Form: more health and armor while you wait for help. From 40, stay in Moonkin: more armor too." }, -- 126
        { kind = "spell", name = "Barkskin", races = { }, text = "From 44, in any form: 20% less damage from hits for 15 seconds, and they don't slow your spells. 1 minute wait." }, -- 127
        { kind = "macro", name = "druid/regrowth", races = { }, text = "Is the healer down? Heal the tank with this. If the tank lives, the group lives." }, -- 128
        { kind = "macro", name = "druid/buffs-or-hurricane", races = { }, text = "With no friend selected it's Thorns on you: 10 minutes. Select yourself and it's Mark of the Wild: an hour." }, -- 129
        { kind = "macro", name = "druid/rejuvenation", races = { }, text = "A strong enemy? Put this on yourself first. In Moonkin Form it drops the form, so heal before you shift." }, -- 130
        { kind = "spell", name = "Moonkin Form", races = { }, text = "A talent, from 40: more damage and armor, but you can't heal in it. Until then, stay out of forms for one enemy." }, -- 131
        { kind = "do", name = "Start from far away", races = { }, text = "Your spells reach 30 yards, and more with Nature's Reach (from about 24). Each step it walks is time for you to cast." }, -- 132
        { kind = "spell", name = "Wrath", races = { }, text = "First, from as far as you can. Is someone else after the same enemy? Start with Moonfire instead: it's instant." }, -- 133
        { kind = "spell", name = "Entangling Roots", races = { }, text = "From 8, as it comes: it's stuck, and you can cast in peace. If it gets free, stop your spell and root it again." }, -- 134
        { kind = "spell", name = "Insect Swarm", races = { }, text = "A talent, from 25: damage over time, and the enemy misses more. Not on one that's nearly dead." }, -- 135
        { kind = "spell", name = "Moonfire", races = { }, text = "From 4: a hit, then damage over time. Put it back when it runs out, if the enemy will live long enough." }, -- 136
        { kind = "spell", name = "Starfire", races = { }, text = "From about 33 (Eclipse): one Wrath, then two of these, and again. Before that it's too slow: use Wrath all the time." }, -- 137
        { kind = "macro", name = "druid/regrowth", races = { }, text = "From 12, when you're low. Root the enemy first, so nothing slows the heal." }, -- 138
        { kind = "spell", name = "Elune's Light", races = { "night-elf" }, text = "10% more crit chance for 15 seconds. For a strong enemy. 3 minute wait." }, -- 139
        { kind = "macro", name = "druid/regrowth", races = { }, text = "From 12, on yourself, just before you start. It goes on healing for 21 seconds or more." }, -- 140
        { kind = "spell", name = "Moonfire", races = { }, text = "On each one: Insect Swarm first (from 25), then this, then Tab. It's fine that they hit you: Thorns hurts them." }, -- 141
        { kind = "macro", name = "druid/rejuvenation", races = { }, text = "On yourself, as they reach you." }, -- 142
        { kind = "macro", name = "druid/bear-then-moonkin", races = { }, text = "Now it's Bear Form: go in and stay until they're dead. Your mana comes back while you fight." }, -- 143
        { kind = "spell", name = "Demoralizing Roar", races = { }, text = "In Bear Form: they all hit softer for 30 seconds." }, -- 144
        { kind = "spell", name = "Swipe", races = { }, text = "From 16, in Bear Form: hits 3 enemies near you. Press it until they're dead. Until 16, use Maul." }, -- 145
        { kind = "macro", name = "druid/regrowth", races = { }, text = "On yourself, before the fight, and Rejuvenation too. Both would drop Moonkin Form later on." }, -- 146
        { kind = "spell", name = "Moonkin Form", races = { }, text = "Then this, before you hit anything: more damage, and a lot more armor." }, -- 147
        { kind = "spell", name = "Insect Swarm", races = { }, text = "On each one that will live a while: this, then Moonfire, then Tab to the next." }, -- 148
        { kind = "spell", name = "Hurricane", races = { }, text = "Four or more: once they're close together. Stand still for its 10 seconds. It costs a lot of mana." }, -- 149
        { kind = "spell", name = "Wrath", races = { }, text = "Fewer than four: kill them one by one, with one Wrath and two Starfires." }, -- 150
        { kind = "macro", name = "druid/healing-touch", races = { }, text = "A big heal, when nothing is hitting you. Then drink, so you start with both bars full." }, -- 151
        { kind = "do", name = "Drink at half mana", races = { }, text = "With no mana you can't root or heal. Always carry water." }, -- 152
        { kind = "do", name = "Get a caster's weapon", races = { }, text = "From level 10 some weapons have spell damage on them. That's your best upgrade: a staff, a dagger or a mace." }, -- 153
        { kind = "spell", name = "Entangling Roots", races = { }, text = "First: it can't follow you. Don't hit it, as damage can set it free." }, -- 154
        { kind = "spell", name = "War Stomp", races = { "tauren" }, text = "Two or more on you? It stuns up to 5 near you for 2 seconds. Time to walk off. 1.5 minute wait." }, -- 155
        { kind = "macro", name = "druid/rejuvenation", races = { }, text = "On yourself while you run: it's instant." }, -- 156
        { kind = "spell", name = "Travel Form", races = { }, text = "From 30, outside only: 40% faster. The shift also frees you from a root or a slow." }, -- 157
        { kind = "do", name = "Drink a health potion", races = { }, text = "Always carry some. It works even when you have no mana left." }, -- 158
        { kind = "do", name = "Select the tank", races = { }, text = "Click the tank's party frame once, and leave it selected. All your heal keys then go to the tank." }, -- 159
        { kind = "macro", name = "druid/buffs", races = { }, text = "Mark of the Wild on everyone: select a friend, press it. It lasts an hour. With no friend selected it's Thorns on you." }, -- 160
        { kind = "do", name = "Thorns on the tank", races = { }, text = "From 6: enemies that hit the tank get hurt, for 10 minutes. Your Buffs key can't do this: cast it from your spellbook." }, -- 161
        { kind = "macro", name = "druid/rejuvenation", races = { }, text = "On the tank as the pull starts. It heals for 12 seconds or more while you do something else." }, -- 162
        { kind = "macro", name = "druid/rejuvenation", races = { }, text = "Keep it on the tank all fight. It has no cast time, so it works on the move too." }, -- 163
        { kind = "macro", name = "druid/regrowth", races = { }, text = "From 12, when the tank has lost a good part. A heal in 2 seconds, and then more for 21 seconds." }, -- 164
        { kind = "macro", name = "druid/healing-touch", races = { }, text = "Your main heal until 12. After that: the tank is low, and Regrowth is still working. It's slow, so start early." }, -- 165
        { kind = "spell", name = "Swiftmend", races = { }, text = "A talent, from 30: the tank drops fast? A big heal at once. The tank must have your Rejuvenation or Regrowth on." }, -- 166
        { kind = "do", name = "Let them run out", races = { }, text = "From 26 (Bloom) both give one more heal when they end. So put them back after that, not before." }, -- 167
        { kind = "do", name = "Stop a heal you don't need", races = { }, text = "Is the tank full before your cast ends? Take a step: the cast stops, and you keep the mana." }, -- 168
        { kind = "do", name = "Click who you heal", races = { }, text = "Click the hurt player's frame, heal, then click the tank's frame again." }, -- 169
        { kind = "macro", name = "druid/rejuvenation", races = { }, text = "For someone who lost a little health. It's often all they need. Put it on each one who is hurt." }, -- 170
        { kind = "macro", name = "druid/regrowth", races = { }, text = "From 12, for someone who is low. Then go back to the tank." }, -- 171
        { kind = "spell", name = "Swiftmend", races = { }, text = "A talent, from 30, for someone about to die: Rejuvenation, then this right after it. Ready again after 15 seconds." }, -- 172
        { kind = "spell", name = "Wild Growth", races = { }, text = "A talent, from 45: three or more hurt? It heals the whole party for 7 seconds. Stand still while you cast it." }, -- 173
        { kind = "spell", name = "Remove Curse", races = { }, text = "From 24: takes a curse off a friend. For poison: Cure Poison from 14, or Abolish Poison from 26, which keeps curing." }, -- 174
        { kind = "do", name = "Stop casting for 5 seconds", races = { }, text = "That's when your mana starts to come back. From about 22, with Reflection, half of it comes back while you cast, too." }, -- 175
        { kind = "spell", name = "Wrath", races = { }, text = "Plenty of mana? Help to kill Skull. Your first talent makes it cost half. Look at the party frames between casts." }, -- 176
        { kind = "do", name = "Clearcasting", races = { }, text = "From 20, when it shows, your next heal is free. Spend it on Regrowth or Healing Touch. Wrath doesn't use it up." }, -- 177
        { kind = "spell", name = "Innervate", races = { }, text = "From 40: on yourself, or another healer, when mana gets low. A lot comes back in 20 seconds. 6 minute wait." }, -- 178
        { kind = "macro", name = "druid/tranquility-then-swift-heal", races = { }, text = "From 35: Healing Touch at once, every 3 minutes. From 30 to 35: Tranquility, when all are low. Stand still for it." }, -- 179
        { kind = "do", name = "Who to save first", races = { }, text = "The tank, then yourself, then the others. With no tank or no healer, everyone dies." }, -- 180
        { kind = "do", name = "Walk to the tank", races = { }, text = "An enemy on you? Bring it to the tank. If you run away, the tank can't reach it." }, -- 181
        { kind = "spell", name = "Entangling Roots", races = { }, text = "From 8: holds one enemy away from the fight. Works inside too. Tell the group: damage can set it free." }, -- 182
        { kind = "spell", name = "Barkskin", races = { }, text = "From 44, when you're being hit: 20% less damage for 15 seconds, and hits don't slow your heals. 1 minute wait." }, -- 183
        { kind = "spell", name = "Rebirth", races = { }, text = "From 20: brings a dead friend back in the fight. The tank or a healer first. It uses a seed. 30 minute wait." }, -- 184
        { kind = "macro", name = "druid/rejuvenation", races = { }, text = "On yourself, just before you start. It heals you for 12 seconds or more, while you do damage." }, -- 185
        { kind = "do", name = "Start from far away", races = { }, text = "Your spells reach 30 yards. The enemy loses health while it walks to you." }, -- 186
        { kind = "spell", name = "Wrath", races = { }, text = "First, from as far as you can, and then all the time. Your first talent makes it faster, for half the mana." }, -- 187
        { kind = "spell", name = "Moonfire", races = { }, text = "From 4, as it comes close: a hit, then damage over time. Is someone else after the same enemy? Start with this." }, -- 188
        { kind = "spell", name = "Entangling Roots", races = { }, text = "From 8: it's stuck, so you can cast in peace. If it gets free, root it again." }, -- 189
        { kind = "macro", name = "druid/regrowth", races = { }, text = "From 12, when you've lost a lot of health. It goes on healing for 21 seconds." }, -- 190
        { kind = "macro", name = "druid/bear-then-swiftmend", races = { }, text = "Until 30 it's Bear Form: low on mana? Finish the enemy as a bear, with Maul. From 30 it's Swiftmend: a big heal at once." }, -- 191
        { kind = "spell", name = "Entangling Roots", races = { }, text = "From 8: on one of them, then step away from it. Leave it alone until the other is dead." }, -- 192
        { kind = "spell", name = "Moonfire", races = { }, text = "On each one that isn't held. Thorns does damage too, each time they hit you." }, -- 193
        { kind = "macro", name = "druid/rejuvenation", races = { }, text = "On yourself, the whole fight." }, -- 194
        { kind = "macro", name = "druid/bear-then-swiftmend", races = { }, text = "Until 30: Bear Form, when they're all on you. From 30: Swiftmend, a big heal at once after your Rejuvenation." }, -- 195
        { kind = "spell", name = "Demoralizing Roar", races = { }, text = "In Bear Form, until 30: they all hit softer for 30 seconds." }, -- 196
        { kind = "spell", name = "Swipe", races = { }, text = "From 16 until 30, in Bear Form: hits 3 enemies near you." }, -- 197
        { kind = "macro", name = "druid/tranquility-then-swift-heal", races = { }, text = "From 35, nearly dead: Healing Touch at once, every 3 minutes. From 30 to 35 it's Tranquility: a slower heal, so stand still." }, -- 198
        { kind = "macro", name = "druid/healing-touch", races = { }, text = "A big heal, when nothing is hitting you. When Clearcasting shows (from 20), it's free." }, -- 199
        { kind = "do", name = "Quest in another build", races = { }, text = "Feral and Balance kill much faster. From 40 a druid trainer sells a second set of talents, for 50 gold." }, -- 200
    },
    hunter = {
        { kind = "spell", name = "Aspect of the Hawk", races = { }, text = "From 10: stronger shots. Cheetah turns it off, so press it before each pull. From 25, in a fight, this key is Summon Hawk." }, -- 1
        { kind = "do", name = "Turn Growl off", races = { }, text = "Growl pulls enemies to your pet, but the tank needs them. Right-click Growl on the pet bar, and check that it's off." }, -- 2
        { kind = "do", name = "Pet on Passive", races = { }, text = "Also on the pet bar. Now it only attacks what you send it to, so it brings no extra enemies." }, -- 3
        { kind = "do", name = "Give the tank 3 seconds", races = { }, text = "Let the tank hit everything first. Shoot early, and the enemies turn to you." }, -- 4
        { kind = "do", name = "Hit Skull", races = { }, text = "Attack the marked enemy, or the tank's target. That's the one the tank holds best." }, -- 5
        { kind = "macro", name = "hunter/solo-main", races = { }, text = "From 6: marks the enemy and sends your pet, then stings and shoots. Keep pressing it. From 20, stand still for Aimed Shot." }, -- 6
        { kind = "spell", name = "Summon Hawk", races = { }, text = "A talent, from 25. When Solo Main shows Arcane Shot, press this first, until 2 hawks fly (18 seconds each). Then let it shoot." }, -- 7
        { kind = "do", name = "Mind the 8 yards", races = { }, text = "Your shots only work from 8 to 35 yards away. Too close? Take a few steps back." }, -- 8
        { kind = "macro", name = "hunter/pet", races = { }, text = "From 12, when your pet loses health: heals it for 5 seconds. Stand still, within 20 yards of it." }, -- 9
        { kind = "do", name = "Save your mana", races = { }, text = "Is it under 30% health? No more spells: Auto Shot or your weapon, and your pet, do the rest. Mana comes back after 5 seconds." }, -- 10
        { kind = "spell", name = "Bestial Wrath", races = { }, text = "A talent, from 40: your pet does 50% more damage for 18 seconds. Send your pet in first. 2 minute wait." }, -- 11
        { kind = "spell", name = "Rapid Fire", races = { }, text = "From 26: 40% faster shots for 15 seconds. From 40 it goes with Bestial Wrath. 5 minute wait, and 3 from about 55." }, -- 12
        { kind = "spell", name = "Serpent Sting", races = { }, text = "It lasts 15 seconds, and Solo Main is slow to put it back. So press this one when it's gone." }, -- 13
        { kind = "spell", name = "Blood Fury", races = { "orc" }, text = "10% more attack power for 15 seconds. Press it together with your other big ones. 2 minute wait." }, -- 14
        { kind = "spell", name = "Berserking", races = { "troll" }, text = "You attack and cast 10% faster for 15 seconds. Press it together with Rapid Fire. 3 minute wait." }, -- 15
        { kind = "spell", name = "Elune's Light", races = { "night-elf" }, text = "10% more crit chance for 15 seconds. Press it together with Rapid Fire. 3 minute wait." }, -- 16
        { kind = "spell", name = "Multi-Shot", races = { }, text = "From 18, once the tank has them all: hits 3. It shares a wait with Aimed Shot, so use this one on packs." }, -- 17
        { kind = "spell", name = "Explosive Trap", races = { }, text = "From 34: run in and drop it under the pack. It burns all within 10 yards, and can turn them to you, so not too early." }, -- 18
        { kind = "spell", name = "Volley", races = { }, text = "From 40, a big pack: arrows on the ground under them. Stand still for its 6 seconds. 30 second wait. It costs a lot of mana." }, -- 19
        { kind = "spell", name = "Freezing Trap", races = { }, text = "From 20: lay it where you stand. One enemy that walks onto it is stuck in ice for 10 seconds (20 at level 60)." }, -- 20
        { kind = "do", name = "Don't break the ice", races = { }, text = "Any damage wakes a frozen enemy. No Multi-Shot, Volley or Explosive Trap near it, and keep your pet off it." }, -- 21
        { kind = "do", name = "Walk to the tank", races = { }, text = "Stop shooting, and bring the enemy to the tank. If you run away, the tank can't reach it." }, -- 22
        { kind = "spell", name = "Feign Death", races = { }, text = "From 30, as soon as one turns to you: you play dead, and it goes for someone else. It can fail, so do it early. 30 second wait." }, -- 23
        { kind = "spell", name = "Freezing Trap", races = { }, text = "From 20: at your feet, during the fight. The enemy freezes, and you step away. Your traps share one 30 second wait." }, -- 24
        { kind = "spell", name = "Concussive Shot", races = { }, text = "From 8, for one that runs at you or the healer: half as fast for 4 seconds. Works from 8 yards away." }, -- 25
        { kind = "spell", name = "Wing Clip", races = { }, text = "From 12, when it stands next to you: half as fast for 10 seconds. Then go to the tank." }, -- 26
        { kind = "macro", name = "hunter/pet", races = { }, text = "Heals your pet (from 12), calls it, or brings it back to life. Tell the tank to wait: Revive Pet takes 10 seconds." }, -- 27
        { kind = "do", name = "Feed your pet", races = { }, text = "A happy pet hits harder. Use Feed Pet, not in a fight. Point at its happiness icon to see what it eats." }, -- 28
        { kind = "do", name = "Drink", races = { }, text = "Whenever your mana isn't near full. Say so in chat, and the tank will wait." }, -- 29
        { kind = "do", name = "Bring enough ammo", races = { }, text = "Fill up on arrows or bullets in town, before the dungeon. Without them you can't shoot." }, -- 30
        { kind = "macro", name = "hunter/cheetah-or-bestial-wrath", races = { }, text = "From 20, only when nothing can hit you: 30% faster. A hit slows you. Go back to Aspect of the Hawk before the next fight." }, -- 31
        { kind = "spell", name = "Read Leyline", races = { "skyborne-high-order" }, text = "After a fight: your health and mana come back 50% faster for 15 seconds, or twice that near a ley line. 2 minute wait." }, -- 32
        { kind = "do", name = "Start from far away", races = { }, text = "Your shots reach 35 yards. Auto Shot first, and from 4 Serpent Sting. The enemy loses health while it walks to you." }, -- 33
        { kind = "macro", name = "hunter/solo-main", races = { }, text = "From 6: marks the enemy, stings it, then Arcane Shot each time it's ready. Stand still: Auto Shot needs that." }, -- 34
        { kind = "spell", name = "Concussive Shot", races = { }, text = "From 8, when it runs at you: half as fast for 4 seconds. Walk away from it, and shoot some more." }, -- 35
        { kind = "do", name = "Mind the 8 yards", races = { }, text = "Closer than 8 yards, your shots don't work. Step back if it's slowed. If not, step up to it and fight." }, -- 36
        { kind = "spell", name = "Aspect of the Monkey", races = { }, text = "From 4: keep it on until 10, as you dodge more hits. At 10 you get Aspect of the Hawk." }, -- 37
        { kind = "spell", name = "Raptor Strike", races = { }, text = "The enemy is next to you? Press this every time it's ready, until it's dead." }, -- 38
        { kind = "do", name = "Get your pet at 10", races = { }, text = "Go to your hunter trainer as soon as you're 10. The quest there gives you a pet, and everything gets easier." }, -- 39
        { kind = "spell", name = "Aspect of the Hawk", races = { }, text = "From 10: stronger shots. Put it on before every fight. From 25, in a fight, this key is Summon Hawk." }, -- 40
        { kind = "macro", name = "hunter/pet", races = { }, text = "Your pet is dead or hurt? Press it. A revived pet has only 15% of its health, so press again to heal it (from 12)." }, -- 41
        { kind = "do", name = "Turn Growl on", races = { }, text = "Growl keeps the enemy on your pet. Right-click it on the pet bar if it's off. Never set your pet to Aggressive." }, -- 42
        { kind = "do", name = "Fill up in every town", races = { }, text = "Arrows or bullets, water, and food your pet likes. Out of ammo, you can't shoot." }, -- 43
        { kind = "macro", name = "hunter/solo-main", races = { }, text = "From over 35 yards, press it once: it marks the enemy and sends your pet. You're too far to shoot yet, and that's the idea." }, -- 44
        { kind = "do", name = "Wait for a few hits", races = { }, text = "Let your pet hit it a few times. Then walk closer, and keep pressing Solo Main. Too early, and the enemy comes to you." }, -- 45
        { kind = "do", name = "Weak or nearly dead?", races = { }, text = "Stop casting. Auto Shot and your pet do the rest, and you save mana. Serpent Sting is wasted on one that dies fast." }, -- 46
        { kind = "do", name = "On to the next", races = { }, text = "While you loot, target the next enemy and send your pet. It has a few hits in by the time you shoot." }, -- 47
        { kind = "spell", name = "Freezing Trap", races = { }, text = "From 20: lay it on the side they come from, before or during the fight. The first to come to you freezes for 10 seconds (20 at 60)." }, -- 48
        { kind = "do", name = "Don't break the ice", races = { }, text = "Any damage wakes a frozen enemy. Kill the one your pet has first, and keep your pet off the other." }, -- 49
        { kind = "spell", name = "Multi-Shot", races = { }, text = "From 18: hits 3, but never next to a frozen one. Your pet can't hold them all, so be ready for one to come to you." }, -- 50
        { kind = "spell", name = "Frost Trap", races = { }, text = "From 28, three or more: ice on the ground slows all within 10 yards by 60%. Walk off it and shoot. Instead of Freezing Trap." }, -- 51
        { kind = "spell", name = "War Stomp", races = { "tauren" }, text = "Stuns up to 5 enemies within 8 yards for 2 seconds: time to step away." }, -- 52
        { kind = "do", name = "Too many? Leave", races = { }, text = "Go while your pet still holds some of them. Run back the way you came, not deeper in." }, -- 53
        { kind = "spell", name = "Bestial Wrath", races = { }, text = "A talent, from 40: your pet does 50% more damage for 18 seconds. Once your pet is on it. 2 minute wait." }, -- 54
        { kind = "spell", name = "Rapid Fire", races = { }, text = "From 26: 40% faster shots for 15 seconds. Give your pet a head start. From 40 it goes with Bestial Wrath. 5 minute wait." }, -- 55
        { kind = "macro", name = "hunter/pet", races = { }, text = "From 12: heal your pet early, not when it's nearly dead. If it dies, the enemy turns to you." }, -- 56
        { kind = "spell", name = "Intimidation", races = { }, text = "A talent, from 30: your pet's next hit stuns it for 3 seconds, and it turns back to your pet. 1 minute wait." }, -- 57
        { kind = "spell", name = "Wing Clip", races = { }, text = "From 12, when it's next to you: half as fast for 10 seconds. Walk 8 yards away, and shoot again." }, -- 58
        { kind = "spell", name = "Concussive Shot", races = { }, text = "From 8, while it's still running at you: half as fast for 4 seconds. Keep walking away." }, -- 59
        { kind = "spell", name = "Raptor Strike", races = { }, text = "It's nearly dead, or you can't get away? Hit it with this each time it's ready." }, -- 60
        { kind = "spell", name = "Feign Death", races = { }, text = "From 30: you play dead, and they go for your pet. Get up when they've turned away, and leave. It can fail, so do it early." }, -- 61
        { kind = "spell", name = "Aspect of the Hawk", races = { }, text = "From 10: keep it on, as it makes your shots stronger. Cheetah turns it off, so press it again before each pull." }, -- 62
        { kind = "spell", name = "Trueshot Aura", races = { }, text = "A talent, from 25: stronger shots for you and any hunter near you. It lasts 30 minutes." }, -- 63
        { kind = "do", name = "Keep the sting on", races = { }, text = "Solo Main puts Serpent Sting on. From about 21, if the enemy dies with it on, your next shot hits 20% harder." }, -- 64
        { kind = "macro", name = "hunter/cheetah-or-rapid-fire", races = { }, text = "In a fight, from 26, it's Rapid Fire: 40% faster shots for 15 seconds. 3 minute wait." }, -- 65
        { kind = "macro", name = "hunter/cheetah-or-rapid-fire", races = { }, text = "From 20, only when nothing can hit you: 30% faster. A hit slows you. Go back to Aspect of the Hawk before the next fight." }, -- 66
        { kind = "do", name = "Track what you fight", races = { }, text = "A talent, from 51: up to 5% more damage to the kind you track. Track Beasts for animals, Track Humanoids for people." }, -- 67
        { kind = "spell", name = "Sniper Shot", races = { }, text = "A talent, from 40: a very big shot, from up to 45 yards. Stand still for its 4 seconds. Ready again after 15." }, -- 68
        { kind = "spell", name = "Aspect of the Hawk", races = { }, text = "From 10: keep it on in every fight, as it makes your shots stronger." }, -- 69
        { kind = "spell", name = "Trueshot Aura", races = { }, text = "A talent, from 25: stronger shots. It lasts 30 minutes." }, -- 70
        { kind = "do", name = "Nearly dead?", races = { }, text = "Under 30% health, stop casting. Auto Shot and your pet do the rest, and you save mana." }, -- 71
        { kind = "macro", name = "hunter/cheetah-or-rapid-fire", races = { }, text = "In a fight, from 26, it's Rapid Fire: 40% faster shots for 15 seconds. Give your pet a head start. 3 minute wait." }, -- 72
        { kind = "spell", name = "Scatter Shot", races = { }, text = "A talent, from about 51, within 15 yards: it can't act for 4 seconds, unless something hits it. Step back." }, -- 73
        { kind = "spell", name = "Sniper Shot", races = { }, text = "A talent, from 40: once your pet holds the enemy well, as it hits very hard. Stand still for its 4 seconds." }, -- 74
        { kind = "do", name = "Track what you fight", races = { }, text = "From 10 (a talent): more damage to the kind you track, 5% by 14. Track Beasts for animals, Track Humanoids for people." }, -- 75
        { kind = "macro", name = "hunter/survival-main", races = { }, text = "From 6, from range: marks the enemy and sends your pet, then stings and shoots. From 30, run in after your first Arcane Shot." }, -- 76
        { kind = "spell", name = "Mongoose Bite", races = { }, text = "From 16, in melee: press it first when it lights up. After you dodge, or from about 34 by luck on a marked enemy." }, -- 77
        { kind = "macro", name = "hunter/survival-melee", races = { }, text = "In melee, keep pressing it. From 30 it's Strider Kick when that's ready, else Raptor Strike. Until 30, only if one is on you." }, -- 78
        { kind = "spell", name = "Immolation Trap", races = { }, text = "From 16, next to the enemy: it burns for 15 seconds. Wait until the tank holds it well. 30 second wait." }, -- 79
        { kind = "spell", name = "Rapid Fire", races = { }, text = "From 26: you attack 40% faster for 15 seconds, with shots and in melee. 5 minute wait." }, -- 80
        { kind = "spell", name = "Serpent Sting", races = { }, text = "Gone after 15 seconds? From 30, Strider Kick makes you faster: run out 8 yards, sting, run back in." }, -- 81
        { kind = "spell", name = "Counterattack", races = { }, text = "A talent. It lights up after you parry (block a hit with your weapon). Press it then: extra damage." }, -- 82
        { kind = "spell", name = "Multi-Shot", races = { }, text = "From 18, once the tank has them all, before you run in: hits 3. From 30 Strider Kick has to wait for it." }, -- 83
        { kind = "spell", name = "Deterrence", races = { }, text = "A talent, from 20: for 10 seconds you dodge and parry 25% more. Stay in melee and fight on. 5 minute wait." }, -- 84
        { kind = "spell", name = "Summon Hawk", races = { }, text = "A talent, from 48: in a fight it's on your Hawk key. Press it when nothing else here is ready. A hawk flies for 18 seconds." }, -- 85
        { kind = "macro", name = "hunter/survival-main", races = { }, text = "From 6: marks the enemy, stings it, then Arcane Shot each time it's ready. Stand still: Auto Shot needs that." }, -- 86
        { kind = "macro", name = "hunter/survival-melee", races = { }, text = "The enemy is next to you? Keep pressing it: Raptor Strike, until it's dead." }, -- 87
        { kind = "macro", name = "hunter/survival-main", races = { }, text = "From over 35 yards, press it once: it marks the enemy and sends your pet. You're too far to shoot yet, and that's the idea." }, -- 88
        { kind = "do", name = "Wait for a few hits", races = { }, text = "Let your pet hit it a few times. Then walk closer and keep pressing Surv Main. From 30, run in after the first Arcane Shot." }, -- 89
        { kind = "spell", name = "Immolation Trap", races = { }, text = "From 16, next to the enemy: it burns for 15 seconds. Not if you may need Freezing Trap: they share a 30 second wait." }, -- 90
        { kind = "spell", name = "Rapid Fire", races = { }, text = "From 26: you attack 40% faster for 15 seconds, with shots and in melee. Give your pet a head start. 5 minute wait." }, -- 91
        { kind = "spell", name = "Deterrence", races = { }, text = "A talent, from 20: for 10 seconds you dodge and parry 25% more. A dodge lights up Mongoose Bite. 5 minute wait." }, -- 92
        { kind = "spell", name = "Counterattack", races = { }, text = "A talent. It lights up after you parry (block a hit with your weapon): the enemy can't move for 5 seconds. Walk away." }, -- 93
        { kind = "spell", name = "Freezing Trap", races = { }, text = "From 20: at your feet, during the fight. It freezes, and you walk away. Not if you just laid a fire trap." }, -- 94
        { kind = "do", name = "Run early", races = { }, text = "Run back the way you came, where the enemies are dead already. Not deeper in." }, -- 95
    },
    mage = {
        { kind = "do", name = "Make food and water", races = { }, text = "Conjure Water (from 4) and Conjure Food (from 6) make 20 at a time. Trade some to everyone, the healer first." }, -- 1
        { kind = "macro", name = "mage/buffs", races = { }, text = "Click each friend, then press it: Arcane Intellect, for an hour. With no friend selected it's your own armor." }, -- 2
        { kind = "spell", name = "Ice Barrier", races = { }, text = "A talent, from about 42: just before the pull. It takes some hits for you, and your Frost damage goes up for a minute." }, -- 3
        { kind = "do", name = "Give the tank 3 seconds", races = { }, text = "Let the tank hit everything first. Hit early, and the enemies turn to you." }, -- 4
        { kind = "do", name = "Hit Skull", races = { }, text = "Attack the marked enemy, or the tank's target. That's the one the tank holds best." }, -- 5
        { kind = "spell", name = "Frostbolt", races = { }, text = "Your main spell: cast it whenever the others here aren't ready. Each one can set off Fingers of Frost." }, -- 6
        { kind = "spell", name = "Ice Lance", races = { }, text = "A talent, from 22. Fingers of Frost lit up (from about 32)? Now it hits four times as hard, on a boss too." }, -- 7
        { kind = "spell", name = "Cone of Cold", races = { }, text = "From 26, up close. Best at 5 stacks of Winter's Chill (from about 37), which Frostbolt builds, or with Fingers of Frost." }, -- 8
        { kind = "do", name = "Two spells each time", races = { }, text = "Fingers of Frost counts for your next 2 spells. Use Cone of Cold and Ice Lance if they're ready, else Frostbolt." }, -- 9
        { kind = "spell", name = "Fire Blast", races = { }, text = "Until you have Ice Lance: to finish an enemy. After that, leave it: using one makes you wait 8 seconds for both." }, -- 10
        { kind = "spell", name = "Cold Snap", races = { }, text = "A talent, from about 34: Cone of Cold is ready again at once, and so are your other Frost spells. 10 minute wait." }, -- 11
        { kind = "spell", name = "Blood Fury", races = { "orc" }, text = "10% more spell power for 15 seconds. Press it when Fingers of Frost lights up. 2 minute wait." }, -- 12
        { kind = "spell", name = "Berserking", races = { "troll" }, text = "You cast 10% faster for 15 seconds. For a boss: press it, then keep casting Frostbolt. 3 minute wait." }, -- 13
        { kind = "spell", name = "Eureka!", races = { "gnome" }, text = "Your damage spells do 10% more and cost 10% less for 8 seconds. Press it when Fingers of Frost lights up. 2 minute wait." }, -- 14
        { kind = "spell", name = "Blizzard", races = { }, text = "From 20: on the ground under the pack. Stand still for its 8 seconds. From 32 it can light up Fingers of Frost." }, -- 15
        { kind = "spell", name = "Cone of Cold", races = { }, text = "From 26: hits everything in front of you. Best with Fingers of Frost. Step in, press it, step back." }, -- 16
        { kind = "spell", name = "Ice Lance", races = { }, text = "A talent. With Fingers of Frost still lit up, on Skull. Then go back to Blizzard." }, -- 17
        { kind = "spell", name = "Arcane Explosion", races = { }, text = "From 14: hits all within 10 yards of you. For a pack that's nearly dead, or that won't stand still in Blizzard." }, -- 18
        { kind = "macro", name = "mage/mouseover-polymorph", races = { }, text = "From 8, not on Skull: a sheep for 20 seconds, up to 50 at level 60. One at a time, and only animals and people (humanoids)." }, -- 19
        { kind = "do", name = "Don't wake the sheep", races = { }, text = "Any damage ends it, so keep area spells away from it. A sheep also heals fast, so pick one nobody has hit yet." }, -- 20
        { kind = "macro", name = "mage/counterspell", races = { }, text = "From 24: stops an enemy's spell, and that kind of magic for 10 seconds. It makes a lot of threat, so tank first." }, -- 21
        { kind = "spell", name = "Remove Lesser Curse", races = { }, text = "From 18: takes a curse off a friend. Click the friend first." }, -- 22
        { kind = "do", name = "Walk to the tank", races = { }, text = "An enemy on you? Stop casting and bring it to the tank. If you run away, the tank can't reach it." }, -- 23
        { kind = "spell", name = "Frost Nova", races = { }, text = "From 10: freezes all enemies near you for up to 8 seconds. Then step away. Not when the tank has them." }, -- 24
        { kind = "macro", name = "mage/blink", races = { }, text = "From 20: 20 yards the way you face, and out of a stun or a root. Look first: not into new enemies." }, -- 25
        { kind = "macro", name = "mage/ice-block", races = { }, text = "A talent, from about 43: nothing can hurt you for 10 seconds, but you can't act. 5 minute wait." }, -- 26
        { kind = "macro", name = "mage/mouseover-polymorph", races = { }, text = "One loose enemy, and the tank is busy? Make it a sheep, and tell the group not to hit it." }, -- 27
        { kind = "spell", name = "Shoot", races = { }, text = "Your wand is free. Use it on one or two weak enemies: your mana comes back 5 seconds after your last spell." }, -- 28
        { kind = "do", name = "Use a mana gem", races = { }, text = "From 28: Conjure Mana Agate makes one. Click it in a fight once you've lost as much mana as it gives, then make a new one." }, -- 29
        { kind = "spell", name = "Evocation", races = { }, text = "From 20: 8 seconds, and a lot of mana comes back. Use it when you're low, between pulls if you can. 8 minute wait." }, -- 30
        { kind = "do", name = "Drink between pulls", races = { }, text = "Whenever you're not near full. Say so in chat, and the tank will wait." }, -- 31
        { kind = "spell", name = "Cannibalize", races = { "undead" }, text = "Next to a dead humanoid or undead: 10 seconds, and it brings back health and mana. 2 minute wait." }, -- 32
        { kind = "spell", name = "Read Leyline", races = { "skyborne-high-order" }, text = "Between pulls: your health and mana come back faster for 15 seconds. Twice as good near a ley line. 2 minute wait." }, -- 33
        { kind = "spell", name = "Ice Lance", races = { }, text = "A talent, from 22. Fingers of Frost lit up (from about 33)? It hits four times as hard, on a boss too." }, -- 34
        { kind = "spell", name = "Cone of Cold", races = { }, text = "From 26, up close, with Fingers of Frost lit up. Or at 5 stacks of Winter's Chill, from about 39." }, -- 35
        { kind = "spell", name = "Cold Snap", races = { }, text = "A talent, from about 32: Cone of Cold is ready again at once, and so are your other Frost spells. 10 minute wait." }, -- 36
        { kind = "spell", name = "Flamestrike", races = { }, text = "From 16, as the tank gathers them: it takes 3 seconds. It costs a lot, so only with plenty of mana." }, -- 37
        { kind = "spell", name = "Blizzard", races = { }, text = "From 20: on the ground under the pack. Stand still for its 8 seconds. From 35 it can light up Fingers of Frost." }, -- 38
        { kind = "macro", name = "mage/ice-block", races = { }, text = "A talent, from about 31: nothing can hurt you for 10 seconds, but you can't act. 5 minute wait." }, -- 39
        { kind = "spell", name = "Ice Barrier", races = { }, text = "A talent, from about 52: just before the pull. It takes some hits for you, and your Frost damage goes up for a minute." }, -- 40
        { kind = "spell", name = "Ice Lance", races = { }, text = "A talent, from about 34. Fingers of Frost lit up (from about 35)? It hits four times as hard, on a boss too." }, -- 41
        { kind = "spell", name = "Cone of Cold", races = { }, text = "From 26, up close, best with Fingers of Frost lit up." }, -- 42
        { kind = "macro", name = "mage/ice-block", races = { }, text = "A talent, from about 40: nothing can hurt you for 10 seconds, but you can't act. 5 minute wait." }, -- 43
        { kind = "do", name = "Make food and water", races = { }, text = "When you log in, make plenty: Conjure Water from 4, Conjure Food from 6. Log out for over 15 minutes, and they're gone." }, -- 44
        { kind = "macro", name = "mage/buffs", races = { }, text = "With no friend selected it's your armor: Ice Armor from 30, Mage Armor from 34. Select yourself for Arcane Intellect." }, -- 45
        { kind = "spell", name = "Ice Barrier", races = { }, text = "A talent, from about 42: before a harder fight. While it holds, hits don't slow your spells, and Frost hits harder." }, -- 46
        { kind = "do", name = "Start from far away", races = { }, text = "Most of your spells reach 30 yards. The enemy loses health while it walks to you." }, -- 47
        { kind = "spell", name = "Frostbolt", races = { }, text = "From 4: start with it, and keep casting. It slows the enemy, and from about 17 it can freeze it too." }, -- 48
        { kind = "spell", name = "Ice Lance", races = { }, text = "A talent, from 22: on a frozen enemy, or when Fingers of Frost lights up (from about 32). Four times the damage." }, -- 49
        { kind = "spell", name = "Frost Nova", races = { }, text = "From 10. It's next to you, and not nearly dead? Freeze it, walk away at once, and go on with Frostbolt." }, -- 50
        { kind = "spell", name = "Cone of Cold", races = { }, text = "From 26: when it's frozen, with Fingers of Frost, or at 3 stacks or more of Winter's Chill (from about 37). It slows too." }, -- 51
        { kind = "spell", name = "Fire Blast", races = { }, text = "From 6, until you have Ice Lance: when it's almost on you, or nearly dead. After that the two share one wait." }, -- 52
        { kind = "spell", name = "Shoot", races = { }, text = "Nearly dead, or are you low on mana? Use your wand: it's free, and hits on you don't slow it down." }, -- 53
        { kind = "spell", name = "Frost Nova", races = { }, text = "From 10, first: it freezes all of them near you for up to 8 seconds. Then step away." }, -- 54
        { kind = "macro", name = "mage/mouseover-polymorph", races = { }, text = "From 8. Point at the second one: it's a sheep for 20 seconds, up to 50 at level 60. Only animals and people (humanoids)." }, -- 55
        { kind = "do", name = "Don't hit the sheep", races = { }, text = "Any damage ends it. Kill the other one, drink if there's time, then start on the sheep. It heals fast while it's a sheep." }, -- 56
        { kind = "spell", name = "Cone of Cold", races = { }, text = "From 26: slows everything in front of you, so you can keep walking away." }, -- 57
        { kind = "macro", name = "mage/counterspell", races = { }, text = "From 24, a caster: stops its spell, and that kind of magic for 10 seconds. Best on a healer." }, -- 58
        { kind = "do", name = "Three or more? Leave", races = { }, text = "You can only sheep one. Freeze them, and go before your mana is gone." }, -- 59
        { kind = "spell", name = "Blood Fury", races = { "orc" }, text = "10% more spell power for 15 seconds, to kill the first one sooner. 2 minute wait." }, -- 60
        { kind = "spell", name = "Berserking", races = { "troll" }, text = "You cast 10% faster for 15 seconds, to kill the first one sooner. 3 minute wait." }, -- 61
        { kind = "spell", name = "Eureka!", races = { "gnome" }, text = "Your damage spells do 10% more and cost 10% less for 8 seconds, to kill the first one sooner. 2 minute wait." }, -- 62
        { kind = "spell", name = "Evocation", races = { }, text = "From 20: when you're low, and it's ready. 8 seconds, and a lot of mana comes back. Don't save it. 8 minute wait." }, -- 63
        { kind = "do", name = "Drink at half mana", races = { }, text = "Your water is free, so never start a fight without mana for Frost Nova and Blink." }, -- 64
        { kind = "spell", name = "Read Leyline", races = { "skyborne-high-order" }, text = "Your health and mana come back faster for 15 seconds, twice as fast near a ley line. 2 minute wait." }, -- 65
        { kind = "do", name = "Buy a better wand", races = { }, text = "Until about 20 it does as much as your spells, for free. Look at the auction house at 5 and 13." }, -- 66
        { kind = "do", name = "Eat cooked food", races = { }, text = "The food buff gives 5% more experience from kills." }, -- 67
        { kind = "spell", name = "Frost Nova", races = { }, text = "From 10, first: they're stuck for up to 8 seconds. Don't hit them, as damage can free them." }, -- 68
        { kind = "macro", name = "mage/blink", races = { }, text = "From 20: turn away from them, then press it. 20 yards at once, and it frees you from a stun or a root." }, -- 69
        { kind = "macro", name = "mage/ice-block", races = { }, text = "A talent, from about 43: nothing can hurt you for 10 seconds, but you can't act. Time for Frost Nova to come back." }, -- 70
        { kind = "spell", name = "Cold Snap", races = { }, text = "A talent, from about 34: Frost Nova and your other Frost spells are ready again at once. 10 minute wait." }, -- 71
        { kind = "macro", name = "mage/mouseover-polymorph", races = { }, text = "Only one after you? Make it a sheep and walk off. It can't follow you as a sheep." }, -- 72
        { kind = "do", name = "Drink a health potion", races = { }, text = "Always carry some. It works even when you have no mana left." }, -- 73
        { kind = "do", name = "Run early", races = { }, text = "Run back the way you came, where the enemies are dead already. Not deeper in." }, -- 74
        { kind = "spell", name = "Ice Barrier", races = { }, text = "A talent, from about 42: before a harder fight. While it holds, hits don't slow your spells." }, -- 75
        { kind = "spell", name = "Frostbolt", races = { }, text = "From 4: start with it, and keep casting. It slows the enemy, so you get a few more before it reaches you." }, -- 76
        { kind = "spell", name = "Ice Lance", races = { }, text = "A talent, from 22: on a frozen enemy, or when Fingers of Frost lights up. Four times the damage." }, -- 77
        { kind = "spell", name = "Cone of Cold", races = { }, text = "From 26: when it's frozen, or with Fingers of Frost. Or at 3 stacks of Winter's Chill, from about 39." }, -- 78
        { kind = "do", name = "Three or more? Leave", races = { }, text = "You can only sheep one, so freeze them and go." }, -- 79
        { kind = "macro", name = "mage/ice-block", races = { }, text = "A talent, from about 31: nothing can hurt you for 10 seconds, but you can't act. Then run." }, -- 80
        { kind = "spell", name = "Cold Snap", races = { }, text = "A talent, from about 32: Frost Nova and your other Frost spells are ready again at once. 10 minute wait." }, -- 81
        { kind = "spell", name = "Ice Barrier", races = { }, text = "A talent, from about 52: before a harder fight. While it holds, hits don't slow your spells." }, -- 82
        { kind = "spell", name = "Ice Lance", races = { }, text = "A talent, from about 34: on a frozen enemy, or when Fingers of Frost lights up. Four times the damage." }, -- 83
        { kind = "spell", name = "Cone of Cold", races = { }, text = "From 26: when it's frozen, or with Fingers of Frost lit up." }, -- 84
        { kind = "do", name = "Three or more? Leave", races = { }, text = "You can only sheep one, so freeze them and go. From about 24 you can fight packs: see AoE farming." }, -- 85
        { kind = "macro", name = "mage/ice-block", races = { }, text = "A talent, from about 40: nothing can hurt you for 10 seconds, but you can't act. Then run." }, -- 86
        { kind = "do", name = "From about 24", races = { }, text = "You need Blizzard (20) and its slow (Improved Blizzard, done at about 24). Until then, use the Solo page." }, -- 87
        { kind = "do", name = "Pick the right ones", races = { }, text = "Enemies that have to walk to you, lower level than you, and close together. No casters or archers." }, -- 88
        { kind = "spell", name = "Ice Armor", races = { }, text = "From 30, and Frost Armor before: it slows what hits you. Cast it by hand, as your Buffs button is Mage Armor from 34." }, -- 89
        { kind = "spell", name = "Ice Barrier", races = { }, text = "A talent, from about 52: just before you start. While it holds, hits don't cut your Blizzard short." }, -- 90
        { kind = "do", name = "Fill your mana", races = { }, text = "Blizzard costs a lot. Start each pack near full." }, -- 91
        { kind = "spell", name = "Shoot", races = { }, text = "Gather them: walk close so they follow, and hit the far ones with your wand. Three at first, more when it goes well." }, -- 92
        { kind = "spell", name = "Blizzard", races = { }, text = "On the ground they have to cross to get to you. It slows them the whole way. Stand still while it falls." }, -- 93
        { kind = "spell", name = "Frost Nova", races = { }, text = "When they reach you: all of them freeze, for up to 8 seconds." }, -- 94
        { kind = "do", name = "Walk away, then again", races = { }, text = "Go as far as you can, turn around, and cast Blizzard on them again. It can end the freeze early, but it slows them." }, -- 95
        { kind = "spell", name = "Cone of Cold", races = { }, text = "From 26, when they're close and Frost Nova isn't ready: it hits and slows all in front of you. Then walk." }, -- 96
        { kind = "spell", name = "Blood Fury", races = { "orc" }, text = "10% more spell power for 15 seconds. Press it just before Blizzard. 2 minute wait." }, -- 97
        { kind = "spell", name = "Eureka!", races = { "gnome" }, text = "Your damage spells do 10% more and cost 10% less for 8 seconds. Press it just before Blizzard. 2 minute wait." }, -- 98
        { kind = "spell", name = "Arcane Explosion", races = { }, text = "It hits all within 10 yards of you, and you can walk while you press it. Only when they're slowed or frozen." }, -- 99
        { kind = "spell", name = "Ice Lance", races = { }, text = "A talent, from about 34: for the last one or two, frozen or with Fingers of Frost lit up." }, -- 100
        { kind = "spell", name = "Shoot", races = { }, text = "One left with a little health? Your wand is free." }, -- 101
        { kind = "macro", name = "mage/ice-block", races = { }, text = "A talent, from about 40: nothing can hurt you for 10 seconds, but you can't act. Time for Frost Nova to come back." }, -- 102
        { kind = "spell", name = "Arcane Missiles", races = { }, text = "From 8. Cast it at once when Missile Barrage lights up (a talent, from about 16): free, and twice as fast. Or after 2 Blasts." }, -- 103
        { kind = "spell", name = "Arcane Wrath", races = { }, text = "A talent, from about 26: whenever it's ready, every 6 seconds. Stand still for it." }, -- 104
        { kind = "macro", name = "mage/fire-then-arcane-blast", races = { }, text = "Fire Blast until 21, to finish an enemy. Then it's Arcane Blast: once or twice, up to 4 times on a boss." }, -- 105
        { kind = "do", name = "Each Blast costs more", races = { }, text = "Every Arcane Blast makes your spells stronger, and the next Blast costs more. It wears off after 18 seconds." }, -- 106
        { kind = "spell", name = "Frostbolt", races = { }, text = "Your start until 21: it can light up Missile Barrage too." }, -- 107
        { kind = "spell", name = "Presence of Mind", races = { }, text = "A talent, from about 38: your next spell takes no time. Use it on Arcane Wrath. 3 minute wait." }, -- 108
        { kind = "spell", name = "Arcane Power", races = { }, text = "A talent, from about 55: 30% more damage for 15 seconds, spells cost 30% more. For bosses. 3 minute wait." }, -- 109
        { kind = "spell", name = "Arcane Explosion", races = { }, text = "From 14, once the tank has them all: stand next to the pack, and press it again and again. It reaches 10 yards." }, -- 110
        { kind = "spell", name = "Blood Fury", races = { "orc" }, text = "10% more spell power for 15 seconds. Good on a big pack, or a boss. 2 minute wait." }, -- 111
        { kind = "spell", name = "Berserking", races = { "troll" }, text = "Keep it for a boss: you cast 10% faster for 15 seconds. Arcane Explosion has no cast time to shorten. 3 minute wait." }, -- 112
        { kind = "spell", name = "Eureka!", races = { "gnome" }, text = "Your damage spells do 10% more and cost 10% less for 8 seconds. Good on a big pack, or a boss. 2 minute wait." }, -- 113
        { kind = "macro", name = "mage/wand-then-pyroblast", races = { }, text = "Only when mana is low: your wand, until 60. Then it's Pyroblast: only at 3 stacks of Heating Up, when it's fast." }, -- 114
        { kind = "spell", name = "Fire Blast", races = { }, text = "Until 60, only to finish an enemy. From 60, whenever it's ready: each hit is a stack of Heating Up." }, -- 115
        { kind = "spell", name = "Arcane Missiles", races = { }, text = "When Missile Barrage lights up (a talent, from about 15): it's free and twice as fast." }, -- 116
        { kind = "macro", name = "mage/frostbolt-then-arcane-blast", races = { }, text = "Frostbolt until 20. Then it's Arcane Blast: your spells get stronger, but each costs more. Up to 4, or 2 when low on mana." }, -- 117
        { kind = "spell", name = "Arcane Wrath", races = { }, text = "A talent, from 25: when it's ready and nothing above is. Stand still for it." }, -- 118
        { kind = "spell", name = "Presence of Mind", races = { }, text = "A talent, from about 40: your next spell takes no time. Use it on Arcane Wrath. 3 minute wait." }, -- 119
        { kind = "spell", name = "Arcane Power", races = { }, text = "A talent, from about 44: after a few Blasts. 30% more damage for 15 seconds, at 30% more mana. 3 minute wait." }, -- 120
        { kind = "spell", name = "Frostbolt", races = { }, text = "From 4: start with it. It slows the enemy, and it can light up Missile Barrage." }, -- 121
        { kind = "spell", name = "Arcane Missiles", races = { }, text = "From 8, after Frostbolt. Missile Barrage lit up (a talent, from about 16)? Cast it now: it's free and twice as fast." }, -- 122
        { kind = "spell", name = "Arcane Wrath", races = { }, text = "A talent, from about 26: whenever it's ready, every 6 seconds." }, -- 123
        { kind = "macro", name = "mage/fire-then-arcane-blast", races = { }, text = "Fire Blast until 21, to finish an enemy. Then it's Arcane Blast: once or twice, to light up Missile Barrage." }, -- 124
        { kind = "do", name = "Stop at 2 Blasts", races = { }, text = "Each Arcane Blast costs more than the last. Nothing lit up after 2? Cast Arcane Missiles anyway." }, -- 125
        { kind = "spell", name = "Frost Nova", races = { }, text = "From 10. It's next to you, and not nearly dead? Freeze it, walk away at once, and go on casting." }, -- 126
        { kind = "macro", name = "mage/frostbolt-then-arcane-blast", races = { }, text = "Start with it. Frostbolt until 20: it slows. Then it's Arcane Blast: once or twice, as each costs more than the last." }, -- 127
        { kind = "spell", name = "Arcane Missiles", races = { }, text = "From 8. Best when Missile Barrage lights up (a talent, from about 15): it's free and twice as fast." }, -- 128
        { kind = "spell", name = "Arcane Wrath", races = { }, text = "A talent, from 25: whenever it's ready, every 6 seconds." }, -- 129
        { kind = "spell", name = "Fire Blast", races = { }, text = "From 6: when it's almost on you, or nearly dead. From 60, whenever it's ready: each hit is a stack of Heating Up." }, -- 130
        { kind = "macro", name = "mage/wand-then-pyroblast", races = { }, text = "Your wand until 60: to finish an enemy, for free. Then it's Pyroblast: only at 3 stacks of Heating Up." }, -- 131
        { kind = "spell", name = "Pyroblast", races = { }, text = "A talent, from about 21 to 23: your first spell. It takes 6 seconds, so start it as the tank gets hold of them." }, -- 132
        { kind = "spell", name = "Pyroblast", races = { }, text = "From about 26, when Heating Up shows 3 stacks: now it takes 1.5 seconds, not 6. Use it within 20 seconds." }, -- 133
        { kind = "spell", name = "Fire Blast", races = { }, text = "Until 26, to finish an enemy or while you walk. Then whenever it's ready: each hit is a stack of Heating Up." }, -- 134
        { kind = "spell", name = "Arcane Missiles", races = { }, text = "Only when Missile Barrage lights up (a talent, from about 35): it's free and twice as fast." }, -- 135
        { kind = "spell", name = "Fireball", races = { }, text = "Your main spell: cast it when nothing above fits." }, -- 136
        { kind = "spell", name = "Combustion", races = { }, text = "A talent, from about 50: your big hits come more often, until you've had 3. For bosses. 3 minute wait." }, -- 137
        { kind = "spell", name = "Blood Fury", races = { "orc" }, text = "10% more spell power for 15 seconds. Best just before a fast Pyroblast. 2 minute wait." }, -- 138
        { kind = "spell", name = "Berserking", races = { "troll" }, text = "You cast 10% faster for 15 seconds. For a boss: press it, then keep casting Fireball. 3 minute wait." }, -- 139
        { kind = "spell", name = "Eureka!", races = { "gnome" }, text = "Your damage spells do 10% more and cost 10% less for 8 seconds. Best just before a fast Pyroblast. 2 minute wait." }, -- 140
        { kind = "spell", name = "Scorch", races = { }, text = "A boss, from about 31: 5 times first, then 1 more before 30 seconds are up. Your Fire hits harder. Not on weak enemies." }, -- 141
        { kind = "spell", name = "Pyroblast", races = { }, text = "From about 28, when Heating Up shows 3 stacks: now it takes 1.5 seconds, not 6. Use it within 20 seconds." }, -- 142
        { kind = "spell", name = "Fire Blast", races = { }, text = "Until 28, to finish an enemy or while you walk. Then whenever it's ready: each hit is a stack of Heating Up." }, -- 143
        { kind = "macro", name = "mage/wand-then-arcane-missiles", races = { }, text = "Only when mana is low: your wand, until 50. Then it's Arcane Missiles: only when Missile Barrage lights up." }, -- 144
        { kind = "spell", name = "Combustion", races = { }, text = "A talent, from about 43: after 5 Scorches. Your big hits come more often, until you've had 3. 3 minute wait." }, -- 145
        { kind = "spell", name = "Pyroblast", races = { }, text = "A talent, from about 21: start with it, 6 seconds from far away. From about 26, also at 3 stacks of Heating Up, when it's fast." }, -- 146
        { kind = "spell", name = "Fireball", races = { }, text = "Your main spell: start with it, and keep casting while the enemy walks to you." }, -- 147
        { kind = "spell", name = "Fire Blast", races = { }, text = "From 6: when it's almost on you, or nearly dead. From about 26, whenever it's ready: each hit is a stack of Heating Up." }, -- 148
        { kind = "spell", name = "Frost Nova", races = { }, text = "From 10. It's next to you, and not nearly dead? Freeze it, walk away at once, and go on with Fireball." }, -- 149
        { kind = "spell", name = "Arcane Missiles", races = { }, text = "Only when Missile Barrage lights up (a talent, from about 35): then it's free and twice as fast." }, -- 150
        { kind = "spell", name = "Pyroblast", races = { }, text = "A talent, from about 23: start with it, 6 seconds from far away. From about 28, also at 3 stacks of Heating Up, when it's fast." }, -- 151
        { kind = "spell", name = "Fire Blast", races = { }, text = "From 6: when it's almost on you, or nearly dead. From about 28, whenever it's ready: each hit is a stack of Heating Up." }, -- 152
        { kind = "macro", name = "mage/wand-then-arcane-missiles", races = { }, text = "Nearly dead, or low on mana? Your wand, until 50. Then it's Arcane Missiles: only when Missile Barrage lights up." }, -- 153
    },
    paladin = {
        { kind = "do", name = "Keep an aura on", races = { }, text = "Retribution Aura from 16: whatever hits your group gets hurt. Before that, Devotion Aura. It stays on until you change it." }, -- 1
        { kind = "spell", name = "Blessing of Kings", races = { }, text = "From 20, for the tank and anyone you're not sure about: 10% more of every stat, for an hour. Healers can have Wisdom, from 14." }, -- 2
        { kind = "spell", name = "Blessing of Might", races = { }, text = "For you and friends who fight up close: more attack power. Each friend can have only one blessing from you." }, -- 3
        { kind = "do", name = "Give the tank 3 seconds", races = { }, text = "Let the tank hit everything first. Hit early, and the enemies turn to you." }, -- 4
        { kind = "do", name = "Hit Skull", races = { }, text = "Attack the marked enemy, or the tank's target. That's the one the tank holds best." }, -- 5
        { kind = "spell", name = "Seal of the Crusader", races = { }, text = "A boss: use it first, and press Solo Main once. The boss takes more Holy damage. Then put your usual seal on." }, -- 6
        { kind = "spell", name = "Seal of Command", races = { }, text = "A talent, from 20: your seal with a slow two-hander. It lasts 30 seconds. With no seal up, Judgement is dark." }, -- 7
        { kind = "spell", name = "Seal of Righteousness", races = { }, text = "Your seal until 20. From 40, for one hit only: after 3 hits with Seal of Command, press it, hit once, go back." }, -- 8
        { kind = "macro", name = "paladin/solo-main", races = { }, text = "Holy Strike and Judgement: every time they're ready. Judgement doesn't use up your seal." }, -- 9
        { kind = "spell", name = "Exorcism", races = { }, text = "From 20, only on Undead and Demons: whenever it's ready." }, -- 10
        { kind = "spell", name = "Hammer of Wrath", races = { }, text = "From 44, when the enemy has 20% health or less: a big hit, every 6 seconds." }, -- 11
        { kind = "spell", name = "Consecration", races = { }, text = "From 20, for 3 or more, once the tank has them: stand next to them and press it. The first 4 take the most damage." }, -- 12
        { kind = "spell", name = "Seal of Command", races = { }, text = "A talent, from 20: keep it up for the whole fight, and stay on Skull." }, -- 13
        { kind = "macro", name = "paladin/solo-main", races = { }, text = "On Skull, whenever it's ready." }, -- 14
        { kind = "do", name = "Short of mana?", races = { }, text = "Leave Consecration out first. It costs far more than Holy Strike and Judgement." }, -- 15
        { kind = "spell", name = "Hammer of Justice", races = { }, text = "From 8: save it for a dangerous spell or a loose enemy. You have no other way to stop a spell. 1 minute wait." }, -- 16
        { kind = "macro", name = "paladin/flash-of-light", races = { }, text = "From 20, when the healer can't keep up. With an enemy selected, it heals whoever that enemy is hitting." }, -- 17
        { kind = "spell", name = "Blessing of Protection", races = { }, text = "From 10, on a caster who's being hit, never the tank: nothing physical hurts them for 6 seconds or more. 5 minute wait." }, -- 18
        { kind = "spell", name = "Purify", races = { }, text = "From 8: takes a poison and a disease off a friend. From 42, Cleanse takes off magic too." }, -- 19
        { kind = "do", name = "Walk to the tank", races = { }, text = "An enemy on you? Stop hitting, and bring it to the tank. If you run away, the tank can't reach it." }, -- 20
        { kind = "macro", name = "paladin/bubble", races = { }, text = "Nearly dead? Nothing can hurt you for 6 to 8 seconds, or 10 to 12 from 34. The enemy goes to someone else. 5 minute wait." }, -- 21
        { kind = "macro", name = "paladin/holy-light", races = { }, text = "Inside your bubble, on yourself: hits can't slow it down." }, -- 22
        { kind = "spell", name = "Lay on Hands", races = { }, text = "From 10, on the tank or healer about to die: a huge heal at once. It takes all your mana. 20 minute wait." }, -- 23
        { kind = "macro", name = "paladin/flash-of-light", races = { }, text = "From 20: top yourself up, so the healer doesn't have to." }, -- 24
        { kind = "do", name = "Drink", races = { }, text = "Whenever you're not near full. Say so in chat, and the tank will wait." }, -- 25
        { kind = "spell", name = "Cannibalize", races = { "undead" }, text = "Next to a dead humanoid or undead: 10 seconds, and it brings back health and mana. 2 minute wait." }, -- 26
        { kind = "do", name = "Keep an aura on", races = { }, text = "Retribution Aura from 16: it hurts whatever hits you. Before that, Devotion Aura. It stays on until you change it." }, -- 27
        { kind = "spell", name = "Blessing of Might", races = { }, text = "With no friend selected it goes on you, for an hour. Drinking a lot? Use Blessing of Wisdom, from 14." }, -- 28
        { kind = "spell", name = "Seal of Command", races = { }, text = "A talent, from 20: put it on as you walk up. Until then, Seal of Righteousness." }, -- 29
        { kind = "spell", name = "Seal of Command", races = { }, text = "A talent, from 20. Get the slowest two-hander you can find: slow, big hits work best with it." }, -- 30
        { kind = "spell", name = "Hammer of Justice", races = { }, text = "With Seal of Command up, stun first: Judgement then hits twice as hard. 1 minute wait." }, -- 31
        { kind = "macro", name = "paladin/solo-main", races = { }, text = "Right after the stun, then whenever it's ready: Holy Strike and Judgement. With no seal up, Judgement is dark." }, -- 32
        { kind = "spell", name = "Exorcism", races = { }, text = "From 20, only on Undead and Demons. It reaches 30 yards, so start the fight with it." }, -- 33
        { kind = "spell", name = "Hammer of Wrath", races = { }, text = "From 44, when the enemy has 20% health or less. It reaches 30 yards: good for one that runs." }, -- 34
        { kind = "do", name = "Nearly dead? Just hit", races = { }, text = "If your next swing will kill it, save your mana. You need that mana to heal." }, -- 35
        { kind = "spell", name = "Consecration", races = { }, text = "From 20, for 3 or more: Holy damage to all around you for 8 seconds. It's too expensive for one or two." }, -- 36
        { kind = "spell", name = "Seal of Command", races = { }, text = "Keep it up, and hit the weakest one until it's dead." }, -- 37
        { kind = "spell", name = "Hammer of Justice", races = { }, text = "Stun one while you heal, or a caster to stop its spell. You have no other way to stop one." }, -- 38
        { kind = "spell", name = "Repentance", races = { }, text = "A talent, from about 33: a person (humanoid) stands still for 6 seconds at most. A hit frees it, so keep Consecration away." }, -- 39
        { kind = "macro", name = "paladin/holy-light", races = { }, text = "At about half health, not later: hits slow it down." }, -- 40
        { kind = "spell", name = "Seal of the Crusader", races = { }, text = "Use it first, press your main button once, then your usual seal. It takes more Holy damage while you keep hitting it." }, -- 41
        { kind = "spell", name = "Hammer of Justice", races = { }, text = "A caster: stun it in the middle of its big spell or heal. Any other: stun it, and heal yourself." }, -- 42
        { kind = "macro", name = "paladin/bubble", races = { }, text = "At low health, press it, then heal. Until 34 you can't hit in it. After that you can, for half damage." }, -- 43
        { kind = "macro", name = "paladin/holy-light", races = { }, text = "Your big heal, 2.5 seconds: while it's stunned, or while your protection is up." }, -- 44
        { kind = "spell", name = "Lay on Hands", races = { }, text = "From 10, last of all, when your mana is gone too: it takes what's left, and fills your health. 20 minute wait." }, -- 45
        { kind = "macro", name = "paladin/holy-light", races = { }, text = "Heal yourself up with the mana you have left, then drink that back. It's quicker than eating." }, -- 46
        { kind = "macro", name = "paladin/flash-of-light", races = { }, text = "From 20: for a little missing health, it costs less." }, -- 47
        { kind = "do", name = "Always carry water", races = { }, text = "Out of mana, you can't heal or protect yourself. Drink at about half." }, -- 48
        { kind = "do", name = "Keep your weapon new", races = { }, text = "A better two-hander helps you more than any other piece. Do your class quest at about 20: it gives a good one." }, -- 49
        { kind = "do", name = "Eat cooked food", races = { }, text = "The food buff gives 5% more experience from kills." }, -- 50
        { kind = "spell", name = "Hammer of Justice", races = { }, text = "One enemy: stun it, then walk away." }, -- 51
        { kind = "macro", name = "paladin/bubble", races = { }, text = "Nothing can hurt you for 6 to 8 seconds, or 10 to 12 from 34. Heal in it, or run. 5 minute wait." }, -- 52
        { kind = "spell", name = "Blessing of Freedom", races = { }, text = "From 18: slowed or stuck in place? This frees you for 10 seconds. After the fight, put your usual blessing back." }, -- 53
        { kind = "do", name = "Run early", races = { }, text = "Run back the way you came, where the enemies are dead already. Not deeper in." }, -- 54
        { kind = "spell", name = "Righteous Fury", races = { }, text = "From 10: 80% more threat, and more again from Holy damage. Threat keeps enemies on you. It lasts 30 minutes, so look often." }, -- 55
        { kind = "spell", name = "Blessing of Kings", races = { }, text = "From 20, for you and anyone you're not sure about: 10% more of every stat for an hour. Healers can have Wisdom, from 14." }, -- 56
        { kind = "spell", name = "Blessing of Might", races = { }, text = "For friends who fight up close: more attack power. Each friend can have only one blessing from you." }, -- 57
        { kind = "do", name = "Mark a target", races = { }, text = "Put Skull on the enemy that should die first: a healer or caster if there is one. The group hits that one." }, -- 58
        { kind = "spell", name = "Seal of Fury", races = { }, text = "From 10, with your shield on, just before you go in. It lasts 30 seconds. With no seal up, Judgement is dark." }, -- 59
        { kind = "do", name = "Use a corner", races = { }, text = "Casters stay back and shoot. Step behind a corner, and they have to walk up to you." }, -- 60
        { kind = "spell", name = "Consecration", races = { }, text = "From 20, when they're all at your feet: Holy damage for 8 seconds, most of it to the first 4. It costs a lot of mana." }, -- 61
        { kind = "macro", name = "paladin/tank-main", races = { }, text = "Every time it's ready: Holy Shield first once you have it (a talent: block more, and each block hurts), then Holy Strike." }, -- 62
        { kind = "spell", name = "Judgement", races = { }, text = "Also in Tank Main: it makes that enemy attack you for 3 seconds, within 10 yards. Tab to one you could lose first." }, -- 63
        { kind = "spell", name = "Seal of Fury", races = { }, text = "Put it back when it runs out. Each of your hits also gives you a small shield that takes damage for you." }, -- 64
        { kind = "spell", name = "Hammer of Justice", races = { }, text = "You can't interrupt (stop a spell with a hit), so stun a caster, or a loose enemy: 3 seconds, more later. 1 minute wait." }, -- 65
        { kind = "spell", name = "Exorcism", races = { }, text = "From 20, only on Undead and Demons: a big Holy hit from up to 30 yards. Good for one that stays back." }, -- 66
        { kind = "do", name = "Watch the group", races = { }, text = "Look at who the enemies face, not only at your target. A loose one often runs to the healer." }, -- 67
        { kind = "spell", name = "Seal of Fury", races = { }, text = "Keep it up the whole fight. Judgement doesn't use it up, so you only press it every 30 seconds." }, -- 68
        { kind = "macro", name = "paladin/tank-main", races = { }, text = "Whenever it's ready. Once you have Holy Shield it starts with that: more blocks, and each block hurts the boss." }, -- 69
        { kind = "spell", name = "Consecration", races = { }, text = "Only with mana to spare. It's the first thing to leave out: you need mana for Judgement." }, -- 70
        { kind = "macro", name = "paladin/bulwark", races = { }, text = "With the talent, just before the big hits: for 8 seconds it takes as much damage as your full health. 5 minute wait." }, -- 71
        { kind = "do", name = "Turn it around", races = { }, text = "Face the boss away from the group. Some hit everyone in front of them." }, -- 72
        { kind = "macro", name = "paladin/tank-main", races = { }, text = "One left you? Select it, get within 10 yards, press: Judgement makes it attack you for 3 seconds. Then keep hitting it." }, -- 73
        { kind = "spell", name = "Swift Judgement", races = { }, text = "A talent, for emergencies: Judgement isn't ready and one is on your healer? This taunts it too. 1 minute wait." }, -- 74
        { kind = "spell", name = "Consecration", races = { }, text = "Many loose ones at the healer? Go and stand there, and press it under them." }, -- 75
        { kind = "spell", name = "Blessing of Protection", races = { }, text = "From 10: click the friend being hit, not yourself. Nothing physical hurts them for 6 seconds or more, but they can't attack." }, -- 76
        { kind = "macro", name = "paladin/bulwark", races = { }, text = "With the talent, before you're nearly dead. Until then it's Divine Protection: enemies leave you, so only as a last hope." }, -- 77
        { kind = "spell", name = "Lay on Hands", races = { }, text = "From 10: heals you or a friend by your full health, at once. It takes all your mana. 20 minute wait." }, -- 78
        { kind = "avoid", name = "Divine Shield", races = { }, text = "Not while you tank: nothing can hurt you, so they go for your friends. When it ends they come back. Use Bulwark." }, -- 79
        { kind = "do", name = "Drink first", races = { }, text = "Your mana is your threat. Below about half? Say so in chat, and drink before you pull." }, -- 80
        { kind = "macro", name = "paladin/flash-of-light", races = { }, text = "From 20: a cheap heal for you or a friend while the healer drinks. Then drink too." }, -- 81
        { kind = "spell", name = "Righteous Fury", races = { }, text = "Look if it's still on: it ends after 30 minutes. Without it, enemies leave you for the others." }, -- 82
        { kind = "spell", name = "Righteous Fury", races = { }, text = "Alone, only with Improved Righteous Fury (a talent): then you take less damage while it's on." }, -- 83
        { kind = "spell", name = "Seal of Fury", races = { }, text = "From 10: put it on as you walk up. With a shield on, each of your hits gives you a small shield that takes damage." }, -- 84
        { kind = "macro", name = "paladin/tank-main", races = { }, text = "Holy Strike and Judgement, whenever they're ready. Once you have Holy Shield, that's the first press, so press again." }, -- 85
        { kind = "spell", name = "Seal of Fury", races = { }, text = "Keep it up. Judgement doesn't use it up. With no seal, Judgement is dark." }, -- 86
        { kind = "do", name = "Shield or two-hander?", races = { }, text = "Until about 20, a two-hander kills faster. After that use a one-hander and shield: you can fight more at once." }, -- 87
        { kind = "do", name = "Press, then wait", races = { }, text = "Your mana starts to come back 5 seconds after your last spell. So use things close together, then only swing." }, -- 88
        { kind = "spell", name = "Consecration", races = { }, text = "From 20, when they're all next to you. The first 4 take the most damage. Leave it out when you're low on mana." }, -- 89
        { kind = "macro", name = "paladin/tank-main", races = { }, text = "Keep pressing it. Once you have Holy Shield it adds that: more blocks, and each one hurts the enemy you block." }, -- 90
        { kind = "spell", name = "Seal of Fury", races = { }, text = "Keep it up: small shields for you with every hit." }, -- 91
        { kind = "do", name = "Up to 4, up close", races = { }, text = "With Shield Specialization your blocks give you mana, so pick enemies that hit you. Casters give you no blocks." }, -- 92
        { kind = "macro", name = "paladin/flash-of-light", races = { }, text = "From 20: a quick heal for you when they've taken a bit off." }, -- 93
        { kind = "macro", name = "paladin/bulwark", races = { }, text = "With the talent: takes as much damage as your full health, for 8 seconds. Keep hitting. Until then, heal up inside it." }, -- 94
        { kind = "macro", name = "paladin/bulwark", races = { }, text = "Run while it holds: 8 seconds with the talent. Until then it's 6 or 8 seconds when nothing can hurt you." }, -- 95
        { kind = "do", name = "Up close only", races = { }, text = "Casters and shooters stay out of your circle, and you can't block a spell. Leave them, or kill them alone first." }, -- 96
        { kind = "do", name = "Shield and one-hander", races = { }, text = "Blocks are how you live, and with Shield Specialization they give you mana. No shield, no farming." }, -- 97
        { kind = "spell", name = "Righteous Fury", races = { }, text = "Once you have Improved Righteous Fury (a talent): you take less damage while it's on. It lasts 30 minutes." }, -- 98
        { kind = "do", name = "Retribution Aura", races = { }, text = "From 16: everything that hits you gets hurt. Hit too hard? Use Devotion Aura: more armor." }, -- 99
        { kind = "spell", name = "Blessing of Might", races = { }, text = "With no friend selected it goes on you. Drinking a lot? Use Blessing of Wisdom, from 14." }, -- 100
        { kind = "spell", name = "Seal of Fury", races = { }, text = "From 10, just before you go in: with a shield on, each of your hits gives you a small shield that takes damage." }, -- 101
        { kind = "do", name = "One more, then back up", races = { }, text = "Hit the one on the outside, pick up the next, and walk backward until all of them are in front of you." }, -- 102
        { kind = "do", name = "Never turn your back", races = { }, text = "You can't block, parry or dodge what's behind you. Look at them, even while you move." }, -- 103
        { kind = "do", name = "Start with two", races = { }, text = "Healthy and with mana left at the end? Take one more next time. Most of what you do works on up to 4." }, -- 104
        { kind = "spell", name = "Consecration", races = { }, text = "From 20, when the last one is in and you stand still. The first 4 take the most. Again only if they'll live through it." }, -- 105
        { kind = "macro", name = "paladin/tank-main", races = { }, text = "Again and again: Holy Strike and Judgement. Once you have Holy Shield, that comes first: each block hurts the enemy." }, -- 106
        { kind = "spell", name = "Seal of Fury", races = { }, text = "Back on when it runs out, every 30 seconds." }, -- 107
        { kind = "spell", name = "Hammer of Justice", races = { }, text = "On one that runs away, before it brings friends. Or for a heal that nobody slows. 1 minute wait." }, -- 108
        { kind = "do", name = "Only one left? Just swing", races = { }, text = "No more Consecration for a single one. Keep that mana for a heal." }, -- 109
        { kind = "macro", name = "paladin/bulwark", races = { }, text = "With the talent: takes as much damage as your full health, for 8 seconds. 5 minute wait, or 4 with Sacred Duty." }, -- 110
        { kind = "macro", name = "paladin/holy-light", races = { }, text = "Your big heal, 2.5 seconds. Cast it while Bulwark takes the hits for you." }, -- 111
        { kind = "spell", name = "Lay on Hands", races = { }, text = "From 10, last of all: fills your health, and takes the mana you have left. 20 minute wait." }, -- 112
        { kind = "do", name = "Or run early", races = { }, text = "Back the way you came, where they're dead already. You run faster with Pursuit of Justice, a talent." }, -- 113
        { kind = "macro", name = "paladin/flash-of-light", races = { }, text = "From 20: heal yourself with the mana you have left, then drink it back." }, -- 114
        { kind = "do", name = "A full drink each time?", races = { }, text = "Then take fewer, or use Consecration once. Healthy but out of mana means too much Consecration." }, -- 115
        { kind = "do", name = "Look at your shield", races = { }, text = "Blocks wear it out fast. Repair before you start, or carry a second one." }, -- 116
        { kind = "do", name = "Green names? Move on", races = { }, text = "When their names turn green, they give less experience. Find the next place at your level." }, -- 117
        { kind = "spell", name = "Hammer of Justice", races = { }, text = "No Judgement ready? Stun the loose one, and stand next to it when it wakes up." }, -- 118
        { kind = "do", name = "Keep an aura on", races = { }, text = "Retribution Aura from 16: whatever hits your group gets hurt. Is the group dying a lot? Use Devotion Aura: more armor." }, -- 119
        { kind = "spell", name = "Blessing of Kings", races = { }, text = "From 20, for the tank and anyone you're not sure about: 10% more of every stat, for an hour. For casters, Wisdom, from 14." }, -- 120
        { kind = "spell", name = "Blessing of Might", races = { }, text = "Before the fight, for friends who fight up close. Each friend can have one blessing from you." }, -- 121
        { kind = "spell", name = "Oath of Light", races = { }, text = "A talent, from about 37: on the tank. Your heals on the tank are bigger, for an hour." }, -- 122
        { kind = "do", name = "Select the tank", races = { }, text = "Click the tank's party frame once, and leave it selected. All your heal keys then go to the tank." }, -- 123
        { kind = "macro", name = "paladin/flash-of-light", races = { }, text = "From 20, your main heal: small, quick and cheap. Cast it again and again." }, -- 124
        { kind = "macro", name = "paladin/holy-light", races = { }, text = "Your only heal until 20. After that, for big damage: a lot of health, but slow and expensive, so start early." }, -- 125
        { kind = "do", name = "A fast Holy Light", races = { }, text = "From about 40, a crit from Flash of Light makes Holy Light 1 second faster, for 15 seconds. That's the time to use it." }, -- 126
        { kind = "macro", name = "paladin/exorcism-then-holy-shock", races = { }, text = "From about 42 it's Holy Shock: an instant heal, bigger than Flash of Light. Press it when it's ready and the tank is hurt. 10 second wait." }, -- 127
        { kind = "spell", name = "Divine Favor", races = { }, text = "A talent, from about 38: your next heal is a sure crit. Then Holy Light. 2 minute wait." }, -- 128
        { kind = "do", name = "Stop a heal you don't need", races = { }, text = "Is the tank full before your cast ends? Take a step: the cast stops, and you keep the mana." }, -- 129
        { kind = "do", name = "Click who you heal", races = { }, text = "Click the hurt player's frame, heal, then click the tank's frame again." }, -- 130
        { kind = "macro", name = "paladin/flash-of-light", races = { }, text = "From 20, for one friend at a time. Then go back to the tank." }, -- 131
        { kind = "macro", name = "paladin/blessing-or-vigil", races = { }, text = "From about 52, in a fight, it's Light's Vigil: put it on one friend, best just before everyone gets hurt." }, -- 132
        { kind = "macro", name = "paladin/exorcism-then-holy-shock", races = { }, text = "On the friend with Light's Vigil, within 30 seconds: Holy Shock now heals their whole party." }, -- 133
        { kind = "macro", name = "paladin/cleanse", races = { }, text = "From 8: takes a poison and a disease off a friend. From 42 it takes off magic too." }, -- 134
        { kind = "do", name = "Stop casting for 5 seconds", races = { }, text = "That's when all your mana starts to come back. From about 16 a talent lets 30% of it come back while you cast, too." }, -- 135
        { kind = "macro", name = "paladin/seal-of-light-then-wisdom", races = { }, text = "From 30, then select the enemy and press Solo Main. Hits on it can heal your friends, or give mana from 38." }, -- 136
        { kind = "macro", name = "paladin/solo-main", races = { }, text = "With that seal up, once, within 10 yards: its Judgement stays on the enemy for 40 seconds, and your own swings keep it there." }, -- 137
        { kind = "do", name = "Drink between pulls", races = { }, text = "Whenever you're not near full. Say so in chat, and the tank will wait. Fill your bags with water before you go in." }, -- 138
        { kind = "spell", name = "Redemption", races = { }, text = "From a class quest at 12: brings a dead friend back, but only after the fight." }, -- 139
        { kind = "do", name = "Walk to the tank", races = { }, text = "An enemy on you? Bring it to the tank. If you run away, the tank can't reach it." }, -- 140
        { kind = "spell", name = "Hammer of Justice", races = { }, text = "From 8: stuns the enemy on you, so you can finish a heal. It also stops a dangerous spell. 1 minute wait." }, -- 141
        { kind = "macro", name = "paladin/bubble", races = { }, text = "Nothing can hurt you for 6 to 8 seconds, or 10 to 12 from 34, and you can still heal. Enemies on you go to someone else." }, -- 142
        { kind = "do", name = "Who to save first", races = { }, text = "The tank, then yourself, then the others. With no tank or no healer, everyone dies." }, -- 143
        { kind = "spell", name = "Lay on Hands", races = { }, text = "From 10, when your mana is gone and the tank is dying: a huge heal at once. 20 minute wait." }, -- 144
        { kind = "spell", name = "Seal of Righteousness", races = { }, text = "Put it on as you walk up: more damage with every hit. It lasts 30 seconds." }, -- 145
        { kind = "macro", name = "paladin/solo-main", races = { }, text = "Holy Strike and Judgement, whenever they're ready. With no seal up, Judgement is dark." }, -- 146
        { kind = "macro", name = "paladin/seal-of-light-then-wisdom", races = { }, text = "From 30, instead of your damage seal: your hits can heal you. From 38 it's Wisdom: they can give you mana." }, -- 147
        { kind = "macro", name = "paladin/exorcism-then-holy-shock", races = { }, text = "From 20 it's Exorcism: only Undead and Demons. From about 42 it's Holy Shock: heals you at once." }, -- 148
        { kind = "spell", name = "Hammer of Justice", races = { }, text = "Losing health? Stun it for 3 seconds. That's time for one Holy Light that nothing slows down." }, -- 149
        { kind = "macro", name = "paladin/holy-light", races = { }, text = "Right after the stun. It takes 2.5 seconds. With an enemy hitting you, it heals you." }, -- 150
        { kind = "spell", name = "Hammer of Justice", races = { }, text = "Stun one, and heal or hit the other in that time. 1 minute wait." }, -- 151
        { kind = "macro", name = "paladin/flash-of-light", races = { }, text = "From 20: takes 1.5 seconds, so it's easier to finish while they hit you. Use it early." }, -- 152
        { kind = "macro", name = "paladin/seal-of-light-then-wisdom", races = { }, text = "A long fight: from 30 your hits can heal you, from 38 they can give you mana." }, -- 153
        { kind = "spell", name = "Consecration", races = { }, text = "From 20, for 3 or more, with plenty of mana: Holy damage to all around you for 8 seconds." }, -- 154
        { kind = "macro", name = "paladin/bubble", races = { }, text = "Too many? Press it and heal to full inside. From 34 it's 10 to 12 seconds. 5 minute wait." }, -- 155
        { kind = "macro", name = "paladin/holy-light", races = { }, text = "While it's stunned, or inside your bubble. From about 14 your talent also helps: hits often don't slow it." }, -- 156
        { kind = "macro", name = "paladin/exorcism-then-holy-shock", races = { }, text = "From about 42 it's Holy Shock: heals you at once, even while you run." }, -- 157
    },
    priest = {
        { kind = "do", name = "Select the tank", races = { }, text = "Click the tank's party frame once, and leave it selected. All your heal keys then go to the tank." }, -- 1
        { kind = "macro", name = "priest/buffs", races = { }, text = "Fortitude on everyone: it lasts an hour. With no friend selected it's Inner Fire, your own armor." }, -- 2
        { kind = "macro", name = "priest/mouseover-shield", races = { }, text = "On the tank, just before the pull: it takes the first hits. A warrior still gets rage from them." }, -- 3
        { kind = "macro", name = "priest/mouseover-renew", races = { }, text = "On the tank as the pull starts. It heals for 15 seconds while you do something else." }, -- 4
        { kind = "spell", name = "Fear Ward", races = { }, text = "From 20, on the tank, when these enemies can fear. It stops the next fear, for up to 3 minutes." }, -- 5
        { kind = "macro", name = "priest/mouseover-renew", races = { }, text = "Keep it on the tank all fight. It has no cast time, so it works on the move too." }, -- 6
        { kind = "spell", name = "Penance", races = { }, text = "A talent, from 30: your best heal, whenever it's ready and the tank is hurt. Stand still for its 2 seconds." }, -- 7
        { kind = "macro", name = "priest/heal", races = { }, text = "Your main heal from 16. It takes 3 seconds, so start it before the tank is low." }, -- 8
        { kind = "macro", name = "priest/quick-heal", races = { }, text = "Your main heal until 16. From 20 it's Flash Heal: quick but expensive, so only when the tank could die." }, -- 9
        { kind = "macro", name = "priest/mouseover-shield", races = { }, text = "Before a hard hit, not after it. Then you can't shield that person again for 15 seconds." }, -- 10
        { kind = "do", name = "Stop a heal you don't need", races = { }, text = "Is the tank full before your cast ends? Take a step: the cast stops, and you keep the mana." }, -- 11
        { kind = "spell", name = "Berserking", races = { "troll" }, text = "The tank is losing health fast? You cast your heals 10% faster for 15 seconds. 3 minute wait." }, -- 12
        { kind = "spell", name = "Eureka!", races = { "gnome" }, text = "Direct heals, such as Heal and Flash Heal, do 10% more and cost 10% less for 8 seconds. Not Renew. 2 minute wait." }, -- 13
        { kind = "do", name = "Click who you heal", races = { }, text = "Click the hurt player's frame, heal, then click the tank's frame again." }, -- 14
        { kind = "macro", name = "priest/mouseover-renew", races = { }, text = "For someone who lost a little health. It's often all they need." }, -- 15
        { kind = "macro", name = "priest/quick-heal", races = { }, text = "For someone who is low. Then go back to the tank." }, -- 16
        { kind = "macro", name = "priest/mouseover-shield", races = { }, text = "For someone about to die: it works at once, and buys time for a heal." }, -- 17
        { kind = "spell", name = "Prayer of Healing", races = { }, text = "From 30, when three or more are low: it heals the whole party. It takes 3 seconds and a lot of mana." }, -- 18
        { kind = "macro", name = "priest/dispel-magic", races = { }, text = "From 18: takes a harmful magic effect off a friend. They don't always wear off quickly, and some kill." }, -- 19
        { kind = "macro", name = "priest/cure-disease", races = { }, text = "From 14: takes a disease off a friend. Until 30, Group Heal on your heal page does the same." }, -- 20
        { kind = "do", name = "Stop casting for 5 seconds", races = { }, text = "That's when your mana starts to come back. The Meditation talent lets half of it come back while you cast, too." }, -- 21
        { kind = "spell", name = "Shoot", races = { }, text = "Select an enemy and use your wand: it's free, and your mana still comes back. Heal keys go to whoever that enemy hits." }, -- 22
        { kind = "spell", name = "Shadow Word: Pain", races = { }, text = "Only with plenty of mana, on enemies that will live a while. It costs mana and starts the 5 seconds again." }, -- 23
        { kind = "spell", name = "Inner Focus", races = { }, text = "A talent: your next spell is free. Use it often, with your biggest heal, not only in an emergency." }, -- 24
        { kind = "spell", name = "Dark Sacrifice", races = { "undead" }, text = "From 20: gives you mana for your own health, over 15 seconds. Use it when nothing is hitting you. 10 minute wait." }, -- 25
        { kind = "do", name = "Drink between pulls", races = { }, text = "Whenever you're not near full. Say so in chat, and the tank will wait. Fill your bags with water before you go in." }, -- 26
        { kind = "spell", name = "Fade", races = { }, text = "An enemy comes for you? Press it. It goes back to the tank for 10 seconds, and the tank has to hold it by then." }, -- 27
        { kind = "do", name = "Walk to the tank", races = { }, text = "Bring the enemy to the tank. If you run away, the tank can't reach it." }, -- 28
        { kind = "macro", name = "priest/mouseover-shield", races = { }, text = "On yourself: click your own frame first. While it holds, hits don't slow your heals." }, -- 29
        { kind = "do", name = "Who to save first", races = { }, text = "The tank, then yourself, then the others. With no tank or no healer, everyone dies." }, -- 30
        { kind = "spell", name = "Shackle Undead", races = { }, text = "From 20: holds one undead enemy for 30 seconds. Tell the group: any damage sets it free." }, -- 31
        { kind = "spell", name = "Desperate Prayer", races = { "dwarf" }, text = "Heals you at once, for no mana. 10 minute wait." }, -- 32
        { kind = "avoid", name = "Psychic Scream", races = { }, text = "Not in a dungeon: they run off, and can bring more back with them. Only when you're all about to die anyway." }, -- 33
        { kind = "macro", name = "priest/buffs", races = { }, text = "Inner Fire on you, from 12: a lot of armor. Select yourself, and it's Fortitude." }, -- 34
        { kind = "macro", name = "priest/mouseover-shield", races = { }, text = "On yourself, just before you start. While it holds, hits don't slow your casts. An easy enemy? Leave it out." }, -- 35
        { kind = "do", name = "Start from far away", races = { }, text = "Your spells reach 30 yards. The enemy loses health while it walks to you." }, -- 36
        { kind = "macro", name = "priest/disc-solo-main", races = { }, text = "Press it until your wand starts, then stop. Holy Fire opens from 20, and Penance from 30." }, -- 37
        { kind = "spell", name = "Shoot", races = { }, text = "Your wand stopped? Stand still and press this once. It's free, and your mana comes back while you shoot." }, -- 38
        { kind = "macro", name = "priest/mind-blast-then-penance", races = { }, text = "A longer fight: again whenever it's ready. From 30 it's Penance." }, -- 39
        { kind = "spell", name = "Smite", races = { }, text = "Until 40, only when the enemy has a lot of health left, or you have no wand. After that, between Penances." }, -- 40
        { kind = "spell", name = "Shadow Word: Pain", races = { }, text = "Is someone else after the same enemy? Start with this: it's instant, so the kill counts for you." }, -- 41
        { kind = "macro", name = "priest/mouseover-renew", races = { }, text = "Losing health? Put it on yourself, then go on with your wand." }, -- 42
        { kind = "do", name = "Nearly dead? No spells", races = { }, text = "Let the wand do it. A spell now costs mana, and you wait 5 seconds longer for more." }, -- 43
        { kind = "macro", name = "priest/mouseover-shield", races = { }, text = "First, and again when it's allowed: 15 seconds after the last one." }, -- 44
        { kind = "spell", name = "Shadow Word: Pain", races = { }, text = "On each one, if you mean to fight them all. Then use your wand on the weakest." }, -- 45
        { kind = "macro", name = "priest/mouseover-renew", races = { }, text = "Keep it on yourself the whole fight." }, -- 46
        { kind = "spell", name = "Psychic Scream", races = { }, text = "From 14, too many: 2 of them run for 8 seconds, and more from 28. Open ground only. Pain on them can end it early." }, -- 47
        { kind = "spell", name = "Shackle Undead", races = { }, text = "From 20: holds one undead enemy for 30 seconds, while you kill the other. Don't hit it." }, -- 48
        { kind = "avoid", name = "Fade", races = { }, text = "It's for groups. When you're alone, there's nobody else for them to go to." }, -- 49
        { kind = "spell", name = "Berserking", races = { "troll" }, text = "You cast 10% faster for 15 seconds, to kill the first one sooner. 3 minute wait." }, -- 50
        { kind = "spell", name = "Eureka!", races = { "gnome" }, text = "Direct spells, such as Smite and Mind Blast, do 10% more and cost 10% less for 8 seconds. Not your DoTs. 2 minute wait." }, -- 51
        { kind = "spell", name = "Elune's Light", races = { "night-elf" }, text = "10% more crit chance for 15 seconds, to kill the first one sooner. 3 minute wait." }, -- 52
        { kind = "do", name = "Drink at half mana", races = { }, text = "That's every fight or two. With no mana you can't shield, heal or fear. Always carry water." }, -- 53
        { kind = "spell", name = "Cannibalize", races = { "undead" }, text = "Next to a dead humanoid or undead: 10 seconds, and it brings back health and mana. 2 minute wait." }, -- 54
        { kind = "do", name = "Spirit Tap? Go on", races = { }, text = "With this talent, a kill makes your mana come back faster for 15 seconds. Walk to the next enemy, don't cast." }, -- 55
        { kind = "do", name = "Buy a better wand", races = { }, text = "It's your most important item until about 40. Look at the auction house at 5, 13 and 26." }, -- 56
        { kind = "do", name = "Eat cooked food", races = { }, text = "The food buff gives 5% more experience from kills." }, -- 57
        { kind = "spell", name = "Psychic Scream", races = { }, text = "From 14, first: they run for 8 seconds, and you go the other way. Don't hit them." }, -- 58
        { kind = "macro", name = "priest/mind-blast-then-penance", races = { }, text = "From 30: press Escape so nothing is selected, then this. Penance heals you, a lot, in 2 seconds. Stand still." }, -- 59
        { kind = "macro", name = "priest/mouseover-shield", races = { }, text = "On yourself, before you turn and run." }, -- 60
        { kind = "macro", name = "priest/mouseover-renew", races = { }, text = "On yourself while you run: it's instant." }, -- 61
        { kind = "do", name = "Drink a health potion", races = { }, text = "Always carry some. It works even when you have no mana left." }, -- 62
        { kind = "do", name = "Run early", races = { }, text = "Run back the way you came, where the enemies are dead already. Not deeper in." }, -- 63
        { kind = "macro", name = "priest/mouseover-shield", races = { }, text = "On the tank before a big pull. It costs you a lot of mana, so not on every one. A warrior still gets rage." }, -- 64
        { kind = "spell", name = "Prayer of Mending", races = { }, text = "A talent, from about 43: whenever it's ready. It heals the tank at the next hit, then jumps to someone else." }, -- 65
        { kind = "spell", name = "Greater Heal", races = { }, text = "From 40, for a tank who takes big hits. It's slow, so start it early." }, -- 66
        { kind = "macro", name = "priest/solo-main", races = { }, text = "Press it until your wand starts, then stop: a big spell, Shadow Word: Pain, Smite, wand. Holy Fire opens from 20." }, -- 67
        { kind = "spell", name = "Mind Blast", races = { }, text = "A longer fight: again whenever it's ready." }, -- 68
        { kind = "spell", name = "Shadowform", races = { }, text = "A talent, from about 41: turn it on and leave it on. More Shadow damage for half the mana, but no heals." }, -- 69
        { kind = "do", name = "Give the tank 3 seconds", races = { }, text = "Let the tank hit everything first. Hit early, and the enemies turn to you." }, -- 70
        { kind = "do", name = "Hit Skull", races = { }, text = "Attack the marked enemy, or the tank's target. That's the one the tank holds best." }, -- 71
        { kind = "macro", name = "priest/shadow-solo-main", races = { }, text = "Two presses to start: Mind Blast, then Shadow Word: Pain." }, -- 72
        { kind = "spell", name = "Devouring Plague", races = { }, text = "From 20, after Pain, and again when it's ready. Low on mana? Leave it out until Devouring Contagion halves its cost." }, -- 73
        { kind = "spell", name = "Vampiric Embrace", races = { }, text = "A talent, from about 30: for 30 seconds your Shadow damage heals the whole party. Good on a boss." }, -- 74
        { kind = "spell", name = "Mind Blast", races = { }, text = "Whenever it's ready. It makes a lot of threat: wait a little if the enemy turns to you." }, -- 75
        { kind = "spell", name = "Mind Flay", races = { }, text = "A talent, from about 22: between the others. Let it finish: each part hits harder than the one before." }, -- 76
        { kind = "spell", name = "Shadow Word: Pain", races = { }, text = "Put it back when it runs out, not before." }, -- 77
        { kind = "spell", name = "Shoot", races = { }, text = "Low on mana? Use your wand until some comes back." }, -- 78
        { kind = "spell", name = "Shadow Word: Pain", races = { }, text = "On each enemy that will live a while: press it, Tab, press it again. It costs mana, so not when you're low." }, -- 79
        { kind = "spell", name = "Devouring Plague", races = { }, text = "On the enemy that dies first. With Devouring Contagion it then jumps to 2 others." }, -- 80
        { kind = "spell", name = "Mind Flay", races = { }, text = "A talent, from about 22: then stay on Skull with this, and Mind Blast whenever it's ready." }, -- 81
        { kind = "spell", name = "Vampiric Embrace", races = { }, text = "The party is hurt: on Skull. You need mana: on one that's nearly dead, for Spirit Tap." }, -- 82
        { kind = "spell", name = "Shoot", races = { }, text = "Finish enemies with your wand. A kill by you sets off Spirit Tap: your mana comes back faster." }, -- 83
        { kind = "spell", name = "Berserking", races = { "troll" }, text = "You cast 10% faster for 15 seconds. For a boss, or a big pack. 3 minute wait." }, -- 84
        { kind = "spell", name = "Eureka!", races = { "gnome" }, text = "For a boss, just before Mind Blast: direct hits do 10% more and cost 10% less for 8 seconds. Not your DoTs. 2 minute wait." }, -- 85
        { kind = "spell", name = "Elune's Light", races = { "night-elf" }, text = "10% more crit chance for 15 seconds. For a boss, or a big pack. 3 minute wait." }, -- 86
        { kind = "spell", name = "Fade", races = { }, text = "An enemy comes for you? Press it, and stop casting. After 10 seconds it comes back, unless the tank has it." }, -- 87
        { kind = "macro", name = "priest/quick-heal", races = { }, text = "Is the healer down? Leave Shadowform, and heal the tank from your heal page." }, -- 88
        { kind = "spell", name = "Silence", races = { }, text = "A talent, close to 60: stops a caster's spell, and it can't cast for 5 seconds." }, -- 89
        { kind = "avoid", name = "Psychic Scream", races = { }, text = "Not in a dungeon: they run off, and can bring more back with them." }, -- 90
        { kind = "macro", name = "priest/shadow-solo-main", races = { }, text = "Press it until Shadow Word: Pain is on. Keep pressing for your wand, then stop." }, -- 91
        { kind = "spell", name = "Devouring Plague", races = { }, text = "From 20, on an enemy with a lot of health: it heals you too. Expensive until Devouring Contagion." }, -- 92
        { kind = "spell", name = "Mind Flay", races = { }, text = "A talent, from about 22: it slows the enemy too. Until Shadowform, only when you have mana to spare." }, -- 93
        { kind = "macro", name = "priest/renew-then-vampiric-embrace", races = { }, text = "Until about 30 it's Renew, for you. Then Vampiric Embrace: your Shadow damage heals you for 30 seconds." }, -- 94
        { kind = "spell", name = "Shoot", races = { }, text = "Finish with your wand. It's free, and your mana comes back while you shoot." }, -- 95
        { kind = "macro", name = "priest/renew-then-vampiric-embrace", races = { }, text = "Renew on yourself. From about 30, Vampiric Embrace on the enemy you're killing." }, -- 96
        { kind = "do", name = "Leave Shadowform", races = { }, text = "You can't heal in it. Shadow can heal leveling dungeons, but your mana runs out sooner than a healer's." }, -- 97
        { kind = "macro", name = "priest/cure-disease", races = { }, text = "From 14: takes a disease off a friend. From 32 it keeps curing for 20 seconds." }, -- 98
    },
    rogue = {
        { kind = "do", name = "Poison both weapons", races = { }, text = "From 20, after your class quest: Instant Poison on both. From 30, Deadly Poison on the second one. It lasts 30 minutes." }, -- 1
        { kind = "macro", name = "rogue/stealth-or-riposte", races = { }, text = "As the tank gets ready. You walk slowly in it, so start early. Your number keys change while you're in Stealth." }, -- 2
        { kind = "spell", name = "Sap", races = { }, text = "From 10, before the fight: takes one person (a humanoid) out for 25 seconds, up to 45 at level 48. You stay in Stealth." }, -- 3
        { kind = "do", name = "Ask who to sap", races = { }, text = "Let the tank pick, and not Skull. Then the tank pulls the others. Any damage wakes the sapped one." }, -- 4
        { kind = "do", name = "Give the tank 3 seconds", races = { }, text = "Let the tank hit everything first. Hit early, and the enemies turn to you." }, -- 5
        { kind = "do", name = "Get behind Skull", races = { }, text = "Skull is the marked enemy: it dies first. Stay at its back, away from the hits the tank takes." }, -- 6
        { kind = "spell", name = "Garrote", races = { }, text = "From 14, in Stealth and behind it: your first hit on a boss. It does damage for 18 seconds." }, -- 7
        { kind = "spell", name = "Sinister Strike", races = { }, text = "Your builder: each hit puts 1 combo point on that enemy, up to 5. Press it whenever nothing else here fits." }, -- 8
        { kind = "spell", name = "Slice and Dice", races = { }, text = "From 10: you attack faster. Press it at 1 or 2 points, and again each time it runs out. This comes before Eviscerate." }, -- 9
        { kind = "spell", name = "Eviscerate", races = { }, text = "Slice and Dice is running? Then 4 or 5 points go here. With fewer points, only when the enemy is nearly dead." }, -- 10
        { kind = "spell", name = "Shank", races = { }, text = "From 24, whenever it's ready: it gives you Energy back. Not when your Energy is nearly full." }, -- 11
        { kind = "spell", name = "Adrenaline Rush", races = { }, text = "A talent, from about 42, for a boss: Energy comes back twice as fast. It goes with Blade Flurry, on the same press. 5 minute wait." }, -- 12
        { kind = "spell", name = "Blade Flurry", races = { }, text = "A talent, from about 32: for 15 seconds you also hit a second enemy. Start it with a lot of Energy. 2 minute wait." }, -- 13
        { kind = "spell", name = "Blood Fury", races = { "orc" }, text = "10% more attack power for 15 seconds. Good with Blade Flurry, or on a boss. 2 minute wait." }, -- 14
        { kind = "do", name = "Points stay behind", races = { }, text = "Combo points stay on the enemy you hit. Build on another one, and they're lost. So spend them before you switch." }, -- 15
        { kind = "spell", name = "Slice and Dice", races = { }, text = "Skull is nearly dead, and the next one is healthy? Spend your points here: you stay fast for the next one." }, -- 16
        { kind = "do", name = "Don't wake the sapped one", races = { }, text = "Any damage ends a Sap or a sheep. No Blade Flurry when one of them is near you." }, -- 17
        { kind = "spell", name = "Berserking", races = { "troll" }, text = "You attack 10% faster for 15 seconds. Good on a big pack, or on a boss. 3 minute wait." }, -- 18
        { kind = "spell", name = "Eureka!", races = { "gnome" }, text = "Your abilities hit 10% harder and cost 10% less Energy for 8 seconds. Not your bleeds. Fill your Energy first. 2 minute wait." }, -- 19
        { kind = "spell", name = "Elune's Light", races = { "night-elf" }, text = "10% more crit chance for 15 seconds. Good on a big pack, or on a boss. 3 minute wait." }, -- 20
        { kind = "spell", name = "Kick", races = { }, text = "From 12, while an enemy casts: stops the spell, and that kind of magic for 5 seconds. Keep 25 Energy ready for it." }, -- 21
        { kind = "spell", name = "Gouge", races = { }, text = "Kick isn't ready? This stops a cast too. The enemy must face you. It then stands still for 4 seconds, if nobody hits it." }, -- 22
        { kind = "spell", name = "Kidney Shot", races = { }, text = "From 30, a finisher: a stun, and longer with more points. It stops a cast too, but some enemies can't be stunned." }, -- 23
        { kind = "macro", name = "rogue/opener", races = { }, text = "From 26, in Stealth, it's Cheap Shot: a 4 second stun, good on a caster. Until then it's Sinister Strike." }, -- 24
        { kind = "spell", name = "Sprint", races = { }, text = "From 10: is a caster standing far back? Run to it, and Kick. A long wait, up to 5 minutes." }, -- 25
        { kind = "do", name = "Stop, and go to the tank", races = { }, text = "Stop attacking, and walk to the tank. If you run away, the tank can't reach the enemy." }, -- 26
        { kind = "spell", name = "Evasion", races = { }, text = "From 8: you dodge many more hits for 15 seconds, while the tank takes the enemy back. A long wait, up to 5 minutes." }, -- 27
        { kind = "spell", name = "Vanish", races = { }, text = "From 22: you hide, and your threat is gone. Start again once the tank has them. Uses Flash Powder. Up to 5 minutes' wait." }, -- 28
        { kind = "spell", name = "Gouge", races = { }, text = "Is one hitting the healer? Get in front of it and press this: it stands still for 4 seconds, if nobody hits it." }, -- 29
        { kind = "spell", name = "Blind", races = { }, text = "From 34: one enemy near you wanders for 10 seconds. Any damage ends it. Uses Blinding Powder. Up to 5 minutes' wait." }, -- 30
        { kind = "do", name = "Bandage yourself", races = { }, text = "You have no heal of your own. Learn First Aid: a bandage is quicker than food." }, -- 31
        { kind = "spell", name = "Cannibalize", races = { "undead" }, text = "Next to a dead humanoid or undead: 10 seconds, and it brings back health. Don't move. 2 minute wait." }, -- 32
        { kind = "spell", name = "Read Leyline", races = { "skyborne-high-order" }, text = "Your health comes back faster for 15 seconds. Twice as good near a ley line. 2 minute wait." }, -- 33
        { kind = "do", name = "Open the locks", races = { }, text = "Learn Pick Lock. It opens locked chests for the group, and some locked doors in dungeons." }, -- 34
        { kind = "do", name = "Put poison on again", races = { }, text = "Is it gone? Click the poison in your bag, then the weapon. Vanish and Blind need powders: do you still have some?" }, -- 35
        { kind = "macro", name = "rogue/stealth", races = { }, text = "As the tank gets ready. You walk slowly in it, so start early. Your number keys change while you're in Stealth." }, -- 36
        { kind = "macro", name = "rogue/stealth-or-riposte", races = { }, text = "Wait for full Energy first: from 18, your next attack then costs less. A weak enemy? Just walk up and hit it." }, -- 37
        { kind = "do", name = "Come from behind", races = { }, text = "Enemies see you later from there. Does one turn to you? Step back, and try from another side." }, -- 38
        { kind = "do", name = "Look for an eye", races = { }, text = "An enemy with an eye over its head finds you in Stealth. Leave Stealth, or go around it." }, -- 39
        { kind = "macro", name = "rogue/pick-pocket-cheap-shot", races = { }, text = "On a person (a humanoid): takes some money first. From 26, the same press is Cheap Shot, a 4 second stun." }, -- 40
        { kind = "macro", name = "rogue/opener", races = { }, text = "On anything else. From 26, Cheap Shot: a 4 second stun and 2 combo points. Until 26 it's Sinister Strike." }, -- 41
        { kind = "spell", name = "Garrote", races = { }, text = "From 14, behind it: damage for at least 18 seconds. For an enemy with a lot of health. After 26, Cheap Shot is safer." }, -- 42
        { kind = "spell", name = "Riposte", races = { }, text = "A talent, from 22: ready after you parry a hit. Cheap and strong, and the enemy loses its weapon for 6 seconds." }, -- 43
        { kind = "spell", name = "Eviscerate", races = { }, text = "At 5 points, or with fewer when the enemy is nearly dead. More points hit harder." }, -- 44
        { kind = "spell", name = "Slice and Dice", races = { }, text = "From 10: you attack faster. Use it at 1 or 2 points when another enemy is near, so it helps on both." }, -- 45
        { kind = "do", name = "Let Energy come back", races = { }, text = "You get about 10 a second. Out of Energy? Keep hitting with your weapons, and wait. A full bar is wasted." }, -- 46
        { kind = "spell", name = "Adrenaline Rush", races = { }, text = "A talent, from about 42, for a strong enemy: Energy comes back twice as fast. Blade Flurry goes with it. 5 minute wait." }, -- 47
        { kind = "spell", name = "Kick", races = { }, text = "From 12, while it casts: stops the spell, and that kind of magic for 5 seconds. Keep 25 Energy ready for it." }, -- 48
        { kind = "spell", name = "Gouge", races = { }, text = "Kick isn't ready? This stops a cast too. It must face you. Then it stands still for 4 seconds, until something hurts it." }, -- 49
        { kind = "spell", name = "Kidney Shot", races = { }, text = "From 30, a finisher: a stun, and longer with more points. Good against a cast, or one that hits hard." }, -- 50
        { kind = "do", name = "Crippling Poison", races = { }, text = "From 20, on one weapon, where enemies run away when they're nearly dead. It can make them half as fast." }, -- 51
        { kind = "spell", name = "Sap", races = { }, text = "From 10, in Stealth: takes one person (a humanoid) out for 25 seconds, up to 45 at level 48. Now attack the other." }, -- 52
        { kind = "spell", name = "Blade Flurry", races = { }, text = "A talent, from about 32: for 15 seconds you also hit a second enemy. Not next to one you sapped. 2 minute wait." }, -- 53
        { kind = "spell", name = "Evasion", races = { }, text = "From 8, two on you: press it early, not when you're nearly dead. You dodge many more hits for 15 seconds." }, -- 54
        { kind = "spell", name = "Slice and Dice", races = { }, text = "The first one is nearly dead? Spend your points here: you stay fast for the next one. Points don't move with you." }, -- 55
        { kind = "spell", name = "Gouge", races = { }, text = "On the second one: it stands still for 4 seconds, if you don't hit it. It must face you." }, -- 56
        { kind = "spell", name = "Blood Fury", races = { "orc" }, text = "10% more attack power for 15 seconds. For two enemies, or one strong one. 2 minute wait." }, -- 57
        { kind = "spell", name = "Berserking", races = { "troll" }, text = "You attack 10% faster for 15 seconds. For two enemies, or one strong one. 3 minute wait." }, -- 58
        { kind = "spell", name = "Elune's Light", races = { "night-elf" }, text = "10% more crit chance for 15 seconds. For two enemies, or one strong one. 3 minute wait." }, -- 59
        { kind = "do", name = "Bandage first, then eat", races = { }, text = "Learn First Aid: a bandage heals faster than food. It teaches you to make healing potions too." }, -- 60
        { kind = "do", name = "Poison both weapons", races = { }, text = "From 20, after your class quest: Instant Poison on both. It lasts 30 minutes, so look now and then." }, -- 61
        { kind = "do", name = "Keep a good weapon", races = { }, text = "Learn Dual Wield at 10: a weapon in each hand. A slow one in your main hand, not a dagger: Sinister Strike hits harder." }, -- 62
        { kind = "do", name = "How to put poison on", races = { }, text = "Make it yourself. Click the poison in your bag, then the weapon. Still some old poison on it? Say yes to replace it." }, -- 63
        { kind = "do", name = "Eat cooked food", races = { }, text = "Learn Cooking: food that makes you stronger also gives you more experience for a while." }, -- 64
        { kind = "spell", name = "Gouge", races = { }, text = "Face it and press this, then bandage or run for 4 seconds. A bleed or Deadly Poison on it ends it early." }, -- 65
        { kind = "spell", name = "Vanish", races = { }, text = "From 22: you hide, even in a fight, and nothing holds your feet. Walk away at once. Uses Flash Powder. Up to 5 minutes' wait." }, -- 66
        { kind = "spell", name = "Sprint", races = { }, text = "From 10: you run much faster for 15 seconds. It works in Stealth too, so use it after Vanish. Up to 5 minutes' wait." }, -- 67
        { kind = "spell", name = "Blind", races = { }, text = "From 34: it wanders for up to 10 seconds, so you can bandage. Damage ends it. Uses Blinding Powder. Up to 5 minutes' wait." }, -- 68
        { kind = "do", name = "Drink Thistle Tea", races = { }, text = "You learn to make it in your class quest at 20. It gives 100 Energy at once. 5 minute wait." }, -- 69
        { kind = "do", name = "Run early", races = { }, text = "Run back the way you came, where the enemies are dead already. Not deeper in." }, -- 70
        { kind = "macro", name = "rogue/stealth", races = { }, text = "Wait for full Energy first: from 18, your next attack then costs less. A weak enemy? Just walk up and hit it." }, -- 71
        { kind = "spell", name = "Garrote", races = { }, text = "From 14, in Stealth and behind it: your first hit on a boss. It does damage for 18 seconds, and longer from about 20." }, -- 72
        { kind = "macro", name = "rogue/sinister-strike-then-mutilate", races = { }, text = "Your builder: 1 combo point a hit, up to 5. From 40 it's Mutilate: 2 points, so don't press it when you have 4 or 5." }, -- 73
        { kind = "spell", name = "Backstab", races = { }, text = "Until 40, with a dagger and behind it: a stronger builder than Sinister Strike." }, -- 74
        { kind = "macro", name = "rogue/cold-blood-eviscerate", races = { }, text = "Slice and Dice is running? Then 4 or 5 points go here. From 25, Cold Blood makes it a sure crit (a big hit) every 3 minutes." }, -- 75
        { kind = "spell", name = "Shank", races = { }, text = "From 24, whenever it's ready: it gives Energy back. From 30, with Venom, your poisons also hit harder for 6 seconds." }, -- 76
        { kind = "spell", name = "Blood Fury", races = { "orc" }, text = "10% more attack power for 15 seconds. Good on a big pack, or on a boss. 2 minute wait." }, -- 77
        { kind = "do", name = "Don't wake the sapped one", races = { }, text = "Any damage ends a Sap or a sheep. Leave it until the others are dead." }, -- 78
        { kind = "spell", name = "Ambush", races = { }, text = "From 18, behind it, with a dagger: a very big hit. For an enemy that will die fast." }, -- 79
        { kind = "macro", name = "rogue/cold-blood-eviscerate", races = { }, text = "At 5 points, or fewer when it's nearly dead. From 25, Cold Blood makes it a sure crit (a big hit) every 3 minutes." }, -- 80
        { kind = "do", name = "Poison both weapons", races = { }, text = "From 20, after your class quest: Instant Poison, for 30 minutes. From 40, Deadly Poison on the second: Mutilate likes poison." }, -- 81
        { kind = "do", name = "Which weapons", races = { }, text = "Learn Dual Wield at 10. A slow main weapon suits Sinister Strike. For Ambush, and Mutilate at 40, change to daggers." }, -- 82
        { kind = "macro", name = "rogue/stealth-or-rupture", races = { }, text = "As the tank gets ready: you walk slowly in Stealth, so start early. Your number keys change while you're in it." }, -- 83
        { kind = "macro", name = "rogue/pick-pocket-then-premeditation", races = { }, text = "From 27, on Skull: 2 combo points before your first hit. Use them within 20 seconds. 2 minute wait. Until 27 it's Pick Pocket." }, -- 84
        { kind = "spell", name = "Garrote", races = { }, text = "From 14, in Stealth: your first hit. It does damage for 18 seconds. From about 20 it works from the front too." }, -- 85
        { kind = "macro", name = "rogue/sinister-strike-then-hemorrhage", races = { }, text = "Your builder: 1 combo point a hit, up to 5. From 34 it's Hemorrhage: your Garrote and Rupture then do 40% more damage." }, -- 86
        { kind = "macro", name = "rogue/slice-then-death-mark", races = { }, text = "Until 44, Slice and Dice at 1 or 2 points: faster attacks. Then it's Death Mark, at 4 or 5: 6 seconds of your damage partly hits again." }, -- 87
        { kind = "macro", name = "rogue/stealth-or-rupture", races = { }, text = "In a fight it's Rupture, from 26: damage over time. At 4 or 5 points, on an enemy that lives a while. Death Mark goes first." }, -- 88
        { kind = "spell", name = "Eviscerate", races = { }, text = "Until 26, for 4 or 5 points when Slice and Dice is running. After that, only when the enemy is nearly dead." }, -- 89
        { kind = "spell", name = "Shank", races = { }, text = "From 24, whenever it's ready: it gives Energy back. From about 43 it adds 2 combo points too, so not at 4 or 5." }, -- 90
        { kind = "macro", name = "rogue/slice-then-death-mark", races = { }, text = "Until 44, when Skull is nearly dead: spend your points here, and you stay fast for the next one." }, -- 91
        { kind = "spell", name = "Eviscerate", races = { }, text = "From 44, when Skull is nearly dead: spend your points here. It's too late for Death Mark or Rupture then." }, -- 92
        { kind = "spell", name = "Preparation", races = { }, text = "A talent, from about 35: Vanish, Evasion and Sprint are ready again at once. 10 minute wait." }, -- 93
        { kind = "macro", name = "rogue/gouge-then-ghostly", races = { }, text = "From 29, when Garrote has run out: Ghostly Strike, then press again within 7 seconds for a new Garrote." }, -- 94
        { kind = "macro", name = "rogue/stealth-or-rupture", races = { }, text = "Out of a fight it's Stealth. Wait for full Energy first: from 18, your next attack then costs less." }, -- 95
        { kind = "macro", name = "rogue/pick-pocket-then-premeditation", races = { }, text = "Until 27, on a person: takes some money. Then it's Premeditation: 2 combo points before your first hit. 2 minute wait." }, -- 96
        { kind = "spell", name = "Garrote", races = { }, text = "From 14: your usual first hit. Damage for 18 seconds. From about 20 it works from the front too." }, -- 97
        { kind = "macro", name = "rogue/opener", races = { }, text = "Does it hit hard? From 26, start with Cheap Shot: a 4 second stun and extra combo points. Until 26 it's Sinister Strike." }, -- 98
        { kind = "spell", name = "Ambush", races = { }, text = "From 18, behind it, only with a dagger: a very big hit. For an enemy that will die fast." }, -- 99
        { kind = "macro", name = "rogue/slice-then-death-mark", races = { }, text = "From 44, Death Mark at 4 or 5 points: part of your next 6 seconds of damage hits again. Until then, Slice and Dice: faster attacks." }, -- 100
        { kind = "macro", name = "rogue/stealth-or-rupture", races = { }, text = "In a fight it's Rupture, from 26: damage over time. At 4 or 5 points, only on an enemy with a lot of health." }, -- 101
        { kind = "spell", name = "Eviscerate", races = { }, text = "With any points, when the enemy is nearly dead. Until 26, at 5 points too." }, -- 102
        { kind = "spell", name = "Sap", races = { }, text = "From 10, in Stealth: takes a person (a humanoid) out for 25 seconds, up to 45 at level 48. From about 38 you can sap two." }, -- 103
        { kind = "do", name = "Spend your points", races = { }, text = "Combo points stay on the enemy you hit. Build on another one, and they're lost. So use them before you switch." }, -- 104
        { kind = "do", name = "Keep a good weapon", races = { }, text = "Learn Dual Wield at 10. A slow main weapon is best until 34, then Hemorrhage is good with any. Only Ambush needs a dagger." }, -- 105
    },
    shaman = {
        { kind = "spell", name = "Lightning Shield", races = { }, text = "From 8: put it on now, so its mana is back before the fight. It lasts 10 minutes." }, -- 1
        { kind = "macro", name = "shaman/imbue-or-fire-nova", races = { }, text = "Magic on your weapon (an imbue), for an hour. Flametongue from 10, Windfury from 30. Quick weapon? Keep Flametongue." }, -- 2
        { kind = "do", name = "Drop your totems", races = { }, text = "Strength of Earth (10), Mana Spring (26), Windfury Totem (32): near the fighters. They stay there, and reach 30 yards." }, -- 3
        { kind = "do", name = "Give the tank 3 seconds", races = { }, text = "Let the tank hit everything first. Hit early, and the enemies turn to you." }, -- 4
        { kind = "do", name = "Hit Skull", races = { }, text = "Attack the marked enemy, or the tank's target. That's the one the tank holds best." }, -- 5
        { kind = "spell", name = "Searing Totem", races = { }, text = "From 10: it shoots by itself. Drop it within 20 yards of the enemy, and again when it's gone." }, -- 6
        { kind = "spell", name = "Flame Shock", races = { }, text = "From 10, on a boss: damage over time. Put it back when it runs out. Shocks share one wait, 6 seconds." }, -- 7
        { kind = "spell", name = "Stormstrike", races = { }, text = "A talent, from 25. It costs a lot, so not often until about 31. Then use it whenever it's ready: it helps your mana." }, -- 8
        { kind = "macro", name = "shaman/solo-main", races = { }, text = "In a fight it's Earth Shock. Best right after Stormstrike: 20% harder. It makes a lot of threat." }, -- 9
        { kind = "spell", name = "Blood Fury", races = { "orc" }, text = "10% more attack and spell power for 15 seconds. Good on a boss. 2 minute wait." }, -- 10
        { kind = "do", name = "Low on mana? Just swing", races = { }, text = "Leave the shocks out for a while. Your weapon and your imbue cost nothing." }, -- 11
        { kind = "spell", name = "Berserking", races = { "troll" }, text = "You attack and cast 10% faster for 15 seconds. Good on a boss. 3 minute wait." }, -- 12
        { kind = "spell", name = "Searing Totem", races = { }, text = "First, next to the pack: Fire Nova comes out of your fire totem." }, -- 13
        { kind = "spell", name = "Fire Nova", races = { }, text = "From 12, once the tank has them all: hits every enemy within 10 yards of the totem. It costs a lot. 10 second wait." }, -- 14
        { kind = "spell", name = "Flame Shock", races = { }, text = "On an enemy that will live a while. Then Tab, and put it on the next one." }, -- 15
        { kind = "spell", name = "Stormstrike", races = { }, text = "A talent, from 25: on Skull, between the others." }, -- 16
        { kind = "macro", name = "shaman/interrupt-earth-shock", races = { }, text = "From 4: stops an enemy's spell, from up to 20 yards. Shocks share one wait, so hold yours if a caster is there." }, -- 17
        { kind = "spell", name = "Cure Poison", races = { }, text = "From 16: takes a poison off a friend. Cure Disease (22) does the same for a disease. Click the friend first." }, -- 18
        { kind = "spell", name = "Tremor Totem", races = { }, text = "From 18, when enemies fear or put people to sleep: it keeps freeing everyone within 30 yards." }, -- 19
        { kind = "macro", name = "shaman/smart-healing-wave", races = { }, text = "Is the healer in trouble? With an enemy selected, this heals whoever it's hitting. Or click a friend first." }, -- 20
        { kind = "do", name = "Walk to the tank", races = { }, text = "An enemy on you? Bring it to the tank. If you run away, the tank can't reach it." }, -- 21
        { kind = "spell", name = "Frost Shock", races = { }, text = "From 20: use it in place of Earth Shock when enemies keep turning to you. It makes less threat, and slows." }, -- 22
        { kind = "spell", name = "Earthbind Totem", races = { }, text = "From 6: slows enemies within 10 yards of it. Good for ones that run, or come for the healer." }, -- 23
        { kind = "spell", name = "War Stomp", races = { "tauren" }, text = "Stuns up to 5 enemies within 8 yards for 2 seconds. Use it when they get to the healer." }, -- 24
        { kind = "spell", name = "Reincarnation", races = { }, text = "From 30: everyone died? Stand up when the enemies have left, and bring the others back. Needs an Ankh. 1 hour wait." }, -- 25
        { kind = "do", name = "Stop casting for 5 seconds", races = { }, text = "That's when all your mana starts to come back. Totems and instant spells start the 5 seconds again." }, -- 26
        { kind = "do", name = "Drink between pulls", races = { }, text = "Whenever you're not near full. Say so in chat, and the tank will wait." }, -- 27
        { kind = "spell", name = "Ancestral Spirit", races = { }, text = "From 12, after the fight: brings a dead friend back to life. It takes 10 seconds." }, -- 28
        { kind = "macro", name = "shaman/searing-then-magma", races = { }, text = "From 10, and always one down. From 26 it's Magma Totem: it burns only what's within 8 yards, so drop it next to them." }, -- 29
        { kind = "spell", name = "Stormstrike", races = { }, text = "A talent, from 25: whenever it's ready. From about 31 your mana also comes back at half speed while you cast, for 15 seconds." }, -- 30
        { kind = "macro", name = "shaman/interrupt-then-bolt", races = { }, text = "From 39 it's Lightning Bolt: at 5 stacks of Maelstrom Weapon, as each makes it 20% quicker. Until then it stops a spell." }, -- 31
        { kind = "macro", name = "shaman/solo-main", races = { }, text = "In a fight it's Earth Shock. Under 5 stacks, press it after Stormstrike: it hits 20% harder." }, -- 32
        { kind = "spell", name = "Rage of the Farseer", races = { }, text = "A talent, from 40: you attack 30% faster for 25 seconds. On a boss, early, so you can use it again. 3 minute wait." }, -- 33
        { kind = "macro", name = "shaman/searing-then-magma", races = { }, text = "First, next to the pack: Fire Nova comes out of it. From 26 it's Magma Totem, which burns them all." }, -- 34
        { kind = "spell", name = "Flame Shock", races = { }, text = "On as many as you can: press it, Tab, press it on the next. Best on ones that will live a while." }, -- 35
        { kind = "macro", name = "shaman/solo-main", races = { }, text = "In a fight it's Earth Shock, and that stops a spell, from up to 20 yards. A caster there? Hold your shocks for it." }, -- 36
        { kind = "spell", name = "Lightning Shield", races = { }, text = "From 8, between fights: the most damage for your mana. Hits use up its 3 charges, so look if it's still there." }, -- 37
        { kind = "do", name = "A slow two-hander?", races = { }, text = "From 10 to 29, cast Rockbiter from your spellbook. The Weapon button gives Flametongue, best on a quick weapon." }, -- 38
        { kind = "do", name = "Start from far away", races = { }, text = "Lightning Bolt reaches 30 yards. The enemy loses health while it walks to you." }, -- 39
        { kind = "macro", name = "shaman/solo-main", races = { }, text = "First press: Lightning Bolt, from far away. In the fight it's Earth Shock. Low on mana? One is enough." }, -- 40
        { kind = "spell", name = "Flame Shock", races = { }, text = "From 10: you can start with it too, from 20 yards. Best on an enemy with a lot of health. Shocks share one wait." }, -- 41
        { kind = "macro", name = "shaman/interrupt-then-bolt", races = { }, text = "From 39 it's Lightning Bolt: at 5 stacks of Maelstrom Weapon. Until then it's Earth Shock, and it stops a spell." }, -- 42
        { kind = "macro", name = "shaman/solo-main", races = { }, text = "A caster: wait for its spell to start, then press. In a fight this is Earth Shock, and it stops the spell." }, -- 43
        { kind = "macro", name = "shaman/smart-healing-wave", races = { }, text = "At about half health, not later: it's slow, and hits make it slower. It heals you, with the enemy still selected." }, -- 44
        { kind = "do", name = "Nearly dead? No spells", races = { }, text = "Finish it with your weapon. One more spell saves a moment, but then you drink longer." }, -- 45
        { kind = "spell", name = "Flame Shock", races = { }, text = "On the second one, while your weapon works on the first." }, -- 46
        { kind = "macro", name = "shaman/searing-then-magma", races = { }, text = "Next to you, where they'll stand. Fire Nova needs a fire totem. From 26 it's Magma Totem: it burns them all." }, -- 47
        { kind = "spell", name = "Fire Nova", races = { }, text = "From 12: hits every enemy within 10 yards of your totem. It costs a lot, so on one enemy only with mana to spare." }, -- 48
        { kind = "macro", name = "shaman/smart-healing-wave", races = { }, text = "Heal early: two enemies hurt you twice as fast, and each hit slows the heal." }, -- 49
        { kind = "spell", name = "War Stomp", races = { "tauren" }, text = "Stuns up to 5 enemies near you for 2 seconds. Start a heal right after it." }, -- 50
        { kind = "spell", name = "Blood Fury", races = { "orc" }, text = "10% more attack and spell power for 15 seconds, to kill the first one sooner. 2 minute wait." }, -- 51
        { kind = "spell", name = "Berserking", races = { "troll" }, text = "You attack and cast 10% faster for 15 seconds, to kill the first one sooner. 3 minute wait." }, -- 52
        { kind = "macro", name = "shaman/smart-healing-wave", races = { }, text = "Heal yourself first, then drink. That way you get the mana back too." }, -- 53
        { kind = "do", name = "Drink before you're low", races = { }, text = "With no mana you can't heal or stop a spell. Always carry water." }, -- 54
        { kind = "macro", name = "shaman/ghost-wolf", races = { }, text = "From 20: 40% faster. It takes 3 seconds, and only outdoors. From about 27 it's instant, and works indoors too." }, -- 55
        { kind = "do", name = "Buy a better weapon", races = { }, text = "You hit with it all the time. No new one from quests for a while? See what others sell at the auction house." }, -- 56
        { kind = "do", name = "Eat cooked food", races = { }, text = "The food buff gives 5% more experience from kills." }, -- 57
        { kind = "spell", name = "Earthbind Totem", races = { }, text = "From 6, first: it slows all enemies within 10 yards of it. Then run. It stays there, so don't wait next to it." }, -- 58
        { kind = "macro", name = "shaman/ghost-wolf", races = { }, text = "From about 27 it's instant: right after the totem, and you're faster than they are. Before that it takes 3 seconds." }, -- 59
        { kind = "macro", name = "shaman/frost-shock-then-farseer", races = { }, text = "From 20, one enemy that follows you: half speed for 8 seconds. From 40 this key is Rage of the Farseer." }, -- 60
        { kind = "do", name = "Run early", races = { }, text = "Drink a health potion, and run back the way you came, where the enemies are dead already. Not deeper in." }, -- 61
        { kind = "spell", name = "Reincarnation", races = { }, text = "From 30: you died? Stand up again right there, with an Ankh in your bags. Wait until they've walked off. 1 hour wait." }, -- 62
        { kind = "spell", name = "Searing Totem", races = { }, text = "From 10, only on a tough one: it shoots by itself, but it stays where you drop it." }, -- 63
        { kind = "macro", name = "shaman/interrupt-earth-shock", races = { }, text = "A caster: wait for its spell to start, then press. It stops the spell." }, -- 64
        { kind = "spell", name = "Searing Totem", races = { }, text = "Next to you, where they'll stand. Fire Nova needs a fire totem." }, -- 65
        { kind = "spell", name = "Frost Shock", races = { }, text = "From 20, one enemy that follows you: half speed for 8 seconds." }, -- 66
        { kind = "do", name = "Leveling dungeons only", races = { }, text = "You can hold a pack, but no spell makes an enemy turn to you at once. Wear a shield and a one-handed weapon." }, -- 67
        { kind = "spell", name = "Rockbiter Weapon", races = { }, text = "Magic on your weapon, for more threat. From 10 your Weapon button is another one, so cast this from your spellbook." }, -- 68
        { kind = "do", name = "Never without Rockbiter", races = { }, text = "From about 34, Spirit Weapons gives you 30% more threat with it on, and 30% less with it off." }, -- 69
        { kind = "spell", name = "Lightning Shield", races = { }, text = "From 8, before every pull: it hits back at what hits you, and that's threat too." }, -- 70
        { kind = "do", name = "Mark a target", races = { }, text = "Put Skull on the enemy that should die first, a healer or caster if there is one. The group hits that one." }, -- 71
        { kind = "macro", name = "shaman/solo-main", races = { }, text = "Lightning Bolt from far away, so they come to you. In the fight the same key is Earth Shock." }, -- 72
        { kind = "spell", name = "Searing Totem", races = { }, text = "From 10, in the middle of them. Its own damage makes no threat for you, but Fire Nova needs a fire totem." }, -- 73
        { kind = "spell", name = "Fire Nova", races = { }, text = "From 12, right after the totem: hits all within 10 yards of it. Your best threat on a pack, again every 10 seconds." }, -- 74
        { kind = "macro", name = "shaman/solo-main", races = { }, text = "Earth Shock on the enemy you're about to lose: a lot of threat. Tab to it, press, then go back to Skull." }, -- 75
        { kind = "spell", name = "Stormstrike", races = { }, text = "A talent, from 25: a hard hit on Skull. From about 31 a dodge or parry makes it ready again." }, -- 76
        { kind = "spell", name = "Lightning Shield", races = { }, text = "It has only 3 charges, so a pack uses it up fast. Put it back when it's gone." }, -- 77
        { kind = "do", name = "Watch the group", races = { }, text = "Look at who the enemies face, not only at your target. A loose one often runs to the healer." }, -- 78
        { kind = "spell", name = "Stormstrike", races = { }, text = "A talent, from 25, first: your next Earth Shock on that enemy hits 20% harder." }, -- 79
        { kind = "macro", name = "shaman/solo-main", races = { }, text = "Earth Shock, right after Stormstrike: your biggest threat on one enemy." }, -- 80
        { kind = "macro", name = "shaman/interrupt-earth-shock", races = { }, text = "Stops a spell. It's the same Earth Shock, with a 6 second wait, so hold it if the boss casts something nasty." }, -- 81
        { kind = "spell", name = "Tremor Totem", races = { }, text = "From 18, for a boss that fears or puts people to sleep: it keeps freeing everyone within 30 yards." }, -- 82
        { kind = "do", name = "Turn it around", races = { }, text = "Face the boss away from the group. Some hit everyone in front of them." }, -- 83
        { kind = "spell", name = "Blood Fury", races = { "orc" }, text = "10% more attack and spell power for 15 seconds. More damage is more threat. 2 minute wait." }, -- 84
        { kind = "spell", name = "Berserking", races = { "troll" }, text = "You attack and cast 10% faster for 15 seconds. More damage is more threat. 3 minute wait." }, -- 85
        { kind = "macro", name = "shaman/interrupt-earth-shock", races = { }, text = "One loose enemy: Tab to it and press. It works up to 20 yards away. Then keep hitting it, so it stays." }, -- 86
        { kind = "spell", name = "War Stomp", races = { "tauren" }, text = "Stuns up to 5 enemies within 8 yards for 2 seconds: time to pick up a loose one." }, -- 87
        { kind = "spell", name = "Earthbind Totem", races = { }, text = "From 6: slows all enemies within 10 yards of it, so they reach the healer later." }, -- 88
        { kind = "macro", name = "shaman/smart-healing-wave", races = { }, text = "The healer is down or out of mana? With an enemy on you selected, this heals you. Hits slow it, so start early." }, -- 89
        { kind = "spell", name = "Reincarnation", races = { }, text = "From 30: you died? Stand up again when it's safe. Needs an Ankh in your bags. 1 hour wait." }, -- 90
        { kind = "macro", name = "shaman/flametongue-or-fire-nova", races = { }, text = "Before the fight: magic on your weapon (an imbue), for an hour. It's Flametongue from 10. In a fight, this key is Fire Nova." }, -- 91
        { kind = "spell", name = "Flame Shock", races = { }, text = "From 10, on an enemy that lives long enough to burn. Put it back when it runs out. Shocks share one wait, 6 seconds." }, -- 92
        { kind = "macro", name = "shaman/bolt-main", races = { }, text = "Until 38: Lightning Bolt to start, then Earth Shock in the fight. From 38 it's always Lightning Bolt." }, -- 93
        { kind = "do", name = "Lightning Mastery", races = { }, text = "A talent, from about 48. Bolt Main uses it by itself: 15 seconds of faster bolts, every 2 minutes." }, -- 94
        { kind = "spell", name = "Blood Fury", races = { "orc" }, text = "10% more spell power for 15 seconds. Best together with Lightning Mastery. 2 minute wait." }, -- 95
        { kind = "do", name = "Low on mana? Melee", races = { }, text = "Walk up and use your weapon until some mana is back. Before 38 that's a normal part of each fight." }, -- 96
        { kind = "spell", name = "Berserking", races = { "troll" }, text = "You cast 10% faster for 15 seconds. Good on a boss. 3 minute wait." }, -- 97
        { kind = "spell", name = "Magma Totem", races = { }, text = "From 26, in the middle of them: burns all within 8 yards. Only if they'll live a while. Until then, Searing Totem." }, -- 98
        { kind = "spell", name = "Fire Nova", races = { }, text = "From 12: hits every enemy within 10 yards of your fire totem. On 5 or more, use it before Chain Lightning." }, -- 99
        { kind = "macro", name = "shaman/bolt-main", races = { }, text = "From about 48, press it once. If Lightning Mastery is ready, it starts: Chain Lightning has no wait for 15 seconds." }, -- 100
        { kind = "spell", name = "Chain Lightning", races = { }, text = "From 32: hits 3 enemies. Use it whenever it's ready." }, -- 101
        { kind = "spell", name = "Flame Shock", races = { }, text = "With mana to spare: on up to 3 enemies that will live a while. Press it, Tab, and again when it's ready." }, -- 102
        { kind = "do", name = "Clearcasting? Go big", races = { }, text = "A talent, from about 29. When you see this buff, your next damage spell is free: Fire Nova or Chain Lightning." }, -- 103
        { kind = "spell", name = "Earthbind Totem", races = { }, text = "Slows enemies within 10 yards of it. From about 33 it first holds them for 5 seconds: step back, and they can't follow." }, -- 104
        { kind = "do", name = "A slow two-hander?", races = { }, text = "Then cast Rockbiter from your spellbook, and Windfury from 30. Flametongue is best on a quick weapon." }, -- 105
        { kind = "macro", name = "shaman/bolt-main", races = { }, text = "Start with it from far away. Until 38 it's Earth Shock in the fight. After that, Lightning Bolt every time." }, -- 106
        { kind = "spell", name = "Flame Shock", races = { }, text = "From 10, on an enemy that lives long enough to burn. It shares its 6 second wait with Earth Shock." }, -- 107
        { kind = "spell", name = "Earthbind Totem", races = { }, text = "From about 33: it's next to you? Drop this: it can't move for 5 seconds. Step back, and cast again." }, -- 108
        { kind = "macro", name = "shaman/interrupt-earth-shock", races = { }, text = "A caster: stops its spell. From 38, also good on an enemy that's hitting you: it's instant." }, -- 109
        { kind = "do", name = "Finish with your weapon", races = { }, text = "Nearly dead? Hit it, and save the mana for the next one." }, -- 110
        { kind = "spell", name = "Chain Lightning", races = { }, text = "From 32: hits up to 3 of them. Start with it, from far away." }, -- 111
        { kind = "spell", name = "Earthbind Totem", races = { }, text = "From about 33 it holds them all for 5 seconds. Step back 10 yards and cast. Ready again after 15 seconds." }, -- 112
        { kind = "macro", name = "shaman/ghost-wolf", races = { }, text = "From 20: 40% faster, for a longer walk. It takes 3 seconds, and only works outdoors." }, -- 113
        { kind = "spell", name = "Earthbind Totem", races = { }, text = "First: it slows enemies within 10 yards of it. From about 33 it holds them for 5 seconds too. Then go." }, -- 114
        { kind = "macro", name = "shaman/ghost-wolf", races = { }, text = "From about 33, while they're held: 3 seconds to change, then you run 40% faster. Outdoors only." }, -- 115
        { kind = "do", name = "Good for leveling dungeons", races = { }, text = "Healing Wave does it all, and needs no talents. Your mana runs out sooner than a real healer's." }, -- 116
        { kind = "do", name = "Select the tank", races = { }, text = "Click the tank's party frame once, and leave it selected. Your heal keys then go to the tank." }, -- 117
        { kind = "spell", name = "Lightning Shield", races = { }, text = "From 8, on yourself. It hits back at enemies that hit you, and lasts 10 minutes." }, -- 118
        { kind = "do", name = "Drop your totems", races = { }, text = "Strength of Earth (10) for fighters, Mana Spring (26), Windfury Totem (32). They stay where you drop them, and reach 30 yards." }, -- 119
        { kind = "macro", name = "shaman/smart-healing-wave", races = { }, text = "Your main heal. From 18 it takes up to 3 seconds, so start before the tank is low. Stand still for it." }, -- 120
        { kind = "do", name = "Stop a heal you don't need", races = { }, text = "Is the tank full before your cast ends? Take a step: the cast stops, and you keep the mana." }, -- 121
        { kind = "do", name = "Small wound, small heal", races = { }, text = "Your spellbook keeps the older ranks of Healing Wave. They cost less, so use one when little health is missing." }, -- 122
        { kind = "spell", name = "Berserking", races = { "troll" }, text = "The tank is losing health fast? You cast your heals 10% faster for 15 seconds. 3 minute wait." }, -- 123
        { kind = "do", name = "Click who you heal", races = { }, text = "Click the hurt player's frame, heal, then click the tank's frame again." }, -- 124
        { kind = "macro", name = "shaman/smart-healing-wave", races = { }, text = "Your heal for everyone, one at a time. Whoever is lowest goes first." }, -- 125
        { kind = "macro", name = "shaman/interrupt-earth-shock", races = { }, text = "Stops an enemy's spell. Click the caster first, and be within 20 yards. Then click the tank again." }, -- 126
        { kind = "spell", name = "Searing Totem", races = { }, text = "From 10: cheap damage, and it shoots by itself. Drop it within 20 yards of the enemies." }, -- 127
        { kind = "spell", name = "Fire Nova", races = { }, text = "From 12, only with plenty of mana: hits every enemy within 10 yards of your fire totem." }, -- 128
        { kind = "do", name = "Hit with your weapon", races = { }, text = "It costs no mana. Only when nobody needs you, and never in front of the boss." }, -- 129
        { kind = "do", name = "Drink between pulls", races = { }, text = "Whenever you're not near full. Say so in chat, and the tank will wait. Fill your bags with water before you go in." }, -- 130
        { kind = "do", name = "Who to save first", races = { }, text = "The tank, then yourself, then the others. With no tank or no healer, everyone dies." }, -- 131
        { kind = "spell", name = "Earthbind Totem", races = { }, text = "From 6: slows enemies within 10 yards of it. Drop it when a few come for you, then go to the tank." }, -- 132
        { kind = "spell", name = "War Stomp", races = { "tauren" }, text = "Stuns up to 5 enemies within 8 yards for 2 seconds: time to start a heal." }, -- 133
        { kind = "spell", name = "Reincarnation", races = { }, text = "From 30: you died? Stand up again, and bring the others back after the fight. Needs an Ankh in your bags. 1 hour wait." }, -- 134
        { kind = "macro", name = "shaman/lightning-then-water-shield", races = { }, text = "Always on. From 20 it's Water Shield: you get mana back when you're hit, or when a spell crits (hits extra hard)." }, -- 135
        { kind = "do", name = "Drop your totems", races = { }, text = "Strength of Earth (10), Healing Stream (20) or Mana Spring (26), Windfury Totem (32). They stay there, and reach 30 yards." }, -- 136
        { kind = "macro", name = "shaman/shock-then-riptide", races = { }, text = "Not before 40: it's Flame Shock until then. From 40 it's Riptide, on the tank as the pull starts: heals for 15 seconds." }, -- 137
        { kind = "macro", name = "shaman/shock-then-riptide", races = { }, text = "From 40 it's Riptide: first, as it's instant. Put it back when it runs out. Until 40 it's Flame Shock, not a heal." }, -- 138
        { kind = "spell", name = "Lesser Healing Wave", races = { }, text = "From 20: only 1.5 seconds, but it costs a lot for what it heals. For a tank who can't wait for Healing Wave." }, -- 139
        { kind = "macro", name = "shaman/imbue-then-swift-heal", races = { }, text = "The tank is nearly dead? From 30, a big Healing Wave lands at once. 3 minute wait. Until 30 it's only your weapon's imbue." }, -- 140
        { kind = "macro", name = "shaman/chain-heal", races = { }, text = "From 40, two or more hurt and close together: it jumps to 2 more. Best on the friend who has Riptide: 50% stronger." }, -- 141
        { kind = "macro", name = "shaman/smart-healing-wave", races = { }, text = "Until 40 it's your heal for everyone, one at a time. After that, for one hurt friend far from the rest." }, -- 142
        { kind = "macro", name = "shaman/wolf-or-mana-tide", races = { }, text = "From 25, in a fight: Mana Tide, mana for the party. Use it early, at about 80%. 5 minute wait. Before 25 it's only Ghost Wolf." }, -- 143
        { kind = "macro", name = "shaman/imbue-then-swift-heal", races = { }, text = "From 30: an instant heal for whoever is about to die. Click their frame first, or your own. Until 30 it's no heal." }, -- 144
        { kind = "spell", name = "Reincarnation", races = { }, text = "From 30: you died? Stand up again, and bring the others back after the fight. Needs an Ankh. 40 minute wait." }, -- 145
        { kind = "macro", name = "shaman/lightning-then-water-shield", races = { }, text = "Between fights, when it's gone. From 20 it's Water Shield: you get mana back each time an enemy hits you." }, -- 146
        { kind = "macro", name = "shaman/imbue-then-swift-heal", races = { }, text = "Outside a fight: magic on your weapon (an imbue), for an hour. Flametongue from 10. You fight with your weapon a lot." }, -- 147
        { kind = "macro", name = "shaman/shock-then-riptide", races = { }, text = "From 10 it's Flame Shock, for an enemy with a lot of health. From 40 it's Riptide: heals you for 15 seconds." }, -- 148
        { kind = "spell", name = "Searing Totem", races = { }, text = "From 10: it shoots by itself, and costs little for what it does. Drop it close to the enemy." }, -- 149
        { kind = "macro", name = "shaman/smart-healing-wave", races = { }, text = "At about half health. It heals you, with the enemy still selected. From about 23, hits seldom slow it." }, -- 150
        { kind = "macro", name = "shaman/wolf-or-mana-tide", races = { }, text = "From 25, in a long fight: Mana Tide, mana for 12 seconds. 5 minute wait. Before 25 it's only Ghost Wolf." }, -- 151
        { kind = "macro", name = "shaman/wolf-or-mana-tide", races = { }, text = "Ghost Wolf, from 20: 40% faster. It takes 3 seconds, and works only outdoors." }, -- 152
        { kind = "macro", name = "shaman/imbue-then-swift-heal", races = { }, text = "Nearly dead? From 30, a big Healing Wave on you, at once. 3 minute wait. Until 30 it's no heal, so don't press it." }, -- 153
        { kind = "spell", name = "Reincarnation", races = { }, text = "From 30: you died? Stand up again right there, with an Ankh in your bags. Wait until they've left. 40 minute wait." }, -- 154
    },
    warlock = {
        { kind = "do", name = "Hand out Healthstones", races = { }, text = "From 10: Create Healthstone, one Soul Shard each. Trade one to everyone: a click heals them at once." }, -- 1
        { kind = "do", name = "Soulstone on the healer", races = { }, text = "From 18: Create Soulstone, then use it on the healer. If everyone dies, the healer can get up and bring you all back." }, -- 2
        { kind = "do", name = "Pick your demon", races = { }, text = "The Imp gives your group more health (Blood Pact, from 4). All going well? From 20 the Succubus or Incubus hits harder." }, -- 3
        { kind = "spell", name = "Amplify Curse", races = { }, text = "A talent: press it just before a boss. It makes the next Bane of Agony 50% stronger. 3 minute wait." }, -- 4
        { kind = "do", name = "Give the tank 3 seconds", races = { }, text = "Let the tank hit everything first. Then attack Skull, the marked enemy: that's the one the tank holds best." }, -- 5
        { kind = "macro", name = "warlock/dot-main", races = { }, text = "From 8, on Skull: one press sends your demon in with Bane of Agony. It starts slowly, so the tank keeps the enemy." }, -- 6
        { kind = "macro", name = "warlock/mouseover-corruption", races = { }, text = "From 4, on Skull too. From 14 it takes no time to cast, so you can walk while you do it." }, -- 7
        { kind = "spell", name = "Curse of the Elements", races = { }, text = "A boss, from 20: all magic hurts it more, for 5 minutes. It fits next to your Bane. One warlock is enough for this." }, -- 8
        { kind = "spell", name = "Siphon Life", races = { }, text = "A talent, for a boss: it drains health to you for 30 seconds. On weaker enemies it's a waste." }, -- 9
        { kind = "spell", name = "Immolate", races = { }, text = "Only on a boss, or when Skull still has most of its health. Never first: its first hit can turn the enemy to you." }, -- 10
        { kind = "macro", name = "warlock/dot-main", races = { }, text = "Now your wand: press until it shoots, then stop. From 30 it's Drain Life: keep pressing, and stand within 20 yards." }, -- 11
        { kind = "spell", name = "Wrack", races = { }, text = "A talent, from about 47. No need to heal? Use it, not Drain Life: for 6 seconds, your damage over time goes twice as fast." }, -- 12
        { kind = "macro", name = "warlock/mouseover-corruption", races = { }, text = "Point at each enemy and press it, while Skull stays selected. Skip the ones that are nearly dead." }, -- 13
        { kind = "spell", name = "Hellfire", races = { }, text = "From 30, on 3 or more, once the tank has them all: stand in the middle. You burn as well, so tell the healer first." }, -- 14
        { kind = "do", name = "Stop it in time", races = { }, text = "Hellfire hits you as hard as it hits them. Stay where the healer can see you, and step away at half health." }, -- 15
        { kind = "spell", name = "Blood Fury", races = { "orc" }, text = "10% more spell power for 15 seconds. Use it on a big pack, or on a boss. 2 minute wait." }, -- 16
        { kind = "spell", name = "Berserking", races = { "troll" }, text = "You cast 10% faster for 15 seconds. Use it on a big pack, or on a boss. 3 minute wait." }, -- 17
        { kind = "do", name = "Set it to Passive", races = { }, text = "On its bar. Now it only attacks when you send it, so it can't start a fight by itself. Follow calls it back." }, -- 18
        { kind = "do", name = "Turn off Torment", races = { }, text = "Is the Voidwalker out? Turn Torment off on its bar, and leave Suffering alone. Both take enemies from the tank." }, -- 19
        { kind = "do", name = "Jumping down?", races = { }, text = "Send your demon away first (Dismiss). It may walk the long way round, and come back with a pack." }, -- 20
        { kind = "spell", name = "Seduction", races = { }, text = "From 26, with the Succubus or Incubus: holds one humanoid, 15 seconds at most. Any damage ends it. Use Drain Life then, not DoT Main." }, -- 21
        { kind = "spell", name = "Health Funnel", races = { }, text = "From 12: heals your demon for 10 seconds, but it costs your own health. Not when you're low yourself." }, -- 22
        { kind = "do", name = "Walk to the tank", races = { }, text = "An enemy on you? Stop casting and bring it to the tank. If you run away, the tank can't reach it." }, -- 23
        { kind = "do", name = "Use your Healthstone", races = { }, text = "Nearly dead? Click it. It has its own wait, so you can drink a health potion too." }, -- 24
        { kind = "spell", name = "Death Coil", races = { }, text = "From 42: the enemy runs away for 3 seconds, and the damage heals you. No casting time. 2 minute wait." }, -- 25
        { kind = "avoid", name = "Fear", races = { }, text = "Not in a dungeon: the enemy runs off, and can bring the next pack back. Only when you're all about to die anyway." }, -- 26
        { kind = "spell", name = "Life Tap", races = { }, text = "From 6. Low on mana, but not on health? Press it, best when nobody is in danger. Stop at half health." }, -- 27
        { kind = "do", name = "Tell the healer", races = { }, text = "Say once that you use Life Tap. Then your low health is no surprise, and the tank still comes first." }, -- 28
        { kind = "spell", name = "Drain Soul", races = { }, text = "From 10, on an enemy with little health left. If it dies while you drain, a Soul Shard is yours." }, -- 29
        { kind = "do", name = "Keep 3 shards", races = { }, text = "For a new demon, for stones, and for Ritual of Summoning (from 20): with 2 helpers it brings a friend to you." }, -- 30
        { kind = "spell", name = "Shoot", races = { }, text = "Skull is nearly dead, or your mana is gone? Your wand is free. Don't start a long spell now." }, -- 31
        { kind = "do", name = "Drink between pulls", races = { }, text = "When both your bars are low. Say so in chat, and the tank will wait." }, -- 32
        { kind = "spell", name = "Cannibalize", races = { "undead" }, text = "Next to a dead humanoid or undead: 10 seconds, and it brings back health and mana. 2 minute wait." }, -- 33
        { kind = "macro", name = "warlock/bane-then-bolts", races = { }, text = "From 8, on Skull: one press sends your demon in with Bane of Agony. It starts slowly, so the tank keeps the enemy." }, -- 34
        { kind = "macro", name = "warlock/bane-then-bolts", races = { }, text = "Then keep pressing: Shadow Bolts until the Bane runs out, and then it starts again. Stand still for them." }, -- 35
        { kind = "spell", name = "Shadowburn", races = { }, text = "A talent, from 50: a last hit, with no casting time. It uses up a Soul Shard, but you get one back for a kill. 15 second wait." }, -- 36
        { kind = "spell", name = "Eureka!", races = { "gnome" }, text = "For a boss: Shadow Bolts do 10% more and cost 10% less for 8 seconds. Not your DoTs. 2 minute wait." }, -- 37
        { kind = "spell", name = "Seduction", races = { }, text = "From 26, with the Succubus or Incubus: holds one humanoid, 15 seconds at most. Any damage ends it, so keep your spells off it." }, -- 38
        { kind = "do", name = "Pick your demon", races = { }, text = "The Imp, from 10 the Voidwalker: it holds enemies best. From 20 the Succubus or Incubus: it kills faster." }, -- 39
        { kind = "do", name = "Armor and weapon", races = { }, text = "Demon Skin, then Demon Armor from 20: 30 minutes of armor. From 36, put a Spellstone on your weapon too." }, -- 40
        { kind = "do", name = "Two stones", races = { }, text = "A Healthstone in your bag, from 10. From 18 a Soulstone on yourself: if you die, you get up right there." }, -- 41
        { kind = "spell", name = "Amplify Curse", races = { }, text = "A talent: use it before a strong enemy. It makes the next Bane of Agony 50% stronger. 3 minute wait." }, -- 42
        { kind = "macro", name = "warlock/dot-main", races = { }, text = "From 8: one press sends your demon in with Bane of Agony. It starts slowly, so the enemy stays on your demon." }, -- 43
        { kind = "macro", name = "warlock/mouseover-corruption", races = { }, text = "From 4, on every enemy. From 14 it takes no time to cast, so you can do it while you walk." }, -- 44
        { kind = "spell", name = "Immolate", races = { }, text = "Only on one with lots of health. Never first: it starts with a big hit, and then the enemy may come to you." }, -- 45
        { kind = "spell", name = "Siphon Life", races = { }, text = "A talent: it drains health to you for 30 seconds. Only on one that will live that long." }, -- 46
        { kind = "spell", name = "Drain Life", races = { }, text = "From 14, when the enemy turns to you: don't stop, but drain. It hurts the enemy and gives you your health back." }, -- 47
        { kind = "spell", name = "Wrack", races = { }, text = "A talent, from about 47. Near full? Use it, not Drain Life: for 6 seconds, your damage over time goes twice as fast." }, -- 48
        { kind = "spell", name = "Shoot", races = { }, text = "Your wand is free, and your mana is for the next enemy." }, -- 49
        { kind = "spell", name = "Drain Soul", races = { }, text = "From 10. Short on Soul Shards? If the enemy dies while you drain, you get one. Very weak enemies give none." }, -- 50
        { kind = "macro", name = "warlock/dot-main", races = { }, text = "Select one enemy and press it: your demon takes that one. Keep it selected until it's dead. Then do the other one." }, -- 51
        { kind = "macro", name = "warlock/mouseover-corruption", races = { }, text = "Point your mouse at the other one, and press it. You don't have to select it." }, -- 52
        { kind = "macro", name = "warlock/mouseover-fear", races = { }, text = "From 8: point at the other one, within 20 yards. It runs for up to 10 seconds (15 at 32, 20 at 56). Comes back? Again." }, -- 53
        { kind = "do", name = "Kill the first one", races = { }, text = "The one in fear only gets Corruption. A big hit, like Immolate or Shadow Bolt, can end its fear." }, -- 54
        { kind = "do", name = "Look where it runs", races = { }, text = "Fight far from other packs, or it brings them back. And Fear doesn't work on undead or machines." }, -- 55
        { kind = "spell", name = "Blood Fury", races = { "orc" }, text = "10% more spell power for 15 seconds. For two enemies, or one strong one. 2 minute wait." }, -- 56
        { kind = "spell", name = "Berserking", races = { "troll" }, text = "You cast 10% faster for 15 seconds. For two enemies, or one strong one. 3 minute wait." }, -- 57
        { kind = "spell", name = "Life Tap", races = { }, text = "From 6. More health than mana? Press it. From 30, Drain Life takes that health back in the next fight." }, -- 58
        { kind = "spell", name = "Health Funnel", races = { }, text = "From 12: heals your demon with your own health. A bandage, or a new demon, is often better." }, -- 59
        { kind = "do", name = "Bandage, eat, drink", races = { }, text = "A bandage for you, then Life Tap again. Both bars low? Sit down, eat and drink. Cooked food: 5% more experience from kills." }, -- 60
        { kind = "do", name = "Keep 3 shards", races = { }, text = "A new Voidwalker, Succubus or Incubus costs one, and so does each stone. The Imp costs none." }, -- 61
        { kind = "do", name = "Buy a better wand", races = { }, text = "It does a lot of your damage until 30. Look at the auction house at 5 and at 13." }, -- 62
        { kind = "macro", name = "warlock/mouseover-fear", races = { }, text = "From 8. Only one after you? Fear it, don't hit it, and walk off." }, -- 63
        { kind = "spell", name = "Howl of Terror", races = { }, text = "From 40: up to 5 enemies near you run for 10 seconds or more. The cast is 2 seconds. Then go, as they come back." }, -- 64
        { kind = "do", name = "Give up the Voidwalker", races = { }, text = "Only if it's out, from 16: click Sacrifice on its bar. It dies, and you get a shield for 30 seconds." }, -- 65
        { kind = "do", name = "Use your Healthstone", races = { }, text = "Click it when you're low. It has its own wait, so you can drink a health potion too." }, -- 66
        { kind = "do", name = "Run early", races = { }, text = "Three or more, and it's going badly? Leave your demon and run back the way you came, where the enemies are dead." }, -- 67
        { kind = "macro", name = "warlock/bane-then-bolts", races = { }, text = "From 8: one press sends your demon in with Bane of Agony. It starts slowly, so the enemy stays on your demon." }, -- 68
        { kind = "macro", name = "warlock/bane-then-bolts", races = { }, text = "Keep pressing for Shadow Bolts while you have the mana. It's your strongest spell, and the enemy may come to you." }, -- 69
        { kind = "spell", name = "Shoot", races = { }, text = "Saving mana? Your wand does the rest for free, while your other spells keep hurting the enemy." }, -- 70
        { kind = "macro", name = "warlock/bane-then-bolts", races = { }, text = "Select one enemy and press it: your demon takes that one. Keep it selected until it's dead. Then do the other one." }, -- 71
        { kind = "spell", name = "Eureka!", races = { "gnome" }, text = "On the first one: Shadow Bolts do 10% more and cost 10% less for 8 seconds. Not your DoTs. 2 minute wait." }, -- 72
        { kind = "do", name = "Heal your demon", races = { }, text = "From 12 Health Funnel does it with your own health. A bandage, or a new demon, is often better." }, -- 73
        { kind = "do", name = "Pick your demon", races = { }, text = "The Imp until 20: it gives the group more health (Blood Pact). Then the Succubus or Incubus, which does more damage." }, -- 74
        { kind = "spell", name = "Demonic Sacrifice", races = { }, text = "A talent, but wait until 40. Then use it on your Imp and call the Succubus: 15% more Shadow damage for 2 hours." }, -- 75
        { kind = "spell", name = "Soul Link", races = { }, text = "A talent, from 30: cast it for each new demon. Then 30% of every hit on you goes to the demon, and you both do more damage." }, -- 76
        { kind = "spell", name = "Searing Pain", races = { }, text = "From 25, not before, and once the tank holds it well: it brands Skull, so your demon hits harder but gets more threat." }, -- 77
        { kind = "macro", name = "warlock/mouseover-corruption", races = { }, text = "From 4, on a boss, or when Skull still has most of its health. It has a casting time until about 45, so stand still." }, -- 78
        { kind = "do", name = "Brand it again", races = { }, text = "From 27 a brand is gone after 6 hits or 10 seconds. Then cast Searing Pain again. Tank losing the enemy? Stop that." }, -- 79
        { kind = "spell", name = "Blood Fury", races = { "orc" }, text = "10% more spell power for 15 seconds. Best on a boss, with all your spells on it. 2 minute wait." }, -- 80
        { kind = "spell", name = "Berserking", races = { "troll" }, text = "You cast 10% faster for 15 seconds. Best on a boss. 3 minute wait." }, -- 81
        { kind = "spell", name = "Eureka!", races = { "gnome" }, text = "Direct spells such as Searing Pain do 10% more and cost 10% less for 8 seconds. Not your DoTs. Best on a boss. 2 minute wait." }, -- 82
        { kind = "macro", name = "warlock/dot-main", races = { }, text = "Tab to each enemy, one press each: Bane of Agony. Your demon follows every press, so end on Skull." }, -- 83
        { kind = "avoid", name = "Searing Pain", races = { }, text = "Not on a pack: they die too soon for it, and your demon could take them from the tank." }, -- 84
        { kind = "spell", name = "Fel Domination", races = { }, text = "A talent, from about 29. Demon dead? Press this, then summon: the new one comes almost at once. 5 minute wait." }, -- 85
        { kind = "do", name = "Pick your demon", races = { }, text = "The Imp until 20, then the Succubus or Incubus: more damage. From 40 the Imp again, after Demonic Sacrifice." }, -- 86
        { kind = "spell", name = "Demonic Sacrifice", races = { }, text = "A talent, but wait until 40. Then use it on your Succubus or Incubus and call the Imp: 15% more Fire damage for 2 hours." }, -- 87
        { kind = "spell", name = "Searing Pain", races = { }, text = "Your main spell, once the tank holds it well. From 25 it also brands Skull, so your demon hits harder." }, -- 88
        { kind = "spell", name = "Immolate", races = { }, text = "On Skull, when it will live 15 seconds or more. When it's gone, cast it again." }, -- 89
        { kind = "macro", name = "warlock/mouseover-corruption", races = { }, text = "From 4, on a boss, or when Skull still has most of its health. It has a casting time, so stand still." }, -- 90
        { kind = "spell", name = "Soul Fire", races = { }, text = "From 48, on an enemy under 35% health: right after a Searing Pain it's faster, and costs no Soul Shard." }, -- 91
        { kind = "do", name = "Pick your demon", races = { }, text = "The Imp, from 10 the Voidwalker. From 20 the Succubus or Incubus: it kills faster, and from 25 you help it hold on." }, -- 92
        { kind = "do", name = "Armor and weapon", races = { }, text = "Demon Skin, then Demon Armor from 20: 30 minutes of armor. On your weapon: a Firestone from 28, a Spellstone from 36." }, -- 93
        { kind = "spell", name = "Searing Pain", races = { }, text = "From 25, not before: it brands the enemy, so your demon hits it harder and holds it better." }, -- 94
        { kind = "macro", name = "warlock/mouseover-corruption", races = { }, text = "From 4, on every enemy that isn't nearly dead. It has a casting time until about 45, so stand still." }, -- 95
        { kind = "do", name = "Brand it again", races = { }, text = "From 27 a brand is gone after 6 hits or 10 seconds. Then cast Searing Pain again, even if it cuts off a drain." }, -- 96
        { kind = "spell", name = "Searing Pain", races = { }, text = "From 25, only on your demon's enemy. It helps your demon's hits, so on the one in fear it's a waste." }, -- 97
        { kind = "spell", name = "Eureka!", races = { "gnome" }, text = "On your demon's enemy: Searing Pain does 10% more and costs 10% less for 8 seconds. Not your DoTs. 2 minute wait." }, -- 98
        { kind = "spell", name = "Fel Domination", races = { }, text = "A talent, from about 29. Demon dead, even in a fight? Press this, then summon: a new one almost at once. 5 minute wait." }, -- 99
        { kind = "do", name = "Pick your demon", races = { }, text = "The Imp, from 10 the Voidwalker, from 20 the Succubus or Incubus. From 40 the Voidwalker again: it holds enemies best." }, -- 100
        { kind = "spell", name = "Demonic Sacrifice", races = { }, text = "A talent, but wait until 40. Then use it on your Succubus or Incubus, and call the Voidwalker: 15% more Fire damage for 2 hours." }, -- 101
        { kind = "spell", name = "Immolate", races = { }, text = "On one with lots of health, once your demon holds it. Never first: it starts with a big hit." }, -- 102
        { kind = "macro", name = "warlock/mouseover-corruption", races = { }, text = "From 4, on every enemy that isn't nearly dead. It has a casting time, so stand still." }, -- 103
        { kind = "do", name = "Pick your demon", races = { }, text = "The Imp, at every level: it gives the group more health (Blood Pact, from 4), and it shoots from far away." }, -- 104
        { kind = "spell", name = "Fire Shield", races = { }, text = "Your Imp's spell, from 14: put it on the tank. Every enemy that hits the tank gets burned. It lasts 3 minutes." }, -- 105
        { kind = "spell", name = "Bane of Agony", races = { }, text = "From 8, on a boss, or on one that will live most of its 24 seconds. It starts slowly, so it's a safe first spell." }, -- 106
        { kind = "spell", name = "Immolate", races = { }, text = "On Skull, once the tank holds it. It burns for 15 seconds. When it's gone, cast it again." }, -- 107
        { kind = "spell", name = "Conflagrate", races = { }, text = "A talent, from 25: just before Immolate ends, as it uses it up. From about 39 it doesn't: press it every 10 seconds." }, -- 108
        { kind = "spell", name = "Shadowburn", races = { }, text = "A talent, from 20: the last hit, as a kill gives your Soul Shard back. From about 39 it always comes back: every 15 seconds." }, -- 109
        { kind = "macro", name = "warlock/shadow-bolt-then-incinerate", races = { }, text = "All the time in between. It's Shadow Bolt, and from 40 Incinerate: 25% more damage while Immolate burns." }, -- 110
        { kind = "spell", name = "Berserking", races = { "troll" }, text = "You cast 10% faster for 15 seconds. Best on a boss, with all your spells on it. 3 minute wait." }, -- 111
        { kind = "spell", name = "Eureka!", races = { "gnome" }, text = "Direct spells such as Shadow Bolt do 10% more and cost 10% less for 8 seconds. Not your DoTs. Best on a boss. 2 minute wait." }, -- 112
        { kind = "spell", name = "Bane of Havoc", races = { }, text = "A talent, from 30: on another enemy than Skull. 15% of what you do to the others hits it too." }, -- 113
        { kind = "spell", name = "Bane of Agony", races = { }, text = "On the others that will live a while: Tab, press, Tab, press. An enemy can only have one of your Banes." }, -- 114
        { kind = "do", name = "They die fast?", races = { }, text = "Then no Banes. Only Immolate and Conflagrate on Skull, and your main spell in between." }, -- 115
        { kind = "macro", name = "warlock/shadow-bolt-then-incinerate", races = { }, text = "Each press also sends your demon at the enemy you've selected. So have Skull selected, and wait until the tank has hit it." }, -- 116
        { kind = "do", name = "Pick your demon", races = { }, text = "The Imp until 20: more health for the group (Blood Pact). Then the Succubus or Incubus, which hits harder." }, -- 117
        { kind = "spell", name = "Amplify Curse", races = { }, text = "A talent, from about 53: just before a boss. It makes the next Bane of Agony 50% stronger. 3 minute wait." }, -- 118
        { kind = "macro", name = "warlock/bane-then-incinerate", races = { }, text = "From 8, on Skull: one press sends your demon in with Bane of Agony. It starts slowly, so the tank keeps the enemy." }, -- 119
        { kind = "macro", name = "warlock/mouseover-corruption", races = { }, text = "From 4, on a boss. From 47 it has no casting time: then on every enemy that will live a while, even while you walk." }, -- 120
        { kind = "macro", name = "warlock/bane-then-incinerate", races = { }, text = "All the time in between, keep pressing: Shadow Bolts, and from 40 Incinerate, which hits harder on an enemy with Immolate on it." }, -- 121
        { kind = "do", name = "They die fast?", races = { }, text = "Then no Banes: only Immolate and Conflagrate on Skull, and Shadowburn for the last hit." }, -- 122
        { kind = "spell", name = "Eureka!", races = { "gnome" }, text = "For a boss: direct spells such as Shadow Bolt do 10% more and cost 10% less for 8 seconds. Not your DoTs. 2 minute wait." }, -- 123
        { kind = "macro", name = "warlock/bane-then-incinerate", races = { }, text = "Each press also sends your demon at the enemy you've selected. So have Skull selected, and wait until the tank has hit it." }, -- 124
        { kind = "do", name = "Pick your demon", races = { }, text = "The Imp, then the Voidwalker from 10. From 20 the Succubus kills faster. Hit too often? Back to the Voidwalker." }, -- 125
        { kind = "do", name = "Armor and weapon", races = { }, text = "Demon Skin, then Demon Armor from 20. On your weapon: a Firestone from 28, a Spellstone from 36, a Firestone again from 40." }, -- 126
        { kind = "macro", name = "warlock/shadow-bolt-then-incinerate", races = { }, text = "First: it also sends your demon, which gets there while you cast. So the enemy looks at your demon, not at you." }, -- 127
        { kind = "spell", name = "Bane of Agony", races = { }, text = "From 8: next, as it starts slowly. Skip it on an enemy that dies fast." }, -- 128
        { kind = "spell", name = "Immolate", races = { }, text = "On every enemy, but never first: it starts with a big hit, and then the enemy may come to you." }, -- 129
        { kind = "macro", name = "warlock/shadow-bolt-then-incinerate", races = { }, text = "With plenty of mana: this is Shadow Bolt, and from 40 Incinerate, which is best while Immolate burns." }, -- 130
        { kind = "spell", name = "Shoot", races = { }, text = "Not much mana? Then your wand does the rest, for free, while your spells keep hurting the enemy." }, -- 131
        { kind = "spell", name = "Drain Life", races = { }, text = "From 14, when the enemy turns to you: it hurts the enemy, and gives you health back." }, -- 132
        { kind = "spell", name = "Shadowburn", races = { }, text = "A talent, from 20: when this hit will kill it, as a kill gives your Soul Shard back. From about 39, any time: every 15 seconds." }, -- 133
        { kind = "macro", name = "warlock/shadow-bolt-then-incinerate", races = { }, text = "On one enemy: your demon goes for it too. Keep it selected until it's dead. Then do the other one." }, -- 134
        { kind = "do", name = "Kill the first one", races = { }, text = "Leave the one in fear alone. A big hit, like Shadow Bolt or Conflagrate, can end its fear." }, -- 135
        { kind = "spell", name = "Life Tap", races = { }, text = "From 6. More health than mana? Press it, but keep enough health for a surprise." }, -- 136
        { kind = "macro", name = "warlock/bane-then-incinerate", races = { }, text = "From 8: one press sends your demon in with Bane of Agony. It starts slowly, so the enemy stays on your demon." }, -- 137
        { kind = "macro", name = "warlock/mouseover-corruption", races = { }, text = "From 47, on every enemy: it has no casting time then. Before that it's slow, so only on one with lots of health." }, -- 138
        { kind = "macro", name = "warlock/bane-then-incinerate", races = { }, text = "With plenty of mana, keep pressing: Shadow Bolts, and from 40 Incinerate, which is best while Immolate burns." }, -- 139
        { kind = "macro", name = "warlock/bane-then-incinerate", races = { }, text = "On one enemy: your demon goes for it too. Keep it selected until it's dead. Then do the other one." }, -- 140
    },
    warrior = {
        { kind = "do", name = "Mark a target", races = { }, text = "Put Skull on the enemy that should die first: a healer or caster if there is one. The group hits that one." }, -- 1
        { kind = "macro", name = "warrior/solo-main", races = { }, text = "One way in: Charge from 8 to 25 yards, for rage and a short stun. Do it first: it only works before the fight." }, -- 2
        { kind = "macro", name = "warrior/bloodrage-shout", races = { }, text = "Right after you Charge, press it twice: Bloodrage for rage, then Battle Shout. No Charge? Press it just before you pull." }, -- 3
        { kind = "macro", name = "warrior/stance-swap", races = { }, text = "Be in Defensive Stance when they reach you: 80% more threat, and you take 10% less damage." }, -- 4
        { kind = "do", name = "Use a corner", races = { }, text = "Casters stay back and shoot. Step behind a corner, and they have to walk up to you." }, -- 5
        { kind = "macro", name = "warrior/thunder-shout", races = { }, text = "First, and again every time it's ready: Thunder Clap hits up to 4. The next press is Demoralizing Shout: softer hits." }, -- 6
        { kind = "spell", name = "Revenge", races = { }, text = "Every time it lights up: big threat for 5 rage. Tab to the enemy you're about to lose, and use it there." }, -- 7
        { kind = "macro", name = "warrior/tank-main", races = { }, text = "After Thunder Shout, Tab to each enemy and give it one Sunder. Then stay on Skull. From 16 it raises Shield Block too." }, -- 8
        { kind = "macro", name = "warrior/rage-dump", races = { }, text = "Only above about 30 rage. From 20 it's Cleave, which hits two enemies." }, -- 9
        { kind = "spell", name = "Taunt", races = { }, text = "For an enemy that's hitting someone else. It does nothing to one that's already on you." }, -- 10
        { kind = "do", name = "Watch the group", races = { }, text = "Look at who the enemies face, not only at your target. A loose one often runs to the healer." }, -- 11
        { kind = "avoid", name = "Intimidating Shout", races = { }, text = "It's a fear, not a taunt: they run off, and can bring more back with them." }, -- 12
        { kind = "spell", name = "Revenge", races = { }, text = "Every time it lights up. It's your best threat for the rage." }, -- 13
        { kind = "macro", name = "warrior/tank-main", races = { }, text = "Sunder Armor up to 5 stacks, then keep them up. From 16 it raises Shield Block too." }, -- 14
        { kind = "macro", name = "warrior/thunder-shout", races = { }, text = "Keep both on the boss: it attacks slower and hits softer." }, -- 15
        { kind = "spell", name = "Shield Bash", races = { }, text = "Stops a spell and blocks that kind of magic for 6 seconds. Save it for the spell that hurts most." }, -- 16
        { kind = "spell", name = "Shield Wall", races = { }, text = "60% less damage for 12 seconds. Press it just before the big hits, not when you're nearly dead." }, -- 17
        { kind = "do", name = "Turn it around", races = { }, text = "Face the boss away from the group. Some hit everyone in front of them." }, -- 18
        { kind = "spell", name = "Blood Fury", races = { "orc" }, text = "10% more attack power for 15 seconds. More damage is more threat. 2 minute wait." }, -- 19
        { kind = "spell", name = "Berserking", races = { "troll" }, text = "You attack 10% faster for 15 seconds. More damage is more threat. 3 minute wait." }, -- 20
        { kind = "spell", name = "Eureka!", races = { "gnome" }, text = "Your abilities hit 10% harder and cost 10% less rage for 8 seconds. More damage is more threat. 2 minute wait." }, -- 21
        { kind = "spell", name = "Elune's Light", races = { "night-elf" }, text = "10% more crit chance for 15 seconds. More damage is more threat. 3 minute wait." }, -- 22
        { kind = "spell", name = "Taunt", races = { }, text = "One loose enemy: Taunt it, then hit it so it stays. Ready again after 8 seconds." }, -- 23
        { kind = "spell", name = "Challenging Shout", races = { }, text = "Many loose enemies: all within 10 yards attack you for 6 seconds. Use them to build threat. 10 minute wait." }, -- 24
        { kind = "spell", name = "War Stomp", races = { "tauren" }, text = "Stuns up to 5 enemies near you for 2 seconds: time to pick up a loose one." }, -- 25
        { kind = "spell", name = "Last Stand", races = { }, text = "30% more health for 20 seconds, then it goes away. It gives the healer time to catch up." }, -- 26
        { kind = "spell", name = "Shield Wall", races = { }, text = "60% less damage for 12 seconds, when there are more enemies than you meant to pull." }, -- 27
        { kind = "spell", name = "Retaliation", races = { }, text = "Go to Battle Stance, press it, go back: it stays on. For 15 seconds you hit back at everything in front of you." }, -- 28
        { kind = "do", name = "Two stances", races = { }, text = "Battle Stance is only for the start. Defensive Stance is for the fight: you take less damage, and Revenge works there." }, -- 29
        { kind = "macro", name = "warrior/solo-main", races = { }, text = "Charge from 8 to 25 yards. Press it again for Rend, on an enemy that will live a while." }, -- 30
        { kind = "spell", name = "Victory Rush", races = { }, text = "Lit from your last kill? Press it now: a free hit that heals you for 10%." }, -- 31
        { kind = "macro", name = "warrior/stance-swap", races = { }, text = "Now go to Defensive Stance, and stay there until it's dead. From 14 you keep 10 rage when you swap." }, -- 32
        { kind = "macro", name = "warrior/bloodrage-shout", races = { }, text = "Short of rage? One press is Bloodrage: 20 rage for some of your health. Leave it when your health is low." }, -- 33
        { kind = "macro", name = "warrior/revenge-block", races = { }, text = "Keep pressing it. Shield Block gives you blocks, blocks give rage and light up Revenge, and Revenge is your damage." }, -- 34
        { kind = "macro", name = "warrior/tank-main", races = { }, text = "Rage to spare? Sunder Armor makes your next hits stronger. Save some rage when it's nearly dead." }, -- 35
        { kind = "do", name = "Take Vanguard", races = { }, text = "It's your level 25 talent point. Until you have it, play the way it says for \"until 25\"." }, -- 36
        { kind = "macro", name = "warrior/revenge-block", races = { }, text = "Before the fight it Charges, from 8 to 25 yards. Then keep pressing it: Shield Block and Revenge." }, -- 37
        { kind = "macro", name = "warrior/taunt-or-victory-rush", races = { }, text = "When you're alone it's Victory Rush: it lights up for 20 seconds after a kill, and heals you for 10%." }, -- 38
        { kind = "spell", name = "Shield Slam", races = { }, text = "From 40, whenever it's ready: your biggest hit." }, -- 39
        { kind = "macro", name = "warrior/bloodrage-shout", races = { }, text = "Short of rage? One press is Bloodrage. Leave it when your health is low." }, -- 40
        { kind = "spell", name = "Thunder Clap", races = { }, text = "Early in the fight: slower hits for the rest of it. From 14 press the button twice: Demoralizing Shout makes them softer too." }, -- 41
        { kind = "spell", name = "Revenge", races = { }, text = "In Defensive Stance, every time it lights up. More enemies mean more blocks, so it lights up more." }, -- 42
        { kind = "spell", name = "Retaliation", races = { }, text = "Battle Stance: for 15 seconds you hit back at everything in front of you. Best with three or more on you." }, -- 43
        { kind = "do", name = "Your level or lower", races = { }, text = "You miss higher ones more, and a miss gives no rage. For an elite, bring a friend if you can." }, -- 44
        { kind = "spell", name = "Thunder Clap", races = { }, text = "Early, and again when it runs out. From 14 press it twice, for Demoralizing Shout: both make it hurt less." }, -- 45
        { kind = "spell", name = "Shield Bash", races = { }, text = "A caster: stop its spell with this. It needs a shield. Casters don't give you blocks, so save rage for it." }, -- 46
        { kind = "spell", name = "Disarm", races = { }, text = "An enemy with a weapon: takes it away for 10 seconds, in Defensive Stance." }, -- 47
        { kind = "spell", name = "Last Stand", races = { }, text = "A talent: 30% more health for 20 seconds. Press it before you're nearly dead." }, -- 48
        { kind = "spell", name = "Shield Wall", races = { }, text = "From 28, Defensive Stance: 60% less damage for 12 seconds. Press it at about half health." }, -- 49
        { kind = "spell", name = "Blood Fury", races = { "orc" }, text = "10% more attack power for 15 seconds, to end it sooner. 2 minute wait." }, -- 50
        { kind = "spell", name = "Berserking", races = { "troll" }, text = "You attack 10% faster for 15 seconds, to end it sooner. 3 minute wait." }, -- 51
        { kind = "spell", name = "Eureka!", races = { "gnome" }, text = "Your abilities hit 10% harder and cost 10% less rage for 8 seconds, but not Rend. Have some rage first. 2 minute wait." }, -- 52
        { kind = "spell", name = "Elune's Light", races = { "night-elf" }, text = "10% more crit chance for 15 seconds, to end it sooner. 3 minute wait." }, -- 53
        { kind = "macro", name = "warrior/stance-swap", races = { }, text = "Until 25: back to Battle Stance, so you can Charge the next one." }, -- 54
        { kind = "do", name = "Go straight on", races = { }, text = "With enough health, Charge the next one at once: you keep your rage, and Victory Rush is still lit." }, -- 55
        { kind = "do", name = "Bandage first, then eat", races = { }, text = "Learn First Aid: bandages heal faster than food, and the cloth drops from what you kill." }, -- 56
        { kind = "do", name = "Eat cooked food", races = { }, text = "The food buff gives 5% more experience from kills." }, -- 57
        { kind = "do", name = "Keep your weapon new", races = { }, text = "A better weapon helps a warrior more than any other piece. Dungeon quests give good ones." }, -- 58
        { kind = "spell", name = "Intimidating Shout", races = { }, text = "Solo it's good: your target freezes, and up to 5 others near you run for 8 seconds. Go the other way." }, -- 59
        { kind = "macro", name = "warrior/hamstring-then-challenging-shout", races = { }, text = "In Battle Stance it's Hamstring: slow the enemy, then walk away from it." }, -- 60
        { kind = "spell", name = "War Stomp", races = { "tauren" }, text = "Stuns everything near you for 2 seconds: a head start." }, -- 61
        { kind = "spell", name = "Shield Wall", races = { }, text = "60% less damage for 12 seconds in Defensive Stance: enough to finish a close fight." }, -- 62
        { kind = "do", name = "Run early", races = { }, text = "Run back the way you came, where the enemies are dead already. Not deeper in." }, -- 63
        { kind = "do", name = "Give the tank 3 seconds", races = { }, text = "Let the tank hit everything first. Hit early, and the enemies turn to you." }, -- 64
        { kind = "macro", name = "warrior/solo-main", races = { }, text = "Then Charge in, from 8 to 25 yards. It gives rage, and only works before you're in the fight." }, -- 65
        { kind = "macro", name = "warrior/bloodrage-shout", races = { }, text = "Right after the Charge, press it twice: Bloodrage for rage, then Battle Shout for the group." }, -- 66
        { kind = "do", name = "Hit Skull", races = { }, text = "Attack the marked enemy, or the tank's target. That's the one the tank holds best." }, -- 67
        { kind = "macro", name = "warrior/solo-main", races = { }, text = "Rend, then Overpower each time it lights up after a dodge. In a group, wait for the tank before you Charge." }, -- 68
        { kind = "macro", name = "warrior/heroic-strike-then-mortal-strike", races = { }, text = "From 40 it's Mortal Strike: press it whenever it's ready. Before that it's Heroic Strike: only above about 40 rage." }, -- 69
        { kind = "macro", name = "warrior/hamstring-then-slam", races = { }, text = "From about 39 (Improved Slam) it's Slam: whenever it's ready. Stand still for the short cast." }, -- 70
        { kind = "spell", name = "Spearing Strike", races = { }, text = "A talent. It gives you 15 rage, so press it when you're short." }, -- 71
        { kind = "spell", name = "Execute", races = { }, text = "Under 20% health. In a group the kill is worth the rage." }, -- 72
        { kind = "spell", name = "Recklessness", races = { }, text = "From 50, Berserker Stance: a boss's last 20%. You take 20% more damage, so tell the healer." }, -- 73
        { kind = "spell", name = "Blood Fury", races = { "orc" }, text = "10% more attack power for 15 seconds. On a boss, together with your other big ones. 2 minute wait." }, -- 74
        { kind = "spell", name = "Berserking", races = { "troll" }, text = "You attack 10% faster for 15 seconds. On a boss, together with your other big ones. 3 minute wait." }, -- 75
        { kind = "spell", name = "Elune's Light", races = { "night-elf" }, text = "10% more crit chance for 15 seconds. On a boss, together with your other big ones. 3 minute wait." }, -- 76
        { kind = "do", name = "Save rage", races = { }, text = "Stop pressing Cleave a few seconds before Sweeping Strikes is ready. It costs 30 rage." }, -- 77
        { kind = "spell", name = "Sweeping Strikes", races = { }, text = "Once the tank has them all. Your next 5 hits each strike a second enemy. Battle Stance only." }, -- 78
        { kind = "spell", name = "Whirlwind", races = { }, text = "Right after it: swap to Berserker Stance and hit up to 4. A swap keeps up to 25 rage, just what it costs." }, -- 79
        { kind = "macro", name = "warrior/solo-main", races = { }, text = "Back in Battle Stance: Rend on Skull, and Overpower when it lights up." }, -- 80
        { kind = "spell", name = "Cleave", races = { }, text = "Only above about 60 rage." }, -- 81
        { kind = "do", name = "Enemy on you?", races = { }, text = "Stop hitting and walk it to the tank. Running away keeps it out of the tank's reach." }, -- 82
        { kind = "do", name = "Healer in trouble?", races = { }, text = "Hit the enemy that's on the healer, even if it isn't Skull." }, -- 83
        { kind = "macro", name = "warrior/shield-bash-then-pummel", races = { }, text = "Stops a spell. Shield Bash needs a shield; from 38 it's Pummel in Berserker Stance." }, -- 84
        { kind = "spell", name = "Taunt", races = { }, text = "Only if the tank is down: Defensive Stance and Taunt can save the healer." }, -- 85
        { kind = "avoid", name = "Intimidating Shout", races = { }, text = "Not in a dungeon: they run off, and can bring more back with them." }, -- 86
        { kind = "do", name = "Stay in Battle Stance", races = { }, text = "Charge and Overpower only work there. From 36, go to Berserker Stance just for Whirlwind, then come back." }, -- 87
        { kind = "macro", name = "warrior/solo-main", races = { }, text = "Charge from 8 to 25 yards, then Rend. Overpower whenever it lights up." }, -- 88
        { kind = "spell", name = "Victory Rush", races = { }, text = "For 20 seconds after a kill: a free hit that heals you for 10%. Best when you're under 90% health." }, -- 89
        { kind = "spell", name = "Spearing Strike", races = { }, text = "A talent. A hit that gives you 15 rage: press it whenever it's ready." }, -- 90
        { kind = "macro", name = "warrior/heroic-strike-then-mortal-strike", races = { }, text = "From 40 it's Mortal Strike: whenever it's ready. Before that it's Heroic Strike: only above about 40 rage." }, -- 91
        { kind = "macro", name = "warrior/hamstring-then-slam", races = { }, text = "From about 39 (Improved Slam) it's Slam: whenever it's ready. Before that, slow an enemy that runs." }, -- 92
        { kind = "avoid", name = "Execute", races = { }, text = "Usually. Solo, the rage does more good on the next enemy." }, -- 93
        { kind = "spell", name = "Sweeping Strikes", races = { }, text = "A talent. Your next 5 hits each strike a second enemy. Battle Stance only." }, -- 94
        { kind = "spell", name = "Whirlwind", races = { }, text = "From 36, right after Sweeping Strikes: swap to Berserker Stance and hit up to 4." }, -- 95
        { kind = "spell", name = "Cleave", races = { }, text = "Only above about 50 rage, so there's enough left for the rest." }, -- 96
        { kind = "do", name = "Put a shield on", races = { }, text = "One-hander, shield and Defensive Stance: you take less damage, and Shield Block and Revenge work." }, -- 97
        { kind = "spell", name = "Recklessness", races = { }, text = "From 50, Berserker Stance: far more crits for 15 seconds, but you take 20% more damage. To finish it off." }, -- 98
        { kind = "macro", name = "warrior/hamstring-then-slam", races = { }, text = "Hamstring until about 39: slow the enemy, then walk away from it." }, -- 99
        { kind = "spell", name = "Retaliation", races = { }, text = "Or fight on: in Battle Stance, 15 seconds of hitting back at everything in front of you." }, -- 100
        { kind = "spell", name = "Whirlwind", races = { }, text = "From 36, first whenever it's ready, even on one enemy." }, -- 101
        { kind = "macro", name = "warrior/heroic-strike-then-bloodthirst", races = { }, text = "From 40 it's Bloodthirst: whenever it's ready. Before that it's Heroic Strike: only above about 60 rage." }, -- 102
        { kind = "spell", name = "Execute", races = { }, text = "From 24, for an enemy under 20% health." }, -- 103
        { kind = "macro", name = "warrior/solo-main", races = { }, text = "In Battle Stance: Rend, and Overpower when it lights up. Wait for the tank before you Charge." }, -- 104
        { kind = "spell", name = "Reckless Swings", races = { }, text = "A talent: more rage from your next 4 hits, for a quarter of your base health. Watch your health." }, -- 105
        { kind = "spell", name = "Death Wish", races = { }, text = "A talent: 20% more damage for 30 seconds. Best on a boss's last 20%." }, -- 106
        { kind = "spell", name = "Blood Fury", races = { "orc" }, text = "10% more attack power for 15 seconds. On a boss, together with Death Wish. 2 minute wait." }, -- 107
        { kind = "spell", name = "Berserking", races = { "troll" }, text = "You attack 10% faster for 15 seconds. On a boss, together with Death Wish. 3 minute wait." }, -- 108
        { kind = "spell", name = "Elune's Light", races = { "night-elf" }, text = "10% more crit chance for 15 seconds. On a boss, together with Death Wish. 3 minute wait." }, -- 109
        { kind = "spell", name = "Whirlwind", races = { }, text = "From 36, whenever it's ready: up to 4 enemies near you. Let the tank hit them first." }, -- 110
        { kind = "spell", name = "Death Wish", races = { }, text = "A talent: on a big pack, just before Whirlwind." }, -- 111
        { kind = "spell", name = "Bloodthirst", races = { }, text = "A talent, from 40: on Skull, whenever it's ready." }, -- 112
        { kind = "spell", name = "Cleave", races = { }, text = "Only above about 60 rage. Until 36 it's your one button for two enemies." }, -- 113
        { kind = "do", name = "Mostly Battle Stance", races = { }, text = "You take less damage there. From 36, Berserker Stance for two or more. A swap keeps only 10 rage, so don't go back and forth." }, -- 114
        { kind = "macro", name = "warrior/heroic-strike-then-bloodthirst", races = { }, text = "From 40 it's Bloodthirst: whenever it's ready. Before that it's Heroic Strike: only when you have rage to spare." }, -- 115
        { kind = "spell", name = "Victory Rush", races = { }, text = "For 20 seconds after a kill: a free hit that heals you for 10%." }, -- 116
        { kind = "spell", name = "Execute", races = { }, text = "From 24, to finish an enemy off when you have less than 20 rage." }, -- 117
        { kind = "macro", name = "warrior/bloodrage-shout", races = { }, text = "If you have the Gore Drinker talent, Bloodrage makes your next 3 hits heal you a little." }, -- 118
        { kind = "spell", name = "Reckless Swings", races = { }, text = "A talent: more rage from your next 4 hits, for a quarter of your base health. Only above 30%." }, -- 119
        { kind = "spell", name = "Death Wish", races = { }, text = "A talent: 20% more damage for 30 seconds. Two enemies at once is a good time for it." }, -- 120
        { kind = "spell", name = "Whirlwind", races = { }, text = "From 36: after the Charge, swap to Berserker Stance and stay for this fight. It hits up to 4 enemies near you." }, -- 121
        { kind = "spell", name = "Death Wish", races = { }, text = "A talent: 20% more damage for 30 seconds, and you can't be feared." }, -- 122
        { kind = "macro", name = "warrior/hamstring-then-execute", races = { }, text = "Hamstring until 24: slow the enemy, then walk away from it. After that, finish the one that's nearly dead." }, -- 123
    },
}
ns.Data.play = {
    druid = {
        { slug = "feral-dps", label = "Damage: dungeons", keyRoles = { "cat", "bear", "caster" }, builds = { "feral", "feral-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "A pull is the start of a fight. The tank does it, not you.",
                tips = { steps.druid[1], steps.druid[2], steps.druid[3], steps.druid[4], steps.druid[5], steps.druid[6] } },
            { slug = "one", label = "One enemy or a boss", goal = "Keep Rake and Rip on it. They're bleeds: damage over time.",
                tips = { steps.druid[7], steps.druid[8], steps.druid[9], steps.druid[10], steps.druid[11], steps.druid[12], steps.druid[13] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group. A cat hits one at a time, so spread Rake, then kill Skull.",
                tips = { steps.druid[14], steps.druid[15], steps.druid[16], steps.druid[17], steps.druid[18], steps.druid[19] } },
            { slug = "group", label = "Helping the group", goal = "You can heal and bring back the dead. Do it when it saves someone: it's worth more than damage.",
                tips = { steps.druid[20], steps.druid[21], steps.druid[22], steps.druid[23] } },
            { slug = "trouble", label = "When it goes wrong", goal = "Be ready to turn into a bear: it can save you, and the group.",
                tips = { steps.druid[24], steps.druid[25], steps.druid[26], steps.druid[27], steps.druid[28], steps.druid[29] } },
        } },
        { slug = "feral-solo", label = "Solo: leveling", keyRoles = { "cat", "bear", "caster" }, builds = { "feral", "feral-group" }, whens = {
            { slug = "early", label = "Until level 20", goal = "Two spells from far away, then fight as a bear. Cat Form comes at 20.",
                tips = { steps.druid[30], steps.druid[31], steps.druid[32], steps.druid[33], steps.druid[34], steps.druid[35], steps.druid[36] } },
            { slug = "pull", label = "Before a fight, from 20", goal = "One enemy, in Cat Form. Start from behind if you can.",
                tips = { steps.druid[37], steps.druid[38], steps.druid[39], steps.druid[40], steps.druid[41] } },
            { slug = "one", label = "One enemy, from 20", goal = "Get combo points with Claw and Rake, then spend them all at once.",
                tips = { steps.druid[42], steps.druid[43], steps.druid[44], steps.druid[12], steps.druid[45], steps.druid[46] } },
            { slug = "many", label = "Two or more", goal = "Go to Bear Form: you take less damage, and Swipe hits three at once.",
                tips = { steps.druid[47], steps.druid[48], steps.druid[49], steps.druid[50], steps.druid[51], steps.druid[52] } },
            { slug = "rest", label = "Between fights", goal = "Your heals and your forms mean you hardly ever sit down.",
                tips = { steps.druid[53], steps.druid[54], steps.druid[55], steps.druid[56], steps.druid[57] } },
            { slug = "trouble", label = "Getting away", goal = "Leave while you still have mana for a shift and a heal.",
                tips = { steps.druid[58], steps.druid[59], steps.druid[60], steps.druid[61], steps.druid[62], steps.druid[63] } },
        } },
        { slug = "tank", label = "Tank: dungeons", keyRoles = { "bear", "caster", "cat" }, builds = { "bear", "bear-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "A pull is the start of a fight. Bring the enemies to you, and have rage ready.",
                tips = { steps.druid[64], steps.druid[65], steps.druid[66], steps.druid[67], steps.druid[68], steps.druid[69] } },
            { slug = "pack", label = "Holding a pack", goal = "A pack is a group. Hit every enemy early, so none of them looks at the healer.",
                tips = { steps.druid[70], steps.druid[71], steps.druid[72], steps.druid[73], steps.druid[74], steps.druid[75], steps.druid[76] } },
            { slug = "boss", label = "Boss", goal = "Build threat on one enemy, and take less damage.",
                tips = { steps.druid[77], steps.druid[78], steps.druid[79], steps.druid[80], steps.druid[81], steps.druid[82], steps.druid[83] } },
            { slug = "trouble", label = "When it goes wrong", goal = "Get loose enemies off the healer first, and stay in Bear Form.",
                tips = { steps.druid[84], steps.druid[85], steps.druid[86], steps.druid[87], steps.druid[88], steps.druid[89] } },
            { slug = "rest", label = "Between pulls", goal = "You have mana that you don't use as a bear. Spend it now, on heals.",
                tips = { steps.druid[90], steps.druid[91], steps.druid[92], steps.druid[93], steps.druid[94] } },
        } },
        { slug = "bear-solo", label = "Solo: leveling", keyRoles = { "cat", "bear", "caster" }, builds = { "bear", "bear-group" }, whens = {
            { slug = "early", label = "Until level 20", goal = "Two spells from far away, then fight as a bear. Cat Form comes at 20.",
                tips = { steps.druid[30], steps.druid[31], steps.druid[32], steps.druid[95], steps.druid[34], steps.druid[35], steps.druid[96] } },
            { slug = "pull", label = "Before a fight, from 20", goal = "One enemy, in Cat Form. Start from behind if you can.",
                tips = { steps.druid[97], steps.druid[38], steps.druid[39], steps.druid[40], steps.druid[41] } },
            { slug = "one", label = "One enemy, from 20", goal = "Get combo points with Claw and Rake, then spend them all at once.",
                tips = { steps.druid[42], steps.druid[43], steps.druid[44], steps.druid[12], steps.druid[45], steps.druid[98] } },
            { slug = "many", label = "Two or more", goal = "Go to Bear Form: you take less damage, and Swipe hits three at once.",
                tips = { steps.druid[99], steps.druid[48], steps.druid[100], steps.druid[50], steps.druid[51], steps.druid[52] } },
            { slug = "rest", label = "Between fights", goal = "Your heals and your forms mean you hardly ever sit down.",
                tips = { steps.druid[53], steps.druid[54], steps.druid[55], steps.druid[56], steps.druid[57] } },
            { slug = "trouble", label = "Getting away", goal = "Leave while you still have mana for a shift and a heal.",
                tips = { steps.druid[59], steps.druid[60], steps.druid[61], steps.druid[101], steps.druid[63] } },
        } },
        { slug = "balance-dps", label = "Damage: dungeons", keyRoles = { "caster", "bear" }, builds = { "balance" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "A pull is the start of a fight. The tank does it, not you.",
                tips = { steps.druid[102], steps.druid[103], steps.druid[5], steps.druid[6] } },
            { slug = "one", label = "One enemy or a boss", goal = "Keep your damage over time on it. Fill the gaps with Wrath, and later Starfire.",
                tips = { steps.druid[104], steps.druid[105], steps.druid[106], steps.druid[107], steps.druid[108], steps.druid[109] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group. How many are there, and will they live long enough?",
                tips = { steps.druid[110], steps.druid[111], steps.druid[112], steps.druid[113], steps.druid[114] } },
            { slug = "group", label = "Helping the group", goal = "You're the backup healer: always keep some mana for that.",
                tips = { steps.druid[115], steps.druid[116], steps.druid[117], steps.druid[118], steps.druid[119] } },
            { slug = "mana", label = "Saving mana", goal = "Mana is what you run out of first. Plan for it.",
                tips = { steps.druid[120], steps.druid[121], steps.druid[55], steps.druid[122] } },
            { slug = "trouble", label = "When it goes wrong", goal = "You can't take many hits. Bring the enemy to the tank, or hold it.",
                tips = { steps.druid[123], steps.druid[124], steps.druid[125], steps.druid[126], steps.druid[127], steps.druid[128] } },
        } },
        { slug = "balance-solo", label = "Solo: leveling", keyRoles = { "caster", "bear" }, builds = { "balance" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "Full health, plenty of mana, and as far away as you can.",
                tips = { steps.druid[129], steps.druid[130], steps.druid[131], steps.druid[132] } },
            { slug = "one", label = "One enemy", goal = "Hold it far away from you, and cast until it's dead.",
                tips = { steps.druid[133], steps.druid[134], steps.druid[135], steps.druid[136], steps.druid[137], steps.druid[138], steps.druid[139] } },
            { slug = "many", label = "Two or more, until 40", goal = "Damage over time on all, then fight as a bear. Start with two, then try more.",
                tips = { steps.druid[140], steps.druid[141], steps.druid[142], steps.druid[143], steps.druid[144], steps.druid[145] } },
            { slug = "storm", label = "Two or more, from 40", goal = "Heal first, then turn into a moonkin and stay in it: no more Bear Form.",
                tips = { steps.druid[146], steps.druid[147], steps.druid[148], steps.druid[149], steps.druid[150] } },
            { slug = "rest", label = "Between fights", goal = "Mana is what you run out of first. Never start without it.",
                tips = { steps.druid[151], steps.druid[152], steps.druid[55], steps.druid[153], steps.druid[57] } },
            { slug = "trouble", label = "Getting away", goal = "Leave while you still have mana for two spells.",
                tips = { steps.druid[154], steps.druid[155], steps.druid[156], steps.druid[62], steps.druid[157], steps.druid[158], steps.druid[63] } },
        } },
        { slug = "resto-heal", label = "Healer: dungeons", keyRoles = { "caster", "bear", "cat" }, builds = { "restoration", "restoration-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "Start with full mana. You heal in your own body, not in a form.",
                tips = { steps.druid[159], steps.druid[160], steps.druid[161], steps.druid[162] } },
            { slug = "tank", label = "The tank is taking hits", goal = "This is your main job. Two heals that keep working, and fast ones only in danger.",
                tips = { steps.druid[163], steps.druid[164], steps.druid[165], steps.druid[166], steps.druid[167], steps.druid[168] } },
            { slug = "group", label = "Others are hurt too", goal = "Keep the tank alive first, then whoever is closest to dying.",
                tips = { steps.druid[169], steps.druid[170], steps.druid[171], steps.druid[172], steps.druid[173], steps.druid[174] } },
            { slug = "calm", label = "Everyone is healthy", goal = "Save your mana now, so you have it when things get hard.",
                tips = { steps.druid[175], steps.druid[176], steps.druid[177], steps.druid[178], steps.druid[55], steps.druid[122] } },
            { slug = "trouble", label = "When it goes wrong", goal = "Save the one who is dying, and don't run away from the tank.",
                tips = { steps.druid[179], steps.druid[180], steps.druid[181], steps.druid[182], steps.druid[125], steps.druid[183], steps.druid[184] } },
        } },
        { slug = "resto-solo", label = "Solo: leveling", keyRoles = { "caster", "bear", "cat" }, builds = { "restoration", "restoration-group" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "One enemy at a time. You kill slowly, but you're hard to kill.",
                tips = { steps.druid[37], steps.druid[185], steps.druid[186] } },
            { slug = "one", label = "One enemy", goal = "Moonfire, then Wrath until it's dead. Heal when you need to.",
                tips = { steps.druid[187], steps.druid[188], steps.druid[189], steps.druid[190], steps.druid[191], steps.druid[139] } },
            { slug = "many", label = "Two or more", goal = "Hold one, fight the other, and keep your heals on yourself.",
                tips = { steps.druid[192], steps.druid[193], steps.druid[194], steps.druid[195], steps.druid[196], steps.druid[197], steps.druid[198] } },
            { slug = "rest", label = "Between fights", goal = "Health is cheap for you. Look after your mana.",
                tips = { steps.druid[199], steps.druid[152], steps.druid[55], steps.druid[200], steps.druid[57] } },
            { slug = "trouble", label = "Getting away", goal = "Leave while you still have mana for two spells.",
                tips = { steps.druid[154], steps.druid[155], steps.druid[156], steps.druid[62], steps.druid[157], steps.druid[158], steps.druid[63] } },
        } },
    },
    hunter = {
        { slug = "bm-dps", label = "Damage: dungeons", keyRoles = { "solo" }, builds = { "beast-mastery", "beast-mastery-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you, and not your pet.",
                tips = { steps.hunter[1], steps.hunter[2], steps.hunter[3], steps.hunter[4], steps.hunter[5] } },
            { slug = "one", label = "One enemy", goal = "Stay well back, keep shooting, and keep your pet on the same enemy.",
                tips = { steps.hunter[6], steps.hunter[7], steps.hunter[8], steps.hunter[9], steps.hunter[10] } },
            { slug = "boss", label = "A boss", goal = "A long fight: now use everything with a long wait.",
                tips = { steps.hunter[11], steps.hunter[12], steps.hunter[13], steps.hunter[14], steps.hunter[15], steps.hunter[16] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group. Stay on Skull, and hit the rest only when the tank has them all.",
                tips = { steps.hunter[17], steps.hunter[18], steps.hunter[19], steps.hunter[20], steps.hunter[21] } },
            { slug = "trouble", label = "An enemy is on you", goal = "It's the tank's to fix. Help the tank get it back.",
                tips = { steps.hunter[22], steps.hunter[23], steps.hunter[24], steps.hunter[25], steps.hunter[26] } },
            { slug = "rest", label = "Between fights", goal = "Get your pet, your mana and your arrows ready before the tank goes on.",
                tips = { steps.hunter[27], steps.hunter[28], steps.hunter[29], steps.hunter[30], steps.hunter[31], steps.hunter[32] } },
        } },
        { slug = "bm-solo", label = "Solo: leveling", keyRoles = { "solo" }, builds = { "beast-mastery", "beast-mastery-group" }, whens = {
            { slug = "early", label = "Until 10: no pet yet", goal = "Shoot while the enemy walks to you, and finish it up close.",
                tips = { steps.hunter[33], steps.hunter[34], steps.hunter[35], steps.hunter[36], steps.hunter[37], steps.hunter[38], steps.hunter[39] } },
            { slug = "pull", label = "Before each fight", goal = "A fed and healed pet, the right Aspect, and one enemy that stands alone.",
                tips = { steps.hunter[40], steps.hunter[41], steps.hunter[28], steps.hunter[42], steps.hunter[43], steps.hunter[31] } },
            { slug = "one", label = "One enemy, from 10", goal = "Your pet goes first and takes the hits. You stay back and shoot.",
                tips = { steps.hunter[44], steps.hunter[45], steps.hunter[7], steps.hunter[46], steps.hunter[9], steps.hunter[47], steps.hunter[32] } },
            { slug = "many", label = "Two or more", goal = "Your pet holds one. Freeze the second, and kill them one at a time.",
                tips = { steps.hunter[48], steps.hunter[49], steps.hunter[50], steps.hunter[51], steps.hunter[52], steps.hunter[53] } },
            { slug = "hard", label = "A hard one", goal = "Start with full health and mana, and use everything with a long wait.",
                tips = { steps.hunter[54], steps.hunter[55], steps.hunter[56], steps.hunter[14], steps.hunter[15], steps.hunter[16] } },
            { slug = "trouble", label = "An enemy is on you", goal = "Give it back to your pet, or slow it down and step away.",
                tips = { steps.hunter[57], steps.hunter[58], steps.hunter[59], steps.hunter[60], steps.hunter[61] } },
        } },
        { slug = "mm-dps", label = "Damage: dungeons", keyRoles = { "solo" }, builds = { "marksmanship" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you, and not your pet.",
                tips = { steps.hunter[62], steps.hunter[2], steps.hunter[3], steps.hunter[63], steps.hunter[4], steps.hunter[5] } },
            { slug = "one", label = "One enemy", goal = "Stay well back, keep shooting, and keep your pet on the same enemy.",
                tips = { steps.hunter[6], steps.hunter[64], steps.hunter[8], steps.hunter[10] } },
            { slug = "boss", label = "A boss", goal = "A long fight: now use everything with a long wait.",
                tips = { steps.hunter[65], steps.hunter[13], steps.hunter[14], steps.hunter[15], steps.hunter[16] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group. Stay on Skull, and hit the rest only when the tank has them all.",
                tips = { steps.hunter[17], steps.hunter[18], steps.hunter[19], steps.hunter[20], steps.hunter[21] } },
            { slug = "trouble", label = "An enemy is on you", goal = "It's the tank's to fix. Help the tank get it back.",
                tips = { steps.hunter[22], steps.hunter[23], steps.hunter[24], steps.hunter[25], steps.hunter[26] } },
            { slug = "rest", label = "Between fights", goal = "Get your pet, your mana and your arrows ready before the tank goes on.",
                tips = { steps.hunter[27], steps.hunter[28], steps.hunter[29], steps.hunter[30], steps.hunter[66], steps.hunter[32] } },
        } },
        { slug = "mm-group-dps", label = "Damage: dungeons", keyRoles = { "solo" }, builds = { "marksmanship-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you, and not your pet.",
                tips = { steps.hunter[62], steps.hunter[2], steps.hunter[3], steps.hunter[63], steps.hunter[67], steps.hunter[4], steps.hunter[5] } },
            { slug = "one", label = "One enemy", goal = "Stay well back, keep shooting, and keep your pet on the same enemy.",
                tips = { steps.hunter[6], steps.hunter[64], steps.hunter[8], steps.hunter[10] } },
            { slug = "boss", label = "A boss", goal = "A long fight: now use everything with a long wait.",
                tips = { steps.hunter[65], steps.hunter[68], steps.hunter[13], steps.hunter[14], steps.hunter[15], steps.hunter[16] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group. Stay on Skull, and hit the rest only when the tank has them all.",
                tips = { steps.hunter[17], steps.hunter[18], steps.hunter[19], steps.hunter[20], steps.hunter[21] } },
            { slug = "trouble", label = "An enemy is on you", goal = "It's the tank's to fix. Help the tank get it back.",
                tips = { steps.hunter[22], steps.hunter[23], steps.hunter[24], steps.hunter[25], steps.hunter[26] } },
            { slug = "rest", label = "Between fights", goal = "Get your pet, your mana and your arrows ready before the tank goes on.",
                tips = { steps.hunter[27], steps.hunter[28], steps.hunter[29], steps.hunter[30], steps.hunter[66], steps.hunter[32] } },
        } },
        { slug = "mm-solo", label = "Solo: leveling", keyRoles = { "solo" }, builds = { "marksmanship" }, whens = {
            { slug = "early", label = "Until 10: no pet yet", goal = "Shoot while the enemy walks to you, and finish it up close.",
                tips = { steps.hunter[33], steps.hunter[34], steps.hunter[35], steps.hunter[36], steps.hunter[37], steps.hunter[38], steps.hunter[39] } },
            { slug = "pull", label = "Before each fight", goal = "A fed and healed pet, the right Aspect, and one enemy that stands alone.",
                tips = { steps.hunter[69], steps.hunter[41], steps.hunter[28], steps.hunter[42], steps.hunter[70], steps.hunter[43], steps.hunter[66] } },
            { slug = "one", label = "One enemy, from 10", goal = "Your pet goes first and takes the hits. You stay back and shoot.",
                tips = { steps.hunter[44], steps.hunter[45], steps.hunter[64], steps.hunter[71], steps.hunter[9], steps.hunter[47], steps.hunter[32] } },
            { slug = "many", label = "Two or more", goal = "Your pet holds one. Freeze the second, and kill them one at a time.",
                tips = { steps.hunter[48], steps.hunter[49], steps.hunter[50], steps.hunter[51], steps.hunter[52], steps.hunter[53] } },
            { slug = "hard", label = "A hard one", goal = "Start with full health and mana, and use everything with a long wait.",
                tips = { steps.hunter[72], steps.hunter[56], steps.hunter[14], steps.hunter[15], steps.hunter[16] } },
            { slug = "trouble", label = "An enemy is on you", goal = "Give it back to your pet, or slow it down and step away.",
                tips = { steps.hunter[73], steps.hunter[58], steps.hunter[59], steps.hunter[60], steps.hunter[61] } },
        } },
        { slug = "mm-group-solo", label = "Solo: leveling", keyRoles = { "solo" }, builds = { "marksmanship-group" }, whens = {
            { slug = "early", label = "Until 10: no pet yet", goal = "Shoot while the enemy walks to you, and finish it up close.",
                tips = { steps.hunter[33], steps.hunter[34], steps.hunter[35], steps.hunter[36], steps.hunter[37], steps.hunter[38], steps.hunter[39] } },
            { slug = "pull", label = "Before each fight", goal = "A fed and healed pet, the right Aspect, and one enemy that stands alone.",
                tips = { steps.hunter[69], steps.hunter[41], steps.hunter[28], steps.hunter[42], steps.hunter[70], steps.hunter[43], steps.hunter[66] } },
            { slug = "one", label = "One enemy, from 10", goal = "Your pet goes first and takes the hits. You stay back and shoot.",
                tips = { steps.hunter[44], steps.hunter[45], steps.hunter[64], steps.hunter[71], steps.hunter[9], steps.hunter[47], steps.hunter[32] } },
            { slug = "many", label = "Two or more", goal = "Your pet holds one. Freeze the second, and kill them one at a time.",
                tips = { steps.hunter[48], steps.hunter[49], steps.hunter[50], steps.hunter[51], steps.hunter[52], steps.hunter[53] } },
            { slug = "hard", label = "A hard one", goal = "Start with full health and mana, and use everything with a long wait.",
                tips = { steps.hunter[72], steps.hunter[74], steps.hunter[56], steps.hunter[14], steps.hunter[15], steps.hunter[16] } },
            { slug = "trouble", label = "An enemy is on you", goal = "Give it back to your pet, or slow it down and step away.",
                tips = { steps.hunter[58], steps.hunter[59], steps.hunter[60], steps.hunter[61] } },
        } },
        { slug = "sv-dps", label = "Damage: dungeons", keyRoles = { "solo" }, builds = { "survival" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you, and not your pet.",
                tips = { steps.hunter[62], steps.hunter[2], steps.hunter[3], steps.hunter[75], steps.hunter[4], steps.hunter[5] } },
            { slug = "one", label = "One enemy", goal = "Until 30, stay back and shoot. From 30, shoot first, then run in and fight in melee.",
                tips = { steps.hunter[76], steps.hunter[77], steps.hunter[78], steps.hunter[79], steps.hunter[10] } },
            { slug = "boss", label = "A boss", goal = "A long fight: now use everything with a long wait.",
                tips = { steps.hunter[80], steps.hunter[81], steps.hunter[82], steps.hunter[14], steps.hunter[15], steps.hunter[16] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group. Stay on Skull, and hit the rest only when the tank has them all.",
                tips = { steps.hunter[83], steps.hunter[18], steps.hunter[19], steps.hunter[20], steps.hunter[21] } },
            { slug = "trouble", label = "An enemy is on you", goal = "It's the tank's to fix. Help the tank get it back.",
                tips = { steps.hunter[22], steps.hunter[23], steps.hunter[24], steps.hunter[84] } },
            { slug = "rest", label = "Between fights", goal = "Get your pet, your mana and your arrows ready before the tank goes on.",
                tips = { steps.hunter[27], steps.hunter[28], steps.hunter[29], steps.hunter[30], steps.hunter[66], steps.hunter[32] } },
        } },
        { slug = "sv-group-dps", label = "Damage: dungeons", keyRoles = { "solo" }, builds = { "survival-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you, and not your pet.",
                tips = { steps.hunter[62], steps.hunter[2], steps.hunter[3], steps.hunter[75], steps.hunter[4], steps.hunter[5] } },
            { slug = "one", label = "One enemy", goal = "Until 30, stay back and shoot. From 30, shoot first, then run in and fight in melee.",
                tips = { steps.hunter[76], steps.hunter[77], steps.hunter[78], steps.hunter[79], steps.hunter[85], steps.hunter[10] } },
            { slug = "boss", label = "A boss", goal = "A long fight: now use everything with a long wait.",
                tips = { steps.hunter[80], steps.hunter[81], steps.hunter[14], steps.hunter[15], steps.hunter[16] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group. Stay on Skull, and hit the rest only when the tank has them all.",
                tips = { steps.hunter[83], steps.hunter[18], steps.hunter[19], steps.hunter[20], steps.hunter[21] } },
            { slug = "trouble", label = "An enemy is on you", goal = "It's the tank's to fix. Help the tank get it back.",
                tips = { steps.hunter[22], steps.hunter[23], steps.hunter[24] } },
            { slug = "rest", label = "Between fights", goal = "Get your pet, your mana and your arrows ready before the tank goes on.",
                tips = { steps.hunter[27], steps.hunter[28], steps.hunter[29], steps.hunter[30], steps.hunter[66], steps.hunter[32] } },
        } },
        { slug = "sv-solo", label = "Solo: leveling", keyRoles = { "solo" }, builds = { "survival" }, whens = {
            { slug = "early", label = "Until 10: no pet yet", goal = "Shoot while the enemy walks to you, and finish it up close.",
                tips = { steps.hunter[33], steps.hunter[86], steps.hunter[35], steps.hunter[36], steps.hunter[37], steps.hunter[87], steps.hunter[39] } },
            { slug = "pull", label = "Before each fight", goal = "A fed and healed pet, the right Aspect, and one enemy that stands alone.",
                tips = { steps.hunter[69], steps.hunter[41], steps.hunter[28], steps.hunter[42], steps.hunter[75], steps.hunter[43], steps.hunter[66] } },
            { slug = "one", label = "One enemy, from 10", goal = "Your pet goes first. Until 30, stay back and shoot. From 30, run in and fight beside it.",
                tips = { steps.hunter[88], steps.hunter[89], steps.hunter[77], steps.hunter[78], steps.hunter[90], steps.hunter[47], steps.hunter[32] } },
            { slug = "many", label = "Two or more", goal = "Your pet holds one. Freeze the second, and kill them one at a time.",
                tips = { steps.hunter[48], steps.hunter[49], steps.hunter[50], steps.hunter[51], steps.hunter[52], steps.hunter[53] } },
            { slug = "hard", label = "A hard one", goal = "Start with full health and mana, and use everything with a long wait.",
                tips = { steps.hunter[91], steps.hunter[92], steps.hunter[56], steps.hunter[14], steps.hunter[15], steps.hunter[16] } },
            { slug = "trouble", label = "When it goes wrong", goal = "Close is fine for you, but leave before your health is gone.",
                tips = { steps.hunter[93], steps.hunter[94], steps.hunter[61], steps.hunter[95] } },
        } },
        { slug = "sv-group-solo", label = "Solo: leveling", keyRoles = { "solo" }, builds = { "survival-group" }, whens = {
            { slug = "early", label = "Until 10: no pet yet", goal = "Shoot while the enemy walks to you, and finish it up close.",
                tips = { steps.hunter[33], steps.hunter[86], steps.hunter[35], steps.hunter[36], steps.hunter[37], steps.hunter[87], steps.hunter[39] } },
            { slug = "pull", label = "Before each fight", goal = "A fed and healed pet, the right Aspect, and one enemy that stands alone.",
                tips = { steps.hunter[69], steps.hunter[41], steps.hunter[28], steps.hunter[42], steps.hunter[75], steps.hunter[43], steps.hunter[66] } },
            { slug = "one", label = "One enemy, from 10", goal = "Your pet goes first. Until 30, stay back and shoot. From 30, run in and fight beside it.",
                tips = { steps.hunter[88], steps.hunter[89], steps.hunter[77], steps.hunter[78], steps.hunter[90], steps.hunter[47], steps.hunter[32] } },
            { slug = "many", label = "Two or more", goal = "Your pet holds one. Freeze the second, and kill them one at a time.",
                tips = { steps.hunter[48], steps.hunter[49], steps.hunter[50], steps.hunter[51], steps.hunter[52], steps.hunter[53] } },
            { slug = "hard", label = "A hard one", goal = "Start with full health and mana, and use everything with a long wait.",
                tips = { steps.hunter[91], steps.hunter[56], steps.hunter[14], steps.hunter[15], steps.hunter[16] } },
            { slug = "trouble", label = "When it goes wrong", goal = "Close is fine for you, but leave before your health is gone.",
                tips = { steps.hunter[94], steps.hunter[61], steps.hunter[95] } },
        } },
    },
    mage = {
        { slug = "frost-dps", label = "Damage: dungeons", keyRoles = { "dps" }, builds = { "frost" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you.",
                tips = { steps.mage[1], steps.mage[2], steps.mage[3], steps.mage[4], steps.mage[5] } },
            { slug = "one", label = "One enemy or a boss", goal = "Frostbolt all the time, and your big hits when Fingers of Frost lights up.",
                tips = { steps.mage[6], steps.mage[7], steps.mage[8], steps.mage[9], steps.mage[10], steps.mage[11], steps.mage[12], steps.mage[13], steps.mage[14] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group. Area spells cost a lot, so use them on 3 or more. On 1 or 2, stay on Skull.",
                tips = { steps.mage[15], steps.mage[16], steps.mage[17], steps.mage[18] } },
            { slug = "group", label = "Helping the group", goal = "Take one enemy out of the fight, and stop the spells that hurt.",
                tips = { steps.mage[19], steps.mage[20], steps.mage[21], steps.mage[22] } },
            { slug = "trouble", label = "When it goes wrong", goal = "You can't take many hits. Bring the enemy to the tank, or freeze it.",
                tips = { steps.mage[23], steps.mage[24], steps.mage[25], steps.mage[26], steps.mage[27] } },
            { slug = "mana", label = "Saving mana", goal = "Spend your mana on bosses and big packs, not on small pulls.",
                tips = { steps.mage[28], steps.mage[29], steps.mage[30], steps.mage[31], steps.mage[32], steps.mage[33] } },
        } },
        { slug = "frost-group-dps", label = "Damage: dungeons", keyRoles = { "dps" }, builds = { "frost-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you.",
                tips = { steps.mage[1], steps.mage[2], steps.mage[3], steps.mage[4], steps.mage[5] } },
            { slug = "one", label = "One enemy or a boss", goal = "Frostbolt all the time, and your big hits when Fingers of Frost lights up.",
                tips = { steps.mage[6], steps.mage[34], steps.mage[35], steps.mage[9], steps.mage[10], steps.mage[36], steps.mage[12], steps.mage[13], steps.mage[14] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group. Area spells cost a lot, so use them on 3 or more. On 1 or 2, stay on Skull.",
                tips = { steps.mage[37], steps.mage[38], steps.mage[16], steps.mage[17], steps.mage[18] } },
            { slug = "group", label = "Helping the group", goal = "Take one enemy out of the fight, and stop the spells that hurt.",
                tips = { steps.mage[19], steps.mage[20], steps.mage[21], steps.mage[22] } },
            { slug = "trouble", label = "When it goes wrong", goal = "You can't take many hits. Bring the enemy to the tank, or freeze it.",
                tips = { steps.mage[23], steps.mage[24], steps.mage[25], steps.mage[39], steps.mage[27] } },
            { slug = "mana", label = "Saving mana", goal = "Spend your mana on bosses and big packs, not on small pulls.",
                tips = { steps.mage[28], steps.mage[29], steps.mage[30], steps.mage[31], steps.mage[32], steps.mage[33] } },
        } },
        { slug = "frost-aoe-dps", label = "Damage: dungeons", keyRoles = { "dps" }, builds = { "frost-aoe" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you.",
                tips = { steps.mage[1], steps.mage[2], steps.mage[40], steps.mage[4], steps.mage[5] } },
            { slug = "one", label = "One enemy or a boss", goal = "Frostbolt all the time, and your big hits when Fingers of Frost lights up.",
                tips = { steps.mage[6], steps.mage[41], steps.mage[42], steps.mage[9], steps.mage[10], steps.mage[36], steps.mage[12], steps.mage[13], steps.mage[14] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group. Area spells cost a lot, so use them on 3 or more. On 1 or 2, stay on Skull.",
                tips = { steps.mage[37], steps.mage[38], steps.mage[16], steps.mage[17], steps.mage[18] } },
            { slug = "group", label = "Helping the group", goal = "Take one enemy out of the fight, and stop the spells that hurt.",
                tips = { steps.mage[19], steps.mage[20], steps.mage[21], steps.mage[22] } },
            { slug = "trouble", label = "When it goes wrong", goal = "You can't take many hits. Bring the enemy to the tank, or freeze it.",
                tips = { steps.mage[23], steps.mage[24], steps.mage[25], steps.mage[43], steps.mage[27] } },
            { slug = "mana", label = "Saving mana", goal = "Spend your mana on bosses and big packs, not on small pulls.",
                tips = { steps.mage[28], steps.mage[29], steps.mage[30], steps.mage[31], steps.mage[32], steps.mage[33] } },
        } },
        { slug = "frost-solo", label = "Solo: leveling", keyRoles = { "dps" }, builds = { "frost" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "One enemy at a time, from as far away as you can.",
                tips = { steps.mage[44], steps.mage[45], steps.mage[46], steps.mage[47] } },
            { slug = "one", label = "One enemy", goal = "Slow it, freeze it, and hit it hard before it reaches you.",
                tips = { steps.mage[48], steps.mage[49], steps.mage[50], steps.mage[51], steps.mage[52], steps.mage[53] } },
            { slug = "many", label = "Two or more, or a caster", goal = "Freeze them, make one a sheep, and kill the other.",
                tips = { steps.mage[54], steps.mage[55], steps.mage[56], steps.mage[57], steps.mage[58], steps.mage[59], steps.mage[60], steps.mage[61], steps.mage[62] } },
            { slug = "rest", label = "Between fights", goal = "A full mana bar is your best protection.",
                tips = { steps.mage[63], steps.mage[64], steps.mage[32], steps.mage[65], steps.mage[66], steps.mage[67] } },
            { slug = "trouble", label = "Getting away", goal = "Leave while you still have mana for Frost Nova and Blink.",
                tips = { steps.mage[68], steps.mage[69], steps.mage[70], steps.mage[71], steps.mage[72], steps.mage[73], steps.mage[74] } },
        } },
        { slug = "frost-group-solo", label = "Solo: leveling", keyRoles = { "dps" }, builds = { "frost-group" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "One enemy at a time, from as far away as you can.",
                tips = { steps.mage[44], steps.mage[45], steps.mage[75], steps.mage[47] } },
            { slug = "one", label = "One enemy", goal = "Slow it, freeze it, and hit it hard before it reaches you.",
                tips = { steps.mage[76], steps.mage[77], steps.mage[50], steps.mage[78], steps.mage[52], steps.mage[53] } },
            { slug = "many", label = "Two or more, or a caster", goal = "Freeze them, make one a sheep, and kill the other.",
                tips = { steps.mage[54], steps.mage[55], steps.mage[56], steps.mage[57], steps.mage[58], steps.mage[79], steps.mage[60], steps.mage[61], steps.mage[62] } },
            { slug = "rest", label = "Between fights", goal = "A full mana bar is your best protection.",
                tips = { steps.mage[63], steps.mage[64], steps.mage[32], steps.mage[65], steps.mage[66], steps.mage[67] } },
            { slug = "trouble", label = "Getting away", goal = "Leave while you still have mana for Frost Nova and Blink.",
                tips = { steps.mage[68], steps.mage[69], steps.mage[80], steps.mage[81], steps.mage[72], steps.mage[73], steps.mage[74] } },
        } },
        { slug = "frost-aoe-solo", label = "Solo: leveling", keyRoles = { "dps" }, builds = { "frost-aoe" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "One enemy at a time, from as far away as you can.",
                tips = { steps.mage[44], steps.mage[45], steps.mage[82], steps.mage[47] } },
            { slug = "one", label = "One enemy", goal = "Slow it, freeze it, and hit it hard before it reaches you.",
                tips = { steps.mage[76], steps.mage[83], steps.mage[50], steps.mage[84], steps.mage[52], steps.mage[53] } },
            { slug = "many", label = "Two or more, or a caster", goal = "Freeze them, make one a sheep, and kill the other.",
                tips = { steps.mage[54], steps.mage[55], steps.mage[56], steps.mage[57], steps.mage[58], steps.mage[85], steps.mage[60], steps.mage[61], steps.mage[62] } },
            { slug = "rest", label = "Between fights", goal = "A full mana bar is your best protection.",
                tips = { steps.mage[63], steps.mage[64], steps.mage[32], steps.mage[65], steps.mage[66], steps.mage[67] } },
            { slug = "trouble", label = "Getting away", goal = "Leave while you still have mana for Frost Nova and Blink.",
                tips = { steps.mage[68], steps.mage[69], steps.mage[86], steps.mage[81], steps.mage[72], steps.mage[73], steps.mage[74] } },
        } },
        { slug = "frost-farm", label = "AoE farming", keyRoles = { "dps" }, builds = { "frost-aoe" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "Many enemies at once, but never within their reach.",
                tips = { steps.mage[87], steps.mage[88], steps.mage[89], steps.mage[90], steps.mage[91] } },
            { slug = "pack", label = "The pack is coming", goal = "Slow them, freeze them, walk away, and start again.",
                tips = { steps.mage[92], steps.mage[93], steps.mage[94], steps.mage[95], steps.mage[96], steps.mage[97], steps.mage[98] } },
            { slug = "finish", label = "Nearly dead", goal = "Quick hits now: they won't live through another Blizzard.",
                tips = { steps.mage[99], steps.mage[100], steps.mage[101] } },
            { slug = "rest", label = "Between fights", goal = "A full mana bar is your best protection.",
                tips = { steps.mage[63], steps.mage[64], steps.mage[32], steps.mage[65], steps.mage[67] } },
            { slug = "trouble", label = "Getting away", goal = "Leave while you still have mana for Frost Nova and Blink.",
                tips = { steps.mage[68], steps.mage[69], steps.mage[102], steps.mage[81], steps.mage[72], steps.mage[73], steps.mage[74] } },
        } },
        { slug = "arcane-dps", label = "Damage: dungeons", keyRoles = { "dps" }, builds = { "arcane" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you.",
                tips = { steps.mage[1], steps.mage[2], steps.mage[4], steps.mage[5] } },
            { slug = "one", label = "One enemy or a boss", goal = "Go down this list, and press the first one that fits right now.",
                tips = { steps.mage[103], steps.mage[104], steps.mage[105], steps.mage[106], steps.mage[107], steps.mage[108], steps.mage[109] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group. Area spells cost a lot, so use them on 3 or more. On 1 or 2, stay on Skull.",
                tips = { steps.mage[110], steps.mage[111], steps.mage[112], steps.mage[113] } },
            { slug = "group", label = "Helping the group", goal = "Take one enemy out of the fight, and stop the spells that hurt.",
                tips = { steps.mage[19], steps.mage[20], steps.mage[21], steps.mage[22] } },
            { slug = "trouble", label = "When it goes wrong", goal = "You can't take many hits. Bring the enemy to the tank, or freeze it.",
                tips = { steps.mage[23], steps.mage[24], steps.mage[25], steps.mage[27] } },
            { slug = "mana", label = "Saving mana", goal = "Spend your mana on bosses and big packs, not on small pulls.",
                tips = { steps.mage[28], steps.mage[29], steps.mage[30], steps.mage[31], steps.mage[32], steps.mage[33] } },
        } },
        { slug = "arcane-group-dps", label = "Damage: dungeons", keyRoles = { "dps" }, builds = { "arcane-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you.",
                tips = { steps.mage[1], steps.mage[2], steps.mage[4], steps.mage[5] } },
            { slug = "one", label = "One enemy or a boss", goal = "Go down this list, and press the first one that fits right now.",
                tips = { steps.mage[114], steps.mage[115], steps.mage[116], steps.mage[117], steps.mage[118], steps.mage[119], steps.mage[120] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group. Area spells cost a lot, so use them on 3 or more. On 1 or 2, stay on Skull.",
                tips = { steps.mage[37], steps.mage[110], steps.mage[111], steps.mage[112], steps.mage[113] } },
            { slug = "group", label = "Helping the group", goal = "Take one enemy out of the fight, and stop the spells that hurt.",
                tips = { steps.mage[19], steps.mage[20], steps.mage[21], steps.mage[22] } },
            { slug = "trouble", label = "When it goes wrong", goal = "You can't take many hits. Bring the enemy to the tank, or freeze it.",
                tips = { steps.mage[23], steps.mage[24], steps.mage[25], steps.mage[27] } },
            { slug = "mana", label = "Saving mana", goal = "Spend your mana on bosses and big packs, not on small pulls.",
                tips = { steps.mage[28], steps.mage[29], steps.mage[30], steps.mage[31], steps.mage[32], steps.mage[33] } },
        } },
        { slug = "arcane-solo", label = "Solo: leveling", keyRoles = { "dps" }, builds = { "arcane" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "One enemy at a time, from as far away as you can.",
                tips = { steps.mage[44], steps.mage[45], steps.mage[47] } },
            { slug = "one", label = "One enemy", goal = "Slow it first, then Arcane Missiles whenever they're free.",
                tips = { steps.mage[121], steps.mage[122], steps.mage[123], steps.mage[124], steps.mage[125], steps.mage[126], steps.mage[53] } },
            { slug = "many", label = "Two or more, or a caster", goal = "Freeze them, make one a sheep, and kill the other.",
                tips = { steps.mage[54], steps.mage[55], steps.mage[56], steps.mage[58], steps.mage[59], steps.mage[60], steps.mage[61], steps.mage[62] } },
            { slug = "rest", label = "Between fights", goal = "A full mana bar is your best protection.",
                tips = { steps.mage[63], steps.mage[64], steps.mage[32], steps.mage[65], steps.mage[66], steps.mage[67] } },
            { slug = "trouble", label = "Getting away", goal = "Leave while you still have mana for Frost Nova and Blink.",
                tips = { steps.mage[68], steps.mage[69], steps.mage[72], steps.mage[73], steps.mage[74] } },
        } },
        { slug = "arcane-group-solo", label = "Solo: leveling", keyRoles = { "dps" }, builds = { "arcane-group" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "One enemy at a time, from as far away as you can.",
                tips = { steps.mage[44], steps.mage[45], steps.mage[47] } },
            { slug = "one", label = "One enemy", goal = "Arcane Blast once or twice, then Arcane Missiles when they're free.",
                tips = { steps.mage[127], steps.mage[128], steps.mage[129], steps.mage[130], steps.mage[126], steps.mage[131] } },
            { slug = "many", label = "Two or more, or a caster", goal = "Freeze them, make one a sheep, and kill the other.",
                tips = { steps.mage[54], steps.mage[55], steps.mage[56], steps.mage[58], steps.mage[59], steps.mage[60], steps.mage[61], steps.mage[62] } },
            { slug = "rest", label = "Between fights", goal = "A full mana bar is your best protection.",
                tips = { steps.mage[63], steps.mage[64], steps.mage[32], steps.mage[65], steps.mage[66], steps.mage[67] } },
            { slug = "trouble", label = "Getting away", goal = "Leave while you still have mana for Frost Nova and Blink.",
                tips = { steps.mage[68], steps.mage[69], steps.mage[72], steps.mage[73], steps.mage[74] } },
        } },
        { slug = "fire-dps", label = "Damage: dungeons", keyRoles = { "dps" }, builds = { "fire" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you.",
                tips = { steps.mage[1], steps.mage[2], steps.mage[4], steps.mage[132], steps.mage[5] } },
            { slug = "one", label = "One enemy or a boss", goal = "Fireball, with Fire Blast between, until Pyroblast is fast.",
                tips = { steps.mage[133], steps.mage[134], steps.mage[135], steps.mage[136], steps.mage[137], steps.mage[138], steps.mage[139], steps.mage[140] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group. Area spells cost a lot, so use them on 3 or more. On 1 or 2, stay on Skull.",
                tips = { steps.mage[110] } },
            { slug = "group", label = "Helping the group", goal = "Take one enemy out of the fight, and stop the spells that hurt.",
                tips = { steps.mage[19], steps.mage[20], steps.mage[21], steps.mage[22] } },
            { slug = "trouble", label = "When it goes wrong", goal = "You can't take many hits. Bring the enemy to the tank, or freeze it.",
                tips = { steps.mage[23], steps.mage[24], steps.mage[25], steps.mage[27] } },
            { slug = "mana", label = "Saving mana", goal = "Spend your mana on bosses and big packs, not on small pulls.",
                tips = { steps.mage[28], steps.mage[29], steps.mage[30], steps.mage[31], steps.mage[32], steps.mage[33] } },
        } },
        { slug = "fire-group-dps", label = "Damage: dungeons", keyRoles = { "dps" }, builds = { "fire-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you.",
                tips = { steps.mage[1], steps.mage[2], steps.mage[4], steps.mage[132], steps.mage[5] } },
            { slug = "one", label = "One enemy or a boss", goal = "Go down this list, and press the first one that fits right now.",
                tips = { steps.mage[141], steps.mage[142], steps.mage[143], steps.mage[144], steps.mage[136], steps.mage[145], steps.mage[138], steps.mage[139], steps.mage[140] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group. Area spells cost a lot, so use them on 3 or more. On 1 or 2, stay on Skull.",
                tips = { steps.mage[37], steps.mage[110] } },
            { slug = "group", label = "Helping the group", goal = "Take one enemy out of the fight, and stop the spells that hurt.",
                tips = { steps.mage[19], steps.mage[20], steps.mage[21], steps.mage[22] } },
            { slug = "trouble", label = "When it goes wrong", goal = "You can't take many hits. Bring the enemy to the tank, or freeze it.",
                tips = { steps.mage[23], steps.mage[24], steps.mage[25], steps.mage[27] } },
            { slug = "mana", label = "Saving mana", goal = "Spend your mana on bosses and big packs, not on small pulls.",
                tips = { steps.mage[28], steps.mage[29], steps.mage[30], steps.mage[31], steps.mage[32], steps.mage[33] } },
        } },
        { slug = "fire-solo", label = "Solo: leveling", keyRoles = { "dps" }, builds = { "fire" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "One enemy at a time, from as far away as you can.",
                tips = { steps.mage[44], steps.mage[45], steps.mage[47] } },
            { slug = "one", label = "One enemy", goal = "Fire reaches far: have it nearly dead before it gets to you.",
                tips = { steps.mage[146], steps.mage[147], steps.mage[148], steps.mage[149], steps.mage[150], steps.mage[53] } },
            { slug = "many", label = "Two or more, or a caster", goal = "Freeze them, make one a sheep, and kill the other.",
                tips = { steps.mage[54], steps.mage[55], steps.mage[56], steps.mage[57], steps.mage[58], steps.mage[59], steps.mage[60], steps.mage[61], steps.mage[62] } },
            { slug = "rest", label = "Between fights", goal = "A full mana bar is your best protection.",
                tips = { steps.mage[63], steps.mage[64], steps.mage[32], steps.mage[65], steps.mage[66], steps.mage[67] } },
            { slug = "trouble", label = "Getting away", goal = "Leave while you still have mana for Frost Nova and Blink.",
                tips = { steps.mage[68], steps.mage[69], steps.mage[72], steps.mage[73], steps.mage[74] } },
        } },
        { slug = "fire-group-solo", label = "Solo: leveling", keyRoles = { "dps" }, builds = { "fire-group" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "One enemy at a time, from as far away as you can.",
                tips = { steps.mage[44], steps.mage[45], steps.mage[47] } },
            { slug = "one", label = "One enemy", goal = "Fire reaches far: have it nearly dead before it gets to you.",
                tips = { steps.mage[151], steps.mage[147], steps.mage[152], steps.mage[149], steps.mage[153] } },
            { slug = "many", label = "Two or more, or a caster", goal = "Freeze them, make one a sheep, and kill the other.",
                tips = { steps.mage[54], steps.mage[55], steps.mage[56], steps.mage[57], steps.mage[58], steps.mage[59], steps.mage[60], steps.mage[61], steps.mage[62] } },
            { slug = "rest", label = "Between fights", goal = "A full mana bar is your best protection.",
                tips = { steps.mage[63], steps.mage[64], steps.mage[32], steps.mage[65], steps.mage[66], steps.mage[67] } },
            { slug = "trouble", label = "Getting away", goal = "Leave while you still have mana for Frost Nova and Blink.",
                tips = { steps.mage[68], steps.mage[69], steps.mage[72], steps.mage[73], steps.mage[74] } },
        } },
    },
    paladin = {
        { slug = "ret-dps", label = "Damage: dungeons", keyRoles = { "solo" }, builds = { "retribution" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "Bless the group, then let the tank go first.",
                tips = { steps.paladin[1], steps.paladin[2], steps.paladin[3], steps.paladin[4], steps.paladin[5] } },
            { slug = "one", label = "One enemy or a boss", goal = "Keep a seal up, and press your main button every time it's ready.",
                tips = { steps.paladin[6], steps.paladin[7], steps.paladin[8], steps.paladin[9], steps.paladin[10], steps.paladin[11] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group of enemies. You have one area spell, and it's expensive.",
                tips = { steps.paladin[12], steps.paladin[13], steps.paladin[14], steps.paladin[15] } },
            { slug = "group", label = "Helping the group", goal = "You can heal, stun and protect. That's half of what you bring.",
                tips = { steps.paladin[16], steps.paladin[17], steps.paladin[18], steps.paladin[19] } },
            { slug = "trouble", label = "When it goes wrong", goal = "An enemy on you is the tank's to fix: help, don't run around.",
                tips = { steps.paladin[20], steps.paladin[21], steps.paladin[22], steps.paladin[23] } },
            { slug = "rest", label = "Between pulls", goal = "Heal with your mana, then drink it back.",
                tips = { steps.paladin[24], steps.paladin[25], steps.paladin[26] } },
        } },
        { slug = "ret-solo", label = "Solo: leveling", keyRoles = { "solo" }, builds = { "retribution" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "You can't fight from far away, so be ready before you walk up.",
                tips = { steps.paladin[27], steps.paladin[28], steps.paladin[29] } },
            { slug = "one", label = "One enemy", goal = "Seal up, main button when it's ready, and let your weapon do the rest.",
                tips = { steps.paladin[30], steps.paladin[31], steps.paladin[32], steps.paladin[8], steps.paladin[33], steps.paladin[34], steps.paladin[35] } },
            { slug = "many", label = "Two or more", goal = "Kill one at a time, and keep mana for a heal.",
                tips = { steps.paladin[36], steps.paladin[37], steps.paladin[38], steps.paladin[39], steps.paladin[40] } },
            { slug = "hard", label = "A hard one, or a caster", goal = "Start full, and use your long waits: that's what they're for.",
                tips = { steps.paladin[41], steps.paladin[42], steps.paladin[43], steps.paladin[44], steps.paladin[45] } },
            { slug = "rest", label = "Between fights", goal = "Heal with your mana, then drink. You hardly need food.",
                tips = { steps.paladin[46], steps.paladin[47], steps.paladin[48], steps.paladin[26], steps.paladin[49], steps.paladin[50] } },
            { slug = "trouble", label = "Getting away", goal = "You have more ways to live than most. Use one before you're nearly dead.",
                tips = { steps.paladin[51], steps.paladin[52], steps.paladin[53], steps.paladin[54] } },
        } },
        { slug = "tank", label = "Tank: dungeons", keyRoles = { "solo" }, builds = { "protection", "protection-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "Turn everything on first, then bring the enemies to you.",
                tips = { steps.paladin[55], steps.paladin[1], steps.paladin[56], steps.paladin[57], steps.paladin[58], steps.paladin[59], steps.paladin[60] } },
            { slug = "pack", label = "Holding a pack", goal = "A pack is a group of enemies. Get them close together, and hit every one of them early.",
                tips = { steps.paladin[61], steps.paladin[62], steps.paladin[63], steps.paladin[64], steps.paladin[65], steps.paladin[66], steps.paladin[67] } },
            { slug = "boss", label = "Boss", goal = "Keep your seal up, hit whenever you can, and don't run out of mana.",
                tips = { steps.paladin[68], steps.paladin[69], steps.paladin[70], steps.paladin[71], steps.paladin[72] } },
            { slug = "trouble", label = "When it goes wrong", goal = "Get the loose enemy back first, then look after yourself.",
                tips = { steps.paladin[73], steps.paladin[74], steps.paladin[75], steps.paladin[76], steps.paladin[77], steps.paladin[78], steps.paladin[79] } },
            { slug = "rest", label = "Between pulls", goal = "You need mana to hold enemies, so don't start without it.",
                tips = { steps.paladin[80], steps.paladin[81], steps.paladin[82], steps.paladin[26] } },
        } },
        { slug = "prot-solo", label = "Solo: leveling", keyRoles = { "solo" }, builds = { "protection", "protection-group" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "You can't fight from far away, so be ready before you walk up.",
                tips = { steps.paladin[27], steps.paladin[28], steps.paladin[83], steps.paladin[84] } },
            { slug = "one", label = "One enemy", goal = "Slow and safe. One enemy takes a while, so save your mana.",
                tips = { steps.paladin[85], steps.paladin[86], steps.paladin[33], steps.paladin[87], steps.paladin[88] } },
            { slug = "many", label = "Two or more", goal = "This is what you're good at. More hits on you mean more blocks, and blocks help you.",
                tips = { steps.paladin[89], steps.paladin[90], steps.paladin[91], steps.paladin[92], steps.paladin[93] } },
            { slug = "hard", label = "A hard one, or a caster", goal = "Start full, and use your long waits: that's what they're for.",
                tips = { steps.paladin[41], steps.paladin[42], steps.paladin[94], steps.paladin[44], steps.paladin[45] } },
            { slug = "rest", label = "Between fights", goal = "Heal with your mana, then drink. You hardly need food.",
                tips = { steps.paladin[46], steps.paladin[47], steps.paladin[48], steps.paladin[26], steps.paladin[50] } },
            { slug = "trouble", label = "Getting away", goal = "You have more ways to live than most. Use one before you're nearly dead.",
                tips = { steps.paladin[51], steps.paladin[95], steps.paladin[53], steps.paladin[54] } },
        } },
        { slug = "farm", label = "AoE farming", keyRoles = { "solo" }, builds = { "protection-aoe" }, whens = {
            { slug = "pull", label = "Pick the right ones", goal = "Ones that fight up close, and no higher level than you. Two at a time from 20.",
                tips = { steps.paladin[96], steps.paladin[97], steps.paladin[98], steps.paladin[99], steps.paladin[100], steps.paladin[101] } },
            { slug = "gather", label = "Bring them together", goal = "Get them in front of you, then stand still.",
                tips = { steps.paladin[102], steps.paladin[103], steps.paladin[104] } },
            { slug = "fight", label = "They're all on you", goal = "Press Consecration once, then hit until it's over.",
                tips = { steps.paladin[105], steps.paladin[106], steps.paladin[107], steps.paladin[108], steps.paladin[109] } },
            { slug = "trouble", label = "Too many", goal = "Use one big button early, and heal behind it.",
                tips = { steps.paladin[110], steps.paladin[111], steps.paladin[112], steps.paladin[113] } },
            { slug = "rest", label = "Before the next ones", goal = "Time you sit and drink counts too. Smaller and faster often wins.",
                tips = { steps.paladin[114], steps.paladin[115], steps.paladin[116], steps.paladin[117] } },
        } },
        { slug = "aoe-tank", label = "Tank: dungeons", keyRoles = { "solo" }, builds = { "protection-aoe" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "Turn everything on first, then bring the enemies to you.",
                tips = { steps.paladin[55], steps.paladin[1], steps.paladin[56], steps.paladin[57], steps.paladin[58], steps.paladin[59], steps.paladin[60] } },
            { slug = "pack", label = "Holding a pack", goal = "A pack is a group of enemies. Get them close together, and hit every one of them early.",
                tips = { steps.paladin[61], steps.paladin[62], steps.paladin[63], steps.paladin[64], steps.paladin[65], steps.paladin[66], steps.paladin[67] } },
            { slug = "boss", label = "Boss", goal = "Keep your seal up, hit whenever you can, and don't run out of mana.",
                tips = { steps.paladin[68], steps.paladin[69], steps.paladin[70], steps.paladin[71], steps.paladin[72] } },
            { slug = "trouble", label = "When it goes wrong", goal = "Get the loose enemy back first, then look after yourself.",
                tips = { steps.paladin[73], steps.paladin[118], steps.paladin[75], steps.paladin[76], steps.paladin[77], steps.paladin[78], steps.paladin[79] } },
            { slug = "rest", label = "Between pulls", goal = "You need mana to hold enemies, so don't start without it.",
                tips = { steps.paladin[80], steps.paladin[81], steps.paladin[82], steps.paladin[26] } },
        } },
        { slug = "aoe-solo", label = "Solo: leveling", keyRoles = { "solo" }, builds = { "protection-aoe" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "You can't fight from far away, so be ready before you walk up.",
                tips = { steps.paladin[27], steps.paladin[28], steps.paladin[83], steps.paladin[84] } },
            { slug = "one", label = "One enemy", goal = "Slow and safe. One enemy takes a while, so save your mana.",
                tips = { steps.paladin[85], steps.paladin[86], steps.paladin[33], steps.paladin[87], steps.paladin[88] } },
            { slug = "many", label = "Two or more", goal = "This is what you're good at. More hits on you mean more blocks, and blocks help you.",
                tips = { steps.paladin[89], steps.paladin[90], steps.paladin[91], steps.paladin[92], steps.paladin[93] } },
            { slug = "hard", label = "A hard one, or a caster", goal = "Start full, and use your long waits: that's what they're for.",
                tips = { steps.paladin[41], steps.paladin[42], steps.paladin[94], steps.paladin[44], steps.paladin[45] } },
            { slug = "rest", label = "Between fights", goal = "Heal with your mana, then drink. You hardly need food.",
                tips = { steps.paladin[46], steps.paladin[47], steps.paladin[48], steps.paladin[26], steps.paladin[50] } },
            { slug = "trouble", label = "Getting away", goal = "You have more ways to live than most. Use one before you're nearly dead.",
                tips = { steps.paladin[51], steps.paladin[95], steps.paladin[53], steps.paladin[54] } },
        } },
        { slug = "holy-heal", label = "Healer: dungeons", keyRoles = { "solo" }, builds = { "holy" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "Start with full mana, and give the tank a head start.",
                tips = { steps.paladin[119], steps.paladin[120], steps.paladin[121], steps.paladin[122], steps.paladin[123] } },
            { slug = "tank", label = "The tank is taking hits", goal = "This is your main job. Small, cheap heals first, and big ones when they're needed.",
                tips = { steps.paladin[124], steps.paladin[125], steps.paladin[126], steps.paladin[127], steps.paladin[128], steps.paladin[129] } },
            { slug = "group", label = "Others are hurt too", goal = "Keep the tank alive first, then whoever is closest to dying.",
                tips = { steps.paladin[130], steps.paladin[131], steps.paladin[132], steps.paladin[133], steps.paladin[134] } },
            { slug = "calm", label = "Everyone is healthy", goal = "Save your mana now, so you have it when things get hard.",
                tips = { steps.paladin[135], steps.paladin[136], steps.paladin[137], steps.paladin[138], steps.paladin[26], steps.paladin[139] } },
            { slug = "trouble", label = "When it goes wrong", goal = "You're tough for a healer. Stay near the tank, and keep healing.",
                tips = { steps.paladin[140], steps.paladin[141], steps.paladin[142], steps.paladin[143], steps.paladin[18], steps.paladin[144] } },
        } },
        { slug = "holy-solo", label = "Solo: leveling", keyRoles = { "solo" }, builds = { "holy" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "You can't fight from far away, so be ready before you walk up.",
                tips = { steps.paladin[27], steps.paladin[28], steps.paladin[145] } },
            { slug = "one", label = "One enemy", goal = "You fight with your weapon, and heal when you need to.",
                tips = { steps.paladin[146], steps.paladin[147], steps.paladin[148], steps.paladin[149], steps.paladin[150], steps.paladin[88] } },
            { slug = "many", label = "Two or more", goal = "You kill slowly, so two is a lot. Stay healthy, and take them one by one.",
                tips = { steps.paladin[151], steps.paladin[152], steps.paladin[153], steps.paladin[154], steps.paladin[155] } },
            { slug = "hard", label = "A hard one, or a caster", goal = "Start full, and use your long waits: that's what they're for.",
                tips = { steps.paladin[41], steps.paladin[42], steps.paladin[43], steps.paladin[156], steps.paladin[45] } },
            { slug = "rest", label = "Between fights", goal = "Heal with your mana, then drink. You hardly need food.",
                tips = { steps.paladin[46], steps.paladin[47], steps.paladin[48], steps.paladin[26], steps.paladin[50] } },
            { slug = "trouble", label = "Getting away", goal = "You have more ways to live than most. Use one before you're nearly dead.",
                tips = { steps.paladin[51], steps.paladin[52], steps.paladin[157], steps.paladin[53], steps.paladin[54] } },
        } },
    },
    priest = {
        { slug = "disc-heal", label = "Healer: dungeons", keyRoles = { "heal", "solo" }, builds = { "discipline", "discipline-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "Start with full mana, and give the tank a head start.",
                tips = { steps.priest[1], steps.priest[2], steps.priest[3], steps.priest[4], steps.priest[5] } },
            { slug = "tank", label = "The tank is taking hits", goal = "This is your main job. Slow, cheap heals first, and fast ones only in danger.",
                tips = { steps.priest[6], steps.priest[7], steps.priest[8], steps.priest[9], steps.priest[10], steps.priest[11], steps.priest[12], steps.priest[13] } },
            { slug = "group", label = "Others are hurt too", goal = "Keep the tank alive first, then whoever is closest to dying.",
                tips = { steps.priest[14], steps.priest[15], steps.priest[16], steps.priest[17], steps.priest[18], steps.priest[19], steps.priest[20] } },
            { slug = "calm", label = "Everyone is healthy", goal = "Save your mana now, so you have it when things get hard.",
                tips = { steps.priest[21], steps.priest[22], steps.priest[23], steps.priest[24], steps.priest[25], steps.priest[26] } },
            { slug = "trouble", label = "When it goes wrong", goal = "Get enemies off you, and don't run away from the tank.",
                tips = { steps.priest[27], steps.priest[28], steps.priest[29], steps.priest[30], steps.priest[31], steps.priest[32], steps.priest[33] } },
        } },
        { slug = "disc-solo", label = "Solo: leveling", keyRoles = { "solo", "heal" }, builds = { "discipline", "discipline-group" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "One enemy at a time, from far away, with at least half your mana.",
                tips = { steps.priest[34], steps.priest[35], steps.priest[36] } },
            { slug = "one", label = "One enemy", goal = "A few spells to start, then let your wand finish it.",
                tips = { steps.priest[37], steps.priest[38], steps.priest[39], steps.priest[40], steps.priest[41], steps.priest[42], steps.priest[43] } },
            { slug = "many", label = "Two or more", goal = "Stay behind your shield, and kill one at a time.",
                tips = { steps.priest[44], steps.priest[45], steps.priest[46], steps.priest[47], steps.priest[48], steps.priest[49], steps.priest[50], steps.priest[51], steps.priest[52] } },
            { slug = "rest", label = "Between fights", goal = "A full mana bar is your best protection.",
                tips = { steps.priest[53], steps.priest[54], steps.priest[55], steps.priest[56], steps.priest[57] } },
            { slug = "trouble", label = "Getting away", goal = "Leave while you still have mana for two spells.",
                tips = { steps.priest[58], steps.priest[59], steps.priest[60], steps.priest[61], steps.priest[32], steps.priest[62], steps.priest[63] } },
        } },
        { slug = "holy-heal", label = "Healer: dungeons", keyRoles = { "heal", "solo" }, builds = { "holy" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "Start with full mana, and give the tank a head start.",
                tips = { steps.priest[1], steps.priest[2], steps.priest[64], steps.priest[4], steps.priest[5] } },
            { slug = "tank", label = "The tank is taking hits", goal = "This is your main job. Slow, cheap heals first, and fast ones only in danger.",
                tips = { steps.priest[6], steps.priest[65], steps.priest[8], steps.priest[9], steps.priest[10], steps.priest[11], steps.priest[12], steps.priest[13] } },
            { slug = "group", label = "Others are hurt too", goal = "Keep the tank alive first, then whoever is closest to dying.",
                tips = { steps.priest[14], steps.priest[15], steps.priest[16], steps.priest[17], steps.priest[18], steps.priest[19], steps.priest[20] } },
            { slug = "calm", label = "Everyone is healthy", goal = "Save your mana now, so you have it when things get hard.",
                tips = { steps.priest[21], steps.priest[22], steps.priest[23], steps.priest[24], steps.priest[25], steps.priest[26] } },
            { slug = "trouble", label = "When it goes wrong", goal = "Get enemies off you, and don't run away from the tank.",
                tips = { steps.priest[27], steps.priest[28], steps.priest[29], steps.priest[30], steps.priest[31], steps.priest[32], steps.priest[33] } },
        } },
        { slug = "holy-group-heal", label = "Healer: dungeons", keyRoles = { "heal", "solo" }, builds = { "holy-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "Start with full mana, and give the tank a head start.",
                tips = { steps.priest[1], steps.priest[2], steps.priest[64], steps.priest[4], steps.priest[5] } },
            { slug = "tank", label = "The tank is taking hits", goal = "This is your main job. Slow, cheap heals first, and fast ones only in danger.",
                tips = { steps.priest[6], steps.priest[66], steps.priest[8], steps.priest[9], steps.priest[10], steps.priest[11], steps.priest[12], steps.priest[13] } },
            { slug = "group", label = "Others are hurt too", goal = "Keep the tank alive first, then whoever is closest to dying.",
                tips = { steps.priest[14], steps.priest[15], steps.priest[16], steps.priest[17], steps.priest[18], steps.priest[19], steps.priest[20] } },
            { slug = "calm", label = "Everyone is healthy", goal = "Save your mana now, so you have it when things get hard.",
                tips = { steps.priest[21], steps.priest[22], steps.priest[23], steps.priest[24], steps.priest[25], steps.priest[26] } },
            { slug = "trouble", label = "When it goes wrong", goal = "Get enemies off you, and don't run away from the tank.",
                tips = { steps.priest[27], steps.priest[28], steps.priest[29], steps.priest[30], steps.priest[31], steps.priest[32], steps.priest[33] } },
        } },
        { slug = "holy-solo", label = "Solo: leveling", keyRoles = { "solo", "heal" }, builds = { "holy", "holy-group" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "One enemy at a time, from far away, with at least half your mana.",
                tips = { steps.priest[34], steps.priest[35], steps.priest[36] } },
            { slug = "one", label = "One enemy", goal = "A few spells to start, then let your wand finish it.",
                tips = { steps.priest[67], steps.priest[38], steps.priest[68], steps.priest[41], steps.priest[42], steps.priest[43] } },
            { slug = "many", label = "Two or more", goal = "Stay behind your shield, and kill one at a time.",
                tips = { steps.priest[44], steps.priest[45], steps.priest[46], steps.priest[47], steps.priest[48], steps.priest[49], steps.priest[50], steps.priest[51], steps.priest[52] } },
            { slug = "rest", label = "Between fights", goal = "A full mana bar is your best protection.",
                tips = { steps.priest[53], steps.priest[54], steps.priest[56], steps.priest[57] } },
            { slug = "trouble", label = "Getting away", goal = "Leave while you still have mana for two spells.",
                tips = { steps.priest[58], steps.priest[60], steps.priest[61], steps.priest[32], steps.priest[62], steps.priest[63] } },
        } },
        { slug = "shadow-dps", label = "Damage: dungeons", keyRoles = { "solo", "heal" }, builds = { "shadow", "shadow-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "Let the tank go first: your spells make a lot of threat.",
                tips = { steps.priest[2], steps.priest[69], steps.priest[70], steps.priest[71] } },
            { slug = "one", label = "One enemy or a boss", goal = "Keep your damage over time on it, and fill the gaps.",
                tips = { steps.priest[72], steps.priest[73], steps.priest[74], steps.priest[75], steps.priest[76], steps.priest[77], steps.priest[78] } },
            { slug = "pack", label = "A pack", goal = "You have no big area spell: put Pain on each enemy instead.",
                tips = { steps.priest[79], steps.priest[80], steps.priest[81], steps.priest[82], steps.priest[83], steps.priest[84], steps.priest[85], steps.priest[86] } },
            { slug = "trouble", label = "When it goes wrong", goal = "Stop the enemy that's on you, or help the healer.",
                tips = { steps.priest[87], steps.priest[28], steps.priest[88], steps.priest[89], steps.priest[90] } },
        } },
        { slug = "shadow-solo", label = "Solo: leveling", keyRoles = { "solo", "heal" }, builds = { "shadow", "shadow-group" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "One enemy at a time, from far away, with at least half your mana.",
                tips = { steps.priest[34], steps.priest[69], steps.priest[35], steps.priest[36] } },
            { slug = "one", label = "One enemy", goal = "Damage over time first, then your wand. From about 41, Mind Flay takes over from the wand.",
                tips = { steps.priest[91], steps.priest[92], steps.priest[93], steps.priest[94], steps.priest[68], steps.priest[95], steps.priest[41] } },
            { slug = "many", label = "Two or more", goal = "Stay behind your shield, and kill one at a time.",
                tips = { steps.priest[44], steps.priest[45], steps.priest[96], steps.priest[47], steps.priest[48], steps.priest[49], steps.priest[50], steps.priest[51], steps.priest[52] } },
            { slug = "rest", label = "Between fights", goal = "A full mana bar is your best protection.",
                tips = { steps.priest[53], steps.priest[54], steps.priest[55], steps.priest[56], steps.priest[57] } },
            { slug = "trouble", label = "Getting away", goal = "Leave while you still have mana for two spells.",
                tips = { steps.priest[58], steps.priest[60], steps.priest[32], steps.priest[62], steps.priest[63] } },
        } },
        { slug = "shadow-heal", label = "Healer: dungeons", keyRoles = { "heal", "solo" }, builds = { "shadow", "shadow-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "Start with full mana, and give the tank a head start.",
                tips = { steps.priest[97], steps.priest[1], steps.priest[2], steps.priest[64], steps.priest[4], steps.priest[5] } },
            { slug = "tank", label = "The tank is taking hits", goal = "This is your main job. Slow, cheap heals first, and fast ones only in danger.",
                tips = { steps.priest[6], steps.priest[8], steps.priest[9], steps.priest[10], steps.priest[11], steps.priest[12], steps.priest[13] } },
            { slug = "group", label = "Others are hurt too", goal = "Keep the tank alive first, then whoever is closest to dying.",
                tips = { steps.priest[14], steps.priest[15], steps.priest[16], steps.priest[17], steps.priest[19], steps.priest[98] } },
            { slug = "calm", label = "Everyone is healthy", goal = "Save your mana now, so you have it when things get hard.",
                tips = { steps.priest[21], steps.priest[22], steps.priest[23], steps.priest[25], steps.priest[26] } },
            { slug = "trouble", label = "When it goes wrong", goal = "Get enemies off you, and don't run away from the tank.",
                tips = { steps.priest[27], steps.priest[28], steps.priest[29], steps.priest[30], steps.priest[31], steps.priest[32], steps.priest[33] } },
        } },
    },
    rogue = {
        { slug = "combat-dps", label = "Damage: dungeons", keyRoles = { "fight", "stealth" }, builds = { "combat" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you.",
                tips = { steps.rogue[1], steps.rogue[2], steps.rogue[3], steps.rogue[4], steps.rogue[5] } },
            { slug = "one", label = "One enemy or a boss", goal = "Small hits build combo points. Big hits, called finishers, spend them.",
                tips = { steps.rogue[6], steps.rogue[7], steps.rogue[8], steps.rogue[9], steps.rogue[10], steps.rogue[11], steps.rogue[12] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group of enemies. Kill Skull first, and hit a second one with Blade Flurry.",
                tips = { steps.rogue[13], steps.rogue[14], steps.rogue[15], steps.rogue[16], steps.rogue[17], steps.rogue[18], steps.rogue[19], steps.rogue[20] } },
            { slug = "cast", label = "Stopping spells", goal = "This is your best help to the group: fewer spells land, so there's less to heal.",
                tips = { steps.rogue[21], steps.rogue[22], steps.rogue[23], steps.rogue[24], steps.rogue[25] } },
            { slug = "trouble", label = "An enemy is on you", goal = "Threat decides who they attack, and you make a lot of it. Let the tank take it back.",
                tips = { steps.rogue[26], steps.rogue[27], steps.rogue[28], steps.rogue[29], steps.rogue[30] } },
            { slug = "rest", label = "Between pulls", goal = "Heal yourself when you can, so the healer has mana for the tank.",
                tips = { steps.rogue[31], steps.rogue[32], steps.rogue[33], steps.rogue[34], steps.rogue[35] } },
        } },
        { slug = "combat-group-dps", label = "Damage: dungeons", keyRoles = { "fight", "stealth" }, builds = { "combat-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you.",
                tips = { steps.rogue[1], steps.rogue[36], steps.rogue[3], steps.rogue[4], steps.rogue[5] } },
            { slug = "one", label = "One enemy or a boss", goal = "Small hits build combo points. Big hits, called finishers, spend them.",
                tips = { steps.rogue[6], steps.rogue[7], steps.rogue[8], steps.rogue[9], steps.rogue[10], steps.rogue[11], steps.rogue[12] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group of enemies. Kill Skull first, and hit a second one with Blade Flurry.",
                tips = { steps.rogue[13], steps.rogue[14], steps.rogue[15], steps.rogue[16], steps.rogue[17], steps.rogue[18], steps.rogue[19], steps.rogue[20] } },
            { slug = "cast", label = "Stopping spells", goal = "This is your best help to the group: fewer spells land, so there's less to heal.",
                tips = { steps.rogue[21], steps.rogue[22], steps.rogue[23], steps.rogue[24], steps.rogue[25] } },
            { slug = "trouble", label = "An enemy is on you", goal = "Threat decides who they attack, and you make a lot of it. Let the tank take it back.",
                tips = { steps.rogue[26], steps.rogue[27], steps.rogue[28], steps.rogue[29], steps.rogue[30] } },
            { slug = "rest", label = "Between pulls", goal = "Heal yourself when you can, so the healer has mana for the tank.",
                tips = { steps.rogue[31], steps.rogue[32], steps.rogue[33], steps.rogue[34], steps.rogue[35] } },
        } },
        { slug = "combat-solo", label = "Solo: leveling", keyRoles = { "fight", "stealth" }, builds = { "combat" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "Pick one enemy, hide, and wait for full Energy. Your first hit is your best one.",
                tips = { steps.rogue[37], steps.rogue[38], steps.rogue[39], steps.rogue[40], steps.rogue[41], steps.rogue[42] } },
            { slug = "one", label = "One enemy", goal = "Small hits build combo points. Big hits, called finishers, spend them.",
                tips = { steps.rogue[8], steps.rogue[43], steps.rogue[11], steps.rogue[44], steps.rogue[45], steps.rogue[46], steps.rogue[47] } },
            { slug = "cast", label = "A caster, or one that runs", goal = "Stop the spell, and don't let it bring its friends.",
                tips = { steps.rogue[48], steps.rogue[49], steps.rogue[50], steps.rogue[51] } },
            { slug = "many", label = "Two or more", goal = "Take one out of the fight, and kill the other.",
                tips = { steps.rogue[52], steps.rogue[53], steps.rogue[54], steps.rogue[55], steps.rogue[56], steps.rogue[57], steps.rogue[58], steps.rogue[19], steps.rogue[59] } },
            { slug = "rest", label = "Between fights", goal = "You have no heal of your own, so always carry bandages and food.",
                tips = { steps.rogue[60], steps.rogue[32], steps.rogue[33], steps.rogue[61], steps.rogue[62], steps.rogue[63], steps.rogue[64] } },
            { slug = "trouble", label = "Getting away", goal = "Leave early. You have more ways out than any enemy has ways to stop you.",
                tips = { steps.rogue[65], steps.rogue[66], steps.rogue[67], steps.rogue[68], steps.rogue[69], steps.rogue[70] } },
        } },
        { slug = "combat-group-solo", label = "Solo: leveling", keyRoles = { "fight", "stealth" }, builds = { "combat-group" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "Pick one enemy, hide, and wait for full Energy. Your first hit is your best one.",
                tips = { steps.rogue[71], steps.rogue[38], steps.rogue[39], steps.rogue[40], steps.rogue[41], steps.rogue[42] } },
            { slug = "one", label = "One enemy", goal = "Small hits build combo points. Big hits, called finishers, spend them.",
                tips = { steps.rogue[8], steps.rogue[11], steps.rogue[44], steps.rogue[45], steps.rogue[46], steps.rogue[47] } },
            { slug = "cast", label = "A caster, or one that runs", goal = "Stop the spell, and don't let it bring its friends.",
                tips = { steps.rogue[48], steps.rogue[49], steps.rogue[50], steps.rogue[51] } },
            { slug = "many", label = "Two or more", goal = "Take one out of the fight, and kill the other.",
                tips = { steps.rogue[52], steps.rogue[53], steps.rogue[54], steps.rogue[55], steps.rogue[56], steps.rogue[57], steps.rogue[58], steps.rogue[19], steps.rogue[59] } },
            { slug = "rest", label = "Between fights", goal = "You have no heal of your own, so always carry bandages and food.",
                tips = { steps.rogue[60], steps.rogue[32], steps.rogue[33], steps.rogue[61], steps.rogue[62], steps.rogue[63], steps.rogue[64] } },
            { slug = "trouble", label = "Getting away", goal = "Leave early. You have more ways out than any enemy has ways to stop you.",
                tips = { steps.rogue[65], steps.rogue[66], steps.rogue[67], steps.rogue[68], steps.rogue[69], steps.rogue[70] } },
        } },
        { slug = "assassination-dps", label = "Damage: dungeons", keyRoles = { "fight", "stealth" }, builds = { "assassination", "assassination-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you.",
                tips = { steps.rogue[1], steps.rogue[36], steps.rogue[3], steps.rogue[4], steps.rogue[5] } },
            { slug = "one", label = "One enemy or a boss", goal = "Small hits build combo points. Big hits, called finishers, spend them.",
                tips = { steps.rogue[6], steps.rogue[72], steps.rogue[73], steps.rogue[74], steps.rogue[9], steps.rogue[75], steps.rogue[76] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group of enemies. You hit one at a time, so kill Skull, then the next.",
                tips = { steps.rogue[77], steps.rogue[15], steps.rogue[16], steps.rogue[78], steps.rogue[18], steps.rogue[19], steps.rogue[20] } },
            { slug = "cast", label = "Stopping spells", goal = "This is your best help to the group: fewer spells land, so there's less to heal.",
                tips = { steps.rogue[21], steps.rogue[22], steps.rogue[23], steps.rogue[24], steps.rogue[25] } },
            { slug = "trouble", label = "An enemy is on you", goal = "Threat decides who they attack, and you make a lot of it. Let the tank take it back.",
                tips = { steps.rogue[26], steps.rogue[27], steps.rogue[28], steps.rogue[29], steps.rogue[30] } },
            { slug = "rest", label = "Between pulls", goal = "Heal yourself when you can, so the healer has mana for the tank.",
                tips = { steps.rogue[31], steps.rogue[32], steps.rogue[33], steps.rogue[34], steps.rogue[35] } },
        } },
        { slug = "assassination-solo", label = "Solo: leveling", keyRoles = { "fight", "stealth" }, builds = { "assassination", "assassination-group" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "Pick one enemy, hide, and wait for full Energy. Your first hit is your best one.",
                tips = { steps.rogue[71], steps.rogue[38], steps.rogue[39], steps.rogue[40], steps.rogue[41], steps.rogue[42], steps.rogue[79] } },
            { slug = "one", label = "One enemy", goal = "Small hits build combo points. Big hits, called finishers, spend them.",
                tips = { steps.rogue[73], steps.rogue[76], steps.rogue[80], steps.rogue[45], steps.rogue[46] } },
            { slug = "cast", label = "A caster, or one that runs", goal = "Stop the spell, and don't let it bring its friends.",
                tips = { steps.rogue[48], steps.rogue[49], steps.rogue[50], steps.rogue[51] } },
            { slug = "many", label = "Two or more", goal = "Take one out of the fight, and kill the other.",
                tips = { steps.rogue[52], steps.rogue[54], steps.rogue[55], steps.rogue[56], steps.rogue[57], steps.rogue[58], steps.rogue[19], steps.rogue[59] } },
            { slug = "rest", label = "Between fights", goal = "You have no heal of your own, so always carry bandages and food.",
                tips = { steps.rogue[60], steps.rogue[32], steps.rogue[33], steps.rogue[81], steps.rogue[82], steps.rogue[63], steps.rogue[64] } },
            { slug = "trouble", label = "Getting away", goal = "Leave early. You have more ways out than any enemy has ways to stop you.",
                tips = { steps.rogue[65], steps.rogue[66], steps.rogue[67], steps.rogue[68], steps.rogue[69], steps.rogue[70] } },
        } },
        { slug = "subtlety-dps", label = "Damage: dungeons", keyRoles = { "fight", "stealth" }, builds = { "subtlety" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you.",
                tips = { steps.rogue[1], steps.rogue[83], steps.rogue[3], steps.rogue[4], steps.rogue[84], steps.rogue[5] } },
            { slug = "one", label = "One enemy or a boss", goal = "Small hits build combo points. Big hits, called finishers, spend them.",
                tips = { steps.rogue[6], steps.rogue[85], steps.rogue[86], steps.rogue[87], steps.rogue[88], steps.rogue[89], steps.rogue[90] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group of enemies. You hit one at a time, so kill Skull, then the next.",
                tips = { steps.rogue[77], steps.rogue[15], steps.rogue[91], steps.rogue[92], steps.rogue[78], steps.rogue[18], steps.rogue[19], steps.rogue[20] } },
            { slug = "cast", label = "Stopping spells", goal = "This is your best help to the group: fewer spells land, so there's less to heal.",
                tips = { steps.rogue[21], steps.rogue[22], steps.rogue[23], steps.rogue[24], steps.rogue[25] } },
            { slug = "trouble", label = "An enemy is on you", goal = "Threat decides who they attack, and you make a lot of it. Let the tank take it back.",
                tips = { steps.rogue[26], steps.rogue[27], steps.rogue[28], steps.rogue[29], steps.rogue[30], steps.rogue[93] } },
            { slug = "rest", label = "Between pulls", goal = "Heal yourself when you can, so the healer has mana for the tank.",
                tips = { steps.rogue[31], steps.rogue[32], steps.rogue[33], steps.rogue[34], steps.rogue[35] } },
        } },
        { slug = "subtlety-group-dps", label = "Damage: dungeons", keyRoles = { "fight", "stealth" }, builds = { "subtlety-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you.",
                tips = { steps.rogue[1], steps.rogue[83], steps.rogue[3], steps.rogue[4], steps.rogue[84], steps.rogue[5] } },
            { slug = "one", label = "One enemy or a boss", goal = "Small hits build combo points. Big hits, called finishers, spend them.",
                tips = { steps.rogue[6], steps.rogue[85], steps.rogue[86], steps.rogue[87], steps.rogue[88], steps.rogue[94], steps.rogue[90] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group of enemies. You hit one at a time, so kill Skull, then the next.",
                tips = { steps.rogue[77], steps.rogue[15], steps.rogue[91], steps.rogue[92], steps.rogue[78], steps.rogue[18], steps.rogue[19], steps.rogue[20] } },
            { slug = "cast", label = "Stopping spells", goal = "This is your best help to the group: fewer spells land, so there's less to heal.",
                tips = { steps.rogue[21], steps.rogue[22], steps.rogue[23], steps.rogue[24], steps.rogue[25] } },
            { slug = "trouble", label = "An enemy is on you", goal = "Threat decides who they attack, and you make a lot of it. Let the tank take it back.",
                tips = { steps.rogue[26], steps.rogue[27], steps.rogue[28], steps.rogue[29], steps.rogue[30], steps.rogue[93] } },
            { slug = "rest", label = "Between pulls", goal = "Heal yourself when you can, so the healer has mana for the tank.",
                tips = { steps.rogue[31], steps.rogue[32], steps.rogue[33], steps.rogue[34], steps.rogue[35] } },
        } },
        { slug = "subtlety-solo", label = "Solo: leveling", keyRoles = { "fight", "stealth" }, builds = { "subtlety" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "Pick one enemy, hide, and wait for full Energy. Your first hit is your best one.",
                tips = { steps.rogue[95], steps.rogue[38], steps.rogue[39], steps.rogue[96], steps.rogue[97], steps.rogue[98], steps.rogue[99] } },
            { slug = "one", label = "One enemy", goal = "Small hits build combo points. Big hits, called finishers, spend them.",
                tips = { steps.rogue[86], steps.rogue[90], steps.rogue[100], steps.rogue[101], steps.rogue[102], steps.rogue[46] } },
            { slug = "cast", label = "A caster, or one that runs", goal = "Stop the spell, and don't let it bring its friends.",
                tips = { steps.rogue[48], steps.rogue[49], steps.rogue[50], steps.rogue[51] } },
            { slug = "many", label = "Two or more", goal = "Take one out of the fight, and kill the other.",
                tips = { steps.rogue[103], steps.rogue[54], steps.rogue[104], steps.rogue[56], steps.rogue[57], steps.rogue[58], steps.rogue[19], steps.rogue[59] } },
            { slug = "rest", label = "Between fights", goal = "You have no heal of your own, so always carry bandages and food.",
                tips = { steps.rogue[60], steps.rogue[32], steps.rogue[33], steps.rogue[61], steps.rogue[105], steps.rogue[63], steps.rogue[64] } },
            { slug = "trouble", label = "Getting away", goal = "Leave early. You have more ways out than any enemy has ways to stop you.",
                tips = { steps.rogue[65], steps.rogue[66], steps.rogue[67], steps.rogue[68], steps.rogue[93], steps.rogue[69], steps.rogue[70] } },
        } },
        { slug = "subtlety-group-solo", label = "Solo: leveling", keyRoles = { "fight", "stealth" }, builds = { "subtlety-group" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "Pick one enemy, hide, and wait for full Energy. Your first hit is your best one.",
                tips = { steps.rogue[95], steps.rogue[38], steps.rogue[39], steps.rogue[96], steps.rogue[97], steps.rogue[98], steps.rogue[99] } },
            { slug = "one", label = "One enemy", goal = "Small hits build combo points. Big hits, called finishers, spend them.",
                tips = { steps.rogue[86], steps.rogue[90], steps.rogue[100], steps.rogue[101], steps.rogue[102], steps.rogue[46] } },
            { slug = "cast", label = "A caster, or one that runs", goal = "Stop the spell, and don't let it bring its friends.",
                tips = { steps.rogue[48], steps.rogue[49], steps.rogue[50], steps.rogue[51] } },
            { slug = "many", label = "Two or more", goal = "Take one out of the fight, and kill the other.",
                tips = { steps.rogue[52], steps.rogue[54], steps.rogue[104], steps.rogue[56], steps.rogue[57], steps.rogue[58], steps.rogue[19], steps.rogue[59] } },
            { slug = "rest", label = "Between fights", goal = "You have no heal of your own, so always carry bandages and food.",
                tips = { steps.rogue[60], steps.rogue[32], steps.rogue[33], steps.rogue[61], steps.rogue[105], steps.rogue[63], steps.rogue[64] } },
            { slug = "trouble", label = "Getting away", goal = "Leave early. You have more ways out than any enemy has ways to stop you.",
                tips = { steps.rogue[65], steps.rogue[66], steps.rogue[67], steps.rogue[68], steps.rogue[93], steps.rogue[69], steps.rogue[70] } },
        } },
    },
    shaman = {
        { slug = "enh-dps", label = "Damage: dungeons", keyRoles = { "solo" }, builds = { "enhancement" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you.",
                tips = { steps.shaman[1], steps.shaman[2], steps.shaman[3], steps.shaman[4], steps.shaman[5] } },
            { slug = "one", label = "One enemy or a boss", goal = "Your weapon does most of the damage. Stay close, and never stop swinging.",
                tips = { steps.shaman[6], steps.shaman[7], steps.shaman[8], steps.shaman[9], steps.shaman[10], steps.shaman[11], steps.shaman[12] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group. Fire Nova hits all of them, but wait for the tank.",
                tips = { steps.shaman[13], steps.shaman[14], steps.shaman[15], steps.shaman[16] } },
            { slug = "group", label = "Helping the group", goal = "You can stop spells, cure people and even heal.",
                tips = { steps.shaman[17], steps.shaman[18], steps.shaman[19], steps.shaman[20] } },
            { slug = "trouble", label = "When it goes wrong", goal = "Make less threat, and bring the enemy to the tank.",
                tips = { steps.shaman[21], steps.shaman[22], steps.shaman[23], steps.shaman[24], steps.shaman[25] } },
            { slug = "mana", label = "Between pulls", goal = "Shamans use a lot of mana. Never start a pull without some.",
                tips = { steps.shaman[26], steps.shaman[27], steps.shaman[28] } },
        } },
        { slug = "enh-group-dps", label = "Damage: dungeons", keyRoles = { "solo" }, builds = { "enhancement-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you.",
                tips = { steps.shaman[1], steps.shaman[2], steps.shaman[3], steps.shaman[4], steps.shaman[5] } },
            { slug = "one", label = "One enemy or a boss", goal = "Your weapon does most of the damage. Stay close, and never stop swinging.",
                tips = { steps.shaman[29], steps.shaman[7], steps.shaman[30], steps.shaman[31], steps.shaman[32], steps.shaman[33], steps.shaman[10], steps.shaman[12] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group. Fire Nova hits all of them, but wait for the tank.",
                tips = { steps.shaman[34], steps.shaman[14], steps.shaman[35], steps.shaman[16] } },
            { slug = "group", label = "Helping the group", goal = "You can stop spells, cure people and even heal.",
                tips = { steps.shaman[36], steps.shaman[18], steps.shaman[19], steps.shaman[20] } },
            { slug = "trouble", label = "When it goes wrong", goal = "Make less threat, and bring the enemy to the tank.",
                tips = { steps.shaman[21], steps.shaman[23], steps.shaman[24], steps.shaman[25] } },
            { slug = "mana", label = "Between pulls", goal = "Shamans use a lot of mana. Never start a pull without some.",
                tips = { steps.shaman[26], steps.shaman[27], steps.shaman[28] } },
        } },
        { slug = "enh-group-solo", label = "Solo: leveling", keyRoles = { "solo" }, builds = { "enhancement-group" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "One enemy at a time, from as far away as you can.",
                tips = { steps.shaman[37], steps.shaman[2], steps.shaman[38], steps.shaman[39] } },
            { slug = "one", label = "One enemy", goal = "A spell or two, then let your weapon do the work.",
                tips = { steps.shaman[40], steps.shaman[8], steps.shaman[41], steps.shaman[42], steps.shaman[43], steps.shaman[44], steps.shaman[45] } },
            { slug = "many", label = "Two or more", goal = "Two is hard, and three is too many. Kill one at a time.",
                tips = { steps.shaman[46], steps.shaman[47], steps.shaman[48], steps.shaman[49], steps.shaman[50], steps.shaman[51], steps.shaman[52] } },
            { slug = "rest", label = "Between fights", goal = "Heal, drink, and don't start the next one too soon.",
                tips = { steps.shaman[53], steps.shaman[54], steps.shaman[55], steps.shaman[56], steps.shaman[57] } },
            { slug = "trouble", label = "Getting away", goal = "Leave early, while you still have mana for a totem and a heal.",
                tips = { steps.shaman[58], steps.shaman[59], steps.shaman[60], steps.shaman[61], steps.shaman[62] } },
        } },
        { slug = "enh-solo", label = "Solo: leveling", keyRoles = { "solo" }, builds = { "enhancement" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "One enemy at a time, from as far away as you can.",
                tips = { steps.shaman[37], steps.shaman[2], steps.shaman[38], steps.shaman[39] } },
            { slug = "one", label = "One enemy", goal = "A spell or two, then let your weapon do the work.",
                tips = { steps.shaman[40], steps.shaman[8], steps.shaman[41], steps.shaman[63], steps.shaman[64], steps.shaman[44], steps.shaman[45] } },
            { slug = "many", label = "Two or more", goal = "Two is hard, and three is too many. Kill one at a time.",
                tips = { steps.shaman[46], steps.shaman[65], steps.shaman[48], steps.shaman[49], steps.shaman[50], steps.shaman[51], steps.shaman[52] } },
            { slug = "rest", label = "Between fights", goal = "Heal, drink, and don't start the next one too soon.",
                tips = { steps.shaman[53], steps.shaman[54], steps.shaman[55], steps.shaman[56], steps.shaman[57] } },
            { slug = "trouble", label = "Getting away", goal = "Leave early, while you still have mana for a totem and a heal.",
                tips = { steps.shaman[58], steps.shaman[59], steps.shaman[66], steps.shaman[61], steps.shaman[62] } },
        } },
        { slug = "enh-tank", label = "Tank: dungeons", keyRoles = { "solo" }, builds = { "enhancement" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "Threat is how much an enemy wants to hit you. A tank needs the most of it.",
                tips = { steps.shaman[67], steps.shaman[68], steps.shaman[69], steps.shaman[70], steps.shaman[71], steps.shaman[72] } },
            { slug = "pack", label = "Holding a pack", goal = "Hit every enemy early. Ask the group to wait for your first Fire Nova.",
                tips = { steps.shaman[73], steps.shaman[74], steps.shaman[75], steps.shaman[76], steps.shaman[77], steps.shaman[78] } },
            { slug = "boss", label = "Boss", goal = "Build threat on one enemy, and keep Earth Shock for its worst spell.",
                tips = { steps.shaman[79], steps.shaman[80], steps.shaman[81], steps.shaman[82], steps.shaman[83], steps.shaman[84], steps.shaman[85] } },
            { slug = "trouble", label = "When it goes wrong", goal = "Get loose enemies off the healer first.",
                tips = { steps.shaman[86], steps.shaman[87], steps.shaman[88], steps.shaman[89], steps.shaman[90] } },
        } },
        { slug = "ele-dps", label = "Damage: dungeons", keyRoles = { "solo" }, builds = { "elemental" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you.",
                tips = { steps.shaman[1], steps.shaman[91], steps.shaman[3], steps.shaman[4], steps.shaman[5] } },
            { slug = "one", label = "One enemy or a boss", goal = "Until 38, shocks and your weapon. From 38, Lightning Bolt from far away.",
                tips = { steps.shaman[6], steps.shaman[92], steps.shaman[93], steps.shaman[94], steps.shaman[95], steps.shaman[96], steps.shaman[97] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group. This is what you're best at, but it empties your mana fast.",
                tips = { steps.shaman[98], steps.shaman[99], steps.shaman[100], steps.shaman[101], steps.shaman[102], steps.shaman[103] } },
            { slug = "group", label = "Helping the group", goal = "You can stop spells, cure people and even heal.",
                tips = { steps.shaman[17], steps.shaman[18], steps.shaman[19], steps.shaman[20] } },
            { slug = "trouble", label = "When it goes wrong", goal = "Make less threat, and bring the enemy to the tank.",
                tips = { steps.shaman[21], steps.shaman[22], steps.shaman[104], steps.shaman[24], steps.shaman[25] } },
            { slug = "mana", label = "Between pulls", goal = "Shamans use a lot of mana. Never start a pull without some.",
                tips = { steps.shaman[26], steps.shaman[27], steps.shaman[28] } },
        } },
        { slug = "ele-solo", label = "Solo: leveling", keyRoles = { "solo" }, builds = { "elemental" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "One enemy at a time, from as far away as you can.",
                tips = { steps.shaman[37], steps.shaman[91], steps.shaman[105], steps.shaman[39] } },
            { slug = "one", label = "One enemy", goal = "Until 38, shocks and your weapon. From 38, stay back and cast.",
                tips = { steps.shaman[106], steps.shaman[107], steps.shaman[63], steps.shaman[108], steps.shaman[109], steps.shaman[44], steps.shaman[110] } },
            { slug = "many", label = "Two or more", goal = "Two is hard, and three is too many. Kill one at a time.",
                tips = { steps.shaman[111], steps.shaman[65], steps.shaman[48], steps.shaman[112], steps.shaman[49], steps.shaman[50], steps.shaman[51], steps.shaman[52] } },
            { slug = "rest", label = "Between fights", goal = "Heal, drink, and don't start the next one too soon.",
                tips = { steps.shaman[53], steps.shaman[54], steps.shaman[113], steps.shaman[56], steps.shaman[57] } },
            { slug = "trouble", label = "Getting away", goal = "Leave early, while you still have mana for a totem and a heal.",
                tips = { steps.shaman[114], steps.shaman[115], steps.shaman[66], steps.shaman[61], steps.shaman[62] } },
        } },
        { slug = "off-heal", label = "Healer: dungeons", keyRoles = { "solo" }, builds = { "enhancement", "elemental" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "Start with full mana, and give the tank a head start.",
                tips = { steps.shaman[116], steps.shaman[117], steps.shaman[118], steps.shaman[119] } },
            { slug = "tank", label = "The tank is taking hits", goal = "This is your main job. Start each heal early, as it takes time to land.",
                tips = { steps.shaman[120], steps.shaman[121], steps.shaman[122], steps.shaman[123] } },
            { slug = "group", label = "Others are hurt too", goal = "Keep the tank alive first, then whoever is closest to dying.",
                tips = { steps.shaman[124], steps.shaman[125], steps.shaman[18], steps.shaman[19], steps.shaman[126] } },
            { slug = "calm", label = "Everyone is healthy", goal = "Save your mana now, so you have it when things get hard.",
                tips = { steps.shaman[26], steps.shaman[127], steps.shaman[128], steps.shaman[129], steps.shaman[130], steps.shaman[28] } },
            { slug = "trouble", label = "When it goes wrong", goal = "Bring enemies to the tank, and keep healing.",
                tips = { steps.shaman[21], steps.shaman[131], steps.shaman[132], steps.shaman[133], steps.shaman[134] } },
        } },
        { slug = "resto-heal", label = "Healer: dungeons", keyRoles = { "solo" }, builds = { "restoration", "restoration-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "Start with full mana, and give the tank a head start.",
                tips = { steps.shaman[117], steps.shaman[135], steps.shaman[136], steps.shaman[137] } },
            { slug = "tank", label = "The tank is taking hits", goal = "This is your main job. Start each heal early, as it takes time to land.",
                tips = { steps.shaman[138], steps.shaman[120], steps.shaman[139], steps.shaman[140], steps.shaman[121], steps.shaman[122], steps.shaman[123] } },
            { slug = "group", label = "Others are hurt too", goal = "Keep the tank alive first, then whoever is closest to dying.",
                tips = { steps.shaman[124], steps.shaman[141], steps.shaman[142], steps.shaman[18], steps.shaman[19], steps.shaman[126] } },
            { slug = "calm", label = "Everyone is healthy", goal = "Save your mana now, so you have it when things get hard.",
                tips = { steps.shaman[26], steps.shaman[143], steps.shaman[127], steps.shaman[128], steps.shaman[129], steps.shaman[130], steps.shaman[28] } },
            { slug = "trouble", label = "When it goes wrong", goal = "Bring enemies to the tank, and keep healing.",
                tips = { steps.shaman[21], steps.shaman[144], steps.shaman[131], steps.shaman[132], steps.shaman[133], steps.shaman[145] } },
        } },
        { slug = "resto-solo", label = "Solo: leveling", keyRoles = { "solo" }, builds = { "restoration", "restoration-group" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "One enemy at a time, from as far away as you can.",
                tips = { steps.shaman[146], steps.shaman[147], steps.shaman[105], steps.shaman[39] } },
            { slug = "one", label = "One enemy", goal = "This is slow work: shocks and your weapon. Use this build with friends if you can.",
                tips = { steps.shaman[40], steps.shaman[148], steps.shaman[149], steps.shaman[64], steps.shaman[150], steps.shaman[110] } },
            { slug = "many", label = "Two or more", goal = "Two is hard, and three is too many. Kill one at a time.",
                tips = { steps.shaman[65], steps.shaman[48], steps.shaman[49], steps.shaman[151], steps.shaman[50], steps.shaman[51], steps.shaman[52] } },
            { slug = "rest", label = "Between fights", goal = "Heal, drink, and don't start the next one too soon.",
                tips = { steps.shaman[53], steps.shaman[54], steps.shaman[152], steps.shaman[56], steps.shaman[57] } },
            { slug = "trouble", label = "Getting away", goal = "Leave early, while you still have mana for a totem and a heal.",
                tips = { steps.shaman[58], steps.shaman[153], steps.shaman[66], steps.shaman[61], steps.shaman[154] } },
        } },
    },
    warlock = {
        { slug = "affliction-dps", label = "Damage: dungeons", keyRoles = { "dps" }, builds = { "affliction" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you.",
                tips = { steps.warlock[1], steps.warlock[2], steps.warlock[3], steps.warlock[4], steps.warlock[5] } },
            { slug = "one", label = "One enemy or a boss", goal = "Start the spells that keep hurting it (damage over time), then drain.",
                tips = { steps.warlock[6], steps.warlock[7], steps.warlock[8], steps.warlock[9], steps.warlock[10], steps.warlock[11], steps.warlock[12] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group. Three or more: hurt them all. One or two: stay on Skull.",
                tips = { steps.warlock[13], steps.warlock[14], steps.warlock[15], steps.warlock[16], steps.warlock[17] } },
            { slug = "demon", label = "Your demon in a dungeon", goal = "It hits what the tank holds, and nothing else.",
                tips = { steps.warlock[18], steps.warlock[19], steps.warlock[20], steps.warlock[21], steps.warlock[22] } },
            { slug = "trouble", label = "When it goes wrong", goal = "You can't take many hits. Bring the enemy to the tank.",
                tips = { steps.warlock[23], steps.warlock[24], steps.warlock[25], steps.warlock[26] } },
            { slug = "mana", label = "Mana and Soul Shards", goal = "Your health is your spare mana, but the healer has to fill it again.",
                tips = { steps.warlock[27], steps.warlock[28], steps.warlock[29], steps.warlock[30], steps.warlock[31], steps.warlock[32], steps.warlock[33] } },
        } },
        { slug = "affliction-group-dps", label = "Damage: dungeons", keyRoles = { "dps" }, builds = { "affliction-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you.",
                tips = { steps.warlock[1], steps.warlock[2], steps.warlock[3], steps.warlock[4], steps.warlock[5] } },
            { slug = "one", label = "One enemy or a boss", goal = "Start the spells that keep hurting it (damage over time), then Shadow Bolts.",
                tips = { steps.warlock[34], steps.warlock[7], steps.warlock[8], steps.warlock[9], steps.warlock[10], steps.warlock[35], steps.warlock[36] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group. Three or more: hurt them all. One or two: stay on Skull.",
                tips = { steps.warlock[13], steps.warlock[14], steps.warlock[15], steps.warlock[16], steps.warlock[17], steps.warlock[37] } },
            { slug = "demon", label = "Your demon in a dungeon", goal = "It hits what the tank holds, and nothing else.",
                tips = { steps.warlock[18], steps.warlock[19], steps.warlock[20], steps.warlock[38] } },
            { slug = "trouble", label = "When it goes wrong", goal = "You can't take many hits. Bring the enemy to the tank.",
                tips = { steps.warlock[23], steps.warlock[24], steps.warlock[25], steps.warlock[26] } },
            { slug = "mana", label = "Mana and Soul Shards", goal = "Your health is your spare mana, but the healer has to fill it again.",
                tips = { steps.warlock[27], steps.warlock[28], steps.warlock[29], steps.warlock[30], steps.warlock[31], steps.warlock[32], steps.warlock[33] } },
        } },
        { slug = "affliction-solo", label = "Solo: leveling", keyRoles = { "dps" }, builds = { "affliction" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "Your demon goes first, so the enemies hit it and not you.",
                tips = { steps.warlock[39], steps.warlock[40], steps.warlock[41], steps.warlock[42] } },
            { slug = "one", label = "One enemy", goal = "Demon in, then spells that keep hurting it (damage over time), then drain.",
                tips = { steps.warlock[43], steps.warlock[44], steps.warlock[45], steps.warlock[46], steps.warlock[11], steps.warlock[47], steps.warlock[48] } },
            { slug = "finish", label = "Nearly dead", goal = "Don't start a long spell now. End it cheaply.",
                tips = { steps.warlock[49], steps.warlock[50] } },
            { slug = "two", label = "Two enemies", goal = "Your demon takes one. The other one runs around in fear.",
                tips = { steps.warlock[51], steps.warlock[52], steps.warlock[53], steps.warlock[54], steps.warlock[55], steps.warlock[56], steps.warlock[57] } },
            { slug = "rest", label = "Between fights", goal = "Turn spare health into mana, and fill up before you go on.",
                tips = { steps.warlock[58], steps.warlock[59], steps.warlock[60], steps.warlock[61], steps.warlock[62], steps.warlock[33] } },
            { slug = "trouble", label = "Getting away", goal = "Leave while you still can. A new demon only costs a Soul Shard.",
                tips = { steps.warlock[63], steps.warlock[64], steps.warlock[25], steps.warlock[65], steps.warlock[66], steps.warlock[67] } },
        } },
        { slug = "affliction-group-solo", label = "Solo: leveling", keyRoles = { "dps" }, builds = { "affliction-group" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "Your demon goes first, so the enemies hit it and not you.",
                tips = { steps.warlock[39], steps.warlock[40], steps.warlock[41], steps.warlock[42] } },
            { slug = "one", label = "One enemy", goal = "Demon in, then spells that keep hurting it (damage over time), then Shadow Bolts.",
                tips = { steps.warlock[68], steps.warlock[44], steps.warlock[45], steps.warlock[46], steps.warlock[69], steps.warlock[70], steps.warlock[47] } },
            { slug = "finish", label = "Nearly dead", goal = "Don't start a long spell now. End it cheaply.",
                tips = { steps.warlock[49], steps.warlock[50] } },
            { slug = "two", label = "Two enemies", goal = "Your demon takes one. The other one runs around in fear.",
                tips = { steps.warlock[71], steps.warlock[52], steps.warlock[53], steps.warlock[54], steps.warlock[55], steps.warlock[56], steps.warlock[57], steps.warlock[72] } },
            { slug = "rest", label = "Between fights", goal = "Turn spare health into mana, and fill up before you go on.",
                tips = { steps.warlock[58], steps.warlock[73], steps.warlock[60], steps.warlock[61], steps.warlock[62], steps.warlock[33] } },
            { slug = "trouble", label = "Getting away", goal = "Leave while you still can. A new demon only costs a Soul Shard.",
                tips = { steps.warlock[63], steps.warlock[64], steps.warlock[25], steps.warlock[65], steps.warlock[66], steps.warlock[67] } },
        } },
        { slug = "demonology-dps", label = "Damage: dungeons", keyRoles = { "dps" }, builds = { "demonology" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you.",
                tips = { steps.warlock[1], steps.warlock[2], steps.warlock[74], steps.warlock[75], steps.warlock[76], steps.warlock[5] } },
            { slug = "one", label = "One enemy or a boss", goal = "Your demon does the big hits. Your spells help it.",
                tips = { steps.warlock[6], steps.warlock[77], steps.warlock[78], steps.warlock[8], steps.warlock[11], steps.warlock[79], steps.warlock[80], steps.warlock[81], steps.warlock[82] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group. Three or more: hurt them all. One or two: stay on Skull.",
                tips = { steps.warlock[83], steps.warlock[14], steps.warlock[15], steps.warlock[84] } },
            { slug = "demon", label = "Your demon in a dungeon", goal = "It hits what the tank holds, and nothing else.",
                tips = { steps.warlock[18], steps.warlock[19], steps.warlock[20], steps.warlock[21], steps.warlock[22] } },
            { slug = "trouble", label = "When it goes wrong", goal = "You can't take many hits. Bring the enemy to the tank.",
                tips = { steps.warlock[23], steps.warlock[24], steps.warlock[25], steps.warlock[85], steps.warlock[26] } },
            { slug = "mana", label = "Mana and Soul Shards", goal = "Your health is your spare mana, but the healer has to fill it again.",
                tips = { steps.warlock[27], steps.warlock[28], steps.warlock[29], steps.warlock[30], steps.warlock[31], steps.warlock[32], steps.warlock[33] } },
        } },
        { slug = "demonology-group-dps", label = "Damage: dungeons", keyRoles = { "dps" }, builds = { "demonology-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you.",
                tips = { steps.warlock[1], steps.warlock[2], steps.warlock[86], steps.warlock[87], steps.warlock[76], steps.warlock[5] } },
            { slug = "one", label = "One enemy or a boss", goal = "Your demon does the big hits. Your spells help it.",
                tips = { steps.warlock[6], steps.warlock[88], steps.warlock[89], steps.warlock[90], steps.warlock[8], steps.warlock[91], steps.warlock[80], steps.warlock[81], steps.warlock[82] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group. Three or more: hurt them all. One or two: stay on Skull.",
                tips = { steps.warlock[83], steps.warlock[14], steps.warlock[15], steps.warlock[84] } },
            { slug = "demon", label = "Your demon in a dungeon", goal = "It hits what the tank holds, and nothing else.",
                tips = { steps.warlock[18], steps.warlock[19], steps.warlock[20], steps.warlock[21] } },
            { slug = "trouble", label = "When it goes wrong", goal = "You can't take many hits. Bring the enemy to the tank.",
                tips = { steps.warlock[23], steps.warlock[24], steps.warlock[25], steps.warlock[26] } },
            { slug = "mana", label = "Mana and Soul Shards", goal = "Your health is your spare mana, but the healer has to fill it again.",
                tips = { steps.warlock[27], steps.warlock[28], steps.warlock[29], steps.warlock[30], steps.warlock[31], steps.warlock[32], steps.warlock[33] } },
        } },
        { slug = "demonology-solo", label = "Solo: leveling", keyRoles = { "dps" }, builds = { "demonology" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "Your demon goes first, so the enemies hit it and not you.",
                tips = { steps.warlock[92], steps.warlock[75], steps.warlock[76], steps.warlock[93], steps.warlock[41] } },
            { slug = "one", label = "One enemy", goal = "Your demon holds it and hits it. You make those hits stronger.",
                tips = { steps.warlock[43], steps.warlock[94], steps.warlock[95], steps.warlock[11], steps.warlock[96], steps.warlock[47] } },
            { slug = "finish", label = "Nearly dead", goal = "Don't start a long spell now. End it cheaply.",
                tips = { steps.warlock[49], steps.warlock[50] } },
            { slug = "two", label = "Two enemies", goal = "Your demon takes one. The other one runs around in fear.",
                tips = { steps.warlock[51], steps.warlock[52], steps.warlock[53], steps.warlock[97], steps.warlock[54], steps.warlock[55], steps.warlock[56], steps.warlock[57], steps.warlock[98] } },
            { slug = "rest", label = "Between fights", goal = "Turn spare health into mana, and fill up before you go on.",
                tips = { steps.warlock[58], steps.warlock[59], steps.warlock[99], steps.warlock[60], steps.warlock[61], steps.warlock[62], steps.warlock[33] } },
            { slug = "trouble", label = "Getting away", goal = "Leave while you still can. A new demon only costs a Soul Shard.",
                tips = { steps.warlock[63], steps.warlock[64], steps.warlock[25], steps.warlock[65], steps.warlock[66], steps.warlock[67] } },
        } },
        { slug = "demonology-group-solo", label = "Solo: leveling", keyRoles = { "dps" }, builds = { "demonology-group" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "Your demon goes first, so the enemies hit it and not you.",
                tips = { steps.warlock[100], steps.warlock[101], steps.warlock[76], steps.warlock[93], steps.warlock[41] } },
            { slug = "one", label = "One enemy", goal = "Your demon holds it and hits it. You make those hits stronger.",
                tips = { steps.warlock[43], steps.warlock[94], steps.warlock[102], steps.warlock[103], steps.warlock[11], steps.warlock[96], steps.warlock[47] } },
            { slug = "finish", label = "Nearly dead", goal = "Don't start a long spell now. End it cheaply.",
                tips = { steps.warlock[49], steps.warlock[50] } },
            { slug = "two", label = "Two enemies", goal = "Your demon takes one. The other one runs around in fear.",
                tips = { steps.warlock[51], steps.warlock[52], steps.warlock[53], steps.warlock[97], steps.warlock[54], steps.warlock[55], steps.warlock[56], steps.warlock[57], steps.warlock[98] } },
            { slug = "rest", label = "Between fights", goal = "Turn spare health into mana, and fill up before you go on.",
                tips = { steps.warlock[58], steps.warlock[60], steps.warlock[61], steps.warlock[62], steps.warlock[33] } },
            { slug = "trouble", label = "Getting away", goal = "Leave while you still can. A new demon only costs a Soul Shard.",
                tips = { steps.warlock[63], steps.warlock[64], steps.warlock[25], steps.warlock[65], steps.warlock[66], steps.warlock[67] } },
        } },
        { slug = "destruction-dps", label = "Damage: dungeons", keyRoles = { "dps" }, builds = { "destruction" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you.",
                tips = { steps.warlock[1], steps.warlock[2], steps.warlock[104], steps.warlock[105], steps.warlock[5] } },
            { slug = "one", label = "One enemy or a boss", goal = "Keep Immolate burning on it: your other fire spells need it.",
                tips = { steps.warlock[106], steps.warlock[8], steps.warlock[107], steps.warlock[108], steps.warlock[109], steps.warlock[110], steps.warlock[80], steps.warlock[111], steps.warlock[112] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group. Three or more: hurt them all. One or two: stay on Skull.",
                tips = { steps.warlock[113], steps.warlock[114], steps.warlock[115], steps.warlock[14], steps.warlock[15] } },
            { slug = "demon", label = "Your demon in a dungeon", goal = "It hits what the tank holds, and nothing else.",
                tips = { steps.warlock[116], steps.warlock[18], steps.warlock[20] } },
            { slug = "trouble", label = "When it goes wrong", goal = "You can't take many hits. Bring the enemy to the tank.",
                tips = { steps.warlock[23], steps.warlock[24], steps.warlock[25], steps.warlock[26] } },
            { slug = "mana", label = "Mana and Soul Shards", goal = "Your health is your spare mana, but the healer has to fill it again.",
                tips = { steps.warlock[27], steps.warlock[28], steps.warlock[29], steps.warlock[30], steps.warlock[31], steps.warlock[32], steps.warlock[33] } },
        } },
        { slug = "destruction-group-dps", label = "Damage: dungeons", keyRoles = { "dps" }, builds = { "destruction-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "The pull is the start of a fight. The tank does it, not you.",
                tips = { steps.warlock[1], steps.warlock[2], steps.warlock[117], steps.warlock[118], steps.warlock[5] } },
            { slug = "one", label = "One enemy or a boss", goal = "Keep Immolate burning on it: your other fire spells need it.",
                tips = { steps.warlock[119], steps.warlock[8], steps.warlock[107], steps.warlock[120], steps.warlock[108], steps.warlock[109], steps.warlock[121] } },
            { slug = "pack", label = "A pack", goal = "A pack is a group. Three or more: hurt them all. One or two: stay on Skull.",
                tips = { steps.warlock[113], steps.warlock[114], steps.warlock[122], steps.warlock[14], steps.warlock[15], steps.warlock[16], steps.warlock[17], steps.warlock[123] } },
            { slug = "demon", label = "Your demon in a dungeon", goal = "It hits what the tank holds, and nothing else.",
                tips = { steps.warlock[124], steps.warlock[18], steps.warlock[20] } },
            { slug = "trouble", label = "When it goes wrong", goal = "You can't take many hits. Bring the enemy to the tank.",
                tips = { steps.warlock[23], steps.warlock[24], steps.warlock[25], steps.warlock[26] } },
            { slug = "mana", label = "Mana and Soul Shards", goal = "Your health is your spare mana, but the healer has to fill it again.",
                tips = { steps.warlock[27], steps.warlock[28], steps.warlock[29], steps.warlock[30], steps.warlock[31], steps.warlock[32], steps.warlock[33] } },
        } },
        { slug = "destruction-solo", label = "Solo: leveling", keyRoles = { "dps" }, builds = { "destruction" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "Your demon goes first, so the enemies hit it and not you.",
                tips = { steps.warlock[125], steps.warlock[126], steps.warlock[41] } },
            { slug = "one", label = "One enemy", goal = "Demon in, set it on fire, and finish it with one big hit.",
                tips = { steps.warlock[127], steps.warlock[128], steps.warlock[129], steps.warlock[130], steps.warlock[131], steps.warlock[108], steps.warlock[132] } },
            { slug = "finish", label = "Nearly dead", goal = "Don't start a long spell now. End it cheaply.",
                tips = { steps.warlock[133], steps.warlock[49], steps.warlock[50] } },
            { slug = "two", label = "Two enemies", goal = "Your demon takes one. The other one runs around in fear.",
                tips = { steps.warlock[134], steps.warlock[53], steps.warlock[135], steps.warlock[55], steps.warlock[56], steps.warlock[57], steps.warlock[72] } },
            { slug = "rest", label = "Between fights", goal = "Turn spare health into mana, and fill up before you go on.",
                tips = { steps.warlock[136], steps.warlock[60], steps.warlock[61], steps.warlock[62], steps.warlock[33] } },
            { slug = "trouble", label = "Getting away", goal = "Leave while you still can. A new demon only costs a Soul Shard.",
                tips = { steps.warlock[63], steps.warlock[64], steps.warlock[25], steps.warlock[65], steps.warlock[66], steps.warlock[67] } },
        } },
        { slug = "destruction-group-solo", label = "Solo: leveling", keyRoles = { "dps" }, builds = { "destruction-group" }, whens = {
            { slug = "pull", label = "Before each fight", goal = "Your demon goes first, so the enemies hit it and not you.",
                tips = { steps.warlock[125], steps.warlock[126], steps.warlock[41] } },
            { slug = "one", label = "One enemy", goal = "Demon in, set it on fire, and finish it with one big hit.",
                tips = { steps.warlock[137], steps.warlock[129], steps.warlock[138], steps.warlock[139], steps.warlock[131], steps.warlock[108], steps.warlock[132] } },
            { slug = "finish", label = "Nearly dead", goal = "Don't start a long spell now. End it cheaply.",
                tips = { steps.warlock[133], steps.warlock[49], steps.warlock[50] } },
            { slug = "two", label = "Two enemies", goal = "Your demon takes one. The other one runs around in fear.",
                tips = { steps.warlock[140], steps.warlock[53], steps.warlock[135], steps.warlock[55], steps.warlock[56], steps.warlock[57], steps.warlock[72] } },
            { slug = "rest", label = "Between fights", goal = "Turn spare health into mana, and fill up before you go on.",
                tips = { steps.warlock[136], steps.warlock[60], steps.warlock[61], steps.warlock[62], steps.warlock[33] } },
            { slug = "trouble", label = "Getting away", goal = "Leave while you still can. A new demon only costs a Soul Shard.",
                tips = { steps.warlock[63], steps.warlock[64], steps.warlock[25], steps.warlock[65], steps.warlock[66], steps.warlock[67] } },
        } },
    },
    warrior = {
        { slug = "tank", label = "Tank: dungeons", keyRoles = { "defensive", "battle" }, builds = { "protection", "protection-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "Start with rage, and bring the enemies to you.",
                tips = { steps.warrior[1], steps.warrior[2], steps.warrior[3], steps.warrior[4], steps.warrior[5] } },
            { slug = "pack", label = "Holding a pack", goal = "Hit every enemy early, so none of them looks at the healer.",
                tips = { steps.warrior[6], steps.warrior[7], steps.warrior[8], steps.warrior[9], steps.warrior[10], steps.warrior[11], steps.warrior[12] } },
            { slug = "boss", label = "Boss", goal = "Build threat on one enemy, and take less damage.",
                tips = { steps.warrior[13], steps.warrior[14], steps.warrior[15], steps.warrior[16], steps.warrior[17], steps.warrior[18], steps.warrior[19], steps.warrior[20], steps.warrior[21], steps.warrior[22] } },
            { slug = "trouble", label = "When it goes wrong", goal = "Get loose enemies off the healer first.",
                tips = { steps.warrior[23], steps.warrior[24], steps.warrior[25], steps.warrior[26], steps.warrior[27], steps.warrior[28] } },
        } },
        { slug = "prot-solo", label = "Solo: leveling", keyRoles = { "battle", "defensive" }, builds = { "protection", "protection-group" }, whens = {
            { slug = "one", label = "One enemy, until 25", goal = "Charge in Battle Stance, then fight in Defensive Stance with your shield on.",
                tips = { steps.warrior[29], steps.warrior[30], steps.warrior[31], steps.warrior[32], steps.warrior[33], steps.warrior[34], steps.warrior[35] } },
            { slug = "later", label = "One enemy, from 25", goal = "Stay in Defensive Stance: with Vanguard, Charge works there too.",
                tips = { steps.warrior[36], steps.warrior[37], steps.warrior[38], steps.warrior[39], steps.warrior[40], steps.warrior[35] } },
            { slug = "many", label = "Two or more", goal = "Make them hit softer first, then kill one at a time.",
                tips = { steps.warrior[41], steps.warrior[42], steps.warrior[9], steps.warrior[43] } },
            { slug = "hard", label = "A hard one, or a caster", goal = "Start with full health, and use your long cooldowns: that's what they're for.",
                tips = { steps.warrior[44], steps.warrior[45], steps.warrior[46], steps.warrior[47], steps.warrior[48], steps.warrior[49], steps.warrior[50], steps.warrior[51], steps.warrior[52], steps.warrior[53] } },
            { slug = "rest", label = "Between fights", goal = "Less sitting down is what makes a warrior fast.",
                tips = { steps.warrior[54], steps.warrior[55], steps.warrior[56], steps.warrior[57], steps.warrior[58] } },
            { slug = "trouble", label = "Getting away", goal = "Leave while you still have health to do it.",
                tips = { steps.warrior[59], steps.warrior[60], steps.warrior[61], steps.warrior[62], steps.warrior[63] } },
        } },
        { slug = "arms-dps", label = "Damage: dungeons", keyRoles = { "battle", "berserker", "defensive" }, builds = { "arms", "arms-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "Let the tank go first, and start with rage.",
                tips = { steps.warrior[64], steps.warrior[65], steps.warrior[66], steps.warrior[67] } },
            { slug = "one", label = "One enemy", goal = "Keep Rend on it, and press your big hits when they're ready.",
                tips = { steps.warrior[68], steps.warrior[69], steps.warrior[70], steps.warrior[71], steps.warrior[72], steps.warrior[73], steps.warrior[74], steps.warrior[75], steps.warrior[52], steps.warrior[76] } },
            { slug = "pack", label = "A pack", goal = "Save rage for Sweeping Strikes: that's your big moment.",
                tips = { steps.warrior[77], steps.warrior[78], steps.warrior[79], steps.warrior[80], steps.warrior[81] } },
            { slug = "trouble", label = "When it goes wrong", goal = "An enemy on you is the tank's to fix: help, don't run around.",
                tips = { steps.warrior[82], steps.warrior[83], steps.warrior[84], steps.warrior[85], steps.warrior[86] } },
        } },
        { slug = "arms-solo", label = "Solo: leveling", keyRoles = { "battle", "berserker", "defensive" }, builds = { "arms", "arms-group" }, whens = {
            { slug = "one", label = "One enemy", goal = "Keep Rend on it, and save rage for the big hits.",
                tips = { steps.warrior[87], steps.warrior[88], steps.warrior[89], steps.warrior[90], steps.warrior[91], steps.warrior[92], steps.warrior[93] } },
            { slug = "many", label = "Two or more", goal = "Make them hit softer first, then kill one at a time.",
                tips = { steps.warrior[41], steps.warrior[94], steps.warrior[95], steps.warrior[96] } },
            { slug = "hard", label = "A hard one, or a caster", goal = "Start with full health, and use your long cooldowns: that's what they're for.",
                tips = { steps.warrior[44], steps.warrior[97], steps.warrior[45], steps.warrior[46], steps.warrior[47], steps.warrior[98], steps.warrior[50], steps.warrior[51], steps.warrior[52], steps.warrior[53] } },
            { slug = "rest", label = "Between fights", goal = "Less sitting down is what makes a warrior fast.",
                tips = { steps.warrior[55], steps.warrior[56], steps.warrior[57], steps.warrior[58] } },
            { slug = "trouble", label = "Getting away", goal = "Leave while you still have health to do it.",
                tips = { steps.warrior[59], steps.warrior[99], steps.warrior[100], steps.warrior[63] } },
        } },
        { slug = "fury-dps", label = "Damage: dungeons", keyRoles = { "battle", "berserker", "defensive" }, builds = { "fury", "fury-group" }, whens = {
            { slug = "pull", label = "Before the pull", goal = "Let the tank go first, and start with rage.",
                tips = { steps.warrior[64], steps.warrior[65], steps.warrior[66], steps.warrior[67] } },
            { slug = "one", label = "One enemy", goal = "Until 36 stay in Battle Stance. From then on, fight in Berserker Stance.",
                tips = { steps.warrior[101], steps.warrior[102], steps.warrior[103], steps.warrior[104], steps.warrior[105], steps.warrior[106], steps.warrior[107], steps.warrior[108], steps.warrior[52], steps.warrior[109] } },
            { slug = "pack", label = "A pack", goal = "This is where Fury is strong: hit as many as you can.",
                tips = { steps.warrior[110], steps.warrior[111], steps.warrior[112], steps.warrior[113] } },
            { slug = "trouble", label = "When it goes wrong", goal = "An enemy on you is the tank's to fix: help, don't run around.",
                tips = { steps.warrior[82], steps.warrior[83], steps.warrior[84], steps.warrior[85], steps.warrior[86] } },
        } },
        { slug = "fury-solo", label = "Solo: leveling", keyRoles = { "battle", "berserker", "defensive" }, builds = { "fury", "fury-group" }, whens = {
            { slug = "one", label = "One enemy", goal = "Charge in, keep hitting, and go straight to the next one.",
                tips = { steps.warrior[114], steps.warrior[88], steps.warrior[115], steps.warrior[116], steps.warrior[117], steps.warrior[118], steps.warrior[119] } },
            { slug = "many", label = "Two or more", goal = "Make them hit softer first, then kill one at a time.",
                tips = { steps.warrior[41], steps.warrior[120], steps.warrior[121], steps.warrior[81] } },
            { slug = "hard", label = "A hard one, or a caster", goal = "Start with full health, and use your long cooldowns: that's what they're for.",
                tips = { steps.warrior[44], steps.warrior[97], steps.warrior[45], steps.warrior[46], steps.warrior[47], steps.warrior[122], steps.warrior[50], steps.warrior[51], steps.warrior[52], steps.warrior[53] } },
            { slug = "rest", label = "Between fights", goal = "Less sitting down is what makes a warrior fast.",
                tips = { steps.warrior[55], steps.warrior[56], steps.warrior[57], steps.warrior[58] } },
            { slug = "trouble", label = "Getting away", goal = "Leave while you still have health to do it.",
                tips = { steps.warrior[59], steps.warrior[100], steps.warrior[123], steps.warrior[63] } },
        } },
    },
}
return ns.Data.play
