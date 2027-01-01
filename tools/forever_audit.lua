--- A by-hand audit of the repo's per-class data against Wowhead's Forever data. Plain Lua 5.1,
-- no packages (it has its own small JSON reader).
--
-- After a Forever patch the talent trees, trainer spells or spell names can change. This reads
-- Wowhead's Forever talent data file (nether.wowhead.com/forever/data/talents-classic: the live
-- talent trees and each class's spell list by level) and the spell tooltips (for names), and
-- checks for each class in data/classes.txt:
--
--   (a) data/talents/<class>.txt: every talent's tree, row, column, ranks, spell ID, icon and
--       the talent it needs, with none missing and none extra;
--   (b) data/trainer/<class>.txt: every rank's spell is in the class's spell list, at that level,
--       with the tooltip's name;
--   (c) a spell in that list but not in the trainer data is named, by spell ID or name, in the
--       trainer file's header (the reason it's left out);
--   (d) data/spells/<class>.txt: a trainer spell's level is its trainer rank 1 level;
--   (e) a live talent listed in data/spells is marked "talent";
--   (f) every spell on a key (keys.txt) or in a macro resolves in Forever's data: a talent, a
--       name from the class's spell list, a racial (data/racials.txt) or a pet spell.
--
-- Keys and macros are read from addons/Playbook/PlaybookData.lua, which the gate keeps in step
-- with classes/. It never writes to the repo.
--
--   lua5.1 tools/forever_audit.lua ids <talent data file>
--       print every spell ID in the class spell lists, one per line (the tooltips to fetch)
--   lua5.1 tools/forever_audit.lua audit <root> <talent data file> <tooltip folder>
--       print PROBLEM lines, then NOTE lines; exit 1 when there is any PROBLEM
--
-- scripts/forever_audit.sh fetches the files and runs it. Loaded with dofile, it returns the
-- module and runs nothing, so the tests can call each part.

local A = {}

--- Wowhead's class IDs for the class slugs in data/classes.txt.
A.CLASS_IDS = { warrior = "1", paladin = "2", hunter = "3", rogue = "4", priest = "5", shaman = "7",
    mage = "8", warlock = "9", druid = "11" }

--- Spells every class has that aren't in a class spell list, by spell ID: a key or macro may name
-- them, and their tooltip must still give that name.
A.GENERAL_SPELLS = { ["5019"] = "Shoot" }

--- Where the talent data starts in Wowhead's data file.
A.MARKER = 'WH.setPageData("wow.talentCalcClassic.classicplus.data",'

--- JSON null, kept apart from a missing value so arrays keep their length.
A.NULL = setmetatable({}, { __tostring = function() return "null" end })

local ESCAPES = { ['"'] = '"', ["\\"] = "\\", ["/"] = "/", b = "\b", f = "\f", n = "\n", r = "\r", t = "\t" }

--- One code point as UTF-8.
-- @param code a code point
-- @return the UTF-8 bytes
local function Utf8(code)
    if code < 0x80 then
        return string.char(code)
    elseif code < 0x800 then
        return string.char(0xC0 + math.floor(code / 0x40), 0x80 + code % 0x40)
    elseif code < 0x10000 then
        return string.char(0xE0 + math.floor(code / 0x1000), 0x80 + math.floor(code / 0x40) % 0x40,
            0x80 + code % 0x40)
    end
    return string.char(0xF0 + math.floor(code / 0x40000), 0x80 + math.floor(code / 0x1000) % 0x40,
        0x80 + math.floor(code / 0x40) % 0x40, 0x80 + code % 0x40)
end

local DecodeValue

--- Skip whitespace.
-- @param text the JSON text
-- @param pos where to start
-- @return the position of the next other character
local function Skip(text, pos)
    return (text:find("[^ \t\r\n]", pos)) or #text + 1
end

--- Fail with the position in the text.
-- @param pos where
-- @param what what was wanted there
-- @raise always
local function Fail(pos, what)
    error(string.format("JSON: %s at character %d", what, pos), 0)
end

--- A JSON string starting at its opening quote.
-- @return the string and the position after its closing quote
local function DecodeString(text, pos)
    local parts, at = {}, pos + 1
    while true do
        local stop = text:find('["\\]', at)
        if not stop then
            Fail(pos, "unclosed string")
        end
        parts[#parts + 1] = text:sub(at, stop - 1)
        if text:sub(stop, stop) == '"' then
            return table.concat(parts), stop + 1
        end
        local kind = text:sub(stop + 1, stop + 1)
        if kind == "u" then
            local code = tonumber(text:sub(stop + 2, stop + 5), 16)
            if not code then
                Fail(stop, "bad \\u escape")
            end
            at = stop + 6
            -- A surrogate pair is one code point above U+FFFF.
            if code >= 0xD800 and code < 0xDC00 and text:sub(at, at + 1) == "\\u" then
                local low = tonumber(text:sub(at + 2, at + 5), 16)
                if low and low >= 0xDC00 and low < 0xE000 then
                    code = 0x10000 + (code - 0xD800) * 0x400 + (low - 0xDC00)
                    at = at + 6
                end
            end
            parts[#parts + 1] = Utf8(code)
        elseif ESCAPES[kind] then
            parts[#parts + 1] = ESCAPES[kind]
            at = stop + 2
        else
            Fail(stop, "bad escape")
        end
    end
end

--- A JSON array starting at its "[".
-- @return the list and the position after its "]"
local function DecodeArray(text, pos)
    local list = {}
    pos = Skip(text, pos + 1)
    if text:sub(pos, pos) == "]" then
        return list, pos + 1
    end
    while true do
        list[#list + 1], pos = DecodeValue(text, pos)
        pos = Skip(text, pos)
        local ch = text:sub(pos, pos)
        if ch == "]" then
            return list, pos + 1
        elseif ch ~= "," then
            Fail(pos, "',' or ']'")
        end
        pos = Skip(text, pos + 1)
    end
end

--- A JSON object starting at its "{".
-- @return the table and the position after its "}"
local function DecodeObject(text, pos)
    local object = {}
    pos = Skip(text, pos + 1)
    if text:sub(pos, pos) == "}" then
        return object, pos + 1
    end
    while true do
        if text:sub(pos, pos) ~= '"' then
            Fail(pos, "a key")
        end
        local key
        key, pos = DecodeString(text, pos)
        pos = Skip(text, pos)
        if text:sub(pos, pos) ~= ":" then
            Fail(pos, "':'")
        end
        object[key], pos = DecodeValue(text, Skip(text, pos + 1))
        pos = Skip(text, pos)
        local ch = text:sub(pos, pos)
        if ch == "}" then
            return object, pos + 1
        elseif ch ~= "," then
            Fail(pos, "',' or '}'")
        end
        pos = Skip(text, pos + 1)
    end
end

local WORDS = { ["true"] = true, ["false"] = false, null = A.NULL }

--- One JSON value.
-- @return the value and the position after it
DecodeValue = function(text, pos)
    pos = Skip(text, pos)
    local ch = text:sub(pos, pos)
    if ch == "{" then
        return DecodeObject(text, pos)
    elseif ch == "[" then
        return DecodeArray(text, pos)
    elseif ch == '"' then
        return DecodeString(text, pos)
    end
    local number = text:match("^-?%d+%.?%d*", pos)
    if number then
        number = number .. (text:match("^[eE][-+]?%d+", pos + #number) or "")
        return tonumber(number), pos + #number
    end
    for word, value in pairs(WORDS) do
        if text:sub(pos, pos + #word - 1) == word then
            return value, pos + #word
        end
    end
    Fail(pos, "a value")
end

--- Read one JSON value; text after it is allowed (Wowhead's file goes on after its data).
-- @param text the text
-- @param pos where the value starts (default 1)
-- @return the value and the position after it
-- @raise on bad JSON, with the character position
function A.DecodeJSON(text, pos)
    return DecodeValue(text, pos or 1)
end

--- The talent data from Wowhead's Forever data file.
-- @param text the file's text
-- @return the data table (talents, trees, abilities, ...)
-- @raise when the file doesn't hold it
function A.TalentData(text)
    local at = text:find(A.MARKER, 1, true)
    if not at then
        error("no talent data in the file (Wowhead changed it, or this is a bot-check page)", 0)
    end
    return (A.DecodeJSON(text, at + #A.MARKER))
end

--- A spell's name from its saved Wowhead tooltip.
-- @param text the tooltip file's JSON, or nil
-- @return the name, or nil
function A.TooltipName(text)
    if not text then
        return nil
    end
    local ok, value = pcall(A.DecodeJSON, text)
    return ok and type(value) == "table" and type(value.name) == "string" and value.name or nil
end

--- Every spell ID in the class spell lists, and the general spells, sorted.
-- @param data from A.TalentData
-- @return list of ID strings
function A.AbilityIds(data)
    local seen, list = {}, {}
    for id in pairs(A.GENERAL_SPELLS) do
        seen[id] = true
        list[#list + 1] = id
    end
    for _, abilities in pairs(data.abilities or {}) do
        for _, ability in ipairs(abilities) do
            local id = tostring(ability.id)
            if not seen[id] then
                seen[id] = true
                list[#list + 1] = id
            end
        end
    end
    table.sort(list, function(a, b) return tonumber(a) < tonumber(b) end)
    return list
end

--- A data file's rows of one kind, as field lists without the kind.
-- @param text the file, or nil
-- @param kind the first field ("talent", "rank"), or nil for every row
-- @return list of field lists
local function Rows(text, kind)
    local rows = {}
    for line in (text or ""):gmatch("[^\n]+") do
        line = line:gsub("\r$", "")
        if not line:match("^%s*#") and line:match("%S") then
            local fields = {}
            for field in (line .. "|"):gmatch("([^|]*)|") do
                fields[#fields + 1] = field
            end
            if not kind then
                rows[#rows + 1] = fields
            elseif fields[1] == kind then
                table.remove(fields, 1)
                rows[#rows + 1] = fields
            end
        end
    end
    return rows
end

--- A file's comment lines, joined.
local function Header(text)
    local lines = {}
    for line in (text or ""):gmatch("[^\n]+") do
        if line:match("^%s*#") then
            lines[#lines + 1] = line
        end
    end
    return table.concat(lines, "\n")
end

--- The class's live talents by name, from the trees whose description starts with its name.
-- @return name -> { tree id, talent }, and talent id -> name
local function LiveTalents(data, class)
    local prefix = class:sub(1, 1):upper() .. class:sub(2)
    local byName, byId = {}, {}
    for treeId, tree in pairs(data.trees or {}) do
        if type(tree.description) == "string" and tree.description:sub(1, #prefix) == prefix then
            for _, talent in pairs((data.talents or {})[tostring(treeId)] or {}) do
                byName[talent.name] = { tree = tostring(treeId), talent = talent }
                byId[talent.id] = talent.name
            end
        end
    end
    return byName, byId
end

--- What a live talent needs, as data/talents writes it ("Name:ranks"), or "".
local function Needs(talent, byId)
    local need = type(talent.requires) == "table" and talent.requires[1]
    if not need then
        return ""
    end
    local id = type(need) == "table" and need.id or need
    local name = byId[id] or ("?" .. tostring(id))
    if type(need) == "table" and need.qty then
        return name .. ":" .. tostring(need.qty)
    end
    return name
end

--- Whether a header names a spell ID as a whole number.
local function NamesId(header, id)
    return header:find("%f[%d]" .. id .. "%f[%D]") ~= nil
end

--- Check one class.
-- @param root the repo folder
-- @param class a class slug
-- @param data from A.TalentData
-- @param files { read = function(path) -> text or nil }, tooltip = function(id) -> name or nil }
-- @param play ns.Data from Playbook's data file, or nil
-- @param racials name -> true, from data/racials.txt
-- @return problems, notes (lists of strings)
function A.AuditClass(root, class, data, files, play, racials)
    local problems, notes = {}, {}
    local function Problem(...)
        problems[#problems + 1] = class .. ": " .. string.format(...)
    end
    local function Note(...)
        notes[#notes + 1] = class .. ": " .. string.format(...)
    end
    local classId = A.CLASS_IDS[class]
    if not classId then
        Problem("no Wowhead class ID for this class")
        return problems, notes
    end
    local live, byId = LiveTalents(data, class)

    -- (a) The talent trees.
    local talentText = files.read(root .. "/data/talents/" .. class .. ".txt")
    if not talentText then
        Note("no data/talents/%s.txt", class)
    end
    local seen, treeOf = {}, {}
    for _, f in ipairs(Rows(talentText, "talent")) do
        local tree, row, col, ranks, spell, icon, name, needs = f[1], f[2], f[3], f[4], f[5], f[6], f[7], f[8] or ""
        seen[name] = true
        local entry = live[name]
        if not entry then
            Problem("talent %s is not in Forever's %s trees", name, class)
        else
            local t = entry.talent
            treeOf[tree] = treeOf[tree] or entry.tree
            if treeOf[tree] ~= entry.tree then
                Problem("talent %s: tree %s holds talents of two Forever trees", name, tree)
            end
            local ours = table.concat({ row, col, ranks, spell, icon }, " ")
            local theirs = table.concat({ tostring(t.row), tostring(t.col), tostring(#(t.ranks or {})),
                tostring((t.ranks or {})[1]), tostring(t.icon) }, " ")
            if ours ~= theirs then
                Problem("talent %s: row col ranks spell icon are %s here, %s in Forever", name, ours, theirs)
            end
            local want = Needs(t, byId)
            if needs ~= want then
                Problem("talent %s needs \"%s\" here, \"%s\" in Forever", name, needs, want)
            end
        end
    end
    if talentText then
        local missing = {}
        for name in pairs(live) do
            if not seen[name] then
                missing[#missing + 1] = name
            end
        end
        table.sort(missing)
        for _, name in ipairs(missing) do
            Problem("talent %s is in Forever's trees but not in data/talents", name)
        end
    end

    -- (b) The trainer ranks against the class spell list.
    local abilities, abilityNames = {}, {}
    for _, ability in ipairs((data.abilities or {})[classId] or {}) do
        abilities[tostring(ability.id)] = ability
        local name = files.tooltip(tostring(ability.id))
        if name then
            abilityNames[name] = true
        end
    end
    local trainerPath = root .. "/data/trainer/" .. class .. ".txt"
    local trainerText = files.read(trainerPath)
    if not trainerText then
        Note("no data/trainer/%s.txt", class)
    end
    local used, firstRank = {}, {}
    for _, f in ipairs(Rows(trainerText, "rank")) do
        local name, rank, level, spell = f[1], f[2], f[3], f[4]
        if rank == "1" then
            firstRank[name] = level
        end
        local ability = abilities[spell]
        if not ability then
            Problem("trainer %s rank %s: spell %s is not in Forever's %s spell list", name, rank, spell, class)
        else
            used[spell] = true
            if tostring(ability.level) ~= level then
                Problem("trainer %s rank %s: level %s here, %s in Forever", name, rank, level, tostring(ability.level))
            end
            local tipName = files.tooltip(spell)
            if not tipName then
                Note("trainer %s rank %s: no tooltip for spell %s", name, rank, spell)
            elseif tipName ~= name then
                Problem("trainer %s rank %s: spell %s is named \"%s\" in Forever", name, rank, spell, tipName)
            end
        end
    end

    -- (c) Spells left out of the trainer data must be named in its header.
    if trainerText then
        local header = Header(trainerText)
        local left = {}
        for id in pairs(abilities) do
            if not used[id] then
                left[#left + 1] = id
            end
        end
        table.sort(left, function(a, b) return tonumber(a) < tonumber(b) end)
        -- One line per name: a spell left out at five levels is one reason.
        local order, byName = {}, {}
        for _, id in ipairs(left) do
            local name = files.tooltip(id) or ("spell " .. id)
            if not byName[name] then
                byName[name] = { named = {}, unnamed = {} }
                order[#order + 1] = name
            end
            local list = NamesId(header, id) and byName[name].named or byName[name].unnamed
            list[#list + 1] = id .. " at " .. tostring(abilities[id].level)
        end
        for _, name in ipairs(order) do
            local entry = byName[name]
            if #entry.unnamed == 0 then
                Note("trainer leaves out %s (%s); its header names the IDs", name, table.concat(entry.named, ", "))
            elseif header:find(name, 1, true) then
                Note("trainer leaves out %s (%s); its header names it", name,
                    table.concat(entry.unnamed, ", "))
            else
                Problem("trainer leaves out %s (%s), and its header names neither it nor these IDs", name,
                    table.concat(entry.unnamed, ", "))
            end
        end
    end

    -- (d) and (e) The spell list.
    local known = {}
    for id, name in pairs(A.GENERAL_SPELLS) do
        if files.tooltip(id) == name then
            known[name] = true
        end
    end
    for name in pairs(live) do
        known[name] = true
    end
    for name in pairs(abilityNames) do
        known[name] = true
    end
    for _, f in ipairs(Rows(files.read(root .. "/data/spells/" .. class .. ".txt"))) do
        local name, level, how = f[1], f[2], f[3] or ""
        if how == "trainer" and firstRank[name] and firstRank[name] ~= level then
            Problem("spells %s: level %s, trainer rank 1 at %s", name, level, firstRank[name])
        end
        if live[name] and how ~= "talent" and not abilityNames[name] then
            Problem("spells %s is a Forever talent; mark it \"talent\" (it says \"%s\")", name, how)
        end
        if how == "talent" and not live[name] then
            Note("spells %s is marked talent, but it isn't a Forever %s talent", name, class)
        end
        if how:match("^pet") then
            known[name] = true
        end
    end

    -- (f) Names on keys and in macros.
    local function Resolve(name, where)
        if not (known[name] or racials[name]) then
            Problem("%s names \"%s\", which isn't a Forever %s talent, spell, racial or pet spell", where, name, class)
        end
    end
    local block = play and play.keyPlans and play.keyPlans[class]
    for _, plan in ipairs(block and block.plans or {}) do
        for _, key in ipairs(plan.keys or {}) do
            if key.kind == "spell" then
                Resolve(key.name, string.format("keys.txt plan %s key %s", plan.slug, key.key))
            end
        end
    end
    for _, macro in ipairs(play and play.macros or {}) do
        if macro.class == class then
            local versions = { macro }
            for _, step in ipairs(macro.steps or {}) do
                versions[#versions + 1] = step
            end
            for _, version in ipairs(versions) do
                for _, spell in ipairs(version.spells or {}) do
                    Resolve(spell[1], "macro " .. tostring(macro.key))
                end
            end
        end
    end
    return problems, notes
end

--- The audit for every class in data/classes.txt.
-- @param root the repo folder
-- @param dataText Wowhead's talent data file
-- @param files { read = function(path) -> text or nil, tooltip = function(id) -> name or nil }
-- @return problems, notes (lists of strings)
-- @raise when the data file holds no talent data
function A.Audit(root, dataText, files)
    local data = A.TalentData(dataText)
    local racials = {}
    for _, f in ipairs(Rows(files.read(root .. "/data/racials.txt"))) do
        if f[2] then
            racials[f[2]] = true
        end
    end
    local play
    local playText = files.read(root .. "/addons/Playbook/PlaybookData.lua")
    local chunk = playText and loadstring(playText)
    if chunk then
        local ns = {}
        local ok = pcall(chunk, "Playbook", ns)
        play = ok and ns.Data or nil
    end
    local problems, notes = {}, {}
    if not play then
        notes[#notes + 1] = "addons/Playbook/PlaybookData.lua didn't load: keys and macros not checked"
    end
    for _, f in ipairs(Rows(files.read(root .. "/data/classes.txt"))) do
        local classProblems, classNotes = A.AuditClass(root, f[1], data, files, play, racials)
        for _, line in ipairs(classProblems) do
            problems[#problems + 1] = line
        end
        for _, line in ipairs(classNotes) do
            notes[#notes + 1] = line
        end
    end
    return problems, notes
end

--- Read a whole file.
-- @param path the file
-- @return its text, or nil when it can't be opened
function A.ReadFile(path)
    local file = io.open(path, "rb")
    if not file then
        return nil
    end
    local text = file:read("*a")
    file:close()
    return text
end

--- The command line.
-- @param args { command, ... } as in the file's header
-- @param io_ { read = function(path), print = function(line) }
-- @return the exit code: 0, 1 for problems, 2 for bad use or unreadable input
function A.Main(args, io_)
    local command = args[1]
    if command == "ids" and args[2] then
        local text = io_.read(args[2])
        local ok, data = pcall(A.TalentData, text or "")
        if not ok then
            io_.print(args[2] .. ": " .. tostring(data))
            return 2
        end
        for _, id in ipairs(A.AbilityIds(data)) do
            io_.print(id)
        end
        return 0
    elseif command == "audit" and args[4] then
        local root, tips = args[2], args[4]
        local text = io_.read(args[3])
        if not text then
            io_.print(args[3] .. ": can't read it")
            return 2
        end
        local files = {
            read = io_.read,
            tooltip = function(id) return A.TooltipName(io_.read(tips .. "/" .. id .. ".json")) end,
        }
        local ok, problems, notes = pcall(A.Audit, root, text, files)
        if not ok then
            io_.print(args[3] .. ": " .. tostring(problems))
            return 2
        end
        for _, line in ipairs(problems) do
            io_.print("PROBLEM " .. line)
        end
        for _, line in ipairs(notes) do
            io_.print("NOTE " .. line)
        end
        io_.print(string.format("%d problem(s), %d note(s).", #problems, #notes))
        return #problems > 0 and 1 or 0
    end
    io_.print("usage: lua5.1 tools/forever_audit.lua ids <data file> | audit <root> <data file> <tooltip folder>")
    return 2
end

if arg and arg[0] and arg[0]:match("forever_audit%.lua$") then
    os.exit(A.Main(arg, { read = A.ReadFile, print = print }))
end

return A
