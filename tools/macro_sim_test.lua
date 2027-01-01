--- Tests for tools/macro_sim.lua, with small made-up macros. Plain lua5.1, no runner: each Check
-- prints ok or FAIL, and the file exits 1 when any failed. tools/macro_press_test.lua presses the
-- repo's own macros.

local here = (arg and arg[0] or "tools/macro_sim_test.lua"):match("^(.*)/[^/]*$") or "."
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
        print(string.format("FAIL  %s: got %s, want %s", name, tostring(got), tostring(want)))
    end
end

--- What a command's text picks, as "action>unit", or "nothing".
-- @param text everything after the command word
-- @param world the state to read it in
-- @return the pick as text
local function Pick(text, world)
    local action, unit = Sim.Pick(text, world or {})
    return action and (action .. ">" .. (unit or "-")) or "nothing"
end

--- Press a macro once and let what it cast finish.
-- @param sim the simulator
-- @param body the macro's text
-- @param world the state to press it in
-- @return the spell cast, or "nothing", or "unknown"
local function Tap(sim, body, world)
    local result = sim:Press(body, world or {})
    sim:Finish(true)
    return result.unknown and "unknown" or result.cast or "nothing"
end

local FRIEND, ENEMY = { help = true }, { harm = true }

-- Conditions -----------------------------------------------------------------------------------
Check("pick: no condition", Pick("Rend"), "Rend>-")
Check("pick: empty brackets are always true", Pick("[] Rend"), "Rend>-")
Check("pick: combat is false outside a fight", Pick("[combat] Rend"), "nothing")
Check("pick: combat is true in a fight", Pick("[combat] Rend", { combat = true }), "Rend>-")
Check("pick: the next clause", Pick("[combat] Rend; Charge"), "Charge>-")
Check("pick: every condition has to hold", Pick("[combat,group] Rend", { combat = true }), "nothing")
Check("pick: no target isn't help", Pick("[help] Heal"), "nothing")
Check("pick: no target is nohelp", Pick("[nohelp] Heal"), "Heal>-")
Check("pick: a friend", Pick("[help,nodead] Heal", { units = { target = FRIEND } }), "Heal>-")
Check("pick: a dead friend", Pick("[help,nodead] Heal", { units = { target = { help = true, dead = true } } }), "nothing")
Check("pick: the enemy's target", Pick("[help][@targettarget,help][@player] Heal",
    { units = { target = ENEMY, targettarget = FRIEND } }), "Heal>targettarget")
Check("pick: yourself", Pick("[help][@targettarget,help][@player] Heal", { units = { target = ENEMY } }), "Heal>player")
Check("pick: you're always there", Pick("[@player,help,nodead,exists] Heal"), "Heal>player")
Check("pick: target= is @", Pick("[target=player] Heal"), "Heal>player")
Check("pick: harm", Pick("[harm] Rend", { units = { target = ENEMY } }), "Rend>-")
Check("pick: stance number", Pick("[stance:2] Rend", { form = 2 }), "Rend>-")
Check("pick: either stance", Pick("[stance:1/2] Rend", { form = 2 }), "Rend>-")
Check("pick: another stance", Pick("[nostance:1] Rend", { form = 2 }), "Rend>-")
Check("pick: any form", Pick("[form] Rend", { form = 0 }), "nothing")
Check("pick: equipped", Pick("[equipped:Shields] Block", { equipped = { shields = true } }), "Block>-")
Check("pick: not equipped", Pick("[equipped:Shields] Block"), "nothing")
Check("pick: stealth", Pick("[stealth] Garrote", { stealth = true }), "Garrote>-")
Check("pick: channeling", Pick("[nochanneling] Smite", { channeling = true }), "nothing")
Check("pick: no pet", Pick("[nopet] Call Pet"), "Call Pet>-")
Check("pick: a pet", Pick("[pet] Mend Pet", { units = { pet = FRIEND } }), "Mend Pet>-")
Check("pick: a condition it can't judge is an error", pcall(Sim.Pick, "[swimming] Rend", {}), false)
Check("pick: brackets that don't pair are an error", pcall(Sim.Pick, "[combat Rend", {}), false)

-- Cast lines -----------------------------------------------------------------------------------
local TWO = "#showtooltip\n/startattack\n/cast Holy Strike\n/cast Judgement"
local sim = Sim.New()
Check("press: the first line", Tap(sim, TWO), "Holy Strike")
Check("press: a line on cooldown lets the next one cast", Tap(sim, TWO, { spells = { ["Holy Strike"] = "cooldown" } }), "Judgement")
Check("press: a dark line stops the ones under it", Tap(sim, TWO, { spells = { ["Holy Strike"] = "dark" } }), "nothing")
Check("press: too little mana is unknown", Tap(sim, TWO, { spells = { ["Holy Strike"] = "cost" } }), "unknown")
Check("press: too little mana on the last line is nothing", Tap(sim, TWO,
    { spells = { ["Holy Strike"] = "cooldown", Judgement = "cost" } }), "nothing")
Check("press: all on cooldown", Tap(sim, TWO, { spells = { ["Holy Strike"] = "cooldown", Judgement = "cooldown" } }), "nothing")
Check("press: a made-up spell state is an error", pcall(sim.Press, sim, TWO, { spells = { ["Holy Strike"] = "tired" } }), false)
local both = sim:Press(TWO, {})
Check("press: the line under a cast may go off too", both.cast .. "+" .. table.concat(both.maybe, ","), "Holy Strike+Judgement")
sim:Finish(true)
Check("press: but not when both use the global cooldown",
    #sim:Press(TWO, { gcd = { ["Holy Strike"] = true, Judgement = true } }).maybe, 0)
sim:Finish(true)
Check("press: nor when it's on cooldown", #sim:Press(TWO, { spells = { Judgement = "cooldown" } }).maybe, 0)
sim:Finish(true)
Check("press: out of range above another line is unknown", Tap(sim, TWO, { spells = { ["Holy Strike"] = "range" } }), "unknown")
Check("press: a command it doesn't know is an error", pcall(sim.Press, sim, "/castrandom Rend, Charge", {}), false)
Check("press: even when its conditions fail", pcall(sim.Press, sim, "/use [combat] Rend", {}), false)
Check("press: set up a cast that's going", sim:Press("/cast Smite", {}).cast, "Smite")
Check("press: nothing casts while a cast is going", sim:Press(TWO, {}).cast, nil)
Check("press: /stopcasting frees it", sim:Press("/stopcasting\n/cast Counterspell", {}).cast, "Counterspell")
sim:Finish(true)
Check("press: a leading ! isn't part of the name", Tap(sim, "/cast !Auto Shot"), "Auto Shot")
Check("press: the unit", sim:Press("/cast [@player] Heal", {}).unit, "player")
sim:Finish(true)
Check("press: /stopmacro stops", Tap(sim, "/stopmacro [nogroup]\n/cast Rend"), "nothing")
Check("press: /stopmacro that doesn't apply", Tap(sim, "/stopmacro [nogroup]\n/cast Rend", { group = true }), "Rend")
local other = sim:Press("/startattack\n/tm [@mouseover,exists][] !8", { units = { mouseover = ENEMY } })
Check("press: other commands are noted", #other.commands, 2)
Check("press: with their unit", other.commands[2].unit, "mouseover")
Check("press: a command whose conditions fail isn't", #sim:Press("/petattack [combat]", {}).commands, 0)
Check("press: chat is sent as typed", sim:Press("/p Wait; drinking", {}).commands[1].action, "Wait; drinking")

-- Sequences ------------------------------------------------------------------------------------
local SEQ = "/castsequence reset=target/combat Bane, Bolt, Bolt"
sim = Sim.New()
Check("sequence: first step", Tap(sim, SEQ), "Bane")
Check("sequence: second step", Tap(sim, SEQ), "Bolt")
Check("sequence: third step", Tap(sim, SEQ), "Bolt")
Check("sequence: starts over after the last", Tap(sim, SEQ), "Bane")
Check("sequence: a step on cooldown holds it", Tap(sim, SEQ, { spells = { Bolt = "cooldown" } }), "nothing")
Check("sequence: and is still next", Tap(sim, SEQ), "Bolt")
Check("sequence: a line under a step on cooldown casts",
    Tap(sim, SEQ .. "\n/cast Shoot", { spells = { Bolt = "cooldown" } }), "Shoot")
sim:TargetChanged()
Check("sequence: a new target starts it over", Tap(sim, SEQ), "Bane")
sim:LeftCombat()
Check("sequence: leaving the fight starts it over", Tap(sim, SEQ), "Bane")
sim:Died()
Check("sequence: dying starts it over", Tap(sim, SEQ), "Bane")

local COMBAT = "/castsequence reset=combat Clap, Shout"
Check("sequence: reset=combat", Tap(sim, COMBAT), "Clap")
sim:TargetChanged()
Check("sequence: reset=combat keeps its place on a new target", Tap(sim, COMBAT), "Shout")
Check("sequence: no reset at all", Tap(sim, "/castsequence Clap, Shout"), "Clap")
sim:TargetChanged()
sim:LeftCombat()
Check("sequence: keeps its place through both", Tap(sim, "/castsequence Clap, Shout"), "Shout")

sim = Sim.New()
sim:Press(SEQ, {})
sim:Finish(false)
Check("sequence: an interrupted cast doesn't count", Tap(sim, SEQ), "Bane")
sim:Press(SEQ, {})
sim:TargetChanged()
sim:Finish(true)
Check("sequence: a new target during a cast still starts it over", Tap(sim, SEQ), "Bane")
sim:Press(SEQ, {})
Check("sequence: waits while its cast is going", sim:Press(SEQ, {}).cast, nil)
sim:Finish(true)
sim:CastElsewhere("Bolt", true)
Check("sequence: the step cast from another key counts", Tap(sim, SEQ), "Bane")

sim = Sim.New()
sim:CastElsewhere("Bane", true)
Check("sequence: but not before the sequence has started", Tap(sim, SEQ), "Bane")
Check("sequence: two macros with the same text share their place", Tap(sim, "/startattack\n" .. SEQ), "Bolt")
Check("sequence: conditions aren't part of the text",
    Tap(sim, "/castsequence [nocombat] reset=target/combat Bane, Bolt, Bolt"), "Bolt")
Check("sequence: conditions are read", Tap(sim, "/castsequence [combat] Bane, Bolt"), "nothing")
Check("sequence: a dark step stops the lines under it",
    Tap(sim, SEQ .. "\n/cast Shoot", { spells = { Bane = "dark" } }), "nothing")

local WAND = "/castsequence reset=target Pain, !Shoot, !Shoot"
sim = Sim.New()
Check("sequence: before a ! step", Tap(sim, WAND), "Pain")
Check("sequence: the ! step", Tap(sim, WAND), "Shoot")
Check("sequence: whether a ! step counts is unknown", Tap(sim, WAND), "unknown")
sim:TargetChanged()
Check("sequence: known again after a reset", Tap(sim, WAND), "Pain")

local UNDER = "/cast Charge\n/castsequence reset=target Rend, Slam"
sim = Sim.New()
Check("sequence: under a cast", table.concat(sim:Press(UNDER, {}).maybe, ","), "Rend")
sim:Finish(true)
Check("sequence: then its place isn't known", Tap(sim, UNDER, { spells = { Charge = "cooldown" } }), "unknown")
Check("sequence: nor under another cast", table.concat(sim:Press(UNDER, {}).maybe, ","), "a step of its sequence")
sim:Finish(true)
sim:TargetChanged()
Check("sequence: until a reset", Tap(sim, UNDER, { spells = { Charge = "cooldown" } }), "Rend")

sim = Sim.New()
Check("sequence: under a line out of range", Tap(sim, UNDER, { spells = { Charge = "range" } }), "unknown")
Check("sequence: its place isn't known then either", Tap(sim, UNDER, { spells = { Charge = "cooldown" } }), "unknown")

Check("sequence: a timed reset isn't simulated", pcall(sim.Press, sim, "/castsequence reset=6 Clap, Shout", {}), false)
Check("sequence: nor a reset by a held key", pcall(sim.Press, sim, "/castsequence reset=shift Clap, Shout", {}), false)
Check("sequence: the steps of a text", table.concat(Sim.Steps("reset=combat Clap,  Shout"), "|"), "Clap|Shout")

if failures > 0 then
    print(failures .. " failed")
    os.exit(1)
end
print("all passed")
