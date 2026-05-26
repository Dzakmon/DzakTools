-- ============================================================
-- TEMPLATE: C:\Repos\WoW\DzakTools\Debug.lua
--
-- A small debug-print module. Tracing is off by default and
-- toggled at runtime via a slash command. When off, Debug:print
-- is a no-op so leaving traces in production code is cheap.
--
-- Search-and-replace tokens when reusing this file:
--   MyAddon, MyAddonDB, /myaddondebug, MYADDONDEBUG, [MA:%s]
-- ============================================================

local addonName, ns = ...

local Debug = {}
ns.Debug = Debug


function Debug:isEnabled()
	return MyAddonDB and MyAddonDB.debug == true
end


local function safeStr(v)
	if v == nil then return "nil" end
	local t = type(v)
	if t == "number" then
		return tostring(v)
	elseif t == "string" then
		local n = tonumber(v)
		if n then return tostring(n) end
		return v
	elseif t == "boolean" then
		return v and "true" or "false"
	end
	local ok, s = pcall(tostring, v)
	if not ok then return "<unprintable>" end
	local n = tonumber(s)
	if n then return tostring(n) end
	local ok2 = pcall(table.concat, { s }, "")
	if not ok2 then return "<protected>" end
	return s
end


function Debug:print(label, ...)
	if not self:isEnabled() then return end
	local parts = {}
	for i = 1, select("#", ...) do
		parts[i] = safeStr(select(i, ...))
	end
	local ok, msg = pcall(table.concat, parts, " ")
	if not ok then msg = "<args contain protected values>" end
	print(string.format("|cff00ffaa[MA:%s]|r %s", label or "?", msg))
end


SLASH_MYADDONDEBUG1 = "/myaddondebug"
SlashCmdList["MYADDONDEBUG"] = function(arg)
	MyAddonDB = MyAddonDB or {}
	if arg == "on" then
		MyAddonDB.debug = true
	elseif arg == "off" then
		MyAddonDB.debug = false
	else
		MyAddonDB.debug = not MyAddonDB.debug
	end
	print(string.format("|cff00ffaa[MyAddon]|r Debug %s", MyAddonDB.debug and "|cff00ff00ON|r" or "|cffff5555OFF|r"))
end
