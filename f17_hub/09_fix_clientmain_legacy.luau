-- f17_hub/08_fix_clientmain_legacy.luau
-- Idempotent patch on top of f16: cleanly disables legacy menu creation in
-- StarterPlayer.StarterPlayerScripts.GridironClient.ClientMain (UIUtil.createGui("GridironUI", 10)
-- and all 5 legacy loadScreen calls: MainMenu, MyPlayer, LockerRoom, Settings, PlayerCreator)
-- without throwing "attempt to call a table value" and without touching gameplay input or match HUD.

if not game:GetService("RunService"):IsEdit() then return end

local StarterPlayer = game:GetService("StarterPlayer")
local sps = StarterPlayer:WaitForChild("StarterPlayerScripts")
local clientFolder = sps:FindFirstChild("GridironClient")
if not clientFolder then
	warn("[f17_hub 08] GridironClient not found in StarterPlayerScripts; nothing to patch.")
	return
end

local clientMain = clientFolder:FindFirstChild("ClientMain")
if not (clientMain and clientMain:IsA("LuaSourceContainer")) then
	warn("[f17_hub 08] GridironClient.ClientMain not found; nothing to patch.")
	return
end

local live = clientMain.Source
local oldStub = "local _f17ScreenStub = setmetatable({"
local stubDeclaration = "local _f17ScreenStub\n_f17ScreenStub = setmetatable({"
if live:find("-- [f17_hub_08_clientmain_patch]", 1, true) then
	local first, last = live:find(oldStub, 1, true)
	if first then clientMain.Source = live:sub(1, first - 1) .. stubDeclaration .. live:sub(last + 1) end
	return
end

local ServerStorage = game:GetService("ServerStorage")
local backups = ServerStorage:FindFirstChild("GridironBackups")
local backupFolder = backups and backups:FindFirstChild("GridironClient_LegacyBackup")
local backupMain = backupFolder and backupFolder:FindFirstChild("ClientMain")
local src = (backupMain and backupMain:IsA("LuaSourceContainer")) and backupMain.Source or clientMain.Source

-- Strip any broken f16 -- [Disabled] markers if restoring from an already-edited script
src = string.gsub(src, "%-%-%s*%[Disabled%][^\n]*\n?", "")

local stubHeader = [=[
-- [f17_hub_08_clientmain_patch]
local _f17Noop = function() end
local _f17ScreenStub
_f17ScreenStub = setmetatable({
	show = _f17Noop, hide = _f17Noop, open = _f17Noop, close = _f17Noop,
	mount = _f17Noop, unmount = _f17Noop, destroy = _f17Noop, refresh = _f17Noop,
	setVisible = _f17Noop, update = _f17Noop,
}, {
	__call = function() return _f17ScreenStub end,
	__index = function() return _f17Noop end,
})
local _f17LegacyDisabled = {
	MainMenu = true, MyPlayer = true, LockerRoom = true, Settings = true, PlayerCreator = true,
}
local function _f17SafeLoadScreen(origLoad, name, ...)
	if _f17LegacyDisabled[name] then return _f17ScreenStub end
	if type(origLoad) == "function" then return origLoad(name, ...) end
	return _f17ScreenStub
end
local function _f17DummyGui()
	local g = Instance.new("ScreenGui")
	g.Name = "_GridironLegacyDisabled"
	g.Enabled = false
	g.ResetOnSpawn = false
	return g
end
]=]

-- 1. Neutralize UIUtil.createGui("GridironUI", ...) so legacy ClientMain never creates or overwrites GridironUI
src = string.gsub(src, 'UIUtil%.createGui%(%s*["\']GridironUI["\'][^%)]*%)', "_f17DummyGui()")

-- 2. Short-circuit loadScreen definition AND wrap literal loadScreen("...") calls so all 5 legacy
--    screens return _f17ScreenStub (both table-safe AND callable — prevents "attempt to call a table value")
src = string.gsub(src, "(function%s+loadScreen%s*%(([%w_]+)[^%)]*%))", "%1\n\tif _f17LegacyDisabled[%2] then return _f17ScreenStub end")
src = string.gsub(src, 'loadScreen%(%s*(["\']%w+["\'])', "_f17SafeLoadScreen(loadScreen, %1")

-- 3. Neutralize initial ctx.nav.open("MainMenu") / legacy screen opens while preserving gameplay HUD & input
for _, legacyName in ipairs({ "MainMenu", "MyPlayer", "LockerRoom", "Settings", "PlayerCreator" }) do
	src = string.gsub(src, 'ctx%.nav%.open%(%s*["\']' .. legacyName .. '["\'][^%)]*%)', "_f17Noop()")
end

clientMain.Source = stubHeader .. "\n" .. src
print("[f17_hub 08] Cleanly patched GridironClient.ClientMain (legacy createGui + 5 screens stubbed; gameplay input & match HUD preserved).")
