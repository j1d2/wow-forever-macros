--- Presses the repo's own macros in tools/macro_sim.lua: rules every macro has to keep, then what
-- single macros cast, press by press. Plain lua5.1, no runner: each Check prints ok or FAIL, and the
-- file exits 1 when any failed. Unlike the other tests it reads classes/, so a new macro is
-- tested as soon as it's there.

local here = (arg and arg[0] or "tools/macro_press_test.lua"):match("^(.*)/[^/]*$") or "."
local root = here .. "/.."
local M = dofile(here .. "/macros.lua")
local Sim = dofile(here .. "/macro_sim.lua")(M)

local failures = 0

--- Record one check.
-- @param name what is being checked
-- @param got the value found
-- @param want the value it should be
local function Check(name, got, want)
    if got == want then
        print("ok    " .. name)
    else
        failures = failures + 1
        print(string.format("FAIL  %s\n      got:  %s\n      want: %s", name, tostring(got), tostring(want)))
    end
end

--- Read every macro, each version on its own.
-- @return a list of { class, slug, level, body, name = "class/slug @level" }
-- @return the same bodies as class/slug -> level -> body
local function Versions()
    local list, bodies = {}, {}
    local pipe = assert(io.popen("find '" .. root .. "/classes' -mindepth 2 -maxdepth 2 -name '*.macro' | sort"))
    for path in pipe:lines() do
        local class, slug = path:match("([^/]+)/([^/]+)%.macro$")
        local macro = M.ParseMacro(M.ReadFile(path))
        local key = class .. "/" .. slug
        bodies[key] = {}
        local function Add(level, body)
            bodies[key][level] = body
            list[#list + 1] = { class = class, slug = slug, level = level, body = body, name = key .. " @" .. level }
        end
        Add(tonumber(macro.fields.level) or 1, macro.body)
        for _, step in ipairs(macro.steps) do
            Add(step.level, step.body)
        end
    end
    pipe:close()
    return list, bodies
end

local versions, bodies = Versions()
Check("found the macros", #versions > 100, true)

local FRIEND, ENEMY = { help = true }, { harm = true }
local DEAD_FRIEND = { help = true, dead = true }

-- Every macro ----------------------------------------------------------------------------------

--- The states every macro is pressed in: in and out of a fight, with each kind of target.
local function Worlds()
    local worlds = {}
    for _, combat in ipairs({ false, true }) do
        for _, target in ipairs({ false, FRIEND, ENEMY, DEAD_FRIEND }) do
            for form = 0, 3 do
                worlds[#worlds + 1] = { combat = combat, form = form, group = combat, units = { target = target or nil } }
            end
        end
    end
    return worlds
end

local worlds = Worlds()
local broken = {}
for _, version in ipairs(versions) do
    for _, world in ipairs(worlds) do
        local ok, why = pcall(function() Sim.New():Press(version.body, world) end)
        if not ok then
            broken[#broken + 1] = version.name .. ": " .. tostring(why)
            break
        end
    end
end
Check("every macro can be pressed (a new condition or command? teach tools/macro_sim.lua)", table.concat(broken, "; "), "")

-- A sequence with every cast going off: each step in turn, then the first again. From a "!" step on
-- it isn't known, so the walk ends there.
for _, version in ipairs(versions) do
    local text = version.body:match("/castsequence%s+([^\n]+)")
    if text then
        local sim, line = Sim.New(), "/castsequence " .. text
        local _, sequence = text:match("^(%b[])%s*(.*)$")
        local want, got = {}, {}
        for _, step in ipairs((Sim.Steps(sequence or text))) do
            want[#want + 1] = M.SpellName(step)
            if step:sub(1, 1) == "!" then
                want[#want + 1] = "unknown"
                break
            end
        end
        if want[#want] ~= "unknown" then
            want[#want + 1] = want[1]
        end
        for _ = 1, #want do
            local result = sim:Press(line, { combat = true, units = { target = ENEMY } })
            sim:Finish(true)
            got[#got + 1] = result.unknown and "unknown" or result.cast or "nothing"
        end
        Check(version.name .. ": every step in turn", table.concat(got, ", "), table.concat(want, ", "))
    end
end

-- Friendly clauses (one with both "help" and yourself): your target if it's a friend, else the enemy's
-- target if the clause looks there, else you. Never the friend under the mouse.
local friendly = 0

--- List the targets a friendly clause's spell goes wrong on, in or out of a fight, in any form.
-- @param text the whole line after /cast
-- @param clause the clause to judge; the line's others may cast something else
-- @return a list of what was targeted
local function WrongTargets(text, clause)
    local heal = clause:gsub("%b[]", ""):match("^%s*(.-)%s*$")
    local assist = clause:find("@targettarget", 1, true) and "targettarget" or "player"
    local wrong = {}
    for _, case in ipairs({
        { "a friend", { target = FRIEND, targettarget = FRIEND, mouseover = FRIEND }, nil },
        { "an enemy", { target = ENEMY, targettarget = FRIEND, mouseover = FRIEND }, assist },
        { "an enemy with no friend to hit", { target = ENEMY, targettarget = ENEMY, mouseover = FRIEND }, "player" },
        { "no target", { mouseover = FRIEND }, "player" },
        { "a dead friend", { target = DEAD_FRIEND, mouseover = FRIEND }, "player" },
    }) do
        local picked, bad = false, false
        for _, combat in ipairs({ false, true }) do
            for form = 0, 3 do
                local action, unit = Sim.Pick(text, { combat = combat, form = form, group = true, units = case[2] })
                if action == heal then
                    picked = true
                    bad = bad or unit ~= case[3]
                end
            end
        end
        if bad or not picked then
            wrong[#wrong + 1] = case[1]
        end
    end
    return wrong
end

for _, version in ipairs(versions) do
    for text in version.body:gmatch("/cast%s+([^\n]+)") do
        for _, clause in ipairs(M.Clauses(text)) do
            if clause:find("help", 1, true) and clause:find("@player", 1, true) then
                friendly = friendly + 1
                Check(version.name .. ": friend, then enemy's target, then you",
                    table.concat(WrongTargets(text, clause), "; "), "")
            end
        end
    end
end
-- And no cast line at all looks for a friend under the mouse.
local hovering = {}
for _, version in ipairs(versions) do
    for text in version.body:gmatch("/cast%a*%s+([^\n]+)") do
        for group in text:gmatch("%[(.-)%]") do
            if group:find("mouseover", 1, true) and group:find("help", 1, true) then
                hovering[#hovering + 1] = version.name
            end
        end
    end
end
Check("no cast on a friend under the mouse", table.concat(hovering, "; "), "")
Check("found the friendly macros", friendly > 20, true)

-- Two macros with the same sequence text share their place in it. On one key (the same job in two
-- stances) that helps; on two keys, pressing one would skip a step of the other.
local data = M.LoadData(root, M.ReadFile)
for class in pairs(data.classes) do
    local plan = M.ParseKeyPlan(M.ReadFile(root .. "/classes/" .. class .. "/keys.txt") or "")
    local slugs = { [""] = true }
    for _, entry in ipairs(plan.keys) do
        for _, slug in ipairs(entry.builds or {}) do
            slugs[slug] = true
        end
    end
    local shared = {}
    for slug in pairs(slugs) do
        local owner = {}
        for _, entry in ipairs(M.KeyPlanForBuild(plan, slug).keys) do
            for _, body in pairs(entry.kind == "macro" and bodies[class .. "/" .. entry.name] or {}) do
                local text = body:match("/castsequence%s+([^\n]+)")
                if text then
                    text = text:gsub("^%b[]%s*", "")
                    if owner[text] and owner[text].key ~= entry.key then
                        shared[#shared + 1] = string.format("%s: %s and %s", slug, owner[text].name, entry.name)
                    end
                    owner[text] = entry
                end
            end
        end
    end
    table.sort(shared)
    Check(class .. ": no two keys share a sequence", table.concat(shared, "; "), "")
end

-- Single macros, press by press ----------------------------------------------------------------

--- Press a macro several times, each cast going off, and list what each press did.
-- @param key class/slug
-- @param level the version
-- @param presses a list of worlds; a function in it is called with the simulator between presses
-- @return the casts: "-" for none, "?" for unknown, "A (+B?)" when B under it may go off too
local function Trace(key, level, presses)
    local body = assert((bodies[key] or {})[level], key .. " has no version at " .. level)
    local sim, out = Sim.New(), {}
    for _, world in ipairs(presses) do
        if type(world) == "function" then
            world(sim)
        else
            local result = sim:Press(body, world)
            sim:Finish(true)
            local also = #result.maybe > 0 and " (+" .. table.concat(result.maybe, ", ") .. "?)" or ""
            out[#out + 1] = result.unknown and "?" or (result.cast or "-") .. also
        end
    end
    return table.concat(out, ", ")
end

--- Spells below taken to use the global cooldown, like other casts of their kind: two of these never go
-- off in one press. Forever's tooltips don't say, so only the priest's casts, where it matters, are here.
local GCD = { ["Holy Fire"] = true, Penance = true, Smite = true }

--- A fight with an enemy targeted.
-- @param spells what isn't ready: name -> "cooldown", "dark", "cost" or "range"
local function Fight(spells)
    return { combat = true, group = true, units = { target = ENEMY, pet = FRIEND },
        equipped = { shields = true }, spells = spells, gcd = GCD }
end

--- Before the fight, with an enemy targeted from a distance.
-- @param spells as in Fight
local function Pull(spells)
    return { units = { target = ENEMY, pet = FRIEND }, equipped = { shields = true }, spells = spells, gcd = GCD }
end

Check("warrior Solo Main: waits for Overpower, and a new target starts with Rend",
    Trace("warrior/solo-main", 12, { Pull({ Rend = "range" }), Fight(), Fight({ Overpower = "dark" }),
        Fight({ Overpower = "dark" }), Fight(), Fight(), Sim.TargetChanged, Fight() }),
    "Charge, Rend, -, -, Overpower, Rend, Rend")
Check("warrior Thunder Shout: a new target keeps its place, a new fight doesn't",
    Trace("warrior/thunder-shout", 14, { Fight(), Sim.TargetChanged, Fight(), Fight(), Sim.LeftCombat, Fight() }),
    "Thunder Clap, Demoralizing Shout, Thunder Clap, Thunder Clap")
Check("warrior Bloodrage Shout: with no rage yet, the shout takes a second press",
    Trace("warrior/bloodrage-shout", 10, { Fight({ ["Battle Shout"] = "cost" }), Fight({ Bloodrage = "cooldown" }) }),
    "Bloodrage, Battle Shout")
Check("warrior Bloodrage Shout: with rage in hand, one press may do both",
    Trace("warrior/bloodrage-shout", 10, { Fight() }), "Bloodrage (+Battle Shout?)")
Check("warrior Tank Main: Shield Block may come with Sunder Armor, and isn't known without the rage for it",
    Trace("warrior/tank-main", 16, { Fight(), Fight({ ["Sunder Armor"] = "cost" }) }), "Sunder Armor (+Shield Block?), ?")
Check("warrior Revenge Block: Revenge when Shield Block waits",
    Trace("warrior/revenge-block", 16, { Fight(), Fight({ Revenge = "dark" }), Fight({ ["Shield Block"] = "cooldown" }),
        Fight({ ["Shield Block"] = "cooldown", Revenge = "dark" }) }),
    "Shield Block (+Revenge?), Shield Block, Revenge, -")
Check("paladin Solo Main: Judgement while Holy Strike waits, nothing without a seal",
    Trace("paladin/solo-main", 6, { Fight(), Fight({ ["Holy Strike"] = "cooldown" }),
        Fight({ ["Holy Strike"] = "cooldown", Judgement = "dark" }), Fight({ Judgement = "dark" }) }),
    "Holy Strike (+Judgement?), Judgement, -, Holy Strike")
Check("paladin Tank Main: Holy Shield first",
    Trace("paladin/tank-main", 30, { Fight({ Judgement = "cooldown", ["Holy Strike"] = "cooldown" }),
        Fight({ ["Holy Shield"] = "cooldown", Judgement = "cooldown" }),
        Fight({ ["Holy Shield"] = "cooldown", ["Holy Strike"] = "cooldown" }) }), "Holy Shield, Holy Strike, Judgement")
Check("hunter Solo Main: mark, sting, then shots; a shot that waits leaves Auto Shot",
    Trace("hunter/solo-main", 20, { Pull(), Fight(), Fight(), Fight({ ["Arcane Shot"] = "cooldown" }), Fight(),
        Sim.TargetChanged, Fight() }),
    "Hunter's Mark (+Auto Shot?), Serpent Sting (+Auto Shot?), Aimed Shot (+Auto Shot?), Auto Shot, "
        .. "Arcane Shot (+Auto Shot?), Hunter's Mark (+Auto Shot?)")
Check("hunter Survival melee: Raptor Strike while Strider Kick waits",
    Trace("hunter/survival-melee", 30, { Fight(), Fight({ ["Strider Kick"] = "cooldown" }) }),
    "Strider Kick (+Raptor Strike?), Raptor Strike")
Check("hunter Pet: call, heal, revive", Trace("hunter/pet", 12, { { units = {} }, { units = { pet = FRIEND } },
    { channeling = true, units = { pet = FRIEND } }, { units = { pet = DEAD_FRIEND } } }),
    "Call Pet, Mend Pet, -, Revive Pet")
Check("warlock Bane then Bolts: Bane once per target",
    Trace("warlock/bane-then-bolts", 8, { Pull(), Fight(), Fight(), Sim.TargetChanged, Fight() }),
    "Bane of Agony, Shadow Bolt, Shadow Bolt, Bane of Agony")
Check("priest Disc Solo Main: Penance, then the sequence while it waits",
    Trace("priest/disc-solo-main", 41, { Pull(), Fight(), Fight({ Penance = "cooldown" }), Fight({ Penance = "cooldown" }),
        Fight({ Penance = "cooldown" }) }), "Holy Fire, Penance, Smite, Smite, Shoot")
Check("rogue Cold Blood: Eviscerate may come on the same press",
    Trace("rogue/cold-blood-eviscerate", 25, { Fight(), Fight({ ["Cold Blood"] = "cooldown" }) }),
    "Cold Blood (+Eviscerate?), Eviscerate")

if failures > 0 then
    print(failures .. " failed")
    os.exit(1)
end
print("all passed")
