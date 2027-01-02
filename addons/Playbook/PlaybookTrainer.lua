--- Playbook's Trainer screen: what to buy from the class trainer, one row per rank in level
-- order, each with train or skip and why. It opens at the character's level, and ranks above it
-- are dimmed. Ranks the character has are ticked and dimmed, and the line over the list says what's left
-- to train. Hover a row for the game's own tooltip of that rank. A talent's spell shows only
-- when the character's talent build takes it. It only shows the list: Playbook never trains.
-- The list comes from classes/<class>/trainer.txt, checked by tools/macros.lua.
local _, ns = ...
local R = ns.Rules

local T = {}
ns.Trainer = T

T.NOTE = "What to buy from your class trainer, by level. The list opens at your level.\n\n"
    .. "Train buys every rank; Skip leaves the spell. A tick means you have it.\n\nHover a spell to see the game's own tooltip for it."

-- How much a rank above the character's level, or one it has, is dimmed.
T.LATER_ALPHA = 0.5

local P, ui, state -- Playbook's module, frames and state, from T.Build

--- The rows this character sees: the class's list, with a talent's spell only when the picked
-- talent build takes it.
-- @return list of rows, or nil when the class has no trainer list
function T.Rows()
    local who, data = state.who, state.data
    local list = who and data and R.TrainerList(data, who.class)
    if not list then
        return nil
    end
    local builds = R.TalentBuilds(data, who.class)
    return R.TrainerRows(list, builds and R.TalentBuildFor(builds, P.SavedChar().talentBuild))
end

--- A row's icon: the game's for the rank's spell, else the data's icon file, else the question mark.
-- @param row a trainer row
-- @return a texture
function T.Icon(row)
    local texture = C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(row.spell)
    return texture or P.IconFile(row.icon) or P.ICON
end

--- Whether the character has a rank of a spell.
-- @param spell the rank's spell ID
-- @return true when it does
local function IsKnown(spell)
    return C_SpellBook.IsSpellKnown(spell) == true
end

--- Move the list by some rows (negative moves up).
-- @param rows how many
function T.Scroll(rows)
    local last = math.max(0, #(T.Rows() or {}) - P.ROW_COUNT)
    state.trainerOffset = math.max(0, math.min((state.trainerOffset or 0) + rows, last))
    P.Render()
end

--- The row's tooltip: the game's own for the rank, then the verdict and why.
-- @param row a row frame
function T.ShowTip(row)
    local data = row.row
    if not data then
        return
    end
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    if type(GameTooltip.SetSpellByID) == "function" then
        GameTooltip:SetSpellByID(data.spell)
    else
        GameTooltip:AddLine(data.name)
    end
    GameTooltip:AddLine(data.why, 0.4, 0.8, 1, true)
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
    row.level = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    row.level:SetPoint("LEFT", row, "LEFT", 4, 0)
    row.level:SetWidth(44)
    row.level:SetJustifyH("LEFT")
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
        state.trainerSelected = self.index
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
    ui.trainer, ui.trainerRows = list, {}
    for i = 1, P.ROW_COUNT do
        ui.trainerRows[i] = MakeRow(list, i)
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
    ui.trainerBar = bar

    ui.trainerLevel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    ui.trainerLevel:SetPoint("TOPLEFT", frame, "TOPLEFT", P.PANE_LEFT + 4, -66)

    ui.trainerNote = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    ui.trainerNote:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -(62 + P.MENU_ROW * P.MENU_COUNT + 12))
    ui.trainerNote:SetWidth(P.MENU_WIDTH - 8)
    ui.trainerNote:SetJustifyH("LEFT")
    ui.trainerNote:SetText(T.NOTE)
    T.Hide()
end

--- The screen's frames, for showing or hiding them together.
-- @return list of frames
local function Frames()
    return { ui.trainer, ui.trainerLevel, ui.trainerNote }
end

--- Hide the screen (another menu line is picked).
function T.Hide()
    for _, frame in ipairs(Frames()) do
        frame:Hide()
    end
end

--- Match the scroll bar to the list.
-- @param total the number of rows
local function SetScroll(total)
    local bar = ui.trainerBar
    local last = math.max(0, total - P.ROW_COUNT)
    bar.first, bar.last = state.trainerOffset, last
    bar:SetVisibleExtentPercentage(total > 0 and math.min(1, P.ROW_COUNT / total) or 1)
    bar:SetPanExtentPercentage(last > 0 and 1 / last or 1)
    if not bar.moving then
        bar:SetScrollPercentage(last > 0 and state.trainerOffset / last or 0)
    end
end

--- Draw the details box for the selected row.
-- @param rows the rows shown
-- @param learned the ranks the character has, from R.TrainerLearned
local function RenderDetails(rows, learned)
    local row = state.trainerSelected and rows[state.trainerSelected]
    if not row then
        ui.body:SetText("Click a spell to see why. Hover it for the game's tooltip.")
        ui.meta:SetText("")
        return
    end
    local how = R.TRAINER_HOW[row.how] or R.TRAINER_HOW.skip
    ui.body:SetText(string.format("Level %d: %s%s\n%s: %s", row.level, row.name,
        row.rank > 1 and string.format(", rank %d", row.rank) or "", learned[row] and "Learned" or how.label, row.why))
    ui.meta:SetText(row.uses ~= "" and "Used by " .. row.uses .. "." or "")
end

--- Draw the screen. It opens at the character's level, and again whenever that level changes.
function T.Render()
    local rows = T.Rows()
    if not rows then
        T.Hide()
        return
    end
    for _, frame in ipairs(Frames()) do
        frame:Show()
    end
    local level = state.who.level
    if state.trainerOffset == nil or state.trainerLevel ~= level then
        state.trainerOffset, state.trainerLevel, state.trainerSelected = R.TrainerStart(rows, level) - 1, level, nil
    end
    local total = #rows
    if state.trainerCount ~= total then
        -- Another talent build shows other rows: the picked index would point at another spell.
        state.trainerSelected, state.trainerCount = nil, total
    end
    state.trainerOffset = math.max(0, math.min(state.trainerOffset, total - P.ROW_COUNT))
    local learned = R.TrainerLearned(rows, IsKnown)
    ui.trainerLevel:SetText(R.TrainerStatus(rows, learned, level))
    for i, frame in ipairs(ui.trainerRows) do
        local index = state.trainerOffset + i
        local row = rows[index]
        frame.row, frame.index = row, index
        frame:SetShown(row ~= nil)
        if row then
            frame.level:SetText(tostring(row.level))
            frame.icon:SetTexture(T.Icon(row))
            frame.name:SetText(R.TrainerName(row, learned[row]))
            frame.why:SetText(row.why)
            frame.selected:SetShown(state.trainerSelected == index)
            frame:SetAlpha((row.level > level or learned[row]) and T.LATER_ALPHA or 1)
        end
    end
    SetScroll(total)
    RenderDetails(rows, learned)
end

return T
