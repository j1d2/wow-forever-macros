--- Tests for tools/forever_audit.lua. Plain lua5.1, no runner: each Check prints ok or FAIL, and
-- the file exits 1 when any failed. Uses a small made-up data file and repo, never the network.

local here = (arg and arg[0] or "tools/forever_audit_test.lua"):match("^(.*)/[^/]*$") or "."
local A = dofile(here .. "/forever_audit.lua")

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

--- Whether any line in a list contains a piece of text.
-- @param lines list of strings
-- @param text plain text to look for
-- @return true when one contains it
local function Has(lines, text)
    for _, line in ipairs(lines) do
        if line:find(text, 1, true) then
            return true
        end
    end
    return false
end

--- The error a call raises, or nil.
local function ErrorOf(fn, ...)
    local ok, err = pcall(fn, ...)
    return not ok and tostring(err) or nil
end

-- The JSON reader.
local value, after = A.DecodeJSON(' { "a" : [1, -2.5, 3e2, 4E-1, true, false, null], "b": {}, "c": [] } tail')
Check("json: object, array, numbers, words", value.a[1] == 1 and value.a[2] == -2.5 and value.a[3] == 300
    and value.a[4] == 0.4 and value.a[5] == true and value.a[6] == false and value.a[7] == A.NULL
    and #value.a == 7 and next(value.b) == nil and #value.c == 0 and after == 69)
Check("json: null prints as null", tostring(A.NULL) == "null")
local escaped = A.DecodeJSON('"q\\" b\\\\ s\\/ \\b\\f\\n\\r\\t e\\u00e9 x\\u20ac g\\ud83d\\ude00 \\ud800z"')
Check("json: string escapes and UTF-8", escaped == 'q" b\\ s/ \b\f\n\r\t e\195\169 x\226\130\172 g\240\159\152\128 '
    .. "\237\160\128z")
Check("json: a value after a position", A.DecodeJSON("xx[7]", 3)[1] == 7)
Check("json: unclosed string", ErrorOf(A.DecodeJSON, '"abc') == "JSON: unclosed string at character 1")
Check("json: bad escape", (ErrorOf(A.DecodeJSON, '"a\\q"') or ""):find("bad escape", 1, true) ~= nil)
Check("json: bad \\u escape", (ErrorOf(A.DecodeJSON, '"\\uzzzz"') or ""):find("bad \\u", 1, true) ~= nil)
Check("json: missing comma in an array", (ErrorOf(A.DecodeJSON, "[1 2]") or ""):find("',' or ']'", 1, true) ~= nil)
Check("json: missing comma in an object",
    (ErrorOf(A.DecodeJSON, '{"a":1 "b":2}') or ""):find("',' or '}'", 1, true) ~= nil)
Check("json: a key that isn't a string", (ErrorOf(A.DecodeJSON, "{a:1}") or ""):find("a key", 1, true) ~= nil)
Check("json: missing colon", (ErrorOf(A.DecodeJSON, '{"a" 1}') or ""):find("':'", 1, true) ~= nil)
Check("json: no value", (ErrorOf(A.DecodeJSON, "[?]") or ""):find("a value", 1, true) ~= nil)

-- A made-up Wowhead data file: warriors (class 1) have one tree, Arms (161); a mage tree is there
-- too and must be ignored.
local DATA = {
    trees = { ["161"] = { description = "WarriorArms" }, ["41"] = { description = "MageFire" },
        ["7"] = { description = 7 } },
    talents = {
        ["161"] = {
            a = { id = 10, row = 0, col = 0, icon = "i_alpha", name = "Alpha", ranks = { 100, 100 }, requires = {} },
            b = { id = 11, row = 1, col = 0, icon = "i_beta", name = "Beta", ranks = { 101 },
                requires = { { id = 10, qty = 2 } } },
            c = { id = 12, row = 1, col = 1, icon = "i_gamma", name = "Gamma", ranks = { 102 }, requires = { 10 } },
            d = { id = 13, row = 2, col = 0, icon = "i_delta", name = "Delta", ranks = { 103 }, requires = {} },
            e = { id = 14, row = 2, col = 1, icon = "i_eps", name = "Epsilon", ranks = { 104 },
                requires = { { id = 99 } } },
        },
        ["41"] = { z = { id = 50, row = 0, col = 0, icon = "i_fire", name = "Fire Talent", ranks = { 500 } } },
    },
    abilities = {
        ["1"] = { { id = 200, level = 1 }, { id = 201, level = 4 }, { id = 202, level = 10 }, { id = 203, level = 20 },
            { id = 204, level = 30 }, { id = 205, level = 40 }, { id = 206, level = 40 }, { id = 207, level = 50 },
            { id = 208, level = 12 } },
        ["8"] = { { id = 201, level = 4 }, { id = 300, level = 1 } },
    },
}

--- Write a Lua table as JSON (enough for the fixture: tables, strings, numbers).
local function ToJSON(v)
    if type(v) == "table" then
        if #v > 0 or next(v) == nil then
            local parts = {}
            for _, item in ipairs(v) do
                parts[#parts + 1] = ToJSON(item)
            end
            return "[" .. table.concat(parts, ",") .. "]"
        end
        local keys = {}
        for k in pairs(v) do
            keys[#keys + 1] = k
        end
        table.sort(keys)
        local parts = {}
        for _, k in ipairs(keys) do
            parts[#parts + 1] = string.format("%q:%s", k, ToJSON(v[k]))
        end
        return "{" .. table.concat(parts, ",") .. "}"
    elseif type(v) == "string" then
        return string.format("%q", v)
    end
    return tostring(v)
end

local DATA_TEXT = "var x = 1;\n" .. A.MARKER .. ToJSON(DATA) .. ");\nWH.more();\n"
local data = A.TalentData(DATA_TEXT)
Check("talent data: read after the marker", data.talents["161"].b.requires[1].qty == 2)
Check("talent data: a page without it fails",
    (ErrorOf(A.TalentData, "<html>bot check</html>") or ""):find("no talent data", 1, true) ~= nil)
local ids = A.AbilityIds(data)
Check("ability ids: every class, each once, the general spells too, sorted",
    #ids == 11 and ids[1] == "200" and ids[#ids] == "5019" and ids[2] == "201" and ids[11] == "5019")

Check("tooltip name: read", A.TooltipName('{"name":"Strike","tooltip":"<b>x</b>"}') == "Strike")
Check("tooltip name: none for no file, bad JSON or no name", A.TooltipName(nil) == nil
    and A.TooltipName("{bad") == nil and A.TooltipName('{"id":1}') == nil)

-- A made-up repo with one problem of each kind.
local NAMES = { ["200"] = "Strike", ["201"] = "Charge", ["202"] = "Charge", ["203"] = "Shout", ["204"] = "Fire Resistance",
    ["205"] = "Fire Resistance", ["206"] = "Stomp", ["207"] = "Roar", ["5019"] = "Shoot", ["300"] = "Fireball" }
local REPO = {
    ["r/data/classes.txt"] = "# class|name|trees\nwarrior|Warrior|Arms\nmage|Mage|Fire\n",
    ["r/data/racials.txt"] = "# race|name|kind\norc|Blood Fury|active|yes|x\n\n",
    ["r/data/talents/warrior.txt"] = table.concat({
        "# talent|tree|row|column|ranks|spell ID|icon|name|needs",
        "talent|arms|0|0|2|100|i_alpha|Alpha|",
        "talent|arms|1|0|1|101|i_beta|Beta|Alpha:3",
        "talent|arms|1|1|1|102|i_wrong|Gamma|Alpha",
        "talent|fire|2|1|1|104|i_eps|Epsilon|?99",
        "talent|arms|0|1|1|900|i_old|Old Talent|",
    }, "\n") .. "\n",
    ["r/data/trainer/warrior.txt"] = table.concat({
        "# Left out: spell 206 (a pet spell), and Roar for now.",
        "rank|Strike|1|1|200|s",
        "rank|Charge|1|4|201|c",
        "rank|Charge|2|12|202|c",
        "rank|Bolt|1|20|203|b",
        "rank|Ghost|1|30|999|g",
        "rank|Mystery|1|12|208|m",
    }, "\n") .. "\n",
    ["r/data/spells/warrior.txt"] = table.concat({
        "# name|level|how|checked",
        "Strike|2|trainer|no",
        "Charge|4|trainer|no",
        "Alpha|10|trainer|no",
        "Delta|?|talent|no",
        "Zeta|?|talent|no",
        "Bite|20|pet: Wolf|no",
    }, "\n") .. "\n",
    ["r/addons/Playbook/PlaybookData.lua"] = [[
local _, ns = ...
ns.Data = {
    keyPlans = { warrior = { plans = { { slug = "ten", keys = {
        { key = "1", kind = "spell", name = "Shoot" },
        { key = "2", kind = "spell", name = "Charge" },
        { key = "3", kind = "spell", name = "Blood Fury" },
        { key = "4", kind = "spell", name = "Bite" },
        { key = "5", kind = "spell", name = "Delta" },
        { key = "Q", kind = "spell", name = "Heroic Leap" },
        { key = "E", kind = "macro", name = "warrior/x" },
    } } } } },
    macros = {
        { key = "warrior/x", class = "warrior", spells = { { "Strike", 1, "trainer" } },
            steps = { { level = 20, spells = { { "Whirlwind", 36, "trainer" } } } } },
        { key = "mage/y", class = "mage", spells = { { "Whirlwind", 36, "trainer" } } },
    },
}
return ns.Data
]],
}
local files = {
    read = function(path) return REPO[path] end,
    tooltip = function(id) return NAMES[id] end,
}
local problems, notes = A.Audit("r", DATA_TEXT, files)
Check("talents: a talent Forever doesn't have", Has(problems, "warrior: talent Old Talent is not in Forever's warrior trees"))
Check("talents: a field that differs",
    Has(problems, "talent Gamma: row col ranks spell icon are 1 1 1 102 i_wrong here, 1 1 1 102 i_gamma in Forever"))
Check("talents: what a talent needs, with and without ranks",
    Has(problems, 'talent Beta needs "Alpha:3" here, "Alpha:2" in Forever')
    and not Has(problems, "talent Gamma needs") and not Has(problems, "talent Epsilon needs"))
Check("talents: one tree slug for two Forever trees is fine when both are one tree",
    not Has(problems, "holds talents of two Forever trees"))
Check("talents: a Forever talent missing here", Has(problems, "talent Delta is in Forever's trees but not in data/talents"))
Check("talents: the mage tree isn't the warrior's", not Has(problems, "Fire Talent"))
Check("trainer: a spell not in the class list", Has(problems, "trainer Ghost rank 1: spell 999 is not in Forever's"))
Check("trainer: a level that differs", Has(problems, "trainer Charge rank 2: level 12 here, 10 in Forever"))
Check("trainer: a name that differs", Has(problems, 'trainer Bolt rank 1: spell 203 is named "Shout" in Forever'))
Check("trainer: no tooltip is a note", Has(notes, "trainer Mystery rank 1: no tooltip for spell 208"))
Check("trainer: left out, named by ID", Has(notes, "trainer leaves out Stomp (206 at 40); its header names the IDs"))
Check("trainer: left out, named by name", Has(notes, "trainer leaves out Roar (207 at 50); its header names it"))
Check("trainer: left out, not named", Has(problems,
    "trainer leaves out Fire Resistance (204 at 30, 205 at 40), and its header names neither it nor these IDs"))
Check("spells: a trainer level that differs from rank 1", Has(problems, "spells Strike: level 2, trainer rank 1 at 1"))
Check("spells: a Forever talent not marked talent", Has(problems, 'spells Alpha is a Forever talent; mark it "talent"'))
Check("spells: marked talent but not one", Has(notes, "spells Zeta is marked talent, but it isn't a Forever warrior talent"))
Check("keys: a name Forever doesn't have",
    Has(problems, 'keys.txt plan ten key Q names "Heroic Leap", which isn\'t a Forever warrior talent'))
Check("keys: a talent, a spell, a racial, a pet spell and a general spell resolve",
    not Has(problems, '"Shoot"') and not Has(problems, '"Charge"') and not Has(problems, '"Blood Fury"')
    and not Has(problems, '"Bite"') and not Has(problems, '"Delta"'))
Check("macros: a later version's spells are checked", Has(problems, 'macro warrior/x names "Whirlwind"'))
Check("macros: another class's macro is checked against that class", Has(problems, 'mage: macro mage/y names "Whirlwind"'))
Check("mage: no data files are notes", Has(notes, "mage: no data/talents/mage.txt")
    and Has(notes, "mage: no data/trainer/mage.txt"))

-- Edge cases: a class with no Wowhead ID, a tree slug over two trees, an unloadable data file.
REPO["r/data/classes.txt"] = "monk|Monk|Mist\nwarrior|Warrior|Arms\n"
REPO["r/data/talents/warrior.txt"] = "talent|arms|0|0|2|100|i_alpha|Alpha|\n"
DATA.talents["162"] = { f = { id = 20, row = 0, col = 0, icon = "i_f", name = "Foxtrot", ranks = { 200 }, requires = {} } }
DATA.trees["162"] = { description = "WarriorFury" }
REPO["r/data/talents/warrior.txt"] = REPO["r/data/talents/warrior.txt"] .. "talent|arms|0|0|1|200|i_f|Foxtrot|\n"
REPO["r/addons/Playbook/PlaybookData.lua"] = "error('broken')"
DATA_TEXT = A.MARKER .. ToJSON(DATA) .. ")"
problems, notes = A.Audit("r", DATA_TEXT, files)
Check("a class with no Wowhead ID", Has(problems, "monk: no Wowhead class ID for this class"))
Check("one tree slug over two Forever trees", Has(problems, "talent Foxtrot: tree arms holds talents of two Forever trees"))
Check("a data file that doesn't load", Has(notes, "PlaybookData.lua didn't load: keys and macros not checked"))
REPO["r/addons/Playbook/PlaybookData.lua"] = nil
problems, notes = A.Audit("r", DATA_TEXT, files)
Check("no data file", Has(notes, "PlaybookData.lua didn't load"))

-- The command line.
local printed = {}
local io_ = {
    read = function(path)
        if path == "data.js" then
            return DATA_TEXT
        elseif path == "bot.js" then
            return "<html>"
        end
        local id = path:match("^tips/(%d+)%.json$")
        if id then
            return NAMES[id] and ToJSON({ name = NAMES[id] }) or nil
        end
        return REPO[path]
    end,
    print = function(line) printed[#printed + 1] = line end,
}
Check("main: ids", A.Main({ "ids", "data.js" }, io_) == 0 and printed[1] == "200" and printed[#printed] == "5019")
printed = {}
Check("main: ids of a page without data", A.Main({ "ids", "bot.js" }, io_) == 2
    and Has(printed, "bot.js: no talent data"))
printed = {}
Check("main: audit with problems exits 1", A.Main({ "audit", "r", "data.js", "tips" }, io_) == 1
    and printed[1]:match("^PROBLEM ") and Has(printed, "NOTE ") and printed[#printed]:match("problem%(s%)"))
REPO["r/data/classes.txt"] = "mage|Mage|Fire\n"
printed = {}
Check("main: audit with no problems exits 0", A.Main({ "audit", "r", "data.js", "tips" }, io_) == 0
    and printed[#printed] == "0 problem(s), 3 note(s).")
printed = {}
Check("main: unreadable data", A.Main({ "audit", "r", "missing.js", "tips" }, io_) == 2
    and printed[1] == "missing.js: can't read it")
printed = {}
Check("main: data without talent data", A.Main({ "audit", "r", "bot.js", "tips" }, io_) == 2
    and Has(printed, "bot.js: no talent data"))
printed = {}
Check("main: usage", A.Main({ "what" }, io_) == 2 and Has(printed, "usage:"))

-- Reading files: this test file, and one that isn't there.
Check("read file: its text", (A.ReadFile(here .. "/forever_audit_test.lua") or ""):find("Tests for tools", 1, true) ~= nil)
Check("read file: nil when missing", A.ReadFile(here .. "/no-such-file.txt") == nil)

if failures > 0 then
    print(failures .. " failed")
    os.exit(1)
end
print("all passed")
