--- Presses a macro the way the game would, so tests can say what each press casts. Plain Lua 5.1.
--
-- It follows the client's macro rules; it doesn't simulate a fight. Whether a spell can be cast
-- is the test's to say, in world.spells, since cooldowns, costs and ranges aren't known here.
--
-- Where each rule comes from:
--   Sequences       Blizzard's CastSequenceManager.lua for Forever (Gethe/wow-ui-source, branch
--                   forever, 2b3f093), written again here in our own words.
--   Dark, cooldown  seen in game 2026-12-29: a line whose spell is dark stops the cast lines under
--                   it, and a line whose spell is only on cooldown doesn't.
--   Global cooldown two spells that both use it never go off in one press: the general rule in
--                   RULES.md, not tried in Forever. Which spells use it is the test's to say (world.gcd).
--   Still casting   nothing else casts until Finish. Blizzard's code says so for a sequence; for other
--                   lines it's our simplification.
--   Conditions      warcraft.wiki.gg (data/conditionals.txt). The client reads them outside its
--                   Lua, so this part rests on the wiki.
--
-- What nobody has seen yet comes back as result.maybe or result.unknown, never as a guess:
--   - whether a line under a cast that went off also casts on that press (maybe), unless both
--     spells use the global cooldown
--   - whether a line with too little mana, rage or energy, or out of range, stops the lines under it
--   - whether a step with a leading "!" (!Shoot) counts as done once it's cast
--
-- dofile returns a function: give it the tools/macros.lua module to get this one.
--
--   local sim = Sim.New()
--   local result = sim:Press(body, { combat = true, spells = { Rend = "cooldown" } })
--   sim:Finish(true)          -- what it cast went off; false when it failed or was interrupted
--
-- A world is { combat, group, stealth, channeling = true or nil, form = number (0 for none),
-- equipped = { shields = true }, units = { target = { help or harm = true, dead = true } },
-- spells = { [name] = "cooldown", "dark", "cost" or "range" }, gcd = { [name] = true } }. What it
-- leaves out is false, missing or ready.

return function(M)
    local Sim = {}
    Sim.__index = Sim

    --- What a world may say about a spell.
    local SPELL_STATES = { ready = true, cooldown = true, dark = true, cost = true, range = true }

    --- Commands noted in result.commands that the simulator has nothing more to do for.
    local NOTED = { ["/startattack"] = true, ["/petattack"] = true, ["/cancelform"] = true,
        ["/stopcasting"] = true, ["/tm"] = true, ["/wm"] = true, ["/cwm"] = true, ["/ping"] = true }

    --- Commands that read their text as typed, with no conditions: chat, and /countdown (data/commands.txt).
    local AS_TYPED = { ["/p"] = true, ["/party"] = true, ["/raid"] = true, ["/ra"] = true, ["/i"] = true,
        ["/instance"] = true, ["/rw"] = true, ["/countdown"] = true }

    --- You are always there, and can always help yourself.
    local PLAYER = { help = true }

    --- Trim the spaces around a text.
    local function Trim(text)
        return (text:gsub("^%s+", ""):gsub("%s+$", ""))
    end

    --- Split a text at every comma or slash.
    -- @param text the text
    -- @param separator "," or "/"
    -- @return a list of trimmed parts, empty ones left out
    local function Parts(text, separator)
        local parts = {}
        for part in text:gmatch("[^" .. separator .. "]+") do
            if Trim(part) ~= "" then
                parts[#parts + 1] = Trim(part)
            end
        end
        return parts
    end

    --- Each condition: (value, world, unit's state or nil) -> true or false.
    local CONDITIONS = {
        combat = function(_, world) return world.combat == true end,
        group = function(_, world) return world.group == true end,
        stealth = function(_, world) return world.stealth == true end,
        channeling = function(_, world) return world.channeling == true end,
        exists = function(_, _, unit) return unit ~= nil end,
        help = function(_, _, unit) return unit ~= nil and unit.help == true end,
        harm = function(_, _, unit) return unit ~= nil and unit.harm == true end,
        dead = function(_, _, unit) return unit ~= nil and unit.dead == true end,
        pet = function(_, world) return (world.units or {}).pet ~= nil end,
        form = function(value, world)
            local form = world.form or 0
            if not value then
                return form ~= 0
            end
            for _, number in ipairs(Parts(value, "/")) do
                if tonumber(number) == form then
                    return true
                end
            end
            return false
        end,
        equipped = function(value, world)
            return (world.equipped or {})[(value or ""):lower()] == true
        end,
    }
    CONDITIONS.stance = CONDITIONS.form

    --- Whether one bracket group holds.
    -- @param group the text between [ and ]
    -- @param world the state
    -- @return true or false
    -- @return the unit it names, or nil
    local function GroupHolds(group, world)
        local unit
        local conditions = {}
        for _, text in ipairs(Parts(group, ",")) do
            local named = text:match("^@(.+)$") or text:match("^target%s*=%s*(.+)$")
            if named then
                unit = named:lower()
            else
                conditions[#conditions + 1] = text:lower()
            end
        end
        local state = unit == "player" and PLAYER or (world.units or {})[unit or "target"]
        for _, text in ipairs(conditions) do
            local name, value = text:match("^(%a+)%s*:%s*(.+)$")
            name = name or text
            local wanted = true
            if not CONDITIONS[name] and name:sub(1, 2) == "no" then
                name, wanted = name:sub(3), false
            end
            if not CONDITIONS[name] then
                error("the simulator doesn't know the condition \"" .. text .. "\"", 0)
            end
            if CONDITIONS[name](value, world, state) ~= wanted then
                return false
            end
        end
        return true, unit
    end

    --- What a command's text picks: the first clause with a group that holds, or with no group.
    -- @param text everything after the command word
    -- @param world the state
    -- @return the clause's action ("" when it has none), or nil when nothing holds
    -- @return the unit its group names, or nil for the usual target
    function Sim.Pick(text, world)
        local clauses, why = M.Clauses(text)
        if not clauses then
            error(why, 0)
        end
        for _, clause in ipairs(clauses) do
            local action = Trim((clause:gsub("%b[]", "")))
            local grouped = false
            for group in clause:gmatch("%[(.-)%]") do
                grouped = true
                local holds, unit = GroupHolds(group, world)
                if holds then
                    return action, unit
                end
            end
            if not grouped then
                return action
            end
        end
        return nil
    end

    --- The steps of a sequence's text, as written.
    -- @param sequence the text after the conditions, with or without reset=
    -- @return a list of steps
    -- @return the reset text, "" when it has none
    function Sim.Steps(sequence)
        local reset, spells = sequence:match("^reset=(%S+)%s*(.*)$")
        return Parts(spells or sequence, ","), (reset or ""):lower()
    end

    --- A new simulator: no sequence started, nothing being cast.
    -- @return the simulator
    function Sim.New()
        return setmetatable({ sequences = {}, casting = nil }, Sim)
    end

    --- Put every started sequence whose reset names a word back at its first step.
    -- @param word "target" or "combat", or "" for all of them
    function Sim:Reset(word)
        for text, entry in pairs(self.sequences) do
            if entry.reset:find(word, 1, true) then
                self.sequences[text] = nil -- clearing a field during pairs is allowed
            end
        end
    end

    --- You picked another target.
    function Sim:TargetChanged()
        self:Reset("target")
    end

    --- The fight ended.
    function Sim:LeftCombat()
        self:Reset("combat")
    end

    --- You died: every sequence starts over, whatever its reset says.
    function Sim:Died()
        self:Reset("")
    end

    --- A cast starts: each started sequence whose next step it is waits for it.
    -- @param spell the spell's name
    function Sim:Start(spell)
        local cast = { spell = spell }
        self.casting = cast
        for _, entry in pairs(self.sequences) do
            if M.SpellName(entry.steps[entry.index]):lower() == spell:lower() then
                entry.pending = cast
            end
        end
    end

    --- The cast that's going ends. Does nothing when none is.
    -- @param worked true when it went off, false when it failed or was interrupted
    function Sim:Finish(worked)
        local cast = self.casting
        self.casting = nil
        for text, entry in pairs(self.sequences) do
            if cast and entry.pending == cast then
                entry.pending = nil
                if worked and entry.steps[entry.index]:sub(1, 1) == "!" then
                    entry.unsure = "whether !" .. cast.spell .. " counts as a step done isn't known"
                elseif worked and entry.index == #entry.steps then
                    self.sequences[text] = nil
                elseif worked then
                    entry.index = entry.index + 1
                end
            end
        end
    end

    --- Cast a spell from another key, start to end.
    -- @param spell the spell's name
    -- @param worked true when it went off
    function Sim:CastElsewhere(spell, worked)
        self:Start(spell)
        self:Finish(worked)
    end

    --- The step a sequence tries on this press. Starts the sequence when it hasn't.
    -- @param text the sequence's text after its conditions
    -- @return the step, or nil when it waits for its cast
    -- @return why the step isn't known, or nil
    function Sim:Step(text)
        local entry = self.sequences[text]
        if not entry then
            local steps, reset = Sim.Steps(text)
            for _, word in ipairs(Parts(reset, "/")) do
                if word ~= "target" and word ~= "combat" then
                    error("the simulator doesn't know reset=" .. word, 0)
                end
            end
            entry = { steps = steps, reset = reset, index = 1 }
            self.sequences[text] = entry
        end
        if entry.pending then
            return nil
        elseif entry.unsure then
            return nil, entry.unsure
        end
        return entry.steps[entry.index]
    end

    --- Press a macro once. A cast it starts goes on until Finish.
    -- @param body the macro's text
    -- @param world the state it's pressed in (see the top of the file)
    -- @return { cast = spell or nil, unit = its unit or nil, maybe = a list of spells under it that
    --   may go off too, commands = { { command, action, unit } } for the other commands that ran,
    --   stopped = the dark spell that stopped the cast lines, unknown = why what it casts isn't known }
    function Sim:Press(body, world)
        local result = { maybe = {}, commands = {} }
        local refused -- a spell above that's too costly or out of range: what's under it isn't known
        local busy = self.casting ~= nil -- a cast from an earlier press is still going
        local gcd = world.gcd or {}

        --- Try one spell, and note what came of it.
        -- @param action the spell as written
        -- @param unit its unit, or nil
        -- @param sequence the text of the sequence it's a step of, or nil
        local function Try(action, unit, sequence)
            local spell = M.SpellName(action)
            local state = (world.spells or {})[spell] or "ready"
            if not SPELL_STATES[state] then
                error("unknown spell state \"" .. tostring(state) .. "\"", 0)
            end
            if state == "dark" then
                result.stopped = spell
            elseif state == "cost" or state == "range" then
                refused = refused or spell
            elseif state == "cooldown" or busy or (result.cast and gcd[result.cast] and gcd[spell]) then
                return -- refused for sure, and the next line gets its turn
            elseif result.cast then
                result.maybe[#result.maybe + 1] = spell
                if sequence then
                    self.sequences[sequence].unsure = "whether " .. spell .. " went off under " .. result.cast
                        .. " isn't known"
                end
            elseif refused then
                result.unknown = "whether " .. refused .. " stops the lines under it isn't known"
                if sequence then
                    self.sequences[sequence].unsure = result.unknown
                end
            else
                result.cast, result.unit = spell, unit
                self:Start(spell)
            end
        end

        for line in (body .. "\n"):gmatch("(.-)\n") do
            local command, text = line:match("^(/%S+)%s*(.*)$")
            command = command and command:lower()
            if AS_TYPED[command] then
                result.commands[#result.commands + 1] = { command = command, action = text }
            elseif command then
                local action, unit = Sim.Pick(text, world)
                if action and command == "/stopmacro" then
                    break
                elseif action and (command == "/cast" or command == "/castsequence") then
                    if not (result.stopped or result.unknown) and action ~= "" then
                        local sequence, why
                        if command == "/castsequence" then
                            sequence = action
                            action, why = self:Step(sequence)
                        end
                        if action then
                            Try(action, unit, sequence)
                        elseif why and result.cast then
                            result.maybe[#result.maybe + 1] = "a step of its sequence"
                        else
                            result.unknown = why
                        end
                    end
                elseif not NOTED[command] and command ~= "/stopmacro" and command ~= "/cast" and command ~= "/castsequence" then
                    error("the simulator doesn't know the command " .. command, 0)
                elseif action and command ~= "/stopmacro" then
                    if command == "/stopcasting" then
                        self:Finish(false)
                        busy = false
                    end
                    result.commands[#result.commands + 1] = { command = command, action = action, unit = unit }
                end
            end
        end
        return result
    end

    return Sim
end
