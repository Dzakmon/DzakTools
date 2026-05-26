-- ============================================================
-- TEMPLATE: C:\Repos\WoW\DzakTools\Settings.lua
--
-- A Blizzard Settings canvas panel with:
--   - A master Enabled checkbox.
--   - Two scrollable lists (Primary + Secondary), each with an
--     add input, an Add button, a Reset Defaults button, and
--     per-row Remove (X) buttons.
--
-- The Primary list is a SET keyed by numeric id:
--   MyAddonDB.primaryList = { [id] = true, ... }
--
-- The Secondary list is an ARRAY of tagged ids:
--   MyAddonDB.secondaryList = { { key = "<string>", id = <num> }, ... }
--
-- If your addon needs different lists / different inputs, edit
-- the labels and the Rebuild* functions below. The skeleton is
-- intentionally opinionated — copy and modify rather than trying
-- to make it fully generic.
--
-- This template assumes the list IDs are spell IDs (uses
-- C_Spell.GetSpellInfo for the row name/icon). For non-spell IDs,
-- swap out the FormatLine helper.
--
-- Search-and-replace tokens when reusing this file:
--   MyAddon, MyAddonDB
-- ============================================================

local addonName, ns = ...

local UNKNOWN_ICON = 134400 -- Interface\Icons\INV_Misc_QuestionMark
local ROW_HEIGHT = 26
local ROW_GAP = 2
local LIST_WIDTH = 540
local LIST_HEIGHT = 200

-- ============================================================
-- ROOT FRAME
-- ============================================================

local optionsFrame = CreateFrame("Frame", "MyAddonOptionsFrame", UIParent)
optionsFrame:Hide()

local title = optionsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
title:SetPoint("TOPLEFT", 16, -16)
title:SetText("MyAddon")

-- ============================================================
-- MASTER ENABLE
-- ============================================================

local enableCB = CreateFrame("CheckButton", nil, optionsFrame, "UICheckButtonTemplate")
enableCB:SetSize(24, 24)
enableCB:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -10)
enableCB.text = enableCB:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
enableCB.text:SetPoint("LEFT", enableCB, "RIGHT", 4, 0)
enableCB.text:SetText("Enabled")

enableCB:SetScript("OnShow", function(self)
	self:SetChecked(ns.IsEnabled())
end)
enableCB:SetScript("OnClick", function(self)
	ns.SetEnabled(self:GetChecked())
end)

-- ============================================================
-- PRIMARY LIST SECTION
-- Replace "Primary List" / its description with what makes sense
-- for your addon (e.g. "Watched Spells", "Tracked Items", ...).
-- ============================================================

local p1Title = optionsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
p1Title:SetPoint("TOPLEFT", enableCB, "BOTTOMLEFT", 0, -20)
p1Title:SetText("Primary List")

local p1Desc = optionsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
p1Desc:SetPoint("TOPLEFT", p1Title, "BOTTOMLEFT", 0, -4)
p1Desc:SetText("Description for the primary list — what these IDs mean to your addon.")
p1Desc:SetTextColor(0.7, 0.7, 0.7)

local p1Input = CreateFrame("EditBox", nil, optionsFrame, "InputBoxTemplate")
p1Input:SetSize(120, 22)
p1Input:SetPoint("TOPLEFT", p1Desc, "BOTTOMLEFT", 8, -8)
p1Input:SetAutoFocus(false)
p1Input:SetNumeric(true)
p1Input:SetMaxLetters(8)
p1Input:SetTextInsets(4, 4, 0, 0)

local p1InputLabel = optionsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
p1InputLabel:SetPoint("BOTTOMLEFT", p1Input, "TOPLEFT", -4, 2)
p1InputLabel:SetText("ID")

local p1Add = CreateFrame("Button", nil, optionsFrame, "UIPanelButtonTemplate")
p1Add:SetSize(70, 22)
p1Add:SetPoint("LEFT", p1Input, "RIGHT", 8, 0)
p1Add:SetText("Add")

local p1Reset = CreateFrame("Button", nil, optionsFrame, "UIPanelButtonTemplate")
p1Reset:SetSize(110, 22)
p1Reset:SetPoint("LEFT", p1Add, "RIGHT", 8, 0)
p1Reset:SetText("Reset Defaults")

local p1Scroll = CreateFrame("ScrollFrame", nil, optionsFrame, "UIPanelScrollFrameTemplate")
p1Scroll:SetSize(LIST_WIDTH, LIST_HEIGHT)
p1Scroll:SetPoint("TOPLEFT", p1Input, "BOTTOMLEFT", -8, -10)

local p1Bg = p1Scroll:CreateTexture(nil, "BACKGROUND")
p1Bg:SetAllPoints()
p1Bg:SetColorTexture(0, 0, 0, 0.3)

local p1Content = CreateFrame("Frame", nil, p1Scroll)
p1Content:SetSize(LIST_WIDTH - 20, 1)
p1Scroll:SetScrollChild(p1Content)

-- ============================================================
-- SECONDARY LIST SECTION
-- Two inputs: a numeric ID and a free-text key. If your addon
-- doesn't need a key, drop the second EditBox and adjust
-- AddSecondaryFromInput below.
-- ============================================================

local p2Title = optionsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
p2Title:SetPoint("TOPLEFT", p1Scroll, "BOTTOMLEFT", 8, -24)
p2Title:SetText("Secondary List")

local p2Desc = optionsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
p2Desc:SetPoint("TOPLEFT", p2Title, "BOTTOMLEFT", 0, -4)
p2Desc:SetText("Description for the secondary list — id + a free-text key.")
p2Desc:SetTextColor(0.7, 0.7, 0.7)

local p2IdInput = CreateFrame("EditBox", nil, optionsFrame, "InputBoxTemplate")
p2IdInput:SetSize(120, 22)
p2IdInput:SetPoint("TOPLEFT", p2Desc, "BOTTOMLEFT", 8, -8)
p2IdInput:SetAutoFocus(false)
p2IdInput:SetNumeric(true)
p2IdInput:SetMaxLetters(8)
p2IdInput:SetTextInsets(4, 4, 0, 0)

local p2IdLabel = optionsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
p2IdLabel:SetPoint("BOTTOMLEFT", p2IdInput, "TOPLEFT", -4, 2)
p2IdLabel:SetText("ID")

local p2KeyInput = CreateFrame("EditBox", nil, optionsFrame, "InputBoxTemplate")
p2KeyInput:SetSize(140, 22)
p2KeyInput:SetPoint("LEFT", p2IdInput, "RIGHT", 24, 0)
p2KeyInput:SetAutoFocus(false)
p2KeyInput:SetMaxLetters(32)
p2KeyInput:SetTextInsets(4, 4, 0, 0)

local p2KeyLabel = optionsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
p2KeyLabel:SetPoint("BOTTOMLEFT", p2KeyInput, "TOPLEFT", -4, 2)
p2KeyLabel:SetText("Key (e.g. tag/race/class)")

local p2Add = CreateFrame("Button", nil, optionsFrame, "UIPanelButtonTemplate")
p2Add:SetSize(70, 22)
p2Add:SetPoint("LEFT", p2KeyInput, "RIGHT", 8, 0)
p2Add:SetText("Add")

local p2Reset = CreateFrame("Button", nil, optionsFrame, "UIPanelButtonTemplate")
p2Reset:SetSize(110, 22)
p2Reset:SetPoint("LEFT", p2Add, "RIGHT", 8, 0)
p2Reset:SetText("Reset Defaults")

local p2Scroll = CreateFrame("ScrollFrame", nil, optionsFrame, "UIPanelScrollFrameTemplate")
p2Scroll:SetSize(LIST_WIDTH, LIST_HEIGHT)
p2Scroll:SetPoint("TOPLEFT", p2IdInput, "BOTTOMLEFT", -8, -10)

local p2Bg = p2Scroll:CreateTexture(nil, "BACKGROUND")
p2Bg:SetAllPoints()
p2Bg:SetColorTexture(0, 0, 0, 0.3)

local p2Content = CreateFrame("Frame", nil, p2Scroll)
p2Content:SetSize(LIST_WIDTH - 20, 1)
p2Scroll:SetScrollChild(p2Content)

-- ============================================================
-- ROW BUILDERS
-- FormatLine assumes IDs are spell IDs. For non-spell IDs, swap
-- C_Spell.GetSpellInfo for a lookup that suits your data.
-- ============================================================

local function FormatLine(id, prefix)
	local info = C_Spell.GetSpellInfo(id)
	local name = info and info.name or "(unknown)"
	if prefix then
		return string.format("%s  |cffffff00%d|r  %s", prefix, id, name), info and info.iconID or UNKNOWN_ICON
	end
	return string.format("|cffffff00%d|r  %s", id, name), info and info.iconID or UNKNOWN_ICON
end

local function MakeRow(parent)
	local row = CreateFrame("Frame", nil, parent)
	row:SetSize(LIST_WIDTH - 24, ROW_HEIGHT)

	row.icon = row:CreateTexture(nil, "ARTWORK")
	row.icon:SetSize(20, 20)
	row.icon:SetPoint("LEFT", 4, 0)
	row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

	row.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	row.label:SetPoint("LEFT", row.icon, "RIGHT", 6, 0)
	row.label:SetPoint("RIGHT", -36, 0)
	row.label:SetJustifyH("LEFT")
	row.label:SetWordWrap(false)

	row.remove = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
	row.remove:SetSize(28, 22)
	row.remove:SetPoint("RIGHT", -2, 0)
	row.remove:SetText("X")

	return row
end

local p1RowPool = {}
local p2RowPool = {}

local function RebuildPrimaryList()
	for _, row in ipairs(p1RowPool) do row:Hide() end

	local sorted = {}
	for id in pairs(MyAddonDB.primaryList) do
		table.insert(sorted, id)
	end
	table.sort(sorted)

	for i, id in ipairs(sorted) do
		local row = p1RowPool[i]
		if not row then
			row = MakeRow(p1Content)
			p1RowPool[i] = row
		end
		row:ClearAllPoints()
		row:SetPoint("TOPLEFT", 0, -(i - 1) * (ROW_HEIGHT + ROW_GAP))
		row:Show()

		local text, iconID = FormatLine(id, nil)
		row.icon:SetTexture(iconID)
		row.label:SetText(text)
		row.remove:SetScript("OnClick", function()
			ns.RemovePrimary(id)
			RebuildPrimaryList()
		end)
	end

	p1Content:SetHeight(math.max(1, #sorted * (ROW_HEIGHT + ROW_GAP)))
end

local function RebuildSecondaryList()
	for _, row in ipairs(p2RowPool) do row:Hide() end

	local entries = MyAddonDB.secondaryList

	for i, entry in ipairs(entries) do
		local row = p2RowPool[i]
		if not row then
			row = MakeRow(p2Content)
			p2RowPool[i] = row
		end
		row:ClearAllPoints()
		row:SetPoint("TOPLEFT", 0, -(i - 1) * (ROW_HEIGHT + ROW_GAP))
		row:Show()

		local prefix = string.format("|cff88ddff[%s]|r", entry.key or "?")
		local text, iconID = FormatLine(entry.id, prefix)
		row.icon:SetTexture(iconID)
		row.label:SetText(text)

		local key, id = entry.key, entry.id
		row.remove:SetScript("OnClick", function()
			ns.RemoveSecondary(key, id)
			RebuildSecondaryList()
		end)
	end

	p2Content:SetHeight(math.max(1, #entries * (ROW_HEIGHT + ROW_GAP)))
end

-- ============================================================
-- ADD / RESET HANDLERS
-- ============================================================

local function AddPrimaryFromInput()
	local id = tonumber(p1Input:GetText())
	if not id or id <= 0 then
		print("|cffff5555MyAddon:|r invalid ID")
		return
	end
	ns.AddPrimary(id)
	p1Input:SetText("")
	p1Input:ClearFocus()
	RebuildPrimaryList()
end

p1Add:SetScript("OnClick", AddPrimaryFromInput)
p1Input:SetScript("OnEnterPressed", AddPrimaryFromInput)
p1Input:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

p1Reset:SetScript("OnClick", function()
	ns.ResetPrimaryDefaults()
	RebuildPrimaryList()
end)

local function AddSecondaryFromInput()
	local id = tonumber(p2IdInput:GetText())
	local key = (p2KeyInput:GetText() or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if not id or id <= 0 then
		print("|cffff5555MyAddon:|r invalid ID")
		return
	end
	if key == "" then
		print("|cffff5555MyAddon:|r key is required")
		return
	end
	if not ns.AddSecondary(key, id) then
		print("|cffff5555MyAddon:|r that key/id combo is already in the list")
		return
	end
	p2IdInput:SetText("")
	p2IdInput:ClearFocus()
	p2KeyInput:ClearFocus()
	RebuildSecondaryList()
end

p2Add:SetScript("OnClick", AddSecondaryFromInput)
p2IdInput:SetScript("OnEnterPressed", AddSecondaryFromInput)
p2KeyInput:SetScript("OnEnterPressed", AddSecondaryFromInput)
p2IdInput:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
p2KeyInput:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

p2Reset:SetScript("OnClick", function()
	ns.ResetSecondaryDefaults()
	RebuildSecondaryList()
end)

optionsFrame:SetScript("OnShow", function()
	enableCB:SetChecked(ns.IsEnabled())
	RebuildPrimaryList()
	RebuildSecondaryList()
end)

-- ============================================================
-- BLIZZARD SETTINGS REGISTRATION
-- ============================================================

local category = Settings.RegisterCanvasLayoutCategory(optionsFrame, "MyAddon")
Settings.RegisterAddOnCategory(category)

ns.OpenSettings = function()
	Settings.OpenToCategory(category:GetID())
end
