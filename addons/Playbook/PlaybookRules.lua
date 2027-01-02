--- Playbook's rules: who the character is, each macro's status, which rows show, and which
-- in-game macro is Playbook's own. Pure: no game calls. Playbook.lua reads the game and passes
-- what it read in, so all of this runs and is tested under plain lua5.1.
local _, ns = ...
ns = ns or {}

local R = {}
ns.Rules = R

--- The class of macros every class can use (classes/any/ in the repo).
R.ANY = "any"

--- Statuses: the word the list shows, its color, and whether the row is greyed (can't be ticked).
R.STATUS = {
    ready = { text = "Ready", color = "ffffff" },
    on = { text = "On", color = "44ff44" },
    update = { text = "Update", color = "f5c542" },
    edited = { text = "Edited", color = "ff9a3c" },
    unsure = { text = "Name taken", color = "ff9a3c" },
    level = { text = "Level %d", color = "aaaaaa", grey = true },
    train = { text = "Train it", color = "aaaaaa", grey = true },
    quest = { text = "Quest", color = "aaaaaa", grey = true },
    talent = { text = "Talent", color = "aaaaaa", grey = true },
    pet = { text = "Pet", color = "aaaaaa", grey = true },
    race = { text = "%s only", color = "aaaaaa", grey = true },
    learn = { text = "Not learned", color = "aaaaaa", grey = true },
}

--- What each status means, for the row's tooltip.
R.WHY = {
    ready = "You can turn it on: tick it.",
    on = "It's on this character, and current.",
    update = "It's on, and Playbook has a newer version. Update keeps your bar buttons.",
    edited = "It's on, and you changed it in the macro window. Playbook asks before it changes it.",
    unsure = "More than one macro has this name, so Playbook can't tell which is its own. Rename or "
        .. "delete one in the macro window (/macro).",
    level = "A spell it uses comes at level %d.",
    train = "You're the level for %s; buy it from your class trainer.",
    quest = "%s comes from your level %d class quest.",
    questAny = "%s comes from a class quest.",
    talent = "%s is a talent.",
    pet = "%s is your pet's.",
    race = "It uses a racial only %s have.",
    learn = "You don't know %s yet.",
}

--- Macro text made comparable: "\r\n" and "\r" become "\n", and newlines at the end are
-- dropped (the game adds one when it saves macros; seen in the test build).
-- @param body macro text, or nil
-- @return the comparable text, or nil
function R.Normalize(body)
    if body == nil then
        return nil
    end
    return (body:gsub("\r\n", "\n"):gsub("\r", "\n"):gsub("\n+$", ""))
end

--- The data's class for UnitClass's token.
-- @param token such as "WARRIOR"
-- @param data ns.Data
-- @return the class row { slug, name, trees }, or nil
function R.Class(token, data)
    local slug = (token or ""):lower()
    for _, row in ipairs(data.classes) do
        if row[1] == slug then
            return row
        end
    end
    return nil
end

--- The data's race for UnitRace's token. Two races can share a token (both Skyborne), so the
-- faction picks between them.
-- @param token UnitRace's second return, such as "Scourge"
-- @param faction UnitFactionGroup's first return, such as "Horde"
-- @param data ns.Data
-- @return the race row { slug, name, faction, token }, or nil
function R.Race(token, faction, data)
    local wanted, found = (token or ""):upper(), {}
    for _, row in ipairs(data.races) do
        if row[4] ~= "" and row[4] == wanted then
            found[#found + 1] = row
        end
    end
    if #found > 1 then
        for _, row in ipairs(found) do
            if row[3] == faction then
                return row
            end
        end
        return nil
    end
    return found[1]
end

--- The Tree dropdown's choices: "Any tree", then the class's trees.
-- @param class the class row
-- @return list of { slug, label }
function R.TreeChoices(class)
    local choices = { { R.ANY, "Any tree" } }
    for _, tree in ipairs(class and class[3] or {}) do
        choices[#choices + 1] = { tree[1], tree[2] }
    end
    return choices
end

--- The Show dropdown's choices. (What's on the character has its own menu line, Turned on.)
R.SHOW_CHOICES = { { "all", "Everything" }, { "ready", "Ready now" } }

--- The menu keys that aren't categories: the player's class, everything turned on, and the
-- class's key plans.
R.CLASS, R.TURNED_ON, R.KEY_PLANS, R.TALENTS, R.TRAINER = "class", "on", "keys", "talents", "trainer"
R.PLAY = "play"
--- The menu keys with a screen of their own, in menu order.
R.SCREENS = { R.KEY_PLANS, R.TALENTS, R.TRAINER, R.PLAY }

--- Whether a macro suits the chosen tree.
-- @param macro a data macro
-- @param tree a tree slug, or "any" for every tree
-- @return true when it shows
function R.InTree(macro, tree)
    if tree == R.ANY then
        return true
    end
    for _, slug in ipairs(macro.trees) do
        if slug == R.ANY or slug == tree then
            return true
        end
    end
    return false
end

--- The readable list of race names: "Orc", "Orc and Troll", "Dwarf, Gnome and Human".
-- @param slugs race slugs
-- @param data ns.Data
-- @return the text
function R.RaceNames(slugs, data)
    local names = {}
    for _, slug in ipairs(slugs) do
        local name = slug
        for _, row in ipairs(data.races) do
            if row[1] == slug then
                name = row[2]
            end
        end
        names[#names + 1] = name
    end
    if #names <= 1 then
        return names[1] or ""
    end
    return table.concat(names, ", ", 1, #names - 1) .. " and " .. names[#names]
end

--- Find Playbook's own macro among the character's macros.
-- Looks for the stored name with the stored text (line endings and end newlines ignored). With no
-- exact match, one macro of that name is the same macro, edited in the macro window; two or more
-- can't be told apart.
-- @param made { name, body, icon }: what Playbook wrote, or nil
-- @param macros the character's macros: list of { index, name, body }
-- @param dataBody the macro's current text in Playbook's data, or nil
-- @param wantIcon the icon Playbook would give it now, or nil not to compare icons
-- @param wantName the name Playbook would give it now, or nil not to compare names
-- @return { index, state = "on"|"update"|"edited" } or { state = "unsure" }, or nil when it's gone
function R.Owned(made, macros, dataBody, wantIcon, wantName)
    if made == nil then
        return nil
    end
    local stored, named = R.Normalize(made.body), {}
    for _, macro in ipairs(macros) do
        if macro.name == made.name then
            if R.Normalize(macro.body) == stored then
                -- A newer text or name, or a different icon (an icon name fixed in the data), is an Update.
                local current = (dataBody == nil or R.Normalize(dataBody) == stored)
                    and (wantIcon == nil or made.icon == nil or made.icon == wantIcon)
                    and (wantName == nil or made.name == wantName)
                return { index = macro.index, state = current and "on" or "update" }
            end
            named[#named + 1] = macro
        end
    end
    if #named == 1 then
        return { index = named[1].index, state = "edited" }
    elseif #named > 1 then
        return { state = "unsure" }
    end
    return nil
end

--- Whether any macro, account or character, already has a name.
-- @param name the name
-- @param names set of every macro name in the game (name -> true)
-- @return true when taken
function R.NameInUse(name, names)
    return names[name] == true
end

--- Why a macro can't be turned on yet, from the first spell this character doesn't know.
-- The spellbook decides whether a spell is known; Playbook's data only explains a missing one.
-- @param macro a data macro
-- @param who { level, known = function(name, how) -> bool }
-- @return status key, its value (a level or a spell name) and, for a quest, the quest's level; or nil
-- when every spell is known
local function MissingSpell(macro, who)
    local later, first
    for _, spell in ipairs(macro.spells) do
        local name, level, how = spell[1], spell[2], spell[3]
        if not who.known(name, how) then
            if level and level > who.level then
                later = math.max(later or 0, level)
            end
            first = first or spell
        end
    end
    if later then
        return "level", later
    end
    if not first then
        return nil
    end
    local how = first[3]
    if how == "talent" then
        return "talent", first[1]
    elseif how == "quest" then
        return "quest", first[1], first[2]
    elseif how:match("^pet") then
        return "pet", first[1]
    elseif how == "racial" then
        return "learn", first[1]
    end
    return "train", first[1]
end

--- Whether a macro's race list includes the character's race.
-- @param macro a data macro with races
-- @param race the character's race slug, or nil when unknown
-- @return true when listed
local function HasRace(macro, race)
    for _, listed in ipairs(macro.races) do
        if listed == race then
            return true
        end
    end
    return false
end

--- One macro's status for this character.
-- @param macro a data macro
-- @param who { class, race (slug or nil), level, known = function(name, how) -> bool }
-- @param owned from R.Owned, or nil
-- @param data ns.Data
-- @return { key, text, color, grey, why }
function R.Status(macro, who, owned, data)
    local key, value, questLevel
    if owned then
        key = owned.state
    elseif #macro.races > 0 and not HasRace(macro, who.race) then
        key, value = "race", R.RaceNames(macro.races, data)
    elseif #macro.spells == 0 then
        if macro.level > who.level then
            key, value = "level", macro.level
        else
            key = "ready"
        end
    else
        key, value, questLevel = MissingSpell(macro, who)
        key = key or "ready"
    end
    local look = R.STATUS[key]
    return { key = key, text = look.text:format(value), color = look.color, grey = look.grey == true,
        why = R.Why(key, value, questLevel) }
end

--- The sentence that says why something can't be used yet.
-- @param key a status key (R.WHY)
-- @param value its value (a spell name, level or race names)
-- @param questLevel for "quest": the level of the quest that teaches it, or nil when unknown
-- @return the sentence
function R.Why(key, value, questLevel)
    if key == "quest" and not questLevel then
        key = "questAny"
    end
    return R.WHY[key]:format(value, questLevel)
end

--- Whether a status matches the Show dropdown.
-- @param key a status key
-- @param show "all", or "ready" (can be used now)
-- @return true when the row shows
function R.Shown(key, show)
    if show == "ready" then
        return not R.STATUS[key].grey
    end
    return true
end

--- A category's label, such as "Party & raid".
-- @param data ns.Data
-- @param slug a category slug
-- @return the label, or the slug when the data has none
function R.CategoryLabel(data, slug)
    for _, row in ipairs(data.categories or {}) do
        if row[1] == slug then
            return row[2]
        end
    end
    return slug
end

--- Which menu line a macro belongs to: the class, or its category.
-- @param macro a data macro
-- @return R.CLASS or a category slug
local function MenuKey(macro)
    if macro.class == R.ANY then
        return macro.category or R.ANY
    end
    return R.CLASS
end

--- Whether a macro is for this character at all: its class, or every class.
-- @param macro a data macro
-- @param who { class }
-- @return true when it is
local function ForWho(macro, who)
    return macro.class == who.class or macro.class == R.ANY
end

--- Whether the class has a macro for some trees only (so the Tree dropdown does something).
-- @param data ns.Data
-- @param class a class slug
-- @return true when one does
function R.HasTrees(data, class)
    for _, macro in ipairs(data.macros) do
        if macro.class == class and macro.trees[1] ~= R.ANY then
            return true
        end
    end
    return false
end

--- The left menu: the class, then each category that has macros (in data order), then
-- Turned on. Each line counts its macros, and the macros there waiting for an update.
-- @param data ns.Data
-- @param who { class, className }
-- @param ownedFor function(macro) -> R.Owned result or nil
-- @return list of { key, label, count, updates }
function R.Menu(data, who, ownedFor)
    local items = { { key = R.CLASS, label = who.className, count = 0, updates = 0 } }
    for _, row in ipairs(data.categories or {}) do
        items[#items + 1] = { key = row[1], label = row[2], count = 0, updates = 0 }
    end
    local on = { key = R.TURNED_ON, label = "Turned on", count = 0, updates = 0 }
    local byKey = {}
    for _, item in ipairs(items) do
        byKey[item.key] = item
    end
    for _, macro in ipairs(data.macros) do
        local item = ForWho(macro, who) and byKey[MenuKey(macro)]
        if item then
            local owned = ownedFor(macro)
            local waiting = owned and owned.state == "update" and 1 or 0
            item.count = item.count + 1
            item.updates = item.updates + waiting
            if owned then
                on.count = on.count + 1
                on.updates = on.updates + waiting
            end
        end
    end
    local menu = {}
    for _, item in ipairs(items) do
        if item.count > 0 or item.key == R.CLASS then
            menu[#menu + 1] = item
        end
        if item.key == R.CLASS and R.KeyBlock(data, who.class) then
            menu[#menu + 1] = { key = R.KEY_PLANS, label = "Key Plans", updates = 0 }
        end
        if item.key == R.CLASS and R.TalentBuilds(data, who.class) then
            menu[#menu + 1] = { key = R.TALENTS, label = "Talents", updates = 0 }
        end
        if item.key == R.CLASS and R.TrainerList(data, who.class) then
            menu[#menu + 1] = { key = R.TRAINER, label = "Trainer", updates = 0 }
        end
        if item.key == R.CLASS and data.play and data.play[who.class] then
            menu[#menu + 1] = { key = R.PLAY, label = "How to Play", updates = 0 }
        end
    end
    menu[#menu + 1] = on
    return menu
end

--- The list for one menu line, in level then name order. The class line follows the Tree and
-- Show dropdowns; a category follows Show; Turned on lists every macro this character has from
-- Playbook, each tagged with where it's from.
-- @param data ns.Data
-- @param who { class, className, race, level, known }
-- @param view { category = R.CLASS, a category slug or R.TURNED_ON; tree; show }
-- @param ownedFor function(macro) -> R.Owned result or nil
-- @return list of { macro, status, owned, tag }
function R.Rows(data, who, view, ownedFor)
    local rows = {}
    for _, macro in ipairs(data.macros) do
        local key = MenuKey(macro)
        local wanted = ForWho(macro, who)
            and (view.category == R.TURNED_ON or key == view.category)
            and (view.category ~= R.CLASS or R.InTree(macro, view.tree))
        if wanted then
            local owned = ownedFor(macro)
            local status = R.Status(macro, who, owned, data)
            local shown
            if view.category == R.TURNED_ON then
                shown = owned ~= nil
            else
                shown = R.Shown(status.key, view.show)
            end
            if shown then
                rows[#rows + 1] = { macro = macro, status = status, owned = owned,
                    tag = key == R.CLASS and who.className or R.CategoryLabel(data, key) }
            end
        end
    end
    table.sort(rows, function(a, b)
        if a.macro.level ~= b.macro.level then
            return a.macro.level < b.macro.level
        end
        return a.macro.name:lower() < b.macro.name:lower()
    end)
    return rows
end

--- Whether the character knows every spell in a list.
-- @param spells list of { name, level, how }
-- @param who { known = function(name, how) -> bool }
-- @return true when all are known
local function KnowsAll(spells, who)
    for _, spell in ipairs(spells) do
        if not who.known(spell[1], spell[3]) then
            return false
        end
    end
    return true
end

-- How many levels early a talent can come: the Legacy talent Talented gives talent points from level 5, not 10.
R.TALENTS_EARLY = 5

--- Whether a character is the level for a later version of a macro. One that adds a talent's spell can
-- come early, as the talent can (its spells must be known either way).
-- @param step the version { level, spells }
-- @param before the spells of the version before it
-- @param level the character's level
-- @return true when it is
local function LevelReached(step, before, level)
    if step.level <= level then
        return true
    end
    local had = {}
    for _, spell in ipairs(before) do
        had[spell[1]] = true
    end
    for _, spell in ipairs(step.spells) do
        if spell[3] == "talent" and not had[spell[1]] then
            return step.level - R.TALENTS_EARLY <= level
        end
    end
    return false
end

--- The version of a macro this character should have: the highest later version (steps) whose
-- level is reached (LevelReached) and whose spells are all known, else the macro's own text. A new version shows
-- as an Update (R.Owned compares against this text), which rewrites the macro in place.
-- @param macro a data macro, maybe with steps = { { level, body, spells }, ... } (levels going up)
-- @param who { level, known }
-- @return the macro itself when it has no steps; else a copy with body and spells of the version,
--   version (its level, nil for the macro's own text), nextLevel (the next step's level, or nil)
--   and nextSpell (a spell of that step still to learn once its level is reached, or nil)
function R.Current(macro, who)
    if not macro.steps or #macro.steps == 0 then
        return macro
    end
    local copy = {}
    for key, value in pairs(macro) do
        copy[key] = value
    end
    for i, step in ipairs(macro.steps) do
        local before = i > 1 and macro.steps[i - 1].spells or macro.spells
        if LevelReached(step, before, who.level) and KnowsAll(step.spells, who) then
            copy.body, copy.spells, copy.version = step.body, step.spells, step.level
        elseif not copy.nextLevel and step.level > (copy.version or 0) then
            copy.nextLevel = step.level
            if step.level <= who.level then
                for _, spell in ipairs(step.spells) do
                    if not copy.nextSpell and not who.known(spell[1], spell[3]) then
                        copy.nextSpell = spell[1]
                    end
                end
            end
        end
    end
    if copy.nextLevel and copy.version and copy.nextLevel <= copy.version then
        copy.nextLevel, copy.nextSpell = nil, nil -- a later step was reached after all
    end
    return copy
end

--- Playbook's data with every macro at its current version for this character.
-- @param data ns.Data
-- @param who { level, known }
-- @return a shallow copy of data whose macros are R.Current's results
function R.Versions(data, who)
    local copy = {}
    for key, value in pairs(data) do
        copy[key] = value
    end
    copy.macros = {}
    for i, macro in ipairs(data.macros) do
        copy.macros[i] = R.Current(macro, who)
    end
    return copy
end

-- Talent plans ---------------------------------------------------------------------------------
-- A class's talent plan is a list of steps, each raising one talent to a rank, in the order the
-- points are spent. The tools check every point against the game's trees; Playbook only shows them.

--- A class's talent builds from Playbook's data.
-- @param data ns.Data
-- @param class a class slug
-- @return list of { slug, label, steps }, or nil
function R.TalentBuilds(data, class)
    return data.talents and data.talents[class] or nil
end

--- A build by slug, else the first.
-- @param builds from R.TalentBuilds
-- @param slug a build slug, or nil
-- @return the build
function R.TalentBuildFor(builds, slug)
    for _, build in ipairs(builds) do
        if build.slug == slug then
            return build
        end
    end
    return builds[1]
end

--- The mark a done step shows in place of its points: the game's green ready-check tick.
R.DONE_ICON = "Interface\\RaidFrame\\ReadyCheck-Ready"
R.DONE_MARK = "|T" .. R.DONE_ICON .. ":16|t"

--- How many points a step adds, as the row shows it: "+2", or the tick once it's done
-- (empty while it's not applied yet: the row draws that tick itself, in grey-green).
-- @param step a data step { from, to, first }
-- @param mine the character's progress on it (from R.TalentProgress), or nil when unknown
-- @return the text
function R.StepAdd(step, mine)
    if mine and mine.done then
        return mine.pending and "" or R.DONE_MARK
    end
    return "+" .. (mine and mine.left or step.to - step.from)
end

--- The total talent points spent once a step is done (its last point's number).
-- @param step a data step { from, to, first }
-- @return the number
function R.StepTotal(step)
    return step.first + step.to - step.from - 1
end

--- A step's name line: the talent, the rank it reaches, its tree and the total after it (or done).
-- @param step a data step { name, to, max, tree, from, first }
-- @param mine the character's progress on it, or nil when unknown
-- @return the text
function R.StepName(step, mine)
    if mine and mine.done then
        return string.format("%s %d/%d  |cff888888%s, %s|r", step.name, step.to, step.max, step.tree,
            mine.pending and "not applied yet" or "done")
    end
    return string.format("%s %d/%d  |cff888888%s, total %d|r", step.name, step.to, step.max, step.tree,
        mine and mine.total or R.StepTotal(step))
end

--- A step's details line: how many points to put in, the rank they reach and the total after.
-- @param step a data step { name, to, max, tree, from, first }
-- @param mine the character's progress on it, or nil when unknown
-- @return the text
function R.StepDetails(step, mine)
    if mine and mine.done then
        return string.format("%s: %s %d/%d (%s).", mine.pending and "Not applied yet" or "Done", step.name,
            step.to, step.max, step.tree)
    end
    local count = mine and mine.left or step.to - step.from
    return string.format("Add %d %s: %s %d/%d (%s). Total spent: %d.", count, count == 1 and "point" or "points",
        step.name, step.to, step.max, step.tree, mine and mine.total or R.StepTotal(step))
end

--- The line under a step's details: the rank the character has, else where the plan raised it.
-- @param step a data step { from, max }
-- @param mine the character's progress on it, or nil when unknown
-- @return the text, maybe empty
function R.StepMeta(step, mine)
    if mine and mine.rank > 0 then
        return string.format("You have %d/%d.", mine.rank, step.max)
    elseif step.from > 0 then
        return string.format("Raises it from %d/%d, earlier in the plan.", step.from, step.max)
    end
    return ""
end

--- What the character has done of a build. Each step is done once the talent's rank reaches the
-- step's; a point put in early counts toward the later step that raises the same talent.
-- @param steps a build's steps
-- @param talents the character's talents { { spell, name, rank, applied } } from the game (applied: how
--   many of the ranks are applied, nil for all), or nil when unknown
-- @return nil when talents is nil, else { steps = { { rank, done, pending, left, total } } (one per step,
--   pending when it's done but not applied yet, total being the points spent once it's done),
--   next = the first step not done (nil when all are),
--   spent = points spent, extra = points the build never asks for,
--   outside = the talents those are in { { spell, name, points (past the plan), planned } } }
function R.TalentProgress(steps, talents)
    if not talents then
        return nil
    end
    local bySpell, byName, spent = {}, {}, 0 -- the talents, by spell and by name
    for _, talent in ipairs(talents) do
        bySpell[talent.spell] = talent
        if talent.name then
            byName[talent.name:lower()] = talent
        end
        spent = spent + talent.rank
    end
    -- The build's top rank for each talent, by spell and by name like the ranks above.
    local topBySpell, topByName = {}, {}
    for _, step in ipairs(steps) do
        topBySpell[step.spell] = math.max(topBySpell[step.spell] or 0, step.to)
        topByName[step.name:lower()] = math.max(topByName[step.name:lower()] or 0, step.to)
    end
    local extra, outside = 0, {}
    for _, talent in ipairs(talents) do
        local top = topBySpell[talent.spell] or (talent.name and topByName[talent.name:lower()]) or 0
        if talent.rank > top then
            extra = extra + talent.rank - top
            outside[#outside + 1] = { spell = talent.spell, name = talent.name, points = talent.rank - top, planned = top }
        end
    end
    local progress = { steps = {}, spent = spent, extra = extra, outside = outside }
    local total = spent
    for i, step in ipairs(steps) do
        local talent = bySpell[step.spell] or byName[step.name:lower()]
        local rank = talent and talent.rank or 0
        local done = rank >= step.to
        local left = done and 0 or step.to - math.max(rank, step.from)
        total = total + left
        progress.steps[i] = { rank = rank, done = done, left = left, total = total,
            pending = done and (talent.applied or rank) < step.to }
        if not done and not progress.next then
            progress.next = i
        end
    end
    return progress
end

--- The status line over the list: points spent, the next step, and points outside the build.
-- @param steps a build's steps
-- @param progress from R.TalentProgress, or nil when unknown
-- @param staged true when some changes aren't applied in the game's talent window yet
-- @return the text, empty when unknown
function R.TalentStatus(steps, progress, staged)
    if not progress then
        return ""
    end
    -- One fact per line, the next talent first: a long talent name never breaks across lines.
    local text = (progress.next and "Next: " .. steps[progress.next].name .. "." or "Every step is done.")
        .. string.format(staged and "\n%d %s. Click Apply to save." or "\nYou've spent %d %s.", progress.spent,
            progress.spent == 1 and "point" or "points")
    if progress.extra == 1 then
        text = text .. "\n1 of them is outside this plan."
    elseif progress.extra > 1 then
        text = text .. string.format("\n%d of them are outside this plan.", progress.extra)
    end
    return text
end

-- The most talents outside the plan the details box names: two lines of it.
local OUTSIDE_NAMED = 4

--- A line for each talent with points the plan doesn't ask for: its name, its tree and how many.
-- @param progress from R.TalentProgress, or nil when unknown
-- @param trees the class's talents { { tree, spell, name } } from Playbook's data, or nil
-- @return list of texts, such as "Deflection (Retribution): 3"
function R.OutsideLines(progress, trees)
    local lines = {}
    for _, talent in ipairs(progress and progress.outside or {}) do
        local tree
        for _, row in ipairs(trees or {}) do
            if row[2] == talent.spell or (talent.name and row[3]:lower() == talent.name:lower()) then
                tree = row[1]
            end
        end
        lines[#lines + 1] = string.format(talent.planned > 0 and "%s%s: %d more than the plan's %d" or "%s%s: %d",
            talent.name or "A talent with no name", tree and " (" .. tree .. ")" or "", talent.points, talent.planned)
    end
    return lines
end

--- What the details box says about points outside the plan, until a talent is picked.
-- @param progress, trees as for R.OutsideLines
-- @return the text, empty when there are none
function R.OutsideText(progress, trees)
    local lines = R.OutsideLines(progress, trees)
    if #lines == 0 then
        return ""
    end
    local more = #lines - OUTSIDE_NAMED
    if more > 1 then
        lines[OUTSIDE_NAMED + 1] = string.format("and %d more talents", more)
    end
    return "Outside this plan: " .. table.concat(lines, "; ", 1, math.min(#lines, OUTSIDE_NAMED + 1)) .. "."
end

-- Trainer -----------------------------------------------------------------------------------------
-- What to buy from the class trainer, one row per rank in level order (classes/<class>/trainer.txt).

-- How each row's verdict reads, and its color.
R.TRAINER_HOW = {
    train = { label = "Train", color = "33dd33" },
    skip = { label = "Skip", color = "999999" },
    quest = { label = "Class quest", color = "ffd100" },
    start = { label = "You start with it", color = "ffd100" },
    book = { label = "From a book", color = "ffd100" },
    other = { label = "Not from the trainer", color = "ffd100" },
}

--- A class's trainer list from Playbook's data.
-- @param data ns.Data
-- @param class a class slug
-- @return list of rows, or nil when the class has none
function R.TrainerList(data, class)
    return data.trainer and data.trainer[class] or nil
end

--- The rows to show: a talent's spell only when the build takes that talent, and a build's own
-- verdict and why (row.alt) and where its keys use the spell (row.usesFor) in place of the usual
-- ones. The data rows are never changed.
-- @param list from R.TrainerList
-- @param build a talent build { slug, steps = { { name } } }, or nil
-- @return list of rows
function R.TrainerRows(list, build)
    local taken = {}
    for _, step in ipairs(build and build.steps or {}) do
        taken[step.name] = true
    end
    local rows = {}
    for _, row in ipairs(list) do
        if not row.talent or taken[row.name] then
            local own = build and row.alt and row.alt[build.slug]
            local uses = build and row.usesFor and row.usesFor[build.slug]
            if own or uses then
                local copy = {}
                for key, value in pairs(row) do
                    copy[key] = value
                end
                if own then
                    copy.how, copy.why = own.how, own.why
                end
                copy.uses = uses or copy.uses
                row = copy
            end
            rows[#rows + 1] = row
        end
    end
    return rows
end

--- Where the list opens: the first row of the highest level at or below the character's, so the
-- newest things to buy are on top.
-- @param rows from R.TrainerRows
-- @param level the character's level
-- @return a row index from 1, or 1 when no row is at or below that level
function R.TrainerStart(rows, level)
    local start, at = 1, nil
    for i, row in ipairs(rows) do
        if row.level <= level and row.level ~= at then
            start, at = i, row.level
        end
    end
    return start
end

--- The ranks the character has. A rank under one it has counts too: the game may only name the highest.
-- @param rows from R.TrainerRows
-- @param isKnown function(spell ID) -> true when the character has that rank
-- @return { [row] = true }
function R.TrainerLearned(rows, isKnown)
    local top, learned = {}, {} -- top: the highest rank known, by spell name
    for _, row in ipairs(rows) do
        if isKnown(row.spell) then
            top[row.name] = math.max(top[row.name] or 0, row.rank)
        end
    end
    for _, row in ipairs(rows) do
        if row.rank <= (top[row.name] or 0) then
            learned[row] = true
        end
    end
    return learned
end

--- The line over the list: the character's level, and what's left to train up to it. A later rank of a
-- talent's spell counts only once the character has the talent.
-- @param rows from R.TrainerRows
-- @param learned from R.TrainerLearned
-- @param level the character's level
-- @return the text
function R.TrainerStatus(rows, learned, level)
    local text = string.format("Your level: %d", level)
    if next(learned) == nil then
        return text -- every character starts with a spell: none at all means the game didn't say
    end
    local names, left = {}, {}
    for row in pairs(learned) do
        names[row.name] = true
    end
    for _, row in ipairs(rows) do
        if row.how == "train" and row.level <= level and not learned[row] and (not row.talent or names[row.name]) then
            left[#left + 1] = row
        end
    end
    if #left == 0 then
        return text .. ". Nothing to train right now."
    elseif #left == 1 then
        return string.format("%s. 1 to train: %s%s.", text, left[1].name,
            left[1].rank > 1 and ", rank " .. left[1].rank or "")
    end
    return string.format("%s. %d to train, the first at level %d.", text, #left, left[1].level)
end

--- A row's name line: the spell, its rank after the first, and the verdict in its color, or a tick
-- once the character has it.
-- @param row a trainer row
-- @param learned true when the character has this rank
-- @return the text
function R.TrainerName(row, learned)
    local how = R.TRAINER_HOW[row.how] or R.TRAINER_HOW.skip
    local rank = row.rank > 1 and string.format(" |cff888888Rank %d|r", row.rank) or ""
    if learned then
        return string.format("%s%s  %s |cff999999Learned|r", row.name, rank, R.DONE_MARK)
    end
    return string.format("%s%s  |cff%s%s|r", row.name, rank, how.color, how.label)
end

-- Key plans ------------------------------------------------------------------------------------
-- A plan puts abilities on keys, per role (a stance, for a warrior). Keys on the main action bar
-- change with the stance, so an edit there is for the shown role only; keys on other bars stay
-- the same in every role, so an edit there is for all roles. Edits are saved per character as
-- edits[role or "all"][key] = { kind, name }, or false for a key left free.

--- A class's key plans from Playbook's data.
-- @param data ns.Data
-- @param class a class slug
-- @return { roles = { { slug, label, stance, page } }, plans = { plan, ... } }, or nil
function R.KeyBlock(data, class)
    return data.keyPlans and data.keyPlans[class] or nil
end

--- A plan by slug, else the first.
-- @param block from R.KeyBlock
-- @param slug a plan slug, or nil
-- @return the plan
function R.PlanFor(block, slug)
    for _, plan in ipairs(block.plans) do
        if plan.slug == slug then
            return plan
        end
    end
    return block.plans[1]
end

--- Whether a list holds a value.
-- @param list values, or nil
-- @param value the value
-- @return true when it does
local function Holds(list, value)
    for _, item in ipairs(list or {}) do
        if item == value then
            return true
        end
    end
    return false
end

--- Whether two race lists meet: an empty list (every race) meets every list.
-- @param a race slugs
-- @param b race slugs
-- @return true when some race is in both
local function RacesMeet(a, b)
    if #a == 0 or #b == 0 then
        return true
    end
    for _, race in ipairs(a) do
        if Holds(b, race) then
            return true
        end
    end
    return false
end

--- A plan as one talent build sees it: the build's own keys (entries with builds naming it), and
-- the usual keys they don't replace, on the same key in a role and race they share. Matches
-- M.KeyPlanForBuild in tools/macros.lua.
-- @param plan a plan
-- @param slug the talent build's slug, or nil for the usual keys only
-- @return a plan with the same fields, keys narrowed to that build (the plan itself when the
--   build has no keys of its own)
function R.KeyPlanForBuild(plan, slug)
    local own = {}
    for _, entry in ipairs(plan.keys) do
        if entry.builds and Holds(entry.builds, slug) then
            own[#own + 1] = entry
        end
    end
    local keys = {}
    for _, entry in ipairs(plan.keys) do
        if entry.builds then
            if Holds(entry.builds, slug) then
                keys[#keys + 1] = entry
            end
        else
            local replaced = false
            for _, other in ipairs(own) do
                if other.key == entry.key and RacesMeet(other.races, entry.races)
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
    copy.build = #own > 0 and slug or nil
    return copy
end

--- A plan's name as the screen shows it: with the talent build's name when the build has keys of
-- its own ("10 keys, no modifiers: Arcane").
-- @param plan a plan
-- @param build the talent build { label } shown with it, or nil
-- @return the text
function R.PlanLabel(plan, build)
    if not build then
        return plan.label
    end
    return plan.label .. ": " .. (build.label:match("^([^,]+),") or build.label)
end

--- Where a character's edits to a plan are saved: under the plan's slug, or for a build with keys
-- of its own, the plan's slug and the build's ("ten@arcane"), so each build keeps its own.
-- @param plan from R.KeyPlanForBuild
-- @return the saved-edits key
function R.KeyEditsSlot(plan)
    return plan.build and (plan.slug .. "@" .. plan.build) or plan.slug
end

--- The role the character is in now: by its stance, else by the main bar's page, else the first.
-- @param block from R.KeyBlock
-- @param stance the [stance:N] number now, or nil
-- @param page the main bar's page now, or nil
-- @return a role slug
function R.RoleFor(block, stance, page)
    for _, role in ipairs(block.roles) do
        if (role[3] > 0 and role[3] == stance) or ((role[4] or 0) > 0 and role[4] == page) then
            return role[1]
        end
    end
    return block.roles[1][1]
end

--- Whether a key is in a list.
-- @param list keys
-- @param key a key
-- @return true when listed
local function Listed(list, key)
    for _, item in ipairs(list or {}) do
        if item == key then
            return true
        end
    end
    return false
end

--- Where an edit to a key is saved: the role on the main bar, else every role.
-- @param plan a plan
-- @param role a role slug
-- @param key a key
-- @return the role slug or "all"
local function Scope(plan, role, key)
    return Listed(plan.bar, key) and role or "all"
end

--- Whether a plan entry is for a race (an empty list is every race).
-- @param entry a plan entry
-- @param race a race slug, or nil
-- @return true when it is
local function ForRace(entry, race)
    return #entry.races == 0 or Listed(entry.races, race)
end

--- What a plan puts on each key for a role and race, with the character's edits.
-- @param plan a plan
-- @param role a role slug
-- @param race the character's race slug, or nil
-- @param edits the saved edits for this plan (may be empty)
-- @return key -> { kind, name, how, level, edited }
function R.KeyMap(plan, role, race, edits)
    local map, known = {}, {}
    for _, entry in ipairs(plan.keys) do
        known[entry.kind .. "\0" .. entry.name] = entry
        if (entry.role == role or entry.role == "all") and ForRace(entry, race) then
            map[entry.key] = { kind = entry.kind, name = entry.name, how = entry.how, level = entry.level }
        end
    end
    for _, scope in ipairs({ "all", role }) do
        for key, edit in pairs(edits[scope] or {}) do
            if Scope(plan, role, key) == scope then
                if edit == false then
                    map[key] = nil
                else
                    local from = known[edit.kind .. "\0" .. edit.name] or {}
                    map[key] = { kind = edit.kind, name = edit.name, how = from.how, level = from.level, edited = true }
                end
            end
        end
    end
    return map
end

--- A deep copy of saved edits.
-- @param edits edits[scope][key]
-- @return the copy
local function CopyEdits(edits)
    local copy = {}
    for scope, keys in pairs(edits or {}) do
        copy[scope] = {}
        for key, edit in pairs(keys) do
            copy[scope][key] = edit and { kind = edit.kind, name = edit.name } or false
        end
    end
    return copy
end

--- Put an ability on a key (or leave it free). When the ability is on another key already, the
-- two keys swap. A swap between a main-bar key (this role only) and another key (every role)
-- changes that other key in every role too, so in each other role the main-bar key takes the
-- ability the other key had, when it's free there or held the one moving in; else that ability
-- has no key in that role any more, and it's reported.
-- @param plan a plan
-- @param role the role shown
-- @param race the character's race slug
-- @param edits the saved edits for this plan
-- @param key the key being changed
-- @param choice { kind, name }, or false to leave the key free
-- @param roles every role slug of the class, or nil
-- @return the new edits (a copy); the other key that changed, or nil; and a list of
--   { role, name } for abilities that have no key now in another role
function R.Assign(plan, role, race, edits, key, choice, roles)
    local copy = CopyEdits(edits)
    local map = R.KeyMap(plan, role, race, edits)
    local old = map[key]
    if choice and old and old.kind == choice.kind and old.name == choice.name then
        return copy, nil, {}
    end
    local other
    if choice then
        -- A plan may put one ability on two keys (a page repeating an every-page key): swap with
        -- the one on the same bar as this key, else the first by name, never a random one.
        local scope = Scope(plan, role, key)
        local function Better(at)
            local same = Scope(plan, role, at) == scope
            local otherSame = Scope(plan, role, other) == scope
            if same ~= otherSame then
                return same
            end
            return at < other
        end
        for at, entry in pairs(map) do
            if at ~= key and entry.kind == choice.kind and entry.name == choice.name and (not other or Better(at)) then
                other = at
            end
        end
    end
    local function Set(at, value)
        local scope = Scope(plan, role, at)
        copy[scope] = copy[scope] or {}
        copy[scope][at] = value and { kind = value.kind, name = value.name } or false
    end
    Set(key, choice)
    local lost = {}
    if other then
        Set(other, old or false)
        local barKey, letterKey = key, other
        if Scope(plan, role, key) == "all" then
            barKey, letterKey = other, key
        end
        if Scope(plan, role, barKey) ~= Scope(plan, role, letterKey) then
            local before = map[letterKey] -- what the letter key held in every role
            local after = letterKey == key and choice or old -- what it holds now
            for _, slug in ipairs(roles or {}) do
                if slug ~= role then
                    local there = R.KeyMap(plan, slug, race, edits)[barKey]
                    if there == nil or (after and there.kind == after.kind and there.name == after.name) then
                        copy[slug] = copy[slug] or {}
                        copy[slug][barKey] = before and { kind = before.kind, name = before.name } or false
                    elseif before then
                        lost[#lost + 1] = { role = slug, name = before.name, kind = before.kind }
                    end
                end
            end
        end
    end
    return copy, other, lost
end

--- Find a data macro by key.
-- @param data ns.Data
-- @param key a macro key
-- @return the macro, or nil
local function MacroByKey(data, key)
    for _, macro in ipairs(data.macros) do
        if macro.key == key then
            return macro
        end
    end
    return nil
end

--- How this class learns a spell, from Playbook's spell lists.
-- @param data ns.Data
-- @param class the class slug
-- @param name the spell name
-- @return its level (or nil) and how (trainer, quest, talent...), or nil when it isn't listed
local function SpellInfo(data, class, name)
    for _, spell in ipairs((data.spells or {})[class] or {}) do
        if spell[1] == name then
            return spell[2], spell[3]
        end
    end
    return nil
end

--- Whether the character can use a key's ability now, and why not.
-- @param data ns.Data (macros at their current versions)
-- @param who { class, race, level, known }
-- @param entry a key map entry
-- @return { ready, text, why } (text = a short reason, why = a sentence, when not ready; why may be
-- nil)
function R.KeyState(data, who, entry)
    if entry.kind == "macro" then
        local macro = MacroByKey(data, entry.name)
        if not macro then
            return { ready = false, text = "Not in Playbook" }
        end
        local status = R.Status(macro, who, nil, data)
        -- A level wait reads best as its short text ("Level 24"); the rest get their sentence.
        local why = status.grey and status.key ~= "level" and status.why or nil
        return { ready = not status.grey, text = status.text, why = why }
    end
    if who.known(entry.name) then
        return { ready = true }
    end
    local level, how = SpellInfo(data, who.class, entry.name)
    level = level or entry.level
    if level and level > who.level then
        return { ready = false, text = string.format("Level %d", level) }
    end
    if how == "quest" then
        return { ready = false, text = R.STATUS.quest.text, why = R.Why("quest", entry.name, level) }
    elseif how == "trainer" then
        return { ready = false, text = "Not learned", why = R.Why("train", entry.name) }
    elseif how == "talent" then
        return { ready = false, text = "Not learned", why = R.Why("talent", entry.name) }
    end
    return { ready = false, text = "Not learned" }
end

-- How to play -----------------------------------------------------------------------------------
-- Short steps for a role and a situation (classes/<class>/play.txt). A step names a macro or a spell;
-- its key is looked up in the player's key plan, so it's right after they move things.

--- The item with a slug, else the first.
-- @param list items with a slug
-- @param slug a slug, or nil
-- @return the item, or nil when the list is empty
function R.BySlug(list, slug)
    for _, item in ipairs(list) do
        if item.slug == slug then
            return item
        end
    end
    return list[1]
end

--- The roles a talent build has steps for.
-- @param data ns.Data
-- @param class a class slug
-- @param slug the talent build's slug, or nil
-- @return list of roles, which may be empty
function R.PlayRoles(data, class, slug)
    local roles = {}
    for _, role in ipairs((data.play or {})[class] or {}) do
        if Holds(role.builds, slug) then
            roles[#roles + 1] = role
        end
    end
    return roles
end

--- Whether a macro casts a spell: in its current version, or in one still to come.
-- @param macro a macro at its current version (R.Current), or nil
-- @param name the spell
-- @param later true to look only at the versions still to come
-- @return true when it does
local function MacroCasts(macro, name, later)
    local lists = {}
    if macro and not later then
        lists[1] = macro.spells
    end
    for _, step in ipairs(macro and later and macro.steps or {}) do
        if step.level > (macro.version or 0) then
            lists[#lists + 1] = step.spells
        end
    end
    for _, spells in ipairs(lists) do
        for _, spell in ipairs(spells) do
            if spell[1] == name then
                return true
            end
        end
    end
    return false
end

--- The key an ability is on, in the first of some key roles that has it. When a spell has no key of
-- its own in any of them, a key whose macro casts it counts, then one whose macro will later on.
-- @param data ns.Data (macros at their current versions)
-- @param view { plan, block, edits } from the Key Plans screen
-- @param keyRoles role slugs, first choice first
-- @param race the character's race slug, or nil
-- @param tip { kind = "macro" or "spell", name }
-- @return the key; when it's only there in one of the roles, that role's name (or nil); the role's slug;
--   and the macro on the key when the ability is only there through it (or nil). Nil with no key at all
local function PlayKey(data, view, keyRoles, race, tip)
    for _, through in ipairs({ "", "now", "later" }) do
        for _, slug in ipairs(keyRoles) do
            local best
            for key, entry in pairs(R.KeyMap(view.plan, slug, race, view.edits)) do
                local match = entry.kind == tip.kind and entry.name == tip.name
                if through ~= "" then
                    match = tip.kind == "spell" and entry.kind == "macro"
                        and MacroCasts(MacroByKey(data, entry.name), tip.name, through == "later")
                end
                -- pairs has no order: the first key by name, so the screen never flickers between two.
                if match and (not best or key < best) then
                    best = key
                end
            end
            if best then
                local role
                -- On the same key in another of these roles too (Cleave in two stances): no role to name.
                local here = R.KeyMap(view.plan, slug, race, view.edits)[best]
                local via = through ~= "" and MacroByKey(data, here.name) or nil
                for _, other in ipairs(keyRoles) do
                    local there = R.KeyMap(view.plan, other, race, view.edits)[best]
                    if other ~= slug and there and there.kind == here.kind and there.name == here.name then
                        return best, nil, slug, via
                    end
                end
                for _, info in ipairs(view.block.roles) do
                    -- A role with no stance or page is just the bar: naming it says nothing.
                    local switches = (info[3] or 0) > 0 or (info[4] or 0) > 0
                    if info[1] == slug and switches and Listed(view.plan.bar, best) then
                        role = info[2]:match("^([^:]+):") or info[2]
                    end
                end
                return best, role, slug, via
            end
        end
    end
    return nil
end

--- A situation's steps for this character: each with its key, and when it isn't usable yet, why.
-- A step for other races is left out.
-- @param data ns.Data (macros at their current versions)
-- @param who { class, race, level, known }
-- @param view { plan, block, edits } from the Key Plans screen, or nil when there's no key plan
-- @param role a role from R.PlayRoles
-- @param when one of its situations
-- @return list of { kind, name, text, macro, key, bar (the stance or page the key is on), keyRole (its slug),
--   via (the macro on the key, when the step's spell is only there through it), later (a short reason, or
--   nil when it's usable now) }
function R.PlaySteps(data, who, view, role, when)
    local steps = {}
    for _, tip in ipairs(when.tips) do
        if ForRace(tip, who.race) then
            local step = { kind = tip.kind, name = tip.name, text = tip.text }
            if tip.kind == "macro" then
                step.macro = MacroByKey(data, tip.name)
            end
            if tip.kind ~= "do" then
                local kind = tip.kind == "macro" and "macro" or "spell"
                local keyState = R.KeyState(data, who, { kind = kind, name = tip.name })
                step.later = not keyState.ready and keyState.text or nil
                if tip.kind ~= "avoid" and view then
                    step.key, step.bar, step.keyRole, step.via = PlayKey(data, view, role.keyRoles, who.race, tip)
                end
            end
            steps[#steps + 1] = step
        end
    end
    return steps
end

--- A role's whole page: each situation's heading, then its steps in the order written: a
-- step's text can lean on the one before it ("right after it"), so the ones still to come keep their place.
-- @param data, who, view, role as for R.PlaySteps
-- @return list of { heading, goal } and steps (R.PlaySteps, each with its situation's label as when)
function R.PlayRows(data, who, view, role)
    local rows = {}
    for _, when in ipairs(role.whens) do
        rows[#rows + 1] = { heading = when.label, goal = when.goal }
        for _, step in ipairs(R.PlaySteps(data, who, view, role, when)) do
            step.when = when.label
            rows[#rows + 1] = step
        end
    end
    return rows
end

--- Where a step's key is, in words: the button to press when its name isn't the step's, and the stance or
-- page it's in.
-- @param step from R.PlaySteps
-- @return "press Revenge Block in Defensive Stance", "on Page 2", or "" when there's nothing to add
function R.PlayWhere(step)
    local words = {}
    if step.via then
        words[1] = "press " .. step.via.button
    end
    if step.bar then
        words[#words + 1] = (step.bar:find("^Page") and "on " or "in ") .. step.bar
    end
    return table.concat(words, " ")
end

--- What a step's key column says when it has no key to draw.
-- @param step from R.PlaySteps
-- @return "Tip", "Don't", "No key", or nil when it has a key
function R.PlayMark(step)
    if step.kind == "do" then
        return "Tip"
    elseif step.kind == "avoid" then
        return "|cffff5a5aDon't|r"
    end
    return not step.key and "No key" or nil
end

--- A step's name line: the ability by its in-game name, where its key is, and when it comes.
-- @param step from R.PlaySteps
-- @return the text
function R.PlayName(step)
    local text = step.macro and step.macro.button or step.name
    if step.kind == "avoid" then
        text = "|cffff5a5a" .. text .. "|r"
    elseif step.kind ~= "do" then
        local where = R.PlayWhere(step)
        if not step.key and not step.later then
            where = "click to give it a key"
        end
        text = text .. (where ~= "" and string.format("  |cffaaaaaa%s|r", where) or "")
    end
    return text .. (step.later and string.format("  |cffffd100%s|r", step.later) or "")
end

--- What a key can take: this class's macros, then its spells by level, then the race's racials.
-- Talents and passives the character doesn't have are left out.
-- @param data ns.Data (macros at their current versions)
-- @param who { class, race, level, known, passive (optional: function(name) -> bool) }
-- @param plan a plan
-- @param role the role shown
-- @param race the character's race slug
-- @param edits the saved edits for this plan
-- @return list of { kind, name, label, level, ready, where (the key it's on now, or nil) }
function R.KeyChoices(data, who, plan, role, race, edits)
    local map, choices = R.KeyMap(plan, role, race, edits), {}
    local function Where(kind, name)
        for key, entry in pairs(map) do
            if entry.kind == kind and entry.name == name then
                return key
            end
        end
        return nil
    end
    local macros = {}
    for _, macro in ipairs(data.macros) do
        if macro.class == who.class then
            macros[#macros + 1] = macro
        end
    end
    table.sort(macros, function(a, b) return a.name:lower() < b.name:lower() end)
    for _, macro in ipairs(macros) do
        local status = R.Status(macro, who, nil, data)
        choices[#choices + 1] = { kind = "macro", name = macro.key, label = macro.name, level = macro.level,
            ready = not status.grey, where = Where("macro", macro.key) }
    end
    local function AddSpell(name, level, how)
        local known = who.known(name, how)
        if (how ~= "talent" or known) and not (known and who.passive and who.passive(name)) then
            choices[#choices + 1] = { kind = "spell", name = name, label = name, level = level, ready = known,
                where = Where("spell", name) }
        end
    end
    for _, spell in ipairs((data.spells or {})[who.class] or {}) do
        AddSpell(spell[1], spell[2], spell[3])
    end
    for _, name in ipairs((data.racials or {})[race or ""] or {}) do
        AddSpell(name, 1, "racial")
    end
    return choices
end

--- Drop saved macros that are no longer in Playbook's data: the macro stays in the game as the
-- player's own, and Playbook never touches it again.
-- @param made PlaybookCharDB.made (key -> { name, body })
-- @param data ns.Data
-- @return the keys forgotten, sorted
function R.Forget(made, data)
    local keys, gone = {}, {}
    for _, macro in ipairs(data.macros) do
        keys[macro.key] = true
    end
    for key in pairs(made) do
        if not keys[key] then
            gone[#gone + 1] = key
        end
    end
    table.sort(gone)
    for _, key in ipairs(gone) do
        made[key] = nil
    end
    return gone
end

--- The rows Update all changes: on, with a newer version, and not edited.
-- @param rows from R.Rows
-- @return list of rows
function R.Updatable(rows)
    local list = {}
    for _, row in ipairs(rows) do
        if row.status and row.status.key == "update" then
            list[#list + 1] = row
        end
    end
    return list
end

return R
