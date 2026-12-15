-- 18_controller_main.luau
-- Edit-mode idempotent chunk: installs GridironUIController (LocalScript) inside StarterGui.GridironUI.

local StarterGui = game:GetService("StarterGui")
local gui = StarterGui:WaitForChild("GridironUI")
local old = gui:FindFirstChild("GridironUIController")
if old then old:Destroy() end

local src = [=[
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local gui = script.Parent
local function w(p: Instance, n: string): any return p:WaitForChild(n) end
local mods = w(gui, "GridironUIModules")

local Remotes = require(w(mods, "RemotesBridge"))
local Stage = require(w(mods, "StageAndViewport"))
local Creator = require(w(mods, "CreatorLogic"))
local StoreLogic = require(w(mods, "StoreLogic"))
local RepModals = require(w(mods, "RepAndModals"))
local Matchmaking = require(w(mods, "MatchmakingLogic"))

local root = w(gui, "Root")
local uiScale = w(root, "ResponsiveScale") :: UIScale
local header, navBar, views = w(root, "Header"), w(root, "NavBar"), w(root, "Views")
local bottom, qBanner = w(root, "BottomBar"), w(root, "QueueBanner")
local toastHost, parkHud = w(gui, "ToastHost"), w(gui, "ParkHUD")

local hubV, creV, playV = w(views, "HubView"), w(views, "CreatorView"), w(views, "PlayView")
local stoV, seaV, setV = w(views, "StoreView"), w(views, "SeasonView"), w(views, "SettingsView")

local pTitle, pSub = w(header, "PageTitle") :: TextLabel, w(header, "PageSubtitle") :: TextLabel
local pChip = w(w(header, "RightCluster"), "ProfileChip")
local backBtn = w(bottom, "BackBtn") :: TextButton

local menuOpen, pYaw, sYaw = true, 0, 0

local function toast(msg: string, hex: string?)
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromOffset(420, 34); t.BackgroundColor3 = Color3.fromHex("#0B101B"); t.BackgroundTransparency = 0.08
	t.Font = Enum.Font.GothamBold; t.TextSize = 12; t.TextColor3 = Color3.fromHex("#F8FAFC"); t.Text = msg; t.Parent = toastHost
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 17); c.Parent = t
	local s = Instance.new("UIStroke"); s.Color = Color3.fromHex(hex or "#FACC15"); s.Thickness = 1.3; s.Parent = t
	task.delay(2.8, function() if t.Parent then t:Destroy() end end)
end

local function updateScale()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local vp = cam.ViewportSize
	uiScale.Scale = math.clamp(math.min(vp.X / 1360, vp.Y / 760), 0.72, 1.05)
end
updateScale()
if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale) end

;(pChip:WaitForChild("PlayerName") :: TextLabel).Text = string.upper(player.DisplayName)
;(parkHud:WaitForChild("MyProfileCard"):WaitForChild("NameLabel") :: TextLabel).Text = "<i>" .. string.upper(player.DisplayName) .. "</i>"
task.spawn(function()
	local ok, img = pcall(Players.GetUserThumbnailAsync, Players, player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
	if ok and img then (pChip:WaitForChild("Avatar") :: ImageLabel).Image = img end
end)

local TABS = {
	HOME = { v = hubV, t = "WHAT ARE WE PLAYING?", s = "Pick one. Your build and your squad come with you." },
	MYPLAYER = { v = creV, t = "BUILD CREATOR", s = "Customize your position, frame, ratings, and profile." },
	PLAY = { v = playV, t = "SELECT MODE", s = "Enter Gridiron Park or queue live server matchmaking." },
	STORE = { v = stoV, t = "STORE & LOCKER", s = "Equip GD gear, free drops, jerseys, cleats & gloves." },
	SEASON = { v = seaV, t = "SEASON 01 · REP", s = "Play games, earn REP, and unlock tier rewards." },
	SETTINGS = { v = setV, t = "SETTINGS", s = "Tune HUD, audio, and performance preferences." },
}

local pVp = creV:WaitForChild("Body"):WaitForChild("CenterStage"):WaitForChild("ProfileViewport") :: ViewportFrame
local sVp = stoV:WaitForChild("PreviewCard"):WaitForChild("StoreViewport") :: ViewportFrame
local function refreshVps() Stage.refreshViewport(pVp, pYaw); Stage.refreshViewport(sVp, sYaw) end

local function switchTab(id: string)
	for k, m in pairs(TABS) do
		m.v.Visible = (k == id)
		local b = navBar:FindFirstChild("Tab_" .. k)
		if b and b:IsA("TextButton") then
			local on = (k == id)
			b.BackgroundColor3 = Color3.fromHex(on and "#FFFFFF" or "#121722")
			b.BackgroundTransparency = on and 0 or 0.18
			b.TextColor3 = Color3.fromHex(on and "#090D16" or "#CBD5E1")
		end
	end
	local m = TABS[id]
	if m then pTitle.Text = "<i>" .. m.t .. "</i>"; pSub.Text = m.s end
	backBtn.Visible = (id ~= "HOME" and id ~= "MYPLAYER")
	if id == "MYPLAYER" or id == "STORE" then refreshVps() end
end

local function setMenuOpen(open: boolean)
	menuOpen = open; root.Visible = open; parkHud.Visible = not open
	Stage.setShowcaseCamera(open)
	if open then refreshVps() end
end

for k in pairs(TABS) do
	local b = navBar:FindFirstChild("Tab_" .. k)
	if b and b:IsA("TextButton") then b.MouseButton1Click:Connect(function() switchTab(k) end) end
end
;(pChip :: TextButton).MouseButton1Click:Connect(function() switchTab("MYPLAYER") end)
backBtn.MouseButton1Click:Connect(function() switchTab("HOME") end)

local g = hubV:WaitForChild("CardGrid")
;(g:WaitForChild("PlayNowCard") :: TextButton).MouseButton1Click:Connect(function() switchTab("PLAY") end)
;(g:WaitForChild("PlayNowCard"):WaitForChild("ActionBtn") :: TextButton).MouseButton1Click:Connect(function()
	Remotes.playNow("Park"); setMenuOpen(false); toast("Entering Gridiron Park — press M for Hub.", "#22C55E")
end)
;(g:WaitForChild("MyPlayerCard") :: TextButton).MouseButton1Click:Connect(function() switchTab("MYPLAYER") end)
;(g:WaitForChild("StoreCard") :: TextButton).MouseButton1Click:Connect(function() switchTab("STORE") end)
;(g:WaitForChild("SeasonPassCard") :: TextButton).MouseButton1Click:Connect(function() switchTab("SEASON") end)
;(hubV:WaitForChild("ActiveBuildCard"):WaitForChild("SwitchBtn") :: TextButton).MouseButton1Click:Connect(function() switchTab("MYPLAYER") end)

Stage.bindDragOrbit(pVp, function(d) pYaw += d; Stage.refreshViewport(pVp, pYaw) end)
Stage.bindDragOrbit(sVp, function(d) sYaw += d; Stage.refreshViewport(sVp, sYaw) end)
;(stoV:WaitForChild("PreviewCard"):WaitForChild("RefreshRigBtn") :: TextButton).MouseButton1Click:Connect(function()
	refreshVps(); toast("Refreshed preview from StarterCharacter.", "#3B82F6")
end)

local ac = hubV:WaitForChild("ActiveBuildCard")
Creator.mount(creV, function(b)
	if not b then return end
	;(ac:WaitForChild("OVRCircle"):WaitForChild("OVRNum") :: TextLabel).Text = tostring(b.ovr)
	;(ac:WaitForChild("BuildTitle") :: TextLabel).Text = "<i>" .. string.upper(b.style) .. "</i>"
	;(ac:WaitForChild("BuildMeta") :: TextLabel).Text = string.format("%s · %d'%d\" · %d lbs", b.pos, math.floor(b.height / 12), b.height % 12, b.weight)
end, function(sv)
	if sv then toast("Saved " .. sv.pos .. " " .. sv.style .. " (" .. tostring(sv.ovr) .. " OVR)", "#22C55E") end
	switchTab("HOME")
end)

;(parkHud:WaitForChild("HubToggleBtn") :: TextButton).MouseButton1Click:Connect(function() setMenuOpen(true); switchTab("HOME") end)
;(parkHud:WaitForChild("MyProfileCard") :: TextButton).MouseButton1Click:Connect(function() setMenuOpen(true); switchTab("MYPLAYER") end)
UIS.InputBegan:Connect(function(inp, gpe) if not gpe and inp.KeyCode == Enum.KeyCode.M then setMenuOpen(not menuOpen) end end)

StoreLogic.mount({ storeView = stoV, Remotes = Remotes, toast = toast, refreshViewports = refreshVps })
RepModals.mount({ gui = gui, Remotes = Remotes, toast = toast })
Matchmaking.mount({ playView = playV, queueBanner = qBanner, Remotes = Remotes, toast = toast, setMenuOpen = setMenuOpen })

setMenuOpen(true); switchTab("HOME")
]=]

local ctrl = Instance.new("LocalScript"); ctrl.Name = "GridironUIController"; ctrl.Source = src; ctrl.Parent = gui
print("[GridironUI 18] Installed GridironUIController. Rebuild complete!")
