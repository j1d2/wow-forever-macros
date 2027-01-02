--- Tests for tools/macros.lua. Plain lua5.1, no runner: each Check prints ok or FAIL, and the
-- file exits 1 when any failed. Uses small made-up data, never the repo's data/ files, except
-- one load of the real data/ to prove it parses.

local here = (arg and arg[0] or "tools/macros_test.lua"):match("^(.*)/[^/]*$") or "."
local M = dofile(here .. "/macros.lua")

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

--- Whether any problem in a list contains a piece of text.
-- @param problems list of strings
-- @param text plain text to look for
-- @return true when one contains it
local function Has(problems, text)
    for _, problem in ipairs(problems) do
        if problem:find(text, 1, true) then
            return true
        end
    end
    return false
end

local FILES = {
    classes = "# comment\nwarrior|Warrior|Arms,Fury,Protection\nmage|Mage|Arcane,Fire,Frost\n",
    races = "orc|Orc|Horde|warrior,mage|ORC\ntauren|Tauren|Horde|warrior\n\nundead|Undead|Horde|mage\n",
    racials = table.concat({
        "orc|Blood Fury|active|yes 1.60.1.71542|AP +10%.",
        "orc|Hardiness|passive|no|Stuns shorter.",
        "tauren|War Stomp|active|no|",
        "undead|Cannibalize|active|no|Heals.",
    }, "\n"),
    commands = "/cast|CAST|lua|no\n/castsequence|-|engine|no\n/castrandom|-|engine|no\n/use|USE|lua|no\n"
        .. "/startattack|STARTATTACK|lua|no\n/ping|PING|lua|no\n/tm|TARGET_MARKER|lua|no\n/wm|WORLD_MARKER|lua|no\n"
        .. "/cwm|CLEAR_WORLD_MARKER|lua|no\n/countdown|COUNTDOWN|lua|no\n/p|PARTY|chat|no\n/raid|RAID|chat|no\n",
    conditionals = "combat|no|no|in combat\nmod|optional|no|modifier\nbutton|yes|no|mouse button\n"
        .. "harm|no|no|can attack\n",
    units = "player|no\ntarget|no\nmouseover|no\npartyN|no\n",
    categories = "party|Party & raid\ngeneral|General\n",
    icons = "INV_Misc_Bone_HumanSkull_01|a skull|yes 1.60.1.71542\nINV_Drink_07|a flask|no\n",
    spells = {
        warrior = "# name|level|how|checked\nCharge|4|trainer|yes 1.60.1.71542\nHeroic Strike|1|default|no\n"
            .. "Rend|4|trainer|no\nMortal Strike|?|talent|no\nExecute|24|trainer|no\n",
        mage = "Frostbolt|4|trainer|yes 1.60.1.71542\n",
    },
}
local data = M.BuildData(FILES)

--- A macro file's text.
-- @param header table of key -> value (written in M.KEYS order)
-- @param body the macro lines, joined by \n
-- @return the file's text
local function MacroText(header, body)
    local lines = {}
    for _, key in ipairs(M.KEYS) do
        if header[key] then
            lines[#lines + 1] = key .. ": " .. header[key]
        end
    end
    return table.concat(lines, "\n") .. "\n---\n" .. body .. "\n"
end

--- A valid warrior macro's header, with changes.
-- @param changes table of key -> value (false removes the key)
-- @return the header table
local function Header(changes)
    local header = { name = "Charge or Strike", button = "Charge/Strike", class = "warrior", races = "any",
        level = "4", tree = "any", use = "leveling", status = "untested", icon = "INV_Misc_Bone_HumanSkull_01",
        about = "Charge out of combat, Heroic Strike in it." }
    for key, value in pairs(changes or {}) do
        header[key] = value or nil
    end
    return header
end

--- Parse and check one macro.
-- @param header the header table
-- @param body the macro lines
-- @param path the file path (default classes/warrior/test.macro)
-- @return the problems
local function Problems(header, body, path)
    local macro, problems = M.ParseMacro(MacroText(header, body))
    if #problems > 0 then
        return problems
    end
    return M.CheckMacro(macro, path or "classes/warrior/test.macro", data)
end

-- Data
Check("data: comments and blank lines skipped", #data.classOrder == 2 and data.classes.mage.name == "Mage")
Check("data: races keep their class lists and order", data.races.orc.classes.mage
    and not data.races.tauren.classes.mage and data.raceOrder[3] == "undead")
Check("data: racials keep kind, checked and effect", data.racials.orc[1].checked
    and not data.racials.orc[2].checked and data.racials.orc[1].effect == "AP +10%.")
Check("data: spells keyed by lower-case name", data.spells.warrior["heroic strike"].name == "Heroic Strike"
    and data.spells.warrior.charge.checked)
Check("data: spell levels, unknown for talents", data.spells.warrior.charge.level == 4
    and data.spells.warrior["mortal strike"].level == nil and data.spells.warrior["mortal strike"].how == "talent")
Check("data: CRLF lines read", #M.DataRows("a|b\r\nc|d\r\n") == 2 and M.DataRows("a|b\r\n")[1][2] == "b")
Check("data: empty input", #M.BuildData({}).classOrder == 0 and M.BuildData({}).classes.any ~= nil)

-- Letters
Check("letters: one per character, not per byte", M.Letters("abc") == 3 and M.Letters("é!") == 2)

-- Parsing
local macro, problems = M.ParseMacro(MacroText(Header(), "#showtooltip\n/cast [nocombat] Charge; Heroic Strike"))
Check("parse: a good file", #problems == 0 and macro.fields.name == "Charge or Strike" and #macro.lines == 2
    and macro.body == "#showtooltip\n/cast [nocombat] Charge; Heroic Strike")
macro, problems = M.ParseMacro("name: A\r\nclass: warrior\r\n---\r\n/cast Charge\r\n")
Check("parse: CRLF file", #problems == 0 and macro.body == "/cast Charge")
_, problems = M.ParseMacro("name: A\nname: B\ncolour: red\nnot a key line\n---\n/cast Charge\n")
Check("parse: repeated key", Has(problems, "\"name\" is given twice"))
Check("parse: unknown key", Has(problems, "unknown key \"colour\""))
Check("parse: a line that isn't key: value", Has(problems, "line 4: expected"))
_, problems = M.ParseMacro("name: A\n")
Check("parse: no --- line", Has(problems, "no --- line"))
_, problems = M.ParseMacro("name: A\n---\n")
Check("parse: empty macro", Has(problems, "the macro is empty"))

-- Clauses
local clauses = M.Clauses(" [mod:shift] A; [combat] B; C")
Check("clauses: split on ; outside brackets", #clauses == 3 and clauses[3] == " C")
Check("clauses: a ; inside brackets doesn't split", #M.Clauses("[a;b] X") == 1)
Check("clauses: nested [", select(2, M.Clauses("[[a]] X")) == "a [ inside another [")
Check("clauses: stray ]", select(2, M.Clauses("a] X")) == "a ] without its [")
Check("clauses: unclosed [", select(2, M.Clauses("[a X")) == "a [ without its ]")

-- Spell names
Check("spell name: ! and rank dropped", M.SpellName(" !Charge (Rank 2) ") == "Charge"
    and M.SpellName("Rend(rank 1)") == "Rend")

-- Whole macros: the good ones
Check("macro: a good one", #Problems(Header(), "#showtooltip\n/cast [nocombat] Charge; Heroic Strike") == 0)
Check("macro: conditions, units and numbered units", #Problems(Header(),
    "/cast [@mouseover,harm,nocombat][target=party2] Charge\n/use [mod:shift,button:2] 13\n/startattack") == 0)
Check("macro: #showtooltip with a spell", #Problems(Header(), "#showtooltip Charge\n/cast Charge") == 0)
Check("macro: castsequence with a reset", #Problems(Header(),
    "/castsequence [combat] reset=target/6.5/shift Rend, Heroic Strike") == 0)
Check("macro: castrandom", #Problems(Header(), "/castrandom Rend, Charge") == 0)
Check("macro: a racial for its race", #Problems(Header({ races = "orc" }), "/cast Blood Fury\n/cast Charge") == 0)
Check("macro: verified, every name checked", #Problems(Header({ races = "orc",
    status = "verified 1.60.1.71542" }), "/cast Blood Fury\n/cast Charge") == 0)
Check("macro: the mage folder", #Problems(Header({ class = "mage", races = "undead" }),
    "/cast [nocombat] Frostbolt; Cannibalize", "classes/mage/frost.macro") == 0)

-- Whole macros: what each rule catches
Check("macro: too long", Has(Problems(Header(), "/cast " .. string.rep("x", 260)), "the game takes 255"))
Check("macro: a racial without its race", Has(Problems(Header(), "/cast Blood Fury"), "\"Blood Fury\" isn't a spell"))
Check("macro: /use of a spell is checked like /cast", Has(Problems(Header(), "/use Blood Fury"), "\"Blood Fury\" isn't a spell")
    and Has(Problems(Header(), "/use [combat] Frostbolt"), "\"Frostbolt\" isn't a spell"))
Check("macro: /use of an item or slot isn't a spell", #Problems(Header(), "/use 13\n/use Hearthstone\n/use item:6948") == 0)
Check("macro: /use of a checked racial", #Problems(Header({ races = "orc" }), "/use Blood Fury") == 0)
Check("macro: a racial only some listed races have", Has(Problems(Header({ races = "orc, tauren" }), "/cast Blood Fury"),
    "\"Blood Fury\" isn't a spell"))
Check("macro: verified /use names count", Has(Problems(Header({ status = "verified 1.60.1.71542" }),
    "/use Rend"), "aren't checked in data/ yet: Rend"))
Check("macro: a passive racial", Has(Problems(Header({ races = "orc" }), "/cast Hardiness"), "\"Hardiness\""))
Check("macro: an unknown spell", Has(Problems(Header(), "/cast Fireball"), "\"Fireball\" isn't a spell"))
Check("macro: unknown #showtooltip spell", Has(Problems(Header(), "#showtooltip Pyroblast\n/cast Charge"), "Pyroblast"))
Check("macro: option line not first", Has(Problems(Header(), "/cast Charge\n#showtooltip"), "only work on the first line"))
Check("macro: unknown option line", Has(Problems(Header(), "#icon Charge\n/cast Charge"), "unknown option line"))
Check("macro: blank line", Has(Problems(Header(), "/cast Charge\n \n/startattack"), "blank lines cost letters"))
Check("macro: /run", Has(Problems(Header(), "/run print(1)"), "/run and /script"))
Check("macro: unknown command", Has(Problems(Header(), "/dance"), "unknown command \"/dance\""))
Check("macro: bad brackets", Has(Problems(Header(), "/cast [combat Charge"), "a [ without its ]"))
Check("macro: unknown condition", Has(Problems(Header(), "/cast [flying] Charge"), "unknown condition \"flying\""))
Check("macro: unknown no-condition", Has(Problems(Header(), "/cast [noflying] Charge"), "unknown condition \"flying\""))
Check("macro: unknown unit", Has(Problems(Header(), "/cast [@arena1] Charge"), "unknown unit \"arena1\""))
Check("macro: unreadable condition", Has(Problems(Header(), "/cast [mod-shift] Charge"), "can't read the condition"))
Check("macro: empty value", Has(Problems(Header(), "/cast [mod:] Charge"), "needs a value after the colon"))
Check("macro: value not taken", Has(Problems(Header(), "/cast [combat:1] Charge"), "doesn't take a value"))
Check("macro: value needed", Has(Problems(Header(), "/cast [button] Charge"), "needs a value, as in button:1"))
Check("macro: castsequence step that's also an item", Has(Problems(Header(), "/castsequence reset=target Rend, !Corruption"),
    "\"Corruption\" is also an item in Forever")
    and not Has(Problems(Header(), "/cast Corruption"), "is also an item"))
local dark = "stops the lines under it"
Check("macro: a spell that's dark until something happens, above another cast",
    Has(Problems(Header(), "/cast Victory Rush\n/castsequence reset=target Rend, Charge"), dark)
    and Has(Problems(Header(), "/cast [combat] Victory Rush; Charge\n/startattack\n/cast Rend"), dark))
Check("macro: a spell that's dark until something happens, on the last cast line",
    not Has(Problems(Header(), "/cast Charge\n/cast Victory Rush\n/startattack"), dark)
    and not Has(Problems(Header(), "/cast Charge\n/castsequence reset=target Rend, Victory Rush"), dark))
Check("macro: bad castsequence reset", Has(Problems(Header(), "/castsequence reset=never Rend, Charge"),
    "unknown castsequence reset \"never\""))
Check("macro: castsequence reset the game can't read", Has(Problems(Header(), "/castsequence reset = target Rend, Charge"),
    "reset= takes no spaces")
    and Has(Problems(Header(), "/castsequence Reset=target Rend, Charge"), "reset= takes no spaces"))
Check("macro: wrong place", Has(Problems(Header(), "/cast Charge", "warrior/test.macro"), "classes/<class>/<name>.macro"))
Check("macro: bad file name", Has(Problems(Header(), "/cast Charge", "classes/warrior/Big_Name.macro"),
    "lowercase letters"))
Check("macro: file name ending in a hyphen", Has(Problems(Header(), "/cast Charge", "classes/warrior/a-.macro"),
    "lowercase letters"))
Check("macro: missing keys", Has(Problems(Header({ about = false }), "/cast Charge"), "\"about:\" is missing"))
Check("macro: unknown class", Has(Problems(Header({ class = "monk" }), "/cast Charge"), "unknown class \"monk\""))
Check("macro: class not its folder", Has(Problems(Header({ class = "mage" }), "/cast Frostbolt"),
    "doesn't match the folder warrior"))
Check("macro: unknown race", Has(Problems(Header({ races = "elf" }), "/cast Charge"), "unknown race \"elf\""))
Check("macro: race that can't be the class", Has(Problems(Header({ races = "undead" }), "/cast Charge"),
    "Undead can't be a Warrior in Forever"))
Check("macro: bad level", Has(Problems(Header({ level = "0" }), "/cast Charge"), "level is the lowest")
    and Has(Problems(Header({ level = "ten" }), "/cast Charge"), "level is the lowest"))
Check("macro: bad use", Has(Problems(Header({ use = "leveling, fishing" }), "/cast Charge"), "use \"fishing\""))
Check("macro: bad status", Has(Problems(Header({ status = "verified" }), "/cast Charge"), "status is"))
Check("macro: long about", Has(Problems(Header({ about = string.rep("a", 141) }), "/cast Charge"), "about is one"))
Check("macro: long name", Has(Problems(Header({ name = string.rep("a", 41) }), "/cast Charge"), "name is short"))
Check("macro: verified with unchecked names", Has(Problems(Header({ status = "verified 1.60.1.71542" }),
    "/cast Rend\n/cast Heroic Strike"), "aren't checked in data/ yet: Heroic Strike, Rend"))

-- A racial two races share: allowed for both, checked only when both entries are checked.
local shared = M.BuildData({ classes = "warrior|Warrior\n", races = "a|A|Horde|warrior\nb|B|Horde|warrior\n",
    racials = "a|Glide|active|yes 1.60.1.71542|\nb|Glide|active|no|\n", commands = "/cast|CAST|lua|no\n" })
local glide = M.AllowedSpells("warrior", { "a", "b" }, shared).glide
Check("racials: shared by both races, checked only if both are", glide ~= nil and glide.checked == false
    and M.AllowedSpells("warrior", { "a" }, shared).glide.checked == true)

-- Learn levels
Check("level: a spell learned after the macro's level", Has(Problems(Header({ level = "10" }), "/cast Execute"),
    "\"Execute\" is learned at level 24, but the macro says level 10"))
Check("level: at or after the learn level is fine", #Problems(Header({ level = "24" }), "/cast Execute") == 0)
Check("level: talents have no learn level to check", #Problems(Header({ level = "1", tree = "arms" }), "/cast Mortal Strike") == 0)

--- A CheckAll entry from a header and a body.
local function Entry(path, header, body)
    local parsed, parseProblems = M.ParseMacro(MacroText(header, body))
    return { path = path, macro = parsed, problems = parseProblems }
end

-- Step 0: in-game names, trees, group macros, pings, markers, countdowns and chat lines
Check("data: trees in order, with slugs", data.classes.warrior.trees[1].slug == "arms"
    and data.classes.warrior.trees[3].name == "Protection" and data.classes.mage.treeSet.frost
    and M.BuildData({ classes = "hunter|Hunter|Beast Mastery,Survival\n" }).classes.hunter.treeSet["beast-mastery"])
Check("data: the any class for group macros", data.classes.any.name == "Every class" and #data.classes.any.trees == 0)
Check("button: missing", Has(Problems(Header({ button = false }), "/cast Charge"), "\"button:\" is missing"))
Check("button: 16 letters is fine", #Problems(Header({ button = string.rep("b", 16) }), "/cast Charge") == 0)
Check("button: 17 letters is too long", Has(Problems(Header({ button = string.rep("b", 17) }), "/cast Charge"),
    "button is the macro's name in game (16 letters at most"))
Check("tree: one or several of the class's trees", #Problems(Header({ tree = "arms" }), "/cast Charge") == 0
    and #Problems(Header({ tree = "arms, protection" }), "/cast Charge") == 0)
Check("tree: another class's tree", Has(Problems(Header({ tree = "frost" }), "/cast Charge"),
    "tree \"frost\" isn't a warrior tree (any, arms, fury, protection)"))
Check("tree: a talent spell needs its tree", Has(Problems(Header(), "/cast Mortal Strike"),
    "names a talent (Mortal Strike), so tree: names the tree it's in, not any")
    and #Problems(Header({ tree = "arms" }), "/cast Mortal Strike") == 0)
Check("tree: any stands alone", Has(Problems(Header({ tree = "any, arms" }), "/cast Charge"), "\"any\" stands alone"))
local function Group(changes)
    local header = Header({ class = "any", button = "Ping attack", name = "Ping attack", category = "party",
        icon = "INV_Misc_Bone_HumanSkull_01" })
    for key, value in pairs(changes or {}) do
        header[key] = value or nil
    end
    return header
end
local function GroupProblems(body, changes)
    return Problems(Group(changes), body, "classes/any/test.macro")
end
Check("any: a group macro", #GroupProblems("/ping [@target,harm] 1\n/tm [@target] !8") == 0)
Check("any: no class spells", Has(GroupProblems("/cast Charge"), "\"Charge\" isn't a spell"))
Check("any: a racial with its race", #GroupProblems("/cast Blood Fury", { races = "orc" }) == 0)
Check("any: trees are any only", Has(GroupProblems("/ping", { tree = "arms" }), "tree \"arms\" isn't a group tree (any)"))
Check("any: its folder", Has(Problems(Group(), "/ping"), "doesn't match the folder warrior"))
Check("ping: no type, or 1 to 6", #GroupProblems("/ping") == 0 and #GroupProblems("/ping 6") == 0)
Check("ping: a type out of range", Has(GroupProblems("/ping 7"), "/ping takes a type from 1 to 6"))
Check("ping: a type by name", Has(GroupProblems("/ping attack"), "/ping takes a type from 1 to 6"))
Check("tm: a marker, with ! or ~", #GroupProblems("/tm 8\n/tm [@mouseover] ~1\n/tm 0\n/tm [@target] !3") == 0)
Check("tm: no marker", Has(GroupProblems("/tm"), "/tm takes a marker from 0 to 8"))
Check("tm: out of range", Has(GroupProblems("/tm 9"), "/tm takes a marker from 0 to 8")
    and Has(GroupProblems("/tm skull"), "/tm takes a marker"))
Check("wm: a marker from 1 to 8", #GroupProblems("/wm 1\n/wm 8") == 0 and Has(GroupProblems("/wm 0"),
    "/wm takes a world marker from 1 to 8"))
Check("cwm: a marker or all", #GroupProblems("/cwm all\n/cwm 3") == 0 and Has(GroupProblems("/cwm 9"),
    "/cwm takes a world marker from 1 to 8, or all"))
Check("countdown: whole seconds up to 3600", #GroupProblems("/countdown 10") == 0
    and Has(GroupProblems("/countdown 3601"), "/countdown takes whole seconds from 1 to 3600")
    and Has(GroupProblems("/countdown"), "/countdown takes whole seconds"))
Check("countdown: no conditions", Has(GroupProblems("/countdown [group] 5"),
    "/countdown doesn't read conditions"))
Check("chat: a party line, with ; and , in it", #GroupProblems("/p Drinking; back in 20 sec, wait for me") == 0)
Check("chat: conditions are sent as text", Has(GroupProblems("/p [combat] Low mana"),
    "chat lines are sent as typed, so conditions don't work there"))
Check("chat: empty", Has(GroupProblems("/raid"), "a chat line needs words"))
Check("chat: one chat line per macro", Has(GroupProblems("/p Drinking\n/raid Drinking"),
    "one chat line per macro (RULES.md)"))
Check("chat: public chat isn't a command here", Has(GroupProblems("/say hi"), "unknown command \"/say\""))
local groupEntries = {
    Entry("classes/warrior/charge.macro", Header(), "/cast Charge"),
    Entry("classes/any/ping.macro", Group({ button = "charge/strike" }), "/ping"),
    Entry("classes/any/mark.macro", Group({ name = "Mark", button = "Mark" }), "/tm 8"),
    Entry("classes/any/mark2.macro", Group({ name = "Mark two", button = "Mark" }), "/tm 7"),
}
local groupReport, groupByClass = M.CheckAll(groupEntries, data)
Check("all: a group macro's in-game name clashes with a class macro's", Has(groupReport,
    "classes/any/ping.macro: \"charge/strike\" is also the in-game name of classes/warrior/charge.macro"))
Check("all: two group macros with one in-game name", Has(groupReport,
    "classes/any/mark2.macro: \"Mark\" is also the in-game name of classes/any/mark.macro"))
local groupPage = M.ClassPage("any", { groupByClass.any[1] }, data)
Check("group page: title, every class, the macro", groupPage:find("# Macros for every class", 1, true)
    and groupPage:find("For every class.", 1, true) and groupPage:find("```text\n/tm 8\n```", 1, true))
Check("group page: none yet", M.ClassPage("any", {}, data):find("No macros yet.", 1, true) ~= nil)
local treePage = M.ClassPage("warrior", { { fields = { name = "T", button = "T", races = "any", about = "t",
    level = "1", tree = "arms, fury", use = "pvp", status = "untested" }, body = "z" } }, data)
Check("page: trees named", treePage:find("For the Arms and Fury trees.", 1, true) ~= nil)
local orcGroup = M.RacePage("orc", { any = { { fields = { name = "Orc call", races = "orc" } } } }, data)
Check("race page: lists group macros for the race", orcGroup:find("- [Orc call](../classes/any/README.md#orc-call) "
    .. "(Every class)", 1, true) ~= nil)

-- Categories and icons
Check("data: categories in order, icons by lower-case name", data.categoryOrder[1] == "party"
    and data.categories.general.label == "General" and data.icons["inv_drink_07"].name == "INV_Drink_07"
    and data.icons["inv_misc_bone_humanskull_01"].checked and not data.icons["inv_drink_07"].checked)
Check("category: required for a group macro", Has(GroupProblems("/ping", { category = false }),
    "a macro for every class needs category: (party, general)"))
Check("category: unknown", Has(GroupProblems("/ping", { category = "fishing" }),
    "category \"fishing\" isn't one of party, general (data/categories.txt)"))
Check("category: not for a class macro", Has(Problems(Header({ category = "party" }), "/cast Charge"),
    "only macros for every class (class: any) take category:"))
Check("icon: a known one", #GroupProblems("/tm 8", { icon = "INV_Drink_07" }) == 0)
Check("icon: unknown", Has(GroupProblems("/tm 8", { icon = "INV_Nope" }), "icon \"INV_Nope\" isn't in data/icons.txt"))
Check("icon: none, and no spell for #showtooltip", Has(GroupProblems("/tm 8", { icon = false }),
    "needs an icon: start it with #showtooltip and cast a spell, or add icon: from data/icons.txt")
    and Has(Problems(Header({ icon = false }), "/cast Charge"), "needs an icon")
    and Has(Problems(Header({ icon = false }), "#showtooltip\n/startattack"), "needs an icon"))
Check("icon: #showtooltip with a spell is enough", #Problems(Header({ icon = false }), "#showtooltip\n/cast Charge") == 0
    and #Problems(Header({ icon = false }), "#show Charge\n/cast Charge") == 0)
Check("icon: a class macro may name one too", #Problems(Header({ icon = "INV_Drink_07" }), "/cast Charge") == 0)
Check("icon: verified needs a checked icon", Has(GroupProblems("/tm 8", { icon = "INV_Drink_07",
    status = "verified 1.60.1.71542" }), "aren't checked in data/ yet: INV_Drink_07")
    and #GroupProblems("/tm 8", { status = "verified 1.60.1.71542" }) == 0)
local sections = M.ClassPage("any", { { fields = { name = "Z drink", button = "Z", races = "any", about = "d", level = "1",
    tree = "any", use = "any", status = "untested", category = "general" }, body = "/p a" },
    { fields = { name = "A mark", button = "A", races = "any", about = "m", level = "1", tree = "any", use = "any",
    status = "untested", category = "party" }, body = "/tm 8" } }, data)
Check("group page: one section per category, in data order", sections:find("## Party & raid", 1, true)
    and sections:find("## General", 1, true)
    and sections:find("## Party & raid", 1, true) < sections:find("## General", 1, true)
    and not sections:find("## Any race", 1, true))

-- Anchors
Check("anchor: GitHub's rule", M.Anchor("Charge or Intercept") == "charge-or-intercept"
    and M.Anchor("Mage's Frost (Rank 2)!") == "mages-frost-rank-2")

-- CheckAll and pages
local entries = {
    Entry("classes/warrior/charge.macro", Header(), "/cast [nocombat] Charge; Heroic Strike"),
    Entry("classes/warrior/fury.macro", Header({ name = "Fury Charge", button = "Fury Charge", races = "orc,tauren",
        about = "Blood Fury or War Stomp, then Charge." }), "/cast Charge"),
    Entry("classes/warrior/zfury.macro", Header({ name = "Orc Rend", races = "orc", button = "Orc Rend",
        status = "verified 1.60.1.71542", about = "Rend." }), "/cast Blood Fury"),
    Entry("classes/warrior/copy.macro", Header({ name = "charge or strike", button = "Copy" }), "/cast Charge"),
    Entry("classes/warrior/broken.macro", Header({ button = "Broken" }), ""),
    Entry("classes/warrior/twin.macro", Header({ name = "Twin" }), "/cast Charge"),
}
local report, byClass = M.CheckAll(entries, data)
Check("all: duplicate names caught", Has(report, "classes/warrior/copy.macro: another warrior macro is also named"))
Check("all: duplicate in-game names caught", Has(report, "classes/warrior/twin.macro: \"Charge/Strike\" is also the "
    .. "in-game name of classes/warrior/charge.macro"))
Check("all: parse problems reported with the path", Has(report, "classes/warrior/broken.macro: the macro is empty"))
Check("all: only clean macros go to pages", #byClass.warrior == 3)

local page = M.ClassPage("warrior", byClass.warrior, data)
Check("page: note, title and races", page:find("<!-- Made by tools/macros.lua", 1, true) == 1
    and page:find("# Warrior macros", 1, true) and page:find("[Orc](../../races/orc.md), [Tauren]", 1, true))
Check("page: any race first, then race groups by name", page:find("## Any race", 1, true)
    < page:find("## Orc and Tauren only", 1, true)
    and page:find("## Orc and Tauren only", 1, true) < page:find("## Orc only", 1, true))
Check("page: status lines", page:find("Level 4 and up, for leveling. Name in game: Charge/Strike. "
    .. "Not tested in game yet.", 1, true)
    and page:find("Tested in game on 1.60.1.71542.", 1, true))
Check("page: macro in a text block", page:find("```text\n/cast [nocombat] Charge; Heroic Strike\n```", 1, true))
Check("page: ends with one newline", page:sub(-4) == "```\n")
Check("page: no macros yet", M.ClassPage("mage", {}, data):find("No macros yet.", 1, true) ~= nil)
local mixed = {
    { fields = { name = "B", races = "orc", about = "b", level = "1", use = "pvp", status = "untested" }, body = "x" },
    { fields = { name = "a", races = "orc", about = "a", level = "1", use = "pvp", status = "untested" }, body = "y" },
}
local sortedPage = M.ClassPage("mage", mixed, data)
Check("page: names sorted ignoring case", sortedPage:find("### a", 1, true) < sortedPage:find("### B", 1, true))
local uses = M.ClassPage("mage", { { fields = { name = "U", races = "any", about = "u", level = "1",
    use = "leveling, dungeons, pvp", status = "untested" }, body = "z" } }, data)
Check("page: uses read as a list", uses:find("for leveling, dungeons and pvp.", 1, true) ~= nil)
local three = M.ClassPage("mage", { { fields = { name = "T", races = "orc, tauren, undead", about = "t",
    level = "1", use = "any", status = "untested" }, body = "z" } }, data)
Check("page: three races named", three:find("## Orc, Tauren and Undead only", 1, true) ~= nil)

local orcPage = M.RacePage("orc", byClass, data)
Check("race page: classes and racials", orcPage:find("Horde. Classes: [Warrior](../classes/warrior/README.md), "
    .. "[Mage](../classes/mage/README.md).", 1, true)
    and orcPage:find("| Blood Fury | active | Yes | AP +10%. |", 1, true)
    and orcPage:find("(CC BY-SA 4.0)", 1, true))
Check("race page: links to its macros", orcPage:find("- [Fury Charge](../classes/warrior/README.md#fury-charge) "
    .. "(Warrior)", 1, true) and orcPage:find("- [Orc Rend]", 1, true))
local taurenPage = M.RacePage("tauren", {}, data)
Check("race page: none yet, and unknown effects", taurenPage:find("None yet.", 1, true)
    and taurenPage:find("| War Stomp | active | Not yet | Not known yet. |", 1, true))

local pages = M.Pages(byClass, data)
Check("pages: every class, the group page, every race, then Playbook's data", #pages == 10
    and pages[1].path == "classes/warrior/README.md" and pages[3].path == "classes/any/README.md"
    and pages[6].path == "races/undead.md" and pages[7].path == "addons/Playbook/PlaybookData.lua"
    and pages[8].path == "addons/Playbook/PlaybookTalentData.lua"
    and pages[9].path == "addons/Playbook/PlaybookTrainerData.lua"
    and pages[10].path == "addons/Playbook/PlaybookSteps.lua")

-- Playbook's data file: real Lua with classes and trees, races and tokens, and the checked macros.
local playbookText = M.PlaybookData(data, byClass)
local chunk = assert(loadstring(playbookText))
local ns = {}
local made = chunk("Playbook", ns)
Check("playbook data: loads, and sets ns.Data", made ~= nil and ns.Data == made)
Check("playbook data: classes in order, with trees", made.classes[1][1] == "warrior" and made.classes[2][2] == "Mage"
    and made.classes[1][3][1][1] == "arms" and made.classes[1][3][3][2] == "Protection")
Check("playbook data: races with faction and token", made.races[1][1] == "orc" and made.races[1][3] == "Horde"
    and made.races[1][4] == "ORC" and made.races[3][2] == "Undead" and made.races[2][4] == "")
local byKey = {}
for _, entry in ipairs(made.macros) do
    byKey[entry.key] = entry
end
local charge = byKey["warrior/charge"]
Check("playbook data: only checked macros, sorted by key", #made.macros == 3 and made.macros[1].key == "warrior/charge"
    and made.macros[3].key == "warrior/zfury")
Check("playbook data: a macro's fields and text", charge.class == "warrior" and charge.button == "Charge/Strike"
    and charge.level == 4 and charge.trees[1] == "any" and #charge.races == 0 and charge.status == nil
    and charge.body == "/cast [nocombat] Charge; Heroic Strike" and charge.about ~= nil)
Check("playbook data: spells sorted, with level and how", #charge.spells == 2 and charge.spells[1][1] == "Charge"
    and charge.spells[1][2] == 4 and charge.spells[1][3] == "trainer" and charge.spells[2][1] == "Heroic Strike")
Check("playbook data: a racial and its races", byKey["warrior/zfury"].spells[1][1] == "Blood Fury"
    and byKey["warrior/zfury"].spells[1][2] == nil and byKey["warrior/zfury"].spells[1][3] == "racial"
    and byKey["warrior/zfury"].races[1] == "orc" and byKey["warrior/fury"].races[2] == "tauren")
Check("playbook data: no racial effect text", not playbookText:find("AP +10%", 1, true))
Check("playbook data: loads offline too", assert(loadstring(playbookText))().macros ~= nil)
local groupData = assert(loadstring(M.PlaybookData(data, { any = { groupByClass.any[1] } })))()
Check("playbook data: group macros come last, class any", groupData.macros[1].class == "any"
    and groupData.macros[1].key == "any/mark" and #groupData.macros[1].spells == 0)
Check("playbook data: categories, and a macro's category and icon", groupData.categories[1][1] == "party"
    and groupData.categories[1][2] == "Party & raid" and groupData.macros[1].category == "party"
    and groupData.macros[1].icon == "INV_Misc_Bone_HumanSkull_01" and byKey["warrior/charge"].category == nil)

-- Later versions: "--- level N" starts the text the macro upgrades to at level N.
local stepped
stepped, problems = M.ParseMacro(MacroText(Header(), "/cast Charge\n--- level 6\n/cast Rend\n--- level 24\n"
    .. "#showtooltip\n/cast Execute"))
Check("steps: parsed in order, base body kept", #problems == 0 and stepped.body == "/cast Charge"
    and #stepped.steps == 2 and stepped.steps[1].level == 6 and stepped.steps[1].body == "/cast Rend"
    and stepped.steps[2].level == 24 and #stepped.steps[2].lines == 2)
Check("steps: none in a plain macro", #M.ParseMacro(MacroText(Header(), "/cast Charge")).steps == 0)
_, problems = M.ParseMacro(MacroText(Header(), "/cast Charge\n--- level 6\n\n--- level 6\n/cast Rend"))
Check("steps: an empty version", Has(problems, "the level 6 version is empty"))
Check("steps: levels go up", Has(problems, "level 6 comes after level 6"))
_, problems = M.ParseMacro(MacroText(Header(), "/cast Charge\n--- lvl 6\n/cast Rend"))
Check("steps: a --- line in the macro must name a level", Has(problems, "\"--- level N\""))
_, problems = M.ParseMacro(MacroText(Header(), "--- level 6\n/cast Rend"))
Check("steps: the base macro can't be empty", Has(problems, "the macro is empty"))

local function StepProblems(body, changes)
    return Problems(Header(changes), body)
end
Check("steps: a good stepped macro", #StepProblems("#showtooltip\n/cast Charge\n--- level 6\n#showtooltip\n"
    .. "/cast Rend\n--- level 24\n#showtooltip\n/cast Execute") == 0)
problems = StepProblems("/cast Charge\n--- level 4\n/cast Rend")
Check("steps: a version above the macro's level", Has(problems, "the level 4 version isn't above level 4"))
problems = StepProblems("/cast Charge\n--- level 6\n/cast Execute\n/cast Frostbolt")
Check("steps: each version's spells checked against its level",
    Has(problems, "level 6 version: \"Execute\" is learned at level 24"))
Check("steps: each version's body checked", Has(problems, "level 6 version:")
    and Has(problems, "\"Frostbolt\" isn't a spell"))
problems = StepProblems("#showtooltip\n/cast Charge\n--- level 6\n/startattack", { icon = false })
Check("steps: each version needs an icon", Has(problems, "level 6 version: needs an icon"))
problems = StepProblems("/cast Charge\n--- level 6\n/cast Mortal Strike")
Check("steps: a talent in a version needs a tree", Has(problems, "names a talent (Mortal Strike)"))
problems = StepProblems("/cast Charge\n--- level 6\n/cast Rend", { status = "verified 1.60.1.71542" })
Check("steps: verified checks every version's names", Has(problems, "aren't checked in data/ yet: Rend"))

local stepEntries = { Entry("classes/warrior/grow.macro", Header({ name = "Grow", button = "Grow" }),
    "#showtooltip\n/cast Charge\n--- level 6\n#showtooltip\n/cast Rend\n/cast Charge") }
local stepReport, stepByClass = M.CheckAll(stepEntries, data)
Check("steps: CheckAll keeps each version's spells", #stepReport == 0
    and stepByClass.warrior[1].steps[1].spells.Rend ~= nil)
local stepPage = M.ClassPage("warrior", stepByClass.warrior, data)
Check("steps: the page shows each version and when", stepPage:find("Upgrades in place at level 6.", 1, true)
    and stepPage:find("From level 6:\n\n```text\n#showtooltip\n/cast Rend\n/cast Charge\n```", 1, true))
local stepData = assert(loadstring(M.PlaybookData(data, stepByClass)))()
local grow = stepData.macros[1]
Check("steps: Playbook's data has each version", grow.steps and #grow.steps == 1 and grow.steps[1].level == 6
    and grow.steps[1].body == "#showtooltip\n/cast Rend\n/cast Charge"
    and grow.steps[1].spells[1][1] == "Rend" and grow.steps[1].spells[2][1] == "Charge")
Check("steps: a plain macro has no steps in Playbook's data", byKey["warrior/charge"].steps == nil)

-- Key plans: classes/<class>/keys.txt
local KEYS_TEXT = table.concat({
    "# comment",
    "plan|ten|10 keys",
    "ease|ten|2,3,1,Q",
    "move|ten|W,A,S,D",
    "bar|ten|1,2,3",
    "role|battle|Battle: solo|stance:1",
    "role|defensive|Defensive: tank|stance:2",
    "key|ten|battle|2|macro|grow|any|",
    "key|ten|defensive|2|macro|charge|any|",
    "key|ten|all|3|spell|Heroic Strike|any|Rage dump.",
    "key|ten|all|Q|spell|War Stomp|tauren|Stun.",
}, "\n")
local plan, planProblems = M.ParseKeyPlan(KEYS_TEXT)
Check("key plan: parsed", #planProblems == 0 and #plan.plans == 1 and plan.plans[1].label == "10 keys"
    and plan.plans[1].ease[3] == "1" and plan.plans[1].bar[2] == "2" and #plan.roles == 2
    and plan.roles[2].stance == 2 and #plan.keys == 4 and plan.keys[4].races[1] == "tauren"
    and plan.keys[1].how == nil and plan.keys[3].how == "Rage dump.")
local _, badRows = M.ParseKeyPlan("thing|x\nplan|ten\nrole|r|R|x\n")
Check("key plan: unknown rows and short rows", Has(badRows, "line 1: unknown row \"thing\"")
    and Has(badRows, "line 2: plan| takes 3 fields") and Has(badRows, "line 3: a role's switch is stance:N, page:N or none"))
local macroKeys = { ["warrior/grow"] = 12, ["warrior/charge"] = 4 }
Check("key plan: a good plan", #M.CheckKeyPlan(plan, "warrior", macroKeys, data) == 0)

local function PlanProblems(extra, base)
    local parsed, parseProblems = M.ParseKeyPlan((base or KEYS_TEXT) .. "\n" .. extra)
    if #parseProblems > 0 then
        return parseProblems
    end
    return M.CheckKeyPlan(parsed, "warrior", macroKeys, data)
end
Check("key plan: unknown plan and role", Has(PlanProblems("key|big|all|T|spell|Rend|any|R."), "unknown plan \"big\"")
    and Has(PlanProblems("key|ten|heal|T|spell|Rend|any|R."), "unknown role \"heal\""))
Check("key plan: a key that isn't on the keyboard", Has(PlanProblems("key|ten|all|Y|spell|Rend|any|R."),
    "\"Y\" isn't a key Playbook draws"))
Check("key plan: a movement key", Has(PlanProblems("key|ten|all|W|spell|Rend|any|R."), "W is for moving"))
Check("key plan: unknown macro and spell", Has(PlanProblems("key|ten|all|T|macro|nope|any|"),
    "no warrior macro \"nope\"") and Has(PlanProblems("key|ten|all|T|spell|Frostbolt|any|R."),
    "\"Frostbolt\" isn't a warrior spell"))
Check("key plan: a racial needs its race", Has(PlanProblems("key|ten|all|T|spell|War Stomp|any|S."),
    "\"War Stomp\" isn't a warrior spell"))
Check("key plan: unknown race", Has(PlanProblems("key|ten|all|T|spell|Rend|gnome|R."), "unknown race \"gnome\""))
Check("key plan: how is for spells only", Has(PlanProblems("key|ten|all|T|spell|Rend|any|"),
    "a spell needs how:") and Has(PlanProblems("key|ten|all|T|macro|grow|any|Grows."), "a macro's how is its about:"))
Check("key plan: a role's key must be on the main bar", Has(PlanProblems("key|ten|battle|T|spell|Rend|any|R."),
    "T isn't on the main bar"))
Check("key plan: one ability per key and role", Has(PlanProblems("key|ten|battle|3|spell|Rend|any|R."),
    "3 already has Heroic Strike"))
Check("key plan: races that don't meet don't clash", #PlanProblems("key|ten|all|Q|spell|Rend|orc|R.") == 0)
Check("key plan: an ability on one key per role", Has(PlanProblems("key|ten|all|1|spell|Heroic Strike|any|R."),
    "Heroic Strike is already on 3"))
Check("key plan: a role may repeat an every-role key on an easier key",
    #PlanProblems("key|ten|battle|1|spell|Heroic Strike|any|R.") == 0)
Check("key plan: but not twice in one role", Has(PlanProblems("key|ten|battle|1|spell|Heroic Strike|any|R.\n"
    .. "key|ten|battle|4|spell|Heroic Strike|any|R.", (KEYS_TEXT:gsub("bar|ten|1,2,3", "bar|ten|1,2,3,4"))),
    "Heroic Strike is already on 1"))
Check("key plan: ease keys known, once each", Has(PlanProblems("ease|ten|2,2"), "ease lists 2 twice")
    and Has(PlanProblems("ease|ten|Y"), "\"Y\" isn't a key Playbook draws"))
Check("key plan: rows for an unknown plan", Has(PlanProblems("move|big|W"), "unknown plan \"big\""))
Check("key plan: repeated plan and role", Has(PlanProblems("plan|ten|Again"), "plan \"ten\" is given twice")
    and Has(PlanProblems("role|battle|Again|stance:1"), "role \"battle\" is given twice"))
Check("key plan: a plan needs its ease line", Has(PlanProblems("plan|big|Big"), "plan \"big\" needs an ease| line"))
local levelOf = M.KeyLevels(plan, "warrior", macroKeys, data)
Check("key plan: each key's level", levelOf[1] == 12 and levelOf[2] == 4 and levelOf[3] == 1 and levelOf[4] == 1)

local planPage = M.KeyPlanSection(plan, "warrior", data, { grow = "Grow", charge = "Charge or Strike" }, levelOf)
Check("key plan: the class page's section", planPage:find("## Key plan: 10 keys", 1, true)
    and planPage:find("| Key | Battle: solo | Defensive: tank |", 1, true)
    and planPage:find("changes with the stance", 1, true)
    and planPage:find("| 2 | [Grow](#grow), level 12 | [Charge or Strike](#charge-or-strike), level 4 |", 1, true)
    and planPage:find("| Q | War Stomp (Tauren) | War Stomp (Tauren) |", 1, true)
    and planPage:find("- **Heroic Strike** (3): Rage dump.", 1, true)
    and planPage:find("| 2 |", 1, true) < planPage:find("| 3 |", 1, true))
local roleless = M.ParseKeyPlan("plan|p|P\nease|p|2\nbar|p|2\nrole|any|Any|none\nkey|p|any|2|macro|charge|any|\n")
Check("key plan: no stances, no stance wording", not M.KeyPlanSection(roleless, "warrior", data, {}):find("stance", 1, true)
    and M.KeyPlanSection(roleless, "warrior", data, {}):find("| 2 | [charge](#charge) |", 1, true))
local paged = M.ParseKeyPlan("plan|p|P\nease|p|2\nbar|p|2\nrole|solo|Solo|page:1\nrole|heal|Heal|page:2\n"
    .. "key|p|solo|2|macro|charge|any|\n")
Check("key plan: page roles, and their wording", paged.roles[2].page == 2 and paged.roles[2].stance == 0
    and M.KeyPlanSection(paged, "warrior", data, {}):find("turn its page", 1, true))
local planData = assert(loadstring(M.PlaybookData(data, byClass, { warrior = plan },
    { warrior = levelOf })))()
local wplan = planData.keyPlans.warrior
Check("key plan: Playbook's data", wplan.roles[1][1] == "battle" and wplan.roles[2][3] == 2 and wplan.roles[2][4] == 0
    and wplan.plans[1].slug == "ten" and wplan.plans[1].ease[1] == "2" and wplan.plans[1].move[4] == "D"
    and wplan.plans[1].keys[1].name == "warrior/grow" and wplan.plans[1].keys[1].level == 12
    and wplan.plans[1].keys[3].kind == "spell" and wplan.plans[1].keys[3].how == "Rage dump."
    and wplan.plans[1].keys[4].races[1] == "tauren")
Check("key plan: class spells and racials for the picker", planData.spells.warrior[1][1] ~= nil
    and planData.racials.tauren[1] == "War Stomp" and planData.racials.orc[1] == "Blood Fury")
Check("key plan: none for a class without a file", planData.keyPlans.mage == nil
    and assert(loadstring(M.PlaybookData(data, byClass)))().keyPlans ~= nil)

-- Main, on an in-memory folder
local disk = {}
local function Files()
    local printed = {}
    return {
        read = function(path) return disk[path] end,
        write = function(path, text) disk[path] = text end,
        print = function(line) printed[#printed + 1] = line end,
    }, printed
end
for name, text in pairs(FILES) do
    if name ~= "spells" then
        disk["r/data/" .. name .. ".txt"] = text
    end
end
disk["r/data/spells/warrior.txt"] = FILES.spells.warrior
disk["r/classes/warrior/charge.macro"] = MacroText(Header(), "/cast Charge")

local files, printed = Files()
Check("main: usage", M.Main({ "nope" }, files) == 2 and printed[1]:find("usage", 1, true))
files, printed = Files()
Check("main: stale pages fail the check", M.Main({ "check", "r", "classes/warrior/charge.macro" }, files) == 1
    and Has(printed, "classes/warrior/README.md: out of date"))
files, printed = Files()
Check("main: docs writes the pages", M.Main({ "docs", "r", "classes/warrior/charge.macro" }, files) == 0
    and disk["r/races/orc.md"] ~= nil and Has(printed, "pages written"))
files, printed = Files()
Check("main: then the check passes", M.Main({ "check", "r", "classes/warrior/charge.macro" }, files) == 0
    and Has(printed, "1 macros checked; pages up to date."))
files, printed = Files()
Check("main: a missing file", M.Main({ "check", "r", "classes/warrior/gone.macro" }, files) == 1
    and Has(printed, "gone.macro: can't read the file"))
disk["r/classes/warrior/bad.macro"] = MacroText(Header({ name = "Bad" }), "/dance")
files, printed = Files()
Check("main: a bad macro fails", M.Main({ "check", "r", "classes/warrior/bad.macro" }, files) == 1
    and Has(printed, "unknown command"))

-- Testing notes stay on the repo's pages: nothing Playbook ships may carry one.
Check("notes: testing notes are found in any case", M.TestingNote("Not yet seen working.") == "not yet seen"
    and M.TestingNote("It's UNTESTED") == "untested" and M.TestingNote("They haven't been tried in game yet.") ~= nil)
Check("notes: plain game text isn't one", M.TestingNote("Ready to use: tested armor, and 5 tries") == nil)
Check("notes: a macro's status isn't in Playbook's data", not M.PlaybookData(data, byClass):find("status", 1, true))
disk["r/classes/warrior/note.macro"] = MacroText(Header({ about = "Charges. Not tested yet." }), "/cast Charge")
files, printed = Files()
Check("main: a testing note in Playbook's data fails", M.Main({ "docs", "r", "classes/warrior/note.macro" }, files) == 1
    and Has(printed, "addons/Playbook/PlaybookData.lua: line") and Has(printed, "\"not tested\" is a testing note"))
disk["r/addons/Playbook/CHANGELOG.md"] = "# Changelog\n\n- New. It hasn't been tried in game.\n"
files, printed = Files()
Check("main: a testing note in the changelog fails", M.Main({ "check", "r", "classes/warrior/charge.macro" }, files) == 1
    and Has(printed, "addons/Playbook/CHANGELOG.md: line 3"))
disk["r/addons/Playbook/CHANGELOG.md"] = nil

-- A key plan in the folder: checked, and on the class page and in Playbook's data.
disk["r/classes/warrior/keys.txt"] = "plan|ten|Ten\nease|ten|2\nbar|ten|2\nrole|solo|Solo|stance:1\n"
    .. "key|ten|solo|2|macro|charge|any|\n"
files, printed = Files()
Check("main: a key plan makes the pages stale", M.Main({ "check", "r", "classes/warrior/charge.macro" }, files) == 1)
files, printed = Files()
Check("main: docs adds the key plan", M.Main({ "docs", "r", "classes/warrior/charge.macro" }, files) == 0
    and disk["r/classes/warrior/README.md"]:find("## Key plan: Ten", 1, true)
    and disk["r/addons/Playbook/PlaybookData.lua"]:find("slug = \"ten\"", 1, true))
disk["r/classes/warrior/keys.txt"] = "plan|ten|Ten\nkey|ten|solo|2|macro|charge|any|\n"
files, printed = Files()
Check("main: a bad key plan fails with its path", M.Main({ "check", "r", "classes/warrior/charge.macro" }, files) == 1
    and Has(printed, "classes/warrior/keys.txt: line 2: unknown role \"solo\"")
    and Has(printed, "classes/warrior/keys.txt: line 1: plan \"ten\" needs an ease| line"))
disk["r/classes/warrior/keys.txt"] = "nonsense\n"
files, printed = Files()
Check("main: an unreadable key plan line", M.Main({ "check", "r", "classes/warrior/charge.macro" }, files) == 1
    and Has(printed, "classes/warrior/keys.txt: line 1: unknown row"))
disk["r/classes/warrior/keys.txt"] = nil

-- Talent plans: trees from data/talents/<class>.txt, a plan from classes/<class>/talents.txt.
local TREE_TEXT = table.concat({
    "# comment",
    "talent|arms|0|0|5|101|icon_a|Alpha|",
    "talent|arms|0|1|3|102|icon_b|Beta|",
    "talent|arms|1|0|2|103|icon_c|Gamma|alpha:5",
    "talent|fury|0|0|1|201|icon_d|Delta|",
}, "\n")
local warriorInfo = M.BuildData({ classes = FILES.classes }).classes.warrior
local trees, treeProblems = M.ParseTalentTrees(TREE_TEXT, warriorInfo)
Check("talent trees: read", #treeProblems == 0 and #trees.list == 4 and trees.byName.gamma.row == 1
    and trees.byName.gamma.treeName == "Arms" and trees.byName.gamma.needs.name == "Alpha"
    and trees.byName.alpha.spell == 101 and trees.byName.alpha.icon == "icon_a")
local function TreeProblems(text)
    local _, problems = M.ParseTalentTrees(text, warriorInfo)
    return problems
end
Check("talent trees: a short row", Has(TreeProblems("talent|arms|0|0|5\n"), "line 1: a row is talent|"))
Check("talent trees: an unknown tree", Has(TreeProblems("talent|holy|0|0|5|1|i|A|\n"), "\"holy\" isn't one"))
Check("talent trees: ranks past 5", Has(TreeProblems("talent|arms|0|0|6|1|i|A|\n"), "ranks (1 to 5)"))
Check("talent trees: a letter for a number", Has(TreeProblems("talent|arms|x|0|1|1|i|A|\n"), "are numbers"))
Check("talent trees: no icon", Has(TreeProblems("talent|arms|0|0|1|1||A|\n"), "an icon and a name"))
Check("talent trees: listed twice", Has(TreeProblems("talent|arms|0|0|1|1|i|A|\ntalent|arms|0|1|1|2|i|a|\n"),
    "line 2: \"a\" is listed twice"))
Check("talent trees: a needs with no ranks", Has(TreeProblems("talent|arms|0|0|1|1|i|A|Beta\n"), "Talent:ranks"))
Check("talent trees: needs another tree's talent",
    Has(TreeProblems("talent|fury|0|0|1|1|i|A|\ntalent|arms|1|0|1|2|i|B|A:1\n"), "line 2: it needs \"A\""))
Check("talent trees: needs a talent in its own row",
    #TreeProblems("talent|arms|0|0|1|1|i|A|\ntalent|arms|0|1|1|2|i|B|A:1\n") == 0)
Check("talent trees: needs itself", Has(TreeProblems("talent|arms|0|0|1|1|i|A|A:1\n"), "isn't another talent"))
Check("talent trees: needs a talent in a lower row",
    Has(TreeProblems("talent|arms|0|0|1|1|i|A|B:1\ntalent|arms|1|1|1|2|i|B|\n"), "line 1: it needs \"B\""))
Check("talent trees: needs more ranks than it has",
    Has(TreeProblems("talent|arms|0|0|1|1|i|A|\ntalent|arms|1|0|1|2|i|B|A:2\n"), "that many ranks"))

local function PlanProblemsFor(text)
    local plan, problems = M.ParseTalentPlan(text)
    if #problems == 0 then
        problems = M.CheckTalentPlan(plan, trees)
    end
    return problems, plan
end
local GOOD_PLAN = "build|main|Main build\n\nstep|main|Alpha|5|First.\nstep|main|Beta|2|Second.\n"
    .. "step|main|Gamma|2|Third.\nstep|main|beta|3|Fourth.\nstep|main|Delta|1|Fifth.\n"
local goodProblems, goodPlan = PlanProblemsFor(GOOD_PLAN)
local steps = goodPlan.builds[1].steps
Check("talent plan: a good plan", #goodProblems == 0 and goodPlan.builds[1].label == "Main build"
    and steps[1].first == 1 and steps[2].first == 6 and steps[3].first == 8 and steps[4].from == 2
    and steps[4].first == 10 and steps[4].talent.name == "Beta" and steps[5].first == 11)
Check("talent plan: points to add and the total after", M.StepAdd(steps[1]) == "+5" and M.StepTotal(steps[1]) == 5
    and M.StepAdd(steps[4]) == "+1" and M.StepTotal(steps[4]) == 10)
local talentPage = M.TalentSection(goodPlan)
Check("talent plan: the class page's table", talentPage:find("| Add | Talent | Total | Tree | Why |", 1, true) ~= nil
    and talentPage:find("| +5 | Alpha 5/5 | 5 |", 1, true) ~= nil and talentPage:find("| +1 | Beta 3/3 | 10 |", 1, true) ~= nil)
Check("talent plan: no builds", Has(PlanProblemsFor("# nothing\n"), "no build rows"))
Check("talent plan: a bad build slug", Has(PlanProblemsFor("build|Main|M\n"), "line 1: a build has"))
Check("talent plan: a build twice", Has(PlanProblemsFor("build|main|M\nbuild|main|N\n"), "line 2: another build"))
Check("talent plan: a step before its build", Has(PlanProblemsFor("step|main|Alpha|1|W.\nbuild|main|M\n"),
    "line 1: no build \"main\""))
Check("talent plan: an unknown row", Has(PlanProblemsFor("build|main|M\nstep|main|Alpha|1\n"), "line 2: rows are"))
Check("talent plan: a build with no steps", Has(PlanProblemsFor("build|main|M\n"), "line 1: build \"main\" has no"))
Check("talent plan: an unknown talent", Has(PlanProblemsFor("build|main|M\nstep|main|Omega|1|W.\n"),
    "line 2: no talent \"Omega\""))
Check("talent plan: past its ranks", Has(PlanProblemsFor("build|main|M\nstep|main|Beta|4|W.\n"),
    "Beta's rank is a whole number above 0, at most 3"))
Check("talent plan: a rank that doesn't go up",
    Has(PlanProblemsFor("build|main|M\nstep|main|Beta|2|W.\nstep|main|Beta|2|W.\n"), "line 3: Beta's rank"))
Check("talent plan: a row not open yet", Has(PlanProblemsFor("build|main|M\nstep|main|Beta|3|W.\nstep|main|Gamma|1|W.\n"),
    "Gamma needs 5 points in Arms first; the plan has 3 there"))
Check("talent plan: what a talent needs comes first",
    Has(PlanProblemsFor("build|main|M\nstep|main|Alpha|4|W.\nstep|main|Beta|1|W.\nstep|main|Gamma|1|W.\n"),
        "Gamma needs Alpha at rank 5 first"))
Check("talent plan: an empty why", Has(PlanProblemsFor("build|main|M\nstep|main|Alpha|1|\n"), "why is one short"))
Check("talent plan: a long why", Has(PlanProblemsFor("build|main|M\nstep|main|Alpha|1|" .. ("w"):rep(141) .. "\n"),
    "140 letters"))
local oldMax = M.MAX_TALENT_POINTS
M.MAX_TALENT_POINTS = 6
Check("talent plan: too many points", Has(PlanProblemsFor(GOOD_PLAN), "line 4: the build passes 6 points"))
M.MAX_TALENT_POINTS = oldMax
Check("talent plan: the class page section", M.TalentSection(goodPlan):find(
    "| +1 | Beta 3/3 | 10 | Arms | Fourth. |", 1, true) ~= nil)

-- In a repo folder: the plan goes on the class page and into Playbook's data, problems name the file.
disk["r/classes/warrior/talents.txt"] = GOOD_PLAN
disk["r/data/talents/warrior.txt"] = TREE_TEXT
files, printed = Files()
Check("main: docs adds the talent plan", M.Main({ "docs", "r", "classes/warrior/charge.macro" }, files) == 0
    and disk["r/classes/warrior/README.md"]:find("## Talent plan", 1, true)
    and disk["r/addons/Playbook/PlaybookTalentData.lua"]:find("name = \"Gamma\", spell = 103", 1, true)
    and disk["r/addons/Playbook/PlaybookTalentData.lua"]:find("{ \"Fury\", 201, \"Delta\" },", 1, true))
disk["r/classes/warrior/talents.txt"] = "build|main|M\nstep|main|Omega|1|W.\n"
files, printed = Files()
Check("main: a bad talent plan fails with its path", M.Main({ "check", "r", "classes/warrior/charge.macro" }, files) == 1
    and Has(printed, "classes/warrior/talents.txt: line 2: no talent \"Omega\""))
disk["r/data/talents/warrior.txt"] = "talent|holy|0|0|1|1|i|A|\n"
files, printed = Files()
Check("main: a bad tree file fails with its path", M.Main({ "check", "r", "classes/warrior/charge.macro" }, files) == 1
    and Has(printed, "data/talents/warrior.txt: line 1: \"holy\""))
disk["r/data/talents/warrior.txt"] = nil
files, printed = Files()
Check("main: a plan with no trees", M.Main({ "check", "r", "classes/warrior/charge.macro" }, files) == 1
    and Has(printed, "classes/warrior/talents.txt: no data/talents/warrior.txt"))
disk["r/classes/warrior/talents.txt"] = nil

-- Trainer lists: ranks from data/trainer/<class>.txt, verdicts from classes/<class>/trainer.txt.
local RANK_TEXT = table.concat({
    "# rank|name|rank|level|spell ID|icon",
    "rank|Heroic Strike|1|1|78|hs",
    "rank|Charge|1|4|100|ch",
    "rank|Rend|1|4|772|rd",
    "rank|Heroic Strike|2|8|284|hs",
    "rank|Execute|1|24|5308|ex",
    "rank|Charge|2|26|6178|ch",
    "rank|Mortal Strike|2|48|21551|ms",
}, "\n") .. "\n"
local TRAINER_TEXT = "spell|Heroic Strike|train|Dump.\nspell|Charge|train|Open.\nspell|Rend|skip|Bleed.\n"
    .. "spell|Execute|skip|Finish.\nspell|Mortal Strike|train|Talent.\n"
local ranks, rankProblems = M.ParseTrainerRanks(RANK_TEXT)
Check("trainer ranks: read", #rankProblems == 0 and #ranks.list == 7 and #ranks.byName["heroic strike"] == 2
    and ranks.byName.charge[2].level == 26 and ranks.byName.charge[2].spell == 6178)
local function RankProblems(text)
    local _, problems = M.ParseTrainerRanks(text)
    return problems
end
Check("trainer ranks: a short row", Has(RankProblems("rank|Charge|1|4\n"), "line 1: a row is rank|"))
Check("trainer ranks: a letter for a number", Has(RankProblems("rank|Charge|x|4|100|ch\n"), "are numbers"))
Check("trainer ranks: no icon", Has(RankProblems("rank|Charge|1|4|100|\n"), "needs a name and an icon"))
Check("trainer ranks: a rank skipped", Has(RankProblems("rank|Charge|1|4|100|ch\nrank|Charge|3|26|6178|ch\n"),
    "line 2: Charge rank 3 comes after rank 1 at level 4"))
Check("trainer ranks: a level going down", Has(RankProblems("rank|Charge|1|4|100|ch\nrank|Charge|2|2|6178|ch\n"),
    "ranks count up by one, never at a lower level"))
Check("trainer ranks: two ranks at one level", #RankProblems("rank|Charge|1|4|100|ch\nrank|Charge|2|4|6178|ch\n") == 0)

local trainerPlan, trainerPlanProblems = M.ParseTrainerPlan(TRAINER_TEXT)
Check("trainer plan: read", #trainerPlanProblems == 0 and #trainerPlan.list == 5
    and trainerPlan.byName.rend.verdict == "skip")
local function TrainerPlanProblems(text)
    local _, problems = M.ParseTrainerPlan(text)
    return problems
end
Check("trainer plan: an unknown row", Has(TrainerPlanProblems("spell|Charge|train\n"), "line 1: a row is spell|"))
Check("trainer plan: a bad verdict", Has(TrainerPlanProblems("spell|Charge|maybe|Why.\n"), "the verdict is train or skip"))
Check("trainer plan: an empty why", Has(TrainerPlanProblems("spell|Charge|train|\n"), "why is one short sentence"))
Check("trainer plan: a long why", Has(TrainerPlanProblems("spell|Charge|train|" .. ("w"):rep(141) .. "\n"),
    "140 letters at most"))
Check("trainer plan: a spell twice", Has(TrainerPlanProblems("spell|Charge|train|A.\nspell|charge|skip|B.\n"),
    "line 2: charge has a row already"))
Check("trainer plan: no rows", Has(TrainerPlanProblems("# nothing\n"), "no spell rows"))
local altPlan, altProblems = M.ParseTrainerPlan("spell|Rend|skip|Bleed.\nspell|Rend|train|Arms bleeds.|arms,fury\n")
Check("trainer plan: a row for some builds", #altProblems == 0 and #altPlan.list == 1
    and altPlan.byName.rend.verdict == "skip" and #altPlan.byName.rend.alt == 1
    and altPlan.byName.rend.alt[1].builds[2] == "fury" and altPlan.byName.rend.alt[1].why == "Arms bleeds."
    and altPlan.byName.rend.alt[1].line == 2)
Check("trainer plan: builds after the why", Has(TrainerPlanProblems("spell|Rend|skip|B.|\n"),
    "line 1: a row is spell|"))
Check("trainer plan: a row for some builds with none for the rest",
    Has(TrainerPlanProblems("spell|Rend|train|A.|arms\n"), "line 1: Rend: a row for some builds needs a row for the rest"))
Check("trainer plan: a build named twice for a spell",
    Has(TrainerPlanProblems("spell|Rend|skip|B.\nspell|Rend|train|A.|arms\nspell|Rend|skip|C.|fury,arms\n"),
        "line 3: Rend has a row for arms already"))

local USES = { charge = { "Key 2 (Charge/Strike)" } }
local trainerRows, checkProblems = M.CheckTrainer(trainerPlan, ranks, data.spells.warrior, USES)
local byKey = {}
for _, row in ipairs(trainerRows) do
    byKey[row.name .. " " .. row.rank] = row
end
Check("trainer check: a good list in level order", #checkProblems == 0 and #trainerRows == 7
    and trainerRows[1].name == "Heroic Strike" and trainerRows[7].name == "Mortal Strike"
    and trainerRows[2].level == 4 and trainerRows[2].spell < trainerRows[3].spell)
Check("trainer check: rank 1 from data/spells, later ranks the verdict", byKey["Heroic Strike 1"].how == "start"
    and byKey["Heroic Strike 2"].how == "train" and byKey["Charge 1"].how == "train" and byKey["Rend 1"].how == "skip")
Check("trainer check: a talent's spell, and where a spell is used", byKey["Mortal Strike 2"].talent == true
    and byKey["Charge 1"].talent == false and byKey["Charge 2"].uses == "Key 2 (Charge/Strike)"
    and byKey["Rend 1"].uses == "" and byKey["Execute 1"].why == "Finish.")
--- Check a list; the plan's problems, then the data's, each list kept apart.
local function TrainerCheck(rankText, planText, uses)
    local _, problems, dataProblems = M.CheckTrainer(M.ParseTrainerPlan(planText), M.ParseTrainerRanks(rankText),
        data.spells.warrior, uses)
    return problems, dataProblems
end
local function DataSide(rankText, planText)
    local _, dataProblems = TrainerCheck(rankText, planText)
    return dataProblems
end
Check("trainer check: a spell not in data/spells",
    Has(DataSide("rank|Slam|1|20|1464|sl\n", "spell|Slam|skip|No.\n"), "line 1: Slam isn't in this class's"))
Check("trainer check: a talent's spell at rank 1",
    Has(DataSide("rank|Mortal Strike|1|40|12294|ms\n", "spell|Mortal Strike|train|T.\n"),
        "Mortal Strike starts at rank 1; a talent's spell starts at 2"))
Check("trainer check: another spell at rank 2",
    Has(DataSide("rank|Charge|2|4|100|ch\n", "spell|Charge|train|C.\n"), "Charge starts at rank 2"))
Check("trainer check: rank 1 at another level than data/spells",
    Has(DataSide("rank|Charge|1|6|100|ch\n", "spell|Charge|train|C.\n"),
        "Charge rank 1 is level 6 here and level 4 in data/spells"))
Check("trainer check: a spell with no verdict",
    Has(TrainerCheck("rank|Charge|1|4|100|ch\nrank|Rend|1|4|772|rd\n", "spell|Charge|train|C.\n"),
        "Rend has no row; the trainer teaches it"))
Check("trainer check: a used spell skipped",
    Has(TrainerCheck("rank|Charge|1|4|100|ch\n", "spell|Charge|skip|C.\n", USES),
        "line 1: Charge is used (Key 2 (Charge/Strike)), so it's train"))
Check("trainer check: a verdict for a spell the trainer doesn't teach",
    Has(TrainerCheck("rank|Charge|1|4|100|ch\n", "spell|Charge|train|C.\nspell|Rend|skip|R.\n"),
        "line 2: the trainer data has no Rend"))
local ordered = TrainerCheck("rank|Rend|1|4|772|rd\nrank|Charge|1|4|100|ch\nrank|Execute|1|24|5308|ex\n",
    "spell|Bloodthirst|skip|B.\nspell|Execute|skip|E.\nspell|Slam|skip|S.\n")
Check("trainer check: problems in line order, rows with no line last", #ordered == 4
    and ordered[1]:find("^line 1: the trainer data has no Bloodthirst") and ordered[2]:find("^line 3: the trainer data")
    and ordered[3] == "Charge has no row; the trainer teaches it" and ordered[4] == "Rend has no row; the trainer teaches it")
local altRows, altCheckProblems = M.CheckTrainer(
    M.ParseTrainerPlan("spell|Rend|skip|Bleed.\nspell|Rend|train|Arms bleeds.|arms\nspell|Charge|train|C.\n"),
    M.ParseTrainerRanks("rank|Charge|1|4|100|ch\nrank|Rend|1|4|772|rd\n"), data.spells.warrior, USES, { arms = true })
local altRend = altRows[1].name == "Rend" and altRows[1] or altRows[2]
Check("trainer check: a build's own verdict on each rank", #altCheckProblems == 0 and altRend.how == "skip"
    and altRend.alt.arms.how == "train" and altRend.alt.arms.why == "Arms bleeds." and altRows[1].alt ~= altRows[2].alt)
Check("trainer check: a row for a build the talent plan doesn't have",
    Has(TrainerCheck("rank|Rend|1|4|772|rd\n", "spell|Rend|skip|B.\nspell|Rend|train|A.|fury\n"),
        "line 2: Rend: the talent plan has no build fury"))
Check("trainer check: a used spell skipped by one build",
    Has(TrainerCheck("rank|Charge|1|4|100|ch\n", "spell|Charge|train|C.\nspell|Charge|skip|S.|arms\n", USES),
        "line 2: Charge is used (Key 2 (Charge/Strike)), so it's train"))
local dataOrdered = DataSide("rank|Slam|1|20|1|s\nrank|Whirlwind|1|36|2|w\n", "spell|Slam|skip|S.\n")
Check("trainer check: data problems in line order", #dataOrdered == 2 and dataOrdered[1]:find("^line 1: Slam")
    and dataOrdered[2]:find("^line 2: Whirlwind"))

local uses = M.SpellUses({ keys = {
    { kind = "macro", name = "charge", key = "2" },
    { kind = "spell", name = "Heroic Strike", key = "3" },
    { kind = "macro", name = "missing", key = "4" },
} }, {
    { key = "warrior/charge", fields = { button = "Charge/Strike" }, spells = { Charge = {}, ["Heroic Strike"] = {} },
        steps = { { spells = { Rend = {} } } } },
    { key = "warrior/other", fields = { name = "Other" }, spells = { Execute = {} } },
})
Check("spell uses: keys with their macros, then macros on no key", table.concat(uses.charge, ";") == "Key 2 (Charge/Strike)"
    and table.concat(uses["heroic strike"], ";") == "Key 2 (Charge/Strike);Key 3"
    and table.concat(uses.rend, ";") == "Key 2 (Charge/Strike)" and table.concat(uses.execute, ";") == "Other")
local mixed = M.SpellUses(nil, { { key = "w/a", fields = { button = "Zed" }, spells = { Charge = {} } },
    { key = "w/b", fields = { button = "Alpha" }, spells = { Charge = {} } } })
Check("spell uses: no key plan, macros by name", table.concat(mixed.charge, ";") == "Alpha;Zed"
    and next(M.SpellUses(nil, nil)) == nil)
local keyFirst = M.SpellUses({ keys = { { kind = "spell", name = "Charge", key = "Q" } } },
    { { key = "w/a", fields = { button = "Alpha" }, spells = { Charge = {} } } })
Check("spell uses: keys before macros", table.concat(keyFirst.charge, ";") == "Key Q;Alpha")

-- Per-build trainer verdicts: a spell on a key for one build only needs to be train there.
local BUILD_USES = { arms = { rend = { "Key 3" } }, fury = {} }
local function BuildTrainer(planText, uses)
    local _, problems = M.CheckTrainer(M.ParseTrainerPlan(planText), M.ParseTrainerRanks("rank|Rend|1|4|772|rd\n"),
        data.spells.warrior, nil, { arms = true, fury = true }, uses or BUILD_USES)
    return problems
end
Check("trainer check: a spell on one build's key, skipped for the others, is fine",
    #BuildTrainer("spell|Rend|skip|B.\nspell|Rend|train|Arms bleeds.|arms\n") == 0)
Check("trainer check: a build's key needs its build's verdict to be train",
    Has(BuildTrainer("spell|Rend|train|B.\nspell|Rend|skip|No.|arms\n"),
        "line 2: Rend is used (Key 3 (arms)), so it's train"))
Check("trainer check: the usual row counts for builds with no row of their own",
    Has(BuildTrainer("spell|Rend|skip|B.\n"), "line 1: Rend is used (Key 3 (arms)), so it's train")
    and #BuildTrainer("spell|Rend|skip|B.\nspell|Rend|train|A.|arms\n",
        { arms = { rend = { "Key 3" } }, fury = {} }) == 0)

local usesRows = M.CheckTrainer(M.ParseTrainerPlan("spell|Rend|train|B.\nspell|Charge|train|C.\n"),
    M.ParseTrainerRanks("rank|Charge|1|4|100|ch\nrank|Rend|1|4|772|rd\nrank|Rend|2|10|6546|rd\n"), data.spells.warrior, nil,
    { prot = true, arms = true, fury = true },
    { prot = { rend = { "Key 3" } }, arms = { rend = { "Key 3" } }, fury = { charge = { "Key 2" } } }, "prot")
local usesRend, usesCharge = usesRows[2], usesRows[1]
Check("trainer check: uses is the first build's, usesFor the builds that differ",
    usesRend.uses == "Key 3" and usesRend.usesFor.fury == "" and usesRend.usesFor.arms == nil
    and usesCharge.uses == "" and usesCharge.usesFor.fury == "Key 2" and usesRows[3].usesFor.fury == "")
local usesSection = M.TrainerSection(usesRows, { { slug = "prot", label = "Protection" },
    { slug = "arms", label = "Arms, two hands" }, { slug = "fury", label = "Fury, two weapons" } })
Check("trainer section: other builds' uses, by short name", usesSection:find("| Rend | 4, 10 | Train | Key 3; Fury: - |", 1, true)
    ~= nil and usesSection:find("| Charge | 4 | Train | -; Fury: Key 2 |", 1, true) ~= nil)
local usesData = assert(loadstring(M.PlaybookTrainerData(data, { warrior = usesRows })))()
Check("data file: usesFor comes back on every rank", usesData.warrior[2].usesFor.fury == ""
    and usesData.warrior[3].usesFor.fury == "" and usesData.warrior[1].usesFor.fury == "Key 2"
    and usesData.warrior[2].uses == "Key 3")
local splitUses = { usesRows[2], { level = 10, name = "Rend", rank = 2, spell = 6546, icon = "rd", how = "train",
    talent = false, uses = "Key 3", why = "B.", alt = {}, usesFor = { fury = "Key 9" } } }
Check("data file: two ranks with different usesFor are a bug", not pcall(M.TrainerSpells, splitUses))

-- Key rows for some talent builds (a ninth field).
local BUILD_KEYS = KEYS_TEXT .. "\n" .. table.concat({
    "key|ten|all|3|spell|Rend|any|Bleed first.|arms",
    "key|ten|all|Q|spell|Execute|tauren|Finish.|arms,fury",
}, "\n")
local buildPlan, buildParse = M.ParseKeyPlan(BUILD_KEYS)
Check("key plan: a key row for some builds", #buildParse == 0 and buildPlan.keys[5].builds[1] == "arms"
    and buildPlan.keys[6].builds[2] == "fury" and buildPlan.keys[1].builds == nil)
Check("key plan: an empty builds field", Has(select(2, M.ParseKeyPlan("key|ten|all|3|spell|Rend|any|B.|\n")),
    "line 1: a key row's builds field names a build"))
Check("key plan: a build's row may share a usual row's key", #M.CheckKeyPlan(buildPlan, "warrior", macroKeys, data) == 0)
local armsKeys, furyKeys, otherKeys = M.KeyPlanForBuild(buildPlan, "arms").keys, M.KeyPlanForBuild(buildPlan, "fury").keys,
    M.KeyPlanForBuild(buildPlan, "prot").keys
local function Names(keys)
    local list = {}
    for _, entry in ipairs(keys) do
        list[#list + 1] = entry.key .. "=" .. entry.name
    end
    return table.concat(list, ",")
end
Check("key plan for a build: its rows replace the usual ones on their keys",
    Names(armsKeys) == "2=grow,2=charge,3=Rend,Q=Execute" and Names(furyKeys) == "2=grow,2=charge,3=Heroic Strike,Q=Execute"
    and Names(otherKeys) == "2=grow,2=charge,3=Heroic Strike,Q=War Stomp" and #buildPlan.keys == 6)
local BUILD_TALENTS = { builds = {
    { slug = "prot", label = "Protection", steps = {} },
    { slug = "arms", label = "Arms, two hands", steps = { { talent = { name = "Mortal Strike" } } } },
    { slug = "fury", label = "Fury", steps = {} },
}, talentNames = { ["Mortal Strike"] = true } }
Check("key builds: a good plan", #M.CheckKeyBuilds(buildPlan, BUILD_TALENTS) == 0)
local function KeyBuildProblems(extra)
    return M.CheckKeyBuilds(M.ParseKeyPlan(BUILD_KEYS .. "\n" .. extra), BUILD_TALENTS)
end
Check("key builds: a build the talent plan doesn't have",
    Has(KeyBuildProblems("key|ten|all|1|spell|Rend|any|B.|nope"), "line 14: the talent plan has no build nope")
    and Has(M.CheckKeyBuilds(buildPlan, nil), "line 12: the talent plan has no build arms"))
Check("key builds: a talent on a key for a build that doesn't take it",
    Has(KeyBuildProblems("key|ten|all|1|spell|Mortal Strike|any|Hit."),
        "line 14: Mortal Strike is a talent the fury build doesn't take; give that build its own row for 1")
    and #KeyBuildProblems("key|ten|all|1|spell|Mortal Strike|any|Hit.|arms") == 0)
Check("key builds: a row for the first build",
    Has(KeyBuildProblems("key|ten|all|1|spell|Rend|any|B.|prot"), "line 14: prot is the first build, whose keys are"))
local TALENT_MACROS = { { key = "warrior/charge", spells = { Charge = {} }, steps = { { spells = { ["Mortal Strike"] = {} } } } } }
local macroTalent = M.CheckKeyBuilds(M.ParseKeyPlan(BUILD_KEYS), BUILD_TALENTS, TALENT_MACROS)
Check("key builds: a keyed macro that casts a talent a build doesn't take",
    Has(macroTalent, "line 9: macro charge casts Mortal Strike, a talent the prot build doesn't take")
    and Has(macroTalent, "a talent the fury build doesn't take") and not Has(macroTalent, "the arms build doesn't")
    and #M.CheckKeyBuilds(M.ParseKeyPlan(KEYS_TEXT .. "\nkey|ten|defensive|2|spell|Rend|any|B.|fury"),
        { builds = { BUILD_TALENTS.builds[2], BUILD_TALENTS.builds[3] }, talentNames = BUILD_TALENTS.talentNames },
        TALENT_MACROS) == 0)
local twice = KeyBuildProblems("key|ten|all|1|spell|Rend|any|Again.|arms")
Check("key builds: one ability on two keys in a build, said once",
    Has(twice, "line 14: Rend is already on 3 (line 12), in the arms build") and #twice == 1)
Check("key builds: two rows for one build on one key",
    Has(KeyBuildProblems("key|ten|all|3|spell|Charge|any|C.|arms"), "line 14: 3 already has Rend (line 12), in the arms build"))
local buildUses = M.SpellUses(buildPlan, {})
local armsUses = M.SpellUses(M.KeyPlanForBuild(buildPlan, "arms"), {})
Check("spell uses: a key for some builds counts, and a build's keys leave out what it replaced",
    table.concat(buildUses.rend, ";") == "Key 3" and table.concat(buildUses.execute, ";") == "Key Q"
    and armsUses["heroic strike"] == nil)
-- A macro on a key counts only for the builds that have it on one: not for the others when only some
-- builds have it, nor for a build that put something else on its key. One on no key at all still
-- counts for every build.
local healPlan = M.ParseKeyPlan(KEYS_TEXT .. "\nkey|ten|all|3|macro|heal|any||arms")
local healMacros = { { key = "warrior/heal", fields = { button = "Heal" }, spells = { ["Healing Surge"] = {} } },
    { key = "warrior/spare", fields = { button = "Spare" }, spells = { Bloodrage = {} } } }
local keyed = M.KeyedMacros(healPlan)
local armsHeal = M.SpellUses(M.KeyPlanForBuild(healPlan, "arms"), healMacros, keyed)
local furyHeal = M.SpellUses(M.KeyPlanForBuild(healPlan, "fury"), healMacros, keyed)
Check("spell uses: a macro on some builds' keys only is used by those builds",
    keyed.heal == true and keyed.spare == nil and next(M.KeyedMacros(nil)) == nil
    and table.concat(armsHeal["healing surge"], ";") == "Key 3 (Heal)" and furyHeal["healing surge"] == nil
    and table.concat(furyHeal.bloodrage, ";") == "Spare"
    and table.concat(M.SpellUses(M.KeyPlanForBuild(healPlan, "fury"), healMacros)["healing surge"], ";") == "Heal")
local swapPlan = M.ParseKeyPlan(KEYS_TEXT .. "\nkey|ten|all|Q|macro|heal|any|"
    .. "\nkey|ten|all|Q|spell|Execute|any|Finish it.|arms")
local swapKeyed = M.KeyedMacros(swapPlan)
local armsSwap = M.SpellUses(M.KeyPlanForBuild(swapPlan, "arms"), healMacros, swapKeyed)
local furySwap = M.SpellUses(M.KeyPlanForBuild(swapPlan, "fury"), healMacros, swapKeyed)
Check("spell uses: a usual macro isn't used by a build that replaced its key",
    armsSwap["healing surge"] == nil and table.concat(armsSwap.execute, ";") == "Key Q"
    and table.concat(armsSwap.bloodrage, ";") == "Spare"
    and table.concat(furySwap["healing surge"], ";") == "Key Q (Heal)")
local sameKey = M.SpellUses(M.ParseKeyPlan(KEYS_TEXT .. "\nkey|ten|all|3|spell|Heroic Strike|any|Dump.|arms"), {})
Check("spell uses: a build's row like the usual one adds nothing", table.concat(sameKey["heroic strike"], ";") == "Key 3")
local buildSection = M.KeyPlanSection(buildPlan, "warrior", data, {}, nil, BUILD_TALENTS)
Check("key plan: the class page lists each build's own keys",
    buildSection:find("**Arms, two hands:** these keys change; the rest stay as above.\n\n- 3: Rend. Bleed first.\n"
        .. "- Q: Execute (Tauren). Finish.", 1, true) ~= nil
    and buildSection:find("**Fury:** these keys change", 1, true) ~= nil
    and buildSection:find("| 3 | Heroic Strike | Heroic Strike |", 1, true) ~= nil)
local roleBuild = M.ParseKeyPlan(KEYS_TEXT .. "\nkey|ten|battle|2|spell|Rend|any|Bleed.|arms")
Check("key plan: a build's key in one role names the role",
    M.KeyPlanSection(roleBuild, "warrior", data, {}, nil, BUILD_TALENTS):find("- 2 (Battle: solo): Rend. Bleed.", 1, true) ~= nil)
local buildData = assert(loadstring(M.PlaybookData(data, byClass, { warrior = buildPlan }, { warrior = {} })))()
local writtenKeys = buildData.keyPlans.warrior.plans[1].keys
Check("data file: a key for some builds keeps its builds", writtenKeys[5].builds[1] == "arms"
    and writtenKeys[6].builds[2] == "fury" and writtenKeys[1].builds == nil)

local section = M.TrainerSection(trainerRows)
Check("trainer section: one row per spell with its levels", section:find("## Trainer", 1, true) ~= nil
    and section:find("| Heroic Strike | 1 (you start with it), 8 | Train | - | Dump. |", 1, true) ~= nil
    and section:find("| Charge | 4, 26 | Train | Key 2 (Charge/Strike) | Open. |", 1, true) ~= nil
    and section:find("| Mortal Strike | 48 | Train (if your build takes the talent) | - | Talent. |", 1, true) ~= nil)
local altSection = M.TrainerSection(altRows, { { slug = "arms", label = "Arms, for leveling" } })
Check("trainer section: a build's own verdict and why", altSection:find(
    "| Rend | 4 | Skip (Arms: Train) | - | Bleed. Arms: Arms bleeds. |", 1, true) ~= nil)
local sharedRows = M.CheckTrainer(
    M.ParseTrainerPlan("spell|Rend|skip|B.\nspell|Rend|train|Both.|arms,fury\nspell|Rend|skip|P.|prot\n"),
    M.ParseTrainerRanks("rank|Rend|1|4|772|rd\n"), data.spells.warrior, nil, { arms = true, fury = true, prot = true })
local shared = M.TrainerSection(sharedRows, { { slug = "arms", label = "Arms" }, { slug = "prot", label = "Prot" },
    { slug = "fury", label = "Fury, two weapons" } })
Check("trainer section: builds sharing a row are named together", shared:find(
    "| Rend | 4 | Skip (Arms, Fury: Train; Prot: Skip) | - | B. Arms, Fury: Both. Prot: P. |", 1, true) ~= nil)
local twinRows = M.CheckTrainer(
    M.ParseTrainerPlan("spell|Rend|skip|B.\nspell|Rend|train|Both.|arms,arms-group\n"),
    M.ParseTrainerRanks("rank|Rend|1|4|772|rd\n"), data.spells.warrior, nil, { arms = true, ["arms-group"] = true })
Check("trainer section: two builds of one tree are told apart", M.TrainerSection(twinRows,
    { { slug = "arms", label = "Arms, for leveling" }, { slug = "arms-group", label = "Arms, for dungeons" } }):find(
    "| Rend | 4 | Skip (Arms, Arms (group): Train) | - | B. Arms, Arms (group): Both. |", 1, true) ~= nil)
local questRows = { { level = 10, name = "Taunt", rank = 1, how = "quest", talent = false, uses = "", why = "T." },
    { level = 48, name = "Prayer", rank = 1, how = "book", talent = false, uses = "", why = "P." },
    { level = 10, name = "Stars", rank = 1, how = "other", talent = false, uses = "", why = "S." } }
local questSection = M.TrainerSection(questRows)
Check("trainer section: quest, book and other spells with no trainer rank",
    questSection:find("| Taunt | 10 (class quest) | - | - | T. |", 1, true) ~= nil
    and questSection:find("| Prayer | 48 (book) | - | - | P. |", 1, true) ~= nil
    and questSection:find("| Stars | 10 (not from the trainer) | - | - | S. |", 1, true) ~= nil)

-- In a repo folder: the list goes on the class page and into Playbook's data, problems name the file.
disk["r/classes/warrior/trainer.txt"] = TRAINER_TEXT
disk["r/data/trainer/warrior.txt"] = RANK_TEXT
files, printed = Files()
local docsOk = M.Main({ "docs", "r", "classes/warrior/charge.macro" }, files) == 0
local docsTrainer = docsOk and assert(loadstring(disk["r/addons/Playbook/PlaybookTrainerData.lua"]))().warrior
local docsCharge = docsTrainer and docsTrainer[6]
Check("main: docs adds the trainer list", docsOk and disk["r/classes/warrior/README.md"]:find("## Trainer", 1, true)
    and docsCharge.name == "Charge" and docsCharge.rank == 2 and docsCharge.spell == 6178 and docsCharge.level == 26
    and docsCharge.how == "train" and docsCharge.uses == "Charge/Strike" and docsCharge.why == "Open."
    and docsCharge.icon == "ch" and docsTrainer[1].name == "Heroic Strike" and #docsTrainer == 7)

-- The data file writes each spell's shared fields once and one short row per rank, then rebuilds
-- the rows as it loads: a rank's own icon, and a build's verdict on a rank 1 learned another way.
local writtenRows = {
    { level = 1, name = "Bolt", rank = 1, spell = 1, icon = "bolt", how = "start", talent = false, uses = "",
        why = "Main.", alt = { fire = { how = "start", verdict = "train", why = "Fire's main." } } },
    { level = 6, name = "Bolt", rank = 2, spell = 2, icon = "bolt2", how = "skip", talent = false, uses = "",
        why = "Main.", alt = { fire = { how = "train", verdict = "train", why = "Fire's main." } } },
    { level = 8, name = "Ward", rank = 1, spell = 3, icon = "ward", how = "train", talent = true, uses = "W",
        why = "Shield.", alt = {} },
}
local written = assert(loadstring(M.PlaybookTrainerData(data, { warrior = writtenRows })))()
local bolt1, bolt2, ward = written.warrior[1], written.warrior[2], written.warrior[3]
Check("data file: trainer rows come back whole from the short form",
    #written.warrior == 3 and bolt1.how == "start" and bolt1.alt.fire.how == "start"
    and bolt1.alt.fire.why == "Fire's main." and bolt2.how == "skip" and bolt2.alt.fire.how == "train"
    and bolt1.icon == "bolt" and bolt2.icon == "bolt2" and bolt2.level == 6 and bolt2.rank == 2 and bolt2.spell == 2
    and ward.alt == nil and ward.talent == true and ward.uses == "W" and ward.why == "Shield.")
local mixed = { writtenRows[1], { level = 6, name = "Bolt", rank = 2, spell = 2, icon = "bolt", how = "skip",
    talent = false, uses = "", why = "Other.", alt = {} } }
local mixedOk, mixedError = pcall(M.TrainerSpells, mixed)
Check("data file: two ranks of one spell that differ are a bug, not written",
    not mixedOk and tostring(mixedError):find("Bolt rank 2 differs from its first rank", 1, true) ~= nil)
disk["r/classes/warrior/trainer.txt"] = TRAINER_TEXT:gsub("Charge|train", "Charge|skip")
files, printed = Files()
Check("main: a used spell skipped fails with its path", M.Main({ "check", "r", "classes/warrior/charge.macro" }, files) == 1
    and Has(printed, "classes/warrior/trainer.txt: line 2: Charge is used (Charge/Strike), so it's train"))
disk["r/classes/warrior/trainer.txt"] = TRAINER_TEXT
disk["r/data/trainer/warrior.txt"] = "rank|Charge|1\n"
files, printed = Files()
Check("main: a bad trainer data file fails with its path", M.Main({ "check", "r", "classes/warrior/charge.macro" },
    files) == 1 and Has(printed, "data/trainer/warrior.txt: line 1: a row is rank|"))
disk["r/data/trainer/warrior.txt"] = RANK_TEXT:gsub("Charge|1|4|", "Charge|1|6|")
files, printed = Files()
Check("main: a data problem names the data file", M.Main({ "check", "r", "classes/warrior/charge.macro" }, files) == 1
    and Has(printed, "data/trainer/warrior.txt: line 3: Charge rank 1 is level 6 here and level 4 in data/spells")
    and Has(printed, "classes/warrior/trainer.txt: fix data/trainer/warrior.txt first"))
disk["r/data/trainer/warrior.txt"] = nil
files, printed = Files()
Check("main: a trainer list with no data", M.Main({ "check", "r", "classes/warrior/charge.macro" }, files) == 1
    and Has(printed, "classes/warrior/trainer.txt: no data/trainer/warrior.txt"))
disk["r/classes/warrior/talents.txt"] = GOOD_PLAN
disk["r/data/talents/warrior.txt"] = TREE_TEXT
disk["r/classes/warrior/trainer.txt"] = TRAINER_TEXT .. "spell|Rend|train|Main bleeds.|main\n"
disk["r/data/trainer/warrior.txt"] = RANK_TEXT
files, printed = Files()
Check("main: a build's own trainer row goes on the page and into Playbook's data",
    M.Main({ "docs", "r", "classes/warrior/charge.macro" }, files) == 0
    and disk["r/classes/warrior/README.md"]:find("| Rend | 4 | Skip (Main build: Train) | - | Bleed. Main build: Main bleeds. |",
        1, true)
    and disk["r/addons/Playbook/PlaybookTrainerData.lua"]:find(
        "why = \"Bleed.\", alt = { [\"main\"] = { how = \"train\", why = \"Main bleeds.\" } } }", 1, true))
disk["r/classes/warrior/trainer.txt"] = TRAINER_TEXT .. "spell|Rend|train|Arms bleeds.|arms\n"
files, printed = Files()
Check("main: a trainer row for a build the talent plan doesn't have",
    M.Main({ "check", "r", "classes/warrior/charge.macro" }, files) == 1
    and Has(printed, "classes/warrior/trainer.txt: line 6: Rend: the talent plan has no build arms"))
disk["r/classes/warrior/talents.txt"] = nil
disk["r/data/talents/warrior.txt"] = nil
disk["r/data/trainer/warrior.txt"] = nil
disk["r/classes/warrior/trainer.txt"] = nil

-- The repo's own data/ parses, and every race's classes are real classes.
local root = here .. "/.."
local real = M.LoadData(root, M.ReadFile)
local allKnown = #real.raceOrder == 10 and #real.classOrder == 9
for _, race in ipairs(real.raceOrder) do
    for _, class in ipairs(real.races[race].classList) do
        allKnown = allKnown and real.classes[class] ~= nil
    end
    allKnown = allKnown and #(real.racials[race] or {}) == 4
end
Check("repo data: 10 races, 9 classes, 4 racials each, classes all known", allKnown)
Check("repo data: commands and conditions load", real.commands["/cast"] ~= nil and real.conditionals.combat ~= nil
    and real.units.partyN ~= nil)
-- Each race has two racials to press and two that are always on, and the pages say what each does.
for _, race in ipairs(real.raceOrder) do
    local active, passive, described = 0, 0, true
    for _, racial in ipairs(real.racials[race] or {}) do
        active = active + (racial.kind == "active" and 1 or 0)
        passive = passive + (racial.kind == "passive" and 1 or 0)
        described = described and racial.effect ~= ""
    end
    Check("repo data: " .. race .. " has two active and two passive racials", active == 2 and passive == 2)
    Check("repo data: what each racial of " .. race .. " does", described)
end
Check("repo data: missing file", not pcall(M.LoadData, "no-such-folder", M.ReadFile))

-- How to play: play.txt read, checked, on the class page, in Playbook's data. In its own function:
-- the main chunk is near Lua 5.1's 200-locals limit.
local function PlayChecks()
    local GOOD = table.concat({
        "# comment",
        "role|tank|Tank: dungeons|defensive,battle|main",
        "role|solo|Solo|battle|main",
        "when|tank,solo|pull|Before the pull|Start well.",
        "tip|tank,solo|pull|do|Mark it|any|Put Skull on one.",
        "tip|tank|pull|macro|charge|any|Charge in.",
        "tip|tank|pull|spell|Charge|any|The spell.",
        "tip|tank|pull|spell|War Stomp|tauren|Stun.",
        "tip|tank|pull|avoid|Rend|any|Not now.",
        "tip|tank|pull|spell|Heroic Strike|any|Dump.",
    }, "\n")
    local talentPlan = { builds = { { slug = "main", label = "Main", steps = { { name = "Alpha" } } } },
        talentNames = { ["Mortal Strike"] = true, Alpha = true } }
    local keyed = { ["warrior/charge"] = 4 }
    local function Checked(text, talents)
        local play, problems = M.ParsePlay(text)
        if #problems > 0 then
            return problems, play
        end
        return M.CheckPlay(play, "warrior", keyed, data, plan, talents or talentPlan), play
    end
    local problems, play = Checked(GOOD)
    Check("play: read, a row for two roles in both", #problems == 0 and #play.roles == 2
        and #play.roles[1].whens[1].tips == 6 and #play.roles[2].whens[1].tips == 1
        and play.roles[1].whens[1].tips[4].races[1] == "tauren" and play.roles[1].keyRoles[2] == "battle")
    local function Bad(extra, text)
        return Has(Checked(GOOD .. "\n" .. extra), text)
    end
    Check("play: rows it can't read", Bad("nope|x", "line 11: rows are role|") and Bad("role||X|battle|main", "a slug and a label")
        and Bad("role|tank|T|battle|main", "another role is also") and Bad("when|heal|x|X|G.", "no role \"heal\"")
        and Bad("when||x|X|G.", "names no role") and Bad("when|tank|pull|X|G.", "has \"pull\" already")
        and Bad("tip|tank|boss|do|A|any|B.", "has no \"boss\"") and Has(Checked("# none\n"), "no role rows"))
    local tip = "tip|solo|pull|"
    Check("play: steps it refuses", Bad(tip .. "dance|A|any|B.", "kind is macro") and Bad(tip .. "do|A|any|", "1 to 140 letters")
        and Bad(tip .. "do|A|any|" .. ("w"):rep(141), "1 to 140 letters") and Bad(tip .. "do||any|B.", "title is 1 to 30")
        and Bad(tip .. "do|A|elf|B.", "unknown race") and Bad(tip .. "macro|gone|any|B.", "no warrior macro \"gone\"")
        and Bad(tip .. "spell|rend|any|B.", "is written \"Rend\"") and Bad(tip .. "spell|Frostbolt|any|B.", "isn't a warrior spell")
        and Bad(tip .. "spell|War Stomp|any|B.", "or a racial") and Bad(tip .. "spell|War Stomp|orc,tauren|B.", "or a racial")
        and Bad(tip .. "spell|Mortal Strike|any|B.", "build main doesn't take it"))
    Check("play: roles and situations it refuses", Bad("role|x|X||", "needs key roles and builds")
        and Bad("role|x|X|heal|main", "keys.txt has no role") and Bad("role|x|X|battle|gone", "talents.txt has no build")
        and Bad("role|x|X|battle|main", "role x has no when row") and Bad("when|solo|b|B|G.", "has 0 steps")
        and Bad("when|solo|b||G.", "a when row has") and Bad((tip .. "do|A|any|B.\n"):rep(7), "has 8 steps"))
    -- A player sees only the steps for any race and their own, so those are what the limit counts.
    local stomp, fury = tip .. "spell|War Stomp|tauren|B.\n", tip .. "spell|Blood Fury|orc|B.\n"
    local five = (tip .. "do|A|any|B.\n"):rep(5)
    Check("play: the limit counts what one race sees", #Checked(GOOD .. "\n" .. five .. stomp .. fury) == 0
        and Bad(five .. tip .. "do|A|any|B.\n" .. fury, "has 8 steps for orc")
        and Bad("when|solo|b|B|G.\ntip|solo|b|spell|War Stomp|tauren|B.", "has 0 steps for every race"))
    talentPlan.builds[2] = { slug = "other", label = "Other", steps = {} }
    Check("play: every build has a role", Has(Checked(GOOD), "no role is for the build \"other\""))
    talentPlan.builds[2] = nil
    local twice = 0
    for _, problem in ipairs((Checked(GOOD .. "\ntip|tank,solo|pull|do||any|B."))) do
        twice = twice + (problem:find("title", 1, true) and 1 or 0)
    end
    Check("play: a shared row's problem is said once", twice == 1)
    local charge = { key = "warrior/charge", fields = { button = "Charge Btn", name = "Charge" }, spells = { Charge = {} },
        steps = { { level = 24, spells = { Execute = {} } } } }
    local section = M.PlaySection(play, plan, talentPlan, { charge })
    Check("play: the class page section", section:find("### Tank: dungeons (Main)", 1, true)
        and section:find("| 2 (Defensive) | Charge Btn | Charge in. |", 1, true)
        and section:find("| 2 (Defensive) | Charge | The spell. |", 1, true) -- through the macro that casts it
        and M.PlaySection((M.ParsePlay(GOOD .. "\ntip|tank|pull|spell|Execute|any|Finish.")), plan, talentPlan, { charge })
            :find("| 2 (Defensive) | Execute | Finish. |", 1, true) -- the macro's later version
        and section:find("| Q | War Stomp (tauren) | Stun. |", 1, true) and section:find("|  | Don't: Rend | Not now. |", 1, true)
        and section:find("| 3 | Heroic Strike | Dump. |", 1, true) and section:find("|  | Mark it |", 1, true))
    local bothPlan = M.ParseKeyPlan(KEYS_TEXT:gsub("|macro|grow|", "|macro|charge|"))
    Check("play: the same key in two of the role's stances names neither", M.PlaySection(play, bothPlan, talentPlan,
        { charge }):find("| 2 | Charge Btn | Charge in. |", 1, true))
    local barPlan = M.ParseKeyPlan((KEYS_TEXT:gsub("|stance:%d+", "|none")))
    Check("play: a role with no stance or page isn't named", M.PlaySection(play, barPlan, talentPlan, { charge })
        :find("| 2 | Charge Btn | Charge in. |", 1, true))
    Check("play: the section without a key plan", M.PlaySection(play, nil, nil, { charge }):find("|  | Charge Btn |", 1, true)
        and M.PlaySection(play, nil, nil, { charge }):find("(main)", 1, true))
    local out = assert(loadstring(M.PlaybookSteps(data, { warrior = play })))()
    local role = out.warrior[1]
    Check("play: in Playbook's data", role.slug == "tank" and role.keyRoles[1] == "defensive" and role.builds[1] == "main"
        and role.whens[1].goal == "Start well." and role.whens[1].tips[2].name == "warrior/charge"
        and role.whens[1].tips[4].races[1] == "tauren" and role.whens[1].tips[5].text == "Not now.")
    local twoRoles = { roles = { play.roles[1], play.roles[1] } }
    local shared = M.PlaybookSteps(data, { warrior = twoRoles })
    local _, times = shared:gsub('text = "Charge in%."', "")
    local both = assert(loadstring(shared))().warrior
    Check("play: a step two roles share is written once", times == 1 and both[1].whens[1].tips[2] == both[2].whens[1].tips[2]
        and both[2].whens[1].tips[2].text == "Charge in.")
    -- In a repo folder: a problem names the file; a good one is written.
    local savedKeys, savedTalents = disk["r/classes/warrior/keys.txt"], disk["r/classes/warrior/talents.txt"]
    local savedTrainer = disk["r/classes/warrior/trainer.txt"]
    disk["r/classes/warrior/trainer.txt"] = nil
    disk["r/data/talents/warrior.txt"] = TREE_TEXT
    disk["r/classes/warrior/talents.txt"] = "build|main|Main\nstep|main|Alpha|1|W.\n"
    disk["r/classes/warrior/keys.txt"] = "plan|ten|Ten\nease|ten|2\nbar|ten|2\nrole|battle|Battle|stance:1\n"
        .. "key|ten|battle|2|macro|charge|any|\n"
    local text = "role|solo|Solo|battle|main\nwhen|solo|pull|Pull|Go.\ntip|solo|pull|macro|charge|any|Charge in.\n"
    disk["r/classes/warrior/play.txt"] = text
    local playFiles = Files()
    Check("main: docs adds the play page", M.Main({ "docs", "r", "classes/warrior/charge.macro" }, playFiles) == 0
        and disk["r/classes/warrior/README.md"]:find("## How to play", 1, true)
        and disk["r/addons/Playbook/PlaybookSteps.lua"]:find("text = \"Charge in.\"", 1, true))
    disk["r/classes/warrior/play.txt"] = text .. "tip|solo|pull|spell|Nope|any|B.\n"
    local badFiles, badPrinted = Files()
    Check("main: a bad play file fails with its path", M.Main({ "check", "r", "classes/warrior/charge.macro" }, badFiles) == 1
        and Has(badPrinted, "classes/warrior/play.txt: line 4: \"Nope\" isn't a warrior spell"))
    disk["r/classes/warrior/play.txt"] = nil
    disk["r/classes/warrior/keys.txt"], disk["r/classes/warrior/talents.txt"] = savedKeys, savedTalents
    disk["r/classes/warrior/trainer.txt"] = savedTrainer
end
PlayChecks()

if failures > 0 then
    print(failures .. " failed")
    os.exit(1)
end
print("all passed")
