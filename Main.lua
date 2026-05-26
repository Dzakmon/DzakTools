-- ============================================================
-- TEMPLATE: C:\Repos\WoW\DzakTools\Main.lua
--
-- The main file ties the template together:
--   - Declares in-code DEFAULT_* tables (replace with your data).
--   - Seeds those defaults into MyAddonDB once on first run.
--   - Exposes ns.* helpers (IsEnabled, SetEnabled, Add/Remove
--     entries, Reset*Defaults) for Settings.lua to call.
--   - Hooks WoW events relevant to your addon (placeholder
--     PLAYER_ENTERING_WORLD shown below).
--   - Registers the /myaddon slash command.
--
-- Replace the placeholder defaults and event handlers with the
-- actual logic for your addon. The data shape used here is the
-- same one the template's Settings.lua reads from:
--   MyAddonDB.primaryList   = { [id] = true, ... }
--   MyAddonDB.secondaryList = { { key = "...", id = N }, ... }
--   MyAddonDB.enabled       = boolean
--
-- Search-and-replace tokens when reusing this file:
--   MyAddon, MyAddonDB, /myaddon, MYADDON
-- ============================================================

local addonName, ns = ...

-- ============================================================
-- DEFAULTS
-- Replace these with whatever your addon needs to ship with.
-- ============================================================

ns.DEFAULT_PRIMARY_LIST = {
	-- Example shape: [id] = true. Replace with real IDs.
	[111111] = true,
	[222222] = true,
}

ns.DEFAULT_SECONDARY_LIST = {
	-- Example shape: { key = "<string>", id = <number> }.
	{ key = "ExampleKey", id = 333333 },
}

-- ============================================================
-- DB SEEDING (runs once at file load)
-- ============================================================

local function SeedDefaultsIfNeeded()
	MyAddonDB = MyAddonDB or {}
	if MyAddonDB.enabled == nil then MyAddonDB.enabled = true end
	if not MyAddonDB.seeded then
		MyAddonDB.primaryList = {}
		for id in pairs(ns.DEFAULT_PRIMARY_LIST) do
			MyAddonDB.primaryList[id] = true
		end
		MyAddonDB.secondaryList = {}
		for _, entry in ipairs(ns.DEFAULT_SECONDARY_LIST) do
			table.insert(MyAddonDB.secondaryList, { key = entry.key, id = entry.id })
		end
		MyAddonDB.seeded = true
	end
	MyAddonDB.primaryList = MyAddonDB.primaryList or {}
	MyAddonDB.secondaryList = MyAddonDB.secondaryList or {}
end
SeedDefaultsIfNeeded()

-- ============================================================
-- PUBLIC HELPERS (used by Settings.lua)
-- ============================================================

function ns.IsEnabled()
	return MyAddonDB.enabled ~= false
end

function ns.SetEnabled(value)
	MyAddonDB.enabled = value and true or false
	ns.Debug:print("settings", "enabled=", MyAddonDB.enabled)
	-- TODO: when disabling, hide your displayed elements / clear state
end

function ns.ResetPrimaryDefaults()
	MyAddonDB.primaryList = {}
	for id in pairs(ns.DEFAULT_PRIMARY_LIST) do
		MyAddonDB.primaryList[id] = true
	end
	ns.Debug:print("settings", "reset primary list to defaults")
end

function ns.ResetSecondaryDefaults()
	MyAddonDB.secondaryList = {}
	for _, entry in ipairs(ns.DEFAULT_SECONDARY_LIST) do
		table.insert(MyAddonDB.secondaryList, { key = entry.key, id = entry.id })
	end
	ns.Debug:print("settings", "reset secondary list to defaults")
end

function ns.AddPrimary(id)
	MyAddonDB.primaryList[id] = true
	ns.Debug:print("settings", "added primary", id)
end

function ns.RemovePrimary(id)
	MyAddonDB.primaryList[id] = nil
	ns.Debug:print("settings", "removed primary", id)
end

function ns.AddSecondary(key, id)
	for _, entry in ipairs(MyAddonDB.secondaryList) do
		if entry.key == key and entry.id == id then
			return false
		end
	end
	table.insert(MyAddonDB.secondaryList, { key = key, id = id })
	ns.Debug:print("settings", "added secondary", key, id)
	return true
end

function ns.RemoveSecondary(key, id)
	for i, entry in ipairs(MyAddonDB.secondaryList) do
		if entry.key == key and entry.id == id then
			table.remove(MyAddonDB.secondaryList, i)
			ns.Debug:print("settings", "removed secondary", key, id)
			return true
		end
	end
	return false
end

-- ============================================================
-- EVENT HOOKUP
-- Replace the body of OnEvent with your addon's actual logic.
-- ============================================================

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", function(_, event, ...)
	if event == "PLAYER_ENTERING_WORLD" then
		ns.Debug:print("boot", "PLAYER_ENTERING_WORLD")
		-- TODO: cache player info, register additional events, etc.
		return
	end

	-- TODO: handle your addon's events here.
end)

-- ============================================================
-- SLASH COMMAND
-- Bare `/myaddon` opens Settings; subcommands are placeholders.
-- ============================================================

SLASH_MYADDON1 = "/myaddon"
SlashCmdList["MYADDON"] = function(msg)
	msg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")

	if msg == "" then
		if ns.OpenSettings then
			ns.OpenSettings()
		else
			print("|cffff5555MyAddon:|r settings panel not loaded")
		end
	elseif msg == "status" then
		print("|cff00ff00MyAddon:|r status")
		print("  enabled: " .. tostring(ns.IsEnabled()))
		local p = 0
		for _ in pairs(MyAddonDB.primaryList) do p = p + 1 end
		print("  primary list:   " .. p .. " entries")
		print("  secondary list: " .. #MyAddonDB.secondaryList .. " entries")
	else
		print("|cff00ff00MyAddon:|r commands:")
		print("  /myaddon         - open settings panel")
		print("  /myaddon status  - print state summary")
		print("  /myaddondebug    - toggle debug tracing (on|off|<blank>=toggle)")
	end
end
