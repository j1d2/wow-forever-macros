--- Playbook's window: a menu on the left (your class, its Key Plans, Talents, Trainer and
-- How to Play, each category of macros every class can use, and Turned on), and the chosen
-- line's macros on the right, greyed until you can use them, ticked when they're on this character. Every change (make, update,
-- delete, put on a bar) runs only on the player's click, never in combat, and only on a macro
-- Playbook made. The rules (statuses, rows, which macro is Playbook's) are in PlaybookRules.lua;
-- this file reads the game, draws, and makes the calls.
local ADDON_NAME, ns = ...
local R, DATA = ns.Rules, ns.Data

local P = {}
ns.Playbook = P

-- The question mark icon: with #showtooltip the game shows the spell's own icon on the bar.
P.ICON = 134400
P.WIDTH, P.HEIGHT = 720, 660
P.MENU_WIDTH, P.MENU_ROW, P.MENU_COUNT = 150, 26, 8
P.PANE_LEFT = 12 + P.MENU_WIDTH + 8
P.ROW_HEIGHT, P.ROW_COUNT = 34, 11
P.LIST_TOP = 92
P.DETAILS_TOP = P.LIST_TOP + P.ROW_HEIGHT * P.ROW_COUNT + 8
P.COMBAT_TEXT = "In combat: changes wait until the fight ends."

local db, charDB -- PlaybookDB (account) and PlaybookCharDB (this character), set at load
local ui = {} -- frames, made once by P.Build
-- combat: set by PLAYER_REGEN_DISABLED/ENABLED, since the game's lockdown starts only after
-- the first of them. levelUp: PLAYER_LEVEL_UP's new level; UnitLevel can lag behind it.
local state = { offset = 0, rows = {}, selected = nil, combat = false, levelUp = 0 }
-- Shared so the offline tests can find the frames and the list.
P.ui, P.state = ui, state

--- Print one line to chat, marked as Playbook's.
-- @param text the line
function P.Say(text)
    print("|cff66bbffPlaybook:|r " .. text)
end

--- The game's macro limits (Blizzard's MacroConsts).
-- @return account limit, character limit
function P.Limits()
    local consts = Constants and Constants.MacroConsts or {}
    return consts.MAX_ACCOUNT_MACROS or 120, consts.MAX_CHARACTER_MACROS or 30
end

--- The character's macros, read fresh: indexes move whenever a macro comes or goes.
-- @return list of { index, name, body }, and the set of every macro name (account too)
function P.ReadMacros()
    local maxAccount = P.Limits()
    local numAccount, numCharacter = GetNumMacros()
    local list, names = {}, {}
    for index = 1, numAccount or 0 do
        local name = GetMacroInfo(index)
        if name then
            names[name] = true
        end
    end
    for index = maxAccount + 1, maxAccount + (numCharacter or 0) do
        local name, _, body = GetMacroInfo(index)
        if name then
            names[name] = true
            list[#list + 1] = { index = index, name = name, body = body }
        end
    end
    return list, names, numCharacter or 0, (numAccount or 0) + (numCharacter or 0)
end

--- Whether this character knows a spell, by name. The API docs say the spellbook can also hold
-- spells not learned yet ("future spells"), so a spell found by name must be known, or sit in a
-- learned spellbook slot. A pet's spells are found but sit in the pet's spellbook.
-- @param name the spell's name
-- @param how how Playbook's data says it's learned
-- @return true when known
function P.Known(name, how)
    local info = C_Spell.GetSpellInfo(name)
    if not (info and info.spellID) then
        return false
    end
    if how and how:match("^pet") then
        return true
    end
    if C_SpellBook.IsSpellKnown(info.spellID) then
        return true
    end
    -- By name, so any learned rank counts: hidden slots hold replaced ranks; no future spells.
    return C_SpellBook.FindSpellBookSlotForSpell(name, true, true, false, true) ~= nil
end

--- The name a macro should have now: the data's, unless another macro has it.
-- @param macro a data macro
-- @param names every macro name in the game, from P.ReadMacros
-- @return the name, or nil when it's taken
local function WantedName(macro, names)
    return not R.NameInUse(macro.button, names) and macro.button or nil
end

--- Who is playing: class, race, level, and the spell check.
-- @return the who table, or nil for a class Playbook has no data for
function P.Who()
    local _, classToken = UnitClass("player")
    local class = R.Class(classToken, DATA)
    if not class then
        return nil
    end
    local raceName, raceToken = UnitRace("player")
    local race = R.Race(raceToken, UnitFactionGroup("player"), DATA)
    return { class = class[1], className = class[2], classRow = class, race = race and race[1],
        raceName = race and race[2] or raceName, level = math.max(UnitLevel("player"), state.levelUp),
        known = P.Known }
end

--- Rebuild the list from the game and the saved choices, then draw it.
function P.Refresh()
    if not (ui.frame and ui.frame:IsShown()) then
        return
    end
    local who = P.Who()
    local macros, names, count, total = P.ReadMacros()
    local function OwnedFor(macro)
        local owned = R.Owned(charDB.made[macro.key], macros, macro.body, P.MacroIcon(macro), WantedName(macro, names))
        if owned == nil and total > 0 then
            -- Deleted in the macro window: forget it, so a macro the player later gives that
            -- name is never taken for Playbook's. Not while the game reports no macros at all,
            -- which can mean its macro list isn't loaded yet.
            charDB.made[macro.key] = nil
        end
        return owned
    end
    state.who = who
    if who then
        -- Each macro at the version this character should have, so a new one shows as Update.
        local data = R.Versions(DATA, who)
        state.data = data
        state.menu = R.Menu(data, who, OwnedFor)
        -- A /reload keeps the file list the game started with, so after an update that added a
        -- screen's file (PlaybookPlay.lua, say) it's missing until the game restarts: no menu
        -- line for that screen until then. How to Play has none for a build without steps either.
        for i = #state.menu, 1, -1 do
            local key = state.menu[i].key
            local screen = P.Screen(key)
            local missing = screen == nil or (key == R.PLAY and not screen.HasSteps())
            if P.IsScreen(key) and missing then
                table.remove(state.menu, i)
            end
        end
        local known = false
        for _, item in ipairs(state.menu) do
            known = known or item.key == charDB.view
        end
        if not known then
            charDB.view = R.CLASS
        end
        local view = charDB.view
        -- The Tree dropdown only shows on the class line, once the class has a macro for some trees.
        state.trees = view == R.CLASS and R.HasTrees(DATA, who.class)
        state.rows = R.Rows(data, who, { category = view, tree = state.trees and charDB.tree or R.ANY,
            show = charDB.show }, OwnedFor)
        state.updatable = R.Updatable(R.Rows(data, who, { category = R.TURNED_ON }, OwnedFor))
        ui.who:SetText(string.format("%s %s, level %d", who.raceName or "", who.className, who.level))
    else
        state.menu, state.rows, state.updatable, state.trees = {}, {}, {}, false
        ui.who:SetText("Playbook has no macros for this class yet.")
    end
    ui.tree:SetShown(state.trees)
    ui.treeLabel:SetShown(state.trees)
    local listView = charDB.view ~= R.TURNED_ON and not P.Screen(charDB.view)
    ui.show:SetShown(listView)
    ui.showLabel:SetShown(listView)
    ui.onNote:SetShown(charDB.view == R.TURNED_ON)
    state.offset = math.max(0, math.min(state.offset, #state.rows - P.ROW_COUNT))
    -- The Tree choices depend on the class, so the dropdown's label is worked out again.
    if type(ui.tree.GenerateMenu) == "function" then
        ui.tree:GenerateMenu()
    end
    local _, maxCharacter = P.Limits()
    ui.count:SetText(string.format("Character macros %d of %d", count, maxCharacter))
    P.Render()
end

--- The row a macro key is on, or nil.
-- @param key a macro key
-- @return the row
local function RowFor(key)
    for _, row in ipairs(state.rows) do
        if row.macro and row.macro.key == key then
            return row
        end
    end
    return nil
end

--- The icon a row shows: its first spell's, when the game has it, else the question mark.
-- @param macro a data macro
-- @return a texture
local iconFiles = {}

--- The game's file ID for an icon name from Playbook's data (Interface\Icons\<name>), or nil
-- when the game doesn't have it.
-- @param name an icon name, such as "INV_Misc_Bone_HumanSkull_01"
-- @return a file ID, or nil
function P.IconFile(name)
    if iconFiles[name] == nil then
        -- Guarded: drawing the list must never fail on an icon. Blizzard documents this call for
        -- Forever but its own code doesn't use it, so a missing call or an error means no icon.
        local ok, id = false, nil
        if type(GetFileIDFromPath) == "function" then
            ok, id = pcall(GetFileIDFromPath, "Interface\\Icons\\" .. name)
        end
        iconFiles[name] = ok and type(id) == "number" and id > 0 and id or false
    end
    return iconFiles[name] or nil
end

--- The icon a new or updated macro gets: its icon: field's file when the game has it, else the
-- question mark, which lets #showtooltip show the spell's own icon on the bar.
-- @param macro a data macro
-- @return a file ID
function P.MacroIcon(macro)
    return macro.icon and P.IconFile(macro.icon) or P.ICON
end

--- The icon a row shows: its icon: field's, else its first spell's when the game has it, else
-- the question mark.
-- @param macro a data macro
-- @return a texture
function P.IconFor(macro)
    if macro.icon then
        return P.IconFile(macro.icon) or P.ICON
    end
    local first = macro.spells[1]
    local texture = first and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(first[1])
    return texture or P.ICON
end

--- Draw the visible rows of the list.
-- @param combat true in combat
function P.RenderList(combat)
    for i, frame in ipairs(ui.rows) do
        local row = state.rows[state.offset + i]
        frame.row = row
        frame:SetShown(row ~= nil)
        if row then
            local status = row.status
            frame.check:SetChecked(row.owned ~= nil)
            frame.check:SetEnabled(not combat and (row.owned ~= nil or not status.grey))
            frame.icon:SetTexture(P.IconFor(row.macro))
            frame.icon:SetDesaturated(status.grey)
            -- On Turned on, where each row is from leads its description, so the name stays one line.
            local tag = charDB.view == R.TURNED_ON and ("|cff8ab4ff" .. row.tag .. "|r  ") or ""
            frame.name:SetText(row.macro.name)
            frame.about:SetText(tag .. row.macro.about)
            frame.status:SetText("|cff" .. status.color .. status.text .. "|r")
            frame.selected:SetShown(state.selected == row.macro.key)
        end
    end
end

--- Whether a menu line has a screen of its own, instead of a list of macros.
-- @param view a menu key
-- @return true when it does
function P.IsScreen(view)
    for _, key in ipairs(R.SCREENS) do
        if key == view then
            return true
        end
    end
    return false
end

--- A menu line's own screen module (Key Plans, Talents, Trainer, How to Play), or nil for a list of macros. A
-- screen's file can be missing until a restart (see P.Refresh), so its module can be nil too.
-- @param view a menu key
-- @return the module, or nil
function P.Screen(view)
    if view == R.KEY_PLANS then
        return ns.Keys
    elseif view == R.TALENTS then
        return ns.Talents
    elseif view == R.TRAINER then
        return ns.Trainer
    elseif view == R.PLAY then
        return ns.Play
    end
    return nil
end

--- Draw the visible rows, the details box, the footer and the combat line.
function P.Render()
    local combat = state.combat or InCombatLockdown()
    -- Key Plans, Talents, Trainer and How to Play have their own screens (PlaybookKeys.lua,
    -- PlaybookTalents.lua, PlaybookTrainer.lua, PlaybookPlay.lua) where the list and its details go.
    local screen = state.who ~= nil and P.Screen(charDB.view) or nil
    for _, view in ipairs(R.SCREENS) do
        local other = P.Screen(view)
        if other and other ~= screen then
            other.Hide()
        end
    end
    ui.list:SetShown(screen == nil)
    if screen then
        ui.toggle:Hide()
        ui.pickup:Hide()
        ui.update:Hide()
        P.RenderMenu()
        screen.Render()
    else
        P.RenderList(combat)
        P.SetScroll()
        P.RenderMenu()
        P.RenderDetails(combat)
    end
    local updates = #(state.updatable or {})
    ui.updateAll:SetText(string.format("Update all (%d)", updates))
    ui.updateAll:SetShown(updates > 0)
    ui.updateAll:SetEnabled(not combat)
    -- How to Play fills the pane and changes no macro, so it has no room or need for the combat line.
    ui.combat:SetShown(combat and not (screen and screen.FULL_PANE))
end

--- What the macro's next version waits for, for the details box.
-- @param macro a data macro at its current version (R.Current)
-- @return " Gets better at level N." or " Learn X for its next version.", or ""
function P.NextText(macro)
    if macro.nextSpell then
        return string.format(" Learn %s for its next version.", macro.nextSpell)
    elseif macro.nextLevel then
        return string.format(" Gets better at level %d.", macro.nextLevel)
    end
    return ""
end

--- Draw the details box for the clicked row.
-- @param combat true in combat
function P.RenderDetails(combat)
    local row = state.selected and RowFor(state.selected)
    if not row then
        ui.body:SetText("Click a row to see its macro. Drag a row to an action bar button.")
        ui.meta:SetText("")
        ui.toggle:Hide()
        ui.pickup:Hide()
        ui.update:Hide()
        return
    end
    local macro, status = row.macro, row.status
    ui.body:SetText(macro.body)
    local iconNote = macro.icon and not P.IconFile(macro.icon)
        and " Its icon isn't in this game, so it shows a question mark." or ""
    -- Whether a macro was tried in game is the repo's bookkeeping (its pages say so), not the player's.
    ui.meta:SetText(string.format("Level %d+, for %s. In game as \"%s\". %s%s%s", macro.level, macro.use,
        macro.button, status.why, P.NextText(macro), iconNote))
    ui.toggle:Show()
    ui.toggle:SetText(row.owned and "Turn off" or "Turn on")
    ui.toggle:SetEnabled(not combat and (row.owned ~= nil or not status.grey))
    ui.pickup:Show()
    ui.pickup:SetEnabled(not combat and (row.owned ~= nil or not status.grey))
    ui.update:SetShown(status.key == "update" or status.key == "edited")
    ui.update:SetEnabled(not combat)
end

--- Draw the left menu: one line per item, the chosen one marked, gold for updates waiting.
function P.RenderMenu()
    for i, button in ipairs(ui.menu) do
        local item = state.menu[i]
        button.item = item
        button:SetShown(item ~= nil)
        if item then
            button.label:SetText(item.label)
            local waiting = item.updates > 0 and string.format(" |cfff5c542^%d|r", item.updates) or ""
            button.count:SetText(item.count and (item.count .. waiting) or "")
            button.selected:SetShown(charDB.view == item.key)
            button.line:SetShown(item.key == R.TURNED_ON) -- a line above Turned on
        end
    end
end

--- Pick a menu line: its macros show, from the top, with nothing selected.
-- @param key R.CLASS, a category slug or R.TURNED_ON
function P.SetCategory(key)
    charDB.view = key
    state.offset, state.selected = 0, nil
    P.Refresh()
end

--- Ask before overwriting or deleting a macro the player changed.
-- @param text the question
-- @param onYes called when the player agrees
function P.Confirm(text, onYes)
    StaticPopup_Show("PLAYBOOK_CONFIRM", text, nil, onYes)
end

--- Find Playbook's own macro for a data macro, read fresh just before a change.
-- @param macro a data macro
-- @return the R.Owned result, or nil
local function Resolve(macro)
    local macros, names = P.ReadMacros()
    return R.Owned(charDB.made[macro.key], macros, macro.body, P.MacroIcon(macro), WantedName(macro, names))
end
P.OwnedFor = Resolve

--- This character's saved variables (PlaybookCharDB), for the Key Plans screen.
-- @return the table
function P.SavedChar()
    return charDB
end

--- Whether a change must wait: in combat the game blocks macro changes anyway.
-- @return true when the change must stop
local function Blocked()
    if InCombatLockdown() then
        P.Say(P.COMBAT_TEXT)
        return true
    end
    return false
end

--- Make the macro as a character macro, and remember what Playbook wrote.
-- @param macro a data macro
-- @return the new macro's index, or nil when it couldn't be made
function P.TurnOn(macro)
    if Blocked() then
        return nil
    end
    local owned = Resolve(macro)
    if owned and owned.index then
        return owned.index
    end
    local _, names, count = P.ReadMacros()
    local _, maxCharacter = P.Limits()
    if count >= maxCharacter then
        P.Say(string.format("Your character macros are full (%d). Turn one off, then try again.", maxCharacter))
        return nil
    end
    if R.NameInUse(macro.button, names) then
        P.Say(string.format("A macro named \"%s\" is already there. Rename or delete it in /macro, then "
            .. "try again.", macro.button))
        return nil
    end
    local icon = P.MacroIcon(macro)
    local index = CreateMacro(macro.button, icon, macro.body, true) -- reviewed: the player's click on this row
    if not index or index == 0 then
        P.Say("The game didn't make the macro. Try again.")
        return nil
    end
    charDB.made[macro.key] = { name = macro.button, body = macro.body, icon = icon }
    return index
end

--- Delete Playbook's macro. An edited one asks first; one that can't be told apart is left alone.
-- @param macro a data macro
-- @param sure true once the player agreed to delete an edited macro
function P.TurnOff(macro, sure)
    if Blocked() then
        return
    end
    local owned = Resolve(macro)
    if not owned then
        charDB.made[macro.key] = nil
        return
    end
    if owned.state == "unsure" then
        P.Say(R.WHY.unsure)
        return
    end
    if owned.state == "edited" and not sure then
        P.Confirm(string.format("You changed \"%s\" in the macro window. Delete it anyway? Its bar "
            .. "buttons go with it.", charDB.made[macro.key].name), function()
            P.TurnOff(macro, true)
            P.Refresh()
        end)
        return
    end
    DeleteMacro(owned.index) -- reviewed: the player's click; Playbook's own macro, found again just now
    charDB.made[macro.key] = nil
end

--- Rewrite Playbook's macro with the current text, in place, so bar buttons stay.
-- @param macro a data macro
-- @param sure true once the player agreed to overwrite an edited macro
function P.Update(macro, sure)
    if Blocked() then
        return
    end
    local owned = Resolve(macro)
    if not owned or owned.state == "unsure" then
        P.Say(owned and R.WHY.unsure or "That macro isn't on this character any more.")
        return
    end
    if owned.state == "edited" and not sure then
        P.Confirm(string.format("You changed \"%s\" in the macro window. Replace your change with "
            .. "Playbook's version?", charDB.made[macro.key].name), function()
            P.Update(macro, true)
            P.Refresh()
        end)
        return
    end
    -- Icon and text from the data, as Blizzard's own macro window calls it. The name follows the
    -- data too (a macro renamed since it was made), unless another macro has that name.
    local made, icon = charDB.made[macro.key], P.MacroIcon(macro)
    local _, names = P.ReadMacros()
    local name = R.NameInUse(macro.button, names) and made.name or macro.button
    -- Record the new version first: the game can fire UPDATE_MACROS during the edit, and the
    -- refresh it runs forgets a record whose name no macro has (a rename seen in game went off).
    -- So the edit below comes last.
    made.name, made.body, made.icon = name, macro.body, icon
    EditMacro(owned.index, name, icon, macro.body) -- reviewed: the player's click; Playbook's own macro, in place
end

--- Update every macro with a newer version, leaving edited ones alone.
function P.UpdateAll()
    for _, row in ipairs(state.updatable or {}) do
        P.Update(row.macro)
    end
end

--- Put the macro on the cursor to drop on a bar, making it first if it isn't on yet.
-- @param macro a data macro
function P.PutOnBar(macro)
    if Blocked() then
        return
    end
    local owned = Resolve(macro)
    local index = owned and owned.index or (not owned and P.TurnOn(macro))
    if index then
        PickupMacro(index)
    end
end

--- A row was dragged: its macro goes on the cursor, as Put on bar does, once it can be used;
-- otherwise chat says why not.
-- @param row a list row (macro, status, owned)
function P.DragRow(row)
    if row.owned == nil and row.status.grey then
        P.Say(row.status.why)
    else
        P.PutOnBar(row.macro)
    end
    P.Refresh()
end

--- A row's checkbox was clicked: tick makes the macro, untick deletes it.
-- @param frame the row frame
function P.OnCheck(frame)
    local row = frame.row
    state.selected = row.macro.key
    if frame.check:GetChecked() then
        P.TurnOn(row.macro)
    else
        P.TurnOff(row.macro)
    end
    P.Refresh()
end

--- Pick a Tree or Show value and redraw.
-- @param key "tree" or "show"
-- @param value the choice
function P.SetView(key, value)
    charDB[key] = value
    state.offset = 0
    P.Refresh()
end

--- Move the list by some rows (negative moves up).
-- @param rows how many
function P.Scroll(rows)
    state.offset = math.max(0, math.min(state.offset + rows, #state.rows - P.ROW_COUNT))
    P.Render()
end

--- Match the scroll bar to the list.
function P.SetScroll()
    local bar, total = ui.scrollBar, #state.rows
    local last = math.max(0, total - P.ROW_COUNT)
    bar.first, bar.last = state.offset, last
    bar:SetVisibleExtentPercentage(total > 0 and math.min(1, P.ROW_COUNT / total) or 1)
    bar:SetPanExtentPercentage(last > 0 and 1 / last or 1)
    if not bar.moving then
        bar:SetScrollPercentage(last > 0 and state.offset / last or 0)
    end
end

--- Show the macro text and why under the mouse.
-- @param frame the row frame
local function RowTooltip(frame)
    local row = frame.row
    if not (row and row.macro) then
        return
    end
    GameTooltip:SetOwner(frame, "ANCHOR_RIGHT")
    GameTooltip:AddLine(row.macro.name)
    GameTooltip:AddLine(row.status.why, 1, 1, 1, true)
    GameTooltip:AddLine(row.macro.body, 0.8, 0.8, 0.8, true)
    if row.owned then
        GameTooltip:AddLine("Turning it off deletes the macro, and its bar buttons go with it.", 1, 0.6, 0.2, true)
    end
    GameTooltip:Show()
end

--- Make one list row: a click selects it, its checkbox turns the macro on or off.
-- @param parent the list panel
-- @param i the row's place, from 1
-- @return the row frame
local function MakeRow(parent, i)
    local frame = CreateFrame("Button", nil, parent)
    frame:SetSize(P.WIDTH - P.PANE_LEFT - 26, P.ROW_HEIGHT)
    frame:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, -(i - 1) * P.ROW_HEIGHT)
    frame.selected = frame:CreateTexture(nil, "BACKGROUND")
    frame.selected:SetAllPoints(frame)
    frame.selected:SetColorTexture(0.96, 0.77, 0.26, 0.15)
    frame.check = CreateFrame("CheckButton", nil, frame, "UICheckButtonTemplate")
    frame.check:SetSize(24, 24)
    frame.check:SetPoint("LEFT", frame, "LEFT", 0, 0)
    frame.check:SetScript("OnClick", function()
        P.OnCheck(frame)
    end)
    frame.icon = frame:CreateTexture(nil, "ARTWORK")
    frame.icon:SetSize(26, 26)
    frame.icon:SetPoint("LEFT", frame, "LEFT", 28, 0)
    frame.name = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.name:SetPoint("TOPLEFT", frame, "TOPLEFT", 60, -3)
    frame.name:SetPoint("RIGHT", frame, "RIGHT", -84, 0)
    frame.name:SetJustifyH("LEFT")
    frame.name:SetWordWrap(false)
    frame.about = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    frame.about:SetPoint("TOPLEFT", frame.name, "BOTTOMLEFT", 0, -2)
    frame.about:SetPoint("RIGHT", frame, "RIGHT", -84, 0)
    frame.about:SetJustifyH("LEFT")
    frame.about:SetWordWrap(false)
    frame.status = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    frame.status:SetPoint("RIGHT", frame, "RIGHT", -4, 0)
    frame.status:SetWidth(80)
    frame.status:SetJustifyH("RIGHT")
    frame:SetScript("OnClick", function(self)
        if self.row and self.row.macro then
            state.selected = self.row.macro.key
            P.Render()
        end
    end)
    -- Drag a row onto an action bar: the same as Put on bar.
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(self)
        if self.row and self.row.macro then
            state.selected = self.row.macro.key
            P.DragRow(self.row)
        end
    end)
    frame:SetScript("OnEnter", RowTooltip)
    frame:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    return frame
end

--- A Blizzard dropdown with radio choices.
-- @param parent its parent
-- @param choices list of { value, label }, or a function returning one
-- @param key the charDB field it sets
-- @return the dropdown
local function MakeDropdown(parent, choices, key)
    local dropdown = CreateFrame("DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
    dropdown:SetWidth(140)
    dropdown:SetupMenu(function(_, root)
        local list = type(choices) == "function" and choices() or choices
        for _, choice in ipairs(list) do
            root:CreateRadio(choice[2], function(value)
                return charDB[key] == value
            end, function(value)
                P.SetView(key, value)
            end, choice[1])
        end
    end)
    return dropdown
end

--- A plain red button.
-- @param parent its parent
-- @param text its label
-- @param width its width
-- @param onClick what a click does
-- @return the button
function P.NewButton(parent, text, width, onClick)
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetSize(width, 22)
    button:SetText(text)
    button:SetScript("OnClick", onClick)
    return button
end

--- Run an action on the selected row, then redraw.
-- @param action P.TurnOn, P.TurnOff, P.Update or P.PutOnBar
-- @return the click handler
local function OnSelected(action)
    return function()
        local row = state.selected and RowFor(state.selected)
        if row then
            action(row.macro)
            P.Refresh()
        end
    end
end

--- Make the window, once.
function P.Build()
    local frame = CreateFrame("Frame", "PlaybookFrame", UIParent, "ButtonFrameTemplate")
    ui.frame = frame
    frame:SetSize(P.WIDTH, P.HEIGHT)
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    if type(frame.SetTitle) == "function" then
        frame:SetTitle("Playbook")
    end
    if type(frame.SetPortraitToAsset) == "function" then
        frame:SetPortraitToAsset("Interface\\AddOns\\Playbook\\Media\\Icon")
    end
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        self:SetUserPlaced(false)
        local x, y = self:GetCenter()
        if x and y then
            charDB.position = { x = math.floor(x + 0.5), y = math.floor(y + 0.5) }
        end
    end)
    frame:SetScript("OnShow", P.Refresh)
    P.Place()
    if type(UISpecialFrames) == "table" then
        table.insert(UISpecialFrames, "PlaybookFrame")
    end

    ui.who = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    ui.who:SetPoint("TOPLEFT", frame, "TOPLEFT", 64, -34)
    -- Show first, so hiding Tree (most classes for now) leaves no gap.
    ui.showLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    ui.showLabel:SetPoint("TOPLEFT", frame, "TOPLEFT", P.PANE_LEFT + 4, -66)
    ui.showLabel:SetText("Show")
    ui.show = MakeDropdown(frame, R.SHOW_CHOICES, "show")
    ui.show:SetPoint("LEFT", ui.showLabel, "RIGHT", 6, 0)
    ui.treeLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    ui.treeLabel:SetPoint("LEFT", ui.show, "RIGHT", 14, 0)
    ui.treeLabel:SetText("Tree")
    ui.tree = MakeDropdown(frame, function()
        return R.TreeChoices(state.who and state.who.classRow)
    end, "tree")
    ui.tree:SetPoint("LEFT", ui.treeLabel, "RIGHT", 6, 0)
    ui.onNote = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    ui.onNote:SetPoint("TOPLEFT", frame, "TOPLEFT", P.PANE_LEFT + 4, -70)
    ui.onNote:SetText("Everything on this character, from every category.")

    -- The left menu: a highlight bar marks the chosen line.
    local menu = CreateFrame("Frame", nil, frame)
    menu:SetPoint("TOPLEFT", frame, "TOPLEFT", 12, -62)
    menu:SetSize(P.MENU_WIDTH, P.MENU_ROW * P.MENU_COUNT)
    local divider = frame:CreateTexture(nil, "ARTWORK")
    divider:SetColorTexture(0.35, 0.35, 0.35, 0.8)
    divider:SetSize(1, P.HEIGHT - 62 - 34)
    divider:SetPoint("TOPLEFT", frame, "TOPLEFT", P.PANE_LEFT - 5, -62)
    ui.menu = {}
    for i = 1, P.MENU_COUNT do
        local button = CreateFrame("Button", nil, menu)
        button:SetSize(P.MENU_WIDTH, P.MENU_ROW)
        button:SetPoint("TOPLEFT", menu, "TOPLEFT", 0, -(i - 1) * P.MENU_ROW)
        button.selected = button:CreateTexture(nil, "BACKGROUND")
        button.selected:SetAllPoints(button)
        button.selected:SetColorTexture(0.96, 0.77, 0.26, 0.2)
        button.label = button:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        button.label:SetPoint("LEFT", button, "LEFT", 8, 0)
        button.count = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        button.count:SetPoint("RIGHT", button, "RIGHT", -8, 0)
        button.line = button:CreateTexture(nil, "ARTWORK")
        button.line:SetColorTexture(0.35, 0.35, 0.35, 0.8)
        button.line:SetSize(P.MENU_WIDTH - 16, 1)
        button.line:SetPoint("TOP", button, "TOP", 0, 0)
        button:SetScript("OnClick", function(self)
            if self.item then
                P.SetCategory(self.item.key)
            end
        end)
        ui.menu[i] = button
    end

    local list = CreateFrame("Frame", nil, frame)
    list:SetPoint("TOPLEFT", frame, "TOPLEFT", P.PANE_LEFT, -P.LIST_TOP)
    list:SetSize(P.WIDTH - P.PANE_LEFT - 12, P.ROW_HEIGHT * P.ROW_COUNT)
    ui.list = list
    list:EnableMouseWheel(true)
    list:SetScript("OnMouseWheel", function(_, delta)
        P.Scroll(-delta)
    end)
    ui.rows = {}
    for i = 1, P.ROW_COUNT do
        ui.rows[i] = MakeRow(list, i)
    end
    local bar = CreateFrame("EventFrame", nil, list, "MinimalScrollBar")
    bar:SetPoint("TOPRIGHT", list, "TOPRIGHT", 0, 0)
    bar:SetHeight(P.ROW_HEIGHT * P.ROW_COUNT)
    bar.first, bar.last = 0, 0
    bar.wheelPanScalar = 1
    bar:SetHideIfUnscrollable(true)
    bar:RegisterCallback("OnScroll", function(_, percentage)
        local target = math.floor((percentage or 0) * bar.last + 0.5)
        if target ~= bar.first then
            bar.moving = true
            P.Scroll(target - bar.first)
            bar.moving = false
        end
    end, bar)
    ui.scrollBar = bar

    ui.combat = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    ui.combat:SetPoint("TOPLEFT", frame, "TOPLEFT", P.PANE_LEFT + 4, -(P.DETAILS_TOP - 4))
    ui.combat:SetText("|cffff5a5a" .. P.COMBAT_TEXT .. "|r")
    ui.body = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    ui.body:SetPoint("TOPLEFT", frame, "TOPLEFT", P.PANE_LEFT + 4, -(P.DETAILS_TOP + 10))
    ui.body:SetWidth(P.WIDTH - P.PANE_LEFT - 150)
    ui.body:SetJustifyH("LEFT")
    ui.meta = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    ui.meta:SetPoint("TOPLEFT", ui.body, "BOTTOMLEFT", 0, -6)
    ui.meta:SetWidth(P.WIDTH - P.PANE_LEFT - 150)
    ui.meta:SetJustifyH("LEFT")
    ui.toggle = P.NewButton(frame, "Turn on", 110, function()
        local row = state.selected and RowFor(state.selected)
        if row then
            OnSelected(row.owned and P.TurnOff or P.TurnOn)()
        end
    end)
    ui.toggle:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -16, -(P.DETAILS_TOP + 8))
    ui.pickup = P.NewButton(frame, "Put on bar", 110, OnSelected(P.PutOnBar))
    ui.pickup:SetPoint("TOPRIGHT", ui.toggle, "BOTTOMRIGHT", 0, -6)
    ui.update = P.NewButton(frame, "Update", 110, OnSelected(P.Update))
    ui.update:SetPoint("TOPRIGHT", ui.pickup, "BOTTOMRIGHT", 0, -6)

    ui.count = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    ui.count:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 16, 10)
    ui.buttonCheck = CreateFrame("CheckButton", nil, frame, "UICheckButtonTemplate")
    ui.buttonCheck:SetSize(22, 22)
    ui.buttonCheck:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 180, 4)
    ui.buttonCheck:SetChecked(db.showButton ~= false)
    ui.buttonCheck:SetScript("OnClick", function(self)
        P.ShowButton(self:GetChecked())
    end)
    local checkLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    checkLabel:SetPoint("LEFT", ui.buttonCheck, "RIGHT", 2, 0)
    checkLabel:SetText("Playbook button")
    ui.updateAll = P.NewButton(frame, "Update all", 120, function()
        P.UpdateAll()
        P.Refresh()
    end)
    ui.updateAll:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -12, 6)
    for _, view in ipairs(R.SCREENS) do
        local screen = P.Screen(view)
        if screen then
            screen.Build(P, frame)
        end
    end
    frame:Hide()
end

--- Put the window where this character left it, or in the middle.
function P.Place()
    local frame, spot = ui.frame, charDB.position
    frame:ClearAllPoints()
    if spot then
        frame:SetPoint("CENTER", UIParent, "BOTTOMLEFT", spot.x, spot.y)
    else
        frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end
end

--- Open or close the window.
function P.Toggle()
    if not ui.frame then
        state.who = P.Who() -- the Tree dropdown's choices need the class before it's made
        P.Build()
    end
    ui.frame:SetShown(not ui.frame:IsShown())
end

--- The Playbook button: on screen unless the player turns it off (the window's checkbox or
-- /playbook button). Drag it anywhere; right-click puts it back by Unmaker's default spot.
-- @return the button
function P.MakeButton()
    local button = CreateFrame("Button", "PlaybookOpenButton", UIParent, "UIPanelButtonTemplate")
    ui.openButton = button
    button:SetSize(80, 20)
    button:SetText("Playbook")
    button:SetFrameStrata("HIGH")
    button:SetMovable(true)
    button:SetClampedToScreen(true)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:RegisterForDrag("LeftButton")
    button:SetScript("OnClick", function(_, mouseButton)
        if mouseButton == "RightButton" then
            db.buttonSpot = nil
            P.UpdateButton()
        else
            P.Toggle()
        end
    end)
    button:SetScript("OnDragStart", button.StartMoving)
    button:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        -- Playbook keeps the spot itself, so the game's layout file doesn't move it too.
        self:SetUserPlaced(false)
        local x, y = self:GetCenter()
        if x and y then
            db.buttonSpot = { x = math.floor(x + 0.5), y = math.floor(y + 0.5) }
        end
        P.UpdateButton()
    end)
    button:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine("Playbook")
        GameTooltip:AddLine("Click to open it. Drag this button anywhere; right-click puts it back. "
            .. "Turn it off in the Playbook window.", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    P.UpdateButton()
    return button
end

--- Place the button at its dragged spot, or its default (just above Unmaker's, bottom right), and
-- show it unless it's turned off.
function P.UpdateButton()
    local button = ui.openButton
    if ui.buttonCheck then
        ui.buttonCheck:SetChecked(db.showButton ~= false)
    end
    if not button then
        return
    end
    button:ClearAllPoints()
    if db.buttonSpot then
        button:SetPoint("CENTER", UIParent, "BOTTOMLEFT", db.buttonSpot.x, db.buttonSpot.y)
    else
        button:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -20, 346)
    end
    button:SetShown(db.showButton ~= false)
end

--- Turn the Playbook button on or off.
-- @param shown true to show it
function P.ShowButton(shown)
    db.showButton = shown and true or false
    P.UpdateButton()
end

--- /playbook (or /pb): open the window. "/playbook button" turns the Playbook button off or on.
-- @param message the text after the command
function P.Command(message)
    if (message or ""):lower():match("^%s*button") then
        P.ShowButton(db.showButton == false)
        P.Say(db.showButton and "The Playbook button is back. Drag it anywhere." or
            "The Playbook button is hidden. /playbook button brings it back.")
        return
    end
    P.Toggle()
end

--- Set up the saved data once the addon's saved variables are loaded.
function P.Load()
    PlaybookDB = PlaybookDB or {}
    PlaybookCharDB = PlaybookCharDB or {}
    db, charDB = PlaybookDB, PlaybookCharDB
    db.spike = nil -- the 0.0.x test build's results
    charDB.made = charDB.made or {}
    for _, made in pairs(charDB.made) do
        made.icon = made.icon or P.ICON -- 0.1.0 made every macro with the question mark
    end
    charDB.tree = charDB.tree or R.ANY
    charDB.show = charDB.show == "ready" and "ready" or "all" -- 0.1.0's "on" choice is now Turned on
    charDB.view = charDB.view or R.CLASS
    R.Forget(charDB.made, DATA)
end

--- The game's events.
P.EVENTS = {
    ADDON_LOADED = function(name)
        if name == ADDON_NAME then
            P.Load()
        end
    end,
    PLAYER_LOGIN = function()
        P.MakeButton()
    end,
}
P.EVENTS.UPDATE_MACROS = P.Refresh
P.EVENTS.SPELLS_CHANGED = P.Refresh
-- Talent points applied in the game's talent window: Talents ticks the steps done. Read with the
-- window closed too, so Talents knows which ranks were applied when more are placed later.
P.EVENTS.TRAIT_CONFIG_UPDATED = function()
    if ns.Talents then
        ns.Talents.ReadGame()
    end
    P.Refresh()
end
-- The same at login, once the game has its talents ready, and on a change to the other spec.
for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "TRAIT_CONFIG_LIST_UPDATED", "ACTIVE_TALENT_GROUP_CHANGED" }) do
    P.EVENTS[event] = P.EVENTS.TRAIT_CONFIG_UPDATED
end
-- A point placed or taken back there, before Apply: Talents follows along.
for _, event in ipairs({ "TRAIT_NODE_CHANGED", "TRAIT_NODE_CHANGED_PARTIAL", "TRAIT_TREE_CHANGED",
    "TRAIT_TREE_CURRENCY_INFO_UPDATED" }) do
    P.EVENTS[event] = function()
        if ns.Talents and ui.frame then -- the window is made when it's first opened
            ns.Talents.OnPointsChanged()
        end
    end
end
-- A new stance: Key Plans follows it (the main bar's keys change with it in game).
P.EVENTS.UPDATE_SHAPESHIFT_FORM = function()
    state.keyRole = nil
    P.Refresh()
end
-- A new main bar page: Key Plans follows it too, for classes whose roles are bar pages.
P.EVENTS.ACTIONBAR_PAGE_CHANGED = P.EVENTS.UPDATE_SHAPESHIFT_FORM
P.EVENTS.PLAYER_LEVEL_UP = function(level)
    state.levelUp = tonumber(level) or 0
    P.Refresh()
end
P.EVENTS.PLAYER_REGEN_DISABLED = function()
    state.combat = true
    P.Refresh()
end
P.EVENTS.PLAYER_REGEN_ENABLED = function()
    state.combat = false
    P.Refresh()
end

if StaticPopupDialogs then
    StaticPopupDialogs.PLAYBOOK_CONFIRM = { text = "%s", button1 = YES, button2 = NO, timeout = 0,
        whileDead = true, hideOnEscape = true, preferredIndex = 3,
        OnAccept = function(_, onYes)
            onYes()
        end }
end

local events = CreateFrame("Frame")
for event in pairs(P.EVENTS) do
    events:RegisterEvent(event)
end
events:SetScript("OnEvent", function(_, event, ...)
    P.EVENTS[event](...)
end)

SLASH_PLAYBOOK1, SLASH_PLAYBOOK2 = "/playbook", "/pb"
SlashCmdList.PLAYBOOK = P.Command

return P
