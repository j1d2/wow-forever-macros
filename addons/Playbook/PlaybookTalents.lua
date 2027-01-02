--- Playbook's Talents screen: the class's talent plan, one row per step in the order the points
-- are spent, each with why it's there. Hover a row for the game's own tooltip of the talent. Steps
-- the character has done are ticked and dimmed, read from the game's talent window as points are
-- placed, and the list opens at the next one. The tick is grey-green until the point is applied.
-- It only reads: Playbook never spends talent points. The plan comes from
-- classes/<class>/talents.txt, checked by tools/macros.lua against the game's trees.
local _, ns = ...
local R = ns.Rules

local T = {}
ns.Talents = T

T.NOTE = "Spend your talent points in this order, from the top. +2 means put 2 points in that talent; "
    .. "total is how many you've spent once it's done.\n\nTalents tick as you place points: grey-green until you "
    .. "click Apply, then green. The list opens at your next one.\n\nHover a talent to see the game's own tooltip for it.\n\nYou spend the points in the "
    .. "game's talent window; Playbook only shows the plan."
-- A done step's row is dimmed this much once it's applied.
T.DONE_ALPHA = 0.5

local P, ui, state -- Playbook's module, frames and state, from T.Build
-- The Legacy trees (Professions, Adventure, Progression; LegacyConsts in the client). The game keeps them
-- apart from the class talents; they're skipped here so their points never count as talents.
local LEGACY_TREES = { [1187] = true, [1188] = true, [1189] = true }
-- The ranks applied, { [configID] = { [nodeID] = rank } }, from the last read with nothing waiting
-- for Apply. The game says which talents have points waiting, but not how many were there before.
local appliedRanks = {}

--- The build the screen shows: the one this character picked, else the first.
-- @return the build, or nil when the class has no talent plan
function T.Current()
    local who, data = state.who, state.data
    local builds = who and data and R.TalentBuilds(data, who.class)
    if not builds then
        return nil
    end
    return R.TalentBuildFor(builds, P.SavedChar().talentBuild)
end

--- Pick a build: its list shows from the top, with nothing selected.
-- @param slug a build slug
function T.SetBuild(slug)
    P.SavedChar().talentBuild = slug
    state.talentOffset, state.talentSelected, state.talentStart = 0, nil, nil
    P.Refresh()
end

--- The talent config the game's talent window shows: the active spec group's (Primary or Secondary).
-- @return a config ID, or nil
local function ConfigID()
    local specs = C_SpecializationInfo
    if type(specs) == "table" and type(specs.GetCombatConfigIDForSpecGroup) == "function"
        and type(specs.GetActiveSpecGroup) == "function" then
        local configID = specs.GetCombatConfigIDForSpecGroup(specs.GetActiveSpecGroup())
        if configID then
            return configID
        end
    end
    if type(C_ClassTalents) == "table" and type(C_ClassTalents.GetActiveConfigID) == "function" then
        return C_ClassTalents.GetActiveConfigID()
    end
    return nil
end

--- A talent node the character has points in, as R.TalentProgress takes it.
-- @param configID the config
-- @param node the game's node info
-- @return { spell, name, rank }, or nil when the game doesn't name its spell
local function NodeTalent(configID, node)
    local entryID = node.activeEntry and node.activeEntry.entryID or (node.entryIDs or {})[1]
    local entry = entryID and C_Traits.GetEntryInfo(configID, entryID)
    local definition = entry and entry.definitionID and C_Traits.GetDefinitionInfo(entry.definitionID)
    local spell = definition and definition.spellID
    if not spell then
        return nil
    end
    local name = definition.overrideName
    if (name == nil or name == "") and type(C_Spell.GetSpellName) == "function" then
        name = C_Spell.GetSpellName(spell)
    end
    return { spell = spell, name = name, rank = node.ranksPurchased }
end

--- How many of a talent's ranks are applied, while some changes aren't.
-- @param configID the config
-- @param nodeID the talent's node
-- @param node the game's node info
-- @param placed { [nodeID] = true } for the nodes with points placed but not applied
-- @return the rank. When Playbook never saw the applied ranks, all but one: a single point placed
--   is the usual case, and the game says at least one is applied
local function AppliedRank(configID, nodeID, node, placed)
    if not placed[nodeID] then
        return node.ranksPurchased
    elseif #(node.entryIDsWithCommittedRanks or {}) == 0 then
        return 0
    end
    local known = appliedRanks[configID]
    return math.min(known and known[nodeID] or node.ranksPurchased - 1, node.ranksPurchased)
end

--- Read the character's talents from the game, with the points placed or taken back in its talent
-- window but not applied yet. Only reads: it never buys, refunds or applies.
-- @return the talents { { spell, name, rank, applied } } with a point in them, or nil when the game can't
--   say (no talent API or config, or none spent); then true when some changes aren't applied yet
function T.ReadGame()
    if type(C_Traits) ~= "table" or type(C_Traits.GetConfigInfo) ~= "function" then
        return nil
    end
    local configID = ConfigID()
    local config = configID and C_Traits.GetConfigInfo(configID)
    if not config or not config.treeIDs then
        return nil
    end
    local staged = C_Traits.ConfigHasStagedChanges(configID)
    local placed, ranks = {}, {}
    if staged and type(C_Traits.GetStagedChanges) == "function" then
        for _, nodeID in ipairs((C_Traits.GetStagedChanges(configID)) or {}) do
            placed[nodeID] = true
        end
    end
    local talents = {}
    for _, treeID in ipairs(config.treeIDs) do
        for _, nodeID in ipairs(not LEGACY_TREES[treeID] and C_Traits.GetTreeNodes(treeID) or {}) do
            local node = C_Traits.GetNodeInfo(configID, nodeID)
            local talent = node and (node.ranksPurchased or 0) > 0 and NodeTalent(configID, node)
            if talent then
                ranks[nodeID] = talent.rank
                talent.applied = AppliedRank(configID, nodeID, node, placed)
                talents[#talents + 1] = talent
            end
        end
    end
    if not staged then
        appliedRanks[configID] = ranks
    end
    return #talents > 0 and talents or nil, staged
end

--- A step's icon: the game's for the talent's spell, else the data's icon file, else the
-- question mark.
-- @param step a data step
-- @return a texture
function T.Icon(step)
    local texture = C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(step.spell)
    return texture or P.IconFile(step.icon) or P.ICON
end

--- The class's talents and their trees, to say where a point outside the plan is.
-- @return list of { tree, spell, name }, or nil
local function Trees()
    return state.who and state.data and (state.data.talentTrees or {})[state.who.class]
end

--- The status line's tooltip: every talent with points outside the plan. None when there are none.
-- @param frame the frame over the status line
function T.ShowOutside(frame)
    local build = T.Current()
    local lines = build and R.OutsideLines(R.TalentProgress(build.steps, (T.ReadGame())), Trees()) or {}
    if #lines == 0 then
        return
    end
    GameTooltip:SetOwner(frame, "ANCHOR_RIGHT")
    GameTooltip:AddLine("Points outside this plan")
    for _, line in ipairs(lines) do
        GameTooltip:AddLine(line, 1, 1, 1, true)
    end
    GameTooltip:AddLine("Not wrong, just not in this build. Another build may fit your points better.", 0.4, 0.8, 1, true)
    GameTooltip:Show()
end

--- Move the list by some rows (negative moves up).
-- @param rows how many
function T.Scroll(rows)
    local build = T.Current()
    local last = math.max(0, #(build and build.steps or {}) - P.ROW_COUNT)
    state.talentOffset = math.max(0, math.min((state.talentOffset or 0) + rows, last))
    P.Render()
end

--- The row's tooltip: the game's own for the talent, then the plan's why.
-- @param row a row frame
function T.ShowTip(row)
    local step = row.step
    if not step then
        return
    end
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    if type(GameTooltip.SetSpellByID) == "function" then
        GameTooltip:SetSpellByID(step.spell)
    else
        GameTooltip:AddLine(step.name)
    end
    GameTooltip:AddLine(step.why, 0.4, 0.8, 1, true)
    GameTooltip:Show()
end

--- Make one list row: a click selects it.
-- @param parent the list frame
-- @param i the row's place, from 1
-- @return the row frame
local function MakeRow(parent, i)
    local row = CreateFrame("Button", nil, parent)
    row:SetSize(P.WIDTH - P.PANE_LEFT - 12 - 14, P.ROW_HEIGHT)
    row:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, -(i - 1) * P.ROW_HEIGHT)
    row.selected = row:CreateTexture(nil, "BACKGROUND")
    row.selected:SetAllPoints(row)
    row.selected:SetColorTexture(0.96, 0.77, 0.26, 0.2)
    row.points = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    row.points:SetPoint("LEFT", row, "LEFT", 4, 0)
    row.points:SetWidth(44)
    row.points:SetJustifyH("LEFT")
    -- The tick of a step that isn't applied yet: the same tick with its color washed out, which
    -- a tick inside text can't do.
    row.pending = row:CreateTexture(nil, "OVERLAY")
    row.pending:SetSize(16, 16)
    row.pending:SetPoint("LEFT", row, "LEFT", 4, 0)
    row.pending:SetTexture(R.DONE_ICON)
    row.pending:SetDesaturated(true)
    row.pending:SetVertexColor(0.65, 0.9, 0.65)
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(28, 28)
    row.icon:SetPoint("LEFT", row, "LEFT", 50, 0)
    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.name:SetPoint("TOPLEFT", row, "TOPLEFT", 86, -3)
    row.name:SetJustifyH("LEFT")
    row.why = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    row.why:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -2)
    row.why:SetWidth(P.WIDTH - P.PANE_LEFT - 12 - 14 - 90)
    row.why:SetJustifyH("LEFT")
    row.why:SetWordWrap(false)
    row:SetScript("OnClick", function(self)
        state.talentSelected = self.index
        P.Render()
    end)
    row:SetScript("OnEnter", T.ShowTip)
    row:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    return row
end

--- Make the screen's frames inside Playbook's window. Hidden until its menu line is picked.
-- @param playbook Playbook's module (ns.Playbook)
-- @param frame the window
function T.Build(playbook, frame)
    P = playbook
    ui, state = P.ui, P.state
    local list = CreateFrame("Frame", nil, frame)
    list:SetPoint("TOPLEFT", frame, "TOPLEFT", P.PANE_LEFT, -P.LIST_TOP)
    list:SetSize(P.WIDTH - P.PANE_LEFT - 12, P.ROW_HEIGHT * P.ROW_COUNT)
    list:EnableMouseWheel(true)
    list:SetScript("OnMouseWheel", function(_, delta)
        T.Scroll(-delta)
    end)
    ui.talents, ui.talentRows = list, {}
    for i = 1, P.ROW_COUNT do
        ui.talentRows[i] = MakeRow(list, i)
    end
    local bar = CreateFrame("EventFrame", nil, list, "MinimalScrollBar")
    bar:SetPoint("TOPRIGHT", list, "TOPRIGHT", 0, 0)
    bar:SetHeight(P.ROW_HEIGHT * P.ROW_COUNT)
    bar.first, bar.last = 0, 0
    bar:SetHideIfUnscrollable(true)
    bar:RegisterCallback("OnScroll", function(_, percentage)
        local target = math.floor((percentage or 0) * bar.last + 0.5)
        if target ~= bar.first then
            bar.moving = true
            T.Scroll(target - bar.first)
            bar.moving = false
        end
    end, bar)
    ui.talentBar = bar

    ui.buildLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    ui.buildLabel:SetPoint("TOPLEFT", frame, "TOPLEFT", P.PANE_LEFT + 4, -66)
    ui.buildLabel:SetText("Build")
    local drop = CreateFrame("DropdownButton", nil, frame, "WowStyle1DropdownTemplate")
    drop:SetWidth(260)
    drop:SetPoint("LEFT", ui.buildLabel, "RIGHT", 6, 0)
    drop:SetupMenu(function(_, root)
        local who, data = state.who, state.data
        for _, build in ipairs(who and data and R.TalentBuilds(data, who.class) or {}) do
            root:CreateRadio(build.label, function(slug)
                local current = T.Current()
                return current ~= nil and current.slug == slug
            end, T.SetBuild, build.slug)
        end
    end)
    ui.buildDrop = drop
    ui.talentStatus = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    ui.talentStatus:SetPoint("LEFT", drop, "RIGHT", 12, 0)
    -- The rest of the line: past the label (about 40 wide), the dropdown and the gaps, to the edge.
    ui.talentStatus:SetWidth(P.WIDTH - P.PANE_LEFT - 4 - 40 - 6 - 260 - 12 - 16)
    ui.talentStatus:SetJustifyH("LEFT")

    local hover = CreateFrame("Frame", nil, frame) -- a text can't be hovered, so a frame over it is
    hover:SetAllPoints(ui.talentStatus)
    hover:EnableMouse(true)
    hover:SetScript("OnEnter", T.ShowOutside)
    hover:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    ui.talentHover = hover

    ui.talentNote = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    ui.talentNote:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -(62 + P.MENU_ROW * P.MENU_COUNT + 12))
    ui.talentNote:SetWidth(P.MENU_WIDTH - 8)
    ui.talentNote:SetJustifyH("LEFT")
    ui.talentNote:SetText(T.NOTE)
    T.Hide()
end

--- The screen's frames, for showing or hiding them together.
-- @return list of frames
local function Frames()
    return { ui.talents, ui.buildLabel, ui.buildDrop, ui.talentNote, ui.talentStatus, ui.talentHover }
end

--- Hide the screen (another menu line is picked).
function T.Hide()
    for _, frame in ipairs(Frames()) do
        frame:Hide()
    end
end

--- Match the scroll bar to the list.
-- @param total the number of steps
local function SetScroll(total)
    local bar = ui.talentBar
    local last = math.max(0, total - P.ROW_COUNT)
    bar.first, bar.last = state.talentOffset, last
    bar:SetVisibleExtentPercentage(total > 0 and math.min(1, P.ROW_COUNT / total) or 1)
    bar:SetPanExtentPercentage(last > 0 and 1 / last or 1)
    if not bar.moving then
        bar:SetScrollPercentage(last > 0 and state.talentOffset / last or 0)
    end
end

--- Draw the details box for the selected step.
-- @param build the build shown
-- @param progress the character's progress, from R.TalentProgress, or nil
local function RenderDetails(build, progress)
    local step = state.talentSelected and build.steps[state.talentSelected]
    if not step then
        ui.body:SetText("Click a talent to see why it's in the plan. Hover it for the game's tooltip.")
        ui.meta:SetText(R.OutsideText(progress, Trees()))
        return
    end
    local mine = progress and progress.steps[state.talentSelected]
    ui.body:SetText(R.StepDetails(step, mine) .. "\n" .. step.why)
    ui.meta:SetText(R.StepMeta(step, mine))
end

--- The game's talent window changed a point. One click can send an event for every talent, so
-- they share one redraw on the next frame, and only while this screen is open.
function T.OnPointsChanged()
    if state.talentsDue or not (ui.frame:IsShown() and ui.talents:IsShown()) then
        return
    end
    state.talentsDue = true
    C_Timer.After(0, function()
        state.talentsDue = nil
        P.Refresh()
    end)
end

--- Draw the screen.
function T.Render()
    local build = T.Current()
    if not build then
        T.Hide()
        return
    end
    for _, frame in ipairs(Frames()) do
        frame:Show()
    end
    local have, staged = T.ReadGame()
    local progress = R.TalentProgress(build.steps, have)
    local total = #build.steps
    -- Open at the next step, like Trainer opens at the level; again when it moves on.
    local start = progress and (progress.next or total) or 1
    if state.talentStart ~= start then
        -- The step just placed stays in view over it, to see its tick turn green on Apply.
        local before = progress and progress.steps[start - 1]
        state.talentOffset = before and before.pending and start - 2 or start - 1
        state.talentStart, state.talentSelected = start, nil
    end
    state.talentOffset = math.max(0, math.min(state.talentOffset or 0, total - P.ROW_COUNT))
    ui.talentStatus:SetText(R.TalentStatus(build.steps, progress, staged))
    for i, row in ipairs(ui.talentRows) do
        local index = state.talentOffset + i
        local step = build.steps[index]
        row.step, row.index = step, index
        row:SetShown(step ~= nil)
        if step then
            local mine = progress and progress.steps[index]
            row.points:SetText(R.StepAdd(step, mine))
            row.pending:SetShown(mine ~= nil and mine.pending)
            row.icon:SetTexture(T.Icon(step))
            row.name:SetText(R.StepName(step, mine))
            row.why:SetText(step.why)
            row.selected:SetShown(state.talentSelected == index)
            row:SetAlpha(mine and mine.done and not mine.pending and T.DONE_ALPHA or 1)
        end
    end
    SetScroll(total)
    if type(ui.buildDrop.GenerateMenu) == "function" then
        ui.buildDrop:GenerateMenu()
    end
    RenderDetails(build, progress)
end

return T
