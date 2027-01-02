-- Made by tools/macros.lua from the .macro files and data/. Don't edit it; run
-- scripts/macro_checks.sh docs.
-- classes: { slug, name, { { tree slug, tree name }, ... } }
-- races: { slug, name, faction, game token (UnitRace's second return, upper case) }
-- categories: { slug, label } for macros every class can use (class "any")
-- macros: one per .macro file; spells = { { name, level learned or nil, how learned } };
--   icon = an Interface\Icons name, or nil when #showtooltip shows the spell's;
--   steps = later versions { level, body, spells }: Playbook upgrades the macro in place
-- keyPlans: per class, roles { slug, label, stance, page } and plans { slug, label, ease, move, bar,
--   keys = { role, key, kind, name (a macro key or a spell), races, level, how, builds } } (classes/<class>/keys.txt);
--   builds = talent build slugs for a key of some builds only, in place of the usual key (R.KeyPlanForBuild)
-- spells: per class with a key plan, { name, level or nil, how learned }; racials: active ones per race
-- talents and trainer: added by PlaybookTalentData.lua and PlaybookTrainerData.lua, which load next
local _, ns = ...
ns = ns or {}
ns.Data = {
    classes = {
        { "druid", "Druid", { { "balance", "Balance" }, { "feral", "Feral" }, { "restoration", "Restoration" } } },
        { "hunter", "Hunter", { { "beast-mastery", "Beast Mastery" }, { "marksmanship", "Marksmanship" }, { "survival", "Survival" } } },
        { "mage", "Mage", { { "arcane", "Arcane" }, { "fire", "Fire" }, { "frost", "Frost" } } },
        { "paladin", "Paladin", { { "holy", "Holy" }, { "protection", "Protection" }, { "retribution", "Retribution" } } },
        { "priest", "Priest", { { "discipline", "Discipline" }, { "holy", "Holy" }, { "shadow", "Shadow" } } },
        { "rogue", "Rogue", { { "assassination", "Assassination" }, { "combat", "Combat" }, { "subtlety", "Subtlety" } } },
        { "shaman", "Shaman", { { "elemental", "Elemental" }, { "enhancement", "Enhancement" }, { "restoration", "Restoration" } } },
        { "warlock", "Warlock", { { "affliction", "Affliction" }, { "demonology", "Demonology" }, { "destruction", "Destruction" } } },
        { "warrior", "Warrior", { { "arms", "Arms" }, { "fury", "Fury" }, { "protection", "Protection" } } },
    },
    races = {
        { "dwarf", "Dwarf", "Alliance", "DWARF" },
        { "gnome", "Gnome", "Alliance", "GNOME" },
        { "human", "Human", "Alliance", "HUMAN" },
        { "night-elf", "Night Elf", "Alliance", "NIGHTELF" },
        { "skyborne-high-order", "Skyborne (High Order)", "Alliance", "SKYBORNE" },
        { "orc", "Orc", "Horde", "ORC" },
        { "tauren", "Tauren", "Horde", "TAUREN" },
        { "troll", "Troll", "Horde", "TROLL" },
        { "undead", "Undead", "Horde", "SCOURGE" },
        { "skyborne-windshaper", "Skyborne (Windshaper)", "Horde", "SKYBORNE" },
    },
    categories = {
        { "party", "Party & raid" },
        { "professions", "Professions" },
        { "general", "General" },
    },
    macros = {
        {
            key = "druid/bear-or-bash", class = "druid", name = "Bear Form, or Bash in Bear Form", button = "Bear Bash",
            races = { }, level = 10, trees = { "feral" },
            use = "dungeons",
            about = "Bear Form. From 14, when you're already a bear, Bash: it stuns one enemy and stops its spell.",
            body = "#showtooltip\
/cast Bear Form",
            spells = { { "Bear Form", 10, "quest" } },
            steps = {
                { level = 14, body = "#showtooltip\
/cast [stance:1] Bash; Bear Form",
                    spells = { { "Bash", 14, "trainer" }, { "Bear Form", 10, "quest" } } },
            },
        },
        {
            key = "druid/bear-then-moonkin", class = "druid", name = "Bear Form, then Moonkin Form", button = "Moonkin",
            races = { }, level = 10, trees = { "balance" },
            use = "leveling",
            about = "Bear Form for packs until you take Moonkin Form (Balance talent, 40); then an Update to Moonkin Form. It blocks heals: leave it to heal.",
            body = "#showtooltip\
/cast Bear Form",
            spells = { { "Bear Form", 10, "quest" } },
            steps = {
                { level = 40, body = "#showtooltip\
/cast Moonkin Form",
                    spells = { { "Moonkin Form", nil, "talent" } } },
            },
        },
        {
            key = "druid/bear-then-swiftmend", class = "druid", name = "Bear Form, then Swiftmend", button = "Swiftmend",
            races = { }, level = 10, trees = { "restoration" },
            use = "leveling, dungeons",
            about = "Bear Form until you take Swiftmend (Restoration talent, about 30); then an Update to Swiftmend on a friend, the enemy's target, or you.",
            body = "#showtooltip\
/cast Bear Form",
            spells = { { "Bear Form", 10, "quest" } },
            steps = {
                { level = 30, body = "#showtooltip Swiftmend\
/cast [help,nodead][@targettarget,help,nodead][@player] Swiftmend",
                    spells = { { "Swiftmend", nil, "talent" } } },
            },
        },
        {
            key = "druid/buffs", class = "druid", name = "Buffs: Mark of the Wild or Thorns", button = "Buffs",
            races = { }, level = 6, trees = { "any" },
            use = "leveling, dungeons",
            about = "Mark of the Wild on the friend you selected (select yourself for yours); with no friend selected, Thorns on you.",
            body = "#showtooltip\
/cast [help,nodead] Mark of the Wild; [@player] Thorns",
            spells = { { "Mark of the Wild", 1, "trainer" }, { "Thorns", 6, "trainer" } },
        },
        {
            key = "druid/buffs-or-charge", class = "druid", name = "Buffs, or Feral Charge in a fight", button = "Buffs Charge",
            races = { }, level = 6, trees = { "feral" },
            use = "dungeons",
            about = "Mark of the Wild on a friend, else Thorns on you. From 20, a bear in a fight: Feral Charge (a talent) stops a caster 8 to 25 yards away.",
            body = "#showtooltip\
/cast [help,nodead] Mark of the Wild; [@player] Thorns",
            spells = { { "Mark of the Wild", 1, "trainer" }, { "Thorns", 6, "trainer" } },
            steps = {
                { level = 20, body = "#showtooltip\
/cast [combat,stance:1] Feral Charge; [help,nodead] Mark of the Wild; [@player] Thorns",
                    spells = { { "Feral Charge", nil, "talent" }, { "Mark of the Wild", 1, "trainer" }, { "Thorns", 6, "trainer" } } },
            },
        },
        {
            key = "druid/buffs-or-hurricane", class = "druid", name = "Buffs, or Hurricane in combat", button = "Buffs Hurricane",
            races = { }, level = 6, trees = { "balance" },
            use = "leveling, dungeons",
            about = "Mark of the Wild on your selected friend, else Thorns on you. In combat from 40: Hurricane, for packs of 4 or more.",
            body = "#showtooltip\
/cast [help,nodead] Mark of the Wild; [@player] Thorns",
            spells = { { "Mark of the Wild", 1, "trainer" }, { "Thorns", 6, "trainer" } },
            steps = {
                { level = 40, body = "#showtooltip\
/cast [combat] Hurricane; [help,nodead] Mark of the Wild; [@player] Thorns",
                    spells = { { "Hurricane", 40, "trainer" }, { "Mark of the Wild", 1, "trainer" }, { "Thorns", 6, "trainer" } } },
            },
        },
        {
            key = "druid/cat-then-wild-growth", class = "druid", name = "Cat Form, then Wild Growth", button = "Wild Growth",
            races = { }, level = 20, trees = { "restoration" },
            use = "leveling, dungeons",
            about = "Cat Form until you take Wild Growth (Restoration talent, about 45); then an Update to it on a friend, the enemy's target, or you.",
            body = "#showtooltip\
/cast Cat Form",
            spells = { { "Cat Form", 20, "quest" } },
            steps = {
                { level = 45, body = "#showtooltip Wild Growth\
/cast [help,nodead][@targettarget,help,nodead][@player] Wild Growth",
                    spells = { { "Wild Growth", nil, "talent" } } },
            },
        },
        {
            key = "druid/enrage-then-primal-bite", class = "druid", name = "Enrage, then Primal Bite", button = "Bite",
            races = { }, level = 12, trees = { "feral" },
            use = "leveling, dungeons",
            about = "Bear Form: Enrage for rage until you take Primal Bite (Feral talent, 40); then an Update to it: press it whenever it's ready.",
            body = "#showtooltip\
/cast Enrage",
            spells = { { "Enrage", 12, "trainer" } },
            steps = {
                { level = 40, body = "#showtooltip\
/cast Primal Bite",
                    spells = { { "Primal Bite", nil, "talent" } } },
            },
        },
        {
            key = "druid/healing-touch", class = "druid", name = "Healing Touch (target or you)", button = "Healing Touch",
            races = { }, level = 1, trees = { "any" },
            use = "leveling, dungeons",
            about = "Healing Touch on your friend, else your enemy's target, else you. It drops your form first, so not while you tank.",
            body = "#showtooltip Healing Touch\
/cancelform [form]\
/cast [help,nodead][@targettarget,help,nodead][@player] Healing Touch",
            spells = { { "Healing Touch", 1, "trainer" } },
        },
        {
            key = "druid/prowl-or-shred", class = "druid", name = "Prowl, or Shred in a fight", button = "Prowl Shred",
            races = { }, level = 20, trees = { "feral" },
            use = "leveling, dungeons",
            about = "In Cat Form: Prowl before a fight; once you prowl or fight, Shred. Only from behind the enemy: in front of it, use Claw.",
            body = "#showtooltip\
/cast [combat][stealth] Shred; Prowl",
            spells = { { "Shred", 20, "trainer" }, { "Prowl", 20, "quest" } },
        },
        {
            key = "druid/regrowth", class = "druid", name = "Regrowth (target or you)", button = "Regrowth",
            races = { }, level = 12, trees = { "any" },
            use = "leveling, dungeons",
            about = "Regrowth on your friend, else your enemy's target, else you. It drops your form first, so not while you tank.",
            body = "#showtooltip Regrowth\
/cancelform [form]\
/cast [help,nodead][@targettarget,help,nodead][@player] Regrowth",
            spells = { { "Regrowth", 12, "trainer" } },
        },
        {
            key = "druid/regrowth-or-frenzied", class = "druid", name = "Regrowth, or Frenzied Regeneration", button = "Regrowth Frenzy",
            races = { }, level = 12, trees = { "feral" },
            use = "dungeons",
            about = "Regrowth on your friend, enemy's target or you. From 36, a bear in a fight: Frenzied Regeneration, which turns rage into health.",
            body = "#showtooltip Regrowth\
/cancelform [form]\
/cast [help,nodead][@targettarget,help,nodead][@player] Regrowth",
            spells = { { "Regrowth", 12, "trainer" } },
            steps = {
                { level = 36, body = "#showtooltip\
/cancelform [nocombat,form][form,nostance:1]\
/cast [combat,stance:1] Frenzied Regeneration; [help,nodead][@targettarget,help,nodead][@player] Regrowth",
                    spells = { { "Frenzied Regeneration", 36, "trainer" }, { "Regrowth", 12, "trainer" } } },
            },
        },
        {
            key = "druid/rejuvenation", class = "druid", name = "Rejuvenation (target or you)", button = "Rejuvenation",
            races = { }, level = 4, trees = { "any" },
            use = "leveling, dungeons",
            about = "Rejuvenation on your friend, else your enemy's target, else you. It drops your form first, so not while you tank.",
            body = "#showtooltip Rejuvenation\
/cancelform [form]\
/cast [help,nodead][@targettarget,help,nodead][@player] Rejuvenation",
            spells = { { "Rejuvenation", 4, "trainer" } },
        },
        {
            key = "druid/rejuvenation-or-barkskin", class = "druid", name = "Rejuvenation, or Barkskin as a bear", button = "Rejuv Bark",
            races = { }, level = 4, trees = { "feral" },
            use = "dungeons",
            about = "Rejuvenation on your friend, enemy's target or you. From 44, a bear in a fight: Barkskin, 20% less damage from hits for 15 seconds.",
            body = "#showtooltip Rejuvenation\
/cancelform [form]\
/cast [help,nodead][@targettarget,help,nodead][@player] Rejuvenation",
            spells = { { "Rejuvenation", 4, "trainer" } },
            steps = {
                { level = 44, body = "#showtooltip\
/cancelform [nocombat,form][form,nostance:1]\
/cast [combat,stance:1] Barkskin; [help,nodead][@targettarget,help,nodead][@player] Rejuvenation",
                    spells = { { "Barkskin", 44, "trainer" }, { "Rejuvenation", 4, "trainer" } } },
            },
        },
        {
            key = "druid/tranquility-then-swift-heal", class = "druid", name = "Tranquility, then Nature's Swiftness", button = "Swift Touch",
            races = { }, level = 30, trees = { "restoration" },
            use = "dungeons",
            about = "Tranquility; from 35, Healing Touch on friend, enemy's target or you: instant only when Nature's Swiftness is ready.",
            body = "#showtooltip\
/cast Tranquility",
            spells = { { "Tranquility", 30, "trainer" } },
            steps = {
                { level = 35, body = "#showtooltip Healing Touch\
/cast Nature's Swiftness\
/cast [help,nodead][@targettarget,help,nodead][@player] Healing Touch",
                    spells = { { "Healing Touch", 1, "trainer" }, { "Nature's Swiftness", nil, "talent" } } },
            },
        },
        {
            key = "hunter/cheetah", class = "hunter", name = "Aspect of the Cheetah that stays on", button = "Cheetah",
            races = { }, level = 20, trees = { "any" },
            use = "leveling",
            about = "Run faster between fights (you're dazed if hit). A second press doesn't turn it off.",
            body = "#showtooltip\
/cast !Aspect of the Cheetah",
            spells = { { "Aspect of the Cheetah", 20, "trainer" } },
        },
        {
            key = "hunter/cheetah-or-bestial-wrath", class = "hunter", name = "Cheetah, or your big cooldowns in combat", button = "Cheetah Wrath",
            races = { }, level = 20, trees = { "beast-mastery" },
            use = "leveling, dungeons",
            about = "Out of combat, Aspect of the Cheetah. In a fight: Rapid Fire from 26, and from 40 Bestial Wrath (a talent) too. Press it twice for both.",
            body = "#showtooltip\
/cast !Aspect of the Cheetah",
            spells = { { "Aspect of the Cheetah", 20, "trainer" } },
            steps = {
                { level = 26, body = "#showtooltip\
/cast [combat] Rapid Fire; !Aspect of the Cheetah",
                    spells = { { "Rapid Fire", 26, "trainer" }, { "Aspect of the Cheetah", 20, "trainer" } } },
                { level = 40, body = "#showtooltip\
/cast [combat] Rapid Fire; !Aspect of the Cheetah\
/cast [combat,pet] Bestial Wrath",
                    spells = { { "Rapid Fire", 26, "trainer" }, { "Aspect of the Cheetah", 20, "trainer" }, { "Bestial Wrath", nil, "talent" } } },
            },
        },
        {
            key = "hunter/cheetah-or-rapid-fire", class = "hunter", name = "Cheetah, or Rapid Fire in combat", button = "Cheetah Rapid",
            races = { }, level = 20, trees = { "marksmanship", "survival" },
            use = "leveling",
            about = "Out of combat, Aspect of the Cheetah; in combat (26), Rapid Fire: 40% faster attacks for 15 seconds, every 5 minutes (3 with Rapid Killing).",
            body = "#showtooltip\
/cast !Aspect of the Cheetah",
            spells = { { "Aspect of the Cheetah", 20, "trainer" } },
            steps = {
                { level = 26, body = "#showtooltip\
/cast [combat] Rapid Fire; !Aspect of the Cheetah",
                    spells = { { "Rapid Fire", 26, "trainer" }, { "Aspect of the Cheetah", 20, "trainer" } } },
            },
        },
        {
            key = "hunter/hawk-or-summon-hawk", class = "hunter", name = "Aspect of the Hawk, or Summon Hawk", button = "Hawk",
            races = { }, level = 10, trees = { "beast-mastery" },
            use = "leveling, dungeons",
            about = "Aspect of the Hawk; a second press keeps it on. In a fight, from 25: Summon Hawk (a talent), up to 2 hawks at once.",
            body = "#showtooltip\
/cast !Aspect of the Hawk",
            spells = { { "Aspect of the Hawk", 10, "trainer" } },
            steps = {
                { level = 25, body = "#showtooltip\
/cast [combat] Summon Hawk; !Aspect of the Hawk",
                    spells = { { "Summon Hawk", nil, "talent" }, { "Aspect of the Hawk", 10, "trainer" } } },
            },
        },
        {
            key = "hunter/pet", class = "hunter", name = "Mend, call or revive your pet", button = "Pet",
            races = { }, level = 10, trees = { "any" },
            use = "leveling, dungeons",
            about = "Heals your pet (from 12), calls it when it's away, revives it when it's dead. A second press doesn't stop the heal.",
            body = "#showtooltip\
/cast [@pet,dead] Revive Pet; [nopet] Call Pet",
            spells = { { "Revive Pet", 10, "quest" }, { "Call Pet", 10, "quest" } },
            steps = {
                { level = 12, body = "#showtooltip\
/cast [@pet,dead] Revive Pet; [nopet] Call Pet; [nochanneling] Mend Pet",
                    spells = { { "Revive Pet", 10, "quest" }, { "Call Pet", 10, "quest" }, { "Mend Pet", 12, "trainer" } } },
            },
        },
        {
            key = "hunter/solo-main", class = "hunter", name = "Solo main button", button = "Solo Main",
            races = { }, level = 6, trees = { "any" },
            use = "leveling",
            about = "Spam it on a mob: sends your pet, keeps Auto Shot on, then Hunter's Mark, Serpent Sting, Arcane Shot. Aimed Shot joins at 20.",
            body = "#showtooltip\
/petattack\
/castsequence reset=target/combat Hunter's Mark, Serpent Sting, Arcane Shot, Arcane Shot, Arcane Shot, Arcane Shot, Arcane Shot, Arcane Shot, Arcane Shot, Arcane Shot\
/cast !Auto Shot",
            spells = { { "Hunter's Mark", 6, "trainer" }, { "Serpent Sting", 4, "trainer" }, { "Arcane Shot", 6, "trainer" }, { "Auto Shot", 1, "trainer" } },
            steps = {
                { level = 20, body = "#showtooltip\
/petattack\
/castsequence reset=target/combat Hunter's Mark, Serpent Sting, Aimed Shot, Arcane Shot, Aimed Shot, Arcane Shot, Aimed Shot, Arcane Shot, Aimed Shot, Arcane Shot, Aimed Shot, Arcane Shot\
/cast !Auto Shot",
                    spells = { { "Hunter's Mark", 6, "trainer" }, { "Serpent Sting", 4, "trainer" }, { "Aimed Shot", 20, "trainer" }, { "Arcane Shot", 6, "trainer" }, { "Auto Shot", 1, "trainer" } } },
            },
        },
        {
            key = "hunter/survival-main", class = "hunter", name = "Survival main button", button = "Surv Main",
            races = { }, level = 6, trees = { "survival" },
            use = "leveling",
            about = "Spam it at range: pet, Auto Shot, Hunter's Mark, Serpent Sting, Arcane Shot. No Aimed Shot: it would hold up Strider Kick.",
            body = "#showtooltip\
/petattack\
/castsequence reset=target/combat Hunter's Mark, Serpent Sting, Arcane Shot, Arcane Shot, Arcane Shot, Arcane Shot, Arcane Shot, Arcane Shot, Arcane Shot, Arcane Shot\
/cast !Auto Shot",
            spells = { { "Hunter's Mark", 6, "trainer" }, { "Serpent Sting", 4, "trainer" }, { "Arcane Shot", 6, "trainer" }, { "Auto Shot", 1, "trainer" } },
        },
        {
            key = "hunter/survival-melee", class = "hunter", name = "Survival melee button", button = "Melee",
            races = { }, level = 1, trees = { "survival" },
            use = "leveling",
            about = "Spam it in melee: Raptor Strike. From 30, Strider Kick (a Survival talent) whenever it's ready, else Raptor Strike.",
            body = "#showtooltip Raptor Strike\
/startattack\
/cast Raptor Strike",
            spells = { { "Raptor Strike", 1, "trainer" } },
            steps = {
                { level = 30, body = "#showtooltip\
/startattack\
/cast Strider Kick\
/cast Raptor Strike",
                    spells = { { "Strider Kick", nil, "talent" }, { "Raptor Strike", 1, "trainer" } } },
            },
        },
        {
            key = "mage/arcane-intellect", class = "mage", name = "Arcane Intellect on friends", button = "Arcane Intellect",
            races = { }, level = 1, trees = { "any" },
            use = "leveling, dungeons",
            about = "Arcane Intellect on the friend you selected, else on you.",
            body = "#showtooltip Arcane Intellect\
/cast [help,nodead][@player] Arcane Intellect",
            spells = { { "Arcane Intellect", 1, "trainer" } },
        },
        {
            key = "mage/blink", class = "mage", name = "Blink", button = "Blink",
            races = { }, level = 20, trees = { "any" },
            use = "leveling, dungeons, pvp",
            about = "Stops your cast and Blinks at once: 20 yards forward, out of stuns and roots.",
            body = "#showtooltip Blink\
/stopcasting\
/cast Blink",
            spells = { { "Blink", 20, "trainer" } },
        },
        {
            key = "mage/buffs", class = "mage", name = "Buffs: Arcane Intellect or armor", button = "Buffs",
            races = { }, level = 1, trees = { "any" },
            use = "leveling, dungeons",
            about = "Arcane Intellect on the friend you selected; with no friend selected, your armor on you (Ice Armor at 30, Mage Armor at 34).",
            body = "#showtooltip\
/cast [help,nodead] Arcane Intellect; Frost Armor",
            spells = { { "Arcane Intellect", 1, "trainer" }, { "Frost Armor", 1, "default" } },
            steps = {
                { level = 30, body = "#showtooltip\
/cast [help,nodead] Arcane Intellect; Ice Armor",
                    spells = { { "Arcane Intellect", 1, "trainer" }, { "Ice Armor", 30, "trainer" } } },
                { level = 34, body = "#showtooltip\
/cast [help,nodead] Arcane Intellect; Mage Armor",
                    spells = { { "Arcane Intellect", 1, "trainer" }, { "Mage Armor", 34, "trainer" } } },
            },
        },
        {
            key = "mage/cold-snap-then-ice-barrier", class = "mage", name = "Cold Snap, then Ice Barrier", button = "Snap Barrier",
            races = { }, level = 32, trees = { "frost" },
            use = "leveling, dungeons",
            about = "Cold Snap (a talent): Frost Nova and Cone of Cold are ready again. At 52 an Update makes it Ice Barrier, a shield that takes damage for you.",
            body = "#showtooltip\
/cast Cold Snap",
            spells = { { "Cold Snap", nil, "talent" } },
            steps = {
                { level = 52, body = "#showtooltip\
/cast Ice Barrier",
                    spells = { { "Ice Barrier", nil, "talent" } } },
            },
        },
        {
            key = "mage/counterspell", class = "mage", name = "Counterspell now", button = "Counterspell",
            races = { }, level = 24, trees = { "any" },
            use = "leveling, dungeons, pvp",
            about = "Stops your own cast and Counterspells your target.",
            body = "#showtooltip Counterspell\
/stopcasting\
/cast Counterspell",
            spells = { { "Counterspell", 24, "trainer" } },
        },
        {
            key = "mage/fire-blast-then-ice-lance", class = "mage", name = "Fire Blast, then Ice Lance", button = "Blast Lance",
            races = { }, level = 6, trees = { "frost" },
            use = "leveling, dungeons",
            about = "Fire Blast to finish an enemy, until you take Ice Lance (a Frost talent, about 34 for AoE farming); then an Update to it on the same key.",
            body = "#showtooltip\
/cast Fire Blast",
            spells = { { "Fire Blast", 6, "trainer" } },
            steps = {
                { level = 34, body = "#showtooltip\
/cast Ice Lance",
                    spells = { { "Ice Lance", nil, "talent" } } },
            },
        },
        {
            key = "mage/fire-then-arcane-blast", class = "mage", name = "Fire Blast, then Arcane Blast", button = "Blast",
            races = { }, level = 6, trees = { "arcane" },
            use = "leveling",
            about = "Fire Blast until you take Arcane Blast (an Arcane talent, about level 21); then Playbook offers an Update to Arcane Blast on the same key.",
            body = "#showtooltip\
/cast Fire Blast",
            spells = { { "Fire Blast", 6, "trainer" } },
            steps = {
                { level = 21, body = "#showtooltip\
/cast Arcane Blast",
                    spells = { { "Arcane Blast", nil, "talent" } } },
            },
        },
        {
            key = "mage/frostbolt-then-arcane-blast", class = "mage", name = "Frostbolt, then Arcane Blast", button = "Bolt Blast",
            races = { }, level = 4, trees = { "arcane" },
            use = "leveling, dungeons",
            about = "Frostbolt until you take Arcane Blast (an Arcane talent, level 20 in this plan); then an Update makes it Arcane Blast on the same key.",
            body = "#showtooltip\
/cast Frostbolt",
            spells = { { "Frostbolt", 4, "trainer" } },
            steps = {
                { level = 20, body = "#showtooltip\
/cast Arcane Blast",
                    spells = { { "Arcane Blast", nil, "talent" } } },
            },
        },
        {
            key = "mage/ice-block", class = "mage", name = "Ice Block", button = "Ice Block",
            races = { }, level = 31, trees = { "frost" },
            use = "leveling, dungeons, pvp",
            about = "Stops your cast and uses Ice Block (a talent) at once: immune for 10 seconds. Press it when mobs turn on you.",
            body = "#showtooltip Ice Block\
/stopcasting\
/cast Ice Block",
            spells = { { "Ice Block", nil, "talent" } },
        },
        {
            key = "mage/mouseover-polymorph", class = "mage", name = "Mouseover Polymorph", button = "Mouseover Poly",
            races = { }, level = 8, trees = { "any" },
            use = "leveling, dungeons",
            about = "Polymorph on the enemy under your mouse, or on your target.",
            body = "#showtooltip Polymorph\
/cast [@mouseover,harm,nodead][] Polymorph",
            spells = { { "Polymorph", 8, "trainer" } },
        },
        {
            key = "mage/wand-then-arcane-missiles", class = "mage", name = "Wand, then Arcane Missiles", button = "Wand Missiles",
            races = { }, level = 1, trees = { "fire" },
            use = "leveling, dungeons",
            about = "Your wand until you take Missile Barrage (level 50 in this plan); then an Update makes it Arcane Missiles: cast it when that lights up.",
            body = "#showtooltip Shoot\
/cast !Shoot",
            spells = { { "Shoot", 1, "default" } },
            steps = {
                { level = 50, body = "#showtooltip\
/cast Arcane Missiles",
                    spells = { { "Arcane Missiles", 8, "trainer" } } },
            },
        },
        {
            key = "mage/wand-then-pyroblast", class = "mage", name = "Wand, then Pyroblast", button = "Wand Pyro",
            races = { }, level = 1, trees = { "arcane" },
            use = "leveling, dungeons",
            about = "Your wand until you take Heating Up (level 60 in this plan); then an Update makes it Pyroblast: cast it at 3 Heating Up stacks.",
            body = "#showtooltip Shoot\
/cast !Shoot",
            spells = { { "Shoot", 1, "default" } },
            steps = {
                { level = 60, body = "#showtooltip\
/cast Pyroblast",
                    spells = { { "Pyroblast", nil, "talent" } } },
            },
        },
        {
            key = "paladin/blessing", class = "paladin", name = "Blessing of Might (target or you)", button = "Blessing",
            races = { }, level = 4, trees = { "any" },
            use = "leveling, dungeons",
            about = "Blessing of Might on the friend you selected, else on you.",
            body = "#showtooltip Blessing of Might\
/cast [help,nodead][@player] Blessing of Might",
            spells = { { "Blessing of Might", 4, "trainer" } },
        },
        {
            key = "paladin/blessing-or-hammer", class = "paladin", name = "Blessing, or Hammer of Wrath in combat", button = "Might or Hammer",
            races = { }, level = 4, trees = { "retribution" },
            use = "leveling, dungeons",
            about = "Blessing of Might on your friend, else you. In a fight, from 44: Hammer of Wrath, once the enemy has 20% health or less.",
            body = "#showtooltip Blessing of Might\
/cast [help,nodead][@player] Blessing of Might",
            spells = { { "Blessing of Might", 4, "trainer" } },
            steps = {
                { level = 44, body = "#showtooltip\
/cast [combat] Hammer of Wrath; [help,nodead][@player] Blessing of Might",
                    spells = { { "Hammer of Wrath", 44, "trainer" }, { "Blessing of Might", 4, "trainer" } } },
            },
        },
        {
            key = "paladin/blessing-or-swift-judgement", class = "paladin", name = "Blessing, or Swift Judgement in combat", button = "Might or Taunt",
            races = { }, level = 4, trees = { "protection" },
            use = "leveling, dungeons",
            about = "Blessing of Might on your friend, else you. In a fight: Swift Judgement (a talent), your emergency taunt when Judgement waits.",
            body = "#showtooltip Blessing of Might\
/cast [help,nodead][@player] Blessing of Might",
            spells = { { "Blessing of Might", 4, "trainer" } },
            steps = {
                { level = 25, body = "#showtooltip\
/cast [combat] Swift Judgement; [help,nodead][@player] Blessing of Might",
                    spells = { { "Swift Judgement", nil, "talent" }, { "Blessing of Might", 4, "trainer" } } },
            },
        },
        {
            key = "paladin/blessing-or-vigil", class = "paladin", name = "Blessing, or Light's Vigil in combat", button = "Might or Vigil",
            races = { }, level = 4, trees = { "holy" },
            use = "leveling, dungeons",
            about = "Blessing of Might. In combat from 52: Light's Vigil on friend, enemy's target or you; then Shock on them heals their party.",
            body = "#showtooltip Blessing of Might\
/cast [help,nodead][@player] Blessing of Might",
            spells = { { "Blessing of Might", 4, "trainer" } },
            steps = {
                { level = 52, body = "#showtooltip\
/cast [combat,help,nodead][combat,@targettarget,help,nodead][combat,@player] Light's Vigil; [help,nodead][@player] Blessing of Might",
                    spells = { { "Light's Vigil", nil, "talent" }, { "Blessing of Might", 4, "trainer" } } },
            },
        },
        {
            key = "paladin/bubble", class = "paladin", name = "Bubble: Divine Protection or Shield", button = "Bubble",
            races = { }, level = 6, trees = { "any" },
            use = "leveling, dungeons",
            about = "Emergency: Divine Protection, then Divine Shield from 34. Heal yourself while it lasts.",
            body = "#showtooltip Divine Protection\
/cast Divine Protection",
            spells = { { "Divine Protection", 6, "trainer" } },
            steps = {
                { level = 34, body = "#showtooltip Divine Shield\
/cast Divine Shield",
                    spells = { { "Divine Shield", 34, "trainer" } } },
            },
        },
        {
            key = "paladin/bulwark", class = "paladin", name = "Bulwark (Divine Protection until 32)", button = "Bulwark",
            races = { }, level = 6, trees = { "protection" },
            use = "leveling, dungeons",
            about = "Emergency: Divine Protection, then Templar's Bulwark (a talent), a shield that absorbs as much damage as your full health for 8 seconds.",
            body = "#showtooltip Divine Protection\
/cast Divine Protection",
            spells = { { "Divine Protection", 6, "trainer" } },
            steps = {
                { level = 20, body = "#showtooltip Templar's Bulwark\
/cast Templar's Bulwark",
                    spells = { { "Templar's Bulwark", nil, "talent" } } },
            },
        },
        {
            key = "paladin/cleanse", class = "paladin", name = "Cleanse (target or you)", button = "Cleanse",
            races = { }, level = 8, trees = { "any" },
            use = "leveling, dungeons",
            about = "Purify, then Cleanse from 42 (magic too): on the friend you selected, else whoever your enemy is attacking, else you.",
            body = "#showtooltip Purify\
/cast [help,nodead][@targettarget,help,nodead][@player] Purify",
            spells = { { "Purify", 8, "trainer" } },
            steps = {
                { level = 42, body = "#showtooltip Cleanse\
/cast [help,nodead][@targettarget,help,nodead][@player] Cleanse",
                    spells = { { "Cleanse", 42, "trainer" } } },
            },
        },
        {
            key = "paladin/exorcism-then-holy-shock", class = "paladin", name = "Exorcism, then Holy Shock", button = "Shock",
            races = { }, level = 20, trees = { "holy" },
            use = "leveling, dungeons",
            about = "Exorcism on Undead and Demons until you take Holy Shock at 42; then an instant heal on your friend, the enemy's target, or you.",
            body = "#showtooltip Exorcism\
/cast Exorcism",
            spells = { { "Exorcism", 20, "trainer" } },
            steps = {
                { level = 42, body = "#showtooltip Holy Shock\
/cast [help,nodead][@targettarget,help,nodead][@player] Holy Shock",
                    spells = { { "Holy Shock", nil, "talent" } } },
            },
        },
        {
            key = "paladin/flash-of-light", class = "paladin", name = "Flash of Light (target or you)", button = "Flash of Light",
            races = { }, level = 20, trees = { "any" },
            use = "leveling, dungeons",
            about = "Fast, cheap heal on the friend you selected; with an enemy selected, on whoever it's attacking; else you.",
            body = "#showtooltip Flash of Light\
/cast [help,nodead][@targettarget,help,nodead][@player] Flash of Light",
            spells = { { "Flash of Light", 20, "trainer" } },
        },
        {
            key = "paladin/holy-light", class = "paladin", name = "Holy Light (target or you)", button = "Holy Light",
            races = { }, level = 1, trees = { "any" },
            use = "leveling, dungeons",
            about = "Holy Light on the friend you selected; with an enemy selected, on whoever it's attacking; else you.",
            body = "#showtooltip Holy Light\
/cast [help,nodead][@targettarget,help,nodead][@player] Holy Light",
            spells = { { "Holy Light", 1, "trainer" } },
        },
        {
            key = "paladin/seal-of-light-then-wisdom", class = "paladin", name = "Seal of Light, then Seal of Wisdom", button = "Light Wisdom",
            races = { }, level = 30, trees = { "holy" },
            use = "leveling, dungeons",
            about = "Seal of Light heals you as you hit. From 38, Seal of Wisdom: mana as you hit, and judged, mana for everyone hitting that enemy.",
            body = "#showtooltip\
/cast Seal of Light",
            spells = { { "Seal of Light", 30, "trainer" } },
            steps = {
                { level = 38, body = "#showtooltip\
/cast Seal of Wisdom",
                    spells = { { "Seal of Wisdom", 38, "trainer" } } },
            },
        },
        {
            key = "paladin/solo-main", class = "paladin", name = "Solo main button", button = "Solo Main",
            races = { }, level = 6, trees = { "any" },
            use = "leveling",
            about = "Spam it in melee: Holy Strike and Judgement whenever they're ready. Judgement needs a seal up, and no longer uses it up.",
            body = "#showtooltip\
/startattack\
/cast Holy Strike\
/cast Judgement",
            spells = { { "Holy Strike", 6, "trainer" }, { "Judgement", 4, "trainer" } },
        },
        {
            key = "paladin/tank-main", class = "paladin", name = "Tank main button", button = "Tank Main",
            races = { }, level = 6, trees = { "protection" },
            use = "leveling, dungeons",
            about = "Spam it in melee: Holy Strike, and Judgement with a seal up. Once you have Holy Shield (a talent), that comes first.",
            body = "#showtooltip\
/startattack\
/cast Holy Strike\
/cast Judgement",
            spells = { { "Holy Strike", 6, "trainer" }, { "Judgement", 4, "trainer" } },
            steps = {
                { level = 30, body = "#showtooltip\
/startattack\
/cast Holy Shield\
/cast Holy Strike\
/cast Judgement",
                    spells = { { "Holy Shield", nil, "talent" }, { "Holy Strike", 6, "trainer" }, { "Judgement", 4, "trainer" } } },
            },
        },
        {
            key = "priest/buffs", class = "priest", name = "Buffs: Fortitude or Inner Fire", button = "Buffs",
            races = { }, level = 12, trees = { "any" },
            use = "leveling, dungeons",
            about = "Fortitude on the friend you selected (select yourself for yours); with no friend selected, Inner Fire on you.",
            body = "#showtooltip\
/cast [help,nodead] Power Word: Fortitude; [@player] Inner Fire",
            spells = { { "Power Word: Fortitude", 1, "trainer" }, { "Inner Fire", 12, "trainer" } },
        },
        {
            key = "priest/cure-disease", class = "priest", name = "Cure Disease (target or you)", button = "Cure Disease",
            races = { }, level = 14, trees = { "any" },
            use = "dungeons",
            about = "Cures a disease on the friend you selected, else on whoever your enemy is attacking, else on you. Abolish Disease at 32.",
            body = "#showtooltip Cure Disease\
/cast [help,nodead][@targettarget,help,nodead][@player] Cure Disease",
            spells = { { "Cure Disease", 14, "trainer" } },
            steps = {
                { level = 32, body = "#showtooltip Abolish Disease\
/cast [help,nodead][@targettarget,help,nodead][@player] Abolish Disease",
                    spells = { { "Abolish Disease", 32, "trainer" } } },
            },
        },
        {
            key = "priest/cure-disease-then-prayer-of-healing", class = "priest", name = "Cure Disease, then Prayer of Healing", button = "Group Heal",
            races = { }, level = 14, trees = { "discipline", "holy" },
            use = "dungeons",
            about = "Cure Disease; from 30, Prayer of Healing on the party of your friend, your enemy's target or you, when most are low.",
            body = "#showtooltip Cure Disease\
/cast [help,nodead][@targettarget,help,nodead][@player] Cure Disease",
            spells = { { "Cure Disease", 14, "trainer" } },
            steps = {
                { level = 30, body = "#showtooltip Prayer of Healing\
/cast [help,nodead][@targettarget,help,nodead][@player] Prayer of Healing",
                    spells = { { "Prayer of Healing", 30, "trainer" } } },
            },
        },
        {
            key = "priest/disc-solo-main", class = "priest", name = "Discipline solo main button", button = "Disc Main",
            races = { }, level = 10, trees = { "discipline" },
            use = "leveling",
            about = "Press until your wand starts, then stop. From 30, Penance opens, then Shadow Word: Pain; from 41, Holy Fire, Penance and two Smites.",
            body = "#showtooltip\
/castsequence reset=target/combat Mind Blast, Shadow Word: Pain, Smite, !Shoot, !Shoot, !Shoot, !Shoot",
            spells = { { "Mind Blast", 10, "trainer" }, { "Shadow Word: Pain", 4, "trainer" }, { "Smite", 1, "default" }, { "Shoot", 1, "default" } },
            steps = {
                { level = 20, body = "#showtooltip\
/castsequence reset=target/combat Holy Fire, Shadow Word: Pain, Smite, !Shoot, !Shoot, !Shoot, !Shoot",
                    spells = { { "Holy Fire", 20, "trainer" }, { "Shadow Word: Pain", 4, "trainer" }, { "Smite", 1, "default" }, { "Shoot", 1, "default" } } },
                { level = 30, body = "#showtooltip\
/cast [harm,nodead,nochanneling] Penance\
/castsequence [nochanneling] reset=target/combat Shadow Word: Pain, !Shoot, !Shoot, !Shoot, !Shoot",
                    spells = { { "Penance", nil, "talent" }, { "Shadow Word: Pain", 4, "trainer" }, { "Shoot", 1, "default" } } },
                { level = 41, body = "#showtooltip\
/cast [nocombat,harm,nodead] Holy Fire\
/cast [harm,nodead,nochanneling] Penance\
/castsequence [nochanneling] reset=target/combat Smite, Smite, !Shoot, !Shoot, !Shoot, !Shoot",
                    spells = { { "Holy Fire", 20, "trainer" }, { "Penance", nil, "talent" }, { "Smite", 1, "default" }, { "Shoot", 1, "default" } } },
            },
        },
        {
            key = "priest/dispel-magic", class = "priest", name = "Dispel Magic (target or you)", button = "Dispel",
            races = { }, level = 18, trees = { "any" },
            use = "dungeons",
            about = "Removes a magic debuff from the friend you selected; with an enemy selected, from whoever it's attacking; else from you.",
            body = "#showtooltip Dispel Magic\
/cast [help,nodead][@targettarget,help,nodead][@player] Dispel Magic",
            spells = { { "Dispel Magic", 18, "trainer" } },
        },
        {
            key = "priest/heal", class = "priest", name = "Heal (target or you)", button = "Heal",
            races = { }, level = 16, trees = { "any" },
            use = "leveling, dungeons",
            about = "Your main heal from 16, on the friend you selected; with an enemy selected, on whoever it's attacking; else you.",
            body = "#showtooltip Heal\
/cast [help,nodead][@targettarget,help,nodead][@player] Heal",
            spells = { { "Heal", 16, "trainer" } },
        },
        {
            key = "priest/mind-blast-then-penance", class = "priest", name = "Mind Blast, then Penance", button = "Blast Penance",
            races = { }, level = 10, trees = { "discipline" },
            use = "leveling",
            about = "Mind Blast, then Penance from about 30: hits the enemy you selected for 2 seconds, or heals you with no enemy selected.",
            body = "#showtooltip\
/cast Mind Blast",
            spells = { { "Mind Blast", 10, "trainer" } },
            steps = {
                { level = 30, body = "#showtooltip\
/cast [harm,nodead][@player] Penance",
                    spells = { { "Penance", nil, "talent" } } },
            },
        },
        {
            key = "priest/mouseover-pain", class = "priest", name = "Mouseover Shadow Word: Pain", button = "Mouseover SWP",
            races = { }, level = 4, trees = { "any" },
            use = "leveling, dungeons",
            about = "Shadow Word: Pain on the enemy under your mouse, or on your target.",
            body = "#showtooltip Shadow Word: Pain\
/cast [@mouseover,harm,nodead][] Shadow Word: Pain",
            spells = { { "Shadow Word: Pain", 4, "trainer" } },
        },
        {
            key = "priest/mouseover-renew", class = "priest", name = "Renew (target or you)", button = "Renew",
            races = { }, level = 8, trees = { "any" },
            use = "leveling, dungeons",
            about = "Renew on the friend you selected; with an enemy selected, on whoever it's attacking; else you.",
            body = "#showtooltip Renew\
/cast [help,nodead][@targettarget,help,nodead][@player] Renew",
            spells = { { "Renew", 8, "trainer" } },
        },
        {
            key = "priest/mouseover-shield", class = "priest", name = "Power Word: Shield (target or you)", button = "Shield",
            races = { }, level = 6, trees = { "any" },
            use = "leveling, dungeons",
            about = "Shields the friend you selected; with an enemy selected, whoever it's attacking; else you.",
            body = "#showtooltip Power Word: Shield\
/cast [help,nodead][@targettarget,help,nodead][@player] Power Word: Shield",
            spells = { { "Power Word: Shield", 6, "trainer" } },
        },
        {
            key = "priest/prayer-of-healing", class = "priest", name = "Prayer of Healing (target or you)", button = "Prayer Heal",
            races = { }, level = 30, trees = { "any" },
            use = "dungeons",
            about = "Heals the party of the friend you selected, else of whoever your enemy is attacking, else yours.",
            body = "#showtooltip Prayer of Healing\
/cast [help,nodead][@targettarget,help,nodead][@player] Prayer of Healing",
            spells = { { "Prayer of Healing", 30, "trainer" } },
        },
        {
            key = "priest/quick-heal", class = "priest", name = "Quick heal (target or you)", button = "Quick Heal",
            races = { }, level = 1, trees = { "any" },
            use = "leveling, dungeons",
            about = "Lesser Heal, then Flash Heal from 20: on the friend you selected, else whoever your enemy is attacking, else you.",
            body = "#showtooltip Lesser Heal\
/cast [help,nodead][@targettarget,help,nodead][@player] Lesser Heal",
            spells = { { "Lesser Heal", 1, "default" } },
            steps = {
                { level = 20, body = "#showtooltip Flash Heal\
/cast [help,nodead][@targettarget,help,nodead][@player] Flash Heal",
                    spells = { { "Flash Heal", 20, "trainer" } } },
            },
        },
        {
            key = "priest/renew-then-greater-heal", class = "priest", name = "Renew, then Greater Heal", button = "Renew Greater",
            races = { }, level = 8, trees = { "holy" },
            use = "dungeons",
            about = "Renew until Greater Heal at 40, then an Update to it: your big, slow heal. On your friend, else your enemy's target, else you.",
            body = "#showtooltip Renew\
/cast [help,nodead][@targettarget,help,nodead][@player] Renew",
            spells = { { "Renew", 8, "trainer" } },
            steps = {
                { level = 40, body = "#showtooltip Greater Heal\
/cast [help,nodead][@targettarget,help,nodead][@player] Greater Heal",
                    spells = { { "Greater Heal", 40, "trainer" } } },
            },
        },
        {
            key = "priest/renew-then-penance", class = "priest", name = "Renew, then Penance", button = "Renew Penance",
            races = { }, level = 8, trees = { "discipline" },
            use = "leveling, dungeons",
            about = "Renew, then Penance from about 30: let its 2 seconds finish before the next heal. On your friend, else your enemy's target, else you.",
            body = "#showtooltip Renew\
/cast [help,nodead][@targettarget,help,nodead][@player] Renew",
            spells = { { "Renew", 8, "trainer" } },
            steps = {
                { level = 30, body = "#showtooltip Penance\
/cast [help,nodead][@targettarget,help,nodead][@player] Penance",
                    spells = { { "Penance", nil, "talent" } } },
            },
        },
        {
            key = "priest/renew-then-prayer-of-mending", class = "priest", name = "Renew, then Prayer of Mending", button = "Tank Heal",
            races = { }, level = 8, trees = { "holy" },
            use = "dungeons",
            about = "Renew until you take Prayer of Mending (a Holy talent, about 43), then an Update to it. On your friend, else your enemy's target, else you.",
            body = "#showtooltip Renew\
/cast [help,nodead][@targettarget,help,nodead][@player] Renew",
            spells = { { "Renew", 8, "trainer" } },
            steps = {
                { level = 43, body = "#showtooltip Prayer of Mending\
/cast [help,nodead][@targettarget,help,nodead][@player] Prayer of Mending",
                    spells = { { "Prayer of Mending", nil, "talent" } } },
            },
        },
        {
            key = "priest/renew-then-vampiric-embrace", class = "priest", name = "Renew, then Vampiric Embrace", button = "Vamp Embrace",
            races = { }, level = 8, trees = { "shadow" },
            use = "leveling, dungeons",
            about = "Renew until you take Vampiric Embrace (about 30): for 30 seconds, your Shadow damage to that enemy heals you and your party.",
            body = "#showtooltip Renew\
/cast [help,nodead][@targettarget,help,nodead][@player] Renew",
            spells = { { "Renew", 8, "trainer" } },
            steps = {
                { level = 30, body = "#showtooltip\
/cast Vampiric Embrace",
                    spells = { { "Vampiric Embrace", nil, "talent" } } },
            },
        },
        {
            key = "priest/shadow-solo-main", class = "priest", name = "Shadow solo main button", button = "Shadow Main",
            races = { }, level = 10, trees = { "shadow" },
            use = "leveling",
            about = "Press until your wand starts, then stop: Mind Blast, Shadow Word: Pain, Smite, wand. Smite drops out at 22, when Mind Flay takes its key.",
            body = "#showtooltip\
/castsequence reset=target/combat Mind Blast, Shadow Word: Pain, Smite, !Shoot, !Shoot, !Shoot, !Shoot",
            spells = { { "Mind Blast", 10, "trainer" }, { "Shadow Word: Pain", 4, "trainer" }, { "Smite", 1, "default" }, { "Shoot", 1, "default" } },
            steps = {
                { level = 22, body = "#showtooltip\
/castsequence reset=target/combat Mind Blast, Shadow Word: Pain, !Shoot, !Shoot, !Shoot, !Shoot",
                    spells = { { "Mind Blast", 10, "trainer" }, { "Shadow Word: Pain", 4, "trainer" }, { "Shoot", 1, "default" } } },
            },
        },
        {
            key = "priest/smite-then-mind-flay", class = "priest", name = "Smite, then Mind Flay", button = "Flay",
            races = { }, level = 1, trees = { "shadow" },
            use = "leveling",
            about = "Smite until you take Mind Flay (a Shadow talent, about 22), then an Update to it: your filler, which also slows the mob by half.",
            body = "#showtooltip\
/cast Smite",
            spells = { { "Smite", 1, "default" } },
            steps = {
                { level = 22, body = "#showtooltip\
/cast [nochanneling] Mind Flay",
                    spells = { { "Mind Flay", nil, "talent" } } },
            },
        },
        {
            key = "priest/solo-main", class = "priest", name = "Solo main button", button = "Solo Main",
            races = { }, level = 10, trees = { "any" },
            use = "leveling",
            about = "Press until your wand starts, then stop: Mind Blast, Shadow Word: Pain, Smite, wand. Holy Fire opens from 20.",
            body = "#showtooltip\
/castsequence reset=target/combat Mind Blast, Shadow Word: Pain, Smite, !Shoot, !Shoot, !Shoot, !Shoot",
            spells = { { "Mind Blast", 10, "trainer" }, { "Shadow Word: Pain", 4, "trainer" }, { "Smite", 1, "default" }, { "Shoot", 1, "default" } },
            steps = {
                { level = 20, body = "#showtooltip\
/castsequence reset=target/combat Holy Fire, Shadow Word: Pain, Smite, !Shoot, !Shoot, !Shoot, !Shoot",
                    spells = { { "Holy Fire", 20, "trainer" }, { "Shadow Word: Pain", 4, "trainer" }, { "Smite", 1, "default" }, { "Shoot", 1, "default" } } },
            },
        },
        {
            key = "rogue/blade-flurry", class = "rogue", name = "Blade Flurry, with Adrenaline Rush", button = "Flurry Rush",
            races = { }, level = 32, trees = { "combat" },
            use = "leveling, dungeons",
            about = "Blade Flurry (a talent): hit a second enemy for 15 seconds. From 42 Adrenaline Rush joins it. Not next to a sapped one.",
            body = "#showtooltip\
/cast Blade Flurry",
            spells = { { "Blade Flurry", nil, "talent" } },
            steps = {
                { level = 42, body = "#showtooltip Blade Flurry\
/cast Adrenaline Rush\
/cast Blade Flurry",
                    spells = { { "Blade Flurry", nil, "talent" }, { "Adrenaline Rush", nil, "talent" } } },
            },
        },
        {
            key = "rogue/cold-blood-eviscerate", class = "rogue", name = "Cold Blood and Eviscerate", button = "Eviscerate",
            races = { }, level = 1, trees = { "assassination" },
            use = "leveling, dungeons",
            about = "Eviscerate. From 25 it uses Cold Blood (a talent) first when that's ready, so the hit always crits: best at 5 combo points.",
            body = "#showtooltip Eviscerate\
/cast Eviscerate",
            spells = { { "Eviscerate", 1, "trainer" } },
            steps = {
                { level = 25, body = "#showtooltip Eviscerate\
/cast Cold Blood\
/cast Eviscerate",
                    spells = { { "Eviscerate", 1, "trainer" }, { "Cold Blood", nil, "talent" } } },
            },
        },
        {
            key = "rogue/gouge-then-ghostly", class = "rogue", name = "Gouge, then Ghostly Strike and Garrote", button = "Ghost Garrote",
            races = { }, level = 6, trees = { "subtlety" },
            use = "dungeons",
            about = "Gouge. From 29, Ghostly Strike (a talent), and a second press within 7 seconds is Garrote, even out of Stealth.",
            body = "#showtooltip\
/cast Gouge",
            spells = { { "Gouge", 6, "trainer" } },
            steps = {
                { level = 29, body = "#showtooltip\
/cast Ghostly Strike\
/cast Garrote",
                    spells = { { "Ghostly Strike", nil, "talent" }, { "Garrote", 14, "trainer" } } },
            },
        },
        {
            key = "rogue/opener", class = "rogue", name = "Opener from Stealth", button = "Opener",
            races = { }, level = 1, trees = { "any" },
            use = "leveling",
            about = "Your opener from Stealth: Sinister Strike, then Cheap Shot from 26 (a 4-second stun and 2 combo points).",
            body = "#showtooltip Sinister Strike\
/cast Sinister Strike",
            spells = { { "Sinister Strike", 1, "trainer" } },
            steps = {
                { level = 26, body = "#showtooltip Cheap Shot\
/cast Cheap Shot",
                    spells = { { "Cheap Shot", 26, "trainer" } } },
            },
        },
        {
            key = "rogue/pick-pocket-cheap-shot", class = "rogue", name = "Pick Pocket and Cheap Shot", button = "Pick Cheap",
            races = { }, level = 4, trees = { "any" },
            use = "leveling",
            about = "On a humanoid, from Stealth: Pick Pocket, and from 26 Cheap Shot on the same press. On anything else, use your opener.",
            body = "#showtooltip Pick Pocket\
/cast Pick Pocket",
            spells = { { "Pick Pocket", 4, "trainer" } },
            steps = {
                { level = 26, body = "#showtooltip Cheap Shot\
/cast Pick Pocket\
/cast Cheap Shot",
                    spells = { { "Cheap Shot", 26, "trainer" }, { "Pick Pocket", 4, "trainer" } } },
            },
        },
        {
            key = "rogue/pick-pocket-then-premeditation", class = "rogue", name = "Pick Pocket, then Premeditation", button = "Premed",
            races = { }, level = 4, trees = { "subtlety" },
            use = "leveling",
            about = "Pick Pocket until you take Premeditation (about 27): 2 free combo points just before you open, every 2 minutes.",
            body = "#showtooltip\
/cast Pick Pocket",
            spells = { { "Pick Pocket", 4, "trainer" } },
            steps = {
                { level = 27, body = "#showtooltip\
/cast Premeditation",
                    spells = { { "Premeditation", nil, "talent" } } },
            },
        },
        {
            key = "rogue/sinister-strike-then-hemorrhage", class = "rogue", name = "Sinister Strike, then Hemorrhage", button = "SS Hemo",
            races = { }, level = 1, trees = { "subtlety" },
            use = "leveling",
            about = "Your builder: Sinister Strike, then Hemorrhage once you take it (a Subtlety talent, about 34), as an Update on the same key.",
            body = "#showtooltip\
/cast Sinister Strike",
            spells = { { "Sinister Strike", 1, "trainer" } },
            steps = {
                { level = 34, body = "#showtooltip\
/cast Hemorrhage",
                    spells = { { "Hemorrhage", nil, "talent" } } },
            },
        },
        {
            key = "rogue/sinister-strike-then-mutilate", class = "rogue", name = "Sinister Strike, then Mutilate", button = "SS Mutilate",
            races = { }, level = 1, trees = { "assassination" },
            use = "leveling",
            about = "Your builder: Sinister Strike, then Mutilate once you take it (an Assassination talent, about 40), as an Update on the same key.",
            body = "#showtooltip\
/cast Sinister Strike",
            spells = { { "Sinister Strike", 1, "trainer" } },
            steps = {
                { level = 40, body = "#showtooltip\
/cast Mutilate",
                    spells = { { "Mutilate", nil, "talent" } } },
            },
        },
        {
            key = "rogue/slice-then-death-mark", class = "rogue", name = "Slice and Dice, then Death Mark", button = "Slice Mark",
            races = { }, level = 10, trees = { "subtlety" },
            use = "leveling",
            about = "Slice and Dice until you take Death Mark (about 44): it stores part of your damage for 6 seconds, then deals it.",
            body = "#showtooltip\
/cast Slice and Dice",
            spells = { { "Slice and Dice", 10, "trainer" } },
            steps = {
                { level = 44, body = "#showtooltip\
/cast Death Mark",
                    spells = { { "Death Mark", nil, "talent" } } },
            },
        },
        {
            key = "rogue/stealth", class = "rogue", name = "Stealth that stays on", button = "Stealth",
            races = { }, level = 1, trees = { "any" },
            use = "any",
            about = "Start every fight from Stealth with full Energy. A second press doesn't drop it.",
            body = "#showtooltip\
/cast [nostealth] Stealth",
            spells = { { "Stealth", 1, "trainer" } },
        },
        {
            key = "rogue/stealth-or-riposte", class = "rogue", name = "Stealth, or Riposte in combat", button = "Stealth Riposte",
            races = { }, level = 1, trees = { "combat" },
            use = "leveling, dungeons",
            about = "Stealth out of combat. In a fight, from 22: Riposte (a talent), when it lights up after you parry a hit.",
            body = "#showtooltip\
/cast [nostealth] Stealth",
            spells = { { "Stealth", 1, "trainer" } },
            steps = {
                { level = 22, body = "#showtooltip\
/cast [combat,nostealth] Riposte; [nostealth] Stealth",
                    spells = { { "Riposte", nil, "talent" }, { "Stealth", 1, "trainer" } } },
            },
        },
        {
            key = "rogue/stealth-or-rupture", class = "rogue", name = "Stealth, or Rupture in combat", button = "Stealth Rupture",
            races = { }, level = 1, trees = { "subtlety" },
            use = "leveling",
            about = "Stealth out of combat. In a fight, from 26: Rupture, a bleed that spends combo points; use it on a mob that will live a while.",
            body = "#showtooltip\
/cast [nostealth] Stealth",
            spells = { { "Stealth", 1, "trainer" } },
            steps = {
                { level = 26, body = "#showtooltip\
/cast [combat,nostealth] Rupture; [nostealth] Stealth",
                    spells = { { "Rupture", 20, "trainer" }, { "Stealth", 1, "trainer" } } },
            },
        },
        {
            key = "shaman/bolt-main", class = "shaman", name = "Bolt main (Elemental)", button = "Bolt Main",
            races = { }, level = 4, trees = { "elemental" },
            use = "leveling, dungeons",
            about = "Solo Main's Lightning Bolt and Earth Shock until 38; then Lightning Bolt alone, with Lightning Mastery first when it's ready (about 48).",
            body = "#showtooltip\
/startattack\
/cast [nocombat] Lightning Bolt; Earth Shock",
            spells = { { "Lightning Bolt", 1, "default" }, { "Earth Shock", 4, "trainer" } },
            steps = {
                { level = 38, body = "#showtooltip Lightning Bolt\
/cast Lightning Bolt",
                    spells = { { "Lightning Bolt", 1, "default" } } },
                { level = 48, body = "#showtooltip Lightning Bolt\
/cast Lightning Mastery\
/cast Lightning Bolt",
                    spells = { { "Lightning Bolt", 1, "default" }, { "Lightning Mastery", nil, "talent" } } },
            },
        },
        {
            key = "shaman/chain-heal", class = "shaman", name = "Chain Heal (target or you)", button = "Chain Heal",
            races = { }, level = 40, trees = { "restoration" },
            use = "dungeons",
            about = "From 40, your group heal: on your friend, else your enemy's target, else you; it jumps to 2 more.",
            body = "#showtooltip Chain Heal\
/cast [help,nodead][@targettarget,help,nodead][@player] Chain Heal",
            spells = { { "Chain Heal", 40, "trainer" } },
        },
        {
            key = "shaman/flametongue-or-fire-nova", class = "shaman", name = "Flametongue, or Fire Nova in combat", button = "Flame Nova",
            races = { }, level = 1, trees = { "elemental" },
            use = "leveling, dungeons",
            about = "Your weapon's imbue: Rockbiter, then Flametongue from 10. In a fight from 12: Fire Nova, with a Fire totem down.",
            body = "#showtooltip Rockbiter Weapon\
/cast Rockbiter Weapon",
            spells = { { "Rockbiter Weapon", 1, "trainer" } },
            steps = {
                { level = 10, body = "#showtooltip Flametongue Weapon\
/cast Flametongue Weapon",
                    spells = { { "Flametongue Weapon", 10, "trainer" } } },
                { level = 12, body = "#showtooltip\
/cast [combat] Fire Nova; Flametongue Weapon",
                    spells = { { "Fire Nova", 12, "trainer" }, { "Flametongue Weapon", 10, "trainer" } } },
            },
        },
        {
            key = "shaman/frost-shock-then-farseer", class = "shaman", name = "Frost Shock, then Rage of the Farseer", button = "Shock Rage",
            races = { }, level = 20, trees = { "enhancement" },
            use = "dungeons",
            about = "Frost Shock slows a runner. At 40 an Update makes it Rage of the Farseer (a talent): you attack 30% faster for 25 seconds.",
            body = "#showtooltip\
/cast Frost Shock",
            spells = { { "Frost Shock", 20, "trainer" } },
            steps = {
                { level = 40, body = "#showtooltip\
/cast Rage of the Farseer",
                    spells = { { "Rage of the Farseer", nil, "talent" } } },
            },
        },
        {
            key = "shaman/ghost-wolf", class = "shaman", name = "Ghost Wolf that stays on", button = "Ghost Wolf",
            races = { }, level = 20, trees = { "any" },
            use = "leveling",
            about = "Run faster between fights. A second press doesn't turn you back.",
            body = "#showtooltip\
/cast [noform] Ghost Wolf",
            spells = { { "Ghost Wolf", 20, "trainer" } },
        },
        {
            key = "shaman/imbue-or-fire-nova", class = "shaman", name = "Weapon imbue, or Fire Nova in combat", button = "Weapon Nova",
            races = { }, level = 1, trees = { "enhancement" },
            use = "leveling, dungeons",
            about = "Your weapon's imbue: Rockbiter, Flametongue from 10, Windfury from 30. In a fight from 12: Fire Nova, with a Fire totem down.",
            body = "#showtooltip Rockbiter Weapon\
/cast Rockbiter Weapon",
            spells = { { "Rockbiter Weapon", 1, "trainer" } },
            steps = {
                { level = 10, body = "#showtooltip Flametongue Weapon\
/cast Flametongue Weapon",
                    spells = { { "Flametongue Weapon", 10, "trainer" } } },
                { level = 12, body = "#showtooltip\
/cast [combat] Fire Nova; Flametongue Weapon",
                    spells = { { "Fire Nova", 12, "trainer" }, { "Flametongue Weapon", 10, "trainer" } } },
                { level = 30, body = "#showtooltip\
/cast [combat] Fire Nova; Windfury Weapon",
                    spells = { { "Fire Nova", 12, "trainer" }, { "Windfury Weapon", 30, "trainer" } } },
            },
        },
        {
            key = "shaman/imbue-then-swift-heal", class = "shaman", name = "Weapon imbue, or Nature's Swiftness", button = "Swift Heal",
            races = { }, level = 1, trees = { "restoration" },
            use = "leveling, dungeons",
            about = "Weapon imbue. From 30, in combat: Nature's Swiftness when it's ready, then Healing Wave on your friend, enemy's target or you.",
            body = "#showtooltip Rockbiter Weapon\
/cast Rockbiter Weapon",
            spells = { { "Rockbiter Weapon", 1, "trainer" } },
            steps = {
                { level = 10, body = "#showtooltip Flametongue Weapon\
/cast Flametongue Weapon",
                    spells = { { "Flametongue Weapon", 10, "trainer" } } },
                { level = 30, body = "#showtooltip\
/cast [combat] Nature's Swiftness\
/cast [nocombat] Flametongue Weapon; [help,nodead][@targettarget,help,nodead][@player] Healing Wave",
                    spells = { { "Nature's Swiftness", nil, "talent" }, { "Flametongue Weapon", 10, "trainer" }, { "Healing Wave", 1, "default" } } },
            },
        },
        {
            key = "shaman/interrupt-earth-shock", class = "shaman", name = "Interrupt with Earth Shock", button = "Interrupt",
            races = { }, level = 4, trees = { "any" },
            use = "leveling, dungeons",
            about = "Stops your own cast and Earth Shocks your target to interrupt it.",
            body = "#showtooltip Earth Shock\
/stopcasting\
/cast Earth Shock",
            spells = { { "Earth Shock", 4, "trainer" } },
        },
        {
            key = "shaman/interrupt-then-bolt", class = "shaman", name = "Interrupt, then Maelstrom Bolt", button = "Shock Bolt",
            races = { }, level = 4, trees = { "enhancement" },
            use = "dungeons",
            about = "Earth Shock to stop a spell. From 39, with Maelstrom Weapon: Lightning Bolt, for when you have 5 stacks. Solo Main then stops spells.",
            body = "#showtooltip Earth Shock\
/stopcasting\
/cast Earth Shock",
            spells = { { "Earth Shock", 4, "trainer" } },
            steps = {
                { level = 39, body = "#showtooltip\
/cast Lightning Bolt",
                    spells = { { "Lightning Bolt", 1, "default" } } },
            },
        },
        {
            key = "shaman/lightning-then-water-shield", class = "shaman", name = "Lightning Shield, then Water Shield", button = "Shield",
            races = { }, level = 8, trees = { "restoration" },
            use = "leveling, dungeons",
            about = "Lightning Shield until you take Water Shield (a Restoration talent, about 20); then an Update to it: mana back when you're hit or crit.",
            body = "#showtooltip\
/cast Lightning Shield",
            spells = { { "Lightning Shield", 8, "trainer" } },
            steps = {
                { level = 20, body = "#showtooltip\
/cast Water Shield",
                    spells = { { "Water Shield", nil, "talent" } } },
            },
        },
        {
            key = "shaman/searing-then-magma", class = "shaman", name = "Searing Totem, then Magma Totem", button = "Fire Totem",
            races = { }, level = 10, trees = { "enhancement" },
            use = "dungeons",
            about = "Searing Totem shoots one enemy. From 26 it's Magma Totem: it burns all within 8 yards for 20 seconds, so drop it next to them.",
            body = "#showtooltip\
/cast Searing Totem",
            spells = { { "Searing Totem", 10, "quest" } },
            steps = {
                { level = 26, body = "#showtooltip\
/cast Magma Totem",
                    spells = { { "Magma Totem", 26, "trainer" } } },
            },
        },
        {
            key = "shaman/shock-then-riptide", class = "shaman", name = "Flame Shock, then Riptide", button = "Shock Riptide",
            races = { }, level = 10, trees = { "restoration" },
            use = "leveling, dungeons",
            about = "Flame Shock until Riptide (a Restoration talent, 40); then an Update: Riptide on your friend, else your enemy's target, else you.",
            body = "#showtooltip\
/cast Flame Shock",
            spells = { { "Flame Shock", 10, "trainer" } },
            steps = {
                { level = 40, body = "#showtooltip Riptide\
/cast [help,nodead][@targettarget,help,nodead][@player] Riptide",
                    spells = { { "Riptide", nil, "talent" } } },
            },
        },
        {
            key = "shaman/smart-healing-wave", class = "shaman", name = "Healing Wave (target or you)", button = "Healing Wave",
            races = { }, level = 1, trees = { "any" },
            use = "leveling, dungeons",
            about = "Healing Wave on the friend you selected; with an enemy selected, on whoever it's attacking; else you.",
            body = "#showtooltip Healing Wave\
/cast [help,nodead][@targettarget,help,nodead][@player] Healing Wave",
            spells = { { "Healing Wave", 1, "default" } },
        },
        {
            key = "shaman/solo-main", class = "shaman", name = "Solo main button", button = "Solo Main",
            races = { }, level = 4, trees = { "any" },
            use = "leveling",
            about = "Out of combat, Lightning Bolt to pull; in combat, Earth Shock. Skip Earth Shock when mana is short.",
            body = "#showtooltip\
/startattack\
/cast [nocombat] Lightning Bolt; Earth Shock",
            spells = { { "Lightning Bolt", 1, "default" }, { "Earth Shock", 4, "trainer" } },
        },
        {
            key = "shaman/weapon-imbue", class = "shaman", name = "Weapon imbue", button = "Weapon",
            races = { }, level = 1, trees = { "any" },
            use = "leveling, dungeons",
            about = "Your weapon's imbue: Rockbiter, Flametongue from 10 (the guides' best all-round), Windfury from 30 (for a slow two-hander).",
            body = "#showtooltip Rockbiter Weapon\
/cast Rockbiter Weapon",
            spells = { { "Rockbiter Weapon", 1, "trainer" } },
            steps = {
                { level = 10, body = "#showtooltip Flametongue Weapon\
/cast Flametongue Weapon",
                    spells = { { "Flametongue Weapon", 10, "trainer" } } },
                { level = 30, body = "#showtooltip Windfury Weapon\
/cast Windfury Weapon",
                    spells = { { "Windfury Weapon", 30, "trainer" } } },
            },
        },
        {
            key = "shaman/wolf-or-mana-tide", class = "shaman", name = "Ghost Wolf, or Mana Tide in combat", button = "Wolf Tide",
            races = { }, level = 20, trees = { "restoration" },
            use = "leveling, dungeons",
            about = "Ghost Wolf out of combat. In combat from 25: Mana Tide Totem (a talent), mana for your party every 5 minutes.",
            body = "#showtooltip\
/cast [noform] Ghost Wolf",
            spells = { { "Ghost Wolf", 20, "trainer" } },
            steps = {
                { level = 25, body = "#showtooltip\
/cast [combat] Mana Tide Totem; [noform] Ghost Wolf",
                    spells = { { "Mana Tide Totem", nil, "talent" }, { "Ghost Wolf", 20, "trainer" } } },
            },
        },
        {
            key = "warlock/bane-then-bolts", class = "warlock", name = "Bane of Agony, then Shadow Bolts", button = "Bane Bolts",
            races = { }, level = 8, trees = { "affliction" },
            use = "dungeons",
            about = "Spam it: demon in, Bane of Agony, then 8 Shadow Bolts. By then the Bane has run out, and it starts again. A new target starts it over.",
            body = "#showtooltip\
/petattack\
/castsequence reset=target/combat Bane of Agony, Shadow Bolt, Shadow Bolt, Shadow Bolt, Shadow Bolt, Shadow Bolt, Shadow Bolt, Shadow Bolt, Shadow Bolt",
            spells = { { "Bane of Agony", 8, "trainer" }, { "Shadow Bolt", 1, "default" } },
        },
        {
            key = "warlock/bane-then-incinerate", class = "warlock", name = "Bane of Agony, then Incinerates", button = "Bane Burn",
            races = { }, level = 8, trees = { "destruction" },
            use = "dungeons",
            about = "Spam it: demon in, Bane of Agony, then 8 Shadow Bolts, or Incinerates once you take that talent (40). A new target starts it over.",
            body = "#showtooltip\
/petattack\
/castsequence reset=target/combat Bane of Agony, Shadow Bolt, Shadow Bolt, Shadow Bolt, Shadow Bolt, Shadow Bolt, Shadow Bolt, Shadow Bolt, Shadow Bolt",
            spells = { { "Bane of Agony", 8, "trainer" }, { "Shadow Bolt", 1, "default" } },
            steps = {
                { level = 40, body = "#showtooltip\
/petattack\
/castsequence reset=target/combat Bane of Agony, Incinerate, Incinerate, Incinerate, Incinerate, Incinerate, Incinerate, Incinerate, Incinerate",
                    spells = { { "Bane of Agony", 8, "trainer" }, { "Incinerate", nil, "talent" } } },
            },
        },
        {
            key = "warlock/dot-main", class = "warlock", name = "DoT main button", button = "DoT Main",
            races = { }, level = 8, trees = { "affliction", "demonology" },
            use = "leveling",
            about = "First, then again after Corruption (G): demon in, Bane of Agony, wand (stop once it starts). From 30, Drain Life, not the wand.",
            body = "#showtooltip\
/petattack\
/castsequence reset=target/combat Bane of Agony, !Shoot, !Shoot, !Shoot, !Shoot",
            spells = { { "Bane of Agony", 8, "trainer" }, { "Shoot", 1, "default" } },
            steps = {
                { level = 30, body = "#showtooltip\
/petattack\
/castsequence [nochanneling] reset=target/combat Bane of Agony, Drain Life, Drain Life, Drain Life, Drain Life",
                    spells = { { "Bane of Agony", 8, "trainer" }, { "Drain Life", 14, "trainer" } } },
            },
        },
        {
            key = "warlock/funnel-then-shadowburn", class = "warlock", name = "Health Funnel, then Shadowburn", button = "Funnel Burn",
            races = { }, level = 12, trees = { "affliction" },
            use = "dungeons",
            about = "Health Funnel heals your demon. At 50 an Update makes it Shadowburn (a talent): an instant last hit that costs a Soul Shard.",
            body = "#showtooltip\
/cast Health Funnel",
            spells = { { "Health Funnel", 12, "trainer" } },
            steps = {
                { level = 50, body = "#showtooltip\
/cast Shadowburn",
                    spells = { { "Shadowburn", nil, "talent" } } },
            },
        },
        {
            key = "warlock/funnel-then-soul-fire", class = "warlock", name = "Health Funnel, then Soul Fire", button = "Funnel Fire",
            races = { }, level = 12, trees = { "demonology" },
            use = "dungeons",
            about = "Health Funnel heals your demon. From 48 it's Soul Fire, for an enemy under 35% health with Decimation (a talent).",
            body = "#showtooltip\
/cast Health Funnel",
            spells = { { "Health Funnel", 12, "trainer" } },
            steps = {
                { level = 48, body = "#showtooltip\
/cast Soul Fire",
                    spells = { { "Soul Fire", 48, "trainer" } } },
            },
        },
        {
            key = "warlock/mouseover-corruption", class = "warlock", name = "Mouseover Corruption", button = "Mouseover Corr",
            races = { }, level = 4, trees = { "any" },
            use = "leveling, dungeons",
            about = "Corruption on the enemy under your mouse, or on your target.",
            body = "#showtooltip Corruption\
/cast [@mouseover,harm,nodead][] Corruption",
            spells = { { "Corruption", 4, "trainer" } },
        },
        {
            key = "warlock/mouseover-fear", class = "warlock", name = "Mouseover Fear", button = "Mouseover Fear",
            races = { }, level = 8, trees = { "any" },
            use = "leveling, dungeons",
            about = "Stops your cast and Fears the enemy under your mouse, or your target.",
            body = "#showtooltip Fear\
/stopcasting\
/cast [@mouseover,harm,nodead][] Fear",
            spells = { { "Fear", 8, "trainer" } },
        },
        {
            key = "warlock/pet-attack-bolt", class = "warlock", name = "Pet attack and Shadow Bolt", button = "Pet Attack Bolt",
            races = { }, level = 1, trees = { "any" },
            use = "leveling",
            about = "Sends your demon at your target and starts a Shadow Bolt.",
            body = "#showtooltip Shadow Bolt\
/petattack\
/cast Shadow Bolt",
            spells = { { "Shadow Bolt", 1, "default" } },
        },
        {
            key = "warlock/shadow-bolt-then-incinerate", class = "warlock", name = "Shadow Bolt, then Incinerate", button = "Bolt",
            races = { }, level = 1, trees = { "destruction" },
            use = "leveling, dungeons",
            about = "Sends your demon and casts Shadow Bolt; Incinerate once you take it (a Destruction talent, about 40), as an Update on the same key.",
            body = "#showtooltip Shadow Bolt\
/petattack\
/cast Shadow Bolt",
            spells = { { "Shadow Bolt", 1, "default" } },
            steps = {
                { level = 40, body = "#showtooltip Incinerate\
/petattack\
/cast Incinerate",
                    spells = { { "Incinerate", nil, "talent" } } },
            },
        },
        {
            key = "warrior/bloodrage-shout", class = "warrior", name = "Bloodrage and Battle Shout", button = "Bloodrage Shout",
            races = { }, level = 10, trees = { "any" },
            use = "leveling, dungeons",
            about = "Press twice: Bloodrage for rage, then Battle Shout. One press only casts Bloodrage, as its rage comes a moment later.",
            body = "#showtooltip Battle Shout\
/cast Bloodrage\
/cast Battle Shout",
            spells = { { "Battle Shout", 1, "trainer" }, { "Bloodrage", 10, "trainer" } },
        },
        {
            key = "warrior/disarm-then-shield-slam", class = "warrior", name = "Disarm, then Shield Slam", button = "Disarm Slam",
            races = { }, level = 18, trees = { "protection" },
            use = "leveling, dungeons",
            about = "In Defensive Stance, Disarm: an enemy with a weapon hits softer for 10 seconds. At 40 an Update makes it Shield Slam, your big threat hit.",
            body = "#showtooltip\
/cast Disarm",
            spells = { { "Disarm", 18, "trainer" } },
            steps = {
                { level = 40, body = "#showtooltip\
/cast Shield Slam",
                    spells = { { "Shield Slam", nil, "talent" } } },
            },
        },
        {
            key = "warrior/hamstring-then-challenging-shout", class = "warrior", name = "Hamstring, then Challenging Shout", button = "Ham Challenge",
            races = { }, level = 8, trees = { "protection" },
            use = "leveling, dungeons",
            about = "Hamstring slows a runner. From 26, in Defensive Stance: Challenging Shout, every enemy within 10 yards attacks you for 6 seconds.",
            body = "#showtooltip\
/cast Hamstring",
            spells = { { "Hamstring", 8, "trainer" } },
            steps = {
                { level = 26, body = "#showtooltip\
/cast [stance:2] Challenging Shout; Hamstring",
                    spells = { { "Challenging Shout", 26, "trainer" }, { "Hamstring", 8, "trainer" } } },
            },
        },
        {
            key = "warrior/hamstring-then-execute", class = "warrior", name = "Hamstring, then Execute", button = "Ham Execute",
            races = { }, level = 8, trees = { "fury" },
            use = "leveling, dungeons",
            about = "Hamstring slows a runner. From 24, Execute: finish an enemy under 20% health, best when your rage is low.",
            body = "#showtooltip\
/cast Hamstring",
            spells = { { "Hamstring", 8, "trainer" } },
            steps = {
                { level = 24, body = "#showtooltip\
/cast Execute",
                    spells = { { "Execute", 24, "trainer" } } },
            },
        },
        {
            key = "warrior/hamstring-then-slam", class = "warrior", name = "Hamstring, then Slam", button = "Ham Slam",
            races = { }, level = 8, trees = { "arms" },
            use = "leveling, dungeons",
            about = "Hamstring slows a runner. From Improved Slam (an Arms talent, about 39), Slam: a hard hit; stand still for the short cast.",
            body = "#showtooltip\
/cast Hamstring",
            spells = { { "Hamstring", 8, "trainer" } },
            steps = {
                { level = 39, body = "#showtooltip\
/cast Slam",
                    spells = { { "Slam", 20, "trainer" } } },
            },
        },
        {
            key = "warrior/heroic-strike-then-bloodthirst", class = "warrior", name = "Heroic Strike, then Bloodthirst", button = "Fury Strike",
            races = { }, level = 1, trees = { "fury" },
            use = "leveling, dungeons",
            about = "Heroic Strike as a rage dump until you take Bloodthirst (a Fury talent, 40); then an Update makes it Bloodthirst: press it when ready.",
            body = "#showtooltip\
/cast Heroic Strike",
            spells = { { "Heroic Strike", 1, "default" } },
            steps = {
                { level = 40, body = "#showtooltip\
/cast Bloodthirst",
                    spells = { { "Bloodthirst", nil, "talent" } } },
            },
        },
        {
            key = "warrior/heroic-strike-then-mortal-strike", class = "warrior", name = "Heroic Strike, then Mortal Strike", button = "Arms Strike",
            races = { }, level = 1, trees = { "arms" },
            use = "leveling, dungeons",
            about = "Heroic Strike as a rage dump until you take Mortal Strike (an Arms talent, 40); then an Update makes it Mortal Strike: press it when ready.",
            body = "#showtooltip\
/cast Heroic Strike",
            spells = { { "Heroic Strike", 1, "default" } },
            steps = {
                { level = 40, body = "#showtooltip\
/cast Mortal Strike",
                    spells = { { "Mortal Strike", nil, "talent" } } },
            },
        },
        {
            key = "warrior/rage-dump", class = "warrior", name = "Rage dump", button = "Rage Dump",
            races = { }, level = 1, trees = { "any" },
            use = "leveling, dungeons",
            about = "Rage dump in Defensive Stance, only at about 30 rage or more: Heroic Strike, then Cleave from 20, as most dungeon pulls are packs.",
            body = "#showtooltip Heroic Strike\
/cast Heroic Strike",
            spells = { { "Heroic Strike", 1, "default" } },
            steps = {
                { level = 20, body = "#showtooltip Cleave\
/cast Cleave",
                    spells = { { "Cleave", 20, "trainer" } } },
            },
        },
        {
            key = "warrior/revenge-block", class = "warrior", name = "Revenge and Shield Block", button = "Revenge Block",
            races = { }, level = 14, trees = { "any" },
            use = "leveling, dungeons",
            about = "Keep pressing it in Defensive Stance: Shield Block, then Revenge when it lights up. From 25, alone, it Charges first (Vanguard talent).",
            body = "#showtooltip Revenge\
/startattack\
/cast Revenge",
            spells = { { "Revenge", 14, "trainer" } },
            steps = {
                { level = 16, body = "#showtooltip Revenge\
/startattack\
/cast [equipped:Shields] Shield Block\
/cast Revenge",
                    spells = { { "Revenge", 14, "trainer" }, { "Shield Block", 16, "trainer" } } },
                { level = 25, body = "#showtooltip Revenge\
/startattack\
/cast [nocombat,nogroup] Charge\
/cast [equipped:Shields] Shield Block\
/cast Revenge",
                    spells = { { "Revenge", 14, "trainer" }, { "Charge", 4, "trainer" }, { "Shield Block", 16, "trainer" } } },
            },
        },
        {
            key = "warrior/shield-bash-then-pummel", class = "warrior", name = "Shield Bash, then Pummel", button = "Interrupt",
            races = { }, level = 12, trees = { "arms", "fury" },
            use = "leveling, dungeons",
            about = "Stops a cast. From 38: Pummel in Berserker Stance, Shield Bash with a shield, else Battle Stance swaps to Berserker: press again.",
            body = "#showtooltip Shield Bash\
/cast Shield Bash",
            spells = { { "Shield Bash", 12, "trainer" } },
            steps = {
                { level = 38, body = "#showtooltip\
/cast [stance:3] Pummel; [equipped:Shields] Shield Bash; [stance:1] Berserker Stance",
                    spells = { { "Pummel", 38, "trainer" }, { "Shield Bash", 12, "trainer" }, { "Berserker Stance", 30, "quest" } } },
            },
        },
        {
            key = "warrior/solo-main", class = "warrior", name = "Solo main button", button = "Solo Main",
            races = { }, level = 12, trees = { "any" },
            use = "leveling",
            about = "Spam it in Battle Stance: Charge from range, Rend once per target, then it waits for Overpower, which lights up after a dodge.",
            body = "#showtooltip\
/startattack\
/cast [nocombat] Charge\
/castsequence reset=target/combat Rend, Overpower",
            spells = { { "Charge", 4, "trainer" }, { "Rend", 4, "trainer" }, { "Overpower", 12, "trainer" } },
        },
        {
            key = "warrior/stance-dance", class = "warrior", name = "Stance dance", button = "Stance Dance",
            races = { }, level = 10, trees = { "arms", "fury" },
            use = "leveling, dungeons",
            about = "With a shield on: Battle Stance to Defensive and back. Without one, from 30: Battle Stance to Berserker and back.",
            body = "#showtooltip\
/cast [stance:1] Defensive Stance; Battle Stance",
            spells = { { "Defensive Stance", 10, "quest" }, { "Battle Stance", 1, "default" } },
            steps = {
                { level = 30, body = "#showtooltip\
/cast [stance:1,equipped:Shields] Defensive Stance; [stance:1] Berserker Stance; Battle Stance",
                    spells = { { "Defensive Stance", 10, "quest" }, { "Berserker Stance", 30, "quest" }, { "Battle Stance", 1, "default" } } },
            },
        },
        {
            key = "warrior/stance-swap", class = "warrior", name = "Stance swap", button = "Stance Swap",
            races = { }, level = 10, trees = { "any" },
            use = "leveling, dungeons",
            about = "Battle Stance to Defensive Stance and back. Your main bar keys change with the stance.",
            body = "#showtooltip\
/cast [stance:1] Defensive Stance; Battle Stance",
            spells = { { "Defensive Stance", 10, "quest" }, { "Battle Stance", 1, "default" } },
        },
        {
            key = "warrior/tank-main", class = "warrior", name = "Tank main button", button = "Tank Main",
            races = { }, level = 10, trees = { "any" },
            use = "leveling, dungeons",
            about = "Spam it in Defensive Stance: Sunder Armor for threat. From 16 it also raises Shield Block when it's ready.",
            body = "#showtooltip Sunder Armor\
/startattack\
/cast Sunder Armor",
            spells = { { "Sunder Armor", 10, "quest" } },
            steps = {
                { level = 16, body = "#showtooltip Sunder Armor\
/startattack\
/cast Sunder Armor\
/cast [equipped:Shields] Shield Block",
                    spells = { { "Sunder Armor", 10, "quest" }, { "Shield Block", 16, "trainer" } } },
            },
        },
        {
            key = "warrior/taunt-or-victory-rush", class = "warrior", name = "Taunt or Victory Rush", button = "Taunt Rush",
            races = { }, level = 10, trees = { "any" },
            use = "leveling, dungeons",
            about = "In a group it's Taunt. From 20, when you're alone, it's Victory Rush: a free hit after a kill that heals you for 10%.",
            body = "#showtooltip\
/cast Taunt",
            spells = { { "Taunt", 10, "quest" } },
            steps = {
                { level = 20, body = "#showtooltip\
/cast [group] Taunt; Victory Rush",
                    spells = { { "Taunt", 10, "quest" }, { "Victory Rush", 20, "trainer" } } },
            },
        },
        {
            key = "warrior/thunder-shout", class = "warrior", name = "Thunder Clap and Demoralizing Shout", button = "Thunder Shout",
            races = { }, level = 6, trees = { "any" },
            use = "leveling, dungeons",
            about = "Start of every pack: Thunder Clap. From 14, press twice: Thunder Clap, then Demoralizing Shout. Both cut enemy damage.",
            body = "#showtooltip Thunder Clap\
/startattack\
/cast Thunder Clap",
            spells = { { "Thunder Clap", 6, "trainer" } },
            steps = {
                { level = 14, body = "#showtooltip\
/startattack\
/castsequence reset=combat Thunder Clap, Demoralizing Shout",
                    spells = { { "Thunder Clap", 6, "trainer" }, { "Demoralizing Shout", 14, "trainer" } } },
            },
        },
        {
            key = "warrior/thunder-shout-then-spearing-strike", class = "warrior", name = "Thunder Shout, then Spearing Strike", button = "Thunder Spear",
            races = { }, level = 6, trees = { "arms" },
            use = "leveling",
            about = "Thunder Clap (and Demoralizing Shout from 14) until you take Spearing Strike (an Arms talent, 25), then an Update to it.",
            body = "#showtooltip Thunder Clap\
/startattack\
/cast Thunder Clap",
            spells = { { "Thunder Clap", 6, "trainer" } },
            steps = {
                { level = 14, body = "#showtooltip\
/startattack\
/castsequence reset=combat Thunder Clap, Demoralizing Shout",
                    spells = { { "Thunder Clap", 6, "trainer" }, { "Demoralizing Shout", 14, "trainer" } } },
                { level = 25, body = "#showtooltip Spearing Strike\
/startattack\
/cast Spearing Strike",
                    spells = { { "Spearing Strike", nil, "talent" } } },
            },
        },
        {
            key = "any/clear-ground", class = "any", name = "Clear ground markers", button = "Clear Ground",
            races = { }, level = 1, trees = { "any" },
            use = "dungeons, raids",
            category = "party", icon = "Spell_Nature_Purge",
            about = "Takes every world marker off the ground.",
            body = "/cwm all",
            spells = {  },
        },
        {
            key = "any/clear-mark", class = "any", name = "Clear the mark", button = "Clear Mark",
            races = { }, level = 1, trees = { "any" },
            use = "dungeons, raids",
            category = "party", icon = "Spell_Holy_DispelMagic",
            about = "Takes the raid mark off the unit under your mouse, else your target.",
            body = "/tm [@mouseover,exists][] 0",
            spells = {  },
        },
        {
            key = "any/cross", class = "any", name = "Cross on mouseover or target", button = "Cross",
            races = { }, level = 1, trees = { "any" },
            use = "dungeons, raids",
            category = "party", icon = "Ability_Hunter_SniperShot",
            about = "Puts the red cross on the unit under your mouse, else your target. Pressing again never takes it off.",
            body = "/tm [@mouseover,exists][] !7",
            spells = {  },
        },
        {
            key = "any/drinking", class = "any", name = "Drinking", button = "Drinking",
            races = { }, level = 1, trees = { "any" },
            use = "dungeons, raids",
            category = "party", icon = "INV_Drink_07",
            about = "Tells your party you're drinking. Does nothing when you're not in a group.",
            body = "/stopmacro [nogroup]\
/p Drinking, back in a moment.",
            spells = {  },
        },
        {
            key = "any/ground-marker", class = "any", name = "Ground marker", button = "Ground Marker",
            races = { }, level = 1, trees = { "any" },
            use = "dungeons, raids",
            category = "party", icon = "Spell_Fire_Flare",
            about = "Puts world marker 1 on the ground under your mouse.",
            body = "/wm [@cursor] 1",
            spells = {  },
        },
        {
            key = "any/low-mana", class = "any", name = "Low mana", button = "Low Mana",
            races = { }, level = 1, trees = { "any" },
            use = "dungeons, raids",
            category = "party", icon = "Spell_Shadow_ManaBurn",
            about = "Tells your party you're low on mana. Does nothing when you're not in a group.",
            body = "/stopmacro [nogroup]\
/p Low on mana.",
            spells = {  },
        },
        {
            key = "any/ping-assist", class = "any", name = "Ping assist", button = "Ping Assist",
            races = { }, level = 1, trees = { "any" },
            use = "dungeons, raids",
            category = "party", icon = "Spell_Holy_Heal",
            about = "Asks for help on the friend under your mouse, else your target.",
            body = "/ping [@mouseover,help,nodead][@target,help,nodead] 4",
            spells = {  },
        },
        {
            key = "any/ping-attack", class = "any", name = "Ping attack", button = "Ping Attack",
            races = { }, level = 1, trees = { "any" },
            use = "dungeons, raids",
            category = "party", icon = "Ability_DualWield",
            about = "Pings the enemy under your mouse, else your target, as the one to attack.",
            body = "/ping [@mouseover,harm,nodead][@target,harm,nodead] 1",
            spells = {  },
        },
        {
            key = "any/ping-warning", class = "any", name = "Ping warning", button = "Ping Warning",
            races = { }, level = 1, trees = { "any" },
            use = "dungeons, raids",
            category = "party", icon = "INV_Misc_Horn_01",
            about = "Pings a warning on the unit under your mouse, else your target.",
            body = "/ping [@mouseover,exists][@target,exists] 2",
            spells = {  },
        },
        {
            key = "any/pull-timer", class = "any", name = "Pull timer", button = "Pull Timer",
            races = { }, level = 1, trees = { "any" },
            use = "dungeons, raids",
            category = "party", icon = "INV_Misc_PocketWatch_01",
            about = "Starts a 10-second pull countdown on your group's screens.",
            body = "/countdown 10",
            spells = {  },
        },
        {
            key = "any/skull", class = "any", name = "Skull on mouseover or target", button = "Skull",
            races = { }, level = 1, trees = { "any" },
            use = "dungeons, raids",
            category = "party", icon = "INV_Misc_Bone_HumanSkull_01",
            about = "Puts the skull on the unit under your mouse, else your target. Pressing again never takes it off.",
            body = "/tm [@mouseover,exists][] !8",
            spells = {  },
        },
        {
            key = "any/square", class = "any", name = "Square on mouseover or target", button = "Square",
            races = { }, level = 1, trees = { "any" },
            use = "dungeons, raids",
            category = "party", icon = "Spell_Nature_Polymorph",
            about = "Puts the blue square, the usual crowd control mark (Polymorph, Freezing Trap), on the unit under your mouse, else your target.",
            body = "/tm [@mouseover,exists][] !6",
            spells = {  },
        },
    },
    keyPlans = {
        druid = {
            roles = { { "caster", "Caster", 0, 0 }, { "bear", "Bear Form", 1, 0 }, { "cat", "Cat Form", 3, 0 } },
            plans = {
                { slug = "ten", label = "13 keys, no modifiers", ease = { "2", "3", "4", "1", "E", "F", "Q", "R", "G", "5", "T", "6", "`" }, move = { "W", "A", "S", "D" }, bar = { "1", "2", "3", "4", "5", "6" }, keys = {
                    { role = "caster", key = "2", kind = "spell", name = "Wrath", races = { }, level = 1, how = "Your main caster spell before 10: pull from range." },
                    { role = "caster", key = "3", kind = "spell", name = "Moonfire", races = { }, level = 4, how = "Instant damage over time." },
                    { role = "caster", key = "4", kind = "spell", name = "Entangling Roots", races = { }, level = 8, how = "Root a mob and keep casting from range." },
                    { role = "caster", key = "1", kind = "macro", name = "druid/healing-touch", races = { }, level = 1, how = nil },
                    { role = "caster", key = "5", kind = "spell", name = "Faerie Fire", races = { }, level = 18, how = "Pull from range, or lower the mob's armor." },
                    { role = "bear", key = "2", kind = "spell", name = "Maul", races = { }, level = 10, how = "Your main rage spender." },
                    { role = "bear", key = "3", kind = "spell", name = "Demoralizing Roar", races = { }, level = 10, how = "Keep it on the mobs you're fighting." },
                    { role = "bear", key = "4", kind = "spell", name = "Swipe", races = { }, level = 16, how = "Several mobs: hits them all." },
                    { role = "bear", key = "1", kind = "spell", name = "Enrage", races = { }, level = 12, how = "Before a pull: rage to start with." },
                    { role = "bear", key = "5", kind = "spell", name = "Bash", races = { }, level = 14, how = "Stun, or interrupt a caster." },
                    { role = "cat", key = "2", kind = "spell", name = "Claw", races = { }, level = 20, how = "Your builder when you're in front of the mob. Behind it, Shred (1) hits harder." },
                    { role = "cat", key = "3", kind = "spell", name = "Rip", races = { }, level = 20, how = "At 5 combo points: the big bleed." },
                    { role = "cat", key = "4", kind = "spell", name = "Rake", races = { }, level = 24, how = "From 24: keep it up on mobs that live 6 seconds or more." },
                    { role = "cat", key = "1", kind = "macro", name = "druid/prowl-or-shred", races = { }, level = 20, how = nil },
                    { role = "cat", key = "5", kind = "spell", name = "Ferocious Bite", races = { }, level = 24, how = "From 24: finish a mob that's about to die." },
                    { role = "all", key = "E", kind = "spell", name = "Bear Form", races = { }, level = 10, how = "Shift to Bear: keys 1-5 become your bear keys." },
                    { role = "all", key = "F", kind = "spell", name = "Cat Form", races = { }, level = 20, how = "Shift to Cat from 20: keys 1-5 become your cat keys." },
                    { role = "all", key = "Q", kind = "macro", name = "druid/rejuvenation", races = { }, level = 4, how = nil },
                    { role = "all", key = "R", kind = "macro", name = "druid/regrowth", races = { }, level = 12, how = nil },
                    { role = "all", key = "G", kind = "macro", name = "druid/buffs", races = { }, level = 6, how = nil },
                    { role = "bear", key = "1", kind = "macro", name = "druid/enrage-then-primal-bite", races = { }, level = 12, how = nil, builds = { "bear", "bear-group" } },
                    { role = "all", key = "E", kind = "macro", name = "druid/bear-or-bash", races = { }, level = 10, how = nil, builds = { "bear", "bear-group" } },
                    { role = "all", key = "Q", kind = "macro", name = "druid/rejuvenation-or-barkskin", races = { }, level = 4, how = nil, builds = { "bear", "bear-group" } },
                    { role = "all", key = "R", kind = "macro", name = "druid/regrowth-or-frenzied", races = { }, level = 12, how = nil, builds = { "bear", "bear-group" } },
                    { role = "all", key = "G", kind = "macro", name = "druid/buffs-or-charge", races = { }, level = 6, how = nil, builds = { "bear", "bear-group" } },
                    { role = "cat", key = "1", kind = "spell", name = "Prowl", races = { }, level = 20, how = "Sneak up before you open.", builds = { "balance", "restoration", "restoration-group" } },
                    { role = "bear", key = "5", kind = "spell", name = "Growl", races = { }, level = 10, how = "Your taunt: a mob hitting someone else turns back to you.", builds = { "bear", "bear-group" } },
                    { role = "all", key = "F", kind = "spell", name = "Insect Swarm", races = { }, level = nil, how = "Talent from 25: Nature damage over 12 seconds, and the mob misses more; put it on every mob you pull.", builds = { "balance" } },
                    { role = "caster", key = "5", kind = "spell", name = "Starfire", races = { }, level = 20, how = "A slow, big Arcane hit; from the early 30s Eclipse speeds it up after a Wrath, so weave the two.", builds = { "balance" } },
                    { role = "all", key = "E", kind = "macro", name = "druid/bear-then-moonkin", races = { }, level = 10, how = nil, builds = { "balance" } },
                    { role = "all", key = "E", kind = "macro", name = "druid/bear-then-swiftmend", races = { }, level = 10, how = nil, builds = { "restoration", "restoration-group" } },
                    { role = "all", key = "F", kind = "macro", name = "druid/cat-then-wild-growth", races = { }, level = 20, how = nil, builds = { "restoration", "restoration-group" } },
                    { role = "caster", key = "5", kind = "macro", name = "druid/tranquility-then-swift-heal", races = { }, level = 30, how = nil, builds = { "restoration", "restoration-group" } },
                    { role = "all", key = "G", kind = "macro", name = "druid/buffs-or-hurricane", races = { }, level = 6, how = nil, builds = { "balance" } },
                    { role = "cat", key = "6", kind = "spell", name = "Innervate", races = { }, level = 40, how = "From 40: a lot of mana back in 20 seconds. Leave Cat Form first. 6 minute wait.", builds = { "balance", "restoration", "restoration-group" } },
                    { role = "cat", key = "6", kind = "spell", name = "Shifting Power", races = { }, level = nil, how = "A talent, from about 40: mana into 40 energy, when you're under 50." },
                    { role = "caster", key = "6", kind = "spell", name = "Innervate", races = { }, level = 40, how = "From 40: a lot of mana back in 20 seconds, for you or the healer. 6 minute wait." },
                    { role = "all", key = "T", kind = "spell", name = "Barkskin", races = { }, level = 44, how = "From 44: 20% less damage from hits for 15 seconds, in any form. 1 minute wait." },
                    { role = "all", key = "`", kind = "spell", name = "Travel Form", races = { }, level = 30, how = "From 30, outside only: 40% faster, and it frees you from a root or a slow." },
                    { role = "all", key = "T", kind = "spell", name = "Lacerate", races = { }, level = nil, how = "A talent, from 25, in Bear Form: a bleed with big threat. Up to 5 on a boss, and don't let them run out.", builds = { "bear", "bear-group" } },
                    { role = "bear", key = "6", kind = "spell", name = "Challenging Roar", races = { }, level = 28, how = "From 28: every enemy near you attacks you for 6 seconds. 10 minute wait.", builds = { "bear", "bear-group" } },
                    { role = "all", key = "`", kind = "spell", name = "Rebirth", races = { }, level = 20, how = "From 20: brings a dead friend back in the middle of a fight. 30 minute wait.", builds = { "restoration", "restoration-group" } },
                    { role = "all", key = "F1", kind = "spell", name = "Elune's Light", races = { "night-elf" }, level = 1, how = "10% more crit chance for 15 seconds. For a boss or a strong enemy. 3 minute wait." },
                } },
            },
        },
        hunter = {
            roles = { { "solo", "Solo and damage", 0, 0 } },
            plans = {
                { slug = "ten", label = "13 keys, no modifiers", ease = { "2", "3", "4", "1", "E", "F", "Q", "R", "G", "5", "T", "6", "`" }, move = { "W", "A", "S", "D" }, bar = { "1", "2", "3", "4", "5", "6" }, keys = {
                    { role = "all", key = "2", kind = "macro", name = "hunter/solo-main", races = { }, level = 6, how = nil },
                    { role = "all", key = "3", kind = "spell", name = "Multi-Shot", races = { }, level = 18, how = "Several mobs: hits three. Shares its cooldown with Aimed Shot." },
                    { role = "all", key = "4", kind = "spell", name = "Concussive Shot", races = { }, level = 8, how = "Slows a mob that runs at you or away." },
                    { role = "all", key = "1", kind = "spell", name = "Raptor Strike", races = { }, level = 1, how = "A mob is in melee (your shots can't hit within 8 yards)." },
                    { role = "all", key = "E", kind = "spell", name = "Wing Clip", races = { }, level = 12, how = "Slow a mob in melee, then step back out to shoot." },
                    { role = "all", key = "F", kind = "macro", name = "hunter/pet", races = { }, level = 10, how = nil },
                    { role = "all", key = "Q", kind = "macro", name = "hunter/hawk-or-summon-hawk", races = { }, level = 10, how = nil },
                    { role = "all", key = "R", kind = "spell", name = "Feign Death", races = { }, level = 30, how = "Drop out of combat when a fight goes wrong." },
                    { role = "all", key = "G", kind = "spell", name = "Freezing Trap", races = { }, level = 20, how = "Freeze a second mob while you kill the first." },
                    { role = "all", key = "5", kind = "macro", name = "hunter/cheetah-or-bestial-wrath", races = { }, level = 20, how = nil },
                    { role = "all", key = "5", kind = "macro", name = "hunter/cheetah-or-rapid-fire", races = { }, level = 20, how = nil, builds = { "marksmanship", "survival", "marksmanship-group", "survival-group" } },
                    { role = "all", key = "Q", kind = "spell", name = "Aspect of the Hawk", races = { }, level = 10, how = "Your damage aspect: keep it on.", builds = { "marksmanship", "survival", "marksmanship-group" } },
                    { role = "all", key = "1", kind = "macro", name = "hunter/survival-melee", races = { }, level = 1, how = nil, builds = { "survival", "survival-group" } },
                    { role = "all", key = "2", kind = "macro", name = "hunter/survival-main", races = { }, level = 6, how = nil, builds = { "survival", "survival-group" } },
                    { role = "all", key = "3", kind = "spell", name = "Multi-Shot", races = { }, level = 18, how = "At range on a pack: hits three. From 30, Strider Kick shares its cooldown, so the kick waits after it.", builds = { "survival", "survival-group" } },
                    { role = "all", key = "4", kind = "spell", name = "Mongoose Bite", races = { }, level = 16, how = "Lights up after you dodge (or, with the talent Expose Prey, by luck on a marked enemy): press it first then, ahead of Melee.", builds = { "survival", "survival-group" } },
                    { role = "all", key = "E", kind = "spell", name = "Immolation Trap", races = { }, level = 16, how = "In melee, drop it at your feet: it burns the first mob to reach it for 15 seconds. Ready again after 30.", builds = { "survival", "survival-group" } },
                    { role = "all", key = "T", kind = "spell", name = "Intimidation", races = { }, level = nil, how = "A talent, from 30: your pet's next hit stuns the enemy for 3 seconds. 1 minute wait." },
                    { role = "all", key = "6", kind = "spell", name = "Serpent Sting", races = { }, level = 4, how = "Damage over 15 seconds. Put it back on a boss when it runs out." },
                    { role = "all", key = "`", kind = "spell", name = "Volley", races = { }, level = 40, how = "From 40, on a pack the tank holds: arrows rain down on all of them. 30 second wait." },
                    { role = "all", key = "T", kind = "spell", name = "Scatter Shot", races = { }, level = nil, how = "A talent, from about 51: the enemy can't act for 4 seconds, until something hurts it.", builds = { "marksmanship" } },
                    { role = "all", key = "T", kind = "spell", name = "Counterattack", races = { }, level = nil, how = "A talent: lights up after you parry. A hit that also holds the enemy in place.", builds = { "survival" } },
                    { role = "all", key = "`", kind = "spell", name = "Deterrence", races = { }, level = nil, how = "A talent: you dodge and parry 25% more for 10 seconds. For when it gets dangerous in melee.", builds = { "survival" } },
                    { role = "all", key = "T", kind = "spell", name = "Sniper Shot", races = { }, level = nil, how = "A talent, from 40: a very big shot from up to 45 yards. Stand still for its 4 seconds. 15 second wait.", builds = { "marksmanship-group" } },
                    { role = "all", key = "T", kind = "spell", name = "Explosive Trap", races = { }, level = 34, how = "From 34, in the middle of a pack: burns all within 10 yards. Your traps share one 30 second wait.", builds = { "survival-group" } },
                    { role = "all", key = "F1", kind = "spell", name = "Berserking", races = { "troll" }, level = 1, how = "You attack and cast 10% faster for 15 seconds. For a boss or a strong enemy. 3 minute wait." },
                    { role = "all", key = "F1", kind = "spell", name = "Elune's Light", races = { "night-elf" }, level = 1, how = "10% more crit chance for 15 seconds. For a boss or a strong enemy. 3 minute wait." },
                    { role = "all", key = "F1", kind = "spell", name = "Blood Fury", races = { "orc" }, level = 1, how = "10% more attack power for 15 seconds. For a boss or a strong enemy. 2 minute wait." },
                } },
            },
        },
        mage = {
            roles = { { "dps", "Damage", 0, 0 } },
            plans = {
                { slug = "ten", label = "13 keys, no modifiers", ease = { "2", "3", "4", "1", "E", "F", "Q", "R", "G", "5", "T", "6", "`" }, move = { "W", "A", "S", "D" }, bar = { "1", "2", "3", "4", "5", "6" }, keys = {
                    { role = "all", key = "2", kind = "spell", name = "Frostbolt", races = { }, level = 4, how = "Your main spell: precast it, and keep casting while the mob runs at you (it slows)." },
                    { role = "all", key = "3", kind = "spell", name = "Frost Nova", races = { }, level = 10, how = "A mob got close? Freeze it, then step away during the global cooldown." },
                    { role = "all", key = "4", kind = "spell", name = "Ice Lance", races = { }, level = nil, how = "Frost talent: four times the damage on a frozen target (300% more)." },
                    { role = "all", key = "1", kind = "spell", name = "Shoot", races = { }, level = 1, how = "Your wand: finish a mob, or keep fighting when out of mana. Stand still for it." },
                    { role = "all", key = "E", kind = "spell", name = "Fire Blast", races = { }, level = 6, how = "Instant: finish a mob, or hit it as it reaches you." },
                    { role = "all", key = "F", kind = "spell", name = "Cone of Cold", races = { }, level = 26, how = "Slows everything in front of you; big damage on frozen targets." },
                    { role = "all", key = "Q", kind = "macro", name = "mage/blink", races = { }, level = 20, how = nil },
                    { role = "all", key = "R", kind = "macro", name = "mage/mouseover-polymorph", races = { }, level = 8, how = nil },
                    { role = "all", key = "G", kind = "macro", name = "mage/counterspell", races = { }, level = 24, how = nil },
                    { role = "all", key = "5", kind = "spell", name = "Evocation", races = { }, level = 20, how = "Refills your mana over 8 seconds: use it whenever you're low, in or out of a fight." },
                    { role = "all", key = "3", kind = "spell", name = "Ice Lance", races = { }, level = nil, how = "Cast it when Fingers of Frost lights up, or on a frozen target: 300% more damage.", builds = { "frost-group" } },
                    { role = "all", key = "3", kind = "spell", name = "Arcane Explosion", races = { }, level = 14, how = "Instant hits around you: for a slowed or frozen pack that's nearly dead.", builds = { "frost-aoe" } },
                    { role = "all", key = "4", kind = "spell", name = "Blizzard", races = { }, level = 20, how = "3 or more mobs: put it where the pack is, or where it has to walk.", builds = { "frost-group", "frost-aoe" } },
                    { role = "all", key = "5", kind = "macro", name = "mage/mouseover-polymorph", races = { }, level = 8, how = nil, builds = { "frost-group", "frost-aoe" } },
                    { role = "all", key = "E", kind = "macro", name = "mage/blink", races = { }, level = 20, how = nil, builds = { "frost-group", "frost-aoe" } },
                    { role = "all", key = "F", kind = "spell", name = "Fire Blast", races = { }, level = 6, how = "Instant: finish a mob. It shares its cooldown with Ice Lance, so save it while Fingers of Frost is up.", builds = { "frost-group" } },
                    { role = "all", key = "F", kind = "macro", name = "mage/fire-blast-then-ice-lance", races = { }, level = 6, how = nil, builds = { "frost-aoe" } },
                    { role = "all", key = "Q", kind = "spell", name = "Frost Nova", races = { }, level = 10, how = "Freeze what's on you, then step away. In a dungeon, only when the tank has lost the mobs.", builds = { "frost-group" } },
                    { role = "all", key = "Q", kind = "spell", name = "Frost Nova", races = { }, level = 10, how = "Freeze the pack when it reaches you, then step away and start Blizzard again.", builds = { "frost-aoe" } },
                    { role = "all", key = "R", kind = "spell", name = "Cone of Cold", races = { }, level = 26, how = "Best at 5 Winter's Chill stacks or with Fingers of Frost; hits everything in front of you.", builds = { "frost-group" } },
                    { role = "all", key = "R", kind = "spell", name = "Cone of Cold", races = { }, level = 26, how = "Hits and slows everything in front of you: best right after Frost Nova.", builds = { "frost-aoe" } },
                    { role = "all", key = "G", kind = "macro", name = "mage/ice-block", races = { }, level = 31, how = nil, builds = { "frost-group", "frost-aoe" } },
                    { role = "all", key = "2", kind = "spell", name = "Arcane Missiles", races = { }, level = 8, how = "Your main spell from 8; cast it at once when Missile Barrage lights up.", builds = { "arcane" } },
                    { role = "all", key = "4", kind = "spell", name = "Frostbolt", races = { }, level = 4, how = "Pull with it: it slows the mob while your Arcane spells work.", builds = { "arcane" } },
                    { role = "all", key = "E", kind = "macro", name = "mage/fire-then-arcane-blast", races = { }, level = 6, how = nil, builds = { "arcane" } },
                    { role = "all", key = "F", kind = "spell", name = "Arcane Wrath", races = { }, level = nil, how = "Talent from 26: a big Arcane bolt on a 6-second cooldown. Cast it whenever it's ready.", builds = { "arcane" } },
                    { role = "all", key = "2", kind = "spell", name = "Fireball", races = { }, level = 1, how = "Your main spell: pull with it, and keep casting while the mob runs at you.", builds = { "fire" } },
                    { role = "all", key = "4", kind = "spell", name = "Pyroblast", races = { }, level = nil, how = "Talent from 21: a slow, big opener. Cast it at 3 Heating Up stacks, when it's much faster.", builds = { "fire" } },
                    { role = "all", key = "4", kind = "spell", name = "Arcane Explosion", races = { }, level = 14, how = "3 or more mobs: instant hits around you. Stand by the pack once the tank has it.", builds = { "arcane-group", "fire-group" } },
                    { role = "all", key = "5", kind = "macro", name = "mage/mouseover-polymorph", races = { }, level = 8, how = nil, builds = { "arcane-group", "fire-group" } },
                    { role = "all", key = "E", kind = "macro", name = "mage/blink", races = { }, level = 20, how = nil, builds = { "arcane-group", "fire-group" } },
                    { role = "all", key = "Q", kind = "spell", name = "Frost Nova", races = { }, level = 10, how = "Freeze what's on you, then step away. In a dungeon, only when the tank has lost the mobs.", builds = { "arcane-group", "fire-group" } },
                    { role = "all", key = "1", kind = "macro", name = "mage/wand-then-pyroblast", races = { }, level = 1, how = nil, builds = { "arcane-group" } },
                    { role = "all", key = "2", kind = "macro", name = "mage/frostbolt-then-arcane-blast", races = { }, level = 4, how = nil, builds = { "arcane-group" } },
                    { role = "all", key = "3", kind = "spell", name = "Arcane Missiles", races = { }, level = 8, how = "Free and twice as fast when Missile Barrage lights up: cast it then.", builds = { "arcane-group" } },
                    { role = "all", key = "F", kind = "spell", name = "Fire Blast", races = { }, level = 6, how = "Instant: finish a mob. At 60 press it whenever it's ready, as each one is a Heating Up stack.", builds = { "arcane-group" } },
                    { role = "all", key = "R", kind = "spell", name = "Arcane Wrath", races = { }, level = nil, how = "Talent from 25: a big Arcane bolt on a 6-second cooldown. Cast it between Arcane Blasts.", builds = { "arcane-group" } },
                    { role = "all", key = "1", kind = "macro", name = "mage/wand-then-arcane-missiles", races = { }, level = 1, how = nil, builds = { "fire-group" } },
                    { role = "all", key = "2", kind = "spell", name = "Fireball", races = { }, level = 1, how = "Your main spell: cast it when nothing else is ready.", builds = { "fire-group" } },
                    { role = "all", key = "3", kind = "spell", name = "Scorch", races = { }, level = 22, how = "From 31, on elites and bosses: 5 casts for 15% more Fire damage, then one more before 30 seconds run out.", builds = { "fire-group" } },
                    { role = "all", key = "F", kind = "spell", name = "Fire Blast", races = { }, level = 6, how = "Instant: press it whenever it's ready. From 28 each one is a Heating Up stack.", builds = { "fire-group" } },
                    { role = "all", key = "R", kind = "spell", name = "Pyroblast", races = { }, level = nil, how = "Talent from 23: a slow, big opener. From 28, cast it at 3 Heating Up stacks, when it's much faster.", builds = { "fire-group" } },
                    { role = "all", key = "T", kind = "macro", name = "mage/ice-block", races = { }, level = 31, how = nil },
                    { role = "all", key = "6", kind = "spell", name = "Ice Barrier", races = { }, level = nil, how = "A talent, from about 42: a shield that takes damage for you. Put it up before a hard fight." },
                    { role = "all", key = "`", kind = "spell", name = "Cold Snap", races = { }, level = nil, how = "A talent: your Frost cooldowns are ready again at once. A second Frost Nova, Ice Barrier or Ice Block." },
                    { role = "all", key = "T", kind = "macro", name = "mage/counterspell", races = { }, level = 24, how = nil, builds = { "frost-group", "frost-aoe" } },
                    { role = "all", key = "6", kind = "macro", name = "mage/cold-snap-then-ice-barrier", races = { }, level = 32, how = nil, builds = { "frost-aoe" } },
                    { role = "all", key = "`", kind = "spell", name = "Evocation", races = { }, level = 20, how = "Refills your mana over 8 seconds. Stand where nothing hits you.", builds = { "frost-group", "frost-aoe", "arcane-group", "fire-group" } },
                    { role = "all", key = "T", kind = "spell", name = "Presence of Mind", races = { }, level = nil, how = "A talent: your next spell takes no time to cast. 3 minute wait.", builds = { "arcane", "arcane-group" } },
                    { role = "all", key = "6", kind = "spell", name = "Arcane Power", races = { }, level = nil, how = "A talent: 30% more damage for 15 seconds, but spells cost 30% more. For a boss. 3 minute wait.", builds = { "arcane", "arcane-group" } },
                    { role = "all", key = "`", kind = "spell", name = "Arcane Explosion", races = { }, level = 14, how = "3 or more enemies close to you: instant hits all around you.", builds = { "arcane" } },
                    { role = "all", key = "T", kind = "spell", name = "Combustion", races = { }, level = nil, how = "A talent: your big hits come more often, until you've had 3. For a boss. 3 minute wait.", builds = { "fire", "fire-group" } },
                    { role = "all", key = "6", kind = "spell", name = "Arcane Explosion", races = { }, level = 14, how = "3 or more enemies close to you: instant hits all around you.", builds = { "fire" } },
                    { role = "all", key = "`", kind = "spell", name = "Arcane Missiles", races = { }, level = 8, how = "Free and twice as fast when Missile Barrage lights up: cast it then.", builds = { "fire" } },
                    { role = "all", key = "6", kind = "spell", name = "Flamestrike", races = { }, level = 16, how = "On a pack the tank holds: burns the ground under them.", builds = { "fire-group" } },
                    { role = "all", key = "F1", kind = "spell", name = "Berserking", races = { "troll" }, level = 1, how = "You cast 10% faster for 15 seconds. Press it just before a run of casts, on a boss or a big pack. 3 minute wait." },
                    { role = "all", key = "F1", kind = "spell", name = "Eureka!", races = { "gnome" }, level = 1, how = "Your damage spells hit 10% harder and cost 10% less mana for 8 seconds. For a boss or a big pack. 2 minute wait." },
                    { role = "all", key = "F1", kind = "spell", name = "Blood Fury", races = { "orc" }, level = 1, how = "10% more spell power for 15 seconds. For a boss or a big pack. 2 minute wait." },
                } },
            },
        },
        paladin = {
            roles = { { "solo", "Solo and damage", 0, 0 } },
            plans = {
                { slug = "ten", label = "13 keys, no modifiers", ease = { "2", "3", "4", "1", "E", "F", "Q", "R", "G", "5", "T", "6", "`" }, move = { "W", "A", "S", "D" }, bar = { "1", "2", "3", "4", "5", "6" }, keys = {
                    { role = "all", key = "2", kind = "macro", name = "paladin/solo-main", races = { }, level = 6, how = nil },
                    { role = "all", key = "3", kind = "spell", name = "Seal of Righteousness", races = { }, level = 1, how = "Keep a seal up: it lasts 30 seconds, and Judgement no longer uses it up." },
                    { role = "all", key = "4", kind = "spell", name = "Hammer of Justice", races = { }, level = 8, how = "Stun a mob, then Judge it. With Seal of Command, its Judgement does double to a stunned target." },
                    { role = "all", key = "1", kind = "macro", name = "paladin/holy-light", races = { }, level = 1, how = nil },
                    { role = "all", key = "E", kind = "spell", name = "Exorcism", races = { }, level = 20, how = "Only on Undead and Demons." },
                    { role = "all", key = "F", kind = "spell", name = "Seal of Command", races = { }, level = nil, how = "Retribution talent at 20: your seal with a slow two-hander." },
                    { role = "all", key = "Q", kind = "spell", name = "Consecration", races = { }, level = 20, how = "Only when you fight several mobs at once; drop it first when mana runs short." },
                    { role = "all", key = "R", kind = "macro", name = "paladin/flash-of-light", races = { }, level = 20, how = nil },
                    { role = "all", key = "G", kind = "macro", name = "paladin/blessing-or-hammer", races = { }, level = 4, how = nil },
                    { role = "all", key = "5", kind = "macro", name = "paladin/bubble", races = { }, level = 6, how = nil },
                    { role = "all", key = "G", kind = "macro", name = "paladin/blessing-or-swift-judgement", races = { }, level = 4, how = nil, builds = { "protection", "protection-group" } },
                    { role = "all", key = "2", kind = "macro", name = "paladin/tank-main", races = { }, level = 6, how = nil, builds = { "protection", "protection-group", "protection-aoe" } },
                    { role = "all", key = "3", kind = "spell", name = "Seal of Fury", races = { }, level = 10, how = "Your tanking seal from 10: keep it up, and each Judgement makes the mob attack you for 3 seconds.", builds = { "protection", "protection-group", "protection-aoe" } },
                    { role = "all", key = "4", kind = "spell", name = "Hammer of Justice", races = { }, level = 8, how = "Stun a mob for 3 seconds: you have no interrupt, so this is how you stop a caster or a runner.", builds = { "protection", "protection-group", "protection-aoe" } },
                    { role = "all", key = "5", kind = "macro", name = "paladin/bulwark", races = { }, level = 6, how = nil, builds = { "protection", "protection-group", "protection-aoe" } },
                    { role = "all", key = "F", kind = "spell", name = "Righteous Fury", races = { }, level = 10, how = "Turn it on before you tank: 80% more threat, and more again from Holy damage, for 30 minutes.", builds = { "protection", "protection-group", "protection-aoe" } },
                    { role = "all", key = "Q", kind = "spell", name = "Consecration", races = { }, level = 20, how = "Holy damage to every mob that walks in, big threat with Righteous Fury on; skip it when mana runs short.", builds = { "protection", "protection-group", "protection-aoe" } },
                    { role = "all", key = "4", kind = "spell", name = "Hammer of Justice", races = { }, level = 8, how = "Stun a mob for 3 seconds, then cast Holy Light without its hits slowing the cast.", builds = { "holy" } },
                    { role = "all", key = "E", kind = "macro", name = "paladin/exorcism-then-holy-shock", races = { }, level = 20, how = nil, builds = { "holy" } },
                    { role = "all", key = "F", kind = "macro", name = "paladin/seal-of-light-then-wisdom", races = { }, level = 30, how = nil, builds = { "holy" } },
                    { role = "all", key = "Q", kind = "macro", name = "paladin/cleanse", races = { }, level = 8, how = nil, builds = { "holy" } },
                    { role = "all", key = "G", kind = "macro", name = "paladin/blessing-or-vigil", races = { }, level = 4, how = nil, builds = { "holy" } },
                    { role = "all", key = "T", kind = "spell", name = "Lay on Hands", races = { }, level = 10, how = "From 10, nearly dead: heals by your full health, for all your mana. For a friend, select them first. 20 minute wait." },
                    { role = "all", key = "6", kind = "spell", name = "Blessing of Protection", races = { }, level = 10, how = "From 10: select the friend first. Nothing physical hurts them for 6 seconds or more, but they can't attack. Not the tank." },
                    { role = "all", key = "`", kind = "spell", name = "Blessing of Freedom", races = { }, level = 18, how = "From 18: frees you from a slow or a root for 10 seconds. For a friend, select them first." },
                } },
            },
        },
        priest = {
            roles = { { "solo", "Page 1: solo and damage", 0, 1 }, { "heal", "Page 2: healing", 0, 2 } },
            plans = {
                { slug = "ten", label = "13 keys, no modifiers", ease = { "2", "3", "4", "1", "E", "F", "Q", "R", "G", "5", "T", "6", "`" }, move = { "W", "A", "S", "D" }, bar = { "1", "2", "3", "4", "5", "6" }, keys = {
                    { role = "solo", key = "2", kind = "macro", name = "priest/disc-solo-main", races = { }, level = 10, how = nil },
                    { role = "heal", key = "2", kind = "macro", name = "priest/renew-then-penance", races = { }, level = 8, how = nil },
                    { role = "solo", key = "3", kind = "spell", name = "Smite", races = { }, level = 1, how = "Holy damage while the enemy still has a lot of health." },
                    { role = "heal", key = "3", kind = "macro", name = "priest/quick-heal", races = { }, level = 1, how = nil },
                    { role = "solo", key = "4", kind = "macro", name = "priest/mind-blast-then-penance", races = { }, level = 10, how = nil },
                    { role = "heal", key = "4", kind = "macro", name = "priest/heal", races = { }, level = 16, how = nil },
                    { role = "solo", key = "1", kind = "spell", name = "Shoot", races = { }, level = 1, how = "Your wand: free damage, and mana keeps coming back while you shoot. Stand still for it." },
                    { role = "heal", key = "1", kind = "spell", name = "Shoot", races = { }, level = 1, how = "Your wand: to save mana, finish a runner, or wand the lowest enemy after dotting." },
                    { role = "solo", key = "5", kind = "macro", name = "priest/dispel-magic", races = { }, level = 18, how = nil },
                    { role = "heal", key = "5", kind = "macro", name = "priest/dispel-magic", races = { }, level = 18, how = nil },
                    { role = "solo", key = "6", kind = "macro", name = "priest/cure-disease", races = { }, level = 14, how = nil },
                    { role = "heal", key = "6", kind = "macro", name = "priest/cure-disease-then-prayer-of-healing", races = { }, level = 14, how = nil },
                    { role = "all", key = "Q", kind = "macro", name = "priest/mouseover-shield", races = { }, level = 6, how = nil },
                    { role = "all", key = "F", kind = "macro", name = "priest/mouseover-renew", races = { }, level = 8, how = nil },
                    { role = "all", key = "R", kind = "spell", name = "Shadow Word: Pain", races = { }, level = 4, how = "Dot up a pack: R, Tab, R, Tab, then wand the lowest with 1. Skip it when mana is short." },
                    { role = "all", key = "E", kind = "spell", name = "Fade", races = { }, level = 8, how = "In a dungeon and an enemy is on you? Fade drops your threat for 10 seconds." },
                    { role = "all", key = "G", kind = "spell", name = "Psychic Scream", races = { }, level = 14, how = "Emergency: enemies next to you run in fear. In a dungeon it can pull more." },
                    { role = "heal", key = "2", kind = "macro", name = "priest/renew-then-prayer-of-mending", races = { }, level = 8, how = nil, builds = { "holy" } },
                    { role = "solo", key = "2", kind = "macro", name = "priest/shadow-solo-main", races = { }, level = 10, how = nil, builds = { "shadow", "shadow-group" } },
                    { role = "solo", key = "3", kind = "macro", name = "priest/smite-then-mind-flay", races = { }, level = 1, how = nil, builds = { "shadow", "shadow-group" } },
                    { role = "solo", key = "6", kind = "spell", name = "Devouring Plague", races = { }, level = 20, how = "From 20: a Shadow DoT on a 24-second cooldown that heals you for the damage it does. Cast it after Pain.", builds = { "shadow", "shadow-group" } },
                    { role = "all", key = "F", kind = "macro", name = "priest/renew-then-vampiric-embrace", races = { }, level = 8, how = nil, builds = { "shadow", "shadow-group" } },
                    { role = "solo", key = "4", kind = "spell", name = "Mind Blast", races = { }, level = 10, how = "Cast it again whenever it's ready.", builds = { "holy", "shadow", "shadow-group", "holy-group" } },
                    { role = "heal", key = "2", kind = "macro", name = "priest/mouseover-renew", races = { }, level = 8, how = nil, builds = { "shadow", "shadow-group" } },
                    { role = "heal", key = "6", kind = "macro", name = "priest/cure-disease", races = { }, level = 14, how = nil, builds = { "shadow", "shadow-group" } },
                    { role = "solo", key = "2", kind = "macro", name = "priest/solo-main", races = { }, level = 10, how = nil, builds = { "holy", "holy-group" } },
                    { role = "heal", key = "2", kind = "macro", name = "priest/renew-then-greater-heal", races = { }, level = 8, how = nil, builds = { "holy-group" } },
                    { role = "all", key = "T", kind = "spell", name = "Desperate Prayer", races = { "dwarf" }, level = 10, how = "From 10: heals you at once, for no mana, when you're nearly dead. 10 minute wait." },
                    { role = "all", key = "T", kind = "spell", name = "Silence", races = { "human", "night-elf", "gnome", "troll", "undead" }, level = nil, how = "A talent, close to 60: stops a caster's spell, and it can't cast for 5 seconds.", builds = { "shadow", "shadow-group" } },
                    { role = "all", key = "`", kind = "spell", name = "Shackle Undead", races = { }, level = 20, how = "From 20: holds one undead in place while the group kills the others. Damage frees it." },
                    { role = "all", key = "F1", kind = "spell", name = "Berserking", races = { "troll" }, level = 1, how = "You cast 10% faster for 15 seconds: damage, or heals when the tank is in trouble. 3 minute wait." },
                    { role = "all", key = "F1", kind = "spell", name = "Eureka!", races = { "gnome" }, level = 1, how = "Direct damage and heals do 10% more and cost 10% less for 8 seconds. Not Pain or Renew. 2 minute wait." },
                    { role = "all", key = "F1", kind = "spell", name = "Elune's Light", races = { "night-elf" }, level = 1, how = "10% more crit chance with your spells for 15 seconds. For a boss or a hard moment. 3 minute wait." },
                } },
            },
        },
        rogue = {
            roles = { { "fight", "Fighting", 0, 0 }, { "stealth", "Stealth", 1, 0 } },
            plans = {
                { slug = "ten", label = "13 keys, no modifiers", ease = { "2", "3", "4", "1", "E", "F", "Q", "R", "G", "5", "T", "6", "`" }, move = { "W", "A", "S", "D" }, bar = { "1", "2", "3", "4", "5", "6" }, keys = {
                    { role = "fight", key = "2", kind = "spell", name = "Sinister Strike", races = { }, level = 1, how = "Your builder: spam it." },
                    { role = "fight", key = "3", kind = "spell", name = "Eviscerate", races = { }, level = 1, how = "Spend combo points when the mob is close to death." },
                    { role = "fight", key = "4", kind = "spell", name = "Slice and Dice", races = { }, level = 10, how = "With as few combo points as possible, when another mob is nearby." },
                    { role = "fight", key = "1", kind = "spell", name = "Shank", races = { }, level = 24, how = "From 24: on cooldown, for its Energy back." },
                    { role = "fight", key = "5", kind = "spell", name = "Vanish", races = { }, level = 22, how = "From 22: your way out of a fight gone wrong." },
                    { role = "stealth", key = "2", kind = "macro", name = "rogue/opener", races = { }, level = 1, how = nil },
                    { role = "stealth", key = "3", kind = "macro", name = "rogue/pick-pocket-cheap-shot", races = { }, level = 4, how = nil },
                    { role = "stealth", key = "4", kind = "spell", name = "Sap", races = { }, level = 10, how = "Take a second humanoid out of the fight." },
                    { role = "stealth", key = "1", kind = "spell", name = "Garrote", races = { }, level = 14, how = "A bleed opener from behind." },
                    { role = "stealth", key = "5", kind = "spell", name = "Ambush", races = { }, level = 18, how = "A big opener from behind." },
                    { role = "all", key = "E", kind = "spell", name = "Kick", races = { }, level = 12, how = "Interrupt a caster." },
                    { role = "all", key = "F", kind = "spell", name = "Gouge", races = { }, level = 6, how = "Low on Energy? Gouge, step away, and come back with a full bar." },
                    { role = "all", key = "Q", kind = "macro", name = "rogue/stealth-or-riposte", races = { }, level = 1, how = nil },
                    { role = "all", key = "R", kind = "spell", name = "Evasion", races = { }, level = 8, how = "Emergency: dodge most attacks for a while." },
                    { role = "all", key = "G", kind = "spell", name = "Sprint", races = { }, level = 10, how = "Run fast: get away, or catch up." },
                    { role = "all", key = "Q", kind = "macro", name = "rogue/stealth", races = { }, level = 1, how = nil, builds = { "assassination", "assassination-group" } },
                    { role = "fight", key = "2", kind = "macro", name = "rogue/sinister-strike-then-mutilate", races = { }, level = 1, how = nil, builds = { "assassination", "assassination-group" } },
                    { role = "fight", key = "2", kind = "macro", name = "rogue/sinister-strike-then-hemorrhage", races = { }, level = 1, how = nil, builds = { "subtlety", "subtlety-group" } },
                    { role = "fight", key = "3", kind = "macro", name = "rogue/cold-blood-eviscerate", races = { }, level = 1, how = nil, builds = { "assassination", "assassination-group" } },
                    { role = "all", key = "Q", kind = "macro", name = "rogue/stealth-or-rupture", races = { }, level = 1, how = nil, builds = { "subtlety", "subtlety-group" } },
                    { role = "fight", key = "4", kind = "macro", name = "rogue/slice-then-death-mark", races = { }, level = 10, how = nil, builds = { "subtlety", "subtlety-group" } },
                    { role = "stealth", key = "3", kind = "macro", name = "rogue/pick-pocket-then-premeditation", races = { }, level = 4, how = nil, builds = { "subtlety", "subtlety-group" } },
                    { role = "all", key = "T", kind = "spell", name = "Kidney Shot", races = { }, level = 30, how = "From 30: spends your combo points to stun an enemy, 1 second for each point." },
                    { role = "fight", key = "6", kind = "spell", name = "Blind", races = { }, level = 34, how = "From 34: an enemy wanders off for 10 seconds, until something hurts it. For a second one, or to get away." },
                    { role = "all", key = "`", kind = "macro", name = "rogue/blade-flurry", races = { }, level = 32, how = nil },
                    { role = "all", key = "`", kind = "spell", name = "Backstab", races = { }, level = 4, how = "A strong builder with a dagger, from behind the enemy. Mutilate takes over at 40.", builds = { "assassination", "assassination-group" } },
                    { role = "all", key = "`", kind = "spell", name = "Preparation", races = { }, level = nil, how = "A talent, from about 35: Vanish, Evasion and Sprint are ready again at once. 10 minute wait.", builds = { "subtlety", "subtlety-group" } },
                    { role = "all", key = "Q", kind = "macro", name = "rogue/stealth", races = { }, level = 1, how = nil, builds = { "combat-group" } },
                    { role = "fight", key = "3", kind = "macro", name = "rogue/cold-blood-eviscerate", races = { }, level = 1, how = nil, builds = { "combat-group" } },
                    { role = "all", key = "F", kind = "macro", name = "rogue/gouge-then-ghostly", races = { }, level = 6, how = nil, builds = { "subtlety-group" } },
                    { role = "fight", key = "6", kind = "spell", name = "Gouge", races = { }, level = 6, how = "From 6: the enemy stands still for 4 seconds, until something hurts it. It must face you.", builds = { "subtlety-group" } },
                    { role = "all", key = "F1", kind = "spell", name = "Berserking", races = { "troll" }, level = 1, how = "You attack 10% faster for 15 seconds. For a boss or a strong enemy. 3 minute wait." },
                    { role = "all", key = "F1", kind = "spell", name = "Eureka!", races = { "gnome" }, level = 1, how = "Your abilities do 10% more and cost 10% less Energy for 8 seconds, but not your bleeds. Fill your Energy first. 2 minute wait." },
                    { role = "all", key = "F1", kind = "spell", name = "Elune's Light", races = { "night-elf" }, level = 1, how = "10% more crit chance for 15 seconds. For a boss or a strong enemy. 3 minute wait." },
                    { role = "all", key = "F1", kind = "spell", name = "Blood Fury", races = { "orc" }, level = 1, how = "10% more attack power for 15 seconds. For a boss or a strong enemy. 2 minute wait." },
                } },
            },
        },
        shaman = {
            roles = { { "solo", "Solo and damage", 0, 0 } },
            plans = {
                { slug = "ten", label = "13 keys, no modifiers", ease = { "2", "3", "4", "1", "E", "F", "Q", "R", "G", "5", "T", "6", "`" }, move = { "W", "A", "S", "D" }, bar = { "1", "2", "3", "4", "5", "6" }, keys = {
                    { role = "all", key = "2", kind = "macro", name = "shaman/solo-main", races = { }, level = 4, how = nil },
                    { role = "all", key = "3", kind = "macro", name = "shaman/interrupt-earth-shock", races = { }, level = 4, how = nil },
                    { role = "all", key = "4", kind = "spell", name = "Lightning Shield", races = { }, level = 8, how = "Keep it up, and recast it between pulls: your most mana-efficient spell." },
                    { role = "all", key = "1", kind = "macro", name = "shaman/smart-healing-wave", races = { }, level = 1, how = nil },
                    { role = "all", key = "E", kind = "spell", name = "Flame Shock", races = { }, level = 10, how = "Pull with it instead of Lightning Bolt, or on a second mob." },
                    { role = "all", key = "F", kind = "macro", name = "shaman/imbue-or-fire-nova", races = { }, level = 1, how = nil },
                    { role = "all", key = "Q", kind = "spell", name = "Stormstrike", races = { }, level = nil, how = "Enhancement talent: use it whenever it's ready." },
                    { role = "all", key = "R", kind = "spell", name = "Earthbind Totem", races = { }, level = 6, how = "Slows mobs near it: kite, or get away." },
                    { role = "all", key = "G", kind = "spell", name = "Searing Totem", races = { }, level = 10, how = "Drop it on a tough mob or a pack." },
                    { role = "all", key = "5", kind = "macro", name = "shaman/ghost-wolf", races = { }, level = 20, how = nil },
                    { role = "all", key = "2", kind = "macro", name = "shaman/bolt-main", races = { }, level = 4, how = nil, builds = { "elemental" } },
                    { role = "all", key = "E", kind = "spell", name = "Flame Shock", races = { }, level = 10, how = "Put it on a mob that will live long enough for the burn, before your bolts; on up to 3 mobs in a pack.", builds = { "elemental" } },
                    { role = "all", key = "F", kind = "macro", name = "shaman/flametongue-or-fire-nova", races = { }, level = 1, how = nil, builds = { "elemental" } },
                    { role = "all", key = "Q", kind = "spell", name = "Chain Lightning", races = { }, level = 32, how = "From 32: hits 3 enemies in a pack, and while Lightning Mastery is up it has no cooldown.", builds = { "elemental" } },
                    { role = "all", key = "R", kind = "spell", name = "Earthbind Totem", races = { }, level = 6, how = "With Earthbound (about 33) it roots mobs near it for 5 seconds when you drop it: step back and cast.", builds = { "elemental" } },
                    { role = "all", key = "4", kind = "macro", name = "shaman/lightning-then-water-shield", races = { }, level = 8, how = nil, builds = { "restoration", "restoration-group" } },
                    { role = "all", key = "E", kind = "macro", name = "shaman/shock-then-riptide", races = { }, level = 10, how = nil, builds = { "restoration", "restoration-group" } },
                    { role = "all", key = "F", kind = "macro", name = "shaman/imbue-then-swift-heal", races = { }, level = 1, how = nil, builds = { "restoration", "restoration-group" } },
                    { role = "all", key = "Q", kind = "macro", name = "shaman/chain-heal", races = { }, level = 40, how = nil, builds = { "restoration", "restoration-group" } },
                    { role = "all", key = "5", kind = "macro", name = "shaman/wolf-or-mana-tide", races = { }, level = 20, how = nil, builds = { "restoration", "restoration-group" } },
                    { role = "all", key = "T", kind = "spell", name = "Frost Shock", races = { }, level = 20, how = "From 20: slows an enemy by half for 8 seconds, for one that runs or that follows you." },
                    { role = "all", key = "6", kind = "spell", name = "Tremor Totem", races = { }, level = 18, how = "From 18: frees your group from fear and sleep. Drop it before an enemy that does that." },
                    { role = "all", key = "`", kind = "spell", name = "Cure Poison", races = { }, level = 16, how = "From 16: takes a poison off you or a friend." },
                    { role = "all", key = "6", kind = "spell", name = "Magma Totem", races = { }, level = 26, how = "From 26, in the middle of a pack: burns all within 8 yards for 20 seconds. Then Fire Nova.", builds = { "elemental" } },
                    { role = "all", key = "`", kind = "spell", name = "Tremor Totem", races = { }, level = 18, how = "From 18: frees your group from fear and sleep. Drop it before an enemy that does that.", builds = { "elemental", "restoration", "restoration-group" } },
                    { role = "all", key = "6", kind = "spell", name = "Fire Nova", races = { }, level = 12, how = "From 12, with a Fire totem down: hits every enemy within 10 yards of it. It costs a lot of mana.", builds = { "restoration", "restoration-group" } },
                    { role = "all", key = "3", kind = "macro", name = "shaman/interrupt-then-bolt", races = { }, level = 4, how = nil, builds = { "enhancement-group" } },
                    { role = "all", key = "G", kind = "macro", name = "shaman/searing-then-magma", races = { }, level = 10, how = nil, builds = { "enhancement-group" } },
                    { role = "all", key = "T", kind = "macro", name = "shaman/frost-shock-then-farseer", races = { }, level = 20, how = nil, builds = { "enhancement-group" } },
                    { role = "all", key = "F1", kind = "spell", name = "Berserking", races = { "troll" }, level = 1, how = "You attack and cast 10% faster for 15 seconds. For a boss or a strong enemy. 3 minute wait." },
                    { role = "all", key = "F1", kind = "spell", name = "Blood Fury", races = { "orc" }, level = 1, how = "10% more attack and spell power for 15 seconds. For a boss or a strong enemy. 2 minute wait." },
                } },
            },
        },
        warlock = {
            roles = { { "dps", "Damage", 0, 0 } },
            plans = {
                { slug = "ten", label = "13 keys, no modifiers", ease = { "2", "3", "4", "1", "E", "F", "Q", "R", "G", "5", "T", "6", "`" }, move = { "W", "A", "S", "D" }, bar = { "1", "2", "3", "4", "5", "6" }, keys = {
                    { role = "all", key = "2", kind = "macro", name = "warlock/dot-main", races = { }, level = 8, how = nil },
                    { role = "all", key = "3", kind = "spell", name = "Life Tap", races = { }, level = 6, how = "Low on mana but high on health? Trade health for mana." },
                    { role = "all", key = "4", kind = "macro", name = "warlock/mouseover-fear", races = { }, level = 8, how = nil },
                    { role = "all", key = "1", kind = "spell", name = "Shoot", races = { }, level = 1, how = "Your wand: finish a mob without starting a new DoT or channel. Stand still for it." },
                    { role = "all", key = "E", kind = "spell", name = "Drain Soul", races = { }, level = 10, how = "Finish a mob with it: a kill under Drain Soul gives a Soul Shard." },
                    { role = "all", key = "F", kind = "spell", name = "Drain Life", races = { }, level = 14, how = "Heals you while it hurts the mob; your filler from 30." },
                    { role = "all", key = "Q", kind = "spell", name = "Immolate", races = { }, level = 1, how = "On mobs with a lot of health, after your other DoTs." },
                    { role = "all", key = "R", kind = "spell", name = "Health Funnel", races = { }, level = 12, how = "Heals your demon. Between pulls a bandage or a new demon is often better." },
                    { role = "all", key = "G", kind = "macro", name = "warlock/mouseover-corruption", races = { }, level = 4, how = nil },
                    { role = "all", key = "5", kind = "spell", name = "Blood Fury", races = { "orc" }, level = 1, how = "More spell power for 15 seconds: use it on a tough mob." },
                    { role = "all", key = "5", kind = "spell", name = "Howl of Terror", races = { "human", "gnome", "undead", "troll" }, level = 40, how = "From 40: up to 5 enemies near you run for 10 seconds or more. The cast is 2 seconds. Then go, as they come back." },
                    { role = "all", key = "Q", kind = "spell", name = "Searing Pain", races = { }, level = 18, how = "With Demonic Brand (about 27): brand your demon's target, and its next 6 hits on it do extra damage.", builds = { "demonology", "demonology-group" } },
                    { role = "all", key = "2", kind = "macro", name = "warlock/shadow-bolt-then-incinerate", races = { }, level = 1, how = nil, builds = { "destruction" } },
                    { role = "all", key = "F", kind = "spell", name = "Conflagrate", races = { }, level = nil, how = "Talent from 25: a big hit on a target with your Immolate, which it uses up. Immolate again after.", builds = { "destruction", "destruction-group" } },
                    { role = "all", key = "R", kind = "spell", name = "Shadowburn", races = { }, level = nil, how = "Talent from 20: an instant Shadow hit to finish a mob; if it dies within 8 seconds, you get a Soul Shard.", builds = { "destruction", "destruction-group" } },
                    { role = "all", key = "G", kind = "spell", name = "Bane of Agony", races = { }, level = 8, how = "On a mob that will live a while: damage that builds up over 24 seconds. Skip it on trash that dies fast.", builds = { "destruction" } },
                    { role = "all", key = "T", kind = "spell", name = "Death Coil", races = { }, level = 42, how = "From 42: the mob runs for 3 seconds, and you heal for the damage." },
                    { role = "all", key = "6", kind = "spell", name = "Siphon Life", races = { }, level = nil, how = "A talent: drains health to you for 30 seconds. For a boss or a very strong enemy." },
                    { role = "all", key = "`", kind = "spell", name = "Curse of the Elements", races = { }, level = 20, how = "From 20, on a boss: all magic hurts it more, for 5 minutes. One warlock is enough for this." },
                    { role = "all", key = "6", kind = "spell", name = "Immolate", races = { }, level = 1, how = "Burns a mob over time. For mobs with a lot of health.", builds = { "demonology", "demonology-group" } },
                    { role = "all", key = "6", kind = "spell", name = "Hellfire", races = { }, level = 30, how = "From 30, on 3 or more enemies the tank holds: it burns them, and you too. Stop at half health.", builds = { "destruction", "destruction-group" } },
                    { role = "all", key = "2", kind = "macro", name = "warlock/bane-then-bolts", races = { }, level = 8, how = nil, builds = { "affliction-group" } },
                    { role = "all", key = "R", kind = "macro", name = "warlock/funnel-then-shadowburn", races = { }, level = 12, how = nil, builds = { "affliction-group" } },
                    { role = "all", key = "R", kind = "macro", name = "warlock/funnel-then-soul-fire", races = { }, level = 12, how = nil, builds = { "demonology-group" } },
                    { role = "all", key = "2", kind = "macro", name = "warlock/bane-then-incinerate", races = { }, level = 8, how = nil, builds = { "destruction-group" } },
                    { role = "all", key = "G", kind = "macro", name = "warlock/mouseover-corruption", races = { }, level = 4, how = nil, builds = { "destruction-group" } },
                    { role = "all", key = "F1", kind = "spell", name = "Berserking", races = { "troll" }, level = 1, how = "You cast 10% faster for 15 seconds. For a boss, or a run of Shadow Bolts. 3 minute wait." },
                    { role = "all", key = "F1", kind = "spell", name = "Eureka!", races = { "gnome" }, level = 1, how = "Direct spells such as Shadow Bolt do 10% more and cost 10% less for 8 seconds. Not your DoTs. 2 minute wait." },
                } },
            },
        },
        warrior = {
            roles = { { "battle", "Battle Stance: solo", 1, 0 }, { "defensive", "Defensive Stance: tank", 2, 0 }, { "berserker", "Berserker Stance: Arms and Fury", 3, 0 } },
            plans = {
                { slug = "ten", label = "13 keys, no modifiers", ease = { "2", "3", "4", "1", "E", "F", "Q", "R", "G", "5", "T", "6", "`" }, move = { "W", "A", "S", "D" }, bar = { "1", "2", "3", "4", "5", "6" }, keys = {
                    { role = "battle", key = "2", kind = "macro", name = "warrior/solo-main", races = { }, level = 12, how = nil },
                    { role = "defensive", key = "2", kind = "macro", name = "warrior/tank-main", races = { }, level = 10, how = nil },
                    { role = "battle", key = "3", kind = "spell", name = "Heroic Strike", races = { }, level = 1, how = "Rage dump: only when rage is about 30 or more, as it replaces your next swing." },
                    { role = "battle", key = "4", kind = "macro", name = "warrior/thunder-shout", races = { }, level = 6, how = nil },
                    { role = "battle", key = "1", kind = "spell", name = "Victory Rush", races = { }, level = 20, how = "From 20: lights up for 20 seconds after a kill. A free hit that heals you for 10% of your health." },
                    { role = "defensive", key = "4", kind = "macro", name = "warrior/thunder-shout", races = { }, level = 6, how = nil },
                    { role = "battle", key = "5", kind = "spell", name = "Cleave", races = { }, level = 20, how = "Like Heroic Strike, but hits two enemies: a rage dump when two or more are on you." },
                    { role = "defensive", key = "1", kind = "macro", name = "warrior/taunt-or-victory-rush", races = { }, level = 10, how = nil },
                    { role = "defensive", key = "3", kind = "macro", name = "warrior/revenge-block", races = { }, level = 14, how = nil },
                    { role = "defensive", key = "5", kind = "macro", name = "warrior/rage-dump", races = { }, level = 1, how = nil },
                    { role = "all", key = "E", kind = "spell", name = "Shield Bash", races = { }, level = 12, how = "Interrupt a caster. Needs a shield on." },
                    { role = "all", key = "F", kind = "macro", name = "warrior/bloodrage-shout", races = { }, level = 10, how = nil },
                    { role = "all", key = "Q", kind = "macro", name = "warrior/stance-swap", races = { }, level = 10, how = nil },
                    { role = "all", key = "R", kind = "macro", name = "warrior/hamstring-then-challenging-shout", races = { }, level = 8, how = nil },
                    { role = "all", key = "G", kind = "spell", name = "War Stomp", races = { "tauren" }, level = 1, how = "Emergency: stuns everything around you." },
                    { role = "battle", key = "3", kind = "macro", name = "warrior/heroic-strike-then-mortal-strike", races = { }, level = 1, how = nil, builds = { "arms", "arms-group" } },
                    { role = "battle", key = "4", kind = "macro", name = "warrior/thunder-shout-then-spearing-strike", races = { }, level = 6, how = nil, builds = { "arms" } },
                    { role = "battle", key = "3", kind = "macro", name = "warrior/heroic-strike-then-bloodthirst", races = { }, level = 1, how = nil, builds = { "fury", "fury-group" } },
                    { role = "all", key = "Q", kind = "macro", name = "warrior/stance-dance", races = { }, level = 10, how = nil, builds = { "arms", "fury", "fury-group", "arms-group" } },
                    { role = "all", key = "E", kind = "macro", name = "warrior/shield-bash-then-pummel", races = { }, level = 12, how = nil, builds = { "arms", "fury", "fury-group", "arms-group" } },
                    { role = "berserker", key = "2", kind = "spell", name = "Whirlwind", races = { }, level = 36, how = "Hits up to 4 enemies near you. On a pack, use Sweeping Strikes in Battle Stance first, then swap: you keep up to 25 rage, just enough.", builds = { "arms", "arms-group" } },
                    { role = "berserker", key = "2", kind = "spell", name = "Whirlwind", races = { }, level = 36, how = "Hits up to 4 enemies near you. On a pack, use it whenever it's ready; on one mob, Bloodthirst comes first.", builds = { "fury", "fury-group" } },
                    { role = "berserker", key = "3", kind = "macro", name = "warrior/heroic-strike-then-mortal-strike", races = { }, level = 1, how = nil, builds = { "arms", "arms-group" } },
                    { role = "berserker", key = "3", kind = "macro", name = "warrior/heroic-strike-then-bloodthirst", races = { }, level = 1, how = nil, builds = { "fury", "fury-group" } },
                    { role = "berserker", key = "1", kind = "spell", name = "Cleave", races = { }, level = 20, how = "The same rage dump as in Battle Stance: two or more enemies on you, and rage to spare after Whirlwind.", builds = { "arms-group" } },
                    { role = "berserker", key = "5", kind = "spell", name = "Cleave", races = { }, level = 20, how = "The same rage dump as in Battle Stance: two or more enemies on you, and rage to spare after Whirlwind.", builds = { "arms", "fury", "fury-group" } },
                    { role = "berserker", key = "4", kind = "spell", name = "Intercept", races = { }, level = 30, how = "A Charge that works in combat, for 10 rage: jump to the next mob 8 to 25 yards away and stun it for 3 seconds.", builds = { "arms", "arms-group" } },
                    { role = "berserker", key = "1", kind = "spell", name = "Victory Rush", races = { }, level = 20, how = "Lights up for 20 seconds after a kill: a free hit that heals you for 10% of your health.", builds = { "arms", "fury", "fury-group" } },
                    { role = "berserker", key = "5", kind = "spell", name = "Recklessness", races = { }, level = 50, how = "From 50: double your crit chance for 15 seconds in a hard fight, but you take 20% more damage. Ready again after 30 minutes.", builds = { "arms-group" } },
                    { role = "berserker", key = "4", kind = "spell", name = "Reckless Swings", races = { }, level = nil, how = "A talent (25): more rage from your next 4 hits, for a quarter of your base health. Only above 30%.", builds = { "fury", "fury-group" } },
                    { role = "all", key = "R", kind = "macro", name = "warrior/hamstring-then-slam", races = { }, level = 8, how = nil, builds = { "arms", "arms-group" } },
                    { role = "all", key = "R", kind = "macro", name = "warrior/hamstring-then-execute", races = { }, level = 8, how = nil, builds = { "fury", "fury-group" } },
                    { role = "all", key = "G", kind = "spell", name = "Sweeping Strikes", races = { }, level = nil, how = "Talent from about 32, Battle Stance only: on a pack, your next 5 melee attacks each hit one more enemy nearby.", builds = { "arms" } },
                    { role = "all", key = "G", kind = "spell", name = "Death Wish", races = { }, level = nil, how = "Talent from about 30: 20% more physical damage for 30 seconds, but you take 5% more. For a hard mob or two at once.", builds = { "fury", "fury-group" } },
                    { role = "battle", key = "1", kind = "spell", name = "Cleave", races = { }, level = 20, how = "Like Heroic Strike, but hits two enemies: a rage dump when two or more are on you.", builds = { "arms-group" } },
                    { role = "battle", key = "5", kind = "spell", name = "Execute", races = { }, level = 24, how = "From 24: finishes an enemy under 20% health. In a group, the kill is worth the rage.", builds = { "arms-group" } },
                    { role = "all", key = "G", kind = "spell", name = "Sweeping Strikes", races = { }, level = nil, how = "Talent from 30, Battle Stance only: on a pack, your next 5 melee attacks each hit one more enemy nearby.", builds = { "arms-group" } },
                    { role = "all", key = "T", kind = "macro", name = "warrior/disarm-then-shield-slam", races = { }, level = 18, how = nil },
                    { role = "all", key = "`", kind = "spell", name = "Shield Wall", races = { }, level = 28, how = "From 28, in Defensive Stance: 60% less damage for 12 seconds. Just before the big hits. 15 minute wait." },
                    { role = "defensive", key = "6", kind = "spell", name = "Last Stand", races = { }, level = nil, how = "A talent: 30% more health for 20 seconds, so the healer can catch up. Press it before you're nearly dead." },
                    { role = "battle", key = "6", kind = "spell", name = "Retaliation", races = { }, level = 20, how = "From 20, with several enemies in front of you: for 15 seconds you hit back at each hit. 15 minute wait." },
                    { role = "all", key = "T", kind = "spell", name = "Intimidating Shout", races = { }, level = 22, how = "From 22: enemies next to you run in fear. Your way out when you're alone. In a dungeon they bring more back.", builds = { "arms", "fury", "fury-group" } },
                    { role = "all", key = "T", kind = "spell", name = "Spearing Strike", races = { }, level = nil, how = "A talent, from about 47, Battle Stance: a hit that gives you 15 rage. Press it when you're short of rage.", builds = { "arms-group" } },
                    { role = "defensive", key = "6", kind = "spell", name = "Disarm", races = { }, level = 18, how = "From 18: takes an enemy's weapon away for 10 seconds, so it hits softer.", builds = { "arms", "arms-group", "fury", "fury-group" } },
                    { role = "berserker", key = "6", kind = "spell", name = "Recklessness", races = { }, level = 50, how = "From 50: double your crit chance for 15 seconds in a hard fight, but you take 20% more damage. Ready again after 30 minutes.", builds = { "arms" } },
                    { role = "all", key = "F1", kind = "spell", name = "Berserking", races = { "troll" }, level = 1, how = "You attack 10% faster for 15 seconds. For a boss or a strong enemy. 3 minute wait." },
                    { role = "all", key = "F1", kind = "spell", name = "Eureka!", races = { "gnome" }, level = 1, how = "Your abilities hit 10% harder and cost 10% less rage for 8 seconds, but not Rend. Have some rage first. 2 minute wait." },
                    { role = "all", key = "F1", kind = "spell", name = "Elune's Light", races = { "night-elf" }, level = 1, how = "10% more crit chance for 15 seconds. For a boss or a strong enemy. 3 minute wait." },
                    { role = "all", key = "F1", kind = "spell", name = "Blood Fury", races = { "orc" }, level = 1, how = "10% more attack power for 15 seconds. For a boss or a strong enemy. 2 minute wait." },
                } },
            },
        },
    },
    spells = {
        druid = { { "Healing Touch", 1, "trainer" }, { "Mark of the Wild", 1, "trainer" }, { "Wrath", 1, "trainer" }, { "Moonfire", 4, "trainer" }, { "Rejuvenation", 4, "trainer" }, { "Thorns", 6, "trainer" }, { "Entangling Roots", 8, "trainer" }, { "Bear Form", 10, "quest" }, { "Demoralizing Roar", 10, "trainer" }, { "Growl", 10, "quest" }, { "Maul", 10, "quest" }, { "Nature's Grasp", 10, "trainer" }, { "Teleport: Moonglade", 10, "trainer" }, { "Enrage", 12, "trainer" }, { "Regrowth", 12, "trainer" }, { "Revive", 12, "trainer" }, { "Bash", 14, "trainer" }, { "Cure Poison", 14, "quest" }, { "Aquatic Form", 16, "quest" }, { "Swipe", 16, "trainer" }, { "Faerie Fire", 18, "trainer" }, { "Hibernate", 18, "trainer" }, { "Cat Form", 20, "quest" }, { "Claw", 20, "quest" }, { "Omen of Clarity", 20, "trainer" }, { "Prowl", 20, "quest" }, { "Rebirth", 20, "trainer" }, { "Rip", 20, "quest" }, { "Shred", 20, "trainer" }, { "Starfire", 20, "trainer" }, { "Soothe Animal", 22, "trainer" }, { "Ferocious Bite", 24, "trainer" }, { "Rake", 24, "trainer" }, { "Remove Curse", 24, "trainer" }, { "Abolish Poison", 26, "trainer" }, { "Dash", 26, "trainer" }, { "Challenging Roar", 28, "trainer" }, { "Cower", 28, "trainer" }, { "Tranquility", 30, "trainer" }, { "Travel Form", 30, "trainer" }, { "Ravage", 32, "trainer" }, { "Track Humanoids", 32, "trainer" }, { "Frenzied Regeneration", 36, "trainer" }, { "Pounce", 36, "trainer" }, { "Dire Bear Form", 40, "trainer" }, { "Hurricane", 40, "trainer" }, { "Innervate", 40, "trainer" }, { "Barkskin", 44, "trainer" }, { "Gift of the Wild", 50, "trainer" }, { "Feral Charge", nil, "talent" }, { "Insect Swarm", nil, "talent" }, { "Lacerate", nil, "talent" }, { "Moonkin Form", nil, "talent" }, { "Nature's Swiftness", nil, "talent" }, { "Primal Bite", nil, "talent" }, { "Shifting Power", nil, "talent" }, { "Swiftmend", nil, "talent" }, { "Wild Growth", nil, "talent" } },
        hunter = { { "Auto Shot", 1, "trainer" }, { "Raptor Strike", 1, "trainer" }, { "Track Beasts", 1, "trainer" }, { "Aspect of the Monkey", 4, "trainer" }, { "Serpent Sting", 4, "trainer" }, { "Arcane Shot", 6, "trainer" }, { "Hunter's Mark", 6, "trainer" }, { "Concussive Shot", 8, "trainer" }, { "Aspect of the Hawk", 10, "trainer" }, { "Call Pet", 10, "quest" }, { "Dismiss Pet", 10, "quest" }, { "Feed Pet", 10, "quest" }, { "Revive Pet", 10, "quest" }, { "Tame Beast", 10, "quest" }, { "Track Humanoids", 10, "trainer" }, { "Distracting Shot", 12, "trainer" }, { "Mend Pet", 12, "trainer" }, { "Wing Clip", 12, "trainer" }, { "Eagle Eye", 14, "trainer" }, { "Eyes of the Beast", 14, "trainer" }, { "Scare Beast", 14, "trainer" }, { "Immolation Trap", 16, "trainer" }, { "Mongoose Bite", 16, "trainer" }, { "Multi-Shot", 18, "trainer" }, { "Track Undead", 18, "trainer" }, { "Aimed Shot", 20, "trainer" }, { "Aspect of the Cheetah", 20, "trainer" }, { "Disengage", 20, "trainer" }, { "Freezing Trap", 20, "trainer" }, { "Scorpid Sting", 22, "trainer" }, { "Beast Lore", 24, "trainer" }, { "Track Hidden", 24, "trainer" }, { "Rapid Fire", 26, "trainer" }, { "Track Elementals", 26, "trainer" }, { "Frost Trap", 28, "trainer" }, { "Aspect of the Beast", 30, "trainer" }, { "Feign Death", 30, "trainer" }, { "Flare", 32, "trainer" }, { "Track Demons", 32, "trainer" }, { "Explosive Trap", 34, "trainer" }, { "Viper Sting", 36, "trainer" }, { "Aspect of the Pack", 40, "trainer" }, { "Track Giants", 40, "trainer" }, { "Volley", 40, "trainer" }, { "Aspect of the Wild", 46, "trainer" }, { "Thunderstomp", 50, "trainer" }, { "Track Dragonkin", 50, "trainer" }, { "Tranquilizing Shot", 60, "trainer" }, { "Bestial Wrath", nil, "talent" }, { "Counterattack", nil, "talent" }, { "Deterrence", nil, "talent" }, { "Intimidation", nil, "talent" }, { "Scatter Shot", nil, "talent" }, { "Sniper Shot", nil, "talent" }, { "Strider Kick", nil, "talent" }, { "Summon Hawk", nil, "talent" }, { "Trueshot Aura", nil, "talent" } },
        mage = { { "Arcane Intellect", 1, "trainer" }, { "Fireball", 1, "default" }, { "Frost Armor", 1, "default" }, { "Shoot", 1, "default" }, { "Conjure Water", 4, "trainer" }, { "Frostbolt", 4, "trainer" }, { "Comprehend Scroll", 6, "trainer" }, { "Conjure Food", 6, "trainer" }, { "Fire Blast", 6, "trainer" }, { "Arcane Missiles", 8, "trainer" }, { "Polymorph", 8, "trainer" }, { "Frost Nova", 10, "trainer" }, { "Dampen Magic", 12, "trainer" }, { "Slow Fall", 12, "trainer" }, { "Arcane Explosion", 14, "trainer" }, { "Flamestrike", 16, "trainer" }, { "Amplify Magic", 18, "trainer" }, { "Remove Lesser Curse", 18, "trainer" }, { "Blink", 20, "trainer" }, { "Blizzard", 20, "trainer" }, { "Evocation", 20, "trainer" }, { "Fire Ward", 20, "trainer" }, { "Mana Shield", 20, "trainer" }, { "Study", 20, "other" }, { "Teleport: Ironforge", 20, "trainer" }, { "Teleport: Orgrimmar", 20, "trainer" }, { "Teleport: Stormwind", 20, "trainer" }, { "Teleport: Undercity", 20, "trainer" }, { "Frost Ward", 22, "trainer" }, { "Scorch", 22, "trainer" }, { "Counterspell", 24, "trainer" }, { "Cone of Cold", 26, "trainer" }, { "Conjure Mana Agate", 28, "trainer" }, { "Ice Armor", 30, "trainer" }, { "Teleport: Darnassus", 30, "trainer" }, { "Teleport: Thunder Bluff", 30, "trainer" }, { "Mage Armor", 34, "trainer" }, { "Conjure Mana Jade", 38, "trainer" }, { "Frostfire Bolt", 40, "trainer" }, { "Portal: Ironforge", 40, "trainer" }, { "Portal: Orgrimmar", 40, "trainer" }, { "Portal: Stormwind", 40, "trainer" }, { "Portal: Undercity", 40, "trainer" }, { "Conjure Mana Citrine", 48, "trainer" }, { "Portal: Darnassus", 50, "trainer" }, { "Portal: Thunder Bluff", 50, "trainer" }, { "Teleport: Dalaran", 50, "other" }, { "Arcane Brilliance", 56, "book" }, { "Conjure Mana Ruby", 58, "trainer" }, { "Polymorph: Pig", 60, "other" }, { "Polymorph: Turtle", 60, "book" }, { "Arcane Blast", nil, "talent" }, { "Arcane Power", nil, "talent" }, { "Arcane Wrath", nil, "talent" }, { "Blast Wave", nil, "talent" }, { "Cold Snap", nil, "talent" }, { "Combustion", nil, "talent" }, { "Ice Barrier", nil, "talent" }, { "Ice Block", nil, "talent" }, { "Ice Lance", nil, "talent" }, { "Presence of Mind", nil, "talent" }, { "Pyroblast", nil, "talent" } },
        paladin = { { "Devotion Aura", 1, "trainer" }, { "Holy Light", 1, "trainer" }, { "Seal of Righteousness", 1, "trainer" }, { "Blessing of Might", 4, "trainer" }, { "Judgement", 4, "trainer" }, { "Divine Protection", 6, "trainer" }, { "Holy Strike", 6, "trainer" }, { "Seal of the Crusader", 6, "trainer" }, { "Hammer of Justice", 8, "trainer" }, { "Purify", 8, "trainer" }, { "Blessing of Protection", 10, "trainer" }, { "Lay on Hands", 10, "trainer" }, { "Righteous Fury", 10, "trainer" }, { "Seal of Fury", 10, "trainer" }, { "Redemption", 12, "quest" }, { "Blessing of Wisdom", 14, "trainer" }, { "Retribution Aura", 16, "trainer" }, { "Blessing of Freedom", 18, "trainer" }, { "Blessing of Kings", 20, "trainer" }, { "Consecration", 20, "trainer" }, { "Exorcism", 20, "trainer" }, { "Flash of Light", 20, "trainer" }, { "Voice of Truth", 20, "trainer" }, { "Concentration Aura", 22, "trainer" }, { "Seal of Justice", 22, "trainer" }, { "Turn Undead", 24, "trainer" }, { "Shadow Resistance Aura", 28, "trainer" }, { "Divine Intervention", 30, "trainer" }, { "Seal of Light", 30, "trainer" }, { "Frost Resistance Aura", 32, "trainer" }, { "Divine Shield", 34, "trainer" }, { "Fire Resistance Aura", 36, "trainer" }, { "Seal of Wisdom", 38, "trainer" }, { "Summon Warhorse", 40, "quest" }, { "Cleanse", 42, "trainer" }, { "Hammer of Wrath", 44, "trainer" }, { "Blessing of Sacrifice", 46, "trainer" }, { "Holy Wrath", 50, "trainer" }, { "Greater Blessing of Might", 52, "trainer" }, { "Greater Blessing of Wisdom", 54, "trainer" }, { "Greater Blessing of Kings", 60, "trainer" }, { "Divine Favor", nil, "talent" }, { "Holy Shield", nil, "talent" }, { "Holy Shock", nil, "talent" }, { "Light's Vigil", nil, "talent" }, { "Oath of Light", nil, "talent" }, { "Repentance", nil, "talent" }, { "Seal of Command", nil, "talent" }, { "Swift Judgement", nil, "talent" }, { "Templar's Bulwark", nil, "talent" } },
        priest = { { "Lesser Heal", 1, "default" }, { "Power Word: Fortitude", 1, "trainer" }, { "Shoot", 1, "default" }, { "Smite", 1, "default" }, { "Shadow Word: Pain", 4, "trainer" }, { "Power Word: Shield", 6, "trainer" }, { "Fade", 8, "trainer" }, { "Renew", 8, "trainer" }, { "Confounding Flash", 10, "quest" }, { "Desperate Prayer", 10, "quest" }, { "Divine Grace", 10, "quest" }, { "Hex of Weakness", 10, "quest" }, { "Mind Blast", 10, "trainer" }, { "Resurrection", 10, "trainer" }, { "Starshards", 10, "other" }, { "Touch of Weakness", 10, "quest" }, { "Inner Fire", 12, "trainer" }, { "Cure Disease", 14, "trainer" }, { "Psychic Scream", 14, "trainer" }, { "Heal", 16, "trainer" }, { "Dispel Magic", 18, "trainer" }, { "Contingency Plan", 20, "quest" }, { "Dark Sacrifice", 20, "quest" }, { "Devouring Plague", 20, "trainer" }, { "Elune's Grace", 20, "quest" }, { "Fear Ward", 20, "trainer" }, { "Feedback", 20, "quest" }, { "Flash Heal", 20, "trainer" }, { "Holy Fire", 20, "trainer" }, { "Mind Soothe", 20, "trainer" }, { "Shackle Undead", 20, "trainer" }, { "Shadowguard", 20, "quest" }, { "Mind Vision", 22, "trainer" }, { "Mana Burn", 24, "trainer" }, { "Divine Spirit", 30, "trainer" }, { "Mind Control", 30, "trainer" }, { "Prayer of Healing", 30, "trainer" }, { "Shadow Protection", 30, "trainer" }, { "Abolish Disease", 32, "trainer" }, { "Shadow Word: Death", 32, "trainer" }, { "Levitate", 34, "trainer" }, { "Greater Heal", 40, "trainer" }, { "Prayer of Fortitude", 48, "book" }, { "Prayer of Shadow Protection", 56, "book" }, { "Prayer of Spirit", 60, "trainer" }, { "Holy Nova", nil, "talent" }, { "Inner Focus", nil, "talent" }, { "Mind Flay", nil, "talent" }, { "Penance", nil, "talent" }, { "Power Infusion", nil, "talent" }, { "Prayer of Mending", nil, "talent" }, { "Shadowform", nil, "talent" }, { "Silence", nil, "talent" }, { "Vampiric Embrace", nil, "talent" } },
        rogue = { { "Eviscerate", 1, "trainer" }, { "Sinister Strike", 1, "trainer" }, { "Stealth", 1, "trainer" }, { "Backstab", 4, "trainer" }, { "Pick Pocket", 4, "trainer" }, { "Gouge", 6, "trainer" }, { "Evasion", 8, "trainer" }, { "Sap", 10, "trainer" }, { "Slice and Dice", 10, "trainer" }, { "Sprint", 10, "trainer" }, { "Kick", 12, "trainer" }, { "Expose Armor", 14, "trainer" }, { "Garrote", 14, "trainer" }, { "Feint", 16, "trainer" }, { "Ambush", 18, "trainer" }, { "Poised", 18, "trainer" }, { "Crippling Poison", 20, "trainer" }, { "Instant Poison", 20, "quest" }, { "Rupture", 20, "trainer" }, { "Distract", 22, "trainer" }, { "Vanish", 22, "trainer" }, { "Detect Traps", 24, "trainer" }, { "Mind-numbing Poison", 24, "trainer" }, { "Shank", 24, "trainer" }, { "Cheap Shot", 26, "trainer" }, { "Instant Poison II", 28, "trainer" }, { "Deadly Poison", 30, "trainer" }, { "Disarm Trap", 30, "trainer" }, { "Kidney Shot", 30, "trainer" }, { "Wound Poison", 32, "trainer" }, { "Blind", 34, "trainer" }, { "Blinding Powder", 34, "trainer" }, { "Instant Poison III", 36, "trainer" }, { "Deadly Poison II", 38, "trainer" }, { "Mind-numbing Poison II", 38, "trainer" }, { "Safe Fall", 40, "trainer" }, { "Wound Poison II", 40, "trainer" }, { "Adrenaline Rush", nil, "talent" }, { "Blade Flurry", nil, "talent" }, { "Cold Blood", nil, "talent" }, { "Death Mark", nil, "talent" }, { "Ghostly Strike", nil, "talent" }, { "Hemorrhage", nil, "talent" }, { "Mutilate", nil, "talent" }, { "Premeditation", nil, "talent" }, { "Preparation", nil, "talent" }, { "Riposte", nil, "talent" }, { "Venom", nil, "talent" } },
        shaman = { { "Healing Wave", 1, "default" }, { "Lightning Bolt", 1, "default" }, { "Rockbiter Weapon", 1, "trainer" }, { "Earth Shock", 4, "trainer" }, { "Stoneskin Totem", 4, "quest" }, { "Earthbind Totem", 6, "trainer" }, { "Lightning Shield", 8, "trainer" }, { "Stoneclaw Totem", 8, "trainer" }, { "Flame Shock", 10, "trainer" }, { "Flametongue Weapon", 10, "trainer" }, { "Searing Totem", 10, "quest" }, { "Strength of Earth Totem", 10, "trainer" }, { "Ancestral Spirit", 12, "trainer" }, { "Fire Nova", 12, "trainer" }, { "Purge", 12, "trainer" }, { "Cure Poison", 16, "trainer" }, { "Tremor Totem", 18, "trainer" }, { "Call of the Elements", 20, "trainer" }, { "Frost Shock", 20, "trainer" }, { "Frostbrand Weapon", 20, "trainer" }, { "Ghost Wolf", 20, "trainer" }, { "Healing Stream Totem", 20, "quest" }, { "Lesser Healing Wave", 20, "trainer" }, { "Totemic Recall", 20, "trainer" }, { "Cure Disease", 22, "trainer" }, { "Poison Cleansing Totem", 22, "trainer" }, { "Water Breathing", 22, "trainer" }, { "Frost Resistance Totem", 24, "trainer" }, { "Far Sight", 26, "trainer" }, { "Magma Totem", 26, "trainer" }, { "Mana Spring Totem", 26, "trainer" }, { "Fire Resistance Totem", 28, "trainer" }, { "Flametongue Totem", 28, "trainer" }, { "Water Walking", 28, "trainer" }, { "Astral Recall", 30, "trainer" }, { "Call of the Ancestors", 30, "trainer" }, { "Grounding Totem", 30, "trainer" }, { "Nature Resistance Totem", 30, "trainer" }, { "Reincarnation", 30, "trainer" }, { "Windfury Weapon", 30, "trainer" }, { "Chain Lightning", 32, "trainer" }, { "Windfury Totem", 32, "trainer" }, { "Sentry Totem", 34, "trainer" }, { "Windwall Totem", 36, "trainer" }, { "Disease Cleansing Totem", 38, "trainer" }, { "Call of the Spirits", 40, "trainer" }, { "Chain Heal", 40, "trainer" }, { "Grace of Air Totem", 42, "trainer" }, { "Lightning Mastery", nil, "talent" }, { "Mana Tide Totem", nil, "talent" }, { "Nature's Swiftness", nil, "talent" }, { "Rage of the Farseer", nil, "talent" }, { "Riptide", nil, "talent" }, { "Stormstrike", nil, "talent" }, { "Water Shield", nil, "talent" } },
        warlock = { { "Demon Skin", 1, "default" }, { "Firebolt", 1, "pet: Imp" }, { "Immolate", 1, "trainer" }, { "Shadow Bolt", 1, "default" }, { "Shoot", 1, "default" }, { "Summon Imp", 1, "quest" }, { "Blood Pact", 4, "pet: Imp" }, { "Corruption", 4, "trainer" }, { "Curse of Weakness", 4, "trainer" }, { "Life Tap", 6, "trainer" }, { "Bane of Agony", 8, "trainer" }, { "Fear", 8, "trainer" }, { "Create Healthstone", 10, "trainer" }, { "Drain Soul", 10, "trainer" }, { "Summon Voidwalker", 10, "quest" }, { "Torment", 10, "pet: Voidwalker" }, { "Health Funnel", 12, "trainer" }, { "Phase Shift", 12, "pet: Imp" }, { "Curse of Recklessness", 14, "trainer" }, { "Drain Life", 14, "trainer" }, { "Fire Shield", 14, "pet: Imp" }, { "Sacrifice", 16, "pet: Voidwalker" }, { "Unending Breath", 16, "trainer" }, { "Consume Shadows", 18, "pet: Voidwalker" }, { "Create Soulstone", 18, "trainer" }, { "Searing Pain", 18, "trainer" }, { "Curse of the Elements", 20, "trainer" }, { "Demon Armor", 20, "trainer" }, { "Lash of Pain", 20, "pet: Sayaad" }, { "Rain of Fire", 20, "trainer" }, { "Ritual of Summoning", 20, "trainer" }, { "Summon Incubus", 20, "quest" }, { "Summon Succubus", 20, "quest" }, { "Eye of Kilrogg", 22, "trainer" }, { "Soothing Kiss", 22, "pet: Sayaad" }, { "Drain Mana", 24, "trainer" }, { "Sense Demons", 24, "trainer" }, { "Suffering", 24, "pet: Voidwalker" }, { "Curse of Tongues", 26, "trainer" }, { "Detect Invisibility", 26, "trainer" }, { "Seduction", 26, "pet: Sayaad" }, { "Banish", 28, "trainer" }, { "Create Firestone", 28, "trainer" }, { "Devour Magic", 30, "pet: Felhunter" }, { "Hellfire", 30, "trainer" }, { "Subjugate Demon", 30, "trainer" }, { "Summon Felhunter", 30, "quest" }, { "Lesser Invisibility", 32, "pet: Sayaad" }, { "Shadow Ward", 32, "trainer" }, { "Tainted Blood", 32, "pet: Felhunter" }, { "Create Spellstone", 36, "trainer" }, { "Spell Lock", 36, "pet: Felhunter" }, { "Howl of Terror", 40, "trainer" }, { "Summon Felsteed", 40, "quest" }, { "Death Coil", 42, "trainer" }, { "Paranoia", 42, "pet: Felhunter" }, { "Soul Fire", 48, "trainer" }, { "Inferno", 50, "quest" }, { "Bane of Doom", 60, "trainer" }, { "Ritual of Doom", 60, "quest" }, { "Summon Dreadsteed", 60, "quest" }, { "Amplify Curse", nil, "talent" }, { "Bane of Havoc", nil, "talent" }, { "Conflagrate", nil, "talent" }, { "Curse of Exhaustion", nil, "talent" }, { "Demonic Sacrifice", nil, "talent" }, { "Fel Domination", nil, "talent" }, { "Incinerate", nil, "talent" }, { "Shadowburn", nil, "talent" }, { "Siphon Life", nil, "talent" }, { "Soul Link", nil, "talent" }, { "Wrack", nil, "talent" } },
        warrior = { { "Battle Shout", 1, "trainer" }, { "Battle Stance", 1, "default" }, { "Heroic Strike", 1, "default" }, { "Charge", 4, "trainer" }, { "Rend", 4, "trainer" }, { "Thunder Clap", 6, "trainer" }, { "Hamstring", 8, "trainer" }, { "Bloodrage", 10, "trainer" }, { "Defensive Stance", 10, "quest" }, { "Sunder Armor", 10, "quest" }, { "Taunt", 10, "quest" }, { "Overpower", 12, "trainer" }, { "Shield Bash", 12, "trainer" }, { "Demoralizing Shout", 14, "trainer" }, { "Revenge", 14, "trainer" }, { "Tactical Mastery", 14, "trainer" }, { "Mocking Blow", 16, "trainer" }, { "Shield Block", 16, "trainer" }, { "Disarm", 18, "trainer" }, { "Cleave", 20, "trainer" }, { "Retaliation", 20, "trainer" }, { "Slam", 20, "trainer" }, { "Victory Rush", 20, "trainer" }, { "Intimidating Shout", 22, "trainer" }, { "Execute", 24, "trainer" }, { "Challenging Shout", 26, "trainer" }, { "Shield Wall", 28, "trainer" }, { "Berserker Rage", 30, "trainer" }, { "Berserker Stance", 30, "quest" }, { "Intercept", 30, "quest" }, { "Whirlwind", 36, "trainer" }, { "Pummel", 38, "trainer" }, { "Recklessness", 50, "trainer" }, { "Bloodthirst", nil, "talent" }, { "Concussion Blow", nil, "talent" }, { "Death Wish", nil, "talent" }, { "Last Stand", nil, "talent" }, { "Mortal Strike", nil, "talent" }, { "Piercing Howl", nil, "talent" }, { "Reckless Swings", nil, "talent" }, { "Shield Slam", nil, "talent" }, { "Spearing Strike", nil, "talent" }, { "Sweeping Strikes", nil, "talent" } },
    },
    racials = {
        ["dwarf"] = { "Stoneform", "Find Treasure" },
        ["gnome"] = { "Escape Artist", "Eureka!" },
        ["human"] = { "Will to Survive", "Perception" },
        ["night-elf"] = { "Shadowmeld", "Elune's Light" },
        ["skyborne-high-order"] = { "Read Leyline", "Walk on Air" },
        ["orc"] = { "Blood Fury", "Shatter Curse" },
        ["tauren"] = { "War Stomp", "Cultivation" },
        ["troll"] = { "Berserking", "Rapid Regeneration" },
        ["undead"] = { "Will of the Forsaken", "Cannibalize" },
        ["skyborne-windshaper"] = { "Skysight", "Walk on Air" },
    },
}
return ns.Data
