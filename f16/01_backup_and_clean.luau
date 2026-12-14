-- 01_backup_and_clean.luau
-- Edit-mode idempotent chunk: backs up GridironClient (+ BroadcastMatchHUD if present) to
-- ServerStorage.GridironBackups, wipes bloated StarterGui.GridironUI & legacy menu ScreenGuis,
-- and cleanly disables legacy GridironClient menu spawners without breaking gameplay input.

local ServerStorage = game:GetService("ServerStorage")
local StarterGui = game:GetService("StarterGui")
local StarterPlayer = game:GetService("StarterPlayer")

local backups = ServerStorage:FindFirstChild("GridironBackups")
if not backups then
	backups = Instance.new("Folder")
	backups.Name = "GridironBackups"
	backups.Parent = ServerStorage
end

local function backupOnce(inst: Instance?, name: string)
	if not inst or backups:FindFirstChild(name) then return end
	local prev = inst.Archivable
	inst.Archivable = true
	local clone = inst:Clone()
	inst.Archivable = prev
	if clone then
		clone.Name = name
		clone.Parent = backups
	end
end

-- 1. Preserve BroadcastMatchHUD if present, then completely wipe bloated StarterGui.GridironUI
local preservedHud: Instance? = nil
local oldGui = StarterGui:FindFirstChild("GridironUI")
if oldGui then
	local bHud = oldGui:FindFirstChild("BroadcastMatchHUD")
	if bHud then
		backupOnce(bHud, "BroadcastMatchHUD_Backup")
		local prev = bHud.Archivable
		bHud.Archivable = true
		preservedHud = bHud:Clone()
		bHud.Archivable = prev
	end
	oldGui:Destroy()
end

for _, strayName in ipairs({ "GridironMenu", "MainMenuUI", "PlayerCreatorUI", "LockerRoomUI", "GridironHub" }) do
	local stray = StarterGui:FindFirstChild(strayName)
	if stray and stray:IsA("ScreenGui") then
		backupOnce(stray, strayName .. "_LegacyBackup")
		stray:Destroy()
	end
end

local freshGui = Instance.new("ScreenGui")
freshGui.Name = "GridironUI"
freshGui.ResetOnSpawn = false
freshGui.IgnoreGuiInset = true
freshGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
freshGui.DisplayOrder = 10
freshGui.Enabled = true
freshGui.Parent = StarterGui

if preservedHud then
	preservedHud.Parent = freshGui
end

-- 2. Back up GridironClient and disable legacy menu spawners only (leave MatchHUD & gameplay input intact)
local sps = StarterPlayer:FindFirstChild("StarterPlayerScripts")
local client = sps and sps:FindFirstChild("GridironClient")
if client then
	backupOnce(client, "GridironClient_LegacyBackup")
	local MARKER = "-- [[GRIDIRON_LEGACY_MENUS_DISABLED]]"

	local cm = client:FindFirstChild("ClientMain")
	if cm and cm:IsA("BaseScript") and not string.find(cm.Source, MARKER, 1, true) then
		local src = cm.Source
		for _, scr in ipairs({ "MainMenu", "LockerRoom", "PlayerCreator", "MyPlayer", "Settings" }) do
			src = src:gsub('(%s*screens%.' .. scr .. '%s*=%s*loadScreen%s*%(%s*"' .. scr .. '"%s*%))', "\n-- [Disabled] %1")
		end
		src = src:gsub('(%s*local%s+creator%s*=%s*loadScreen%s*%(%s*"PlayerCreator"%s*%))', "\n-- [Disabled] %1\nlocal creator = nil")
		src = src:gsub('(%s*ctx%.nav%.open%s*%(%s*"MainMenu"[^%)]*%))', "\n-- [Disabled] %1")
		cm.Source = MARKER .. "\n" .. src
	end

	local screens = client:FindFirstChild("Screens")
	if screens then
		local stub = MARKER .. "\nlocal N = {}\nfunction N.new() return setmetatable({}, {__index=N}) end\nfunction N.mount() end\nfunction N.init() end\nfunction N.show() end\nfunction N.open() end\nfunction N.hide() end\nfunction N.close() end\nfunction N.destroy() end\nfunction N.refresh() end\nreturn N\n"
		for _, scr in ipairs({ "MainMenu", "PlayerCreator", "LockerRoom", "MyPlayer", "Settings" }) do
			local mod = screens:FindFirstChild(scr)
			if mod and mod:IsA("ModuleScript") and not string.find(mod.Source, MARKER, 1, true) then
				mod.Source = stub
			end
		end
	end
end

print("[GridironUI 01] Wiped old GridironUI, backed up GridironClient, disabled legacy menu spawners.")
