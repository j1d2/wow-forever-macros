--- Tests for Playbook.lua, the window. Plain lua5.1, no runner: each Check prints ok or FAIL, and
-- the file exits 1 when any failed. The game is faked here: frames (adapted from Unmaker's
-- harness, same owner), a macro store that keeps account and character macros apart and sorts
-- each range by name like the game, the spellbook, combat, and Blizzard's popup. Data is small and
-- made up, never the generated PlaybookData.lua.

local here = (arg and arg[0] or "addons/Playbook/playbook_test.lua"):match("^(.*)/[^/]*$") or "."

local failures = 0

--- Record one check.
-- @param name what is being checked
-- @param ok true when it passed
local function Check(name, ok)
    if ok then
        io.write("ok    ", name, "\n")
    else
        failures = failures + 1
        io.write("FAIL  ", name, "\n")
    end
end

-- The fake game ------------------------------------------------------------------------------

local MAX_ACCOUNT, MAX_CHARACTER = 120, 30
local world

local FrameMethods = {}
FrameMethods.__index = FrameMethods

--- A fake frame, texture or font string.
local function NewFrame(kind, name, parent, template)
    local f = setmetatable({ kind = kind, name = name, parent = parent, template = template or "",
        scripts = {}, shown = true, enabled = true, events = {}, children = {} }, FrameMethods)
    if template == "MinimalScrollBar" then
        f.callbacks = {}
        f.RegisterCallback = function(self, event, fn, owner) self.callbacks[event] = { fn, owner } end
        f.SetHideIfUnscrollable = function(self, hide) self.hideIfUnscrollable = hide end
        f.SetPanExtentPercentage = function(self, pan) self.pan = pan end
        f.SetVisibleExtentPercentage = function(self, visible)
            self.visible = visible
            self.shown = visible > 0 and visible < 1
        end
        f.SetScrollPercentage = function(self, percentage)
            self.percentage = percentage
            local callback = self.callbacks.OnScroll
            if callback then
                callback[1](callback[2], percentage)
            end
        end
    end
    if parent then
        parent.children[#parent.children + 1] = f
    end
    if name then
        _G[name] = f
    end
    world.frames[#world.frames + 1] = f
    return f
end

function FrameMethods:SetScript(event, fn) self.scripts[event] = fn end
function FrameMethods:GetScript(event) return self.scripts[event] end
function FrameMethods:Show()
    local was = self.shown
    self.shown = true
    if not was and self.scripts.OnShow then
        self.scripts.OnShow(self)
    end
end
function FrameMethods:Hide() self.shown = false end
function FrameMethods:SetShown(shown)
    if shown then
        self:Show()
    else
        self:Hide()
    end
end
function FrameMethods:IsShown() return self.shown end
function FrameMethods:SetText(text) self.text = text end
function FrameMethods:GetText() return self.text end
function FrameMethods:SetEnabled(enabled) self.enabled = enabled and true or false end
function FrameMethods:IsEnabled() return self.enabled end
function FrameMethods:SetChecked(checked) self.checked = checked and true or false end
function FrameMethods:GetChecked() return self.checked end
function FrameMethods:SetTexture(texture) self.texture = texture end
function FrameMethods:SetDesaturated(on) self.desaturated = on end
function FrameMethods:SetVertexColor(...) self.vertexColor = { ... } end
function FrameMethods:RegisterEvent(event) self.events[event] = true end
function FrameMethods:CreateTexture() return NewFrame("Texture", nil, self) end
function FrameMethods:CreateFontString() return NewFrame("FontString", nil, self) end
function FrameMethods:StartMoving() self.moving = true end
function FrameMethods:StopMovingOrSizing() self.moving = false end
function FrameMethods:SetUserPlaced(placed) self.userPlaced = placed end
function FrameMethods:ClearAllPoints() self.point = nil end
function FrameMethods:SetPoint(...) self.point = { ... } end
function FrameMethods:GetCenter() return self.centerX, self.centerY end
function FrameMethods:SetupMenu(generator) self.menuGenerator = generator end
function FrameMethods:GenerateMenu() self.generated = (self.generated or 0) + 1 end
function FrameMethods:SetSize(width, height) self.width, self.height = width, height end
function FrameMethods:SetWidth(width) self.width = width end
function FrameMethods:SetHeight(height) self.height = height end
function FrameMethods:SetTitle(title) self.title = title end
function FrameMethods:SetFrameStrata(strata) self.strata = strata end
for _, method in ipairs({ "SetAllPoints", "SetColorTexture", "SetJustifyH", "SetWordWrap", "EnableMouse",
    "EnableMouseWheel", "SetMovable", "SetClampedToScreen", "SetPortraitToAsset", "RegisterForClicks",
    "RegisterForDrag" }) do
    FrameMethods[method] = function() end
end
function FrameMethods:SetAlpha(alpha) self.alpha = alpha end

--- The radio choices of a fake dropdown, as Blizzard's menu builds them.
local function MenuChoices(dropdown)
    local choices = {}
    local root = { CreateRadio = function(_, text, isSelected, setSelected, data)
        choices[#choices + 1] = { text = text, isSelected = isSelected, setSelected = setSelected, data = data }
    end }
    dropdown.menuGenerator(dropdown, root)
    return choices
end

--- Pick a dropdown choice by its label, as a click would.
local function Pick(dropdown, label)
    for _, choice in ipairs(MenuChoices(dropdown)) do
        if choice.text == label then
            choice.setSelected(choice.data)
            return true
        end
    end
    error("no menu choice " .. label)
end

--- The label of the dropdown's selected choice.
local function Picked(dropdown)
    for _, choice in ipairs(MenuChoices(dropdown)) do
        if choice.isSelected(choice.data) then
            return choice.text
        end
    end
end

--- A click: OnClick with the mouse button.
local function Click(button, mouseButton)
    button.scripts.OnClick(button, mouseButton or "LeftButton")
end

--- Tick or untick a row's checkbox, as the game flips it before OnClick.
local function Tick(rowFrame)
    rowFrame.check:SetChecked(not rowFrame.check:GetChecked())
    rowFrame.check.scripts.OnClick(rowFrame.check)
end

-- The macro store: each range sorted by name, as the game keeps them.
local function Sort(list)
    table.sort(list, function(a, b) return a.name < b.name end)
end
local function At(index)
    if index > MAX_ACCOUNT then
        return world.character[index - MAX_ACCOUNT]
    end
    return world.account[index]
end
local function IndexOf(macro)
    for i, m in ipairs(world.account) do
        if m == macro then
            return i
        end
    end
    for i, m in ipairs(world.character) do
        if m == macro then
            return MAX_ACCOUNT + i
        end
    end
end
local function Named(name)
    for _, m in ipairs(world.character) do
        if m.name == name then
            return m
        end
    end
end

--- The made-up data: a warrior's macros, a mage's, and group macros.
local function Data()
    local function Macro(fields)
        local macro = { class = "warrior", races = {}, level = 1, trees = { "any" }, use = "leveling",
            about = "About it.", spells = {} }
        for key, value in pairs(fields) do
            macro[key] = value
        end
        return macro
    end
    local macros = {
        Macro({ key = "warrior/charge", name = "Charge or Strike", button = "Charge/HS", level = 4,
            body = "#showtooltip\n/cast [nocombat] Charge; Heroic Strike",
            spells = { { "Charge", 4, "trainer" }, { "Heroic Strike", 1, "default" } } }),
        Macro({ key = "warrior/execute", name = "Execute", button = "Execute", level = 24, body = "/cast Execute",
            spells = { { "Execute", 24, "trainer" } } }),
        Macro({ key = "warrior/mortal", name = "Mortal Strike", button = "Mortal", trees = { "arms" }, level = 10,
            body = "/cast Mortal Strike", spells = { { "Mortal Strike", nil, "talent" } } }),
        Macro({ key = "warrior/stomp", name = "War Stomp", button = "Stomp", races = { "tauren" }, level = 4,
            body = "/cast War Stomp", spells = { { "War Stomp", nil, "racial" } } }),
        Macro({ key = "mage/bolt", class = "mage", name = "Bolt", button = "Bolt", body = "/cast Frostbolt",
            spells = { { "Frostbolt", 4, "trainer" } } }),
    }
    for i = 1, 13 do
        macros[#macros + 1] = Macro({ key = "any/mark" .. i, class = "any", category = "party", name = "Mark " .. i,
            button = "Mark " .. i, body = "/tm " .. i, icon = i == 1 and "INV_Skull" or "INV_Missing" })
    end
    macros[#macros + 1] = Macro({ key = "any/hearth", class = "any", category = "general", name = "Hearth",
        button = "Hearth", body = "/use Hearthstone", icon = "INV_Skull" })
    return {
        classes = { { "mage", "Mage", {} }, { "warrior", "Warrior", { { "arms", "Arms" }, { "fury", "Fury" } } } },
        races = { { "orc", "Orc", "Horde", "ORC" }, { "tauren", "Tauren", "Horde", "TAUREN" } },
        categories = { { "party", "Party & raid" }, { "professions", "Professions" }, { "general", "General" } },
        macros = macros,
    }
end

--- The key plan data, added only for the Key Plans tests (the menu above has no Key Plans line).
local function KeyFixture()
    local plan = { slug = "ten", label = "Ten keys", ease = { "2", "3", "4", "1", "E", "F", "Q" }, move = { "W" },
        bar = { "1", "2", "3", "4" }, keys = {
            { role = "battle", key = "2", kind = "macro", name = "warrior/charge", races = {}, level = 4 },
            { role = "defensive", key = "2", kind = "macro", name = "warrior/execute", races = {}, level = 24 },
            { role = "all", key = "3", kind = "spell", name = "Heroic Strike", races = {}, level = 1, how = "Dump rage." },
            { role = "all", key = "Q", kind = "spell", name = "War Stomp", races = { "tauren" }, level = 1, how = "Stun." },
            { role = "all", key = "E", kind = "macro", name = "warrior/gone", races = {}, level = 1 },
        } }
    return {
        keyPlans = { warrior = { roles = { { "battle", "Battle", 1, 0 }, { "defensive", "Defensive", 2, 0 } },
            plans = { plan, { slug = "big", label = "Big reach", ease = {}, move = {}, bar = {}, keys = {} } } } },
        spells = { warrior = { { "Heroic Strike", 1, "default" }, { "Charge", 4, "trainer" },
            { "Tactical Mastery", 14, "trainer" }, { "Broken", 14, "trainer" }, { "Slam", 10, "trainer" }, { "Execute", 24, "trainer" } } },
        racials = { tauren = { "War Stomp" } },
    }
end

local P, ns, realPrint = nil, nil, print

--- A fresh game and a fresh load of Playbook, as at login: a level 12 Tauren Warrior.
-- @param saved optional { db, charDB } saved variables to start with
-- @param oldFiles optional set of screen files the game's old file list doesn't have yet (a
--   /reload after an update that added them), like { ["PlaybookTrainer.lua"] = true }
local function Load(saved, oldFiles)
    world = { frames = {}, account = {}, character = {}, combat = false, printed = {}, calls = {},
        known = { Charge = 100, ["Heroic Strike"] = 78, ["War Stomp"] = 20549 }, exists = { Execute = 5308 },
        lowerRank = {},
        textures = { Charge = 132337 }, class = "WARRIOR", race = "Tauren", level = 12, trailingNewline = false,
        popup = nil, picked = nil, oldFiles = oldFiles }
    _G.PlaybookDB = saved and saved.db or nil
    _G.PlaybookCharDB = saved and saved.charDB or nil
    _G.PlaybookFrame, _G.PlaybookOpenButton = nil, nil
    _G.UIParent = NewFrame("Frame", "UIParent")
    _G.UISpecialFrames = {}
    _G.StaticPopupDialogs = {}
    _G.SlashCmdList = {}
    ns = { Data = Data() }
    assert(loadfile(here .. "/PlaybookRules.lua"))("Playbook", ns)
    P = assert(loadfile(here .. "/Playbook.lua"))("Playbook", ns)
    assert(loadfile(here .. "/PlaybookKeys.lua"))("Playbook", ns)
    for _, file in ipairs({ "PlaybookTalents.lua", "PlaybookTrainer.lua", "PlaybookPlay.lua" }) do
        if not (world.oldFiles and world.oldFiles[file]) then
            assert(loadfile(here .. "/" .. file))("Playbook", ns)
        end
    end
    world.events = world.frames[#world.frames] -- the event frame is made last at load
end

--- Fire a game event at Playbook.
local function Fire(event, ...)
    world.events.scripts.OnEvent(world.events, event, ...)
end

--- Login: saved variables loaded, then the player is in the world.
local function Login(saved)
    Load(saved)
    Fire("ADDON_LOADED", "Other")
    Fire("ADDON_LOADED", "Playbook")
    Fire("PLAYER_LOGIN")
end

Constants = { MacroConsts = { MAX_ACCOUNT_MACROS = MAX_ACCOUNT, MAX_CHARACTER_MACROS = MAX_CHARACTER } }
YES, NO = "Yes", "No"
function CreateFrame(kind, name, parent, template) return NewFrame(kind, name, parent, template) end
function GetNumMacros() return #world.account, #world.character end
function GetMacroInfo(index)
    local macro = At(index)
    if not macro then
        return nil
    end
    return macro.name, macro.icon, macro.body .. (world.trailingNewline and "\n" or "")
end
function CreateMacro(name, icon, body, perCharacter)
    world.calls[#world.calls + 1] = "create"
    if world.refuseCreate then
        return nil
    end
    local macro = { name = name, icon = icon, body = body }
    local list = perCharacter and world.character or world.account
    list[#list + 1] = macro
    Sort(list)
    return IndexOf(macro)
end
function EditMacro(index, name, icon, body)
    world.calls[#world.calls + 1] = "edit"
    local macro = At(index)
    macro.name, macro.icon, macro.body = name or macro.name, icon or macro.icon, body or macro.body
    if world.editEvent then
        -- As the game may: the list re-sorted by name, and UPDATE_MACROS fired before EditMacro returns.
        Sort(world.character)
        Fire("UPDATE_MACROS")
    end
    return index
end
function DeleteMacro(index)
    world.calls[#world.calls + 1] = "delete"
    table.remove(world.character, index - MAX_ACCOUNT)
end
function PickupMacro(index) world.picked = At(index) and At(index).name end
function InCombatLockdown() return world.combat end
function UnitClass() return "Warrior", world.class end
function UnitRace() return world.race, world.race end
function UnitFactionGroup() return "Horde" end
function UnitLevel() return world.level end
function GetFileIDFromPath(path)
    return ({ ["Interface\\Icons\\INV_Skull"] = 1001, ["Interface\\Icons\\INV_Misc_Horn_01"] = 1002 })[path]
end
-- The stance bar: world.forms lists stances; world.stance is the one the character is in.
function GetNumShapeshiftForms() return #(world.forms or {}) end
function GetShapeshiftFormInfo(i) return world.forms[i], world.stance == i end
-- Blizzard's context menu: the test opens it by calling the generator with a fake root.
C_ActionBar = { GetActionBarPage = function() return world.page end }
MenuUtil = { CreateContextMenu = function(owner, generator) world.contextMenu = { owner = owner, generator = generator } end }
C_Spell = {
    IsSpellPassive = function(name)
        if name == "Broken" then
            error("no such spell")
        end
        return name == "Tactical Mastery"
    end,
    PickupSpell = function(name) world.picked = name end,
    GetSpellInfo = function(name)
        local id = world.known[name] or world.exists[name] or world.lowerRank[name]
        return id and { spellID = id } or nil
    end,
    GetSpellTexture = function(name) return world.textures[name] end,
}
--- Whether an id is one of the character's learned spells.
local function LearnedID(id)
    for _, known in pairs(world.known) do
        if known == id then
            return true
        end
    end
    return false
end
-- As in game: a spell the spellbook lists before it's learned (world.exists) is "in the
-- spellbook" but not known, and has a slot only when future spells are asked for. A name whose
-- lookup gives a rank not learned yet (world.lowerRank) still has a learned slot by name.
C_SpellBook = {
    IsSpellKnownOrInSpellBook = function(id)
        for _, listed in pairs(world.exists) do
            if listed == id then
                return true
            end
        end
        return LearnedID(id)
    end,
    IsSpellKnown = function(id)
        return LearnedID(id)
    end,
    FindSpellBookSlotForSpell = function(spell, _, _, includeFuture)
        if world.known[spell] or world.lowerRank[spell] or (includeFuture and world.exists[spell]) then
            return 1, 0
        end
        return nil
    end,
}
GameTooltip = { lines = {} }
function GameTooltip:SetOwner() self.lines = {} end
function GameTooltip:AddLine(text) self.lines[#self.lines + 1] = text end
function GameTooltip:Show() self.shown = true end
function GameTooltip:Hide() self.shown = false end
function StaticPopup_Show(name, text, _, data) world.popup = { name = name, text = text, data = data } end
print = function(line) world.printed[#world.printed + 1] = line end

--- Whether a printed line contains some text.
local function Said(text)
    for _, line in ipairs(world.printed) do
        if line:find(text, 1, true) then
            return true
        end
    end
    return false
end

--- The row frame showing a macro's name, or nil.
local function RowNamed(name)
    for _, frame in ipairs(P.ui.rows) do
        if frame:IsShown() and frame.row and frame.row.macro and frame.row.macro.name == name then
            return frame
        end
    end
end

--- Accept the open popup, as the player's Yes.
local function Accept()
    local popup = world.popup
    world.popup = nil
    StaticPopupDialogs[popup.name].OnAccept(nil, popup.data)
end

-- Loading ----------------------------------------------------------------------------------------

Login({ db = { spike = { big = true } }, charDB = { made = { ["warrior/gone"] = { name = "Old", body = "/wave" } } } })
local loadOk = SLASH_PLAYBOOK1 == "/playbook" and SLASH_PLAYBOOK2 == "/pb" and SlashCmdList.PLAYBOOK == P.Command
    and #world.calls == 0 and PlaybookDB.spike == nil and PlaybookCharDB.made["warrior/gone"] == nil
    and PlaybookCharDB.tree == "any" and PlaybookCharDB.show == "all" and StaticPopupDialogs.PLAYBOOK_CONFIRM ~= nil
    and P.ui.frame == nil and PlaybookOpenButton:IsShown()

-- Opening ----------------------------------------------------------------------------------------

P.EVENTS.UPDATE_MACROS() -- before the window exists: nothing to draw
SlashCmdList.PLAYBOOK("")
local frame = PlaybookFrame
local openOk = frame:IsShown() and frame.title == "Playbook" and UISpecialFrames[1] == "PlaybookFrame"
    and P.ui.who:GetText() == "Tauren Warrior, level 12" and P.ui.count:GetText() == "Character macros 0 of 30"
local rows = P.state.rows
local listOk = rows[1].macro.key == "warrior/charge"
    and rows[1].status.key == "ready" and rows[2].macro.key == "warrior/stomp" and rows[2].status.key == "ready"
    and rows[3].macro.key == "warrior/mortal" and rows[3].status.text == "Talent"
    and rows[4].macro.key == "warrior/execute" and rows[4].status.text == "Level 24" and #rows == 4
local menu = P.ui.menu
local menuOk = menu[1].label:GetText() == "Warrior" and menu[1].count:GetText() == "4" and menu[1].selected:IsShown()
    and menu[2].label:GetText() == "Party & raid" and menu[2].count:GetText() == "13" and not menu[2].selected:IsShown()
    and menu[3].label:GetText() == "General" and menu[4].label:GetText() == "Turned on"
    and menu[4].count:GetText() == "0" and not menu[5]:IsShown()
    and P.ui.tree:IsShown() and P.ui.show:IsShown() and not P.ui.onNote:IsShown()
-- Execute is listed in the spellbook (greyed) but not learned: not known, unless it's a pet's.
world.lowerRank.Rend = 772
local knownOk = P.Known("Charge") and not P.Known("Execute") and not P.Known("Nothing")
    and P.Known("Rend") and P.Known("Execute", "pet: Voidwalker")
world.lowerRank.Rend = nil
local charge, execute = RowNamed("Charge or Strike"), RowNamed("Execute")
local drawOk = charge.icon.texture == 132337 and not charge.icon.desaturated and charge.check:IsEnabled()
    and not charge.check:GetChecked() and charge.status:GetText() == "|cffffffffReady|r"
    and execute.icon.texture == P.ICON and execute.icon.desaturated and not execute.check:IsEnabled()
    and P.ui.body:GetText() == "Click a row to see its macro. Drag a row to an action bar button." and not P.ui.toggle:IsShown()
    and not P.ui.updateAll:IsShown() and not P.ui.combat:IsShown()

-- Hover and select
charge.scripts.OnEnter(charge)
local tipOk = GameTooltip.shown and GameTooltip.lines[1] == "Charge or Strike"
    and GameTooltip.lines[3] == "#showtooltip\n/cast [nocombat] Charge; Heroic Strike"
charge.scripts.OnLeave(charge)
P.ui.rows[8].scripts.OnEnter(P.ui.rows[8]) -- an empty row: no tooltip
Click(P.ui.rows[8]) -- an empty row: nothing to select
local headingOk = not GameTooltip.shown and P.state.selected == nil
Click(execute)
local detailsOk = P.state.selected == "warrior/execute" and P.ui.body:GetText() == "/cast Execute"
    and P.ui.meta:GetText() == "Level 24+, for leveling. In game as \"Execute\". A spell it uses comes at level 24."
    and P.ui.toggle:GetText() == "Turn on" and not P.ui.toggle:IsEnabled() and not P.ui.update:IsShown()
    and execute.selected:IsShown()

-- Turning on ----------------------------------------------------------------------------------

Tick(charge)
local made = Named("Charge/HS")
local onOk = made ~= nil and made.icon == P.ICON and made.body == "#showtooltip\n/cast [nocombat] Charge; Heroic Strike"
    and PlaybookCharDB.made["warrior/charge"].name == "Charge/HS" and P.state.selected == "warrior/charge"
    and RowNamed("Charge or Strike").check:GetChecked() and P.state.rows[1].status.key == "on"
    and P.ui.count:GetText() == "Character macros 1 of 30" and P.ui.toggle:GetText() == "Turn off"
    and not P.ui.meta:GetText():find("tested", 1, true)

-- After a /reload the game adds a newline at the end: still On.
world.trailingNewline = true
P.Refresh()
local reloadOk = P.state.rows[1].status.key == "on"
world.trailingNewline = false

-- Put on bar: on already, so it only picks it up; not on yet, so it makes it first.
Click(P.ui.pickup)
local pickupOn = world.picked == "Charge/HS" and #world.calls == 1
Click(RowNamed("War Stomp"))
Click(P.ui.pickup)
local pickupNew = world.picked == "Stomp" and Named("Stomp") ~= nil and #world.calls == 2
Click(P.ui.toggle) -- Turn off from the details box
local toggleOff = Named("Stomp") == nil and PlaybookCharDB.made["warrior/stomp"] == nil
Click(P.ui.toggle) -- and on again
local toggleOn = Named("Stomp") ~= nil
-- Drag a row to a bar: the same as Put on bar; a greyed row says why instead.
world.picked = nil
local stompRow = RowNamed("War Stomp")
stompRow.scripts.OnDragStart(stompRow)
local dragRow = world.picked == "Stomp" and P.state.selected == "warrior/stomp"
world.picked = nil
local executeRow = RowNamed("Execute")
executeRow.scripts.OnDragStart(executeRow)
local dragGrey = world.picked == nil and Said("A spell it uses comes at level 24.")

-- A newer version: Update in place, then Update all.
ns.Data.macros[1].body = "#showtooltip\n/startattack\n/cast [nocombat] Charge; Heroic Strike"
ns.Data.macros[4].body = "/cast War Stomp\n/startattack"
P.Refresh()
local updateShown = P.state.rows[1].status.key == "update" and P.ui.updateAll:IsShown()
    and P.ui.updateAll:GetText() == "Update all (2)"
Click(RowNamed("Charge or Strike"))
local updateButton = P.ui.update:IsShown() and P.ui.update:IsEnabled()
Click(P.ui.update)
local updated = Named("Charge/HS").body == ns.Data.macros[1].body and P.state.rows[1].status.key == "on"
    and IndexOf(Named("Charge/HS")) == MAX_ACCOUNT + 1
Click(P.ui.updateAll)
local updatedAll = Named("Stomp").body == "/cast War Stomp\n/startattack" and not P.ui.updateAll:IsShown()

-- Edited in the macro window: shown, then Update and Turn off ask first.
Named("Charge/HS").body = "/cast Charge\n/cheer"
P.Refresh()
local editedRow = P.state.rows[1].status.key == "edited" and P.ui.update:IsShown()
local calls = #world.calls
Click(P.ui.update)
local askedUpdate = world.popup and world.popup.text:find("Replace your change", 1, true) and #world.calls == calls
Accept()
local overwritten = Named("Charge/HS").body == ns.Data.macros[1].body and P.state.rows[1].status.key == "on"
Named("Charge/HS").body = "/cast Charge\n/cheer"
P.Refresh()
Tick(RowNamed("Charge or Strike"))
local askedDelete = world.popup and world.popup.text:find("Delete it anyway?", 1, true) and Named("Charge/HS") ~= nil
    and RowNamed("Charge or Strike").check:GetChecked()
Accept()
local deleted = Named("Charge/HS") == nil and PlaybookCharDB.made["warrior/charge"] == nil

-- Two macros with Playbook's name, neither its text: left alone.
Tick(RowNamed("Charge or Strike"))
Named("Charge/HS").body = "/cast Charge\n/cheer"
world.character[#world.character + 1] = { name = "Charge/HS", body = "/wave" }
Sort(world.character)
P.Refresh()
calls = #world.calls
Tick(RowNamed("Charge or Strike"))
Click(P.ui.update)
Click(P.ui.pickup)
local unsureOk = P.state.rows[1].status.text == "Name taken" and #world.calls == calls and Said("can't tell which")
    and #world.character == 3
for i = #world.character, 1, -1 do
    if world.character[i].name == "Charge/HS" then
        table.remove(world.character, i)
    end
end

-- Deleted in the macro window: the next redraw forgets it, unless the game reports no macros at
-- all (its list may not be loaded yet).
PlaybookCharDB.made["warrior/charge"] = { name = "Charge/HS", body = "x" }
P.Refresh()
local forgotten = PlaybookCharDB.made["warrior/charge"] == nil
local keepAccount, keepCharacter = world.account, world.character
world.account, world.character = {}, {}
PlaybookCharDB.made["warrior/charge"] = { name = "Charge/HS", body = "x" }
P.Refresh()
local keptWhenEmpty = PlaybookCharDB.made["warrior/charge"] ~= nil
world.account, world.character = keepAccount, keepCharacter

-- Gone: the player deleted it in the macro window, so Playbook forgets it.
PlaybookCharDB.made["warrior/charge"] = { name = "Charge/HS", body = "x" }
P.TurnOff(ns.Data.macros[1])
local goneOk = PlaybookCharDB.made["warrior/charge"] == nil
P.Update(ns.Data.macros[1])
local goneUpdate = Said("isn't on this character any more")

-- Refusals: a name in use, full macros, the game refusing, combat.
world.account[1] = { name = "Charge/HS", body = "/say mine" }
P.Refresh()
Tick(RowNamed("Charge or Strike"))
local nameInUse = Said("already there") and Named("Charge/HS") == nil
world.account = {}
for i = 1, MAX_CHARACTER - #world.character do
    world.character[#world.character + 1] = { name = string.format("Z%02d", i), body = "/cheer" }
end
Tick(RowNamed("Charge or Strike"))
local full = Said("character macros are full (30)") and PlaybookCharDB.made["warrior/charge"] == nil
for i = #world.character, 1, -1 do
    if world.character[i].name:match("^Z%d%d$") then
        table.remove(world.character, i)
    end
end
world.refuseCreate = true
Tick(RowNamed("Charge or Strike"))
local refused = Said("didn't make the macro") and PlaybookCharDB.made["warrior/charge"] == nil
world.refuseCreate = false

Fire("PLAYER_REGEN_DISABLED") -- the game's lockdown starts only after this event
local bannerFirst = P.ui.combat:IsShown() and not RowNamed("Charge or Strike").check:IsEnabled()
world.combat = true
calls = #world.calls
local combatDrawn = bannerFirst and P.ui.combat:IsShown() and not RowNamed("Charge or Strike").check:IsEnabled()
    and not P.ui.toggle:IsEnabled() and not P.ui.pickup:IsEnabled()
P.TurnOn(ns.Data.macros[1])
P.TurnOff(ns.Data.macros[4])
P.Update(ns.Data.macros[4])
P.PutOnBar(ns.Data.macros[4])
local combatOk = combatDrawn and #world.calls == calls and Said(P.COMBAT_TEXT)
world.combat = false
Fire("PLAYER_REGEN_ENABLED")
local afterCombat = not P.ui.combat:IsShown()

-- Filters ---------------------------------------------------------------------------------------

local treeChoices = {}
for _, choice in ipairs(MenuChoices(P.ui.tree)) do
    treeChoices[#treeChoices + 1] = choice.text
end
Pick(P.ui.tree, "Fury")
local furyOk = table.concat(treeChoices, ",") == "Any tree,Arms,Fury" and Picked(P.ui.tree) == "Fury"
    and PlaybookCharDB.tree == "fury" and RowNamed("Mortal Strike") == nil
Pick(P.ui.tree, "Any tree")
Pick(P.ui.show, "Ready now")
local readyFilter = Picked(P.ui.show) == "Ready now" and #P.state.rows == 2
Pick(P.ui.show, "Everything")
local showChoices = #MenuChoices(P.ui.show) == 2

-- The menu: Turned on lists everything on the character, tagged, with no dropdowns.
Click(RowNamed("War Stomp"))
Click(menu[4])
local onView = PlaybookCharDB.view == "on" and #P.state.rows == 1 and P.state.rows[1].macro.key == "warrior/stomp"
    and P.ui.rows[1].name:GetText() == "War Stomp"
    and P.ui.rows[1].about:GetText() == "|cff8ab4ffWarrior|r  About it." and P.ui.onNote:IsShown()
    and not P.ui.show:IsShown() and not P.ui.tree:IsShown() and P.state.selected == nil and menu[4].selected:IsShown()
    and menu[4].count:GetText() == "1"

-- Party & raid: 13 rows, 11 shown, a scroll bar; icons from the icon: field, the question mark when
-- the game doesn't have it, and no Tree dropdown.
Click(menu[2])
local bar = P.ui.scrollBar
local partyView = #P.state.rows == 13 and bar:IsShown() and not P.ui.tree:IsShown() and P.ui.show:IsShown()
    and RowNamed("Mark 1").icon.texture == 1001 and RowNamed("Mark 2").icon.texture == P.ICON
Click(RowNamed("Mark 2"))
local missingIcon = P.ui.meta:GetText():find("Its icon isn't in this game", 1, true) ~= nil
Click(RowNamed("Mark 1"))
local foundIcon = not P.ui.meta:GetText():find("Its icon isn't", 1, true)
Tick(RowNamed("Mark 1"))
local iconMade = Named("Mark 1").icon == 1001 and PlaybookCharDB.made["any/mark1"].icon == 1001
-- The data's icon name is fixed later: the macro on the character shows Update, and Update
-- changes its icon in place.
for _, macro in ipairs(ns.Data.macros) do
    if macro.key == "any/mark1" then
        macro.icon = "INV_Missing"
    end
end
P.Refresh()
local iconUpdate = RowNamed("Mark 1").row.status.key == "update"
Click(RowNamed("Mark 1"))
Click(P.ui.update)
local iconUpdated = Named("Mark 1").icon == P.ICON and Named("Mark 1").name == "Mark 1"
    and PlaybookCharDB.made["any/mark1"].icon == P.ICON and RowNamed("Mark 1").row.status.key == "on"
local scrollShown = bar:IsShown()
local list = P.ui.rows[1].parent
list.scripts.OnMouseWheel(list, -1)
local wheeled = P.state.offset == 1 and P.ui.rows[1].row == P.state.rows[2]
bar:SetScrollPercentage(1)
local barred = P.state.offset == 2
list.scripts.OnMouseWheel(list, 10)
local top = P.state.offset == 0
PlaybookCharDB.view = "professions" -- a saved line with no macros now: back to the class
P.Refresh()
local fellBack = PlaybookCharDB.view == "class" and #P.state.rows == 4
Click(menu[2])
Click(menu[1])

-- Levelling up and learning: the list follows the game's events.
world.known.Execute = 5308
Fire("PLAYER_LEVEL_UP", 24) -- UnitLevel still says 12
Fire("SPELLS_CHANGED")
local levelled = P.ui.who:GetText() == "Tauren Warrior, level 24" and RowNamed("Execute").row.status.key == "ready"

-- Moving the window, closing it.
frame.centerX, frame.centerY = 400.4, 300.6
frame.scripts.OnDragStart(frame)
frame.scripts.OnDragStop(frame)
local moved = PlaybookCharDB.position.x == 400 and PlaybookCharDB.position.y == 301 and frame.userPlaced == false
SlashCmdList.PLAYBOOK("")
local closed = not frame:IsShown()
Fire("UPDATE_MACROS") -- closed: nothing drawn, no error

-- The Playbook button ----------------------------------------------------------------------------

local button = PlaybookOpenButton
local shownAlways = button:IsShown() and button.point[1] == "BOTTOMRIGHT" and button.point[4] == -20
    and button.point[5] == 346 and P.ui.buttonCheck:GetChecked()
button.scripts.OnEnter(button)
local buttonTip = GameTooltip.lines[1] == "Playbook" and GameTooltip.lines[2]:find("Drag this button anywhere", 1, true)
button.scripts.OnLeave(button)
Click(button)
local opens = frame:IsShown()
button.centerX, button.centerY = 50.2, 60.7
button.scripts.OnDragStart(button)
button.scripts.OnDragStop(button)
local dragged = PlaybookDB.buttonSpot.x == 50 and PlaybookDB.buttonSpot.y == 61 and button.point[1] == "CENTER"
    and button.userPlaced == false
Click(button, "RightButton")
local reset = PlaybookDB.buttonSpot == nil and button.point[1] == "BOTTOMRIGHT"
P.ui.buttonCheck:SetChecked(false)
P.ui.buttonCheck.scripts.OnClick(P.ui.buttonCheck)
local checkOff = not button:IsShown() and PlaybookDB.showButton == false
SlashCmdList.PLAYBOOK("button")
local slashOn = button:IsShown() and P.ui.buttonCheck:GetChecked() and Said("Drag it anywhere")
SlashCmdList.PLAYBOOK(" BUTTON")
local slashOff = not button:IsShown() and not P.ui.buttonCheck:GetChecked() and Said("button is hidden")
SlashCmdList.PLAYBOOK("button")

-- Next login: the window opens where it was left; a class with no macros says so.
local saved = { db = PlaybookDB, charDB = PlaybookCharDB }
Login(saved)
SlashCmdList.PLAYBOOK("")
local placed = PlaybookFrame.point[1] == "CENTER" and PlaybookFrame.point[4] == 400
local treeLabel = Picked(P.ui.tree) == "Any tree" and P.ui.tree.generated > 0 and #MenuChoices(P.ui.tree) == 3
Load()
world.class = "DRUID"
Fire("ADDON_LOADED", "Playbook")
P.Toggle()
local noClass = P.ui.who:GetText() == "Playbook has no macros for this class yet." and #P.state.rows == 0
Load()
world.race = "Goblin"
Fire("ADDON_LOADED", "Playbook")
P.Toggle()
local unknownRace = P.ui.who:GetText() == "Goblin Warrior, level 12" and RowNamed("War Stomp").row.status.text == "Tauren only"

-- Key Plans: the keyboard for the class's plan, following the stance; change, swap, reset.
Login()
for key, value in pairs(KeyFixture()) do
    ns.Data[key] = value
end
world.forms, world.stance = { "Battle", "Defensive" }, 2
world.known["Tactical Mastery"], world.known.Broken = 12678, 99999
world.textures["Heroic Strike"] = 132282
P.Toggle()
local keysMenu = P.ui.menu[2].label:GetText() == "Key Plans" and P.ui.menu[2].count:GetText() == ""
Click(P.ui.menu[2])
local function KeyButton(cap)
    for _, button in ipairs(P.ui.keyButtons) do
        if button.cap == cap then
            return button
        end
    end
end
local keysShown = P.ui.keys:IsShown() and not P.ui.list:IsShown() and not P.ui.show:IsShown()
    and not P.ui.toggle:IsShown() and Picked(P.ui.roleDrop) == "Defensive" and Picked(P.ui.planDrop) == "Ten keys"
    and P.ui.roleLabel:GetText() == "Stance" and P.ui.keyLegend:GetText():find("Keys 1, 2, 3, 4", 1, true)
    and P.ui.body:GetText():find("Click a key", 1, true) and not P.ui.keyChange:IsShown()
local later = KeyButton("2").icon.desaturated and KeyButton("2").note:GetText() == "Level 24"
    and KeyButton("W").note:GetText() == "move" and not KeyButton("T").icon:IsShown()
    and KeyButton("E").note:GetText() == "Missing" and not KeyButton("2").icon:IsShown()
    and KeyButton("2").name:GetText():find("Execute", 1, true) and KeyButton("3").icon:IsShown()
Click(KeyButton("3"))
local spellDetails = P.ui.body:GetText() == "3: Heroic Strike\nDump rage." and P.ui.keyPickup:IsEnabled()
    and not P.ui.keyToggle:IsShown() and P.ui.meta:GetText() == "From your spellbook."
Click(P.ui.keyPickup)
local spellPicked = world.picked == "Heroic Strike"
-- Drag a key to a bar: the same as Put on bar; a key not ready yet says why instead.
world.picked = nil
KeyButton("3").scripts.OnDragStart(KeyButton("3"))
local keyDrag = world.picked == "Heroic Strike" and P.state.keySelected == "3"
KeyButton("2").scripts.OnDragStart(KeyButton("2"))
local keyDragLater = world.picked == "Heroic Strike" and P.state.keySelected == "2" and Said("Not yet: Level 24.")
Click(KeyButton("2"))
local laterDetails = P.ui.meta:GetText():find("Not yet: Level 24.", 1, true) ~= nil and not P.ui.keyPickup:IsEnabled()
Pick(P.ui.roleDrop, "Battle")
Click(KeyButton("2"))
local macroDetails = P.ui.body:GetText():find("2: Charge or Strike", 1, true) and P.ui.keyToggle:GetText() == "Turn on"
    and P.ui.meta:GetText():find("Turn it on to use it.", 1, true)
Click(P.ui.keyToggle)
local keyOn = Named("Charge/HS") ~= nil and P.ui.keyToggle:GetText() == "Turn off"
    and P.ui.meta:GetText():find("It's on this character.", 1, true)
Click(P.ui.keyPickup)
local macroPicked = world.picked == "Charge/HS"
Click(P.ui.keyToggle)
local keyOff = Named("Charge/HS") == nil
Click(KeyButton("T"))
local freeDetails = P.ui.body:GetText() == "T: free" and not P.ui.keyPickup:IsShown()
KeyButton("T").scripts.OnEnter(KeyButton("T"))
local freeTip = GameTooltip.lines[2]:find("Free", 1, true) ~= nil
KeyButton("3").scripts.OnEnter(KeyButton("3"))
local spellTip = GameTooltip.lines[2] == "Heroic Strike" and GameTooltip.lines[3] == "Dump rage."
KeyButton("3").scripts.OnLeave(KeyButton("3"))

--- Open a key's change menu and read its buttons.
local function ChangeMenu(cap)
    world.contextMenu = nil
    KeyButton(cap).scripts.OnClick(KeyButton(cap), "RightButton")
    local items = {}
    local root = {
        SetScrollMode = function() end,
        CreateTitle = function(_, text) items.title = text end,
        CreateDivider = function() end,
        CreateButton = function(_, text, onClick) items[#items + 1] = { text = text, onClick = onClick } end,
    }
    world.contextMenu.generator(world.contextMenu.owner, root)
    return items
end
local function Choose(items, text)
    for _, item in ipairs(items) do
        if item.text:find(text, 1, true) then
            item.onClick()
            return item
        end
    end
    error("no menu item " .. text)
end
--- The defensive role's key map now.
local function R_KeyMapDefensive()
    local view = ns.Keys.View()
    return ns.Rules.KeyMap(view.plan, "defensive", "tauren", view.edits)
end
local items = ChangeMenu("Q")
local menuText = items.title == "Key Q: pick one"
local found = {}
for _, item in ipairs(items) do
    found[#found + 1] = item.text
end
local listing = table.concat(found, "\n")
local choicesOk = listing:find("Heroic Strike  |cffaaaaaaon 3|r", 1, true) and listing:find("War Stomp  |cffaaaaaahere|r", 1, true)
    and listing:find("Execute |cff888888(level 24)|r", 1, true) and not listing:find("Tactical Mastery", 1, true)
    and listing:find("Broken", 1, true) and listing:find("Slam |cff888888(not learned)|r", 1, true)
Choose(items, "Heroic Strike")
local view = ns.Keys.View()
local swappedKeys = view.map.Q.name == "Heroic Strike" and view.map["3"].name == "War Stomp"
    and PlaybookCharDB.keys.edits.ten.all.Q.name == "Heroic Strike" and P.ui.keyReset:IsEnabled()
    and P.state.keySelected == "Q" and R_KeyMapDefensive()["3"].name == "War Stomp"
Choose(ChangeMenu("E"), "Charge or Strike")
local lostSaid = Said("has no key now in Defensive")
Choose(ChangeMenu("3"), "Leave this key free")
local freedKey = ns.Keys.View().map["3"] == nil
P.ui.keyChange.scripts.OnClick(P.ui.keyChange)
local changeButton = world.contextMenu ~= nil
Click(P.ui.keyReset)
Accept()
local resetOk = next(ns.Keys.View().edits) == nil and ns.Keys.View().map.Q.name == "War Stomp" and not P.ui.keyReset:IsEnabled()
Pick(P.ui.planDrop, "Big reach")
local bigPlan = PlaybookCharDB.keys.plan == "big" and ns.Keys.View().map["3"] == nil
Pick(P.ui.planDrop, "Ten keys")
world.stance = 2
Fire("UPDATE_SHAPESHIFT_FORM")
local followed = Picked(P.ui.roleDrop) == "Defensive"
Click(KeyButton("3"))
Fire("PLAYER_REGEN_DISABLED")
world.picked = nil
Click(P.ui.keyPickup)
local combatPickup = world.picked == nil and not P.ui.keyPickup:IsEnabled()
KeyButton("3").scripts.OnDragStart(KeyButton("3"))
combatPickup = combatPickup and world.picked == nil
Fire("PLAYER_REGEN_ENABLED")
-- A talent build with keys of its own: Key Plans follows the build picked on the Talents screen,
-- and keeps that build's edits apart from the usual plan's.
local tenKeys = ns.Data.keyPlans.warrior.plans[1].keys
tenKeys[#tenKeys + 1] = { role = "all", key = "3", kind = "spell", name = "Slam", races = {}, level = 10,
    how = "Hit.", builds = { "arms" } }
ns.Data.talents = { warrior = { { slug = "prot", label = "Protection, a shield", steps = {} },
    { slug = "arms", label = "Arms, for leveling with a two-hander", steps = {} } } }
PlaybookCharDB.talentBuild = "arms"
-- Changes made before the build had keys of its own (saved under the plan) carry over to it.
PlaybookCharDB.keys.edits.ten = { all = { Q = false } }
P.Refresh()
local buildView = ns.Keys.View()
local buildKeys = buildView.map["3"].name == "Slam" and buildView.slot == "ten@arms" and buildView.build.slug == "arms"
    and Picked(P.ui.planDrop) == "Ten keys: Arms" and buildView.map.Q == nil and P.ui.keyReset:IsEnabled()
Choose(ChangeMenu("3"), "Leave this key free")
local armsEdits = PlaybookCharDB.keys.edits["ten@arms"]
local tenEdits = PlaybookCharDB.keys.edits.ten
local buildEdits = armsEdits ~= nil and armsEdits.all ~= nil and armsEdits.all.Q == false
    and ns.Keys.View().map["3"] == nil and ns.Keys.View().map.Q == nil
    and next(tenEdits) == "all" and next(tenEdits, "all") == nil and next(tenEdits.all) == "Q" and next(tenEdits.all, "Q") == nil
Click(P.ui.keyReset)
local buildReset = world.popup ~= nil and world.popup.text:find("Ten keys: Arms", 1, true) ~= nil
Accept()
-- Reset on a build keeps an empty set of changes, so the plan's changes don't come back.
buildReset = buildReset and PlaybookCharDB.keys.edits["ten@arms"] ~= nil and next(PlaybookCharDB.keys.edits["ten@arms"]) == nil
    and ns.Keys.View().map["3"].name == "Slam" and ns.Keys.View().map.Q.name == "War Stomp"
    and not P.ui.keyReset:IsEnabled()
PlaybookCharDB.talentBuild = "prot"
P.Refresh()
local usualKeys = ns.Keys.View().map["3"].name == "Heroic Strike" and ns.Keys.View().slot == "ten"
    and Picked(P.ui.planDrop) == "Ten keys" and ns.Keys.View().map.Q == nil
Click(P.ui.keyReset)
Accept()
usualKeys = usualKeys and PlaybookCharDB.keys.edits.ten == nil and ns.Keys.View().map.Q.name == "War Stomp"
Check("key plans: a talent build's own keys, edits and reset", buildKeys and buildEdits and buildReset and usualKeys)
tenKeys[#tenKeys] = nil
ns.Data.talents, PlaybookCharDB.talentBuild = nil, nil
PlaybookCharDB.keys.edits["ten@arms"] = nil
P.Refresh()

-- Roles switched by the main bar's page (a priest's solo and healing pages).
ns.Data.keyPlans.warrior.roles = { { "battle", "Battle", 0, 1 }, { "defensive", "Defensive", 0, 2 } }
world.forms, world.stance, world.page = {}, nil, 2
Fire("ACTIONBAR_PAGE_CHANGED")
local pageFollowed = Picked(P.ui.roleDrop) == "Defensive" and P.ui.roleLabel:GetText() == "Bar page"
    and P.ui.keyLegend:GetText():find("turn its page", 1, true) ~= nil
world.page = nil
Fire("ACTIONBAR_PAGE_CHANGED")
local pageDefault = Picked(P.ui.roleDrop) == "Battle"
-- A key outside the plan's easy keys: a race's racial on F1 is drawn, and a click shows what it does.
local planKeys = ns.Data.keyPlans.warrior.plans[1].keys
local emptyF1 = not KeyButton("F1").icon:IsShown() and KeyButton("F1").name:GetText() == ""
planKeys[#planKeys + 1] = { role = "all", key = "F1", kind = "spell", name = "Blood Fury", races = { "tauren" }, level = 1,
    how = "Hit harder for a while." }
P.Refresh()
Click(KeyButton("F1"))
local function Shows(text)
    for _, widget in pairs(P.ui) do
        local shown = type(widget) == "table" and type(widget.GetText) == "function" and widget:GetText()
        if type(shown) == "string" and shown:find(text, 1, true) then
            return true
        end
    end
    return false
end
Check("key plans: a racial on F1 is drawn and explained", emptyF1
    and (KeyButton("F1").icon:IsShown() or (KeyButton("F1").name:GetText() or ""):find("Blood Fury", 1, true) ~= nil)
    and Shows("Hit harder for a while."))
planKeys[#planKeys] = nil
Click(KeyButton("F1"))
P.Refresh()
Click(P.ui.menu[1])
local backToList = not P.ui.keys:IsShown() and P.ui.list:IsShown() and not P.ui.keyChange:IsShown()

-- A macro with a later version: on at 12, it says what's next; at 14 it waits for the spell;
-- once trained it's an Update that rewrites the macro in place (same index, so the same key).
Login()
ns.Data.macros[1].steps = { { level = 14, body = "#showtooltip\n/cast Revenge",
    spells = { { "Revenge", 14, "trainer" } } } }
P.Toggle()
Click(RowNamed("Charge or Strike"))
Click(P.ui.toggle)
local stepIndex = IndexOf(Named("Charge/HS"))
local stepNext = P.ui.meta:GetText():find("Gets better at level 14.", 1, true) ~= nil
    and RowNamed("Charge or Strike").row.status.key == "on"
Fire("PLAYER_LEVEL_UP", 14)
local stepWaits = P.ui.meta:GetText():find("Learn Revenge for its next version.", 1, true) ~= nil
    and RowNamed("Charge or Strike").row.status.key == "on"
world.known.Revenge = 6572
Fire("SPELLS_CHANGED")
local stepUpdate = RowNamed("Charge or Strike").row.status.key == "update"
Click(P.ui.update)
local stepDone = Named("Charge/HS").body == "#showtooltip\n/cast Revenge" and IndexOf(Named("Charge/HS")) == stepIndex
    and RowNamed("Charge or Strike").row.status.key == "on" and not P.ui.meta:GetText():find("next version", 1, true)

-- Macros made by 0.1.0 had no saved icon: the question mark. A missing or failing icon call
-- falls back to the question mark instead of breaking the list.
Load({ db = {}, charDB = { made = { ["warrior/charge"] = { name = "Charge/HS", body = "x" } } } })
Fire("ADDON_LOADED", "Playbook")
local migrated = PlaybookCharDB.made["warrior/charge"].icon == P.ICON
local savedLookup = GetFileIDFromPath
GetFileIDFromPath = function() error("no such call here") end
local erroring = P.IconFile("INV_Skull") == nil
Load()
GetFileIDFromPath = nil
local missing = P.IconFile("INV_Skull") == nil
GetFileIDFromPath = savedLookup

print = realPrint
Check("0.1.0 macros count as made with the question mark", migrated)
Check("icon lookup: an error or no such call means the question mark", erroring and missing)
Check("load: /playbook and /pb, no macro calls, spike results and retired macros dropped", loadOk)
Check("open: the window, title, Escape, who and the macro count", openOk)
Check("list: class macros by level, then the group ones, with statuses", listOk)
Check("draw: icons, greys, checkboxes, empty details", drawOk)
Check("menu: class, categories, Turned on, counts, the chosen line", menuOk)
Check("hover: the macro's name, why and text", tipOk)
Check("empty rows: no tooltip, no selection", headingOk)
Check("details: text, level, name, why, a greyed Turn on, and no testing notes", detailsOk)
Check("tick: makes a character macro with the question mark icon and remembers it", onOk)
Check("reload: the game's end newline still counts as On", reloadOk)
Check("put on bar: picks up an On macro", pickupOn)
Check("put on bar: makes a Ready macro first", pickupNew)
Check("details Turn off and Turn on", toggleOff and toggleOn)
Check("update: shown with a count", updateShown and updateButton)
Check("update: rewrites in place", updated)
Check("update all", updatedAll)
Check("edited: shown with Update", editedRow)
Check("edited: Update asks first, then overwrites", askedUpdate and overwritten)
Check("edited: untick asks first, then deletes", askedDelete and deleted)
Check("two same-named macros: nothing touched", unsureOk)
Check("gone: Playbook forgets it", goneOk and goneUpdate)
Check("deleted in the macro window: forgotten on redraw, not while no macros are loaded", forgotten and keptWhenEmpty)
Check("refused: a name in use", nameInUse)
Check("refused: full character macros", full)
Check("refused: the game didn't make it", refused)
Check("combat: drawn locked, every change refused", combatOk and afterCombat)
Check("tree dropdown filters", furyOk)
Check("show dropdown: Everything or Ready now", readyFilter and showChoices)
Check("Turned on: everything on, tagged, no dropdowns, selection reset", onView)
Check("a category: its rows, icons from icon:, no Tree", partyView and missingIcon and foundIcon and iconMade)
Check("a saved line with no macros falls back to the class", fellBack)
Check("a fixed icon name: Update, then the new icon in place", iconUpdate and iconUpdated)
Check("scroll: wheel and bar", scrollShown and wheeled and barred and top)
Check("events: level up and new spells redraw", levelled)
Check("window: drag keeps its spot, /pb closes it", moved and closed)
Check("button: always on screen by Unmaker's spot, with a tip, opens the window", shownAlways and buttonTip and opens)
Check("button: drag keeps its spot, right-click resets it", dragged and reset)
Check("button: the window's checkbox and /playbook button turn it off and on", checkOff and slashOn and slashOff)
Check("next login: the window's spot, and the Tree choices ready when it's built", placed and treeLabel)
Check("a class with no macros", noClass)
Check("an unknown race token: racials say whose", unknownRace)
Check("key plans: a menu line, the screen instead of the list, the stance's role", keysMenu and keysShown)
Check("key plans: keys show level, moving, free and missing macros", later)
Check("drag: a row or a key goes on the cursor; not ready says why", dragRow and dragGrey and keyDrag
    and keyDragLater)
Check("known: learned spells and ranks, not ones listed before they're learned", knownOk)
Check("key plans: a spell's details and pick up", spellDetails and spellPicked and laterDetails)
Check("key plans: a macro's details, turn on, pick up, turn off", macroDetails and keyOn and macroPicked and keyOff)
Check("key plans: a free key, and tooltips", freeDetails and freeTip and spellTip)
Check("key plans: the change menu lists choices, where they are, no passives", menuText and choicesOk)
Check("key plans: picking a used ability swaps keys and saves it", swappedKeys and freedKey and changeButton)
Check("key plans: a swap that leaves an ability with no key in the other stance says so", lostSaid)
Check("key plans: reset asks, then the plan comes back", resetOk)
Check("key plans: another plan", bigPlan)
Check("key plans: the stance followed", followed)
Check("key plans: no pick up in combat", combatPickup)
Check("key plans: back to the list", backToList)
Check("key plans: roles that follow the bar page", pageFollowed and pageDefault)
Check("versions: what's next, waits for the spell, then Update in place", stepNext and stepWaits and stepUpdate
    and stepDone)

-- Talents: the class's talent plan, one row per step, with its build picked per character.
Login()
local protSteps = {}
for i = 1, 13 do
    protSteps[i] = { tree = "Protection", name = "Talent " .. i, spell = 1000 + i,
        icon = i == 1 and "INV_Skull" or "INV_Missing", from = 0, to = 1, max = i == 2 and 2 or 1, first = i,
        why = "Why " .. i }
end
protSteps[14] = { tree = "Protection", name = "Talent 2", spell = 1002, icon = "INV_Missing", from = 1, to = 2, max = 2,
    first = 14, why = "Why 14" }
ns.Data.talents = { warrior = {
    { slug = "prot", label = "Protection", steps = protSteps },
    { slug = "fury", label = "Fury", steps = { { tree = "Fury", name = "Cruelty", spell = 12320, icon = "INV_Skull",
        from = 0, to = 5, max = 5, first = 1, why = "Crits." } } },
} }
P.Toggle()
local talentsMenu = P.ui.menu[2].label:GetText() == "Talents"
Click(P.ui.menu[2])
local rows = P.ui.talentRows
local talentsShown = P.ui.talents:IsShown() and not P.ui.list:IsShown() and not P.ui.keys:IsShown()
    and not P.ui.show:IsShown() and not P.ui.toggle:IsShown() and P.ui.talentNote:IsShown()
    and Picked(P.ui.buildDrop) == "Protection" and P.ui.body:GetText():find("Click a talent", 1, true) ~= nil
local talentRowsOk = rows[1].points:GetText() == "+1" and rows[1].icon.texture == 1001 and rows[2].icon.texture == P.ICON
    and rows[1].name:GetText():find("Talent 1 1/1  |cff888888Protection, total 1|r", 1, true) ~= nil
    and rows[1].why:GetText() == "Why 1"
    and P.ui.talentBar:IsShown()
P.ui.talents.scripts.OnMouseWheel(P.ui.talents, -1)
local wheeled = rows[1].step.name == "Talent 2"
ns.Talents.Scroll(100)
local bottom = P.state.talentOffset == 3 and rows[11].step.first == 14
Click(rows[11])
local raisedDetails = P.ui.body:GetText() == "Add 1 point: Talent 2 2/2 (Protection). Total spent: 14.\nWhy 14"
    and P.ui.meta:GetText() == "Raises it from 1/2, earlier in the plan." and rows[11].selected:IsShown()
Click(rows[1])
local firstDetails = P.ui.body:GetText():find("Add 1 point: Talent 4 1/1 (Protection). Total spent: 4.", 1, true) ~= nil and P.ui.meta:GetText() == ""
P.ui.talentBar:SetScrollPercentage(0)
local barMoved = P.state.talentOffset == 0
rows[1].scripts.OnEnter(rows[1])
local plainTip = GameTooltip.lines[1] == "Talent 1" and GameTooltip.lines[2] == "Why 1" and GameTooltip.shown
GameTooltip.SetSpellByID = function(self, id) self.spell = id end
rows[2].scripts.OnEnter(rows[2])
local spellTip = GameTooltip.spell == 1002 and GameTooltip.lines[1] == "Why 2"
GameTooltip.SetSpellByID = nil
rows[2].scripts.OnLeave(rows[2])
local tipHidden = not GameTooltip.shown
rows[2].step = nil
GameTooltip.lines = {}
ns.Talents.ShowTip(rows[2])
local noStepTip = #GameTooltip.lines == 0
Pick(P.ui.buildDrop, "Fury")
local furyShown = PlaybookCharDB.talentBuild == "fury" and rows[1].points:GetText() == "+5"
    and rows[1].name:GetText():find("Cruelty 5/5  |cff888888Fury, total 5|r", 1, true) ~= nil and not rows[2]:IsShown()
    and P.state.talentSelected == nil and Picked(P.ui.buildDrop) == "Fury"
Click(P.ui.menu[1])
local talentsLeft = not P.ui.talents:IsShown() and P.ui.list:IsShown() and not P.ui.talentNote:IsShown()
Click(P.ui.menu[2])
ns.Data.talents = nil
P.Refresh()
local noPlan = PlaybookCharDB.view == "class" and not P.ui.talents:IsShown() and P.ui.menu[2].label:GetText() ~= "Talents"
local saved = P.state.who
P.state.who = nil
local noWho = ns.Talents.Current() == nil
P.state.who = saved
ns.Talents.Render()
local hiddenNoPlan = not P.ui.talents:IsShown()
-- A /reload after the update that added PlaybookTalents.lua: the game still has the old file
-- list, so there's no Talents line, and the rest of the window works.
Load(nil, { ["PlaybookTalents.lua"] = true, ["PlaybookTrainer.lua"] = true })
Fire("ADDON_LOADED", "Playbook")
Fire("PLAYER_LOGIN")
ns.Data.talents = { warrior = { { slug = "prot", label = "Protection", steps = protSteps } } }
PlaybookCharDB.view = "talents"
local oldOk = pcall(P.Toggle)
local oldFiles = oldOk and P.ui.frame:IsShown() and PlaybookCharDB.view == "class" and P.ui.list:IsShown()
    and P.ui.menu[2].label:GetText() ~= "Talents"
local oldKeys = true
for key, value in pairs(KeyFixture()) do
    ns.Data[key] = value
end
P.Refresh()
Click(P.ui.menu[2])
oldKeys = P.ui.keys:IsShown() and not P.ui.list:IsShown()
Click(P.ui.menu[1])
oldKeys = oldKeys and P.ui.list:IsShown()
Check("talents: after a /reload with the old file list, no Talents line and no error", oldFiles and oldKeys)
Check("talents: the menu line and the screen", talentsMenu and talentsShown and talentRowsOk)
Check("talents: scroll by wheel, to the bottom, by the bar", wheeled and bottom and barMoved)
Check("talents: a step's details", raisedDetails and firstDetails)
Check("talents: tooltips, with and without the game's", plainTip and spellTip and tipHidden and noStepTip)
Check("talents: another build, saved for the character", furyShown)
Check("talents: back to the list", talentsLeft)
Check("talents: a class with no plan", noPlan and noWho and hiddenNoPlan)

-- Trainer: what to buy, one row per rank in level order, opening at the character's level. In its
-- own function: the main chunk is near Lua 5.1's 200-locals limit.
local function TrainerChecks()
    Login()
    ns.Data.talents = { warrior = {
        { slug = "prot", label = "Protection", steps = { { tree = "Protection", name = "Shield Slam", spell = 23922,
            icon = "INV_Shield_05", from = 0, to = 1, max = 1, first = 1, why = "Slam." } } },
        { slug = "arms", label = "Arms", steps = { { tree = "Arms", name = "Deflection", spell = 16462,
            icon = "Ability_Parry", from = 0, to = 1, max = 5, first = 1, why = "Parry." } } },
    } }
    local trainerList = {
        { level = 1, name = "Heroic Strike", rank = 1, spell = 78, icon = "INV_Skull", how = "start", talent = false,
            uses = "Key 3", why = "Dump." },
        { level = 10, name = "Taunt", rank = 1, spell = 355, icon = "INV_Missing", how = "quest", talent = false,
            uses = "", why = "Pull back." },
    }
    for level = 12, 60, 2 do
        trainerList[#trainerList + 1] = { level = level, name = "Spell " .. level, rank = 2, spell = 5000 + level,
            icon = "INV_Missing", how = level == 16 and "skip" or "train", talent = false, uses = "", why = "Why " .. level }
    end
    trainerList[#trainerList + 1] = { level = 60, name = "Shield Slam", rank = 2, spell = 23923, icon = "INV_Missing",
        how = "train", talent = true, uses = "", why = "Harder." }
    ns.Data.trainer = { warrior = trainerList }
    P.Toggle()
    local trainerMenu = P.ui.menu[3].label:GetText() == "Trainer"
    Click(P.ui.menu[3])
    local trows = P.ui.trainerRows
    -- Level 12: it opens at the level 12 row, with the rows above it out of view.
    local trainerShown = P.ui.trainer:IsShown() and not P.ui.list:IsShown() and not P.ui.talents:IsShown()
        and not P.ui.keys:IsShown() and P.ui.trainerNote:IsShown() and not P.ui.talentNote:IsShown()
        and P.ui.trainerLevel:GetText() == "Your level: 12. 1 to train: Spell 12, rank 2."
        and P.ui.body:GetText():find("Click a spell", 1, true) ~= nil
    local opensAtLevel = P.state.trainerOffset == 2 and trows[1].level:GetText() == "12"
        and trows[1].name:GetText():find("Spell 12 |cff888888Rank 2|r", 1, true) ~= nil
        and trows[1].name:GetText():find("Train", 1, true) ~= nil and trows[1].why:GetText() == "Why 12"
        and trows[1].alpha ~= ns.Trainer.LATER_ALPHA and trows[2].alpha == ns.Trainer.LATER_ALPHA
        and trows[3].name:GetText():find("Skip", 1, true) ~= nil
    ns.Trainer.Scroll(-100)
    local topRows = trows[1].name:GetText():find("Learned", 1, true) ~= nil and trows[1].alpha == ns.Trainer.LATER_ALPHA
        and trows[2].name:GetText():find("Class quest", 1, true) ~= nil and trows[2].name:GetText():find("Rank", 1, true) == nil
        and trows[1].icon.texture ~= nil
    -- The talent's spell shows with the Protection build (it takes Shield Slam), not with Arms.
    ns.Trainer.Scroll(100)
    local lastRow
    for _, frame in ipairs(trows) do
        if frame:IsShown() then
            lastRow = frame
        end
    end
    local talentShown = lastRow.row.name == "Shield Slam" and #ns.Trainer.Rows() == 28
    Click(lastRow)
    local trainerDetails = P.ui.body:GetText() == "Level 60: Shield Slam, rank 2\nTrain: Harder." and P.ui.meta:GetText() == ""
        and lastRow.selected:IsShown()
    ns.Trainer.Scroll(-100)
    Click(trows[1])
    local usedDetails = P.ui.body:GetText() == "Level 1: Heroic Strike\nLearned: Dump."
        and P.ui.meta:GetText() == "Used by Key 3."
    Click(trows[2])
    local pickedProt = P.state.trainerSelected ~= nil
    PlaybookCharDB.talentBuild = "arms"
    local armsRows = #ns.Trainer.Rows() == 27
    P.Refresh()
    armsRows = armsRows and pickedProt and P.state.trainerSelected == nil
    PlaybookCharDB.talentBuild = nil
    P.ui.trainer.scripts.OnMouseWheel(P.ui.trainer, -1)
    local trainerWheel = P.state.trainerOffset == 1
    P.ui.trainerBar:SetScrollPercentage(0)
    local trainerBar = P.state.trainerOffset == 0
    trows[1].scripts.OnEnter(trows[1])
    local trainerTip = GameTooltip.lines[1] == "Heroic Strike" and GameTooltip.lines[2] == "Dump." and GameTooltip.shown
    GameTooltip.SetSpellByID = function(self, id) self.spell = id end
    trows[2].scripts.OnEnter(trows[2])
    local trainerSpellTip = GameTooltip.spell == 355 and GameTooltip.lines[1] == "Pull back."
    GameTooltip.SetSpellByID = nil
    trows[2].scripts.OnLeave(trows[2])
    trows[2].row = nil
    GameTooltip.lines = {}
    ns.Trainer.ShowTip(trows[2])
    local trainerNoTip = #GameTooltip.lines == 0 and not GameTooltip.shown
    -- A level up opens it at the new level.
    world.level = 20
    Fire("PLAYER_LEVEL_UP", 20)
    P.Refresh()
    local levelUp = P.state.trainerOffset == 6 and trows[1].level:GetText() == "20" and P.state.trainerSelected == nil
        and P.ui.trainerLevel:GetText() == "Your level: 20. 4 to train, the first at level 12."
    -- Trained while it's open: the tick shows and the count goes down.
    world.known["Spell 20"] = 5020
    Fire("SPELLS_CHANGED")
    local ticks = trows[1].name:GetText():find(ns.Rules.DONE_MARK .. " |cff999999Learned|r", 1, true) ~= nil
        and trows[1].alpha == ns.Trainer.LATER_ALPHA
        and P.ui.trainerLevel:GetText() == "Your level: 20. 3 to train, the first at level 12."
    world.known["Spell 20"] = nil
    Check("trainer: a spell just trained is ticked", ticks)
    -- Talents, then back to the list: each screen hides the others.
    Click(P.ui.menu[2])
    local swapped = P.ui.talents:IsShown() and not P.ui.trainer:IsShown() and not P.ui.trainerNote:IsShown()
    Click(P.ui.menu[1])
    local trainerLeft = not P.ui.trainer:IsShown() and not P.ui.talents:IsShown() and P.ui.list:IsShown()
    -- No talent plan: every row but the talent's spell.
    ns.Data.talents = nil
    P.Refresh()
    local noBuildRows = #ns.Trainer.Rows() == 27
    PlaybookCharDB.view = "trainer"
    P.Refresh()
    local stillTrainer = P.ui.trainer:IsShown()
    ns.Data.trainer = nil
    P.Refresh()
    local noTrainer = stillTrainer and PlaybookCharDB.view == "class" and not P.ui.trainer:IsShown()
    local savedWho = P.state.who
    P.state.who = nil
    local trainerNoWho = ns.Trainer.Rows() == nil
    P.state.who = savedWho
    ns.Trainer.Render()
    local trainerHidden = not P.ui.trainer:IsShown()
    -- A /reload after the update that added PlaybookTrainer.lua: Talents is there, Trainer isn't.
    Load(nil, { ["PlaybookTrainer.lua"] = true })
    Fire("ADDON_LOADED", "Playbook")
    Fire("PLAYER_LOGIN")
    ns.Data.trainer = { warrior = trainerList }
    PlaybookCharDB.view = "trainer"
    local trainerOldOk = pcall(P.Toggle)
    local trainerOld = trainerOldOk and P.ui.frame:IsShown() and PlaybookCharDB.view == "class" and P.ui.list:IsShown()
    for _, button in ipairs(P.ui.menu) do
        trainerOld = trainerOld and button.label:GetText() ~= "Trainer"
    end
    Check("trainer: after a /reload with the old file list, no Trainer line and no error", trainerOld)
    Check("trainer: the menu line and the screen", trainerMenu and trainerShown)
    Check("trainer: opens at the character's level, later ranks dimmed", opensAtLevel and topRows)
    Check("trainer: a talent's spell only with a build that takes it", talentShown and armsRows and noBuildRows)
    Check("trainer: a row's details", trainerDetails and usedDetails)
    Check("trainer: scroll by wheel and by the bar", trainerWheel and trainerBar)
    Check("trainer: tooltips, with and without the game's", trainerTip and trainerSpellTip and trainerNoTip)
    Check("trainer: a level up opens it at the new level", levelUp)
    Check("trainer: other screens and the list hide it", swapped and trainerLeft)
    Check("trainer: a class with no list", noTrainer and trainerNoWho and trainerHidden)
end
TrainerChecks()

-- How to Play: the menu line, the two dropdowns, steps with keys, and a build without steps.
local function PlayScreenChecks()
    Login()
    for key, value in pairs(KeyFixture()) do
        ns.Data[key] = value
    end
    ns.Data.talents = { warrior = { { slug = "prot", label = "Protection", steps = {} },
        { slug = "arms", label = "Arms", steps = {} } } }
    ns.Data.trainer = { warrior = { { level = 24, name = "Execute", rank = 1, spell = 5308, icon = "INV_Skull", how = "train",
        talent = false, uses = "", why = "W." } } }
    local pull = { slug = "pull", label = "Pull", goal = "Go in well.", tips = {
        { kind = "do", name = "Mark it", races = {}, text = "Skull." },
        { kind = "macro", name = "warrior/charge", races = {}, text = "Charge in." },
        { kind = "spell", name = "Execute", races = {}, text = "Later." },
        { kind = "spell", name = "Slam", races = {}, text = "No icon." },
        { kind = "avoid", name = "Heroic Strike", races = {}, text = "Not now." } } }
    local pack = { slug = "pack", label = "Pack", goal = "Hold them.", tips = {
        { kind = "spell", name = "War Stomp", races = { "tauren" }, text = "Stun." } } }
    ns.Data.play = { warrior = {
        { slug = "tank", label = "Tank", keyRoles = { "defensive", "battle" }, builds = { "prot" }, whens = { pull, pack } },
        { slug = "solo", label = "Solo", keyRoles = { "battle" }, builds = { "prot" }, whens = { pack } } } }
    P.Toggle()
    local line
    for _, button in ipairs(P.ui.menu) do
        if button:IsShown() and button.label:GetText() == "How to Play" then
            line = button
        end
    end
    Click(line)
    local rows = P.ui.playRows
    Check("play: the menu line and the screen", P.ui.play:IsShown() and not P.ui.list:IsShown() and not P.ui.keys:IsShown()
        and P.ui.playNote:IsShown() and P.ui.body:GetText() == "" and Picked(P.ui.playRole) == "Tank")
    Check("play: one page, a heading and its goal for each situation", rows[1].heading:GetText() == "Pull"
        and rows[1].heading:IsShown() and rows[1].goal:GetText() == "Go in well." and not rows[1].name:IsShown()
        and not rows[1].edge:IsShown() and rows[7].heading:GetText() == "Pack" and rows[7].goal:GetText() == "Hold them."
        and not rows[2].heading:IsShown() and not rows[9]:IsShown() and not P.ui.playBar:IsShown())
    Check("play: a tip has a mark and an icon the game has, not a key", rows[2].name:GetText() == "Mark it"
        and rows[2].mark:GetText() == "Tip" and not rows[2].edge:IsShown() and rows[2].icon:IsShown()
        and rows[2].icon.texture == 1002)
    Check("play: the steps in order, with keys and icons, the ones to come dimmed", rows[3].key:GetText() == "2"
        and rows[3].edge:IsShown() and rows[3].mark:GetText() == "" and rows[3].text:GetText() == "Charge in."
        and rows[3].icon:IsShown() and rows[3].name:GetText():find("Charge/HS", 1, true) ~= nil and rows[3].alpha == 1
        and rows[6].mark:GetText():find("Don't", 1, true) ~= nil and rows[6].icon.desaturated and not rows[6].edge:IsShown()
        and rows[4].name:GetText():find("Execute", 1, true) ~= nil and rows[4].alpha == ns.Play.LATER_ALPHA
        and rows[4].icon.texture == 1001 and rows[5].icon.texture == P.ICON and rows[5].mark:GetText() == "No key")
    -- A talent's icon comes from the build when the game has none yet.
    ns.Data.talents.warrior[1].steps = { { name = "Slam", icon = "INV_Skull" } }
    ns.Play.Render()
    Check("play: a talent's icon comes from the builds", rows[5].icon.texture == 1001)
    ns.Data.talents.warrior[1].steps = {}
    -- Hover: the key in words. Click: the key on the Key Plans screen.
    local function Tip(row)
        GameTooltip.lines = {}
        row.scripts.OnEnter(row)
        row.scripts.OnLeave(row)
        return table.concat(GameTooltip.lines, "/")
    end
    local charge = Tip(rows[3])
    local viaTip
    do
        local step = rows[3].step
        rows[3].step = { kind = "spell", name = "Charge", key = "2", via = step.macro, races = {} }
        viaTip = Tip(rows[3])
        rows[3].step = step
    end
    Check("play: the hover text says which key to press", charge:find("Press 2 in Battle.", 1, true) ~= nil
        and viaTip:find("Press 2./It's part of your Charge/HS button.", 1, true) ~= nil
        and Tip(rows[4]):find("Not yet: Level 24.", 1, true) ~= nil and Tip(rows[5]):find("not on a key", 1, true) ~= nil and Tip(rows[2]) == "" and Tip(rows[1]) == "")
    Click(rows[1])
    Click(rows[2])
    Click(rows[6])
    local stayed = PlaybookCharDB.view == "play"
    Click(rows[3])
    local opened = PlaybookCharDB.view == "keys" and P.ui.keys:IsShown() and not P.ui.play:IsShown()
        and P.state.keyRole == "battle" and P.state.keySelected == "2"
    P.SetView("view", "play")
    Click(rows[5])
    Check("play: a click on a step opens its key in Key Plans", stayed and opened and PlaybookCharDB.view == "keys"
        and P.state.keyRole == "defensive" and P.state.keySelected == nil)
    P.SetView("view", "play")
    -- In combat the warning about macros would cover the page, which changes none.
    P.state.combat = true
    P.Render()
    local quiet = not P.ui.combat:IsShown()
    P.state.combat = false
    P.Render()
    Check("play: no macro warning over the page in combat", quiet)
    -- More rows than fit: the wheel and the bar scroll, and another role opens at the top.
    for i = 1, 7 do
        pack.tips[i] = { kind = "do", name = "Tip " .. i, races = {}, text = "T." }
    end
    P.Refresh()
    local page, bar = P.ui.play, P.ui.playBar
    local barShown = bar:IsShown() and bar.last == 3
    page.scripts.OnMouseWheel(page, -1)
    local wheeled = P.state.playOffset == 1 and rows[1].name:GetText() == "Mark it" and rows[1].edge:IsShown() == false
        and P.ui.playStepColumn:GetText() == "Pull, continued"
    page.scripts.OnMouseWheel(page, -10)
    local clamped = P.state.playOffset == 3 and rows[ns.Play.ROW_COUNT].name:GetText() == "Tip 7"
    page.scripts.OnMouseWheel(page, 10)
    bar:SetScrollPercentage(1)
    Check("play: the page scrolls with the wheel and the bar", barShown and wheeled and clamped and P.state.playOffset == 3)
    Pick(P.ui.playRole, "Solo")
    Check("play: another role opens at the top, saved for the character", PlaybookCharDB.play.role == "solo"
        and Picked(P.ui.playRole) == "Solo" and P.state.playOffset == 0
        and P.ui.playStepColumn:GetText() == ns.Play.COLUMN and rows[1].heading:GetText() == "Pack"
        and rows[2].name:GetText() == "Tip 1" and not bar:IsShown())
    Click(P.ui.menu[1])
    local left = not P.ui.play:IsShown() and not P.ui.playRole:IsShown() and P.ui.list:IsShown()
    PlaybookCharDB.view = "play"
    PlaybookCharDB.talentBuild = "arms"
    P.Refresh()
    local gone = PlaybookCharDB.view == "class" and P.ui.list:IsShown() and not P.ui.play:IsShown()
    ns.Play.Render()
    gone = gone and not P.ui.play:IsShown() and #MenuChoices(P.ui.playRole) == 0
    local savedWho = P.state.who
    P.state.who = nil
    gone = gone and not ns.Play.HasSteps()
    P.state.who = savedWho
    Check("play: left for the list, and no line for a build without steps", left and gone)
    -- A /reload after the update that added PlaybookPlay.lua.
    local play = ns.Data.play
    Load(nil, { ["PlaybookPlay.lua"] = true })
    Fire("ADDON_LOADED", "Playbook")
    Fire("PLAYER_LOGIN")
    ns.Data.play = play
    PlaybookCharDB.view = "play"
    local ok = pcall(P.Toggle)
    Check("play: after a /reload with the old file list, no line and no error", ok and PlaybookCharDB.view == "class"
        and P.ui.list:IsShown())
end
PlayScreenChecks()

-- Talent ticks: the game's talent API (faked) says what the character has, and the Talents screen
-- ticks the done steps and opens at the next one. In its own function, like TrainerChecks.
local function TalentTickChecks()
    Login()
    -- Playbook's window isn't made until it's first opened, but the game's talent window is there.
    Check("talent ticks: a point placed before Playbook was ever opened", (pcall(Fire, "TRAIT_NODE_CHANGED", 3)))
    ns.Data.talents = { warrior = { { slug = "prot", label = "Protection", steps = protSteps } } }
    ns.Data.talentTrees = { warrior = { { "Arms", 777, "Outside" } } }
    -- Talent 1 1/1, Talent 2 1/2 (a node with two entries, the second picked), a node with no
    -- points, 2 points in a talent the plan never takes, and a node the game gives no spell.
    local nodes = {
        [1] = { ranksPurchased = 1, entryIDs = { 11 } },
        [2] = { ranksPurchased = 1, entryIDs = { 99, 12 }, activeEntry = { entryID = 12, rank = 1 } },
        [3] = { ranksPurchased = 0, entryIDs = { 13 } },
        [4] = { ranksPurchased = 2, entryIDs = { 14 } },
        [5] = { ranksPurchased = 1, entryIDs = { 15 } },
    }
    local definitions = { [111] = { spellID = 1001, overrideName = "Talent 1" }, [112] = { spellID = 1002 },
        [113] = { spellID = 1003 }, [114] = { spellID = 777, overrideName = "" }, [115] = {} }
    local staged, configs, purchases = false, {}, nil
    C_Traits = {
        GetConfigInfo = function(configID)
            configs[#configs + 1] = configID
            return { treeIDs = { 1, 1188 } }
        end,
        ConfigHasStagedChanges = function() return staged end,
        GetStagedChanges = function()
            if purchases then
                return purchases, {}, {}
            end
        end,
        -- Tree 1188 is a Legacy tree: points there are never class talents.
        GetTreeNodes = function(treeID) return treeID == 1188 and { 4 } or { 1, 2, 3, 4, 5, 6 } end,
        GetNodeInfo = function(_, nodeID) return nodes[nodeID] end,
        GetEntryInfo = function(_, entryID) return { definitionID = entryID + 100 } end,
        GetDefinitionInfo = function(definitionID) return definitions[definitionID] end,
    }
    C_SpecializationInfo = { GetActiveSpecGroup = function() return 2 end,
        GetCombatConfigIDForSpecGroup = function(group) return group == 2 and 8247496 or nil end }
    C_Spell.GetSpellName = function(id) return ({ [1002] = "Talent 2", [777] = "Outside" })[id] end
    -- Applied ranks are read at login, before Playbook's window is ever made: a second rank placed
    -- then is the only one waiting.
    nodes[2].entryIDsWithCommittedRanks = { 12 }
    local function SecondRank()
        staged, purchases, nodes[2].ranksPurchased = true, { 2 }, 2
        local ranks
        for _, talent in ipairs((ns.Talents.ReadGame())) do
            ranks = talent.name == "Talent 2" and talent.applied or ranks
        end
        staged, purchases, nodes[2].ranksPurchased = false, nil, 1
        return ranks
    end
    -- Never read before: the game says some are applied, so all but the one placed count.
    local unseen = SecondRank() == 1
    local seeded = true
    for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "TRAIT_CONFIG_LIST_UPDATED", "ACTIVE_TALENT_GROUP_CHANGED" }) do
        nodes[2].ranksPurchased = 3
        Fire(event)
        nodes[2].ranksPurchased = 1
        Fire(event)
        local reads = #configs
        Fire(event)
        seeded = seeded and #configs == reads + 1 and SecondRank() == 1
    end
    -- Two placed at once on top of one applied: only the remembered rank can tell.
    staged, purchases, nodes[2].ranksPurchased = true, { 2 }, 3
    for _, talent in ipairs((ns.Talents.ReadGame())) do
        seeded = seeded and (talent.name ~= "Talent 2" or talent.applied == 1)
    end
    staged, purchases, nodes[2].ranksPurchased, nodes[2].entryIDsWithCommittedRanks = false, nil, 1, nil
    configs = {}
    P.Toggle()
    Click(P.ui.menu[2])
    local rows = P.ui.talentRows
    local opened = configs[1] == 8247496 and P.state.talentOffset == 2 and rows[1].step.name == "Talent 3"
        and rows[1].points:GetText() == "+1" and rows[1].alpha == 1
        and rows[1].name:GetText() == "Talent 3 1/1  |cff888888Protection, total 5|r"
        and P.ui.talentStatus:GetText() == "Next: Talent 3.\nYou've spent 4 points.\n2 of them are outside this plan."
        and P.ui.talentStatus:IsShown()
    -- The points outside the plan, by name: in the details box, and on the status line's tooltip.
    local named = P.ui.meta:GetText():find("Outside this plan: ", 1, true) == 1
        and P.ui.meta:GetText():find("Outside (Arms): 2", 1, true) ~= nil
    P.ui.talentHover.scripts.OnEnter(P.ui.talentHover)
    named = named and GameTooltip.shown and GameTooltip.lines[1] == "Points outside this plan"
        and GameTooltip.lines[2] == "Outside (Arms): 2"
    P.ui.talentHover.scripts.OnLeave(P.ui.talentHover)
    Check("talents: points outside the plan are named", named and not GameTooltip.shown)
    ns.Talents.Scroll(-2)
    local ticked = rows[1].points:GetText() == ns.Rules.DONE_MARK and rows[1].alpha == ns.Talents.DONE_ALPHA
        and rows[1].name:GetText() == "Talent 1 1/1  |cff888888Protection, done|r"
        and rows[2].points:GetText() == ns.Rules.DONE_MARK
    Click(rows[2])
    local doneDetails = P.ui.body:GetText() == "Done: Talent 2 1/2 (Protection).\nWhy 2"
        and P.ui.meta:GetText() == "You have 1/2."
    -- Points placed or taken back in the talent window show at once, before Apply. The game sends
    -- an event per node, so one click's events share one redraw on the next frame.
    local timers, reads, getConfigInfo = {}, 0, C_Traits.GetConfigInfo
    C_Traits.GetConfigInfo = function(configID)
        reads = reads + 1
        return getConfigInfo(configID)
    end
    C_Timer = { After = function(_, callback) timers[#timers + 1] = callback end }
    local function NextFrame()
        local due = timers
        timers = {}
        for _, callback in ipairs(due) do
            callback()
        end
    end
    staged, nodes[3].ranksPurchased = true, 1
    Fire("TRAIT_NODE_CHANGED", 3)
    Fire("TRAIT_NODE_CHANGED", 4)
    Fire("TRAIT_TREE_CURRENCY_INFO_UPDATED", 1)
    local oneRedraw = #timers == 1 and reads == 0
    NextFrame()
    oneRedraw = oneRedraw and reads == 1
    local placed = P.state.talentOffset == 3 and rows[1].step.name == "Talent 4"
        and P.ui.talentStatus:GetText():find("Next: Talent 4.\n5 points. Click Apply to save.", 1, true) == 1
    -- The placed point's tick is grey-green and its row stays bright; the applied ones don't change.
    local function Ticks()
        ns.Talents.Scroll(-10)
        local first, third = rows[1], rows[3]
        return first.points:GetText() == ns.Rules.DONE_MARK and first.alpha == ns.Talents.DONE_ALPHA,
            third.points:GetText() == "" and third.pending:IsShown() and third.alpha == 1
                and not first.pending:IsShown(),
            third.points:GetText() == ns.Rules.DONE_MARK and not third.pending:IsShown() and third.alpha == ns.Talents.DONE_ALPHA
    end
    purchases = { 3 }
    nodes[3].entryIDsWithCommittedRanks = {}
    P.Refresh()
    local appliedTick, greyTick = Ticks()
    -- The list moves on but keeps the step just placed in view, over the next one, also once applied.
    P.state.talentStart = nil
    P.Refresh()
    local function InView(pending)
        return rows[1].step.name == "Talent 3" and rows[2].step.name == "Talent 4"
            and rows[1].pending:IsShown() == pending
    end
    local keptInView = InView(true)
    staged, purchases = false, nil
    Fire("TRAIT_CONFIG_UPDATED", 8247496)
    keptInView = keptInView and InView(false)
    staged, purchases = true, { 3 }
    -- A second rank on a talent with one applied: the applied rank keeps its green tick.
    nodes[2].entryIDsWithCommittedRanks, nodes[2].ranksPurchased, purchases = { 12 }, 2, { 2, 3 }
    P.Refresh()
    ns.Talents.Scroll(-10)
    greyTick = greyTick and rows[2].points:GetText() == ns.Rules.DONE_MARK
    -- After a refund the game has no applied ranks there, whatever was applied before.
    nodes[2].entryIDsWithCommittedRanks = {}
    P.Refresh()
    greyTick = greyTick and rows[2].pending:IsShown()
    nodes[2].ranksPurchased, purchases = 1, nil
    nodes[3].ranksPurchased = 0
    Fire("TRAIT_NODE_CHANGED_PARTIAL", 3, { ranksPurchased = 0 })
    NextFrame()
    local takenBack = P.state.talentOffset == 2 and rows[1].step.name == "Talent 3"
        and P.ui.talentStatus:GetText():find("4 points. Click Apply to save.", 1, true) ~= nil
    -- Every point taken back, not applied: nothing is ticked.
    local before = {}
    for id, node in pairs(nodes) do
        before[id], node.ranksPurchased = node.ranksPurchased, 0
    end
    Fire("TRAIT_TREE_CHANGED", 1)
    NextFrame()
    local cleared = P.state.talentOffset == 0 and rows[1].points:GetText() == "+1" and P.ui.talentStatus:GetText() == ""
    for id, node in pairs(nodes) do
        node.ranksPurchased = before[id]
    end
    -- On another screen, or with the window closed, the talent window's events cost nothing.
    Click(P.ui.menu[1])
    Fire("TRAIT_NODE_CHANGED", 3)
    local idle = #timers == 0
    Click(P.ui.menu[2])
    P.ui.frame:Hide()
    Fire("TRAIT_NODE_CHANGED", 3)
    idle = idle and #timers == 0
    P.ui.frame:Show()
    C_Timer = nil
    -- Applied: the game says the talent changed, and the list moves on to the next step.
    staged, nodes[3].ranksPurchased = false, 1
    Fire("TRAIT_CONFIG_UPDATED", 8247496)
    local movedOn = P.state.talentOffset == 3 and rows[1].step.name == "Talent 4" and P.state.talentSelected == nil
        and P.ui.talentStatus:GetText():find("Next: Talent 4.\nYou've spent 5 points.", 1, true) == 1
    local greenTick = select(3, Ticks())
    -- Applied with Playbook closed: the ranks are still remembered for the next point placed.
    P.ui.frame:Hide()
    nodes[2].ranksPurchased = 2
    Fire("TRAIT_CONFIG_UPDATED", 8247496)
    P.ui.frame:Show()
    staged, purchases, nodes[2].entryIDsWithCommittedRanks = true, { 2 }, { 12 }
    P.Refresh()
    ns.Talents.Scroll(-10)
    local remembered = rows[2].points:GetText() == ns.Rules.DONE_MARK
    staged, purchases, nodes[2].ranksPurchased = false, nil, 1
    P.Refresh()
    ns.Talents.Scroll(10)
    -- No spec group config: the active config instead.
    C_SpecializationInfo = nil
    C_ClassTalents = { GetActiveConfigID = function() return 42 end }
    P.Refresh()
    local fallback = configs[#configs] == 42 and P.state.talentOffset == 3
    -- No config, no talent API, or nothing spent: the plan as it was, with nothing ticked.
    C_ClassTalents.GetActiveConfigID = function() return nil end
    P.Refresh()
    local noConfig = P.ui.talentStatus:GetText() == "" and P.state.talentOffset == 0
        and rows[1].points:GetText() == "+1" and rows[1].alpha == 1
    C_ClassTalents = nil
    C_Traits.GetConfigInfo = function() return {} end
    P.Refresh()
    local noTrees = P.ui.talentStatus:GetText() == ""
    C_Traits = nil
    P.Refresh()
    local noApi = P.ui.talentStatus:GetText() == "" and P.ui.talents:IsShown()
    C_Spell.GetSpellName = nil
    Check("talent ticks: opens at the next step, with the points spent", opened)
    Check("talent ticks: done steps ticked and dimmed, and their details", ticked and doneDetails)
    Check("talent ticks: a point placed shows before Apply, one redraw a click", oneRedraw and placed)
    Check("talent ticks: grey-green until applied, then green", appliedTick and greyTick and greenTick)
    Check("talent ticks: applied ranks never seen still count as applied", unseen)
    Check("talent ticks: applied ranks read at login and on a spec change", seeded)
    Check("talent ticks: the step just placed stays in view", keptInView)
    Check("talent ticks: applied ranks remembered while Playbook is closed", remembered)
    Check("talent ticks: points taken back untick before Apply", takenBack and cleared)
    Check("talent ticks: the talent window's events cost nothing off the screen", idle)
    Check("talent ticks: applied points move it on", movedOn)
    Check("talent ticks: the active config when the spec group has none", fallback)
    Check("talent ticks: no config or talent API, the plan as it was", noConfig and noTrees and noApi)
end
TalentTickChecks()

-- Update after a macro's button name changed in the data: the game macro takes the new name, in
-- place, unless another macro already has it.
local function RenameChecks()
    Login()
    local renamed = { key = "priest/renew", button = "Renew", body = "/cast [help,nodead][@player] Renew" }
    local taken = { key = "priest/shield", button = "Fade", body = "/cast [help,nodead][@player] Power Word: Shield" }
    world.character = { { name = "Fade", body = "/cast Fade" },
        { name = "Mouseover Renew", body = "/cast Renew" }, { name = "Mouseover Shield", body = "/cast Shield" } }
    PlaybookCharDB.made["priest/renew"] = { name = "Mouseover Renew", body = "/cast Renew", icon = P.ICON }
    PlaybookCharDB.made["priest/shield"] = { name = "Mouseover Shield", body = "/cast Shield", icon = P.ICON }
    P.Update(renamed)
    local newName = Named("Renew") ~= nil and Named("Renew").body == renamed.body and Named("Mouseover Renew") == nil
        and PlaybookCharDB.made["priest/renew"].name == "Renew"
        and P.OwnedFor(renamed).state == "on"
    P.Update(taken)
    local keptName = Named("Mouseover Shield").body == taken.body and Named("Fade").body == "/cast Fade"
        and PlaybookCharDB.made["priest/shield"].name == "Mouseover Shield"
    Check("update: a renamed macro takes its new name, unless another macro has it", newName and keptName)

    -- Only the name changed in the data: that's an Update too, unless another macro has the new name.
    Login()
    local bless = { key = "any/bless", button = "Might", body = "/cast B" }
    world.character = { { name = "Old Might", body = "/cast B" } }
    PlaybookCharDB.made["any/bless"] = { name = "Old Might", body = "/cast B" }
    local renamed = P.OwnedFor(bless).state == "update"
    P.Update(bless)
    renamed = renamed and world.character[1].name == "Might" and P.OwnedFor(bless).state == "on"
    world.character = { { name = "Old Might", body = "/cast B" }, { name = "Might", body = "/cast mine" } }
    PlaybookCharDB.made["any/bless"] = { name = "Old Might", body = "/cast B" }
    Check("update: a new name alone is an Update, not one another macro has", renamed and P.OwnedFor(bless).state == "on")

    -- The window open, and UPDATE_MACROS fired inside EditMacro: the refresh it runs must find the
    -- renamed macro as Playbook's, not forget it (seen in game: the row went off, and turning it on
    -- said the name was taken).
    Login()
    SlashCmdList.PLAYBOOK("")
    local hearth = { key = "any/hearth", button = "Hearth", body = "/use Hearthstone", icon = "INV_Skull" }
    world.character = { { name = "Old Hearth", body = "/use Old" }, { name = "Zz", body = "/cast Zz" } }
    PlaybookCharDB.made["any/hearth"] = { name = "Old Hearth", body = "/use Old", icon = P.MacroIcon(hearth) }
    world.editEvent = true
    P.Update(hearth)
    world.editEvent = false
    local made = PlaybookCharDB.made["any/hearth"]
    Check("update: a rename survives the macro event fired while it's made",
        made ~= nil and made.name == "Hearth" and Named("Hearth") ~= nil and P.OwnedFor(hearth) ~= nil
            and P.OwnedFor(hearth).state == "on")
end
RenameChecks()

if failures > 0 then
    print(string.format("%d check(s) failed", failures))
    os.exit(1)
end
print("all passed")
