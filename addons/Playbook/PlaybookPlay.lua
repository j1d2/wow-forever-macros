--- Playbook's How to Play screen: what to press, and when, for the class's talent build. Pick a role
-- (tank, damage, solo), and it's one page to scroll: a heading for each situation (before the pull, a
-- pack...), then its steps in order. Each step has the key it's on in the player's own key plan, drawn as
-- a key like on the Key Plans screen; a click on it goes there. Steps for abilities the character doesn't
-- have yet are dimmed, with the level. It's a page to read between fights: it never
-- watches the fight. The steps come from classes/<class>/play.txt, checked by tools/macros.lua.
local _, ns = ...
local R = ns.Rules

local H = {}
ns.Play = H

H.NOTE = "Each part is a moment in a fight, with what to press in it, first things first.\n\n"
    .. "The box on the left is the key to press, from your Key Plans. Click a step to see it there.\n\n"
    .. "Dimmed steps come later, at the level shown.\n\nThe steps follow the build picked in Talents."
-- Rows of one height, tall enough for a name and two lines of text. The screen has no details box, so
-- the list goes down to the footer.
H.ROW_HEIGHT, H.ROW_COUNT = 46, 11
H.LIST_TOP = 110
H.FULL_PANE = true
H.LATER_ALPHA = 0.5
-- A note, else a horn, which was seen in game (data/icons.txt).
H.TIP_ICONS = { "INV_Misc_Note_01", "INV_Misc_Horn_01" }
H.COLUMN = "What to do"
H.KEY_EDGE, H.NO_KEY_EDGE = { 0.96, 0.77, 0.26 }, { 0.35, 0.35, 0.35 }

local P, ui, state -- Playbook's module, frames and state, from H.Build

--- The saved choice for this character.
-- @return { role = slug or nil }
local function Saved()
    local charDB = P.SavedChar()
    charDB.play = charDB.play or {}
    return charDB.play
end

--- What the screen shows: the build's roles, and the role picked (else the first).
-- @return { roles, role }, or nil when the class or the build has no steps
function H.Current()
    local who, data = state.who, state.data
    if not (who and data) then
        return nil
    end
    local builds = R.TalentBuilds(data, who.class)
    local build = builds and R.TalentBuildFor(builds, P.SavedChar().talentBuild)
    local roles = R.PlayRoles(data, who.class, build and build.slug)
    if #roles == 0 then
        return nil
    end
    return { roles = roles, role = R.BySlug(roles, Saved().role) }
end

--- Whether there's anything to show, for the menu line.
-- @return true when the character's build has steps
function H.HasSteps()
    return H.Current() ~= nil
end

--- Pick a role. Its page opens at the top.
-- @param slug a role slug
function H.SetRole(slug)
    Saved().role = slug
    P.Refresh()
end

--- The page's rows for this character.
-- @param role a role
-- @return list from R.PlayRows
local function Rows(role)
    -- The plan for this build, with the player's changes.
    return R.PlayRows(state.data, state.who, ns.Keys.View(), role)
end

--- Move the page by some rows (negative moves up).
-- @param rows how many
function H.Scroll(rows)
    local current = H.Current()
    local last = math.max(0, (current and #Rows(current.role) or 0) - H.ROW_COUNT)
    state.playOffset = math.max(0, math.min((state.playOffset or 0) + rows, last))
    P.Render()
end

--- An ability's icon file from the talent builds or the trainer list, for one the game has no icon for
-- because the character hasn't learned it.
-- @param spell a spell name
-- @return a file ID, or nil
local function DataIcon(spell)
    for _, build in ipairs(R.TalentBuilds(state.data, state.who.class) or {}) do
        for _, step in ipairs(build.steps) do
            if step.name == spell then
                return P.IconFile(step.icon)
            end
        end
    end
    for _, row in ipairs(R.TrainerList(state.data, state.who.class) or {}) do
        if row.name == spell then
            return P.IconFile(row.icon)
        end
    end
    return nil
end

--- A step's icon: a note for a tip, else the game's for the ability, else the data's, else the
-- question mark.
-- @param step from R.PlaySteps
-- @return a texture, or nil for a tip when the game has neither icon
function H.Icon(step)
    if step.kind == "do" then
        return P.IconFile(H.TIP_ICONS[1]) or P.IconFile(H.TIP_ICONS[2])
    end
    local texture
    if step.macro then
        texture = P.IconFor(step.macro)
    else
        texture = C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(step.name)
    end
    if texture and texture ~= P.ICON then
        return texture
    end
    return DataIcon(step.macro and (step.macro.spells[1] or {})[1] or step.name) or P.ICON
end

--- Whether a click on a step goes to Key Plans: an ability to press, with a key or in need of one.
-- @param step a row from R.PlayRows, or nil
-- @return true when it does
local function HasKeyPlace(step)
    return step ~= nil and (step.kind == "macro" or step.kind == "spell") and ns.Keys.View() ~= nil
end

--- Go to the step's key on the Key Plans screen, or to the role's keys when it has none.
-- @param step a row from R.PlayRows, or nil
function H.OpenKey(step)
    local current = H.Current()
    if not (current and HasKeyPlace(step)) then
        return
    end
    state.keyRole = step.keyRole or current.role.keyRoles[1]
    state.keySelected = step.key
    P.SetView("view", R.KEY_PLANS)
end

--- A step's tooltip: which key to press, in words.
-- @param row a row frame
function H.ShowTip(row)
    local step = row.step
    if not HasKeyPlace(step) then
        return
    end
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    GameTooltip:AddLine(step.macro and step.macro.button or step.name)
    if step.key then
        local where = step.bar and R.PlayWhere({ bar = step.bar }) or ""
        GameTooltip:AddLine(string.format("Press %s%s%s.", step.key, where ~= "" and " " or "", where), 1, 1, 1, true)
        if step.via then
            GameTooltip:AddLine(string.format("It's part of your %s button.", step.via.button), 0.8, 0.8, 0.8, true)
        end
        if step.later then
            GameTooltip:AddLine(string.format("Not yet: %s.", step.later), 1, 0.82, 0, true)
        end
        GameTooltip:AddLine("Click to see it in Key Plans.", 0.4, 0.8, 1, true)
    else
        GameTooltip:AddLine("It's not on a key in your Key Plans.", 1, 1, 1, true)
        GameTooltip:AddLine("Click to open Key Plans, then right-click a key to put it there.", 0.4, 0.8, 1, true)
    end
    GameTooltip:Show()
end

--- Make one row: a situation's heading, or a step. A click on a step shows its key in Key Plans.
-- @param parent the list frame
-- @param i the row's place, from 1
-- @return the row frame
local function MakeRow(parent, i)
    local width = P.WIDTH - P.PANE_LEFT - 12 - 14
    local row = CreateFrame("Button", nil, parent)
    row:SetSize(width, H.ROW_HEIGHT)
    row:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, -(i - 1) * H.ROW_HEIGHT)
    row.heading = row:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    row.heading:SetPoint("TOPLEFT", row, "TOPLEFT", 4, -7)
    row.heading:SetJustifyH("LEFT")
    row.goal = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.goal:SetPoint("TOPLEFT", row.heading, "BOTTOMLEFT", 0, -3)
    row.goal:SetWidth(width - 8)
    row.goal:SetJustifyH("LEFT")
    row.line = row:CreateTexture(nil, "ARTWORK")
    row.line:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 4, 3)
    row.line:SetSize(width - 8, 1)
    row.line:SetColorTexture(0.96, 0.77, 0.26, 0.5)

    -- The key: an edge and a dark face, like a key on the Key Plans screen.
    row.edge = row:CreateTexture(nil, "BACKGROUND")
    row.edge:SetSize(40, 28)
    row.edge:SetPoint("TOPLEFT", row, "TOPLEFT", 4, -5)
    row.face = row:CreateTexture(nil, "BORDER")
    row.face:SetPoint("TOPLEFT", row.edge, "TOPLEFT", 2, -2)
    row.face:SetPoint("BOTTOMRIGHT", row.edge, "BOTTOMRIGHT", -2, 2)
    row.face:SetColorTexture(0.08, 0.08, 0.08, 1)
    row.key = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    row.key:SetPoint("CENTER", row.edge, "CENTER", 0, 0)
    row.mark = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    row.mark:SetPoint("CENTER", row.edge, "CENTER", 0, 0)
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(28, 28)
    row.icon:SetPoint("TOPLEFT", row, "TOPLEFT", 50, -5)
    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    row.name:SetPoint("TOPLEFT", row, "TOPLEFT", 86, -3)
    row.name:SetWidth(width - 86 - 4)
    row.name:SetWordWrap(false)
    row.name:SetJustifyH("LEFT")
    row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.text:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -3)
    row.text:SetWidth(width - 86 - 4)
    row.text:SetJustifyH("LEFT")
    row:SetScript("OnClick", function(self)
        H.OpenKey(self.step)
    end)
    row:SetScript("OnEnter", H.ShowTip)
    row:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    return row
end

--- Make the role dropdown.
-- @param frame the window
-- @return the dropdown
local function MakeRoleChoice(frame)
    local drop = CreateFrame("DropdownButton", nil, frame, "WowStyle1DropdownTemplate")
    drop:SetWidth(180)
    drop:SetupMenu(function(_, root)
        local current = H.Current()
        for _, role in ipairs(current and current.roles or {}) do
            root:CreateRadio(role.label, function(slug)
                local now = H.Current()
                return now ~= nil and now.role.slug == slug
            end, H.SetRole, role.slug)
        end
    end)
    return drop
end

--- Make a small column heading over the list.
-- @param frame the window
-- @param text the heading
-- @param left how far from the list's left edge
-- @return the font string
local function MakeColumn(frame, text, left)
    local label = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    label:SetPoint("TOPLEFT", frame, "TOPLEFT", P.PANE_LEFT + left, -(H.LIST_TOP - 14))
    label:SetText(text)
    return label
end

--- Make the screen's frames inside Playbook's window. Hidden until its menu line is picked.
-- @param playbook Playbook's module (ns.Playbook)
-- @param frame the window
function H.Build(playbook, frame)
    P = playbook
    ui, state = P.ui, P.state
    local list = CreateFrame("Frame", nil, frame)
    local height = H.ROW_HEIGHT * H.ROW_COUNT
    list:SetPoint("TOPLEFT", frame, "TOPLEFT", P.PANE_LEFT, -H.LIST_TOP)
    list:SetSize(P.WIDTH - P.PANE_LEFT - 12, height)
    list:EnableMouseWheel(true)
    list:SetScript("OnMouseWheel", function(_, delta)
        H.Scroll(-delta)
    end)
    ui.play, ui.playRows = list, {}
    for i = 1, H.ROW_COUNT do
        ui.playRows[i] = MakeRow(list, i)
    end
    local bar = CreateFrame("EventFrame", nil, list, "MinimalScrollBar")
    bar:SetPoint("TOPRIGHT", list, "TOPRIGHT", 0, 0)
    bar:SetHeight(height)
    bar.first, bar.last = 0, 0
    bar:SetHideIfUnscrollable(true)
    bar:RegisterCallback("OnScroll", function(_, percentage)
        local target = math.floor((percentage or 0) * bar.last + 0.5)
        if target ~= bar.first then
            bar.moving = true
            H.Scroll(target - bar.first)
            bar.moving = false
        end
    end, bar)
    ui.playBar = bar

    ui.playRoleLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    ui.playRoleLabel:SetPoint("TOPLEFT", frame, "TOPLEFT", P.PANE_LEFT + 4, -66)
    ui.playRoleLabel:SetText("Role")
    ui.playRole = MakeRoleChoice(frame)
    ui.playRole:SetPoint("LEFT", ui.playRoleLabel, "RIGHT", 6, 0)
    ui.playKeyColumn = MakeColumn(frame, "Key", 15)
    ui.playStepColumn = MakeColumn(frame, H.COLUMN, 50)

    ui.playNote = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    ui.playNote:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -(62 + P.MENU_ROW * P.MENU_COUNT + 12))
    ui.playNote:SetWidth(P.MENU_WIDTH - 8)
    ui.playNote:SetJustifyH("LEFT")
    ui.playNote:SetText(H.NOTE)
    H.Hide()
end

--- The screen's frames, for showing or hiding them together.
-- @return list of frames
local function Frames()
    return { ui.play, ui.playRoleLabel, ui.playRole, ui.playKeyColumn, ui.playStepColumn, ui.playNote }
end

--- Hide the screen (another menu line is picked).
function H.Hide()
    for _, frame in ipairs(Frames()) do
        frame:Hide()
    end
end

--- Match the scroll bar to the page.
-- @param total the number of rows
local function SetScroll(total)
    local bar = ui.playBar
    local last = math.max(0, total - H.ROW_COUNT)
    bar.first, bar.last = state.playOffset, last
    bar:SetVisibleExtentPercentage(total > 0 and math.min(1, H.ROW_COUNT / total) or 1)
    bar:SetPanExtentPercentage(last > 0 and 1 / last or 1)
    if not bar.moving then
        bar:SetScrollPercentage(last > 0 and state.playOffset / last or 0)
    end
end

--- Draw one row.
-- @param frame the row frame
-- @param row from R.PlayRows, or nil for none
local function RenderRow(frame, row)
    local step = row and not row.heading and row or nil
    frame.step = step
    frame:SetShown(row ~= nil)
    if not row then
        return
    end
    for _, part in ipairs({ frame.heading, frame.goal, frame.line }) do
        part:SetShown(step == nil)
    end
    for _, part in ipairs({ frame.key, frame.mark, frame.icon, frame.name, frame.text }) do
        part:SetShown(step ~= nil)
    end
    local press = step ~= nil and (step.kind == "macro" or step.kind == "spell")
    frame.edge:SetShown(press)
    frame.face:SetShown(press)
    frame:SetAlpha(step and step.later and H.LATER_ALPHA or 1)
    if not step then
        frame.heading:SetText(row.heading)
        frame.goal:SetText(row.goal)
        return
    end
    local colour = step.key and H.KEY_EDGE or H.NO_KEY_EDGE
    frame.edge:SetColorTexture(colour[1], colour[2], colour[3], 1)
    frame.key:SetText(step.key or "")
    frame.mark:SetText(R.PlayMark(step) or "")
    local icon = H.Icon(step)
    frame.icon:SetShown(icon ~= nil)
    frame.icon:SetTexture(icon)
    frame.icon:SetDesaturated(step.kind == "avoid")
    frame.name:SetText(R.PlayName(step))
    frame.text:SetText(step.text)
end

--- Draw the screen. Another role or build opens at the top.
function H.Render()
    local current = H.Current()
    if not current then
        H.Hide()
        return
    end
    for _, frame in ipairs(Frames()) do
        frame:Show()
    end
    if state.playShown ~= current.role then
        state.playShown = current.role
        state.playOffset = 0
    end
    local rows = Rows(current.role)
    state.playOffset = math.max(0, math.min(state.playOffset, #rows - H.ROW_COUNT))
    for i, frame in ipairs(ui.playRows) do
        RenderRow(frame, rows[state.playOffset + i])
    end
    -- Scrolled past a heading: say which situation the top rows belong to.
    local top = rows[state.playOffset + 1]
    ui.playStepColumn:SetText(top and top.when and top.when .. ", continued" or H.COLUMN)
    SetScroll(#rows)
    if type(ui.playRole.GenerateMenu) == "function" then
        ui.playRole:GenerateMenu()
    end
    ui.body:SetText("")
    ui.meta:SetText("")
end

return H
