-- f17_hub/08_hub_controller_patch.luau
-- Idempotent patch on top of f16: wires full-screen inverse scaling + CoreGui safe inset,
-- centered 3D previews, server-authoritative build gate (ProfileLoaded + HasGridironBuild),
-- border-only toast strokes (no text outline), and clean ToastHost / NavBar separation.

local StarterGui = game:GetService("StarterGui")
local gui = StarterGui:WaitForChild("GridironUI")
local oldCtrl = gui:FindFirstChild("GridironUIController")
if oldCtrl then oldCtrl:Destroy() end

local src = [=[
local P, UIS = game:GetService("Players"), game:GetService("UserInputService")
local plr, gui = P.LocalPlayer, script.Parent
local function w(p: Instance, n: string): any return p:WaitForChild(n) end
local mods = w(gui, "GridironUIModules")

local Remotes, Stage = require(w(mods, "RemotesBridge")), require(w(mods, "StageAndViewport"))
local BuildSync = require(w(mods, "BuildCardSync"))
local Creator, StoreL = require(w(mods, "CreatorLogic")), require(w(mods, "StoreLogic"))
local RepM, Match = require(w(mods, "RepAndModals")), require(w(mods, "MatchmakingLogic"))

local root = w(gui, "Root") :: Frame
local sc = w(root, "ResponsiveScale") :: UIScale
local hdr, nav, views = w(root, "Header") :: Frame, w(root, "NavBar") :: Frame, w(root, "Views") :: Frame
local bot, qBan = w(root, "BottomBar") :: Frame, w(root, "QueueBanner") :: Frame
local tHost, pHud = w(gui, "ToastHost") :: Frame, w(gui, "ParkHUD")
local hDiv = root:FindFirstChild("HeaderDivider") :: Frame?

tHost.AnchorPoint = Vector2.new(0.5, 1)
tHost.Position = UDim2.new(0.5, 0, 1, -68)
tHost.ZIndex = 40

local hubV, creV, playV = w(views, "HubView"), w(views, "CreatorView"), w(views, "PlayView")
local stoV, seaV, setV = w(views, "StoreView"), w(views, "SeasonView"), w(views, "SettingsView")
local pTitle, pSub = w(hdr, "PageTitle") :: TextLabel, w(hdr, "PageSubtitle") :: TextLabel
local pChip, backB = w(w(hdr, "RightCluster"), "ProfileChip") :: TextButton, w(bot, "BackBtn") :: TextButton
local grid, ac = w(hubV, "CardGrid") :: Frame, w(hubV, "ActiveBuildCard") :: Frame

local open, pYaw, sYaw, lastBuild = true, 0, 0, nil
local function hasBuild(): boolean return plr:GetAttribute("HasGridironBuild") == true end
local function syncCard(b: any?) if b then lastBuild = b end; BuildSync.apply(ac, plr, lastBuild) end

local function toast(msg: string, hex: string?) BuildSync.toast(tHost, msg, hex) end
local function gateMsg() toast("Create a build in MYPLAYER first to play!", "#FACC15") end

local function fit() Stage.fitViewport(root, sc, hdr, hDiv, nav, views, grid, ac) end
fit()
if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit) end

local pNameLbl = w(pChip, "PlayerName") :: TextLabel
pNameLbl.Text = string.upper(plr.DisplayName)
local hudNameLbl = w(w(pHud, "MyProfileCard"), "NameLabel") :: TextLabel
hudNameLbl.Text = "<i>" .. string.upper(plr.DisplayName) .. "</i>"
task.spawn(function()
	local ok, img = pcall(P.GetUserThumbnailAsync, P, plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
	if ok and img then
		local av = w(pChip, "Avatar") :: ImageLabel
		av.Image = img
	end
end)

local TABS = {
	HOME = { v = hubV, t = "WHAT ARE WE PLAYING?", s = "Pick one. Your build and your squad come with you." },
	MYPLAYER = { v = creV, t = "BUILD CREATOR", s = "Customize your position, frame, ratings, and profile." },
	PLAY = { v = playV, t = "SELECT MODE", s = "Enter Gridiron Park or queue live server matchmaking." },
	STORE = { v = stoV, t = "STORE & LOCKER", s = "Equip GD gear, free drops, jerseys, cleats & gloves." },
	SEASON = { v = seaV, t = "SEASON 01 · REP", s = "Play games, earn REP, and unlock tier rewards." },
	SETTINGS = { v = setV, t = "SETTINGS", s = "Tune HUD, audio, and performance preferences." },
}

local pVp = w(w(w(creV, "Body"), "CenterStage"), "ProfileViewport") :: ViewportFrame
local sVp = w(w(stoV, "PreviewCard"), "StoreViewport") :: ViewportFrame
local function refVps() Stage.refreshAll(pVp, sVp, pYaw, sYaw) end

local function tab(id: string)
	if id == "PLAY" and not hasBuild() then gateMsg(); id = "MYPLAYER" end
	for k, m in pairs(TABS) do
		m.v.Visible = (k == id)
		local b = nav:FindFirstChild("Tab_" .. k)
		if b and b:IsA("TextButton") then
			local on = (k == id)
			b.BackgroundColor3 = Color3.fromHex(on and "#FFFFFF" or "#0E1420")
			b.BackgroundTransparency = on and 0 or 0.14
			b.TextColor3 = Color3.fromHex(on and "#090D16" or "#CBD5E1")
		end
	end
	local m = TABS[id]
	if m then pTitle.Text = "<i>" .. m.t .. "</i>"; pSub.Text = m.s end
	backB.Visible = (id ~= "HOME" and id ~= "MYPLAYER")
	if id == "HOME" or id == "MYPLAYER" or id == "STORE" then refVps() end
end

local function setOpen(v: boolean)
	if not v and not hasBuild() then gateMsg(); v = true; tab("MYPLAYER") end
	open = v; root.Visible = v; pHud.Visible = not v
	for _, n in ipairs({ "StageVignette", "TopShade", "BottomShade" }) do
		local f = gui:FindFirstChild(n)
		if f and f:IsA("Frame") then f.Visible = v end
	end
	Stage.setShowcaseCamera(v)
	if v then refVps() end
end

plr:GetAttributeChangedSignal("HasGridironBuild"):Connect(function()
	syncCard()
	if hasBuild() then toast("Build confirmed — Play unlocked!", "#22C55E") end
end)
plr:GetAttributeChangedSignal("ProfileLoaded"):Connect(function() syncCard() end)

for k in pairs(TABS) do
	local b = nav:FindFirstChild("Tab_" .. k)
	if b and b:IsA("TextButton") then b.MouseButton1Click:Connect(function() tab(k) end) end
end
pChip.MouseButton1Click:Connect(function() tab("MYPLAYER") end)
backB.MouseButton1Click:Connect(function() tab("HOME") end)

Stage.bindCardHovers(grid)

for n, t in pairs({ PlayNowCard = "PLAY", MyPlayerCard = "MYPLAYER", StoreCard = "STORE", SeasonPassCard = "SEASON" }) do
	local btn = w(grid, n) :: TextButton
	btn.MouseButton1Click:Connect(function() tab(t) end)
end
local playCta = w(w(grid, "PlayNowCard"), "ActionBtn") :: TextButton
playCta.MouseButton1Click:Connect(function()
	if not hasBuild() then tab("PLAY"); return end
	Remotes.playNow("Park"); setOpen(false); toast("Entering Gridiron Park — press M for Hub.", "#22C55E")
end)
local swBtn = w(ac, "SwitchBtn") :: TextButton
swBtn.MouseButton1Click:Connect(function() tab("MYPLAYER") end)

Stage.bindDragOrbit(pVp, function(d) pYaw += d; Stage.refreshViewport(pVp, pYaw) end)
Stage.bindDragOrbit(sVp, function(d) sYaw += d; Stage.refreshViewport(sVp, sYaw) end)
local refRigBtn = w(w(stoV, "PreviewCard"), "RefreshRigBtn") :: TextButton
refRigBtn.MouseButton1Click:Connect(function() refVps(); toast("Refreshed previews from StarterCharacter.", "#3B82F6") end)

Creator.mount(creV, function(b) syncCard(b) end, function(sv)
	if sv then
		syncCard(sv)
		toast(hasBuild() and ("Saved " .. sv.pos .. " " .. sv.style .. " — Ready to Play!") or "Build submitted — waiting for server confirmation.", hasBuild() and "#22C55E" or "#FACC15")
	end
	tab("HOME")
end)

local hudToggle = w(pHud, "HubToggleBtn") :: TextButton
hudToggle.MouseButton1Click:Connect(function() setOpen(true); tab("HOME") end)
local hudProf = w(pHud, "MyProfileCard") :: TextButton
hudProf.MouseButton1Click:Connect(function() setOpen(true); tab("MYPLAYER") end)
UIS.InputBegan:Connect(function(i, g) if not g and i.KeyCode == Enum.KeyCode.M then setOpen(not open) end end)

StoreL.mount({ storeView = stoV, Remotes = Remotes, toast = toast, refreshViewports = refVps })
RepM.mount({ gui = gui, Remotes = Remotes, toast = toast })
Match.mount({ playView = playV, queueBanner = qBan, Remotes = Remotes, toast = toast, setMenuOpen = setOpen })

syncCard(); setOpen(true); tab("HOME")
]=]

local ctrl = Instance.new("LocalScript"); ctrl.Name = "GridironUIController"; ctrl.Source = src; ctrl.Parent = gui
print("[f17_hub 08] Patched GridironUIController (clean Luau syntax, Border toast stroke, ToastHost below views).")
