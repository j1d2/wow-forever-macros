--- The macro checker and page maker for wow-forever-macros. Plain Lua 5.1, no packages.
--
-- Every macro is one classes/<class>/<slug>.macro file: "key: value" lines, a line with only
-- "---", then the macro exactly as it goes into the game; a line "--- level N" can follow with
-- the version it upgrades to at level N (more can follow, each higher). This file reads those, checks each
-- against the game's limits and the repo's data/ lists, and writes the pages players read
-- (classes/<class>/README.md and races/<race>.md).
--
--   lua5.1 tools/macros.lua check <root> [file.macro...]   check macros, and that pages are current
--   lua5.1 tools/macros.lua docs <root> [file.macro...]    write the pages
--
-- scripts/macro_checks.sh finds the files and runs it. Loaded with dofile, it returns the
-- module and runs nothing, so the tests can call each part.

local M = {}

--- The longest macro the game takes: Blizzard_MacroUI.xml, MacroFrameText letters="255".
M.MAX_LETTERS = 255

--- Lines the game reads as options, not commands. Only the first line counts.
local OPTION_LINES = { ["#showtooltip"] = true, ["#show"] = true }

--- What a macro is for.
M.USES = { leveling = true, dungeons = true, raids = true, pvp = true, any = true }

--- Commands whose text names spells, so the names are checked against data/.
-- Spells (lowercase) that share a name with an item in Forever. /castsequence looks each step up as an
-- item first (Blizzard's CastSequenceManager.lua), and equips a weapon of that name instead of casting.
-- /cast looks for the spell first, so it's safe. Corruption is a two-hand sword, item 12782.
local ITEM_NAMES = { corruption = true }
-- Spells (lowercase) that stay dark until something happens: a kill, a dodge, a block, a target low on
-- health, a seal (Judgement; seals last 30 seconds). While one is dark, its line stops every cast line under it, so it may only be on the last one.
-- Seen in game twice: Revenge above Sunder Armor, and Victory Rush above Rend (1.60.1). A spell waiting
-- only on its cooldown is fine: the next line casts.
local DARK_SPELLS = { ["victory rush"] = true, revenge = true, overpower = true, execute = true,
    ["mongoose bite"] = true, counterattack = true, riposte = true, ["hammer of wrath"] = true,
    judgement = true }
local SPELL_COMMANDS = { ["/cast"] = true, ["/spell"] = true, ["/castsequence"] = true,
    ["/castrandom"] = true }

--- The header keys, in the order they're written.
M.KEYS = { "name", "button", "class", "category", "races", "level", "tree", "icon", "use", "status", "about" }

--- Keys a macro may leave out: category (macros for every class must have it, others must not) and icon
-- (needed only when #showtooltip has no spell to show).
local OPTIONAL_KEY = { category = true, icon = true }

--- The longest in-game macro name: the game's macro window takes 16 letters
-- (IconSelectorEditBox letters="16", SharedUIPanelTemplates.xml). CreateMacro keeps more, but a
-- longer name would be cut the first time a player edits the macro there.
M.MAX_BUTTON = 16

--- The class slug for macros every class can use (classes/any/).
M.ANY = "any"

--- The longest /countdown: Constants.PartyCountdownConstants.MaxCountdownSeconds
-- (PartyConstantsDocumentation.lua).
M.MAX_COUNTDOWN = 3600

--- What each command that takes a value accepts, by command key (data/commands.txt): a
-- pattern for the value after the conditions, or a function, and what to say when it's wrong.
-- From Blizzard's handlers in SlashCommands.lua and SlashCommandsOverrides.lua.
local VALUES = {
    -- Pings by number: the names are translated (PING_TYPE_*), the numbers work in every language.
    PING = { ok = function(value) return value == "" or value:match("^[1-6]$") ~= nil end,
        say = "takes a type from 1 to 6, or none (1 attack, 2 warning, 3 on my way, 4 assist, 5 not a "
            .. "threat, 6 threat)" },
    TARGET_MARKER = { ok = function(value) return value:match("^[!~]?[0-8]$") ~= nil end,
        say = "takes a marker from 0 to 8 (0 clears), with ! (don't toggle it off) or ~ (only if unmarked) "
            .. "in front if wanted" },
    WORLD_MARKER = { ok = function(value) return value:match("^[1-8]$") ~= nil end,
        say = "takes a world marker from 1 to 8" },
    CLEAR_WORLD_MARKER = { ok = function(value) return value:match("^[1-8]$") ~= nil or value:lower() == "all" end,
        say = "takes a world marker from 1 to 8, or all" },
}

local KNOWN_KEY = {}
for _, key in ipairs(M.KEYS) do
    KNOWN_KEY[key] = true
end

local PAGE_NOTE = "<!-- Made by tools/macros.lua from the .macro files and data/. "
    .. "Edit those, then run scripts/macro_checks.sh docs. -->"

--- Trim spaces at both ends.
-- @param text a string
-- @return the string without leading or trailing whitespace
local function Trim(text)
    return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

--- Split on a separator, trimming each part and dropping empty ones.
-- @param text a string
-- @param separator a single plain character, such as ","
-- @return a list of strings
local function Split(text, separator)
    local parts = {}
    for part in (text .. separator):gmatch("(.-)" .. separator:gsub("%p", "%%%0")) do
        part = Trim(part)
        if part ~= "" then
            parts[#parts + 1] = part
        end
    end
    return parts
end

--- Count letters the way the game does: characters, not bytes (UTF-8 continuation bytes
-- don't count).
-- @param text a string
-- @return the number of characters
function M.Letters(text)
    return #(text:gsub("[\128-\191]", ""))
end

--- Read data/ lines: skip blank lines and # comments, split the rest on "|".
-- @param text the file's text
-- @return a list of field lists
function M.DataRows(text)
    local rows = {}
    for line in (text .. "\n"):gmatch("(.-)\r?\n") do
        if line:match("%S") and not line:match("^%s*#") then
            local fields = {}
            for field in (line .. "|"):gmatch("(.-)|") do
                fields[#fields + 1] = Trim(field)
            end
            rows[#rows + 1] = fields
        end
    end
    return rows
end

--- Whether a "checked" field says the thing was seen in game.
-- @param value a field such as "no" or "yes 1.60.1.71542"
-- @return true when it starts with "yes"
local function Checked(value)
    return value ~= nil and value:match("^yes") ~= nil
end

--- A tree's slug: its name in lower case, spaces as hyphens ("Beast Mastery" -> "beast-mastery").
-- @param name the tree's name
-- @return the slug
local function TreeSlug(name)
    return (name:lower():gsub("%s+", "-"))
end

--- Build the lookup tables from the data/ files' text.
-- @param files table of name -> text: classes, races, racials, commands, conditionals, units,
--   and spells = { [class slug] = text }
-- @return data table: classes, classOrder, races, raceOrder, racials, commands, conditionals,
--   units, spells, and allSpells (every class spell and racial name, lower case, for /use)
function M.BuildData(files)
    local data = { classes = {}, classOrder = {}, races = {}, raceOrder = {}, racials = {},
        commands = {}, conditionals = {}, units = {}, spells = {}, allSpells = {}, categories = {},
        categoryOrder = {}, icons = {} }
    for _, row in ipairs(M.DataRows(files.classes or "")) do
        local trees, treeSet = {}, {}
        for _, name in ipairs(Split(row[3] or "", ",")) do
            local tree = { slug = TreeSlug(name), name = name }
            trees[#trees + 1] = tree
            treeSet[tree.slug] = tree
        end
        data.classes[row[1]] = { slug = row[1], name = row[2], trees = trees, treeSet = treeSet }
        data.classOrder[#data.classOrder + 1] = row[1]
    end
    -- Macros for every class: no trees, no class spells. Not in classOrder (no class page row).
    data.classes[M.ANY] = { slug = M.ANY, name = "Every class", trees = {}, treeSet = {} }
    for _, row in ipairs(M.DataRows(files.categories or "")) do
        data.categories[row[1]] = { slug = row[1], label = row[2] }
        data.categoryOrder[#data.categoryOrder + 1] = row[1]
    end
    for _, row in ipairs(M.DataRows(files.icons or "")) do
        data.icons[row[1]:lower()] = { name = row[1], checked = Checked(row[3]) }
    end
    for _, row in ipairs(M.DataRows(files.races or "")) do
        local classes = {}
        for _, class in ipairs(Split(row[4] or "", ",")) do
            classes[class] = true
        end
        data.races[row[1]] = { slug = row[1], name = row[2], faction = row[3], classes = classes, token = row[5],
            classList = Split(row[4] or "", ",") }
        data.raceOrder[#data.raceOrder + 1] = row[1]
    end
    for _, row in ipairs(M.DataRows(files.racials or "")) do
        local list = data.racials[row[1]] or {}
        data.racials[row[1]] = list
        list[#list + 1] = { name = row[2], kind = row[3], checked = Checked(row[4]),
            effect = row[5] or "" }
        data.allSpells[row[2]:lower()] = true
    end
    for _, row in ipairs(M.DataRows(files.commands or "")) do
        data.commands[row[1]:lower()] = { key = row[2], where = row[3], checked = Checked(row[4]) }
    end
    for _, row in ipairs(M.DataRows(files.conditionals or "")) do
        data.conditionals[row[1]] = { value = row[2], checked = Checked(row[3]) }
    end
    for _, row in ipairs(M.DataRows(files.units or "")) do
        data.units[row[1]] = { checked = Checked(row[2]) }
    end
    for class, text in pairs(files.spells or {}) do
        local spells = {}
        for _, row in ipairs(M.DataRows(text)) do
            -- name|level learned|how learned|checked; level "?" (talents) stays nil.
            local spell = { name = row[1], level = tonumber(row[2] or ""), how = row[3],
                checked = Checked(row[4]) }
            spells[row[1]:lower()] = spell
            data.allSpells[row[1]:lower()] = true
        end
        data.spells[class] = spells
    end
    return data
end

--- Drop blank lines from the end of a list of macro lines, in place.
-- @param lines the lines
-- @return the same list
local function TrimEnd(lines)
    while lines[#lines] and not lines[#lines]:match("%S") do
        lines[#lines] = nil
    end
    return lines
end

--- Split a macro file into its header, its body, and any later versions.
-- A line "--- level N" inside the body starts the text the macro upgrades to at level N
-- (Playbook rewrites it in place, so it keeps its bar buttons).
-- @param text the .macro file's text
-- @return macro table { fields = {key = value}, lines = {body lines}, body = "line\nline",
--   steps = { { level, lines, body }, ... } }
-- @return a list of problems (strings), empty when it parsed
function M.ParseMacro(text)
    local fields, lines, problems, steps = {}, {}, {}, {}
    local inBody = false
    local number = 0
    local current = lines
    text = text:gsub("\r\n", "\n")
    if text:sub(-1) == "\n" then
        text = text:sub(1, -2)
    end
    for line in (text .. "\n"):gmatch("(.-)\n") do
        number = number + 1
        if inBody and line:match("^%-%-%-") then
            local level = tonumber(line:match("^%-%-%- level (%d+)%s*$") or "")
            if not level then
                problems[#problems + 1] = string.format("line %d: a later version starts with \"--- level N\"",
                    number)
            else
                local last = steps[#steps]
                if last and level <= last.level then
                    problems[#problems + 1] = string.format("line %d: level %d comes after level %d; versions "
                        .. "go up", number, level, last.level)
                end
                steps[#steps + 1] = { level = level, lines = {} }
                current = steps[#steps].lines
            end
        elseif inBody then
            current[#current + 1] = line
        elseif line == "---" then
            inBody = true
        elseif line:match("%S") then
            local key, value = line:match("^([%a_]+):%s*(.-)%s*$")
            if not key then
                problems[#problems + 1] = string.format("line %d: expected \"key: value\" or ---", number)
            elseif not KNOWN_KEY[key] then
                problems[#problems + 1] = string.format("line %d: unknown key \"%s\"", number, key)
            elseif fields[key] then
                problems[#problems + 1] = string.format("line %d: \"%s\" is given twice", number, key)
            else
                fields[key] = value
            end
        end
    end
    TrimEnd(lines) -- blank lines at the end of a version aren't part of the macro
    if not inBody then
        problems[#problems + 1] = "no --- line before the macro"
    elseif #lines == 0 then
        problems[#problems + 1] = "the macro is empty"
    end
    for _, step in ipairs(steps) do
        TrimEnd(step.lines)
        step.body = table.concat(step.lines, "\n")
        if #step.lines == 0 then
            problems[#problems + 1] = string.format("the level %d version is empty", step.level)
        end
    end
    return { fields = fields, lines = lines, body = table.concat(lines, "\n"), steps = steps }, problems
end

--- Split a command's text into clauses at the ";" outside brackets.
-- @param text everything after the command word
-- @return a list of clause strings (untrimmed), or nil and a problem when brackets don't pair
function M.Clauses(text)
    local clauses, depth, start = {}, 0, 1
    for i = 1, #text do
        local char = text:sub(i, i)
        if char == "[" then
            depth = depth + 1
            if depth > 1 then
                return nil, "a [ inside another ["
            end
        elseif char == "]" then
            depth = depth - 1
            if depth < 0 then
                return nil, "a ] without its ["
            end
        elseif char == ";" and depth == 0 then
            clauses[#clauses + 1] = text:sub(start, i - 1)
            start = i + 1
        end
    end
    if depth ~= 0 then
        return nil, "a [ without its ]"
    end
    clauses[#clauses + 1] = text:sub(start)
    return clauses
end

--- Whether a unit name is allowed: listed in data/units.txt, where "N" stands for a number.
-- @param unit a unit such as "party2"
-- @param units data.units
-- @return true when allowed
local function KnownUnit(unit, units)
    unit = unit:lower()
    return units[unit] ~= nil or units[(unit:gsub("%d+$", "N"))] ~= nil
end

--- Check one condition, such as "nocombat", "mod:shift" or "@mouseover".
-- @param condition the condition's text, trimmed
-- @param data the lookup tables
-- @param problems list to add problems to
-- @param used table of condition and unit names used, to add to
local function CheckCondition(condition, data, problems, used)
    local unit = condition:match("^@(.+)$") or condition:match("^target%s*=%s*(.+)$")
    if unit then
        if KnownUnit(unit, data.units) then
            used.units[(unit:lower():gsub("%d+$", "N"))] = true
        else
            problems[#problems + 1] = string.format("unknown unit \"%s\" (data/units.txt)", unit)
        end
        return
    end
    local name, value = condition:match("^([%a]+)%s*:%s*(.*)$")
    name = name or condition:match("^([%a]+)$")
    if not name then
        problems[#problems + 1] = string.format("can't read the condition \"%s\"", condition)
        return
    end
    name = name:lower()
    local known = data.conditionals[name]
    if not known and name:sub(1, 2) == "no" then
        name = name:sub(3)
        known = data.conditionals[name]
    end
    if not known then
        problems[#problems + 1] = string.format("unknown condition \"%s\" (data/conditionals.txt)", name)
        return
    end
    used.conditionals[name] = true
    if value and value == "" then
        problems[#problems + 1] = string.format("\"%s:\" needs a value after the colon", name)
    elseif value and known.value == "no" then
        problems[#problems + 1] = string.format("\"%s\" doesn't take a value", name)
    elseif not value and known.value == "yes" then
        problems[#problems + 1] = string.format("\"%s\" needs a value, as in %s:1", name, name)
    end
end

--- Strip the parts of a spell reference that aren't its name: a leading "!" (don't toggle
-- off) and a "(Rank N)" suffix.
-- @param text a spell as written in a macro
-- @return the bare spell name
function M.SpellName(text)
    text = Trim(text):gsub("^!", "")
    text = text:gsub("%s*%(%s*[Rr]ank%s+%d+%s*%)%s*$", "")
    return Trim(text)
end

--- The spells a clause of a spell command names.
-- @param command the command word, such as "/castsequence"
-- @param action the clause's text after its conditions
-- @param problems list to add problems to
-- @return a list of spell names
local function ClauseSpells(command, action, problems)
    if command == "/castsequence" then
        -- The game reads only "reset=" in small letters with no spaces; else it's part of the first spell.
        local reset, rest = action:match("^%s*reset=(%S+)%s+(.*)$")
        if not reset and action:lower():match("^%s*reset%s*=") then
            problems[#problems + 1] = "/castsequence reset= takes no spaces and small letters, as in "
                .. "reset=target/combat Rend, Charge"
            return {}
        elseif reset then
            for _, part in ipairs(Split(reset, "/")) do
                local word = part:lower()
                if not (part:match("^%d+%.?%d*$") or word == "target" or word == "combat"
                    or word == "shift" or word == "ctrl" or word == "alt") then
                    problems[#problems + 1] = string.format("unknown castsequence reset \"%s\"", part)
                end
            end
            action = rest
        end
    end
    if command == "/castsequence" or command == "/castrandom" then
        local steps = Split(action, ",")
        for _, step in ipairs(steps) do
            local name = M.SpellName(step)
            if command == "/castsequence" and ITEM_NAMES[name:lower()] then
                problems[#problems + 1] = string.format("\"%s\" is also an item in Forever, and "
                    .. "/castsequence tries the item first; give it a /cast line", name)
            end
        end
        return steps
    end
    local spell = Trim(action)
    return spell ~= "" and { spell } or {}
end

--- Check the body: length, the option line, commands, conditions and spell names.
-- @param macro from ParseMacro
-- @param data the lookup tables
-- @param allowed table of lowercase spell name -> { checked = bool } this macro may name
-- @return a list of problems
-- @return used = { spells = {name = info}, conditionals = {}, units = {}, commands = {} }
function M.CheckBody(macro, data, allowed)
    local problems = {}
    local used = { spells = {}, conditionals = {}, units = {}, commands = {} }
    local chatLines = 0
    local darkLine -- { where, spell } of a cast line above that can go dark
    local letters = M.Letters(macro.body)
    if letters > M.MAX_LETTERS then
        problems[#problems + 1] = string.format("the macro is %d letters; the game takes %d",
            letters, M.MAX_LETTERS)
    end

    local function NoteSpell(name, where)
        local spell = allowed[name:lower()]
        if spell then
            used.spells[name] = spell
        else
            problems[#problems + 1] = string.format("%s: \"%s\" isn't a spell this macro's class "
                .. "has, or an active racial of every race it lists (data/spells, data/racials.txt)",
                where, name)
        end
    end

    for index, line in ipairs(macro.lines) do
        local where = "macro line " .. index
        local word, rest = line:match("^(%S+)%s*(.*)$")
        if not word then
            problems[#problems + 1] = where .. ": blank lines cost letters; remove it"
        elseif word:sub(1, 1) == "#" then
            if not OPTION_LINES[word:lower()] then
                problems[#problems + 1] = string.format("%s: unknown option line \"%s\"", where, word)
            elseif index ~= 1 then
                problems[#problems + 1] = where .. ": #showtooltip and #show only work on the first line"
            elseif rest ~= "" then
                NoteSpell(M.SpellName(rest), where)
            end
        else
            word = word:lower()
            if word == "/run" or word == "/script" then
                problems[#problems + 1] = where .. ": /run and /script aren't allowed here (RULES.md)"
            elseif not data.commands[word] then
                problems[#problems + 1] = string.format("%s: unknown command \"%s\" (data/commands.txt)",
                    where, word)
            elseif data.commands[word].where == "chat" then
                -- The chat frame sends the line as typed: no conditions, no ; clauses.
                used.commands[word] = data.commands[word]
                chatLines = chatLines + 1
                if chatLines == 2 then
                    problems[#problems + 1] = where .. ": one chat line per macro (RULES.md)"
                end
                if rest:find("[", 1, true) then
                    problems[#problems + 1] = where .. ": chat lines are sent as typed, so conditions don't "
                        .. "work there"
                elseif rest == "" then
                    problems[#problems + 1] = where .. ": a chat line needs words"
                end
            elseif data.commands[word].key == "COUNTDOWN" then
                -- Its handler reads the number from the raw text, not through the condition parser.
                used.commands[word] = data.commands[word]
                local seconds = rest:match("^(%d+)$")
                if rest:find("[", 1, true) then
                    problems[#problems + 1] = string.format("%s: %s doesn't read conditions", where, word)
                elseif not seconds or tonumber(seconds) < 1 or tonumber(seconds) > M.MAX_COUNTDOWN then
                    problems[#problems + 1] = string.format("%s: %s takes whole seconds from 1 to %d", where,
                        word, M.MAX_COUNTDOWN)
                end
            else
                used.commands[word] = data.commands[word]
                local clauses, why = M.Clauses(rest)
                if not clauses then
                    problems[#problems + 1] = where .. ": " .. why
                else
                    if SPELL_COMMANDS[word] and darkLine then
                        problems[#problems + 1] = string.format("%s: while \"%s\" is dark, its line stops the "
                            .. "lines under it; put it last or on its own key", darkLine.where, darkLine.spell)
                        darkLine = nil
                    end
                    for _, clause in ipairs(clauses) do
                        local action = clause
                        for group in clause:gmatch("%[(.-)%]") do
                            for _, condition in ipairs(Split(group, ",")) do
                                local before = #problems
                                CheckCondition(condition, data, problems, used)
                                for i = before + 1, #problems do
                                    problems[i] = where .. ": " .. problems[i]
                                end
                            end
                        end
                        action = action:gsub("%b[]", "")
                        local value = VALUES[data.commands[word].key]
                        if value and not value.ok(Trim(action)) then
                            problems[#problems + 1] = string.format("%s: %s %s", where, word, value.say)
                        end
                        if SPELL_COMMANDS[word] then
                            for _, spell in ipairs(ClauseSpells(word, action, problems)) do
                                local name = M.SpellName(spell)
                                NoteSpell(name, where)
                                if DARK_SPELLS[name:lower()] then
                                    darkLine = { where = where, spell = name }
                                end
                            end
                        elseif word == "/use" then
                            -- /use takes items and bag slots too; a known spell or racial name
                            -- gets the same checks as /cast, so /use can't dodge them.
                            local name = M.SpellName(action)
                            if data.allSpells[name:lower()] then
                                NoteSpell(name, where)
                            end
                        end
                    end
                end
            end
        end
    end
    return problems, used
end

--- The spells a macro may name: its class's spells, plus the active racials that every race it
-- lists has (none for "any"), so a macro for "orc, tauren" can't use an orc-only racial.
-- @param class a class slug
-- @param races list of race slugs (empty for any race)
-- @param data the lookup tables
-- @return table of lowercase name -> { name, checked }
function M.AllowedSpells(class, races, data)
    local allowed = {}
    for key, spell in pairs(data.spells[class] or {}) do
        allowed[key] = spell
    end
    local count, info = {}, {}
    for _, race in ipairs(races) do
        for _, racial in ipairs(data.racials[race] or {}) do
            local key = racial.name:lower()
            if racial.kind == "active" then
                count[key] = (count[key] or 0) + 1
                -- Checked only when every race's entry is checked.
                local seen = info[key]
                info[key] = { name = racial.name, how = "racial",
                    checked = racial.checked and (seen == nil or seen.checked) }
            end
        end
    end
    for key, racesWithIt in pairs(count) do
        if racesWithIt == #races then
            allowed[key] = info[key]
        end
    end
    return allowed
end

--- Check a whole macro: its header, then its body.
-- @param macro from ParseMacro
-- @param path the file's path from the repo root, such as classes/mage/frost-nova.macro
-- @param data the lookup tables
-- @return a list of problems (empty = fine)
-- @return the spells it names (name -> { name, level, how, checked }), or an empty table
function M.CheckMacro(macro, path, data)
    local problems = {}
    local fields = macro.fields
    local function Problem(text)
        problems[#problems + 1] = text
    end

    local folder, slug = path:match("^classes/([^/]+)/([^/]+)%.macro$")
    if not folder then
        Problem("a macro lives at classes/<class>/<name>.macro")
    elseif not slug:match("^[a-z0-9]+[a-z0-9-]*$") or slug:match("%-$") then
        Problem("file names use lowercase letters, digits and hyphens")
    end
    for _, key in ipairs(M.KEYS) do
        if not OPTIONAL_KEY[key] and (not fields[key] or fields[key] == "") then
            Problem(string.format("\"%s:\" is missing", key))
        end
    end

    local class = fields.class
    if class and not data.classes[class] then
        Problem(string.format("unknown class \"%s\" (data/classes.txt)", class))
        class = nil
    elseif class and folder and class ~= folder then
        Problem(string.format("class \"%s\" doesn't match the folder %s", class, folder))
    end

    local races = {}
    if fields.races and fields.races ~= "any" then
        for _, race in ipairs(Split(fields.races, ",")) do
            if not data.races[race] then
                Problem(string.format("unknown race \"%s\" (data/races.txt)", race))
            elseif class and class ~= M.ANY and not data.races[race].classes[class] then
                Problem(string.format("%s can't be a %s in Forever", data.races[race].name,
                    data.classes[class].name))
            else
                races[#races + 1] = race
            end
        end
    end

    if fields.level and not (fields.level:match("^%d+$") and tonumber(fields.level) >= 1) then
        Problem("level is the lowest character level it works at, a whole number")
    end
    for _, use in ipairs(Split(fields.use or "", ",")) do
        if not M.USES[use] then
            Problem(string.format("use \"%s\" isn't one of leveling, dungeons, raids, pvp, any", use))
        end
    end
    local status = fields.status
    local verified = status and status:match("^verified%s+(%d+%.%d+%.%d+%.%d+)$")
    if status and status ~= "untested" and not verified then
        Problem("status is \"untested\" or \"verified <build>\", such as verified 1.60.1.71542")
    end
    if fields.about and M.Letters(fields.about) > 140 then
        Problem("about is one short sentence (140 letters at most)")
    end
    if fields.name and M.Letters(fields.name) > 40 then
        Problem("name is short (40 letters at most)")
    end
    if class == M.ANY and not fields.category then
        Problem(string.format("a macro for every class needs category: (%s)", table.concat(data.categoryOrder, ", ")))
    elseif class and class ~= M.ANY and fields.category then
        Problem("only macros for every class (class: any) take category:")
    elseif fields.category and not data.categories[fields.category] then
        Problem(string.format("category \"%s\" isn't one of %s (data/categories.txt)", fields.category,
            table.concat(data.categoryOrder, ", ")))
    end
    local icon = fields.icon and data.icons[fields.icon:lower()]
    if fields.icon and not icon then
        Problem(string.format("icon \"%s\" isn't in data/icons.txt", fields.icon))
    end
    if fields.button and M.Letters(fields.button) > M.MAX_BUTTON then
        Problem(string.format("button is the macro's name in game (%d letters at most: the game's macro "
            .. "window keeps %d)", M.MAX_BUTTON, M.MAX_BUTTON))
    end
    if class and fields.tree then
        local trees = Split(fields.tree, ",")
        local allowed = { M.ANY }
        for _, tree in ipairs(data.classes[class].trees) do
            allowed[#allowed + 1] = tree.slug
        end
        for _, tree in ipairs(trees) do
            if tree == M.ANY then
                if #trees > 1 then
                    Problem("tree: \"any\" stands alone")
                end
            elseif not data.classes[class].treeSet[tree] then
                Problem(string.format("tree \"%s\" isn't a %s tree (%s)", tree,
                    class == M.ANY and "group" or class, table.concat(allowed, ", ")))
            end
        end
    end

    -- The macro and each later version are checked the same way, against their own level.
    local spells = {}
    if class then
        local allowed = M.AllowedSpells(class, races, data)
        local base = tonumber(fields.level or "")
        local versions = { { lines = macro.lines, body = macro.body, level = base, label = "" } }
        for _, step in ipairs(macro.steps or {}) do
            if base and step.level <= base then
                Problem(string.format("the level %d version isn't above level %d, the macro's level",
                    step.level, base))
            end
            versions[#versions + 1] = { step = step, lines = step.lines, body = step.body, level = step.level,
                label = string.format("level %d version: ", step.level) }
        end
        local every = {} -- name -> spell, across all versions
        for _, version in ipairs(versions) do
            local bodyProblems, used = M.CheckBody(version, data, allowed)
            for _, problem in ipairs(bodyProblems) do
                Problem(version.label .. problem)
            end
            for name, spell in pairs(used.spells) do
                every[name] = spell
            end
            if version.step then
                version.step.spells = used.spells
            else
                spells = used.spells
            end
            if version.level then
                local late = {}
                for name, spell in pairs(used.spells) do
                    if spell.level and spell.level > version.level then
                        late[#late + 1] = string.format("\"%s\" is learned at level %d", name, spell.level)
                    end
                end
                table.sort(late)
                for _, text in ipairs(late) do
                    Problem(string.format("%s%s, but the %s says level %d", version.label, text,
                        version.step and "version" or "macro", version.level))
                end
            end
            -- Every version shows an icon: the spell's, when the first line is #showtooltip (or #show)
            -- and it casts one, else the icon: field.
            local firstWord = (version.lines[1] or ""):match("^(%S+)")
            local showsSpell = firstWord and OPTION_LINES[firstWord:lower()] and next(used.spells) ~= nil
            if not fields.icon and not showsSpell then
                Problem(version.label .. "needs an icon: start it with #showtooltip and cast a spell, or add "
                    .. "icon: from data/icons.txt")
            end
        end
        local trees = Split(fields.tree or "", ",")
        if trees[1] == M.ANY then
            local talents = {}
            for name, spell in pairs(every) do
                if spell.how == "talent" then
                    talents[#talents + 1] = name
                end
            end
            table.sort(talents)
            if #talents > 0 then
                Problem("names a talent (" .. table.concat(talents, ", ") .. "), so tree: names the tree it's "
                    .. "in, not any")
            end
        end
        if verified then
            local unchecked = {}
            for name, spell in pairs(every) do
                if not spell.checked then
                    unchecked[#unchecked + 1] = name
                end
            end
            if icon and not icon.checked then
                unchecked[#unchecked + 1] = icon.name
            end
            table.sort(unchecked)
            if #unchecked > 0 then
                Problem("verified, but these names aren't checked in data/ yet: "
                    .. table.concat(unchecked, ", "))
            end
        end
    end
    return problems, spells
end

--- GitHub's heading anchor: lower case, punctuation other than - and _ dropped, spaces as
-- hyphens. (Repeats get -1, -2...; macro names are unique per class, so pages avoid them.)
-- @param heading the heading text
-- @return the anchor, without "#"
function M.Anchor(heading)
    return (heading:lower():gsub("[^%w%s_-]", ""):gsub("%s", "-"))
end

--- Join words for reading: "a", "a and b", "a, b and c".
-- @param words a list of strings
-- @return the joined string
local function JoinAnd(words)
    if #words <= 1 then
        return words[1] or ""
    end
    return table.concat(words, ", ", 1, #words - 1) .. " and " .. words[#words]
end

--- The readable list of race names for a macro.
-- @param raceSlugs list of race slugs
-- @param data the lookup tables
-- @return "Orc", "Orc and Troll" or "Orc, Tauren and Troll"
local function RaceNames(raceSlugs, data)
    local names = {}
    for _, race in ipairs(raceSlugs) do
        names[#names + 1] = data.races[race].name
    end
    return JoinAnd(names)
end

--- A macro's race list as slugs ("any" = empty).
-- @param macro from ParseMacro
-- @return list of race slugs, in the file's order
local function MacroRaces(macro)
    if macro.fields.races == "any" then
        return {}
    end
    return Split(macro.fields.races or "", ",")
end

--- One line saying what a macro is for, its trees, its in-game name, and whether it was tried.
-- @param fields the macro's header
-- @param class the class slug, for tree names
-- @param data the lookup tables
-- @param steps the macro's later versions, or nil
-- @return a sentence
local function StatusLine(fields, class, data, steps)
    local build = fields.status:match("^verified%s+(.+)$")
    local tried = build and ("Tested in game on " .. build .. ".") or "Not tested in game yet."
    local parts = { string.format("Level %s and up, for %s.", fields.level, JoinAnd(Split(fields.use, ","))) }
    local trees = Split(fields.tree or M.ANY, ",")
    if trees[1] ~= M.ANY then
        local names = {}
        for _, tree in ipairs(trees) do
            names[#names + 1] = data.classes[class].treeSet[tree].name
        end
        parts[#parts + 1] = string.format("For the %s tree%s.", JoinAnd(names), #names > 1 and "s" or "")
    end
    if fields.button then
        parts[#parts + 1] = "Name in game: " .. fields.button .. "."
    end
    if steps and #steps > 0 then
        local levels = {}
        for _, step in ipairs(steps) do
            levels[#levels + 1] = tostring(step.level)
        end
        parts[#parts + 1] = string.format("Upgrades in place at level %s.", JoinAnd(levels))
    end
    parts[#parts + 1] = tried
    return table.concat(parts, " ")
end

--- The page for one class: every macro, grouped by race, ready to copy.
-- @param class a class slug
-- @param macros list of parsed macros of that class (already checked)
-- @param data the lookup tables
-- @param plan the class's checked key plan, or nil
-- @param talents the class's checked talent plan, or nil
-- @param trainer the class's trainer rows (M.CheckTrainer), or nil
-- @param play the class's checked play (M.Plays), or nil
-- @return the page's text
function M.ClassPage(class, macros, data, plan, talents, trainer, play)
    local title = class == M.ANY and "Macros for every class" or (data.classes[class].name .. " macros")
    local out = { PAGE_NOTE, "", "# " .. title, "",
        "Back to [all classes](../../README.md#classes).", "" }
    if class == M.ANY then
        out[#out + 1] = "For every class. Pings, markers, pull timers and group calls; Playbook puts "
            .. "them on every character."
    else
        local racesFor = {}
        for _, race in ipairs(data.raceOrder) do
            if data.races[race].classes[class] then
                racesFor[#racesFor + 1] = string.format("[%s](../../races/%s.md)", data.races[race].name, race)
            end
        end
        out[#out + 1] = "Races that can be a " .. data.classes[class].name:lower() .. " in Forever: "
            .. table.concat(racesFor, ", ") .. "."
    end
    out[#out + 1] = ""
    if plan then
        local names, macroKeys = {}, {}
        for _, macro in ipairs(macros) do
            names[(macro.key or ""):match("[^/]+$") or ""] = macro.fields.name
            macroKeys[macro.key or ""] = tonumber(macro.fields.level)
        end
        out[#out + 1] = M.KeyPlanSection(plan, class, data, names, M.KeyLevels(plan, class, macroKeys, data),
            talents)
    end
    if play then
        out[#out + 1] = M.PlaySection(play, plan, talents, macros)
    end
    if talents then
        out[#out + 1] = M.TalentSection(talents)
    end
    if trainer then
        out[#out + 1] = M.TrainerSection(trainer, talents and talents.builds)
    end
    if #macros == 0 then
        out[#out + 1] = "No macros yet. [CONTRIBUTING.md](../../CONTRIBUTING.md) says how to add one."
        return table.concat(out, "\n") .. "\n"
    end

    -- Class pages group by race; the group page by category, in data/categories.txt's order.
    local groups, order, rank = {}, {}, {}
    for i, slug in ipairs(data.categoryOrder) do
        rank[data.categories[slug].label] = i
    end
    for _, macro in ipairs(macros) do
        local races = MacroRaces(macro)
        local title = #races == 0 and "Any race" or (RaceNames(races, data) .. " only")
        if class == M.ANY then
            local category = data.categories[macro.fields.category or ""]
            title = category and category.label or "Other"
        end
        if not groups[title] then
            groups[title] = {}
            order[#order + 1] = title
        end
        table.insert(groups[title], macro)
    end
    table.sort(order, function(a, b)
        if rank[a] or rank[b] then
            return (rank[a] or math.huge) < (rank[b] or math.huge)
        end
        if (a == "Any race") ~= (b == "Any race") then
            return a == "Any race"
        end
        return a < b
    end)
    for _, title in ipairs(order) do
        out[#out + 1] = "## " .. title
        out[#out + 1] = ""
        table.sort(groups[title], function(a, b)
            return a.fields.name:lower() < b.fields.name:lower()
        end)
        for _, macro in ipairs(groups[title]) do
            out[#out + 1] = "### " .. macro.fields.name
            out[#out + 1] = ""
            out[#out + 1] = macro.fields.about
            out[#out + 1] = ""
            out[#out + 1] = StatusLine(macro.fields, class, data, macro.steps)
            out[#out + 1] = ""
            out[#out + 1] = "```text"
            out[#out + 1] = macro.body
            out[#out + 1] = "```"
            out[#out + 1] = ""
            for _, step in ipairs(macro.steps or {}) do
                out[#out + 1] = string.format("From level %d:", step.level)
                out[#out + 1] = ""
                out[#out + 1] = "```text"
                out[#out + 1] = step.body
                out[#out + 1] = "```"
                out[#out + 1] = ""
            end
        end
    end
    out[#out] = nil -- no blank line at the end
    return table.concat(out, "\n") .. "\n"
end

--- The page for one race: its racials, and the macros that use them.
-- @param race a race slug
-- @param macrosByClass table of class slug -> list of parsed macros
-- @param data the lookup tables
-- @return the page's text
function M.RacePage(race, macrosByClass, data)
    local info = data.races[race]
    local classes = {}
    for _, class in ipairs(info.classList) do
        classes[#classes + 1] = string.format("[%s](../classes/%s/README.md)", data.classes[class].name, class)
    end
    local out = { PAGE_NOTE, "", "# " .. info.name, "",
        "Back to [all races](../README.md#races).", "",
        info.faction .. ". Classes: " .. table.concat(classes, ", ") .. ".", "",
        "## Racials", "",
        "Only an active racial can go in a macro. \"Not yet\" means nobody has checked it in "
            .. "the game's spellbook for this repo.", "",
        "| Racial | Kind | Checked in game | What it does |",
        "| --- | --- | --- | --- |" }
    for _, racial in ipairs(data.racials[race] or {}) do
        out[#out + 1] = string.format("| %s | %s | %s | %s |", racial.name, racial.kind,
            racial.checked and "Yes" or "Not yet", racial.effect ~= "" and racial.effect or "Not known yet.")
    end
    out[#out + 1] = ""
    out[#out + 1] = "What each racial does is summed up from the Forever sections of "
        .. "[warcraft.wiki.gg](https://warcraft.wiki.gg/wiki/World_of_Warcraft:_Forever) (CC BY-SA 4.0), and for some from Forever's own tooltips."
    out[#out + 1] = ""
    out[#out + 1] = "## Macros for this race"
    out[#out + 1] = ""
    local lines = {}
    local classes = { unpack(data.classOrder) }
    classes[#classes + 1] = M.ANY
    for _, class in ipairs(classes) do
        for _, macro in ipairs(macrosByClass[class] or {}) do
            for _, macroRace in ipairs(MacroRaces(macro)) do
                if macroRace == race then
                    lines[#lines + 1] = string.format("- [%s](../classes/%s/README.md#%s) (%s)",
                        macro.fields.name, class, M.Anchor(macro.fields.name), data.classes[class].name)
                end
            end
        end
    end
    if #lines == 0 then
        lines[1] = "None yet."
    end
    for _, line in ipairs(lines) do
        out[#out + 1] = line
    end
    return table.concat(out, "\n") .. "\n"
end

-- Key plans ----------------------------------------------------------------------------------

--- The keys Playbook's Key Plans screen draws and a plan may use: the left side of a keyboard.
M.KEYBOARD = { "F1", "F2", "F3", "F4", "F5", "`", "1", "2", "3", "4", "5", "6", "Q", "W", "E", "R", "T",
    "A", "S", "D", "F", "G", "Z", "X", "C", "V", "B" }
local ON_KEYBOARD = {}
for _, key in ipairs(M.KEYBOARD) do
    ON_KEYBOARD[key] = true
end

-- Each key plan row's type and how many fields it has. A key row may have one more: the talent
-- builds it's for (KEY_BUILDS_FIELD), in place of the usual row for that key.
local PLAN_ROW_FIELDS = { plan = 3, ease = 3, move = 3, bar = 3, role = 4, key = 8 }
local KEY_BUILDS_FIELD = 9

--- Read a class's keys.txt.
-- @param text the file's text
-- @return plan { plans = { { slug, label, ease, move, bar, line } }, roles = { { slug, label,
--   stance, page, line } }, keys = { { plan, role, key, kind, name, races, how, builds, line } },
--   lists = { ... } }; builds is nil on a usual row, else the talent build slugs it's for
-- @return a list of problems
function M.ParseKeyPlan(text)
    local plan = { plans = {}, roles = {}, keys = {}, lists = {} }
    local problems = {}
    local number = 0
    for line in (text:gsub("\r\n", "\n") .. "\n"):gmatch("(.-)\n") do
        number = number + 1
        if line:match("%S") and not line:match("^%s*#") then
            local row = {}
            for field in (line .. "|"):gmatch("(.-)|") do
                row[#row + 1] = Trim(field)
            end
            local want = PLAN_ROW_FIELDS[row[1]]
            if row[1] == "key" and #row == KEY_BUILDS_FIELD then
                want = KEY_BUILDS_FIELD
            end
            if not want then
                problems[#problems + 1] = string.format("line %d: unknown row \"%s\"", number, row[1])
            elseif #row ~= want then
                problems[#problems + 1] = string.format("line %d: %s| takes %d fields", number, row[1], want)
            elseif row[1] == "plan" then
                plan.plans[#plan.plans + 1] = { slug = row[2], label = row[3], ease = {}, move = {}, bar = {},
                    line = number }
            elseif row[1] == "role" then
                -- How the game switches to this role: a stance's own bar, or a page of the main bar.
                local stance = tonumber(row[4]:match("^stance:(%d+)$") or "")
                local page = tonumber(row[4]:match("^page:(%d+)$") or "")
                if not (stance or page or row[4] == "none") then
                    problems[#problems + 1] = string.format("line %d: a role's switch is stance:N, page:N or none",
                        number)
                end
                plan.roles[#plan.roles + 1] = { slug = row[2], label = row[3], stance = stance or 0, page = page or 0,
                    line = number }
            elseif row[1] == "key" then
                local builds = row[KEY_BUILDS_FIELD] and Split(row[KEY_BUILDS_FIELD], ",") or nil
                if builds and #builds == 0 then
                    problems[#problems + 1] = string.format("line %d: a key row's builds field names a build", number)
                end
                plan.keys[#plan.keys + 1] = { plan = row[2], role = row[3], key = row[4], kind = row[5],
                    name = row[6], races = row[7] == M.ANY and {} or Split(row[7], ","),
                    how = row[8] ~= "" and row[8] or nil, builds = builds, line = number }
            else
                plan.lists[#plan.lists + 1] = { what = row[1], plan = row[2], keys = Split(row[3], ","),
                    line = number }
            end
        end
    end
    -- ease, move and bar lists belong to their plan (CheckKeyPlan reports one for an unknown plan).
    for _, list in ipairs(plan.lists) do
        for _, info in ipairs(plan.plans) do
            if info.slug == list.plan then
                info[list.what], info["has_" .. list.what] = list.keys, true
            end
        end
    end
    return plan, problems
end

--- Whether two race lists meet: an empty list (any race) meets every list.
-- @param a race slugs
-- @param b race slugs
-- @return true when some race is in both
local function RacesMeet(a, b)
    if #a == 0 or #b == 0 then
        return true
    end
    for _, x in ipairs(a) do
        for _, y in ipairs(b) do
            if x == y then
                return true
            end
        end
    end
    return false
end

--- The first earlier key row that clashes with this one, as a problem: the same key, or the
-- same ability on two keys, in a role and race they share.
-- @param placed earlier rows
-- @param entry the row
-- @param together function(other) -> true when the two rows can be in one plan
-- @return the problem text, or nil
local function Clash(placed, entry, together)
    for _, other in ipairs(placed) do
        local sameRoles = other.role == entry.role or other.role == "all" or entry.role == "all"
        if together(other) and other.plan == entry.plan and sameRoles and RacesMeet(other.races, entry.races) then
            if other.key == entry.key then
                return string.format("%s already has %s (line %d)", entry.key, other.name, other.line)
            elseif other.kind == entry.kind and other.name == entry.name
                and (other.role == "all") == (entry.role == "all") then
                -- A page or stance may repeat an every-page key on an easier key of its
                -- own (the priest's Renew: F everywhere, and 2 on the heal page).
                return string.format("%s is already on %s (line %d)", entry.name, other.key, other.line)
            end
        end
    end
    return nil
end

--- Check a class's key plan against the keyboard, the class's macros and data/.
-- @param plan from M.ParseKeyPlan
-- @param class the class slug
-- @param macroKeys set of checked macro keys of the class ("warrior/solo-main" -> its level)
-- @param data the lookup tables
-- @return a list of problems
function M.CheckKeyPlan(plan, class, macroKeys, data)
    local problems = {}
    local function Problem(line, text)
        problems[#problems + 1] = string.format("line %d: %s", line, text)
    end
    local plans, roles = {}, {}
    for _, info in ipairs(plan.plans) do
        if plans[info.slug] then
            Problem(info.line, string.format("plan \"%s\" is given twice", info.slug))
        end
        plans[info.slug] = info
    end
    for _, role in ipairs(plan.roles) do
        if roles[role.slug] then
            Problem(role.line, string.format("role \"%s\" is given twice", role.slug))
        end
        roles[role.slug] = role
    end
    for _, list in ipairs(plan.lists) do
        local info = plans[list.plan]
        if not info then
            Problem(list.line, string.format("unknown plan \"%s\"", list.plan))
        else
            local seen = {}
            for _, key in ipairs(list.keys) do
                if not ON_KEYBOARD[key] then
                    Problem(list.line, string.format("\"%s\" isn't a key Playbook draws", key))
                elseif seen[key] then
                    Problem(list.line, string.format("%s lists %s twice", list.what, key))
                end
                seen[key] = true
            end
        end
    end
    for _, info in ipairs(plan.plans) do
        if not info.has_ease then
            Problem(info.line, string.format("plan \"%s\" needs an ease| line", info.slug))
        end
    end
    local function InList(list, key)
        for _, item in ipairs(list) do
            if item == key then
                return true
            end
        end
        return false
    end
    local placed = {} -- earlier good rows, to find clashes
    for _, entry in ipairs(plan.keys) do
        local info = plans[entry.plan]
        local before = #problems
        if not info then
            Problem(entry.line, string.format("unknown plan \"%s\"", entry.plan))
        end
        if entry.role ~= "all" and not roles[entry.role] then
            Problem(entry.line, string.format("unknown role \"%s\"", entry.role))
        end
        if not ON_KEYBOARD[entry.key] then
            Problem(entry.line, string.format("\"%s\" isn't a key Playbook draws", entry.key))
        elseif info and InList(info.move, entry.key) then
            Problem(entry.line, string.format("%s is for moving in plan \"%s\"", entry.key, entry.plan))
        elseif info and entry.role ~= "all" and not InList(info.bar, entry.key) then
            Problem(entry.line, string.format("%s isn't on the main bar, which is the only bar that changes "
                .. "with the role; use role all", entry.key))
        end
        for _, race in ipairs(entry.races) do
            if not data.races[race] then
                Problem(entry.line, string.format("unknown race \"%s\"", race))
            end
        end
        if entry.kind == "macro" then
            if not macroKeys[class .. "/" .. entry.name] then
                Problem(entry.line, string.format("no %s macro \"%s\" (classes/%s/%s.macro)", class, entry.name,
                    class, entry.name))
            end
            if entry.how then
                Problem(entry.line, "a macro's how is its about: line; leave how empty")
            end
        elseif entry.kind == "spell" then
            if not M.AllowedSpells(class, entry.races, data)[entry.name:lower()] then
                Problem(entry.line, string.format("\"%s\" isn't a %s spell, or an active racial of every race "
                    .. "listed", entry.name, class))
            end
            if not entry.how then
                Problem(entry.line, "a spell needs how: one sentence on when to press it")
            elseif M.Letters(entry.how) > 140 then
                Problem(entry.line, "how is one short sentence (140 letters at most)")
            end
        else
            Problem(entry.line, string.format("kind is macro or spell, not \"%s\"", entry.kind))
        end
        if #problems == before then
            -- A build's own row and a usual row are never in one plan together when they
            -- clash (the build's row replaces it): M.CheckKeyBuilds checks each build's keys.
            local found = Clash(placed, entry, function(other)
                return other.builds == nil and entry.builds == nil
            end)
            if found then
                Problem(entry.line, found)
            end
            placed[#placed + 1] = entry
        end
    end
    return problems
end

--- Whether a list holds a value.
-- @param list values
-- @param value the value
-- @return true when it does
local function Has(list, value)
    for _, item in ipairs(list or {}) do
        if item == value then
            return true
        end
    end
    return false
end

--- A key plan as one talent build sees it: the build's own key rows, and the usual rows they
-- don't replace (a build's row replaces the usual row on its key, in its roles and races).
-- Playbook works the same out in R.KeyPlanForBuild.
-- @param plan from M.ParseKeyPlan
-- @param slug a talent build slug, or nil for the usual rows only
-- @return a plan like the one given, keys narrowed to that build
function M.KeyPlanForBuild(plan, slug)
    local own = {}
    for _, entry in ipairs(plan.keys) do
        if entry.builds and Has(entry.builds, slug) then
            own[#own + 1] = entry
        end
    end
    local keys = {}
    for _, entry in ipairs(plan.keys) do
        if entry.builds then
            if Has(entry.builds, slug) then
                keys[#keys + 1] = entry
            end
        else
            local replaced = false
            for _, other in ipairs(own) do
                if other.plan == entry.plan and other.key == entry.key and RacesMeet(other.races, entry.races)
                    and (other.role == entry.role or other.role == "all" or entry.role == "all") then
                    replaced = true
                end
            end
            if not replaced then
                keys[#keys + 1] = entry
            end
        end
    end
    local copy = {}
    for field, value in pairs(plan) do
        copy[field] = value
    end
    copy.keys = keys
    return copy
end

--- Check the key rows for some talent builds against the class's talent plan: each names a
-- build it has, and each build's keys (its own rows and the usual ones left) don't clash. A
-- talent's spell on a key needs the build to take that talent.
-- @param plan from M.ParseKeyPlan, already checked by M.CheckKeyPlan
-- @param talentPlan the class's checked talent plan (with talentNames, from M.TalentPlans), or nil
-- @param macros the class's checked macros, or nil: a talent a keyed macro casts counts too
-- @return a list of problems ("line N: ...")
function M.CheckKeyBuilds(plan, talentPlan, macros)
    local talentNames = (talentPlan or {}).talentNames or {}
    -- The spells each of the class's macros casts, by file name, for a keyed macro's talents.
    local macroSpells = {}
    for _, macro in ipairs(macros or {}) do
        local names = {}
        for name in pairs(macro.spells or {}) do
            names[name] = true
        end
        for _, step in ipairs(macro.steps or {}) do
            for name in pairs(step.spells or {}) do
                names[name] = true
            end
        end
        macroSpells[(macro.key or ""):match("[^/]+$") or ""] = names
    end
    local problems, seen = {}, {}
    local function Problem(line, text)
        local message = string.format("line %d: %s", line, text)
        if not seen[message] then
            seen[message] = true
            problems[#problems + 1] = message
        end
    end
    local builds = (talentPlan or {}).builds or {}
    local known = {}
    for _, build in ipairs(builds) do
        known[build.slug] = true
    end
    for _, entry in ipairs(plan.keys) do
        for _, slug in ipairs(entry.builds or {}) do
            if not known[slug] then
                Problem(entry.line, string.format("the talent plan has no build %s", slug))
            elseif slug == builds[1].slug then
                -- The first build's keys are the usual rows, so its saved edits stay where they are.
                Problem(entry.line, string.format("%s is the first build, whose keys are the rows with no builds",
                    slug))
            end
        end
    end
    for _, build in ipairs(builds) do
        local taken = {}
        for _, step in ipairs(build.steps) do
            taken[step.talent.name] = true
        end
        local placed = {}
        for _, entry in ipairs(M.KeyPlanForBuild(plan, build.slug).keys) do
            local found = Clash(placed, entry, function() return true end)
            if found then
                Problem(entry.line, string.format("%s, in the %s build", found, build.slug))
            end
            placed[#placed + 1] = entry
            if entry.kind == "spell" and talentNames[entry.name] and not taken[entry.name] then
                Problem(entry.line, string.format("%s is a talent the %s build doesn't take; give that build "
                    .. "its own row for %s", entry.name, build.slug, entry.key))
            elseif entry.kind == "macro" then
                local names = {}
                for name in pairs(macroSpells[entry.name] or {}) do
                    if talentNames[name] and not taken[name] then
                        names[#names + 1] = name
                    end
                end
                table.sort(names)
                for _, name in ipairs(names) do
                    Problem(entry.line, string.format("macro %s casts %s, a talent the %s build doesn't take; give "
                        .. "that build its own row for %s", entry.name, name, build.slug, entry.key))
                end
            end
        end
    end
    return problems
end

--- The level each key plan entry is usable from: its macro's level, or its spell's learn level
-- (a racial: 1; a talent: nil).
-- @param plan from M.ParseKeyPlan (already checked)
-- @param class the class slug
-- @param macroKeys macro key -> level
-- @param data the lookup tables
-- @return list of levels, one per plan.keys entry
function M.KeyLevels(plan, class, macroKeys, data)
    local levels = {}
    for i, entry in ipairs(plan.keys) do
        if entry.kind == "macro" then
            levels[i] = macroKeys[class .. "/" .. entry.name]
        else
            local spell = M.AllowedSpells(class, entry.races, data)[entry.name:lower()]
            levels[i] = spell.how == "racial" and 1 or spell.level
        end
    end
    return levels
end

--- The class page's Key plan section: per plan, a table of keys (easiest first) by role, then
-- how to use the spells (macros explain themselves below).
-- @param plan from M.ParseKeyPlan (already checked)
-- @param class the class slug
-- @param data the lookup tables
-- @param names macro file slug -> macro name, for links
-- @param levels M.KeyLevels list, or nil (then no levels are shown)
-- @param talents the class's checked talent plan, or nil: names the builds with keys of their own
-- @return the section's text, ending in a newline
function M.KeyPlanSection(plan, class, data, names, levels, talents)
    local out = {}
    local roleLabels = {}
    for _, role in ipairs(plan.roles) do
        roleLabels[role.slug] = role.label
    end
    -- A key's cell: the spell, or a link to the macro, with its races and level.
    local function EntryText(entry, level)
        local text = entry.name
        if entry.kind == "macro" then
            local name = names[entry.name] or entry.name
            text = string.format("[%s](#%s)", name, M.Anchor(name))
        end
        if #entry.races > 0 then
            text = text .. " (" .. RaceNames(entry.races, data) .. ")"
        end
        if level and level > 1 then
            text = string.format("%s, level %d", text, level)
        end
        return text
    end
    for _, info in ipairs(plan.plans) do
        out[#out + 1] = "## Key plan: " .. info.label
        out[#out + 1] = ""
        local stances, pages = false, false
        for _, role in ipairs(plan.roles) do
            stances, pages = stances or role.stance > 0, pages or role.page > 0
        end
        local switch = " are on the main action bar. "
        if stances then
            switch = " are on the main action bar, which changes with the stance; the others stay the same. "
        elseif pages then
            switch = " are on the main action bar: turn its page (the arrows by the bar) to change role; the others "
                .. "stay the same. "
        end
        out[#out + 1] = "Keys easiest to press first. Keys " .. table.concat(info.bar or {}, ", ") .. switch
            .. "Playbook (the addon) shows this plan on a keyboard, and you can change it there."
        out[#out + 1] = ""
        local header, rule = { "Key" }, { "---" }
        for _, role in ipairs(plan.roles) do
            header[#header + 1] = role.label
            rule[#rule + 1] = "---"
        end
        out[#out + 1] = "| " .. table.concat(header, " | ") .. " |"
        out[#out + 1] = "| " .. table.concat(rule, " | ") .. " |"
        local keys, listed = {}, {}
        for _, key in ipairs(info.ease or {}) do
            keys[#keys + 1], listed[key] = key, true
        end
        for _, entry in ipairs(plan.keys) do
            if entry.plan == info.slug and not listed[entry.key] then
                keys[#keys + 1], listed[entry.key] = entry.key, true
            end
        end
        local hows = {}
        for _, key in ipairs(keys) do
            local cells = { key }
            for _, role in ipairs(plan.roles) do
                local parts = {}
                for i, entry in ipairs(plan.keys) do
                    if entry.plan == info.slug and entry.key == key and not entry.builds
                        and (entry.role == role.slug or entry.role == "all") then
                        parts[#parts + 1] = EntryText(entry, levels and levels[i])
                    end
                end
                cells[#cells + 1] = #parts > 0 and table.concat(parts, ", ") or "Free"
            end
            out[#out + 1] = "| " .. table.concat(cells, " | ") .. " |"
            for _, entry in ipairs(plan.keys) do
                if entry.plan == info.slug and entry.key == key and entry.how and not entry.builds
                    and not hows[entry.name] then
                    hows[entry.name] = true
                    hows[#hows + 1] = string.format("- **%s** (%s): %s", entry.name, key, entry.how)
                end
            end
        end
        out[#out + 1] = ""
        for _, line in ipairs(hows) do
            out[#out + 1] = line
        end
        out[#out + 1] = ""
        -- Builds with keys of their own: the keys that change, in the build's order.
        for _, build in ipairs((talents or {}).builds or {}) do
            local rows = {}
            for i, entry in ipairs(plan.keys) do
                if entry.plan == info.slug and Has(entry.builds, build.slug) then
                    local role = entry.role == "all" and "" or (" (" .. (roleLabels[entry.role] or entry.role) .. ")")
                    local text = string.format("- %s%s: %s", entry.key, role, EntryText(entry, levels and levels[i]))
                    if entry.how then
                        text = text .. ". " .. entry.how
                    end
                    rows[#rows + 1] = text
                end
            end
            if #rows > 0 then
                out[#out + 1] = string.format("**%s:** these keys change; the rest stay as above.", build.label)
                out[#out + 1] = ""
                for _, line in ipairs(rows) do
                    out[#out + 1] = line
                end
                out[#out + 1] = ""
            end
        end
    end
    return table.concat(out, "\n")
end

--- Check every macro, and that names are unique within a class.
-- @param entries list of { path, macro, problems } (problems from ParseMacro)
-- @param data the lookup tables
-- @return a list of "path: problem" strings
-- @return macrosByClass, for the pages (only macros with no problems)
function M.CheckAll(entries, data)
    local report, byClass, seen, buttons = {}, {}, {}, {}
    for _, entry in ipairs(entries) do
        local problems = {}
        for _, problem in ipairs(entry.problems) do
            problems[#problems + 1] = problem
        end
        if #problems == 0 then
            local macroProblems, spells = M.CheckMacro(entry.macro, entry.path, data)
            for _, problem in ipairs(macroProblems) do
                problems[#problems + 1] = problem
            end
            -- Kept for Playbook's data: the file's id and the spells it names.
            entry.macro.key = entry.path:match("^classes/(.+)%.macro$")
            entry.macro.spells = spells
        end
        local class, name = entry.macro.fields.class, entry.macro.fields.name
        if class and name then
            local key = class .. "\0" .. name:lower()
            if seen[key] then
                problems[#problems + 1] = string.format("another %s macro is also named \"%s\" (%s)",
                    class, name, seen[key])
            end
            seen[key] = seen[key] or entry.path
        end
        local button = entry.macro.fields.button
        if class and button then
            -- One character gets its class's macros and the group ones, so an in-game name is
            -- unique across both.
            -- buttons[lower] lists earlier macros with that name in file order, so the message
            -- always names the first one that clashes.
            local lower = button:lower()
            for _, earlier in ipairs(buttons[lower] or {}) do
                if class == M.ANY or earlier.class == class or earlier.class == M.ANY then
                    problems[#problems + 1] = string.format("\"%s\" is also the in-game name of %s", button,
                        earlier.path)
                    break
                end
            end
            buttons[lower] = buttons[lower] or {}
            table.insert(buttons[lower], { class = class, path = entry.path })
        end
        for _, problem in ipairs(problems) do
            report[#report + 1] = entry.path .. ": " .. problem
        end
        if #problems == 0 then
            byClass[class] = byClass[class] or {}
            table.insert(byClass[class], entry.macro)
        end
    end
    return report, byClass
end

-- Talent plans ------------------------------------------------------------------------------

-- The most talent points a character can have, the points a tree needs spent in it for each row
-- before that row opens (in Forever's talent data, a row's required points are 5 times its
-- number from 0), and the most ranks a talent has.
M.MAX_TALENT_POINTS, M.POINTS_PER_ROW, M.MAX_TALENT_RANKS = 51, 5, 5

--- Data lines with their line numbers: blank lines and # comments skipped, fields split on "|".
-- @param text the file's text
-- @return list of { fields, line }
local function NumberedRows(text)
    local rows, number = {}, 0
    for line in (text:gsub("\r\n", "\n") .. "\n"):gmatch("(.-)\n") do
        number = number + 1
        if line:match("%S") and not line:match("^%s*#") then
            local fields = {}
            for field in (line .. "|"):gmatch("(.-)|") do
                fields[#fields + 1] = Trim(field)
            end
            rows[#rows + 1] = { fields = fields, line = number }
        end
    end
    return rows
end

--- A problem recorder that puts the line number first.
-- @param problems the list to add to
-- @return function(line, format, ...)
local function LineProblems(problems)
    return function(line, format, ...)
        problems[#problems + 1] = string.format("line %d: " .. format, line, ...)
    end
end

--- Read a class's talent trees (data/talents/<class>.txt). Each row is
-- talent|tree|row|column|ranks|spell ID|icon|name|needs, where needs is "Talent:ranks" or empty.
-- @param text the file's text
-- @param classInfo the class from data.classes (its treeSet names the trees)
-- @return trees { list, byName = lower name -> talent }; a talent is { tree, treeName, row, col,
--   max, spell, icon, name, needs = { name, ranks } or nil, line }
-- @return a list of problems
function M.ParseTalentTrees(text, classInfo)
    local trees, problems = { list = {}, byName = {} }, {}
    local Problem = LineProblems(problems)
    for _, row in ipairs(NumberedRows(text)) do
        local f, line = row.fields, row.line
        local tree = #f == 9 and classInfo.treeSet[f[2]]
        local spot, col, max, spell = tonumber(f[3] or ""), tonumber(f[4] or ""), tonumber(f[5] or ""),
            tonumber(f[6] or "")
        local needName, needRanks = (f[9] or ""):match("^(.-):(%d+)$")
        if f[1] ~= "talent" or #f ~= 9 then
            Problem(line, "a row is talent|tree|row|column|ranks|spell ID|icon|name|needs")
        elseif not tree then
            Problem(line, "\"%s\" isn't one of this class's trees", f[2])
        elseif not (spot and col and max and spell) or max < 1 or max > M.MAX_TALENT_RANKS then
            Problem(line, "row, column, ranks (1 to %d) and spell ID are numbers", M.MAX_TALENT_RANKS)
        elseif f[7] == "" or f[8] == "" then
            Problem(line, "a talent needs an icon and a name")
        elseif trees.byName[f[8]:lower()] then
            Problem(line, "\"%s\" is listed twice", f[8])
        elseif f[9] ~= "" and not needName then
            Problem(line, "needs is Talent:ranks, or empty")
        else
            local talent = { tree = tree.slug, treeName = tree.name, row = spot, col = col, max = max, spell = spell,
                icon = f[7], name = f[8], line = line,
                needs = needName and { name = needName, ranks = tonumber(needRanks) } or nil }
            trees.list[#trees.list + 1] = talent
            trees.byName[talent.name:lower()] = talent
        end
    end
    -- What a talent needs is an earlier talent of its own tree, at no more ranks than it has.
    for _, talent in ipairs(trees.list) do
        local need = talent.needs and trees.byName[talent.needs.name:lower()]
        if need and need ~= talent and need.tree == talent.tree and need.row <= talent.row
            and talent.needs.ranks <= need.max then
            talent.needs.name = need.name
        elseif talent.needs then
            Problem(talent.line, "it needs \"%s\", which isn't another talent of its tree, in its row or above, "
                .. "with that many ranks", talent.needs.name)
        end
    end
    return trees, problems
end

--- Read a class's talents.txt: build|slug|label rows, then step|build|talent|rank|why rows in the
-- order the points are spent. A step raises one talent to that rank.
-- @param text the file's text
-- @return plan { builds = { { slug, label, line, steps = { { name, rank, why, line } } } } }
-- @return a list of problems
function M.ParseTalentPlan(text)
    local plan, problems, bySlug = { builds = {} }, {}, {}
    local Problem = LineProblems(problems)
    for _, row in ipairs(NumberedRows(text)) do
        local f, line = row.fields, row.line
        if f[1] == "build" and #f == 3 then
            if not f[2]:match("^[a-z][a-z0-9-]*$") or f[3] == "" then
                Problem(line, "a build has a lower-case slug and a label")
            elseif bySlug[f[2]] then
                Problem(line, "another build is also \"%s\"", f[2])
            else
                bySlug[f[2]] = { slug = f[2], label = f[3], line = line, steps = {} }
                plan.builds[#plan.builds + 1] = bySlug[f[2]]
            end
        elseif f[1] == "step" and #f == 5 then
            local build = bySlug[f[2]]
            if build then
                build.steps[#build.steps + 1] = { name = f[3], rank = tonumber(f[4]), why = f[5], line = line }
            else
                Problem(line, "no build \"%s\" above this step", f[2])
            end
        else
            Problem(line, "rows are build|slug|label and step|build|talent|rank|why")
        end
    end
    if #plan.builds == 0 and #problems == 0 then
        problems[1] = "no build rows"
    end
    return plan, problems
end

--- Check one step against the build so far.
-- @param step a plan step
-- @param talent its talent, or nil
-- @param ranks talent name -> rank in the build so far
-- @param spent tree slug -> points in the build so far
-- @return a problem's format and values, or nil when the step is fine
local function StepProblem(step, talent, ranks, spent)
    local have = talent and ranks[talent.name] or 0
    if not talent then
        return "no talent \"%s\" in this class's trees", step.name
    elseif not step.rank or step.rank % 1 ~= 0 or step.rank <= have or step.rank > talent.max then
        return "%s's rank is a whole number above %d, at most %d", talent.name, have, talent.max
    elseif (spent[talent.tree] or 0) < talent.row * M.POINTS_PER_ROW then
        return "%s needs %d points in %s first; the plan has %d there", talent.name,
            talent.row * M.POINTS_PER_ROW, talent.treeName, spent[talent.tree] or 0
    elseif talent.needs and (ranks[talent.needs.name] or 0) < talent.needs.ranks then
        return "%s needs %s at rank %d first", talent.name, talent.needs.name, talent.needs.ranks
    elseif step.why == "" or M.Letters(step.why) > 140 then
        return "why is one short sentence (140 letters at most)"
    end
end

--- Check a talent plan against the class's trees: every point is one the game would take when
-- it's spent (its tree has the points its row needs, and the talent it needs is there first), no
-- talent goes past its ranks, and a build spends at most M.MAX_TALENT_POINTS. Each good step gets
-- its talent, from (its rank before) and first (the number of its first point in the build).
-- @param plan from M.ParseTalentPlan
-- @param trees from M.ParseTalentTrees
-- @return a list of problems
function M.CheckTalentPlan(plan, trees)
    local problems = {}
    local Problem = LineProblems(problems)
    for _, build in ipairs(plan.builds) do
        local ranks, spent, total = {}, {}, 0
        if #build.steps == 0 then
            Problem(build.line, "build \"%s\" has no steps", build.slug)
        end
        for _, step in ipairs(build.steps) do
            local talent = trees.byName[step.name:lower()]
            local bad = { StepProblem(step, talent, ranks, spent) }
            if #bad > 0 then
                Problem(step.line, unpack(bad))
            else
                local from = ranks[talent.name] or 0
                step.talent, step.from, step.first = talent, from, total + 1
                ranks[talent.name] = step.rank
                spent[talent.tree] = (spent[talent.tree] or 0) + step.rank - from
                total = total + step.rank - from
                if total > M.MAX_TALENT_POINTS then
                    Problem(step.line, "the build passes %d points", M.MAX_TALENT_POINTS)
                end
            end
        end
    end
    return problems
end

--- How many points a step adds: "+2".
-- @param step a checked step
-- @return the text
function M.StepAdd(step)
    return "+" .. (step.rank - step.from)
end

--- The total talent points spent once a step is done (its last point's number).
-- @param step a checked step
-- @return the number
function M.StepTotal(step)
    return step.first + step.rank - step.from - 1
end

--- The class page's talent section: each build as a table of steps.
-- @param plan a checked talent plan
-- @return markdown text
function M.TalentSection(plan)
    local out = { "## Talent plan", "",
        "Spend your talent points in this order. Playbook's Talents screen shows the same list in game, "
            .. "ticks the talents you've done and opens at your next one, with the game's own tooltip for each "
            .. "talent. Add is how many points to put in that talent; "
            .. "Total is how many you've spent once it's done.", "" }
    for _, build in ipairs(plan.builds) do
        out[#out + 1] = "### " .. build.label
        out[#out + 1] = ""
        out[#out + 1] = "| Add | Talent | Total | Tree | Why |"
        out[#out + 1] = "| --- | --- | --- | --- | --- |"
        for _, step in ipairs(build.steps) do
            out[#out + 1] = string.format("| %s | %s %d/%d | %d | %s | %s |", M.StepAdd(step), step.talent.name,
                step.rank, step.talent.max, M.StepTotal(step), step.talent.treeName, step.why)
        end
        out[#out + 1] = ""
    end
    return table.concat(out, "\n")
end

-- Trainer lists ------------------------------------------------------------------------------

-- A trainer verdict: buy every rank, or leave the spell.
M.TRAINER_VERDICTS = { train = true, skip = true }

-- What Playbook shows for rank 1 of a spell the trainer doesn't sell (data/spells how learned).
local FIRST_RANK_HOW = { default = "start", quest = "quest", book = "book", other = "other" }

-- The class page's note for such a rank 1, after its level.
local FIRST_RANK_NOTE = { start = "you start with it", quest = "class quest", book = "book",
    other = "not from the trainer" }

--- Read a class's trainer data (data/trainer/<class>.txt): rank|name|rank|level|spell ID|icon
-- rows. A spell's ranks count up by one, never at a lower level (two can share a level).
-- @param text the file's text
-- @return ranks { list (file order), byName = lower name -> list of its ranks }; a rank is
--   { name, rank, level, spell, icon, line }
-- @return a list of problems
function M.ParseTrainerRanks(text)
    local ranks, problems = { list = {}, byName = {} }, {}
    local Problem = LineProblems(problems)
    for _, row in ipairs(NumberedRows(text)) do
        local f, line = row.fields, row.line
        local rank, level, spell = tonumber(f[3] or ""), tonumber(f[4] or ""), tonumber(f[5] or "")
        if f[1] ~= "rank" or #f ~= 6 then
            Problem(line, "a row is rank|name|rank|level|spell ID|icon")
        elseif not (rank and level and spell) or f[2] == "" or f[6] == "" then
            Problem(line, "rank, level and spell ID are numbers, and a rank needs a name and an icon")
        else
            local list = ranks.byName[f[2]:lower()] or {}
            local last = list[#list]
            if last and (rank ~= last.rank + 1 or level < last.level) then
                Problem(line, "%s rank %d comes after rank %d at level %d: ranks count up by one, never at a lower level",
                    f[2], rank, last.rank, last.level)
            end
            local entry = { name = f[2], rank = rank, level = level, spell = spell, icon = f[6], line = line }
            list[#list + 1] = entry
            ranks.byName[f[2]:lower()] = list
            ranks.list[#ranks.list + 1] = entry
        end
    end
    return ranks, problems
end

--- Read a class's trainer.txt: spell|name|train or skip|why rows, one per spell.
-- @param text the file's text
-- @return plan { list, byName = lower name -> { name, verdict, why, line } }
-- @return a list of problems
function M.ParseTrainerPlan(text)
    local plan, problems = { list = {}, byName = {} }, {}
    local Problem = LineProblems(problems)
    local alts, altBuilds = {}, {} -- lower name -> rows for some builds; lower name -> build -> true
    for _, row in ipairs(NumberedRows(text)) do
        local f, line = row.fields, row.line
        if f[1] ~= "spell" or not (#f == 4 or (#f == 5 and #Split(f[5], ",") > 0)) then
            Problem(line, "a row is spell|name|train or skip|why, then |builds when it's only for some builds")
        elseif not M.TRAINER_VERDICTS[f[3]] then
            Problem(line, "%s: the verdict is train or skip", f[2])
        elseif f[4] == "" or M.Letters(f[4]) > 140 then
            Problem(line, "%s: why is one short sentence (140 letters at most)", f[2])
        elseif f[5] then
            -- A verdict for some talent builds only, in place of the spell's usual row.
            local lower, builds, taken = f[2]:lower(), Split(f[5], ","), nil
            altBuilds[lower] = altBuilds[lower] or {}
            for _, build in ipairs(builds) do
                taken = taken or (altBuilds[lower][build] and build)
                altBuilds[lower][build] = true
            end
            if taken then
                Problem(line, "%s has a row for %s already", f[2], taken)
            else
                alts[lower] = alts[lower] or {}
                alts[lower][#alts[lower] + 1] = { name = f[2], builds = builds, verdict = f[3], why = f[4], line = line }
            end
        elseif plan.byName[f[2]:lower()] then
            Problem(line, "%s has a row already", f[2])
        else
            local entry = { name = f[2], verdict = f[3], why = f[4], line = line, alt = {} }
            plan.list[#plan.list + 1] = entry
            plan.byName[f[2]:lower()] = entry
        end
    end
    for lower, list in pairs(alts) do
        local entry = plan.byName[lower]
        if entry then
            entry.alt = list
        else
            Problem(list[1].line, "%s: a row for some builds needs a row for the rest", list[1].name)
        end
    end
    if #plan.list == 0 and #problems == 0 then
        problems[1] = "no spell rows"
    end
    return plan, problems
end

--- Where a spell is used, for the trainer check: in any key plan or macro, or with uses per
-- build, only in the builds not skipped.
-- @param uses lower spell name -> places, or nil
-- @param usesByBuild build slug -> uses, or nil
-- @param lower the spell's lower-case name
-- @param skip build slug -> true for builds that don't count here
-- @return "place, place" (with "(build)" after a build's places), or nil when it isn't used
local function UsedBy(uses, usesByBuild, lower, skip)
    if not usesByBuild then
        return uses and uses[lower] and table.concat(uses[lower], ", ") or nil
    end
    local slugs = {}
    for slug in pairs(usesByBuild) do
        slugs[#slugs + 1] = slug
    end
    table.sort(slugs)
    local found = {}
    for _, slug in ipairs(slugs) do
        local places = usesByBuild[slug][lower]
        if places and not skip[slug] then
            found[#found + 1] = table.concat(places, ", ") .. " (" .. slug .. ")"
        end
    end
    return #found > 0 and table.concat(found, "; ") or nil
end

--- Check a trainer plan and make its rows: every spell the trainer teaches has a verdict, every
-- verdict is for a spell it teaches, a spell the class's keys or macros use is "train", and rank 1
-- is taught at the level data/spells gives (a talent's spell starts at rank 2, the talent being
-- rank 1).
-- @param plan from M.ParseTrainerPlan
-- @param ranks from M.ParseTrainerRanks
-- @param spells the class's data.spells (lower name -> { name, level, how })
-- @param uses lower spell name -> list of where it's used ("Key 3", "Solo Main"), or nil
-- @param builds set of the class's talent build slugs (slug -> true), or nil when it has none
-- @param usesByBuild build slug -> uses like the one above, or nil: then a spell is "train" in a
--   build when that build uses it (a key plan row for other builds doesn't count)
-- @param firstBuild the talent plan's first build's slug, or nil: with usesByBuild, a row's uses
--   is that build's, and usesFor holds each other build's where it differs
-- @return rows in level order: { level, name, rank, spell, icon, how, talent, uses, why, alt }; how is
--   train, skip, start, quest, book or other; alt is build slug -> { how, verdict, why } for a build
--   with a row of its own (verdict is its train or skip)
-- @return a list of problems in the plan (trainer.txt)
-- @return a list of problems in the trainer data (data/trainer/<class>.txt)
function M.CheckTrainer(plan, ranks, spells, uses, builds, usesByBuild, firstBuild)
    local problems, dataProblems, rows, good = {}, {}, {}, {}
    local Problem, DataProblem = LineProblems(problems), LineProblems(dataProblems)
    -- One check per spell, on its first rank.
    for lower, list in pairs(ranks.byName) do
        local first, spell, verdict = list[1], spells[lower], plan.byName[lower]
        local talent = spell ~= nil and spell.how == "talent"
        local bad = true
        if not spell then
            DataProblem(first.line, "%s isn't in this class's data/spells file", first.name)
        elseif first.rank ~= (talent and 2 or 1) then
            DataProblem(first.line, "%s starts at rank %d; a talent's spell starts at 2, others at 1", first.name,
                first.rank)
        elseif not talent and first.level ~= spell.level then
            DataProblem(first.line, "%s rank 1 is level %d here and level %s in data/spells", first.name,
                first.level, tostring(spell.level))
        elseif not verdict then
            -- The missing row has no line of its own: it sorts last.
            problems[#problems + 1] = string.format("%s has no row; the trainer teaches it", first.name)
        else
            bad = false
            -- The usual row counts for every build without a row of its own.
            local own = {}
            for _, alt in ipairs(verdict.alt or {}) do
                for _, build in ipairs(alt.builds) do
                    own[build] = true
                end
            end
            local where = UsedBy(uses, usesByBuild, lower, own)
            if verdict.verdict ~= "train" and where then
                Problem(verdict.line, "%s is used (%s), so it's train", first.name, where)
                bad = true
            end
        end
        for _, alt in ipairs(verdict and verdict.alt or {}) do
            for _, build in ipairs(alt.builds) do
                if not (builds and builds[build]) then
                    Problem(alt.line, "%s: the talent plan has no build %s", first.name, build)
                    bad = true
                end
            end
            local others = {}
            for slug in pairs(usesByBuild or {}) do
                others[slug] = not Has(alt.builds, slug)
            end
            local where = UsedBy(uses, usesByBuild, lower, others)
            if alt.verdict ~= "train" and where then
                Problem(alt.line, "%s is used (%s), so it's train", first.name, where)
                bad = true
            end
        end
        good[lower] = not bad and { spell = spell, verdict = verdict, talent = talent } or nil
    end
    for _, verdict in ipairs(plan.list) do
        if not ranks.byName[verdict.name:lower()] then
            Problem(verdict.line, "the trainer data has no %s", verdict.name)
        end
    end
    for _, entry in ipairs(ranks.list) do
        local lower = entry.name:lower()
        local info = good[lower]
        if info then
            local first = entry.rank == 1 and FIRST_RANK_HOW[info.spell.how]
            local alt = {}
            for _, row in ipairs(info.verdict.alt) do
                for _, build in ipairs(row.builds) do
                    alt[build] = { how = first or row.verdict, verdict = row.verdict, why = row.why }
                end
            end
            local text, usesFor = uses and uses[lower] and table.concat(uses[lower], ", ") or "", nil
            if usesByBuild and firstBuild then
                local function For(slug)
                    local places = (usesByBuild[slug] or {})[lower]
                    return places and table.concat(places, ", ") or ""
                end
                text = For(firstBuild)
                for slug in pairs(usesByBuild) do
                    if For(slug) ~= text then
                        usesFor = usesFor or {}
                        usesFor[slug] = For(slug)
                    end
                end
            end
            rows[#rows + 1] = { level = entry.level, name = entry.name, rank = entry.rank, spell = entry.spell,
                icon = entry.icon, how = first or info.verdict.verdict,
                talent = info.talent, uses = text, usesFor = usesFor, why = info.verdict.why, alt = alt }
        end
    end
    table.sort(rows, function(a, b)
        if a.level ~= b.level then
            return a.level < b.level
        end
        return a.spell < b.spell
    end)
    -- pairs() has no order: list problems by line number, those with none last, by text.
    local function ByLine(a, b)
        local lineA, lineB = tonumber(a:match("^line (%d+)")) or math.huge, tonumber(b:match("^line (%d+)")) or math.huge
        if lineA ~= lineB then
            return lineA < lineB
        end
        return a < b
    end
    table.sort(problems, ByLine)
    table.sort(dataProblems, ByLine)
    return rows, problems, dataProblems
end

--- The macros a key plan puts on a key, for every talent build or only some.
-- @param keyPlan a checked key plan, or nil
-- @return set of macro file names (without the class folder)
function M.KeyedMacros(keyPlan)
    local keyed = {}
    for _, key in ipairs(keyPlan and keyPlan.keys or {}) do
        if key.kind == "macro" then
            keyed[key.name] = true
        end
    end
    return keyed
end

--- Where a class's spells are used: each key of its key plans that holds the spell or a macro
-- with it ("Key 3", "Key 5 (Rage Dump)"), and each macro with it that's on no key (by in-game name).
-- @param keyPlan a checked key plan, or nil
-- @param macros the class's checked macros (each with key, fields.button, spells and steps)
-- @param planKeyed for one build's keys: the macros the whole plan has on a key (M.KeyedMacros); one
--   this build has on no key isn't used by it. nil counts every macro on no key
-- @return lower spell name -> list of places, keys first
function M.SpellUses(keyPlan, macros, planKeyed)
    local found = {}
    local function Add(name, place)
        local lower = name:lower()
        found[lower] = found[lower] or {}
        found[lower][place] = true
    end
    local byFile, keyed = {}, {}
    for _, macro in ipairs(macros or {}) do
        local names = {}
        for name in pairs(macro.spells or {}) do
            names[name] = true
        end
        for _, step in ipairs(macro.steps or {}) do
            for name in pairs(step.spells or {}) do
                names[name] = true
            end
        end
        byFile[(macro.key or ""):match("[^/]+$") or ""] = { names = names,
            button = macro.fields.button or macro.fields.name }
    end
    -- Usual keys first, then keys for some talent builds (each build's own uses are worked out
    -- from M.KeyPlanForBuild); one on the same key as a usual row for the same ability adds nothing.
    local usual = {}
    for _, pass in ipairs({ false, true }) do
        for _, key in ipairs(keyPlan and keyPlan.keys or {}) do
            local macro = key.kind == "macro" and byFile[key.name]
            local id = key.key .. "\0" .. key.kind .. "\0" .. key.name
            if (key.builds ~= nil) == pass and not (pass and usual[id]) then
                usual[id] = not pass or nil
                if key.kind == "spell" then
                    Add(key.name, "Key " .. key.key)
                elseif macro then
                    keyed[key.name] = true
                    for name in pairs(macro.names) do
                        Add(name, string.format("Key %s (%s)", key.key, macro.button))
                    end
                end
            end
        end
    end
    for file, macro in pairs(byFile) do
        if not keyed[file] and not (planKeyed and planKeyed[file]) then
            for name in pairs(macro.names) do
                Add(name, macro.button)
            end
        end
    end
    local uses = {}
    for lower, places in pairs(found) do
        local list = {}
        for place in pairs(places) do
            list[#list + 1] = place
        end
        table.sort(list, function(a, b)
            local aKey, bKey = a:match("^Key ") ~= nil, b:match("^Key ") ~= nil
            if aKey ~= bKey then
                return aKey
            end
            return a < b
        end)
        uses[lower] = list
    end
    return uses
end

--- A build's short name for the trainer table: its label up to the comma. A second build of the same
-- tree (slug "<tree>-<job>") adds its job, so "Arms" and "Arms (group)" can be told apart.
-- @param build { slug, label }
-- @param builds every build of the class
-- @return the short name
local function ShortBuildName(build, builds)
    local name = build.label:match("^[^,]+")
    for _, other in ipairs(builds) do
        local prefix = other.slug .. "-"
        if other.label:match("^[^,]+") == name and build.slug:sub(1, #prefix) == prefix then
            return string.format("%s (%s)", name, build.slug:sub(#prefix + 1))
        end
    end
    return name
end

--- The class page's trainer section: one row per spell, with the levels of its ranks.
-- @param rows from M.CheckTrainer
-- @param builds the class's talent builds ({ slug, label }), or nil; a build's own verdict is named
--   by its label up to the first comma
-- @return markdown text
function M.TrainerSection(rows, builds)
    local out = { "## Trainer", "",
        "What to buy from your class trainer. Train buys every rank; skip leaves the spell. Playbook's Trainer "
            .. "screen shows the same list in game by level, starting at yours.", "",
        "| Spell | Levels | Buy? | Used by | Why |", "| --- | --- | --- | --- | --- |" }
    local order, bySpell = {}, {}
    for _, row in ipairs(rows) do
        local spell = bySpell[row.name]
        if not spell then
            spell = { row = row, levels = {} }
            bySpell[row.name] = spell
            order[#order + 1] = spell
        end
        local level = tostring(row.level)
        if FIRST_RANK_NOTE[row.how] then
            level = level .. " (" .. FIRST_RANK_NOTE[row.how] .. ")"
        end
        spell.levels[#spell.levels + 1] = level
        if row.how == "train" or row.how == "skip" then
            spell.verdict = row.how
        end
    end
    local function Word(how)
        return how == "train" and "Train" or "Skip"
    end
    for _, spell in ipairs(order) do
        local row = spell.row
        local verdict = spell.verdict and Word(spell.verdict) or "-"
        local why, others, groups = row.why, {}, {}
        -- Builds with a row of their own, in the talent plan's order; builds sharing a verdict and
        -- why are named together ("Arms, Fury: Train").
        for _, build in ipairs(builds or {}) do
            local alt = (row.alt or {})[build.slug]
            if alt then
                local name, group = ShortBuildName(build, builds), nil
                for _, seen in ipairs(groups) do
                    if seen.verdict == alt.verdict and seen.why == alt.why then
                        group = seen
                    end
                end
                if group then
                    group.names[#group.names + 1] = name
                else
                    groups[#groups + 1] = { verdict = alt.verdict, why = alt.why, names = { name } }
                end
            end
        end
        for _, group in ipairs(groups) do
            local names = table.concat(group.names, ", ")
            others[#others + 1] = string.format("%s: %s", names, Word(group.verdict))
            why = string.format("%s %s: %s", why, names, group.why)
        end
        if #others > 0 then
            verdict = string.format("%s (%s)", verdict, table.concat(others, "; "))
        end
        if row.talent then
            verdict = verdict .. " (if your build takes the talent)"
        end
        -- Builds that use the spell elsewhere (their own keys), named together when they agree.
        local used, usedGroups = { row.uses ~= "" and row.uses or "-" }, {}
        for _, build in ipairs(builds or {}) do
            local text = (row.usesFor or {})[build.slug]
            if text then
                text = text ~= "" and text or "-"
                local name, group = ShortBuildName(build, builds), nil
                for _, seen in ipairs(usedGroups) do
                    if seen.text == text then
                        group = seen
                    end
                end
                if group then
                    group.names[#group.names + 1] = name
                else
                    usedGroups[#usedGroups + 1] = { text = text, names = { name } }
                end
            end
        end
        for _, group in ipairs(usedGroups) do
            used[#used + 1] = table.concat(group.names, ", ") .. ": " .. group.text
        end
        out[#out + 1] = string.format("| %s | %s | %s | %s | %s |", row.name, table.concat(spell.levels, ", "),
            verdict, table.concat(used, "; "), why)
    end
    out[#out + 1] = ""
    return table.concat(out, "\n")
end

--- Each class's trainer list (classes/<class>/trainer.txt), checked against its trainer data
-- (data/trainer/<class>.txt). Problems go on the report, named by file.
-- @param root the repo folder
-- @param read function(path) -> text or nil
-- @param data the lookup tables
-- @param usesByClass class slug -> M.SpellUses table
-- @param report the problem list to add to
-- @param talentPlans class slug -> checked talent plan, or nil: its build slugs are the ones a
--   trainer row may name
-- @param usesByBuild class slug -> build slug -> M.SpellUses table, or nil
-- @return class slug -> rows from M.CheckTrainer, for the classes with no problems
function M.TrainerLists(root, read, data, usesByClass, report, talentPlans, usesByBuild)
    local lists = {}
    for _, class in ipairs(data.classOrder) do
        local path = "classes/" .. class .. "/trainer.txt"
        local dataPath = "data/trainer/" .. class .. ".txt"
        local text = read(root .. "/" .. path)
        if text then
            local dataText = read(root .. "/" .. dataPath)
            local ranks, problems = M.ParseTrainerRanks(dataText or "")
            for _, problem in ipairs(problems) do
                report[#report + 1] = dataPath .. ": " .. problem
            end
            local plan, rows, dataProblems
            plan, problems = M.ParseTrainerPlan(text)
            if not dataText then
                problems = { "no " .. dataPath .. " to check it against" }
            elseif #problems == 0 then
                local builds = {}
                for _, build in ipairs(((talentPlans or {})[class] or {}).builds or {}) do
                    builds[build.slug] = true
                end
                local first = (((talentPlans or {})[class] or {}).builds or {})[1]
                rows, problems, dataProblems = M.CheckTrainer(plan, ranks, data.spells[class] or {},
                    usesByClass[class], builds, (usesByBuild or {})[class], first and first.slug)
                for _, problem in ipairs(dataProblems) do
                    report[#report + 1] = dataPath .. ": " .. problem
                end
                if #dataProblems > 0 then
                    problems[#problems + 1] = "fix " .. dataPath .. " first"
                end
            end
            for _, problem in ipairs(problems) do
                report[#report + 1] = path .. ": " .. problem
            end
            if #problems == 0 then
                lists[class] = rows
            end
        end
    end
    return lists
end

--- A Lua string list, for the generated file: { "a", "b" }.
-- @param list strings
-- @return the text
local function LuaList(list)
    local quoted = {}
    for _, item in ipairs(list) do
        quoted[#quoted + 1] = string.format("%q", item)
    end
    return "{ " .. table.concat(quoted, ", ") .. (#quoted > 0 and " }" or "}")
end

--- A version's spells as Lua table rows, in the order its text names them, so the first is the
-- one #showtooltip shows.
-- @param spells name -> { name, level, how }, or nil
-- @param body the version's text
-- @return "{ name, level, how }, ..." text
local function SpellList(spells, body)
    local names, rows = {}, {}
    for name in pairs(spells or {}) do
        names[#names + 1] = name
    end
    local function At(name)
        return body:find(name, 1, true) or math.huge
    end
    table.sort(names, function(a, b)
        if At(a) ~= At(b) then
            return At(a) < At(b)
        end
        return a < b
    end)
    for _, name in ipairs(names) do
        local spell = spells[name]
        rows[#rows + 1] = string.format("{ %q, %s, %q }", spell.name or name,
            spell.level and tostring(spell.level) or "nil", spell.how or "")
    end
    return table.concat(rows, ", ")
end

--- A trainer list's spells, each once, with the fields every rank of it shares.
-- @param rows trainer rows (M.CheckTrainer), in level order
-- @return list of { name, icon (its first rank's), talent, uses, why, alt } in first-rank order, and
--   name -> index in that list. alt is build slug -> { how = the build's verdict, why }: a rank 1
--   learned another way (start, quest, book, other) shows that instead, as its own how does.
-- @raise when two ranks of one spell differ in talent, uses, why or a build's verdict (the rows
--   come from one trainer.txt row per spell, so that's a bug here, not a data problem)
function M.TrainerSpells(rows)
    local spells, index = {}, {}
    local function Verdicts(alt)
        local list = {}
        for slug, own in pairs(alt or {}) do
            list[slug] = { how = own.verdict or own.how, why = own.why }
        end
        return list
    end
    local function Sorted(map)
        local parts = {}
        for slug, text in pairs(map or {}) do
            parts[#parts + 1] = slug .. "=" .. text
        end
        table.sort(parts)
        return table.concat(parts, "|")
    end
    local function AltText(alt)
        local parts = {}
        for slug, own in pairs(alt) do
            parts[#parts + 1] = slug .. "=" .. own.how .. "=" .. own.why
        end
        table.sort(parts)
        return table.concat(parts, "|")
    end
    for _, row in ipairs(rows) do
        local at = index[row.name]
        if not at then
            spells[#spells + 1] = { name = row.name, icon = row.icon, talent = row.talent, uses = row.uses,
                usesFor = row.usesFor, why = row.why, alt = Verdicts(row.alt) }
            index[row.name] = #spells
        else
            local spell = spells[at]
            if spell.talent ~= row.talent or spell.uses ~= row.uses or spell.why ~= row.why
                or Sorted(spell.usesFor) ~= Sorted(row.usesFor)
                or AltText(spell.alt) ~= AltText(Verdicts(row.alt)) then
                error(string.format("trainer: %s rank %d differs from its first rank", row.name, row.rank))
            end
        end
    end
    return spells, index
end

-- How to play -------------------------------------------------------------------------------

-- The most steps a situation has for one race (few enough to read between fights),
-- the longest step or goal, and the longest title of a "do" step.
M.MAX_TIPS, M.MAX_TIP_LETTERS, M.MAX_TIP_TITLE = 7, 140, 30
M.TIP_KINDS = { macro = true, spell = true, avoid = true, ["do"] = true }

--- Read a class's play.txt: role|slug|label|key roles|builds, when|roles|slug|label|goal and
-- tip|roles|when|kind|name|races|text rows. A when or tip row for several roles is added to each.
-- @param text the file's text
-- @return play { roles = { { slug, label, keyRoles, builds, line, whens = { { slug, label, goal, line,
--   tips = { { kind, name, races, text, line } } } } } } }
-- @return a list of problems
function M.ParsePlay(text)
    local play, problems, bySlug = { roles = {} }, {}, {}
    local Problem = LineProblems(problems)
    --- Call fn with each role a row names, or report the ones there aren't.
    local function EachRole(names, line, fn)
        local list = Split(names, ",")
        if #list == 0 then
            Problem(line, "the row names no role")
        end
        for _, slug in ipairs(list) do
            if bySlug[slug] then
                fn(bySlug[slug])
            else
                Problem(line, "no role \"%s\" above this row", slug)
            end
        end
    end
    for _, row in ipairs(NumberedRows(text)) do
        local f, line = row.fields, row.line
        if f[1] == "role" and #f == 5 then
            if f[2] == "" or f[3] == "" then
                Problem(line, "a role has a slug and a label")
            elseif bySlug[f[2]] then
                Problem(line, "another role is also \"%s\"", f[2])
            else
                bySlug[f[2]] = { slug = f[2], label = f[3], keyRoles = Split(f[4], ","), builds = Split(f[5], ","),
                    line = line, whens = {}, byWhen = {} }
                play.roles[#play.roles + 1] = bySlug[f[2]]
            end
        elseif f[1] == "when" and #f == 5 then
            EachRole(f[2], line, function(role)
                if role.byWhen[f[3]] then
                    Problem(line, "role %s has \"%s\" already", role.slug, f[3])
                    return
                end
                local when = { slug = f[3], label = f[4], goal = f[5], line = line, tips = {} }
                role.byWhen[f[3]] = when
                role.whens[#role.whens + 1] = when
            end)
        elseif f[1] == "tip" and #f == 7 then
            EachRole(f[2], line, function(role)
                local when = role.byWhen[f[3]]
                if not when then
                    Problem(line, "role %s has no \"%s\" above this row", role.slug, f[3])
                    return
                end
                when.tips[#when.tips + 1] = { kind = f[4], name = f[5],
                    races = f[6] == M.ANY and {} or Split(f[6], ","), text = f[7], line = line }
            end)
        else
            Problem(line, "rows are role|slug|label|key roles|builds, when|roles|slug|label|goal and "
                .. "tip|roles|when|kind|name|races|text")
        end
    end
    if #play.roles == 0 and #problems == 0 then
        problems[1] = "no role rows"
    end
    return play, problems
end

--- What's wrong with one step.
-- @param tip a step from M.ParsePlay
-- @param role its role
-- @param class the class slug
-- @param known { macroKeys = set of macro keys, builds = slug -> talent build, talentNames }
-- @param data the lookup tables
-- @return the problem, or nil
local function TipProblem(tip, role, class, known, data)
    if not M.TIP_KINDS[tip.kind] then
        return "a step's kind is macro, spell, avoid or do"
    elseif tip.text == "" or M.Letters(tip.text) > M.MAX_TIP_LETTERS then
        return string.format("%s: a step's text is 1 to %d letters", tip.name, M.MAX_TIP_LETTERS)
    end
    for _, race in ipairs(tip.races) do
        if not data.races[race] then
            return string.format("unknown race \"%s\"", race)
        end
    end
    if tip.kind == "do" then
        if tip.name == "" or M.Letters(tip.name) > M.MAX_TIP_TITLE then
            return string.format("a do step's title is 1 to %d letters", M.MAX_TIP_TITLE)
        end
        return nil
    elseif tip.kind == "macro" then
        return not known.macroKeys[class .. "/" .. tip.name]
            and string.format("no %s macro \"%s\"", class, tip.name) or nil
    end
    local spell = (data.spells[class] or {})[tip.name:lower()]
    if spell then
        if spell.name ~= tip.name then
            return string.format("\"%s\" is written \"%s\"", tip.name, spell.name)
        end
        -- A talent only some of the role's builds take would tell the others to press nothing.
        for _, slug in ipairs(role.builds) do
            local taken = not (known.talentNames or {})[tip.name]
            for _, step in ipairs((known.builds[slug] or {}).steps or {}) do
                taken = taken or step.name == tip.name
            end
            if not taken then
                return string.format("%s is a talent, and build %s doesn't take it", tip.name, slug)
            end
        end
        return nil
    end
    -- A racial: every race the step is for has it.
    local has = #tip.races > 0
    for _, race in ipairs(tip.races) do
        local found = false
        for _, racial in ipairs(data.racials[race] or {}) do
            found = found or (racial.name == tip.name and racial.kind == "active")
        end
        has = has and found
    end
    return not has and string.format("\"%s\" isn't a %s spell, or a racial of the races it's for", tip.name, class)
        or nil
end

--- How many of a situation's steps a player sees: the ones for any race, and their own race's.
-- @param tips the situation's steps
-- @return the number for any race; the most one race sees; that race's slug, or nil when no race has its own
local function TipCounts(tips)
    local everyone, own = 0, {}
    for _, tip in ipairs(tips) do
        everyone = everyone + (#tip.races == 0 and 1 or 0)
        for _, race in ipairs(tip.races) do
            own[race] = (own[race] or 0) + 1
        end
    end
    local most, which = 0, nil
    for race, count in pairs(own) do
        -- pairs has no order: the first race by name, so the message is the same each time.
        if count > most or (count == most and race < which) then
            most, which = count, race
        end
    end
    return everyone, everyone + most, which
end

--- Check a class's play.txt against its key plan, talent plan, macros and spells.
-- @param play from M.ParsePlay
-- @param class the class slug
-- @param macroKeys set of the class's checked macro keys
-- @param data the lookup tables
-- @param keyPlan the class's checked key plan, or nil
-- @param talentPlan the class's checked talent plan (with talentNames), or nil
-- @return a list of problems, each named once
function M.CheckPlay(play, class, macroKeys, data, keyPlan, talentPlan)
    local problems, said = {}, {}
    --- Record a problem once: a row for several roles is checked for each.
    local function Problem(line, format, ...)
        local text = string.format("line %d: " .. format, line, ...)
        if not said[text] then
            said[text] = true
            problems[#problems + 1] = text
        end
    end
    local keyRoles, known = {}, { macroKeys = macroKeys, builds = {}, talentNames = (talentPlan or {}).talentNames }
    for _, role in ipairs((keyPlan or {}).roles or {}) do
        keyRoles[role.slug] = true
    end
    for _, build in ipairs((talentPlan or {}).builds or {}) do
        known.builds[build.slug] = build
    end
    local covered = {}
    for _, role in ipairs(play.roles) do
        if #role.keyRoles == 0 or #role.builds == 0 then
            Problem(role.line, "role %s needs key roles and builds", role.slug)
        end
        for _, slug in ipairs(role.keyRoles) do
            if not keyRoles[slug] then
                Problem(role.line, "keys.txt has no role \"%s\"", slug)
            end
        end
        for _, slug in ipairs(role.builds) do
            covered[slug] = true
            if not known.builds[slug] then
                Problem(role.line, "talents.txt has no build \"%s\"", slug)
            end
        end
        if #role.whens == 0 then
            Problem(role.line, "role %s has no when row", role.slug)
        end
        for _, when in ipairs(role.whens) do
            if when.slug == "" or when.label == "" or when.goal == "" or M.Letters(when.goal) > M.MAX_TIP_LETTERS then
                Problem(when.line, "a when row has a slug, a label and a goal of at most %d letters", M.MAX_TIP_LETTERS)
            end
            local everyone, most, race = TipCounts(when.tips)
            if everyone == 0 or most > M.MAX_TIPS then
                Problem(when.line, "%s of role %s has %d steps%s; it takes 1 to %d", when.slug, role.slug,
                    everyone == 0 and 0 or most, everyone > 0 and race and (" for " .. race) or " for every race", M.MAX_TIPS)
            end
            for _, tip in ipairs(when.tips) do
                local problem = TipProblem(tip, role, class, known, data)
                if problem then
                    Problem(tip.line, "%s", problem)
                end
            end
        end
    end
    for _, build in ipairs((talentPlan or {}).builds or {}) do
        if not covered[build.slug] then
            Problem(1, "no role is for the build \"%s\"", build.slug)
        end
    end
    return problems
end

--- Each class's play.txt, checked. Problems go on the report, named by file.
-- @param root the repo folder
-- @param read function(path) -> text or nil
-- @param data the lookup tables
-- @param byClass class slug -> checked macros
-- @param keyPlans class slug -> checked key plan
-- @param talentPlans class slug -> checked talent plan
-- @param report the problem list to add to
-- @return class slug -> play, for the classes with one and no problems
function M.Plays(root, read, data, byClass, keyPlans, talentPlans, report)
    local plays = {}
    for _, class in ipairs(data.classOrder) do
        local path = "classes/" .. class .. "/play.txt"
        local text = read(root .. "/" .. path)
        if text then
            local macroKeys = {}
            for _, macro in ipairs(byClass[class] or {}) do
                macroKeys[macro.key] = true
            end
            local play, problems = M.ParsePlay(text)
            if #problems == 0 then
                problems = M.CheckPlay(play, class, macroKeys, data, keyPlans[class], talentPlans[class])
            end
            for _, problem in ipairs(problems) do
                report[#report + 1] = path .. ": " .. problem
            end
            if #problems == 0 then
                plays[class] = play
            end
        end
    end
    return plays
end

--- The key a step's macro or spell is on, for the class page: in the role's key roles, first one
-- first. A spell counts on a key that holds a macro casting it.
-- @param tip a step
-- @param role its role
-- @param keyPlan a key plan narrowed to one build (M.KeyPlanForBuild), or nil
-- @param macros file name -> checked macro
-- @return "4 (Battle Stance)", "4" when it's there in every stance, in two of the role's or on the bar with
--   no stance or page, or ""
local function TipKey(tip, role, keyPlan, macros)
    if tip.kind == "do" or tip.kind == "avoid" or not keyPlan then
        return ""
    end
    local first = keyPlan.plans[1]
    --- Whether a key's macro casts the spell: its first version, or a later one.
    local function Casts(entry, later)
        local macro = macros[entry.name] or {}
        local found = not later and (macro.spells or {})[tip.name] ~= nil
        for _, step in ipairs(later and macro.steps or {}) do
            found = found or (step.spells or {})[tip.name] ~= nil
        end
        return found
    end
    -- The thing itself first, then a macro that casts it, then one that will at a later level.
    for _, through in ipairs({ "", "now", "later" }) do
        for _, slug in ipairs(role.keyRoles) do
            for _, entry in ipairs(keyPlan.keys) do
                local match = entry.kind == tip.kind and entry.name == tip.name
                if through ~= "" then
                    match = tip.kind == "spell" and entry.kind == "macro" and Casts(entry, through == "later")
                end
                if match and entry.plan == first.slug and (entry.role == slug or entry.role == "all") then
                    local label, elsewhere = "", false
                    for _, other in ipairs(keyPlan.keys) do
                        elsewhere = elsewhere or (other ~= entry and other.plan == entry.plan and other.key == entry.key
                            and other.kind == entry.kind and other.name == entry.name and Has(role.keyRoles, other.role))
                    end
                    for _, info in ipairs(keyPlan.roles) do
                        if entry.role ~= "all" and not elsewhere and info.slug == slug
                            and info.stance + info.page > 0 then
                            label = string.format(" (%s)", info.label:match("^([^:]+):") or info.label)
                        end
                    end
                    return entry.key .. label
                end
            end
        end
    end
    return ""
end

--- The class page's How to play section: each role's situations, with their steps.
-- @param play a checked play
-- @param keyPlan the class's key plan, or nil
-- @param talents the class's talent plan, or nil
-- @param macros the class's checked macros
-- @return markdown text
function M.PlaySection(play, keyPlan, talents, macros)
    local byFile, labels = {}, {}
    for _, macro in ipairs(macros) do
        byFile[macro.key:match("[^/]+$")] = macro
    end
    for _, build in ipairs((talents or {}).builds or {}) do
        labels[build.slug] = build.label
    end
    local out = { "## How to play", "", "Short steps for each role, in order. Playbook's How to Play screen shows the "
        .. "same steps with your own keys. Keys here are the key plan's.", "" }
    for _, role in ipairs(play.roles) do
        local builds = {}
        for _, slug in ipairs(role.builds) do
            builds[#builds + 1] = labels[slug] or slug
        end
        out[#out + 1] = string.format("### %s (%s)", role.label, table.concat(builds, "; "))
        out[#out + 1] = ""
        local plan = keyPlan and M.KeyPlanForBuild(keyPlan, role.builds[1])
        for _, when in ipairs(role.whens) do
            out[#out + 1] = string.format("**%s.** %s", when.label, when.goal)
            out[#out + 1] = ""
            out[#out + 1] = "| Key | What | How |"
            out[#out + 1] = "| --- | --- | --- |"
            for _, tip in ipairs(when.tips) do
                local name = tip.kind == "macro" and byFile[tip.name].fields.button or tip.name
                if #tip.races > 0 then
                    name = string.format("%s (%s)", name, table.concat(tip.races, ", "))
                end
                out[#out + 1] = string.format("| %s | %s%s | %s |", TipKey(tip, role, plan, byFile),
                    tip.kind == "avoid" and "Don't: " or "", name, tip.text)
            end
            out[#out + 1] = ""
        end
    end
    return table.concat(out, "\n")
end

--- One How to Play step as Lua, for Playbook's file.
-- @param class the class slug
-- @param tip a checked step
-- @return "{ kind = ..., name = ..., races = ..., text = ... }"
local function StepLua(class, tip)
    return string.format("{ kind = %q, name = %q, races = %s, text = %q }", tip.kind,
        tip.kind == "macro" and class .. "/" .. tip.name or tip.name, LuaList(tip.races), tip.text)
end

--- Playbook's file of How to Play steps, apart from PlaybookData.lua: together they pass the
-- repo's 500 KB limit for a file. Roles share many steps, so each different step is written once
-- and the roles point at it.
-- @param data the lookup tables
-- @param plays class slug -> checked play (M.Plays), or nil
-- @return the text of addons/Playbook/PlaybookSteps.lua
function M.PlaybookSteps(data, plays)
    local lines = {
        "-- Made by tools/macros.lua from classes/<class>/play.txt. Don't edit it; run",
        "-- scripts/macro_checks.sh docs.",
        "-- play: per class, roles { slug, label, keyRoles, builds, whens = { slug, label, goal, tips = { kind, name,",
        "--   races, text } } }: kind is macro, spell, avoid or do",
        "-- steps: per class, each different step once; roles share them, so don't change one in game",
        "local _, ns = ...",
        "ns = ns or {}",
        "ns.Data = ns.Data or {}",
        "local steps = {",
    }
    local numbers = {} -- class .. a step's text in this file -> its place in the class's list
    for _, class in ipairs(data.classOrder) do
        local count = 0
        for _, role in ipairs(((plays or {})[class] or { roles = {} }).roles) do
            for _, when in ipairs(role.whens) do
                for _, tip in ipairs(when.tips) do
                    local key = class .. StepLua(class, tip)
                    if not numbers[key] then
                        if count == 0 then
                            lines[#lines + 1] = string.format("    %s = {", class)
                        end
                        count = count + 1
                        numbers[key] = count
                        lines[#lines + 1] = string.format("        %s, -- %d", StepLua(class, tip), count)
                    end
                end
            end
        end
        if count > 0 then
            lines[#lines + 1] = "    },"
        end
    end
    lines[#lines + 1] = "}"
    lines[#lines + 1] = "ns.Data.play = {"
    for _, class in ipairs(data.classOrder) do
        local play = (plays or {})[class]
        if play then
            lines[#lines + 1] = string.format("    %s = {", class)
            for _, role in ipairs(play.roles) do
                lines[#lines + 1] = string.format("        { slug = %q, label = %q, keyRoles = %s, builds = %s, "
                    .. "whens = {", role.slug, role.label, LuaList(role.keyRoles), LuaList(role.builds))
                for _, when in ipairs(role.whens) do
                    lines[#lines + 1] = string.format("            { slug = %q, label = %q, goal = %q,",
                        when.slug, when.label, when.goal)
                    local tips = {}
                    for index, tip in ipairs(when.tips) do
                        tips[index] = string.format("steps.%s[%d]", class, numbers[class .. StepLua(class, tip)])
                    end
                    lines[#lines + 1] = string.format("                tips = { %s } },", table.concat(tips, ", "))
                end
                lines[#lines + 1] = "        } },"
            end
            lines[#lines + 1] = "    },"
        end
    end
    lines[#lines + 1] = "}"
    lines[#lines + 1] = "return ns.Data.play"
    return table.concat(lines, "\n") .. "\n"
end

--- Playbook's data file: the classes with their trees, the races with their game tokens, and
-- every macro that passed the checker, with the spells it names and how each is learned. The
-- addon and the pages read the same .macro files and data/, so they can never disagree. Talents and
-- trainer lists have files of their own: all in one pass the repo's 500 KB limit for a file.
-- @param data the lookup tables
-- @param byClass from CheckAll: class slug -> list of checked macros
-- @param keyPlans class slug -> checked key plan (from M.ParseKeyPlan), or nil
-- @param keyLevels class slug -> M.KeyLevels list, or nil
-- @return the text of addons/Playbook/PlaybookData.lua
function M.PlaybookData(data, byClass, keyPlans, keyLevels)
    local lines = {
        "-- Made by tools/macros.lua from the .macro files and data/. Don't edit it; run",
        "-- scripts/macro_checks.sh docs.",
        "-- classes: { slug, name, { { tree slug, tree name }, ... } }",
        "-- races: { slug, name, faction, game token (UnitRace's second return, upper case) }",
        "-- categories: { slug, label } for macros every class can use (class \"any\")",
        "-- macros: one per .macro file; spells = { { name, level learned or nil, how learned } };",
        "--   icon = an Interface\\Icons name, or nil when #showtooltip shows the spell's;",
        "--   steps = later versions { level, body, spells }: Playbook upgrades the macro in place",
        "-- keyPlans: per class, roles { slug, label, stance, page } and plans { slug, label, ease, move, bar,",
        "--   keys = { role, key, kind, name (a macro key or a spell), races, level, how, builds } } (classes/<class>/keys.txt);",
        "--   builds = talent build slugs for a key of some builds only, in place of the usual key (R.KeyPlanForBuild)",
        "-- spells: per class with a key plan, { name, level or nil, how learned }; racials: active ones per race",
        "-- talents and trainer: added by PlaybookTalentData.lua and PlaybookTrainerData.lua, which load next",
        "local _, ns = ...",
        "ns = ns or {}",
        "ns.Data = {",
        "    classes = {",
    }
    for _, class in ipairs(data.classOrder) do
        local trees = {}
        for _, tree in ipairs(data.classes[class].trees) do
            trees[#trees + 1] = string.format("{ %q, %q }", tree.slug, tree.name)
        end
        lines[#lines + 1] = string.format("        { %q, %q, { %s } },", class, data.classes[class].name,
            table.concat(trees, ", "))
    end
    lines[#lines + 1] = "    },"
    lines[#lines + 1] = "    races = {"
    for _, race in ipairs(data.raceOrder) do
        local info = data.races[race]
        lines[#lines + 1] = string.format("        { %q, %q, %q, %q },", race, info.name, info.faction or "",
            info.token or "")
    end
    lines[#lines + 1] = "    },"
    lines[#lines + 1] = "    categories = {"
    for _, slug in ipairs(data.categoryOrder) do
        lines[#lines + 1] = string.format("        { %q, %q },", slug, data.categories[slug].label)
    end
    lines[#lines + 1] = "    },"
    lines[#lines + 1] = "    macros = {"
    local classes = { unpack(data.classOrder) }
    classes[#classes + 1] = M.ANY
    for _, class in ipairs(classes) do
        local macros = { unpack(byClass[class] or {}) }
        table.sort(macros, function(a, b) return a.key < b.key end)
        for _, macro in ipairs(macros) do
            local fields = macro.fields
            local races = fields.races == "any" and {} or Split(fields.races, ",")
            lines[#lines + 1] = "        {"
            lines[#lines + 1] = string.format("            key = %q, class = %q, name = %q, button = %q,",
                macro.key, class, fields.name, fields.button)
            lines[#lines + 1] = string.format("            races = %s, level = %s, trees = %s,", LuaList(races),
                fields.level, LuaList(Split(fields.tree, ",")))
            lines[#lines + 1] = string.format("            use = %q,", fields.use)
            if fields.category or fields.icon then
                lines[#lines + 1] = string.format("            category = %s, icon = %s,",
                    fields.category and string.format("%q", fields.category) or "nil",
                    fields.icon and string.format("%q", data.icons[fields.icon:lower()].name) or "nil")
            end
            lines[#lines + 1] = string.format("            about = %q,", fields.about)
            lines[#lines + 1] = string.format("            body = %q,", macro.body)
            lines[#lines + 1] = string.format("            spells = { %s },", SpellList(macro.spells, macro.body))
            if macro.steps and #macro.steps > 0 then
                lines[#lines + 1] = "            steps = {"
                for _, step in ipairs(macro.steps) do
                    lines[#lines + 1] = string.format("                { level = %d, body = %q,", step.level, step.body)
                    lines[#lines + 1] = string.format("                    spells = { %s } },",
                        SpellList(step.spells, step.body))
                end
                lines[#lines + 1] = "            },"
            end
            lines[#lines + 1] = "        },"
        end
    end
    lines[#lines + 1] = "    },"
    -- What the Key Plans screen needs: each class's plans, and the spells and racials a key can take.
    lines[#lines + 1] = "    keyPlans = {"
    for _, class in ipairs(data.classOrder) do
        local plan = (keyPlans or {})[class]
        if plan then
            local levels = (keyLevels or {})[class] or {}
            lines[#lines + 1] = string.format("        %s = {", class)
            local roles = {}
            for _, role in ipairs(plan.roles) do
                roles[#roles + 1] = string.format("{ %q, %q, %d, %d }", role.slug, role.label, role.stance, role.page)
            end
            lines[#lines + 1] = string.format("            roles = { %s },", table.concat(roles, ", "))
            lines[#lines + 1] = "            plans = {"
            for _, info in ipairs(plan.plans) do
                lines[#lines + 1] = string.format("                { slug = %q, label = %q, ease = %s, move = %s, "
                    .. "bar = %s, keys = {", info.slug, info.label, LuaList(info.ease or {}), LuaList(info.move or {}),
                    LuaList(info.bar or {}))
                for i, entry in ipairs(plan.keys) do
                    if entry.plan == info.slug then
                        local name = entry.kind == "macro" and (class .. "/" .. entry.name) or entry.name
                        lines[#lines + 1] = string.format("                    { role = %q, key = %q, kind = %q, "
                            .. "name = %q, races = %s, level = %s, how = %s%s },", entry.role, entry.key, entry.kind,
                            name, LuaList(entry.races), levels[i] and tostring(levels[i]) or "nil",
                            entry.how and string.format("%q", entry.how) or "nil",
                            entry.builds and (", builds = " .. LuaList(entry.builds)) or "")
                    end
                end
                lines[#lines + 1] = "                } },"
            end
            lines[#lines + 1] = "            },"
            lines[#lines + 1] = "        },"
        end
    end
    lines[#lines + 1] = "    },"
    lines[#lines + 1] = "    spells = {"
    for _, class in ipairs(data.classOrder) do
        if (keyPlans or {})[class] then
            local list = {}
            for _, spell in pairs(data.spells[class] or {}) do
                list[#list + 1] = spell
            end
            table.sort(list, function(a, b)
                local la, lb = a.level or math.huge, b.level or math.huge
                if la ~= lb then
                    return la < lb
                end
                return a.name < b.name
            end)
            local rows = {}
            for _, spell in ipairs(list) do
                rows[#rows + 1] = string.format("{ %q, %s, %q }", spell.name,
                    spell.level and tostring(spell.level) or "nil", spell.how or "")
            end
            lines[#lines + 1] = string.format("        %s = { %s },", class, table.concat(rows, ", "))
        end
    end
    lines[#lines + 1] = "    },"
    lines[#lines + 1] = "    racials = {"
    for _, race in ipairs(data.raceOrder) do
        local active = {}
        for _, racial in ipairs(data.racials[race] or {}) do
            if racial.kind == "active" then
                active[#active + 1] = racial.name
            end
        end
        if #active > 0 then
            lines[#lines + 1] = string.format("        [%q] = %s,", race, LuaList(active))
        end
    end
    lines[#lines + 1] = "    },"
    lines[#lines + 1] = "}"
    lines[#lines + 1] = "return ns.Data"
    return table.concat(lines, "\n") .. "\n"
end

--- Playbook's file of talent builds, apart from PlaybookData.lua for the repo's 500 KB file limit.
-- @param data the lookup tables
-- @param talentPlans class slug -> checked talent plan, or nil
-- @return the text of addons/Playbook/PlaybookTalentData.lua
function M.PlaybookTalentData(data, talentPlans)
    local lines = {
        "-- Made by tools/macros.lua from classes/<class>/talents.txt and data/. Don't edit it; run",
        "-- scripts/macro_checks.sh docs.",
        "-- talents: per class, builds { slug, label, steps = { tree, name, spell, icon, from, to, max, first, why } }:",
        "--   a step raises a talent from one rank to another, first is its first point's number (classes/<class>/talents.txt)",
        "-- talentTrees: per class, every talent { tree, spell, name } (data/talents/<class>.txt)",
        "local _, ns = ...",
        "ns = ns or {}",
        "ns.Data = ns.Data or {}",
        "ns.Data.talents = {",
    }
    for _, class in ipairs(data.classOrder) do
        local plan = (talentPlans or {})[class]
        if plan then
            lines[#lines + 1] = string.format("    %s = {", class)
            for _, build in ipairs(plan.builds) do
                lines[#lines + 1] = string.format("        { slug = %q, label = %q, steps = {", build.slug,
                    build.label)
                for _, step in ipairs(build.steps) do
                    local talent = step.talent
                    lines[#lines + 1] = string.format("            { tree = %q, name = %q, spell = %d, icon = %q, "
                        .. "from = %d, to = %d, max = %d, first = %d,", talent.treeName, talent.name, talent.spell,
                        talent.icon, step.from, step.rank, talent.max, step.first)
                    lines[#lines + 1] = string.format("                why = %q },", step.why)
                end
                lines[#lines + 1] = "        } },"
            end
            lines[#lines + 1] = "    },"
        end
    end
    lines[#lines + 1] = "}"
    lines[#lines + 1] = "ns.Data.talentTrees = {"
    for _, class in ipairs(data.classOrder) do
        local plan = (talentPlans or {})[class]
        if plan then
            lines[#lines + 1] = string.format("    %s = {", class)
            for _, talent in ipairs(plan.talentList or {}) do
                lines[#lines + 1] = string.format("        { %q, %d, %q },", talent.treeName, talent.spell, talent.name)
            end
            lines[#lines + 1] = "    },"
        end
    end
    lines[#lines + 1] = "}"
    lines[#lines + 1] = "return ns.Data.talents"
    return table.concat(lines, "\n") .. "\n"
end

--- Playbook's file of trainer lists, apart from PlaybookData.lua for the repo's 500 KB file limit.
-- @param data the lookup tables
-- @param trainerLists class slug -> trainer rows (M.CheckTrainer), or nil
-- @return the text of addons/Playbook/PlaybookTrainerData.lua
function M.PlaybookTrainerData(data, trainerLists)
    local lines = {
        "-- Made by tools/macros.lua from classes/<class>/trainer.txt and data/. Don't edit it; run",
        "-- scripts/macro_checks.sh docs.",
        "-- trainer: per class, ranks in level order { level, name, rank, spell, icon, how, talent, uses, why }: how is",
        "--   train, skip, start, quest, book or other; talent = a talent's spell, shown only when the build takes it;",
        "--   alt = { [build slug] = { how, why } } for a build with its own verdict (classes/<class>/trainer.txt);",
        "--   usesFor = { [build slug] = uses } for a build whose own keys use the spell differently.",
        "--   Written as spells { name, icon, talent, uses, why, alt } and ranks { level, spell index, rank, spell,",
        "--   how, icon if not the spell's }, and made into those rows at the end of this file.",
        "local _, ns = ...",
        "ns = ns or {}",
        "ns.Data = ns.Data or {}",
        "ns.Data.trainer = {",
    }
    for _, class in ipairs(data.classOrder) do
        local rows = (trainerLists or {})[class]
        if rows then
            -- Each spell's shared fields once, then one short row per rank: writing the why line,
            -- uses and build verdicts on every rank made the file pass the 500 KB limit.
            local spells, index = M.TrainerSpells(rows)
            lines[#lines + 1] = string.format("    %s = { spells = {", class)
            for _, spell in ipairs(spells) do
                -- A build with a row of its own: alt = { slug = { how, why } }, slugs sorted.
                local slugs = {}
                for slug in pairs(spell.alt or {}) do
                    slugs[#slugs + 1] = slug
                end
                table.sort(slugs)
                local alt = {}
                for _, slug in ipairs(slugs) do
                    -- [%q]: a build slug may have a hyphen, which a bare Lua key can't.
                    alt[#alt + 1] = string.format("[%q] = { how = %q, why = %q }", slug, spell.alt[slug].how,
                        spell.alt[slug].why)
                end
                lines[#lines + 1] = string.format("        { name = %q, icon = %q, talent = %s, uses = %q,",
                    spell.name, spell.icon, tostring(spell.talent), spell.uses)
                -- Where other builds use it, when that differs (their own keys): { [slug] = text }.
                local usesFor = {}
                local forSlugs = {}
                for slug in pairs(spell.usesFor or {}) do
                    forSlugs[#forSlugs + 1] = slug
                end
                table.sort(forSlugs)
                for _, slug in ipairs(forSlugs) do
                    usesFor[#usesFor + 1] = string.format("[%q] = %q", slug, spell.usesFor[slug])
                end
                lines[#lines + 1] = string.format("            why = %q%s%s },", spell.why,
                    #alt > 0 and (", alt = { " .. table.concat(alt, ", ") .. " }") or "",
                    #usesFor > 0 and (", usesFor = { " .. table.concat(usesFor, ", ") .. " }") or "")
            end
            lines[#lines + 1] = "    }, ranks = {"
            for _, row in ipairs(rows) do
                local spell = spells[index[row.name]]
                lines[#lines + 1] = string.format("        { %d, %d, %d, %d, %q%s },", row.level, index[row.name],
                    row.rank, row.spell, row.how, row.icon ~= spell.icon and string.format(", %q", row.icon) or "")
            end
            lines[#lines + 1] = "    } },"
        end
    end
    lines[#lines + 1] = "}"
    lines[#lines + 1] = "-- Each class's trainer list back to one row per rank, as the header describes it."
    lines[#lines + 1] = "for class, list in pairs(ns.Data.trainer) do"
    lines[#lines + 1] = "    local rows = {}"
    lines[#lines + 1] = "    for i, rank in ipairs(list.ranks) do"
    lines[#lines + 1] = "        local spell = list.spells[rank[2]]"
    lines[#lines + 1] = "        -- A rank 1 learned another way (start, quest, book) shows that in every build too."
    lines[#lines + 1] = "        local alt = spell.alt"
    lines[#lines + 1] = "        if alt and rank[5] ~= \"train\" and rank[5] ~= \"skip\" then"
    lines[#lines + 1] = "            alt = {}"
    lines[#lines + 1] = "            for slug, own in pairs(spell.alt) do"
    lines[#lines + 1] = "                alt[slug] = { how = rank[5], why = own.why }"
    lines[#lines + 1] = "            end"
    lines[#lines + 1] = "        end"
    lines[#lines + 1] = "        rows[i] = { level = rank[1], name = spell.name, rank = rank[3], spell = rank[4], how = rank[5],"
    lines[#lines + 1] = "            icon = rank[6] or spell.icon, talent = spell.talent, uses = spell.uses, why = spell.why,"
    lines[#lines + 1] = "            alt = alt, usesFor = spell.usesFor }"
    lines[#lines + 1] = "    end"
    lines[#lines + 1] = "    ns.Data.trainer[class] = rows"
    lines[#lines + 1] = "end"
    lines[#lines + 1] = "return ns.Data.trainer"
    return table.concat(lines, "\n") .. "\n"
end

--- Every page and its text.
-- @param byClass from CheckAll
-- @param data the lookup tables
-- @param keyPlans class slug -> checked key plan, or nil
-- @param keyLevels class slug -> M.KeyLevels list, or nil
-- @param talentPlans class slug -> checked talent plan, or nil
-- @param trainerLists class slug -> trainer rows, or nil
-- @param plays class slug -> checked play, or nil
-- @return list of { path, text }: classes, races, then Playbook's data files
function M.Pages(byClass, data, keyPlans, keyLevels, talentPlans, trainerLists, plays)
    local pages = {}
    for _, class in ipairs(data.classOrder) do
        pages[#pages + 1] = { path = "classes/" .. class .. "/README.md",
            text = M.ClassPage(class, byClass[class] or {}, data, (keyPlans or {})[class],
                (talentPlans or {})[class], (trainerLists or {})[class], (plays or {})[class]) }
    end
    pages[#pages + 1] = { path = "classes/" .. M.ANY .. "/README.md",
        text = M.ClassPage(M.ANY, byClass[M.ANY] or {}, data) }
    for _, race in ipairs(data.raceOrder) do
        pages[#pages + 1] = { path = "races/" .. race .. ".md", text = M.RacePage(race, byClass, data) }
    end
    pages[#pages + 1] = { path = "addons/Playbook/PlaybookData.lua",
        text = M.PlaybookData(data, byClass, keyPlans, keyLevels) }
    pages[#pages + 1] = { path = "addons/Playbook/PlaybookTalentData.lua",
        text = M.PlaybookTalentData(data, talentPlans) }
    pages[#pages + 1] = { path = "addons/Playbook/PlaybookTrainerData.lua",
        text = M.PlaybookTrainerData(data, trainerLists) }
    pages[#pages + 1] = { path = "addons/Playbook/PlaybookSteps.lua", text = M.PlaybookSteps(data, plays) }
    return pages
end

--- Read a whole file.
-- @param path the file
-- @return its text, or nil when it can't be read
function M.ReadFile(path)
    local file = io.open(path, "rb")
    if not file then
        return nil
    end
    local text = file:read("*a")
    file:close()
    return text
end

--- Load data/ from a repo root.
-- @param root the repo folder
-- @param read function(path) -> text or nil
-- @return the lookup tables
function M.LoadData(root, read)
    local files = { spells = {} }
    for _, name in ipairs({ "classes", "races", "racials", "commands", "conditionals", "units", "categories",
        "icons" }) do
        files[name] = assert(read(root .. "/data/" .. name .. ".txt"), "missing data/" .. name .. ".txt")
    end
    local data = M.BuildData({ classes = files.classes })
    for _, class in ipairs(data.classOrder) do
        files.spells[class] = read(root .. "/data/spells/" .. class .. ".txt") or ""
    end
    return M.BuildData(files)
end

--- Each class's talent plan (classes/<class>/talents.txt), checked against its trees
-- (data/talents/<class>.txt). Problems go on the report, named by file.
-- @param root the repo folder
-- @param read function(path) -> text or nil
-- @param data the lookup tables
-- @param report the problem list to add to
-- @return class slug -> checked plan, for the classes whose plan has no problems
function M.TalentPlans(root, read, data, report)
    local plans = {}
    for _, class in ipairs(data.classOrder) do
        local path = "classes/" .. class .. "/talents.txt"
        local treePath = "data/talents/" .. class .. ".txt"
        local text = read(root .. "/" .. path)
        if text then
            local treeText = read(root .. "/" .. treePath)
            local trees, problems = M.ParseTalentTrees(treeText or "", data.classes[class])
            for _, problem in ipairs(problems) do
                report[#report + 1] = treePath .. ": " .. problem
            end
            local plan
            plan, problems = M.ParseTalentPlan(text)
            if not treeText then
                problems = { "no " .. treePath .. " to check it against" }
            elseif #problems == 0 then
                problems = M.CheckTalentPlan(plan, trees)
            end
            for _, problem in ipairs(problems) do
                report[#report + 1] = path .. ": " .. problem
            end
            if #problems == 0 then
                -- Kept for the key plan check: a talent's spell on a key needs its build to take it.
                plan.talentNames, plan.talentList = {}, trees.list
                for _, talent in pairs(trees.byName) do
                    plan.talentNames[talent.name] = true
                end
                plans[class] = plan
            end
        end
    end
    return plans
end

-- Words that mark a note about testing. Players report problems on GitHub and CurseForge, so these
-- stay on the repo's pages (a macro's status) and never ship in the addon or its changelog.
local TESTING_NOTES = { "untested", "not tested", "not yet tested", "not yet seen", "needs testing", "needs a test",
    "been tried in game", "not tried in game", "not been tried", "unverified" }

--- The testing note in a text, such as "untested", or nil.
-- @param text any text Playbook ships
function M.TestingNote(text)
    local lower = text:lower()
    for _, note in ipairs(TESTING_NOTES) do
        if lower:find(note, 1, true) then
            return note
        end
    end
end

--- Testing notes in a file Playbook ships, as report lines.
-- @param path the file's path in the repo
-- @param text its text
-- @param report the list to add to
local function ReportTestingNotes(path, text, report)
    local number = 0
    for line in (text .. "\n"):gmatch("(.-)\n") do
        number = number + 1
        local note = M.TestingNote(line)
        if note then
            report[#report + 1] = string.format("%s: line %d: \"%s\" is a testing note; the addon doesn't carry those",
                path, number, note)
        end
    end
end

--- Run a command: check or docs.
-- @param args { command, root, path... } (macro paths relative to root)
-- @param files { read = function(path) -> text or nil, write = function(path, text),
--   print = function(line) }
-- @return exit status: 0 fine, 1 problems, 2 bad usage
function M.Main(args, files)
    local print = files.print
    local command, root = args[1], args[2]
    if (command ~= "check" and command ~= "docs") or not root then
        print("usage: lua5.1 tools/macros.lua <check|docs> <root> [file.macro...]")
        return 2
    end
    local data = M.LoadData(root, files.read)
    local entries = {}
    for i = 3, #args do
        local text = files.read(root .. "/" .. args[i])
        local macro, problems = M.ParseMacro(text or "")
        if not text then
            problems = { "can't read the file" }
        end
        entries[#entries + 1] = { path = args[i], macro = macro, problems = problems }
    end
    local report, byClass = M.CheckAll(entries, data)
    -- Each class's key plan, checked against the class's checked macros.
    local keyPlans, keyLevels = {}, {}
    for _, class in ipairs(data.classOrder) do
        local path = "classes/" .. class .. "/keys.txt"
        local text = files.read(root .. "/" .. path)
        if text then
            local macroKeys = {}
            for _, macro in ipairs(byClass[class] or {}) do
                macroKeys[macro.key] = tonumber(macro.fields.level)
            end
            local plan, problems = M.ParseKeyPlan(text)
            if #problems == 0 then
                problems = M.CheckKeyPlan(plan, class, macroKeys, data)
            end
            for _, problem in ipairs(problems) do
                report[#report + 1] = path .. ": " .. problem
            end
            if #problems == 0 then
                keyPlans[class], keyLevels[class] = plan, M.KeyLevels(plan, class, macroKeys, data)
            end
        end
    end
    local talentPlans = M.TalentPlans(root, files.read, data, report)
    -- Key rows for some talent builds need the talent plan, so they're checked once it's read.
    for _, class in ipairs(data.classOrder) do
        if keyPlans[class] then
            local problems = M.CheckKeyBuilds(keyPlans[class], talentPlans[class], byClass[class])
            for _, problem in ipairs(problems) do
                report[#report + 1] = "classes/" .. class .. "/keys.txt: " .. problem
            end
            if #problems > 0 then
                keyPlans[class], keyLevels[class] = nil, nil
            end
        end
    end
    local usesByClass, usesByBuild = {}, {}
    for _, class in ipairs(data.classOrder) do
        usesByClass[class] = M.SpellUses(keyPlans[class], byClass[class])
        -- Where each build uses a spell: its own key rows and the usual ones it keeps. A macro
        -- that only other builds have on a key isn't used by this one.
        local planKeyed = M.KeyedMacros(keyPlans[class])
        for _, build in ipairs(((talentPlans[class] or {}).builds) or {}) do
            usesByBuild[class] = usesByBuild[class] or {}
            usesByBuild[class][build.slug] = M.SpellUses(keyPlans[class]
                and M.KeyPlanForBuild(keyPlans[class], build.slug), byClass[class], planKeyed)
        end
    end
    local trainerLists = M.TrainerLists(root, files.read, data, usesByClass, report, talentPlans, usesByBuild)
    local plays = M.Plays(root, files.read, data, byClass, keyPlans, talentPlans, report)
    local pages = #report == 0
        and M.Pages(byClass, data, keyPlans, keyLevels, talentPlans, trainerLists, plays) or {}
    for _, page in ipairs(pages) do
        if page.path:find("^addons/") then
            ReportTestingNotes(page.path, page.text, report)
        end
    end
    local changelog = "addons/Playbook/CHANGELOG.md"
    ReportTestingNotes(changelog, files.read(root .. "/" .. changelog) or "", report)
    for _, line in ipairs(report) do
        print(line)
    end
    if #report > 0 then
        return 1
    end
    local stale = 0
    for _, page in ipairs(pages) do
        if command == "docs" then
            files.write(root .. "/" .. page.path, page.text)
        elseif files.read(root .. "/" .. page.path) ~= page.text then
            stale = stale + 1
            print(page.path .. ": out of date; run scripts/macro_checks.sh docs")
        end
    end
    if stale > 0 then
        return 1
    end
    print(string.format("%d macros checked; %s.", #entries,
        command == "docs" and "pages written" or "pages up to date"))
    return 0
end

if arg and arg[0] and arg[0]:match("macros%.lua$") then
    os.exit(M.Main(arg, {
        read = M.ReadFile,
        write = function(path, text)
            local file = assert(io.open(path, "wb"))
            file:write(text)
            file:close()
        end,
        print = print,
    }))
end

return M
