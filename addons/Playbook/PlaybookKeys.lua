--- Playbook's Key Plans screen: the left side of a keyboard, with what the class's key plan puts
-- on each key for the role shown (a warrior's stance, or a page of the main bar). Click a key to see how to use it, change
-- it (an ability already on another key swaps with it), turn its macro on, or pick it up to drop
-- on an action bar. Edits are saved per character. Playbook never changes key bindings: the plan
-- is advice, and the player places things. The plan rules are in PlaybookRules.lua.
local _, ns = ...
local R = ns.Rules

local K = {}
ns.Keys = K

K.KEY_WIDTH, K.KEY_HEIGHT, K.GAP, K.ROW_GAP = 62, 54, 5, 6
-- The keyboard's left side, row by row: { cap, width (default K.KEY_WIDTH), only drawn }.
K.ROWS = {
    { { "Esc", nil, true }, { "F1" }, { "F2" }, { "F3" }, { "F4" }, { "F5" } },
    { { "`" }, { "1" }, { "2" }, { "3" }, { "4" }, { "5" }, { "6" } },
    { { "Tab", 80, true }, { "Q" }, { "W" }, { "E" }, { "R" }, { "T" } },
    { { "Caps", 92, true }, { "A" }, { "S" }, { "D" }, { "F" }, { "G" } },
    { { "Shift", 112, true }, { "Z" }, { "X" }, { "C" }, { "V" }, { "B" } },
    { { "Ctrl", 80, true }, { "Alt", nil, true }, { "Space", 250, true } },
}
-- Border colours by how easy a key is: the plan's first three keys, the next three, the rest.
K.TIERS = { { 0.30, 0.69, 0.31 }, { 0.24, 0.55, 0.88 }, { 0.79, 0.59, 0.23 } }
K.PLAIN = { 0.2, 0.2, 0.2 }
-- Short words for a key's corner, which is narrow.
K.SHORT = { ["Not learned"] = "Learn", ["Not in Playbook"] = "Missing", ["Not learned yet"] = "Learn" }

local P, ui, state -- Playbook's module, frames and state, from K.Build

--- The [stance:N] number the character is in now (0 for none), from the stance bar's own calls.
-- @return a number
function K.Stance()
    if type(GetNumShapeshiftForms) ~= "function" or type(GetShapeshiftFormInfo) ~= "function" then
        return 0
    end
    for i = 1, GetNumShapeshiftForms() or 0 do
        local _, active = GetShapeshiftFormInfo(i)
        if active then
            return i
        end
    end
    return 0
end

--- The main action bar's page now (1 when the game won't say).
-- @return a number
function K.Page()
    if not (C_ActionBar and type(C_ActionBar.GetActionBarPage) == "function") then
        return 1
    end
    return C_ActionBar.GetActionBarPage() or 1
end

--- Whether a known spell is passive (can't go on a bar usefully). Guarded: unknown means no.
-- @param name a spell name
-- @return true when passive
function K.Passive(name)
    if not (C_Spell and type(C_Spell.IsSpellPassive) == "function") then
        return false
    end
    local ok, passive = pcall(C_Spell.IsSpellPassive, name)
    return ok and passive == true
end

--- The ease tier of a key in a plan: 1 (easiest three), 2 (next three), 3 (the rest), or nil.
-- @param plan a plan
-- @param key a key
-- @return the tier, or nil when the plan doesn't rank it
function K.Tier(plan, key)
    for i, item in ipairs(plan.ease or {}) do
        if item == key then
            return i <= 3 and 1 or i <= 6 and 2 or 3
        end
    end
    return nil
end

--- The saved key plan settings for this character.
-- @return { plan = slug or nil, edits = { [R.KeyEditsSlot] = edits } }
local function Saved()
    local charDB = P.SavedChar()
    charDB.keys = charDB.keys or {}
    charDB.keys.edits = charDB.keys.edits or {}
    return charDB.keys
end

--- What the screen shows now, worked out again: block, plan, role, edits and the key map.
-- @return the view, or nil when the class has no key plan
function K.View()
    local who, data = state.who, state.data
    local block = who and data and R.KeyBlock(data, who.class)
    if not block then
        return nil
    end
    local saved = Saved()
    -- The talent build picked on the Talents screen: a build may have keys of its own.
    local builds = R.TalentBuilds(data, who.class)
    local build = builds and R.TalentBuildFor(builds, P.SavedChar().talentBuild)
    local plan = R.KeyPlanForBuild(R.PlanFor(block, saved.plan), build and build.slug)
    state.keyRole = state.keyRole or R.RoleFor(block, K.Stance(), K.Page())
    local slot = R.KeyEditsSlot(plan)
    -- A build that got keys of its own after the player changed the plan starts from those
    -- changes (read only: R.Assign copies them, so the plan's own stay as they are).
    local edits = saved.edits[slot] or saved.edits[plan.slug] or {}
    return { block = block, plan = plan, slot = slot, build = plan.build and build or nil, role = state.keyRole,
        edits = edits, map = R.KeyMap(plan, state.keyRole, who.race, edits) }
end

--- The data macro for a macro key, at its current version.
-- @param key a macro key
-- @return the macro, or nil
local function MacroFor(key)
    for _, macro in ipairs(state.data and state.data.macros or {}) do
        if macro.key == key then
            return macro
        end
    end
    return nil
end

--- The icon for a key's ability. Unlearned spells often have none in the game.
-- @param entry a key map entry
-- @return a texture, or nil when there's no real one
function K.Icon(entry)
    local texture
    if entry.kind == "macro" then
        local macro = MacroFor(entry.name)
        texture = macro and P.IconFor(macro)
    else
        texture = C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(entry.name)
    end
    -- The question mark says nothing on a key: no icon, so the key shows the name instead.
    if texture == P.ICON then
        return nil
    end
    return texture
end

--- An entry's readable name: the macro's name, or the spell's.
-- @param entry a key map entry
-- @return the name
function K.Label(entry)
    if entry.kind == "macro" then
        local macro = MacroFor(entry.name)
        return macro and macro.name or entry.name
    end
    return entry.name
end

--- Change the selected key: show the choices as a menu at the cursor.
-- @param key a key
function K.Change(key)
    local view = K.View()
    if not view then
        return
    end
    local who = state.who
    who.passive = K.Passive
    local choices = R.KeyChoices(state.data, who, view.plan, view.role, who.race, view.edits)
    MenuUtil.CreateContextMenu(ui.keys, function(_, root)
        if type(root.SetScrollMode) == "function" then
            root:SetScrollMode(420)
        end
        root:CreateTitle(string.format("Key %s: pick one", key))
        for _, choice in ipairs(choices) do
            local icon = K.Icon(choice) or P.ICON
            local where = choice.where == key and "here" or (choice.where and ("on " .. choice.where))
            local text = string.format("|T%s:16|t %s", tostring(icon), choice.label)
            if not choice.ready then
                local later = choice.level and choice.level > who.level
                text = string.format("%s |cff888888(%s)|r", text, later and ("level " .. choice.level) or "not learned")
            end
            if where then
                text = string.format("%s  |cffaaaaaa%s|r", text, where)
            end
            root:CreateButton(text, function()
                K.Pick(key, { kind = choice.kind, name = choice.name })
            end)
        end
        root:CreateDivider()
        root:CreateButton("Leave this key free", function()
            K.Pick(key, false)
        end)
    end)
end

--- Put a choice on a key and save it; an ability on another key swaps with it.
-- @param key a key
-- @param choice { kind, name }, or false for free
function K.Pick(key, choice)
    local view = K.View()
    if not view then
        return
    end
    local roles, labels = {}, {}
    for _, role in ipairs(view.block.roles) do
        roles[#roles + 1], labels[role[1]] = role[1], role[2]
    end
    local edits, _, lost = R.Assign(view.plan, view.role, state.who.race, view.edits, key, choice, roles)
    Saved().edits[view.slot] = edits
    state.keySelected = key
    for _, item in ipairs(lost) do
        P.Say(string.format("%s has no key now in %s. Switch to it to put it on one.",
            K.Label(item), labels[item.role] or item.role))
    end
    P.Refresh()
end

--- Choose the plan shown.
-- @param slug a plan slug
function K.SetPlan(slug)
    Saved().plan = slug
    P.Refresh()
end

--- Choose the role shown.
-- @param slug a role slug
function K.SetRole(slug)
    state.keyRole = slug
    P.Refresh()
end

--- Bring back the plan as it comes, after asking.
function K.Reset()
    local view = K.View()
    if not view then
        return
    end
    P.Confirm(string.format("Put plan \"%s\" back the way it comes? Your changes to it go.",
        R.PlanLabel(view.plan, view.build)),
        function()
            -- A build's slot keeps an empty set, so the plan's changes don't come back in.
            Saved().edits[view.slot] = view.build and {} or nil
            P.Refresh()
        end)
end

--- The selected key's entry, or nil.
-- @return entry, view
local function Selected()
    local view = K.View()
    return view and state.keySelected and view.map[state.keySelected], view
end

--- Turn the selected key's macro on or off.
function K.Toggle()
    local entry = Selected()
    local macro = entry and entry.kind == "macro" and MacroFor(entry.name)
    if macro then
        if P.OwnedFor(macro) then
            P.TurnOff(macro)
        else
            P.TurnOn(macro)
        end
        P.Refresh()
    end
end

--- Pick up the selected key's ability, to drop on an action bar button.
function K.Pickup()
    local entry = Selected()
    if not entry or state.combat or InCombatLockdown() then
        if entry then
            P.Say(P.COMBAT_TEXT)
        end
        return
    end
    -- Put on bar is greyed for these; a drag gets here anyway, so say why.
    local keyState = R.KeyState(state.data, state.who, entry)
    if not keyState.ready then
        P.Say("Not yet: " .. (keyState.why or (keyState.text .. ".")))
        return
    end
    if entry.kind == "macro" then
        local macro = MacroFor(entry.name)
        if macro then
            P.PutOnBar(macro)
            P.Refresh()
        end
    elseif state.who.known(entry.name) and C_Spell.PickupSpell then
        C_Spell.PickupSpell(entry.name)
    end
end

--- Make one key's button.
-- @param parent the keyboard frame
-- @param spec { cap, width, only drawn }
-- @return the button
local function MakeKey(parent, spec)
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(spec[2] or K.KEY_WIDTH, K.KEY_HEIGHT)
    button.cap, button.static = spec[1], spec[3] == true
    button.edge = button:CreateTexture(nil, "BACKGROUND")
    button.edge:SetAllPoints(button)
    button.face = button:CreateTexture(nil, "BORDER")
    button.face:SetPoint("TOPLEFT", button, "TOPLEFT", 2, -2)
    button.face:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -2, 2)
    button.face:SetColorTexture(0.08, 0.08, 0.08, 1)
    button.icon = button:CreateTexture(nil, "ARTWORK")
    button.icon:SetSize(30, 30)
    button.icon:SetPoint("CENTER", button, "CENTER", 0, -4)
    button.label = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    button.label:SetPoint("TOPLEFT", button, "TOPLEFT", 5, -4)
    button.label:SetText(spec[1])
    button.note = button:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    button.note:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -4, 4)
    button.name = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    button.name:SetPoint("CENTER", button, "CENTER", 0, -2)
    button.name:SetWidth((spec[2] or K.KEY_WIDTH) - 8)
    if not button.static then
        button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        button:SetScript("OnClick", function(self, mouse)
            state.keySelected = self.cap
            P.Refresh()
            if mouse == "RightButton" then
                K.Change(self.cap)
            end
        end)
        -- Drag a key onto an action bar: the same as Put on bar.
        button:RegisterForDrag("LeftButton")
        button:SetScript("OnDragStart", function(self)
            state.keySelected = self.cap
            P.Refresh()
            K.Pickup()
        end)
        button:SetScript("OnEnter", K.ShowTip)
        button:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
    end
    return button
end

--- The key's tooltip: what's on it and how to use it.
-- @param button a key button
function K.ShowTip(button)
    local view = K.View()
    local entry = view and view.map[button.cap]
    GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
    GameTooltip:AddLine(string.format("Key %s", button.cap))
    if entry then
        GameTooltip:AddLine(K.Label(entry), 1, 1, 1)
        local about = K.About(entry)
        if about ~= "" then
            GameTooltip:AddLine(about, 0.8, 0.8, 0.8, true)
        end
    else
        GameTooltip:AddLine("Free. Right-click to put something on it.", 0.8, 0.8, 0.8, true)
    end
    GameTooltip:Show()
end

--- How to use an entry: a macro's about line, or the plan's line for a spell.
-- @param entry a key map entry
-- @return the text, or ""
function K.About(entry)
    if entry.kind == "macro" then
        local macro = MacroFor(entry.name)
        return macro and macro.about or ""
    end
    return entry.how or ""
end

--- Make a dropdown that lists choices from a function.
-- @param parent the frame
-- @param choices function() -> list of { value, label }
-- @param isSelected function(value) -> bool
-- @param setSelected function(value)
-- @return the dropdown
local function MakeChoice(parent, choices, isSelected, setSelected)
    local dropdown = CreateFrame("DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
    dropdown:SetWidth(180)
    dropdown:SetupMenu(function(_, root)
        for _, choice in ipairs(choices()) do
            root:CreateRadio(choice[2], isSelected, setSelected, choice[1])
        end
    end)
    return dropdown
end

--- Make the screen's frames inside Playbook's window. Hidden until its menu line is picked.
-- @param playbook Playbook's module (ns.Playbook)
-- @param frame the window
function K.Build(playbook, frame)
    P = playbook
    ui, state = P.ui, P.state
    local keys = CreateFrame("Frame", nil, frame)
    keys:SetPoint("TOPLEFT", frame, "TOPLEFT", P.PANE_LEFT, -P.LIST_TOP)
    keys:SetSize(P.WIDTH - P.PANE_LEFT - 12, P.ROW_HEIGHT * P.ROW_COUNT)
    ui.keys, ui.keyButtons = keys, {}
    for r, row in ipairs(K.ROWS) do
        local x = 4
        for _, spec in ipairs(row) do
            local button = MakeKey(keys, spec)
            button:SetPoint("TOPLEFT", keys, "TOPLEFT", x, -((r - 1) * (K.KEY_HEIGHT + K.ROW_GAP) + 4))
            x = x + (spec[2] or K.KEY_WIDTH) + K.GAP
            ui.keyButtons[#ui.keyButtons + 1] = button
        end
    end

    ui.planLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    ui.planLabel:SetPoint("TOPLEFT", frame, "TOPLEFT", P.PANE_LEFT + 4, -66)
    ui.planLabel:SetText("Plan")
    ui.planDrop = MakeChoice(frame, function()
        local view, list = K.View(), {}
        for _, plan in ipairs(view and view.block.plans or {}) do
            list[#list + 1] = { plan.slug, R.PlanLabel(plan, view.plan.slug == plan.slug and view.build or nil) }
        end
        return list
    end, function(slug)
        local view = K.View()
        return view and view.plan.slug == slug
    end, K.SetPlan)
    ui.planDrop:SetPoint("LEFT", ui.planLabel, "RIGHT", 6, 0)
    ui.roleLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    ui.roleLabel:SetPoint("LEFT", ui.planDrop, "RIGHT", 14, 0)
    ui.roleDrop = MakeChoice(frame, function()
        local view, list = K.View(), {}
        for _, role in ipairs(view and view.block.roles or {}) do
            list[#list + 1] = { role[1], role[2] }
        end
        return list
    end, function(slug)
        return state.keyRole == slug
    end, K.SetRole)
    ui.roleDrop:SetPoint("LEFT", ui.roleLabel, "RIGHT", 6, 0)

    ui.keyLegend = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    ui.keyLegend:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -(62 + P.MENU_ROW * P.MENU_COUNT + 12))
    ui.keyLegend:SetWidth(P.MENU_WIDTH - 8)
    ui.keyLegend:SetJustifyH("LEFT")

    ui.keyChange = P.NewButton(frame, "Change key", 110, function()
        if state.keySelected then
            K.Change(state.keySelected)
        end
    end)
    ui.keyChange:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -16, -(P.DETAILS_TOP + 8))
    ui.keyToggle = P.NewButton(frame, "Turn on", 110, K.Toggle)
    ui.keyToggle:SetPoint("TOPRIGHT", ui.keyChange, "BOTTOMRIGHT", 0, -6)
    ui.keyPickup = P.NewButton(frame, "Put on bar", 110, K.Pickup)
    ui.keyPickup:SetPoint("TOPRIGHT", ui.keyToggle, "BOTTOMRIGHT", 0, -6)
    ui.keyReset = P.NewButton(frame, "Reset plan", 110, K.Reset)
    ui.keyReset:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -140, 6)
    K.Hide()
end

--- The screen's frames, for showing or hiding them together.
-- @return list of frames
local function Frames()
    return { ui.keys, ui.planLabel, ui.planDrop, ui.roleLabel, ui.roleDrop, ui.keyLegend, ui.keyChange, ui.keyToggle,
        ui.keyPickup, ui.keyReset }
end

--- Hide the screen (another menu line is picked).
function K.Hide()
    for _, frame in ipairs(Frames()) do
        frame:Hide()
    end
end

--- Draw one key.
-- @param button the key's button
-- @param view from K.View
local function RenderKey(button, view)
    local entry = view.map[button.cap]
    local tier = K.Tier(view.plan, button.cap)
    local colour = tier and K.TIERS[tier] or K.PLAIN
    if state.keySelected == button.cap then
        colour = { 1, 1, 1 }
    end
    button.edge:SetColorTexture(colour[1], colour[2], colour[3], 1)
    button:SetAlpha(button.static and 0.4 or 1)
    button.note:SetText("")
    button.name:SetText("")
    button.icon:SetShown(entry ~= nil)
    local moving = false
    for _, key in ipairs(view.plan.move or {}) do
        moving = moving or key == button.cap
    end
    if moving and not entry then
        button.note:SetText("move")
    end
    if entry then
        local keyState = R.KeyState(state.data, state.who, entry)
        local icon = K.Icon(entry)
        button.icon:SetShown(icon ~= nil)
        button.icon:SetTexture(icon)
        button.icon:SetDesaturated(not keyState.ready)
        if not icon then
            button.name:SetText((keyState.ready and "" or "|cff888888") .. K.Label(entry))
        end
        if not keyState.ready then
            button.note:SetText(K.SHORT[keyState.text] or keyState.text)
        end
    end
end

--- Draw the details box for the selected key.
-- @param view from K.View
local function RenderDetails(view)
    local key = state.keySelected
    local entry = key and view.map[key]
    local combat = state.combat or InCombatLockdown()
    ui.keyChange:SetShown(key ~= nil)
    ui.keyToggle:Hide()
    ui.keyPickup:Hide()
    if not key then
        ui.body:SetText("Click a key to see what goes on it. Right-click to change it. Drag it to an action bar button.")
        ui.meta:SetText("")
        return
    end
    if not entry then
        ui.body:SetText(string.format("%s: free", key))
        ui.meta:SetText("Change key puts something on it.")
        return
    end
    local keyState = R.KeyState(state.data, state.who, entry)
    ui.body:SetText(string.format("%s: %s\n%s", key, K.Label(entry), K.About(entry)))
    local meta
    if entry.kind == "macro" then
        local macro = MacroFor(entry.name)
        local owned = macro and P.OwnedFor(macro)
        meta = string.format("Macro \"%s\". %s%s", macro and macro.button or entry.name,
            owned and "It's on this character." or (keyState.ready and "Turn it on to use it."
                or ("Not yet: " .. (keyState.why or (keyState.text .. ".")))), macro and P.NextText(macro) or "")
        ui.keyToggle:Show()
        ui.keyToggle:SetText(owned and "Turn off" or "Turn on")
        ui.keyToggle:SetEnabled(not combat and (owned ~= nil or keyState.ready))
    else
        meta = keyState.ready and "From your spellbook." or ("Not yet: " .. (keyState.why or (keyState.text .. ".")))
    end
    ui.keyPickup:Show()
    ui.keyPickup:SetEnabled(not combat and keyState.ready)
    ui.meta:SetText(meta)
end

--- Draw the screen.
function K.Render()
    local view = K.View()
    for _, frame in ipairs(Frames()) do
        frame:Show()
    end
    if not view then
        K.Hide()
        return
    end
    local stances, pages = false, false
    for _, role in ipairs(view.block.roles) do
        stances, pages = stances or role[3] > 0, pages or (role[4] or 0) > 0
    end
    ui.roleLabel:SetText(stances and "Stance" or pages and "Bar page" or "Role")
    local bar = table.concat(view.plan.bar or {}, ", ")
    local switch = "."
    if stances then
        switch = ", which changes with your stance. Other keys stay the same."
    elseif pages then
        switch = ": turn its page with the arrows by the bar to change role. Other keys stay the same."
    end
    ui.keyLegend:SetText(string.format("|cff4caf50Green|r: easiest keys\n|cff3d8be0Blue|r: next\n"
        .. "|cffc9963aGold|r: least used\n\n%s%s", bar ~= "" and ("Keys " .. bar .. " are on your main bar"
        .. switch) or "", "\n\nRight-click a key to change it. Drag a key to an action bar button."))
    for _, button in ipairs(ui.keyButtons) do
        RenderKey(button, view)
    end
    ui.keyReset:SetEnabled(next(view.edits) ~= nil)
    if type(ui.planDrop.GenerateMenu) == "function" then
        ui.planDrop:GenerateMenu()
        ui.roleDrop:GenerateMenu()
    end
    RenderDetails(view)
end

return K
