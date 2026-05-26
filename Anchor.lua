-- ============================================================
-- TEMPLATE: C:\Repos\WoW\DzakTools\Anchor.lua
--
-- A LibEditMode-managed anchor frame. The frame is movable via
-- Blizzard's Edit Mode (press Esc -> Edit Mode), and its position
-- is persisted to MyAddonDB.anchor. Any UI element your addon
-- shows should be parented to (or anchored to) `ns.anchorFrame`
-- so it follows the anchor.
--
-- Customize:
--   - The size below (currently 64x64) should match the size of
--     whatever your addon will display.
--   - The `editModeName` is what appears in Edit Mode's list.
--   - Optionally add lem:AddFrameSettings(anchor, { ... }) to
--     expose per-frame sliders/checkboxes in Edit Mode. The
--     deleted BallsAnchor\Core.lua in this folder's git history
--     has a worked example.
--
-- Search-and-replace tokens when reusing this file:
--   MyAddon, MyAddonDB
-- ============================================================

local addonName, ns = ...

local Anchor = {}
ns.Anchor = Anchor

local anchor = CreateFrame("FRAME", "MyAddonAnchor", UIParent)
anchor.editModeName = "MyAddon Anchor"
anchor:SetClampedToScreen(true)
anchor:SetSize(64, 64) -- <- match this to your displayed element's size
ns.anchorFrame = anchor


local function refresh()
	if anchor.db and anchor.db.enabled == false then
		anchor:Hide()
	else
		anchor:Show()
	end
end

Anchor.refresh = refresh


local function onPositionChanged(self, layoutName, point, x, y)
	self.db.point = point
	self.db.x = x
	self.db.y = y
end


local function updateLayout(self)
	self:ClearAllPoints()
	self:SetPoint(self.db.point, self.db.x, self.db.y)
end


C_Timer.After(0, function()
	MyAddonDB = MyAddonDB or {}
	MyAddonDB.anchor = MyAddonDB.anchor or {}
	anchor.db = MyAddonDB.anchor
	local db = anchor.db
	if db.enabled == nil then db.enabled = true end
	db.point = db.point or "CENTER"
	db.x = db.x or 0
	db.y = db.y or 0

	updateLayout(anchor)
	refresh()

	local lem = LibStub("LibEditMode")
	lem:AddFrame(anchor, onPositionChanged, {
		point = "CENTER",
		x = 0,
		y = 0,
	})

	lem:RegisterCallback("layout", function()
		updateLayout(anchor)
	end)

	if ns.Debug then
		ns.Debug:print("anchor", "ready point=", db.point, "x=", db.x, "y=", db.y, "enabled=", db.enabled)
	end
end)
