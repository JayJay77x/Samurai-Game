-- f17_gameplay/04b_match_hud_controller.luau
-- Edit-mode idempotent chunk (<8KB): installs MatchHUDController (LocalScript) inside
-- StarterGui.GridironMatchHUD to wire live broadcast scoreboard, keybinds, and mobile touch controls.

local StarterGui = game:GetService("StarterGui")
local gui = StarterGui:WaitForChild("GridironMatchHUD")
local old = gui:FindFirstChild("MatchHUDController")
if old then old:Destroy() end

local ctrl = Instance.new("LocalScript")
ctrl.Name = "MatchHUDController"
ctrl.Source = [=[
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local gui = script.Parent
local sb = gui:WaitForChild("TopScoreboard") :: Frame
local sbScale = sb:WaitForChild("ResponsiveScale") :: UIScale
local kb = gui:WaitForChild("KeybindBar") :: Frame
local mob = gui:WaitForChild("MobileControls") :: Frame

local homeWing = sb:WaitForChild("HomeWing")
local awayWing = sb:WaitForChild("AwayWing")
local centerBox = sb:WaitForChild("CenterBox")
local clockLbl = centerBox:WaitForChild("ClockBg"):WaitForChild("GameClock") :: TextLabel
local qtrLbl = centerBox:WaitForChild("QuarterLabel") :: TextLabel
local homeScoreLbl = homeWing:WaitForChild("Score") :: TextLabel
local awayScoreLbl = awayWing:WaitForChild("Score") :: TextLabel
local homeRecLbl = homeWing:WaitForChild("Record") :: TextLabel

local isTouch = UIS.TouchEnabled and not UIS.KeyboardEnabled
kb.Visible = not isTouch
mob.Visible = isTouch

local function updateScale()
	local cam = workspace.CurrentCamera
	if not cam then return end
	sbScale.Scale = math.clamp(cam.ViewportSize.X / 820, 0.54, 1.0)
end
updateScale()
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

local function fmtClock(sec: number): string
	local s = math.max(0, math.floor(sec))
	return string.format("%02d:%02d", math.floor(s / 60), s % 60)
end

local function refreshScoreboard()
	local phase = tostring(workspace:GetAttribute("MatchPhase") or ReplicatedStorage:GetAttribute("MatchPhase") or "")
	local active = phase ~= "" and phase ~= "Ended" and phase ~= "Idle"
	sb.Visible = active
	homeScoreLbl.Text = tostring(math.floor(tonumber(workspace:GetAttribute("HomeScore")) or 0))
	awayScoreLbl.Text = tostring(math.floor(tonumber(workspace:GetAttribute("AwayScore")) or 0))
	local rem = tonumber(workspace:GetAttribute("TimeRemaining") or workspace:GetAttribute("Clock")) or 120
	clockLbl.Text = fmtClock(rem)
	qtrLbl.Text = string.upper(tostring(workspace:GetAttribute("Mode") or "1ST QUARTER"))
	local w = math.floor(tonumber(player:GetAttribute("Wins")) or 0)
	local l = math.floor(tonumber(player:GetAttribute("Losses")) or 0)
	homeRecLbl.Text = string.format("%d-%d", w, l)
end

for _, attr in ipairs({ "MatchPhase", "HomeScore", "AwayScore", "Clock", "TimeRemaining", "Mode" }) do
	workspace:GetAttributeChangedSignal(attr):Connect(refreshScoreboard)
end
player:GetAttributeChangedSignal("Wins"):Connect(refreshScoreboard)
player:GetAttributeChangedSignal("Losses"):Connect(refreshScoreboard)
refreshScoreboard()

local sprintCap = kb:FindFirstChild("BindSprint") and kb.BindSprint:FindFirstChild("KeyCap") :: TextLabel?
player:GetAttributeChangedSignal("IsSprinting"):Connect(function()
	if sprintCap then
		local on = player:GetAttribute("IsSprinting") == true
		sprintCap.BackgroundColor3 = on and Color3.fromHex("#00BCF5") or Color3.fromHex("#F8FAFC")
	end
end)

local prevCamType, prevCamCF = nil, nil
local function restoreGameplayCamera()
	local cam = workspace.CurrentCamera
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if cam then
		if cam.CameraType == Enum.CameraType.Scriptable then
			prevCamType, prevCamCF = cam.CameraType, cam.CFrame
		end
		cam.CameraType = Enum.CameraType.Custom
		if hum then cam.CameraSubject = hum end
	end
end

local hookedUi: Instance? = nil
local hookedRoot: Instance? = nil
local function syncHudVisibility()
	local pg = player:FindFirstChildOfClass("PlayerGui")
	local mainUi = pg and pg:FindFirstChild("GridironUI")
	if not (mainUi and mainUi:IsA("ScreenGui")) then
		gui.Enabled = false
		return
	end
	if hookedUi ~= mainUi then
		hookedUi = mainUi
		mainUi:GetPropertyChangedSignal("Enabled"):Connect(syncHudVisibility)
		mainUi.ChildAdded:Connect(function(ch)
			if ch.Name == "Root" then syncHudVisibility() end
		end)
	end
	local root = mainUi:FindFirstChild("Root")
	if root and root:IsA("GuiObject") and hookedRoot ~= root then
		hookedRoot = root
		root:GetPropertyChangedSignal("Visible"):Connect(syncHudVisibility)
	end
	local menuVisible = mainUi.Enabled and ((not root) or (root:IsA("GuiObject") and root.Visible))
	gui.Enabled = not menuVisible
end

local pgInit = player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 5)
if pgInit then
	pgInit.ChildAdded:Connect(function(ch)
		if ch.Name == "GridironUI" then syncHudVisibility() end
	end)
end
syncHudVisibility()

local function toggleMenu()
	local pg = player:FindFirstChildOfClass("PlayerGui")
	local mainUi = pg and pg:FindFirstChild("GridironUI")
	local root = mainUi and mainUi:FindFirstChild("Root")
	local ph = mainUi and mainUi:FindFirstChild("ParkHUD")
	if root and root:IsA("GuiObject") then
		root.Visible = not root.Visible
		if ph and ph:IsA("GuiObject") then ph.Visible = not root.Visible end
		if not root.Visible then
			restoreGameplayCamera()
		elseif prevCamType == Enum.CameraType.Scriptable and workspace.CurrentCamera then
			workspace.CurrentCamera.CameraType = prevCamType
			if prevCamCF then workspace.CurrentCamera.CFrame = prevCamCF end
		end
		syncHudVisibility()
	end
end

local camLocked = false
local camBtn = mob:WaitForChild("CamBtn") :: TextButton
local function applyCamLock()
	if not isTouch then
		UIS.MouseBehavior = camLocked and Enum.MouseBehavior.LockCenter or Enum.MouseBehavior.Default
	end
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.CameraOffset = camLocked and Vector3.new(1.5, 0.25, 0) or Vector3.zero
	end
	local cap = kb:FindFirstChild("BindCamLock") and kb.BindCamLock:FindFirstChild("KeyCap") :: TextLabel?
	if cap then cap.BackgroundColor3 = camLocked and Color3.fromHex("#FACC15") or Color3.fromHex("#F8FAFC") end
	local st = camBtn:FindFirstChildOfClass("UIStroke")
	if st then st.Color = camLocked and Color3.fromHex("#FACC15") or Color3.fromHex("#94A3B8") end
end

local function toggleCamLock()
	camLocked = not camLocked
	applyCamLock()
end
player.CharacterAdded:Connect(function() task.defer(applyCamLock) end)

local function fireCatch()
	local r = ReplicatedStorage:FindFirstChild("MatchAction", true)
	if r and r:IsA("RemoteEvent") then r:FireServer("carry") end
end

UIS.InputBegan:Connect(function(inp, gpe)
	if gpe then return end
	if inp.KeyCode == Enum.KeyCode.Tab then toggleMenu()
	elseif inp.KeyCode == Enum.KeyCode.LeftShift then toggleCamLock()
	elseif inp.UserInputType == Enum.UserInputType.MouseButton1 then fireCatch() end
end)

local spBtn = mob:WaitForChild("SprintBtn") :: TextButton
spBtn.InputBegan:Connect(function() player:SetAttribute("MobileSprint", true) end)
spBtn.InputEnded:Connect(function() player:SetAttribute("MobileSprint", false) end)
;(mob:WaitForChild("CatchBtn") :: TextButton).MouseButton1Click:Connect(fireCatch)
camBtn.MouseButton1Click:Connect(toggleCamLock)
;(mob:WaitForChild("MenuBtn") :: TextButton).MouseButton1Click:Connect(toggleMenu)
]=]
ctrl.Parent = gui

print("[f17_gameplay 04b] Installed MatchHUDController.")
