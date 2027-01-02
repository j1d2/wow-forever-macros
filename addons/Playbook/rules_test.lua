--- Tests for PlaybookRules.lua. Plain lua5.1, no runner: each Check prints ok or FAIL, and the
-- file exits 1 when any failed. Small made-up data, never the generated PlaybookData.lua.

local here = (arg and arg[0] or "addons/Playbook/rules_test.lua"):match("^(.*)/[^/]*$") or "."
local R = assert(loadfile(here .. "/PlaybookRules.lua"))("Playbook", {})

local failures = 0

--- Record one check.
-- @param name what is being checked
-- @param ok true when it passed
local function Check(name, ok)
    if ok then
        print("ok    " .. name)
    else
        failures = failures + 1
        print("FAIL  " .. name)
    end
end

--- A data macro with defaults.
-- @param fields changes
-- @return the macro
local function Macro(fields)
    local macro = { key = "warrior/x", class = "warrior", name = "X", button = "X", races = {}, level = 4,
        trees = { "any" }, use = "leveling", about = "x", body = "/cast Charge",
        spells = { { "Charge", 4, "trainer" } } }
    for key, value in pairs(fields or {}) do
        macro[key] = value
    end
    return macro
end

local DATA = {
    classes = { { "warrior", "Warrior", { { "arms", "Arms" }, { "fury", "Fury" } } }, { "mage", "Mage", {} } },
    races = { { "orc", "Orc", "Horde", "ORC" }, { "tauren", "Tauren", "Horde", "TAUREN" },
        { "undead", "Undead", "Horde", "SCOURGE" }, { "sky-a", "Skyborne (A)", "Alliance", "SKYBORNE" },
        { "sky-h", "Skyborne (H)", "Horde", "SKYBORNE" }, { "gnome", "Gnome", "Alliance", "" } },
    macros = {
        Macro({ key = "warrior/charge", name = "Charge" }),
        Macro({ key = "warrior/execute", name = "Execute", level = 24, spells = { { "Execute", 24, "trainer" } } }),
        Macro({ key = "warrior/arms", name = "Mortal", trees = { "arms" }, spells = { { "Mortal Strike", nil, "talent" } } }),
        Macro({ key = "warrior/stomp", name = "Stomp", races = { "tauren" }, spells = { { "War Stomp", nil, "racial" } } }),
        Macro({ key = "mage/bolt", class = "mage", name = "Bolt", spells = { { "Frostbolt", 4, "trainer" } } }),
        Macro({ key = "any/ping", class = "any", category = "party", name = "Ping", level = 1, spells = {},
            body = "/ping", icon = "Ability_DualWield" }),
        Macro({ key = "any/late", class = "any", category = "party", name = "Late", level = 20, spells = {},
            body = "/tm 8" }),
        Macro({ key = "any/hearth", class = "any", category = "general", name = "Hearth", level = 1, spells = {},
            body = "/use Hearthstone" }),
    },
    categories = { { "party", "Party & raid" }, { "professions", "Professions" }, { "general", "General" } },
}

-- Who the character is
Check("class: from the game's token", R.Class("WARRIOR", DATA)[2] == "Warrior" and R.Class("MONK", DATA) == nil
    and R.Class(nil, DATA) == nil)
Check("race: Scourge is Undead", R.Race("Scourge", "Horde", DATA)[1] == "undead")
Check("race: a shared token picks by faction", R.Race("Skyborne", "Alliance", DATA)[1] == "sky-a"
    and R.Race("Skyborne", "Horde", DATA)[1] == "sky-h" and R.Race("Skyborne", "Neutral", DATA) == nil)
Check("race: unknown or empty tokens find nothing", R.Race("Goblin", "Horde", DATA) == nil
    and R.Race("", "Horde", DATA) == nil and R.Race(nil, nil, DATA) == nil)
local trees = R.TreeChoices(DATA.classes[1])
Check("trees: any first, then the class's", #trees == 3 and trees[1][2] == "Any tree" and trees[3][1] == "fury"
    and #R.TreeChoices(nil) == 1)
Check("in tree: any shows all; a tree shows its own and any-tree macros",
    R.InTree(DATA.macros[3], "any") and R.InTree(DATA.macros[3], "arms") and not R.InTree(DATA.macros[3], "fury")
    and R.InTree(DATA.macros[1], "fury"))
Check("race names", R.RaceNames({ "orc" }, DATA) == "Orc" and R.RaceNames({ "orc", "tauren" }, DATA) == "Orc and Tauren"
    and R.RaceNames({ "orc", "tauren", "undead" }, DATA) == "Orc, Tauren and Undead" and R.RaceNames({}, DATA) == ""
    and R.RaceNames({ "elf" }, DATA) == "elf")

-- Normalize
Check("normalize: endings and end newlines", R.Normalize("a\r\nb\rc\n\n") == "a\nb\nc" and R.Normalize(nil) == nil)

-- Ownership
local made = { name = "Charge", body = "/cast Charge" }
local mine = { index = 121, name = "Charge", body = "/cast Charge\n" }
Check("owned: same name and text (end newline ignored) is On", R.Owned(made, { mine }, "/cast Charge").state == "on"
    and R.Owned(made, { mine }, "/cast Charge").index == 121 and R.Owned(made, { mine }, nil).state == "on")
Check("owned: a different icon is Update, the same is On", R.Owned({ name = "Charge", body = "/cast Charge", icon = 1 },
    { mine }, "/cast Charge", 2).state == "update"
    and R.Owned({ name = "Charge", body = "/cast Charge", icon = 1 }, { mine }, "/cast Charge", 1).state == "on"
    and R.Owned(made, { mine }, "/cast Charge", 2).state == "on")
Check("owned: a new name in the data is Update, and none when it isn't asked", R.Owned(made, { mine }, "/cast Charge", nil,
    "Rush").state == "update" and R.Owned(made, { mine }, "/cast Charge", nil, "Charge").state == "on")
Check("owned: newer data text is Update", R.Owned(made, { mine }, "/cast Charge\n/startattack").state == "update")
local edited = { index = 122, name = "Charge", body = "/cast Charge\n/cheer" }
Check("owned: same name, other text is Edited", R.Owned(made, { edited }, "/cast Charge").state == "edited"
    and R.Owned(made, { edited }, "/cast Charge").index == 122)
Check("owned: the exact match wins over a same-named one",
    R.Owned(made, { edited, mine }, "/cast Charge").index == 121)
local other = { index = 123, name = "Charge", body = "/wave" }
local unsure = R.Owned(made, { edited, other }, "/cast Charge")
Check("owned: two same-named, neither exact, can't be told apart", unsure.state == "unsure" and unsure.index == nil)
Check("owned: gone, or never made", R.Owned(made, { { index = 124, name = "Other", body = "/cast Charge" } }, nil) == nil
    and R.Owned(nil, { mine }, nil) == nil)
Check("name in use", R.NameInUse("Charge", { Charge = true }) and not R.NameInUse("Bolt", { Charge = true }))

-- Status
local function Who(level, knownList, race)
    local known = {}
    for _, name in ipairs(knownList) do
        known[name] = true
    end
    if race == nil then
        race = "tauren"
    end
    return { class = "warrior", race = race or nil, level = level,
        known = function(name) return known[name] == true end }
end
local function StatusOf(key, who, owned)
    for _, macro in ipairs(DATA.macros) do
        if macro.key == key then
            return R.Status(macro, who, owned, DATA)
        end
    end
end
Check("status: every spell known is Ready", StatusOf("warrior/charge", Who(4, { "Charge" })).key == "ready")
Check("status: the spellbook beats our level data", StatusOf("warrior/execute", Who(10, { "Execute" })).key == "ready")
local later = StatusOf("warrior/execute", Who(10, {}))
Check("status: a spell from a later level", later.key == "level" and later.text == "Level 24" and later.grey
    and later.why == "A spell it uses comes at level 24.")
local train = StatusOf("warrior/execute", Who(30, {}))
Check("status: the level reached but not bought", train.text == "Train it"
    and train.why == "You're the level for Execute; buy it from your class trainer.")
Check("status: a talent", StatusOf("warrior/arms", Who(30, {})).text == "Talent")
Check("status: another race's racial", StatusOf("warrior/stomp", Who(30, {}, "orc")).text == "Tauren only")
Check("status: own race, racial not known", StatusOf("warrior/stomp", Who(30, {}, "tauren")).key == "learn")
Check("status: no race known (an unmapped token) greys racial macros",
    StatusOf("warrior/stomp", Who(30, { "War Stomp" }, false)).key == "race")
Check("status: group macro by its level", StatusOf("any/late", Who(10, {})).text == "Level 20"
    and StatusOf("any/ping", Who(1, {})).key == "ready")
Check("status: ownership comes first", StatusOf("warrior/execute", Who(10, {}), { state = "on" }).key == "on"
    and StatusOf("warrior/charge", Who(4, {}), { state = "edited" }).text == "Edited"
    and StatusOf("warrior/charge", Who(4, {}), { state = "update" }).color == "f5c542"
    and StatusOf("warrior/charge", Who(4, {}), { state = "unsure" }).text == "Name taken")
local quest = R.Status(Macro({ spells = { { "Taunt", 10, "quest" } } }), Who(12, {}), nil, DATA)
local pet = R.Status(Macro({ spells = { { "Torment", 10, "pet: Voidwalker" } } }), Who(12, {}), nil, DATA)
Check("status: quest and pet spells", quest.text == "Quest" and quest.why == "Taunt comes from your level 10 class quest."
    and pet.text == "Pet")
local mixed = R.Status(Macro({ spells = { { "Charge", 4, "trainer" }, { "Execute", 24, "trainer" },
    { "Slam", 30, "trainer" } } }), Who(10, { "Charge" }), nil, DATA)
Check("status: the latest missing level shows", mixed.text == "Level 30")

-- Show filter
Check("shown: everything", R.Shown("talent", "all") and R.Shown("ready", "all"))
Check("shown: ready now", R.Shown("ready", "ready") and R.Shown("on", "ready") and R.Shown("edited", "ready")
    and not R.Shown("level", "ready"))
Check("category label", R.CategoryLabel(DATA, "party") == "Party & raid" and R.CategoryLabel(DATA, "x") == "x")
Check("has trees: only with a macro for some trees", R.HasTrees(DATA, "warrior") and not R.HasTrees(DATA, "mage"))

-- Menu and rows
local who = Who(30, { "Charge", "Execute", "War Stomp" })
who.className = "Warrior"
local function OwnedFor(macro)
    if macro.key == "warrior/execute" then
        return { index = 121, state = "update" }
    elseif macro.key == "any/ping" then
        return { index = 122, state = "on" }
    end
end
local menu = R.Menu(DATA, who, OwnedFor)
Check("menu: class, categories with macros in data order, then Turned on", #menu == 4
    and menu[1].key == "class" and menu[1].label == "Warrior" and menu[1].count == 4 and menu[1].updates == 1
    and menu[2].label == "Party & raid" and menu[2].count == 2 and menu[2].updates == 0
    and menu[3].label == "General" and menu[4].key == "on" and menu[4].label == "Turned on"
    and menu[4].count == 2 and menu[4].updates == 1)
local mageWho = { class = "mage", className = "Mage", level = 1, known = function() return false end }
local mageMenu = R.Menu({ macros = {}, categories = DATA.categories }, mageWho, function() end)
Check("menu: the class line shows even with no macros", #mageMenu == 2 and mageMenu[1].count == 0)
local classRows = R.Rows(DATA, who, { category = "class", tree = "any", show = "all" }, OwnedFor)
Check("rows: the class, by level then name", #classRows == 4 and classRows[1].macro.key == "warrior/charge"
    and classRows[2].macro.key == "warrior/arms" and classRows[4].macro.key == "warrior/execute"
    and classRows[4].owned.state == "update" and classRows[1].tag == "Warrior")
Check("rows: other classes and categories left out", (function()
    for _, row in ipairs(classRows) do
        if row.macro.class ~= "warrior" then
            return false
        end
    end
    return true
end)())
Check("rows: the tree filter", #R.Rows(DATA, who, { category = "class", tree = "fury", show = "all" }, OwnedFor) == 3)
Check("rows: show ready now", #R.Rows(DATA, Who(10, { "Charge" }), { category = "class", tree = "any", show = "ready" },
    function() end) == 1)
local partyRows = R.Rows(DATA, who, { category = "party", tree = "fury", show = "all" }, OwnedFor)
Check("rows: a category ignores the tree, keeps its own macros", #partyRows == 2 and partyRows[1].macro.key == "any/ping"
    and partyRows[1].tag == "Party & raid")
local onRows = R.Rows(DATA, who, { category = "on", tree = "fury", show = "ready" }, OwnedFor)
Check("rows: Turned on, from every line, tagged, no filters", #onRows == 2 and onRows[1].macro.key == "any/ping"
    and onRows[1].tag == "Party & raid" and onRows[2].macro.key == "warrior/execute" and onRows[2].tag == "Warrior")
Check("updatable: update rows only", #R.Updatable(onRows) == 1 and R.Updatable(onRows)[1].macro.key == "warrior/execute")
Check("rows: a group macro with no category goes under any", #R.Rows({ macros = { Macro({ key = "any/x", class = "any",
    spells = {} }) }, categories = {} }, who, { category = "any", tree = "any", show = "all" }, function() end) == 1)

-- Forget
local saved = { ["warrior/charge"] = made, ["warrior/old"] = made, ["any/gone"] = made }
local gone = R.Forget(saved, DATA)
Check("forget: keys no longer in the data", #gone == 2 and gone[1] == "any/gone" and saved["warrior/old"] == nil
    and saved["warrior/charge"] == made)

-- Versions: the highest one whose level is reached and whose spells are known.
local grow = Macro({ key = "warrior/grow", body = "/cast Charge", spells = { { "Charge", 4, "trainer" } },
    steps = { { level = 14, body = "/cast Revenge", spells = { { "Revenge", 14, "trainer" } } },
        { level = 16, body = "/cast Shield Block", spells = { { "Shield Block", 16, "trainer" } } } } })
local at12 = R.Current(grow, Who(12, { "Charge", "Revenge" }))
Check("versions: below the first step, the macro's own text", at12.body == "/cast Charge"
    and at12.version == nil and at12.nextLevel == 14 and at12.nextSpell == nil)
local untrained = R.Current(grow, Who(15, { "Charge" }))
Check("versions: a step's level reached but its spell not trained waits", untrained.body == "/cast Charge"
    and untrained.nextLevel == 14 and untrained.nextSpell == "Revenge")
local at15 = R.Current(grow, Who(15, { "Charge", "Revenge" }))
Check("versions: the step reached", at15.body == "/cast Revenge" and at15.version == 14
    and at15.spells[1][1] == "Revenge" and at15.nextLevel == 16 and at15.key == "warrior/grow")
local at20 = R.Current(grow, Who(20, { "Charge", "Revenge", "Shield Block" }))
Check("versions: the last step, nothing next", at20.body == "/cast Shield Block" and at20.version == 16
    and at20.nextLevel == nil)
local skipped = R.Current(grow, Who(16, { "Charge", "Shield Block" }))
Check("versions: a step whose spell isn't trained is skipped for a later one", skipped.version == 16
    and skipped.body == "/cast Shield Block" and skipped.nextLevel == nil and skipped.nextSpell == nil)
-- The Legacy talent Talented gives talent points up to 5 levels early, so a talent can be there before
-- the level its version waits for. Only a version that adds a talent's spell comes early.
local early = Macro({ key = "warrior/early", body = "/cast Charge", spells = { { "Charge", 4, "trainer" } },
    steps = { { level = 30, body = "/cast Slam", spells = { { "Shield Slam", nil, "talent" }, { "Charge", 4, "trainer" } } },
        { level = 40, body = "/cast Both", spells = { { "Shield Slam", nil, "talent" }, { "Charge", 4, "trainer" } } } } })
Check("versions: a talent learned early brings its version early", R.Current(early, Who(25, { "Charge", "Shield Slam" })).version == 30
    and R.Current(early, Who(24, { "Charge", "Shield Slam" })).version == nil
    and R.Current(early, Who(29, { "Charge" })).version == nil
    and R.Current(early, Who(39, { "Charge", "Shield Slam" })).version == 30
    and R.Current(early, Who(40, { "Charge", "Shield Slam" })).version == 40)
Check("versions: a trainer spell's version still waits for its level", R.Current(grow, Who(13, { "Charge", "Revenge" })).version == nil)
Check("versions: the data macro isn't changed", grow.body == "/cast Charge" and grow.version == nil)
Check("versions: a plain macro is itself", R.Current(DATA.macros[1], Who(60, { "Charge" })) == DATA.macros[1])
local versioned = R.Versions({ macros = { grow, DATA.macros[1] }, classes = DATA.classes }, Who(15, { "Charge", "Revenge" }))
Check("versions: a data copy with each macro's current version", versioned.macros[1].body == "/cast Revenge"
    and versioned.macros[2] == DATA.macros[1] and versioned.classes == DATA.classes)
local made15 = { name = "X", body = "/cast Charge" }
Check("versions: a new version is an Update", R.Owned(made15, { { index = 121, name = "X", body = "/cast Charge" } },
    at15.body).state == "update")

-- Key plans
local PLAN = { slug = "ten", label = "Ten", ease = { "2", "3", "Q" }, move = { "W" }, bar = { "1", "2", "3" },
    keys = {
        { role = "battle", key = "2", kind = "macro", name = "warrior/charge", races = {}, level = 4 },
        { role = "defensive", key = "2", kind = "macro", name = "warrior/execute", races = {}, level = 24 },
        { role = "all", key = "3", kind = "spell", name = "Heroic Strike", races = {}, level = 1, how = "Dump." },
        { role = "all", key = "Q", kind = "spell", name = "War Stomp", races = { "tauren" }, level = 1, how = "Stun." },
    } }
local KEYDATA = { macros = DATA.macros, classes = DATA.classes, races = DATA.races, categories = DATA.categories,
    keyPlans = { warrior = { roles = { { "battle", "Battle", 1 }, { "defensive", "Defensive", 2 } },
        plans = { PLAN, { slug = "big", label = "Big", ease = {}, move = {}, bar = {}, keys = {} } } } },
    spells = { warrior = { { "Heroic Strike", 1, "default" }, { "Charge", 4, "trainer" }, { "Execute", 24, "trainer" },
        { "Mortal Strike", nil, "talent" }, { "Tactical Mastery", 14, "trainer" } } },
    racials = { tauren = { "War Stomp" } } }
local block = R.KeyBlock(KEYDATA, "warrior")
Check("key plans: a class's block, none for another", block ~= nil and R.KeyBlock(KEYDATA, "mage") == nil
    and R.KeyBlock(DATA, "warrior") == nil)
Check("key plans: a plan by slug, else the first", R.PlanFor(block, "big").label == "Big"
    and R.PlanFor(block, "gone").slug == "ten" and R.PlanFor(block, nil).slug == "ten")
Check("key plans: the role for a stance, else the first", R.RoleFor(block, 2) == "defensive"
    and R.RoleFor(block, 0) == "battle" and R.RoleFor(block, nil) == "battle")
local pagedBlock = { roles = { { "solo", "Solo", 0, 1 }, { "heal", "Heal", 0, 2 } }, plans = { PLAN } }
Check("key plans: the role for a bar page", R.RoleFor(pagedBlock, 0, 2) == "heal" and R.RoleFor(pagedBlock, 0, 1) == "solo"
    and R.RoleFor(pagedBlock, 0, 5) == "solo")
local keyMenu = R.Menu(KEYDATA, who, OwnedFor)
Check("key plans: a menu line under the class", keyMenu[2].key == R.KEY_PLANS and keyMenu[2].label == "Key Plans"
    and keyMenu[2].count == nil and R.Menu(DATA, who, OwnedFor)[2].key ~= R.KEY_PLANS)

local usesList = { { level = 4, name = "Rend", rank = 1, how = "train", why = "B.", uses = "Key 3",
    usesFor = { fury = "" } } }
local furyUses, protUses = R.TrainerRows(usesList, { slug = "fury", steps = {} })[1],
    R.TrainerRows(usesList, { slug = "prot", steps = {} })[1]
Check("trainer rows: a build's own uses in place of the usual", furyUses.uses == "" and furyUses ~= usesList[1]
    and protUses == usesList[1] and usesList[1].uses == "Key 3" and R.TrainerRows(usesList, nil)[1].uses == "Key 3")

-- Keys for some talent builds: the build's row replaces the usual one on its key.
local BUILD_PLAN = { slug = "ten", label = "Ten keys, no modifiers", ease = {}, move = {}, bar = { "2" }, keys = {
    PLAN.keys[1], PLAN.keys[2], PLAN.keys[3], PLAN.keys[4],
    { role = "all", key = "3", kind = "spell", name = "Rend", races = {}, level = 4, how = "Bleed.", builds = { "arms" } },
    { role = "battle", key = "2", kind = "spell", name = "Slam", races = {}, level = 10, how = "Hit.", builds = { "fury" } },
    { role = "all", key = "Q", kind = "spell", name = "Stomp Two", races = { "orc" }, level = 1, how = "S.",
        builds = { "arms" } },
} }
local function KeyNames(plan)
    local list = {}
    for _, entry in ipairs(plan.keys) do
        list[#list + 1] = entry.key .. "=" .. entry.name
    end
    return table.concat(list, ",")
end
local armsPlan, furyPlan, protPlan = R.KeyPlanForBuild(BUILD_PLAN, "arms"), R.KeyPlanForBuild(BUILD_PLAN, "fury"),
    R.KeyPlanForBuild(BUILD_PLAN, "prot")
Check("key plan for a build: its rows replace the usual ones, in their roles and races",
    KeyNames(armsPlan) == "2=warrior/charge,2=warrior/execute,Q=War Stomp,3=Rend,Q=Stomp Two"
    and KeyNames(furyPlan) == "2=warrior/execute,3=Heroic Strike,Q=War Stomp,2=Slam"
    and KeyNames(protPlan) == "2=warrior/charge,2=warrior/execute,3=Heroic Strike,Q=War Stomp"
    and KeyNames(R.KeyPlanForBuild(BUILD_PLAN, nil)) == KeyNames(protPlan) and #BUILD_PLAN.keys == 7)
Check("key plan for a build: edits saved per build with keys of its own",
    R.KeyEditsSlot(armsPlan) == "ten@arms" and R.KeyEditsSlot(protPlan) == "ten" and armsPlan.label == "Ten keys, no modifiers"
    and R.KeyMap(armsPlan, "battle", "tauren", {})["3"].name == "Rend")
Check("key plan for a build: its name with the build's",
    R.PlanLabel(armsPlan, { label = "Arms, for leveling with a two-hander" }) == "Ten keys, no modifiers: Arms"
    and R.PlanLabel(armsPlan, { label = "Feral tank" }) == "Ten keys, no modifiers: Feral tank"
    and R.PlanLabel(protPlan, nil) == "Ten keys, no modifiers")

local map = R.KeyMap(PLAN, "battle", "tauren", {})
Check("key map: the role's keys and every role's", map["2"].name == "warrior/charge" and map["3"].name == "Heroic Strike"
    and map["3"].how == "Dump." and map.Q.name == "War Stomp" and not map["2"].edited)
Check("key map: another role, and a race without the racial",
    R.KeyMap(PLAN, "defensive", "orc", {})["2"].name == "warrior/execute" and R.KeyMap(PLAN, "battle", "orc", {}).Q == nil)
Check("key map: edits, by role on the main bar and for all roles off it",
    R.KeyMap(PLAN, "battle", "tauren", { battle = { ["2"] = { kind = "spell", name = "Charge" } },
        all = { Q = false } })["2"].name == "Charge" and R.KeyMap(PLAN, "battle", "tauren", { all = { Q = false } }).Q == nil)
Check("key map: an edit to a plan ability keeps its how", R.KeyMap(PLAN, "battle", "tauren",
    { all = { E = { kind = "spell", name = "War Stomp" } } }).E.how == "Stun.")

local edits, moved = R.Assign(PLAN, "battle", "tauren", {}, "2", { kind = "spell", name = "Heroic Strike" })
local swapped = R.KeyMap(PLAN, "battle", "tauren", edits)
Check("assign: a used ability swaps keys", moved == "3" and swapped["2"].name == "Heroic Strike"
    and swapped["3"].name == "warrior/charge" and swapped["2"].edited)
Check("assign: only that role on the main bar", R.KeyMap(PLAN, "defensive", "tauren", edits)["2"].name == "warrior/execute"
    and R.KeyMap(PLAN, "defensive", "tauren", edits)["3"].name == "Heroic Strike")
local freed = R.KeyMap(PLAN, "battle", "tauren", (R.Assign(PLAN, "battle", "tauren", {}, "T",
    { kind = "spell", name = "War Stomp" })))
Check("assign: to an empty key, the old key is freed", freed.T.name == "War Stomp" and freed.Q == nil)
local cleared = R.KeyMap(PLAN, "battle", "tauren", (R.Assign(PLAN, "battle", "tauren", {}, "3", false)))
Check("assign: leave a key free", cleared["3"] == nil and cleared["2"] ~= nil)
local same, none = R.Assign(PLAN, "battle", "tauren", { all = {} }, "3", { kind = "spell", name = "Heroic Strike" })
Check("assign: the same ability changes nothing, and edits are copied", none == nil and same.all ~= nil
    and next(same.all) == nil)

-- An ability on two keys (a page repeats an every-page key) swaps with the one on the same bar.
local TWICE = { slug = "t", ease = {}, move = {}, bar = { "2", "3" }, keys = {
    { role = "heal", key = "2", kind = "spell", name = "Renew", races = {} },
    { role = "heal", key = "3", kind = "spell", name = "Heal", races = {} },
    { role = "all", key = "F", kind = "spell", name = "Renew", races = {} },
    { role = "all", key = "G", kind = "spell", name = "Cure", races = {} },
} }
for _ = 1, 20 do -- pairs order isn't fixed, so try more than once
    local _, barOther = R.Assign(TWICE, "heal", "orc", {}, "3", { kind = "spell", name = "Renew" })
    local _, letterOther = R.Assign(TWICE, "heal", "orc", {}, "G", { kind = "spell", name = "Renew" })
    Check("assign: an ability on two keys swaps with the one on the same bar", barOther == "2" and letterOther == "F")
    local _, firstOther = R.Assign(TWICE, "heal", "orc", { all = { E = { kind = "spell", name = "Renew" } } }, "G",
        { kind = "spell", name = "Renew" })
    Check("assign: two on the same bar, the first by name", firstOther == "E")
end

-- Swaps between a main-bar key (one role) and a letter key (every role) keep the other role whole.
local CROSS = { slug = "x", ease = {}, move = {}, bar = { "1", "5" }, keys = {
    { role = "battle", key = "1", kind = "spell", name = "Cleave", races = {} },
    { role = "defensive", key = "1", kind = "spell", name = "Taunt", races = {} },
    { role = "defensive", key = "5", kind = "spell", name = "Cleave", races = {} },
    { role = "all", key = "R", kind = "spell", name = "Hamstring", races = {} },
    { role = "all", key = "G", kind = "spell", name = "War Stomp", races = {} },
} }
local ROLES = { "battle", "defensive" }
local crossEdits, _, lost = R.Assign(CROSS, "battle", "orc", {}, "R", { kind = "spell", name = "Cleave" }, ROLES)
local battleX, defensiveX = R.KeyMap(CROSS, "battle", "orc", crossEdits), R.KeyMap(CROSS, "defensive", "orc", crossEdits)
Check("cross swap: the shown role swaps", battleX.R.name == "Cleave" and battleX["1"].name == "Hamstring")
Check("cross swap: the other role keeps its bar key and reports what lost its key",
    defensiveX.R.name == "Cleave" and defensiveX["1"].name == "Taunt" and #lost == 1
    and lost[1].role == "defensive" and lost[1].name == "Hamstring")
local stompEdits, _, stompLost = R.Assign(CROSS, "battle", "orc", {}, "5", { kind = "spell", name = "War Stomp" }, ROLES)
local stompDef = R.KeyMap(CROSS, "defensive", "orc", stompEdits)
Check("cross swap: a letter key's ability to a bar key that's taken in the other role is reported",
    R.KeyMap(CROSS, "battle", "orc", stompEdits)["5"].name == "War Stomp" and stompDef.G == nil
    and stompDef["5"].name == "Cleave" and #stompLost == 1 and stompLost[1].name == "War Stomp")
local freeEdits, _, freeLost = R.Assign(CROSS, "defensive", "orc", {}, "R", { kind = "spell", name = "Taunt" }, ROLES)
local freeBattle = R.KeyMap(CROSS, "battle", "orc", freeEdits)
Check("cross swap: from the other role's view too", freeBattle.R.name == "Taunt"
    and freeBattle["1"].name == "Cleave" and #freeLost == 1 and freeLost[1].name == "Hamstring")
local emptyEdits, _, emptyLost = R.Assign(CROSS, "defensive", "orc", {}, "5", { kind = "spell", name = "War Stomp" }, ROLES)
local emptyBattle = R.KeyMap(CROSS, "battle", "orc", emptyEdits)
Check("cross swap: the other role's free bar key takes the letter key's ability", emptyBattle["5"].name == "War Stomp"
    and emptyBattle.G.name == "Cleave" and #emptyLost == 0)
Check("cross swap: no roles given, nothing else changes", select(3, R.Assign(CROSS, "battle", "orc", {}, "R",
    { kind = "spell", name = "Cleave" }))[1] == nil)

local keyWho = Who(14, { "Charge", "Heroic Strike", "War Stomp", "Tactical Mastery" })
keyWho.passive = function(name) return name == "Tactical Mastery" end
local choices = R.KeyChoices(KEYDATA, keyWho, PLAN, "battle", "tauren", {})
local byName = {}
for i, choice in ipairs(choices) do
    byName[choice.kind .. ":" .. choice.label] = choice
    choice.index = i
end
Check("choices: macros first, then spells by level, then racials", choices[1].kind == "macro"
    and byName["spell:Heroic Strike"].index < byName["spell:Charge"].index
    and byName["spell:Charge"].index < byName["spell:Execute"].index and byName["spell:War Stomp"].index == #choices)
Check("choices: where each is now", byName["macro:Charge"].where == "2" and byName["spell:Heroic Strike"].where == "3"
    and byName["spell:Execute"].where == nil and byName["macro:Charge"].name == "warrior/charge")
Check("choices: ready or not", byName["spell:Charge"].ready and not byName["spell:Execute"].ready
    and byName["spell:Execute"].level == 24)
Check("choices: no passives or unknown talents", byName["spell:Tactical Mastery"] == nil
    and byName["spell:Mortal Strike"] == nil)
Check("choices: only this class's macros", byName["macro:Bolt"] == nil and byName["macro:Ping"] == nil)

local keyState = R.KeyState(KEYDATA, keyWho, map["2"])
Check("key state: a macro ready, a spell known", keyState.ready and R.KeyState(KEYDATA, keyWho, map["3"]).ready)
local laterState = R.KeyState(KEYDATA, Who(10, {}), { kind = "spell", name = "Execute", level = 24 })
Check("key state: later, and not learned", not laterState.ready and laterState.text == "Level 24"
    and R.KeyState(KEYDATA, Who(30, {}), { kind = "spell", name = "Execute", level = 24 }).text == "Not learned")
Check("key state: a macro not in the data", not R.KeyState(KEYDATA, keyWho, { kind = "macro", name = "warrior/gone" }).ready)
local LEARNDATA = { macros = { Macro({ key = "warrior/taunt", spells = { { "Taunt", 10, "quest" } } }) },
    spells = { warrior = { { "Taunt", 10, "quest" }, { "Overpower", 12, "trainer" }, { "Shield Slam", nil, "talent" },
        { "Execute", 24, "trainer" }, { "Old Quest", nil, "quest" } } } }
local function LearnState(name, kind, level)
    return R.KeyState(LEARNDATA, Who(13, {}), { kind = kind or "spell", name = name, level = level })
end
Check("key state: a quest spell names its quest's level", LearnState("Taunt").text == "Quest"
    and LearnState("Taunt").why == "Taunt comes from your level 10 class quest."
    and LearnState("warrior/taunt", "macro").why == "Taunt comes from your level 10 class quest.")
Check("key state: a quest with no level, a trainer spell, a talent", LearnState("Old Quest").why
    == "Old Quest comes from a class quest." and LearnState("Overpower").why
    == "You're the level for Overpower; buy it from your class trainer."
    and LearnState("Shield Slam").why == "Shield Slam is a talent.")
Check("key state: the spell list's level, even for a key edited in", LearnState("Execute").text == "Level 24"
    and LearnState("Execute").why == nil and LearnState("Unlisted").text == "Not learned"
    and LearnState("Unlisted").why == nil and LearnState("Unlisted", "spell", 30).text == "Level 30")

-- Talents: how many points a step adds and the total spent after it.
local fiveStep = { tree = "Protection", name = "Shield Specialization", from = 0, to = 5, max = 5, first = 1 }
local raiseStep = { tree = "Protection", name = "Improved Thunder Clap", from = 2, to = 3, max = 3, first = 17 }
Check("talents: points to add and the total after", R.StepAdd(fiveStep) == "+5" and R.StepTotal(fiveStep) == 5
    and R.StepAdd(raiseStep) == "+1" and R.StepTotal(raiseStep) == 17)
Check("talents: a step's name line", R.StepName(fiveStep) == "Shield Specialization 5/5  |cff888888Protection, total 5|r")
Check("talents: a step's details line, one point or more", R.StepDetails(fiveStep)
    == "Add 5 points: Shield Specialization 5/5 (Protection). Total spent: 5."
    and R.StepDetails(raiseStep) == "Add 1 point: Improved Thunder Clap 3/3 (Protection). Total spent: 17.")

-- Talent ticks: what the character has done of a build, from the talents the game says they have.
-- The priest's opening steps, and a player who put a 4th point in Power in Light early.
local function Step(name, spell, from, to, max, first)
    return { tree = "Discipline", name = name, spell = spell, from = from, to = to, max = max, first = first }
end
local PRIEST = { Step("Wand Specialization", 14524, 0, 2, 2, 1), Step("Power in Light", 1309969, 0, 3, 5, 3),
    Step("Holy Precision", 1309957, 0, 1, 3, 6), Step("Mental Strength", 18551, 0, 4, 5, 7),
    Step("Meditation", 14521, 0, 3, 3, 11), Step("Inner Focus", 14751, 0, 1, 1, 14),
    Step("Mental Strength", 18551, 4, 5, 5, 15), Step("Power in Light", 1309969, 3, 5, 5, 16) }
local HAVE = { { spell = 18551, name = "Mental Strength", rank = 4 }, { spell = 14521, name = "Meditation", rank = 3 },
    { spell = 14524, name = "Wand Specialization", rank = 2 }, { spell = 1309957, name = "Holy Precision", rank = 1 },
    { spell = 1309969, name = "Power in Light", rank = 4 } }
local mine = R.TalentProgress(PRIEST, HAVE)
Check("ticks: steps the character has done, and the next one", mine.spent == 14 and mine.extra == 0
    and mine.next == 6 and mine.steps[1].done and mine.steps[2].done and mine.steps[5].done
    and not mine.steps[6].done and mine.steps[2].rank == 4)
Check("ticks: what's left, counting a point put in early", mine.steps[6].left == 1 and mine.steps[6].total == 15
    and mine.steps[7].left == 1 and mine.steps[7].total == 16 and mine.steps[8].left == 1
    and mine.steps[8].total == 17 and mine.steps[1].left == 0)
Check("ticks: nothing known, nothing ticked", R.TalentProgress(PRIEST, nil) == nil)
local fresh = R.TalentProgress(PRIEST, {})
Check("ticks: no points yet", fresh.spent == 0 and fresh.next == 1 and fresh.steps[1].left == 2
    and fresh.steps[1].total == 2 and fresh.steps[8].left == 2 and fresh.steps[8].total == 17)
-- A talent the game names but whose spell differs from the data's is matched by name; points the
-- build never asks for (another talent, or past the build's top rank) are counted apart.
local odd = R.TalentProgress(PRIEST, { { spell = 1, name = "Inner Focus", rank = 1 },
    { spell = 1309957, name = "Holy Precision", rank = 3 }, { spell = 2, name = "Martyrdom", rank = 2 } })
Check("ticks: matched by name, and points outside the build", odd.steps[6].done and odd.steps[3].done
    and odd.spent == 6 and odd.extra == 4 and odd.next == 1)
-- Which talents those are: name, points past the plan, and the tree, by spell or else by name.
local TREES = { { "Discipline", 2, "Martyrdom" }, { "Holy", 99, "Holy Precision" } }
Check("ticks: the talents outside the build", #odd.outside == 2 and odd.outside[1].name == "Holy Precision"
    and odd.outside[1].points == 2 and odd.outside[1].planned == 1 and odd.outside[2].name == "Martyrdom"
    and odd.outside[2].points == 2 and odd.outside[2].planned == 0 and #mine.outside == 0)
local outsideLines = R.OutsideLines(odd, TREES)
Check("ticks: a line for each of them", #outsideLines == 2 and outsideLines[1] == "Holy Precision (Holy): 2 more than the plan's 1"
    and outsideLines[2] == "Martyrdom (Discipline): 2"
    and R.OutsideLines(odd, nil)[2] == "Martyrdom: 2" and #R.OutsideLines(nil, TREES) == 0
    and R.OutsideLines({ outside = { { spell = 7, points = 1, planned = 0 } } }, TREES)[1] == "A talent with no name: 1")
Check("ticks: what the details box says about them", R.OutsideText(odd, TREES)
    == "Outside this plan: Holy Precision (Holy): 2 more than the plan's 1; Martyrdom (Discipline): 2."
    and R.OutsideText(mine, TREES) == "" and R.OutsideText(nil, TREES) == ""
    and R.OutsideText({ outside = { { name = "A", points = 1, planned = 0 }, { name = "B", points = 1, planned = 0 },
        { name = "C", points = 1, planned = 0 }, { name = "D", points = 1, planned = 0 }, { name = "E", points = 1, planned = 0 },
        { name = "F", points = 1, planned = 0 } } }, nil) == "Outside this plan: A: 1; B: 1; C: 1; D: 1; and 2 more talents.")
local all = R.TalentProgress({ PRIEST[1] }, { { spell = 14524, name = "Wand Specialization", rank = 2 } })
Check("ticks: every step done", all.next == nil)

Check("ticks: a row's points", R.StepAdd(PRIEST[1], mine.steps[1]) == R.DONE_MARK
    and R.StepAdd(PRIEST[8], mine.steps[8]) == "+1" and R.StepAdd(PRIEST[8]) == "+2")
-- Points placed but not applied: only the steps past the applied rank wait for Apply.
local placing = R.TalentProgress(PRIEST, { { spell = 14524, name = "Wand Specialization", rank = 2, applied = 2 },
    { spell = PRIEST[2].spell, name = "Power in Light", rank = 5, applied = 3 } })
Check("ticks: placed but not applied", not placing.steps[1].pending and placing.steps[2].done
    and not placing.steps[2].pending and placing.steps[8].done and placing.steps[8].pending
    and not mine.steps[1].pending and not mine.steps[8].pending)
Check("ticks: a placed step's tick and words", R.StepAdd(PRIEST[8], placing.steps[8]) == ""
    and R.StepAdd(PRIEST[2], placing.steps[2]) == R.DONE_MARK
    and R.StepName(PRIEST[8], placing.steps[8]) == "Power in Light 5/5  |cff888888Discipline, not applied yet|r"
    and R.StepDetails(PRIEST[8], placing.steps[8]) == "Not applied yet: Power in Light 5/5 (Discipline).")
Check("ticks: a row's name line", R.StepName(PRIEST[1], mine.steps[1])
    == "Wand Specialization 2/2  |cff888888Discipline, done|r"
    and R.StepName(PRIEST[8], mine.steps[8]) == "Power in Light 5/5  |cff888888Discipline, total 17|r")
Check("ticks: a step's details", R.StepDetails(PRIEST[2], mine.steps[2]) == "Done: Power in Light 3/5 (Discipline)."
    and R.StepDetails(PRIEST[8], mine.steps[8]) == "Add 1 point: Power in Light 5/5 (Discipline). Total spent: 17."
    and R.StepDetails(PRIEST[6], mine.steps[6]) == "Add 1 point: Inner Focus 1/1 (Discipline). Total spent: 15.")
Check("ticks: a step's meta line", R.StepMeta(PRIEST[2], mine.steps[2]) == "You have 4/5."
    and R.StepMeta(PRIEST[8], mine.steps[8]) == "You have 4/5." and R.StepMeta(PRIEST[6], mine.steps[6]) == ""
    and R.StepMeta(PRIEST[8], fresh.steps[8]) == "Raises it from 3/5, earlier in the plan."
    and R.StepMeta(PRIEST[8]) == "Raises it from 3/5, earlier in the plan." and R.StepMeta(PRIEST[1]) == "")
Check("ticks: the status line", R.TalentStatus(PRIEST, mine) == "Next: Inner Focus.\nYou've spent 14 points."
    and R.TalentStatus(PRIEST, nil) == ""
    and R.TalentStatus(PRIEST, mine, true) == "Next: Inner Focus.\n14 points. Click Apply to save."
    and R.TalentStatus({ PRIEST[1] }, all) == "Every step is done.\nYou've spent 2 points."
    and R.TalentStatus(PRIEST, odd) == "Next: Wand Specialization.\nYou've spent 6 points.\n"
        .. "4 of them are outside this plan."
    and R.TalentStatus(PRIEST, R.TalentProgress(PRIEST, { { spell = 2, name = "Martyrdom", rank = 1 } }))
        == "Next: Wand Specialization.\nYou've spent 1 point.\n1 of them is outside this plan.")

-- Trainer: the rows a build sees, where the list opens, and a row's name line.
local TRAINER = {
    { level = 1, name = "Heroic Strike", rank = 1, how = "start", talent = false },
    { level = 10, name = "Taunt", rank = 1, how = "quest", talent = false },
    { level = 18, name = "Thunder Clap", rank = 2, how = "train", talent = false },
    { level = 18, name = "Disarm", rank = 1, how = "train", talent = false },
    { level = 20, name = "Slam", rank = 1, how = "skip", talent = false },
    { level = 48, name = "Shield Slam", rank = 2, how = "train", talent = true },
}
local prot = { steps = { { name = "Shield Slam" } } }
Check("trainer: a talent's spell only with a build that takes it", #R.TrainerRows(TRAINER, prot) == 6
    and #R.TrainerRows(TRAINER, { steps = {} }) == 5 and #R.TrainerRows(TRAINER, nil) == 5)
local ALT = { { level = 20, name = "Plague", rank = 1, how = "skip", talent = false, uses = "", why = "Most skip it.",
    alt = { shadow = { how = "train", why = "Shadow casts it." } } } }
local shadowRow, discRow = R.TrainerRows(ALT, { slug = "shadow", steps = {} })[1],
    R.TrainerRows(ALT, { slug = "disc", steps = {} })[1]
Check("trainer: a build with its own verdict", shadowRow.how == "train" and shadowRow.why == "Shadow casts it."
    and shadowRow.name == "Plague" and discRow.how == "skip" and discRow.why == "Most skip it."
    and ALT[1].how == "skip" and R.TrainerRows(ALT, nil)[1].how == "skip")
Check("trainer: opens at the first row of the highest level reached", R.TrainerStart(TRAINER, 19) == 3
    and R.TrainerStart(TRAINER, 18) == 3 and R.TrainerStart(TRAINER, 20) == 5 and R.TrainerStart(TRAINER, 1) == 1
    and R.TrainerStart(TRAINER, 60) == 6 and R.TrainerStart({}, 30) == 1
    and R.TrainerStart({ { level = 4 } }, 2) == 1)
-- Ranks the character has: the game's answer for each, and every rank under the highest one.
local RANKS = { { level = 1, name = "Holy Light", rank = 1, spell = 1, how = "start" },
    { level = 6, name = "Holy Light", rank = 2, spell = 2, how = "train" },
    { level = 14, name = "Holy Light", rank = 3, spell = 3, how = "train" },
    { level = 20, name = "Sense Undead", rank = 1, spell = 4, how = "skip" },
    { level = 30, name = "Holy Shock", rank = 2, spell = 5, how = "train", talent = true },
    { level = 34, name = "Divine Shield", rank = 1, spell = 6, how = "train" },
    { level = 40, name = "Holy Light", rank = 4, spell = 7, how = "train" } }
local function Has(...)
    local set = {}
    for _, id in ipairs({ ... }) do
        set[id] = true
    end
    return function(id) return set[id] == true end
end
local learned = R.TrainerLearned(RANKS, Has(3, 4))
Check("trainer: learned ranks, with the ones under them", learned[RANKS[1]] and learned[RANKS[2]] and learned[RANKS[3]]
    and learned[RANKS[4]] and not learned[RANKS[5]] and not learned[RANKS[6]] and not learned[RANKS[7]])
Check("trainer: what's left to train", R.TrainerStatus(RANKS, learned, 34) == "Your level: 34. 1 to train: Divine Shield."
    and R.TrainerStatus(RANKS, R.TrainerLearned(RANKS, Has(1)), 34) == "Your level: 34. 3 to train, the first at level 6."
    and R.TrainerStatus(RANKS, R.TrainerLearned(RANKS, Has(3, 6)), 34) == "Your level: 34. Nothing to train right now."
    and R.TrainerStatus(RANKS, R.TrainerLearned(RANKS, Has(2, 6)), 34) == "Your level: 34. 1 to train: Holy Light, rank 3."
    and R.TrainerStatus(RANKS, {}, 34) == "Your level: 34")
Check("trainer: a learned row's name line", R.TrainerName(RANKS[3], true) == "Holy Light |cff888888Rank 3|r  "
    .. R.DONE_MARK .. " |cff999999Learned|r")
Check("trainer: name lines with rank and verdict", R.TrainerName(TRAINER[3]) == "Thunder Clap |cff888888Rank 2|r  |cff33dd33Train|r"
    and R.TrainerName(TRAINER[2]) == "Taunt  |cffffd100Class quest|r"
    and R.TrainerName(TRAINER[5]) == "Slam  |cff999999Skip|r"
    and R.TrainerName({ name = "Odd", rank = 1, how = "nope" }) == "Odd  |cff999999Skip|r"
    and R.TrainerName({ name = "Prayer", rank = 1, how = "book" }) == "Prayer  |cffffd100From a book|r"
    and R.TrainerName({ name = "Stars", rank = 1, how = "other" }) == "Stars  |cffffd100Not from the trainer|r")
local trainerMenu = R.Menu({ macros = DATA.macros, categories = DATA.categories, trainer = { warrior = TRAINER } }, who,
    OwnedFor)
Check("trainer: a menu line under the class", trainerMenu[2].key == R.TRAINER and trainerMenu[2].label == "Trainer"
    and R.TrainerList(DATA, "warrior") == nil and R.Menu(DATA, who, OwnedFor)[2].key ~= R.TRAINER)

-- How to play: roles for a build, each step with its key and whether it's usable yet.
do
    local macros = {
        Macro({ key = "warrior/shout", name = "Thunder", button = "Thunder Shout", body = "/cast Thunder Clap",
            spells = { { "Thunder Clap", 6, "trainer" } } }),
    }
    local tank = { slug = "tank", label = "Tank", keyRoles = { "defensive", "battle" }, builds = { "prot" }, whens = {
        { slug = "pack", label = "Pack", goal = "Hold.", tips = {
            { kind = "do", name = "Mark", races = {}, text = "Skull." },
            { kind = "macro", name = "warrior/shout", races = {}, text = "First." },
            { kind = "spell", name = "Thunder Clap", races = {}, text = "Same key." },
            { kind = "spell", name = "Charge", races = {}, text = "In Battle Stance." },
            { kind = "spell", name = "Shield Wall", races = {}, text = "Later." },
            { kind = "avoid", name = "Fear", races = {}, text = "No." },
            { kind = "spell", name = "War Stomp", races = { "tauren" }, text = "Stun." },
        } } } }
    local solo = { slug = "solo", label = "Solo", keyRoles = { "battle" }, builds = { "arms" }, whens = {} }
    local playData = { macros = macros, play = { warrior = { tank, solo } }, spells = { warrior = {
        { "Thunder Clap", 6, "trainer" }, { "Shield Wall", 28, "trainer" }, { "Charge", 4, "trainer" } } } }
    Check("play: roles for the build", #R.PlayRoles(playData, "warrior", "prot") == 1
        and R.PlayRoles(playData, "warrior", "arms")[1] == solo and #R.PlayRoles(playData, "warrior", "fury") == 0
        and #R.PlayRoles(playData, "mage", "prot") == 0 and #R.PlayRoles({}, "warrior", nil) == 0)
    Check("play: pick by slug, else the first", R.BySlug({ tank, solo }, "solo") == solo
        and R.BySlug({ tank, solo }, "gone") == tank and R.BySlug({}, "x") == nil)
    local plan = { slug = "ten", ease = {}, move = {}, bar = { "1", "4" }, keys = {
        { role = "defensive", key = "4", kind = "macro", name = "warrior/shout", races = {} },
        { role = "battle", key = "1", kind = "spell", name = "Charge", races = {} },
        { role = "all", key = "G", kind = "spell", name = "War Stomp", races = { "tauren" } },
        { role = "all", key = "E", kind = "macro", name = "warrior/gone", races = {} } } }
    local view = { plan = plan, edits = {}, block = { roles = { { "battle", "Battle Stance: solo", 1, 0 },
        { "defensive", "Defensive Stance", 2, 0 } } } }
    local tauren = Who(22, { "Thunder Clap", "Charge", "War Stomp" })
    tauren.race = "tauren"
    local steps = R.PlaySteps(playData, tauren, view, tank, tank.whens[1])
    Check("play: keys, by the thing itself, then through its macro, then the next key role", #steps == 7
        and steps[1].key == nil and steps[2].key == "4" and steps[2].bar == "Defensive Stance"
        and steps[3].key == "4" and steps[4].key == "1" and steps[4].bar == "Battle Stance"
        and steps[5].key == nil and steps[6].key == nil and steps[7].key == "G" and steps[7].bar == nil)
    Check("play: what comes later", steps[2].later == nil and steps[5].later == "Level 28" and steps[1].later == nil
        and steps[6].later == "Not learned")
    Check("play: name lines", R.PlayName(steps[1]) == "Mark"
        and R.PlayName(steps[2]) == "Thunder Shout  |cffaaaaaain Defensive Stance|r"
        and R.PlayName(steps[3]):find("  |cffaaaaaapress Thunder Shout in Defensive Stance|r", 1, true) ~= nil
        and R.PlayName(steps[5]) == "Shield Wall  |cffffd100Level 28|r"
        and R.PlayName(steps[6]):find("|cffff5a5aFear|r", 1, true) == 1 and R.PlayName(steps[7]) == "War Stomp"
        and R.PlayName({ kind = "spell", name = "Disarm" }) == "Disarm  |cffaaaaaaclick to give it a key|r")
    Check("play: where a key is, in words", R.PlayWhere({ bar = "Page 2" }) == "on Page 2" and R.PlayWhere({}) == ""
        and steps[3].via ~= nil and steps[2].via == nil and steps[2].keyRole == "defensive" and steps[4].keyRole == "battle")
    Check("play: the key column's words", R.PlayMark(steps[1]) == "Tip" and R.PlayMark(steps[2]) == nil
        and R.PlayMark(steps[5]) == "No key" and R.PlayMark(steps[6]):find("Don't", 1, true) ~= nil)
    local page = R.PlayRows(playData, tauren, view, tank)
    Check("play: the page is headings, then steps in the order written", #page == 8
        and page[1].heading == tank.whens[1].label and page[1].goal == tank.whens[1].goal and page[2].name == "Mark"
        and page[6].name == "Shield Wall" and page[7].name == "Fear" and page[8].name == "War Stomp"
        and page[2].when == tank.whens[1].label and page[1].when == nil)
    view.edits = { all = { T = { kind = "macro", name = "warrior/shout" }, B = { kind = "macro", name = "warrior/shout" } },
        defensive = { ["4"] = false } }
    local orc = Who(22, { "Thunder Clap" })
    orc.race = "orc"
    local moved = R.PlaySteps(playData, orc, view, tank, tank.whens[1])
    Check("play: a player's own keys, the first of two, and no other race's step", #moved == 6 and moved[2].key == "B"
        and moved[2].bar == nil)
    view.edits = { battle = { ["4"] = { kind = "macro", name = "warrior/shout" } } }
    local both = R.PlaySteps(playData, orc, view, tank, tank.whens[1])
    Check("play: the same key in two of the role's stances names neither", both[2].key == "4" and both[2].bar == nil)
    view.edits, view.block.roles[1][3] = {}, 0
    Check("play: a role with no stance or page isn't named", R.PlaySteps(playData, tauren, view, tank, tank.whens[1])[4].key == "1"
        and R.PlaySteps(playData, tauren, view, tank, tank.whens[1])[4].bar == nil)
    Check("play: no key plan, no keys", R.PlaySteps(playData, orc, nil, tank, tank.whens[1])[2].key == nil)
    local menu = R.Menu({ macros = macros, categories = {}, play = playData.play }, orc, function() return nil end)
    Check("play: a menu line under the class", menu[2].key == R.PLAY and menu[2].label == "How to Play")
end

-- The real generated data: every macro's class is known (or the group's), its races exist, and
-- it gets a status for a character of its class who knows nothing yet and for one who knows it all.
-- The classes each race with a damage racial can be (data/races.txt; the addon's data leaves them out).
local RACE_CLASSES = {
    troll = { "hunter", "mage", "priest", "rogue", "shaman", "warlock", "warrior" },
    gnome = { "mage", "priest", "rogue", "warlock", "warrior" },
    ["night-elf"] = { "druid", "hunter", "priest", "rogue", "warrior" },
    orc = { "hunter", "mage", "rogue", "shaman", "warlock", "warrior" },
}
local realNs = {}
local real = assert(loadfile(here .. "/PlaybookData.lua"))("Playbook", realNs)
for _, name in ipairs({ "PlaybookTalentData.lua", "PlaybookTrainerData.lua", "PlaybookSteps.lua" }) do
    assert(loadfile(here .. "/" .. name))("Playbook", realNs)
end
local realOk, races = #real.macros > 0, {}
for _, row in ipairs(real.races) do
    races[row[1]] = true
end
for _, macro in ipairs(real.macros) do
    local classKnown = macro.class == R.ANY or R.Class(macro.class:upper(), real) ~= nil
    for _, race in ipairs(macro.races) do
        realOk = realOk and races[race] == true
    end
    local none = R.Status(macro, { class = macro.class, race = macro.races[1], level = 1,
        known = function() return false end }, nil, real)
    local all = R.Status(macro, { class = macro.class, race = macro.races[1], level = 60,
        known = function() return true end }, nil, real)
    realOk = realOk and classKnown and #macro.button <= 16 and none.text ~= nil and all.key == "ready"
end
-- The warrior's trainer list: in level order, every row's verdict one Playbook can show.
local realTrainer = R.TrainerList(real, "warrior")
local trainerOk, lastLevel = realTrainer ~= nil and #realTrainer > 0, 0
for _, row in ipairs(realTrainer or {}) do
    trainerOk = trainerOk and row.level >= lastLevel and R.TRAINER_HOW[row.how] ~= nil and row.why ~= ""
    lastLevel = row.level
end
Check("real data: the warrior's trainer list", trainerOk)
-- Every talent build of a class with How to Play steps has a role, every situation fits the screen, and
-- the menu has room for every line.
local playOk, menuOk, playRoles = true, true, {}
for class in pairs(real.play) do
    menuOk = menuOk and #R.Menu(real, { class = class, className = class }, function() return nil end) <= 8
    for _, build in ipairs(R.TalentBuilds(real, class)) do
        local roles = R.PlayRoles(real, class, build.slug)
        local skipped = {} -- spells Trainer tells this build to leave: no step may count on one
        for _, row in ipairs(R.TrainerRows(R.TrainerList(real, class), build)) do
            skipped[row.name] = row.how == "skip"
        end
        playOk = playOk and #roles > 0
        for _, role in ipairs(roles) do
            playRoles[class] = (playRoles[class] or 0) + 1
            for _, when in ipairs(role.whens) do
                for _, race in ipairs(real.races) do -- what one race sees, as the screen shows it
                    local shown = #R.PlaySteps(real, { class = class, race = race[1], level = 60,
                        known = function() return true end }, nil, role, when)
                    playOk = playOk and shown >= 1 and shown <= 7
                end
                for _, tip in ipairs(when.tips) do
                    playOk = playOk and not (tip.kind == "spell" and skipped[tip.name])
                end
            end
        end
    end
end
-- A swap macro's step, as a warrior levels: Challenging Shout is dimmed on R until 26, then live there.
local function Shout(level)
    local shoutWho = { class = "warrior", race = "orc", level = level, known = function(name)
        return name ~= "Challenging Shout" or level >= 26
    end }
    local role = R.PlayRoles(real, "warrior", "protection")[1]
    local block = R.KeyBlock(real, "warrior")
    local view = { block = block, plan = R.KeyPlanForBuild(block.plans[1], "protection"), edits = {} }
    for _, step in ipairs(R.PlaySteps(R.Versions(real, shoutWho), shoutWho, view, role, R.BySlug(role.whens, "trouble"))) do
        if step.name == "Challenging Shout" then
            return step
        end
    end
end
Check("real data: a spell its key's macro gets later is dimmed on that key, then live", Shout(22).key == "R"
    and Shout(22).later == "Level 26" and Shout(26).key == "R" and Shout(26).later == nil)
-- Roles over all of a class's builds, so a role two builds share counts twice. A class is added here with its steps.
local PLAY_ROLES = { warrior = 12, priest = 14, mage = 15, paladin = 11, hunter = 12, rogue = 12, shaman = 13, druid = 14, warlock = 12 }
for class, count in pairs(PLAY_ROLES) do
    playOk = playOk and playRoles[class] == count
end
for class in pairs(playRoles) do
    playOk = playOk and PLAY_ROLES[class] ~= nil
end
Check("real data: How to Play covers every build of its classes", playOk and menuOk)
-- A Discipline healer's keys: the heal page first, a letter key on both pages, and the solo page for the
-- rest. A spell its key's macro gets later is dimmed on that key until then.
local function HealKeys(level)
    local later = { Penance = 30, ["Prayer of Healing"] = 30 }
    local healWho = { class = "priest", race = "undead", level = level, known = function(name)
        return level >= (later[name] or 1)
    end }
    local role = R.PlayRoles(real, "priest", "discipline")[1]
    local block, steps = R.KeyBlock(real, "priest"), {}
    local view = { block = block, plan = R.KeyPlanForBuild(block.plans[1], "discipline"), edits = {} }
    for _, when in ipairs(role.whens) do
        for _, step in ipairs(R.PlaySteps(R.Versions(real, healWho), healWho, view, role, when)) do
            steps[step.name] = step
        end
    end
    return steps
end
local function On(step, key, bar, dimmed)
    return step ~= nil and step.key == key and step.bar == bar and (step.later ~= nil) == dimmed
end
local at24, at30 = HealKeys(24), HealKeys(30)
Check("real data: a priest healer's keys and pages", On(at24["priest/heal"], "4", "Page 2", false)
    and On(at24["priest/mouseover-shield"], "Q", nil, false)
    and On(at24["priest/cure-disease"], "6", "Page 1", false) and at24["Desperate Prayer"] == nil)
Check("real data: a priest healer's level 30 spells are dimmed on their keys, then live",
    On(at24.Penance, "2", "Page 2", true) and On(at30.Penance, "2", "Page 2", false)
    and On(at24["Prayer of Healing"], "6", "Page 2", true) and On(at30["Prayer of Healing"], "6", "Page 2", false))
Check("real data: classes, races and statuses for every macro", realOk
    and R.Race("Scourge", "Horde", real)[1] == "undead")

-- From the game's race token to what Key Plans offers for a key, with the racials known by name.
for _, want in ipairs({ { "NightElf", "Alliance", "Shadowmeld", "Elune's Light" },
    { "Gnome", "Alliance", "Escape Artist", "Eureka!" }, { "Dwarf", "Alliance", "Stoneform", "Find Treasure" },
    { "Human", "Alliance", "Will to Survive", "Perception" }, { "Troll", "Horde", "Berserking", "Rapid Regeneration" } }) do
    local race = R.Race(want[1], want[2], real)[1]
    local who = { class = "warrior", race = race, level = 30, known = function() return true end }
    local offered = {}
    for _, choice in ipairs(R.KeyChoices(real, who, real.keyPlans.warrior.plans[1], "battle", race, {})) do
        offered[choice.name] = choice.kind == "spell" and choice.ready
    end
    Check("real data: Key Plans offers a " .. race .. " both racials", offered[want[3]] == true and offered[want[4]] == true)
end

-- A race's damage racial sits on F1, in every talent build and role of every class the race can be.
-- An orc warlock's Blood Fury was on 5 first, and stays there.
local DAMAGE_RACIALS = { troll = "Berserking", gnome = "Eureka!", ["night-elf"] = "Elune's Light", orc = "Blood Fury" }
local function RacialKey(race, class)
    return race == "orc" and class == "warlock" and "5" or "F1"
end
for race, racial in pairs(DAMAGE_RACIALS) do
    local missing, seen = {}, 0
    for _, row in ipairs(real.races) do
        for _, class in ipairs(row[1] == race and RACE_CLASSES[race] or {}) do
            local block = R.KeyBlock(real, class)
            for _, build in ipairs(R.TalentBuilds(real, class)) do
                local plan = R.KeyPlanForBuild(R.PlanFor(block), build.slug)
                for _, role in ipairs(block.roles) do
                    local entry = R.KeyMap(plan, role[1], race, {})[RacialKey(race, class)]
                    seen = seen + 1
                    if not (entry and entry.kind == "spell" and entry.name == racial) then
                        missing[#missing + 1] = class .. " " .. build.slug .. " " .. role[1]
                    end
                end
            end
        end
    end
    Check("real data: " .. racial .. " is on its key for every " .. race, seen > 0 and #missing == 0)
end

-- How to Play has a step for it in every role, showing that key. NO_STEP lists the roles left out on purpose
-- (why is in each play.txt): a racial that does nothing much there, or that its tooltip doesn't say helps heals.
local NO_STEP = {
    ["troll mage frost-farm"] = true,
    ["gnome warlock affliction-dps"] = true, ["gnome warlock affliction-solo"] = true,
    ["orc shaman off-heal"] = true, ["orc shaman resto-heal"] = true,
    ["night-elf druid resto-heal"] = true,
    ["night-elf priest disc-heal"] = true, ["night-elf priest holy-heal"] = true,
    ["night-elf priest holy-group-heal"] = true, ["night-elf priest shadow-heal"] = true,
}
for race, racial in pairs(DAMAGE_RACIALS) do
    local wrong = {}
    for _, class in ipairs(RACE_CLASSES[race]) do
        local who = { class = class, race = race, level = 60, known = function() return true end }
        local block = R.KeyBlock(real, class)
        for _, build in ipairs(R.TalentBuilds(real, class)) do
            local view = { block = block, plan = R.KeyPlanForBuild(R.PlanFor(block), build.slug), edits = {} }
            for _, role in ipairs(R.PlayRoles(real, class, build.slug)) do
                local key
                for _, when in ipairs(role.whens) do
                    for _, step in ipairs(R.PlaySteps(real, who, view, role, when)) do
                        key = step.name == racial and (step.key or "none") or key
                    end
                end
                local name = race .. " " .. class .. " " .. role.slug
                if key ~= (not NO_STEP[name] and RacialKey(race, class) or nil) then
                    wrong[#wrong + 1] = name .. " " .. tostring(key)
                end
            end
        end
    end
    Check("real data: How to Play says when to press " .. racial .. (#wrong > 0 and ": " .. table.concat(wrong, ", ") or ""),
        #wrong == 0)
end

if failures > 0 then
    print(string.format("%d check(s) failed", failures))
    os.exit(1)
end
print("all passed")
