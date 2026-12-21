-- Edit-mode chunk 08: Installs GridironShowcaseCamera in StarterPlayerScripts.

local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")

if (game.PlaceId ~= 113912396823399 and game.PlaceId ~= 0) or RunService:IsRunning() then
	warn("[GridironBackdrop][08] Run in Studio Edit mode on Gridiron (PlaceId 113912396823399) only.")
	return
end

local sps = StarterPlayer:FindFirstChild("StarterPlayerScripts")
if not sps then
	sps = Instance.new("StarterPlayerScripts")
	sps.Parent = StarterPlayer
end

local old = sps:FindFirstChild("GridironShowcaseCamera")
if old then
	old:Destroy()
end

local clientScript = Instance.new("LocalScript")
clientScript.Name = "GridironShowcaseCamera"
clientScript.Source = [[
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local rsShow = ReplicatedStorage:WaitForChild("GridironShowcase", 10)
if not rsShow then return end

local stage = workspace:WaitForChild("GridironShowcaseStage", 10)
if not stage then return end

local markers = stage:WaitForChild("CameraMarkers", 5)
local standPoint = stage:FindFirstChild("RigStandPoint")
local ORIGIN = Vector3.new(
	stage:GetAttribute("OriginX") or 0,
	stage:GetAttribute("OriginY") or 220,
	stage:GetAttribute("OriginZ") or 4000
)

local currentMode = "Home"
local active = true
local homeYaw = math.rad(-8)
local yawOffset = homeYaw
local yawVel = 0
local dragging = false
local lastX = 0
local curCF = nil
local orbitYaw = 0
local curFOV = 40
local nightApplied = true

local function setNightLighting(on)
	if nightApplied == on then return end
	nightApplied = on
	local orig = rsShow:FindFirstChild("OriginalLighting")
	local atmo = Lighting:FindFirstChild("GridironNightAtmosphere")
	local bloom = Lighting:FindFirstChild("GridironNightBloom")
	local cc = Lighting:FindFirstChild("GridironNightColor")
	if on then
		Lighting.ClockTime = 21.85
		Lighting.Brightness = 1.65
		Lighting.Ambient = Color3.fromRGB(22, 26, 38)
		Lighting.OutdoorAmbient = Color3.fromRGB(30, 36, 52)
		if atmo then atmo.Density = 0.30 end
		if bloom then bloom.Enabled = true end
		if cc then cc.Enabled = true end
	elseif orig then
		Lighting.ClockTime = orig:GetAttribute("ClockTime") or 14
		Lighting.Brightness = orig:GetAttribute("Brightness") or 2
		Lighting.Ambient = orig:GetAttribute("Ambient") or Color3.fromRGB(70, 70, 70)
		Lighting.OutdoorAmbient = orig:GetAttribute("OutdoorAmbient") or Color3.fromRGB(100, 100, 100)
		if atmo then atmo.Density = 0 end
		if bloom then bloom.Enabled = false end
		if cc then cc.Enabled = false end
	end
end

local function groundRig(rig)
	if not rig then return end
	local basePos = standPoint and standPoint.Position or ORIGIN
	rig:PivotTo(CFrame.new(basePos + Vector3.new(0, 3, 0)) * CFrame.Angles(0, yawOffset, 0))
	local bcf, bsize = rig:GetBoundingBox()
	local dy = (ORIGIN.Y + 0.02) - (bcf.Position.Y - bsize.Y * 0.5)
	rig:PivotTo(rig:GetPivot() + Vector3.new(0, dy, 0))
	rig:SetAttribute("BasePivotY", rig:GetPivot().Position.Y)
end

local function syncShowcaseRig(sourceModel)
	local src = sourceModel or player.Character or workspace:FindFirstChild("football player rig 2")
	if not src then return end
	local oldRig = stage:FindFirstChild("ShowcaseRig")
	if oldRig and oldRig:GetAttribute("Rig2Showcase") then return end
	if oldRig then oldRig:Destroy() end
	local prevArch = src.Archivable
	src.Archivable = true
	local clone = src:Clone()
	src.Archivable = prevArch
	if not clone then return end
	clone.Name = "ShowcaseRig"
	for _, d in ipairs(clone:GetDescendants()) do
		if d:IsA("BaseScript") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
		end
	end
	local hum = clone:FindFirstChildOfClass("Humanoid")
	if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
	clone.Parent = stage
	groundRig(clone)
end

local function getMarker(mode)
	if not markers then return nil end
	return markers:FindFirstChild("Cam_" .. mode) or markers:FindFirstChild("Cam_Home")
end

local function applyMode(mode)
	if mode == "Off" or mode == "Gameplay" then
		currentMode = "Off"
		active = false
		setNightLighting(false)
		local cam = workspace.CurrentCamera
		if cam then
			cam.CameraType = Enum.CameraType.Custom
			cam.FieldOfView = 70
		end
		return
	end
	currentMode = mode
	active = true
	setNightLighting(true)
	if mode == "Home" then
		yawOffset = homeYaw
		yawVel = 0
	end
end

rsShow.SetMode.Event:Connect(applyMode)
rsShow.RefreshRig.Event:Connect(syncShowcaseRig)

local cosmetics = ReplicatedStorage:FindFirstChild("GridironCosmetics")
if cosmetics and cosmetics:FindFirstChild("EquipCosmetic") then
	cosmetics.EquipCosmetic.OnClientEvent:Connect(function()
		task.delay(0.15, function() syncShowcaseRig() end)
	end)
end
player.CharacterAdded:Connect(function(char)
	task.delay(0.4, function() syncShowcaseRig(char) end)
end)

UserInputService.InputBegan:Connect(function(input, gp)
	if not active or gp then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		lastX = input.Position.X
		yawVel = 0
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if not active or not dragging then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		local dx = input.Position.X - lastX
		lastX = input.Position.X
		yawVel = dx * 0.011
		yawOffset += yawVel
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

local function pollGridironUI()
	local gui = playerGui:FindFirstChild("GridironUI")
	if not gui then return end
	if not gui.Enabled then
		if active then applyMode("Off") end
		return
	end
	for _, child in ipairs(gui:GetChildren()) do
		if child:IsA("Frame") and not child:GetAttribute("KeepOpaque") then
			local n = string.lower(child.Name)
			if n:find("backdrop") or n:find("background") or n == "root" or n == "mainframe" then
				child.BackgroundTransparency = 1
			end
		end
	end
end

local t = 0
RunService.RenderStepped:Connect(function(dt)
	pollGridironUI()
	if not active then return end
	t += dt
	local cam = workspace.CurrentCamera
	local mk = getMarker(currentMode)
	if not cam or not mk then return end

	local rig = stage:FindFirstChild("ShowcaseRig")
	local planted = rig and rig:GetAttribute("Rig2Showcase")
	local basePos = standPoint and standPoint.Position or ORIGIN
	cam.CameraType = Enum.CameraType.Scriptable
	local drift = Vector3.new(math.sin(t * 0.45) * 0.035, math.cos(t * 0.35) * 0.02, 0)
	local targetCF = mk.CFrame * CFrame.new(drift)
	local targetFOV = mk:GetAttribute("FOV") or 40

	local alpha = math.clamp(dt * 7.5, 0, 1)
	curCF = curCF and curCF:Lerp(targetCF, alpha) or targetCF
	curFOV = curFOV + (targetFOV - curFOV) * alpha
	local view = curCF
	if planted then
		orbitYaw += (homeYaw - yawOffset - orbitYaw) * alpha
		local pivot = CFrame.new(basePos)
		view = pivot * CFrame.Angles(0, orbitYaw, 0) * pivot:ToObjectSpace(curCF)
	end
	cam.CFrame = view
	cam.FieldOfView = curFOV

	if not dragging and math.abs(yawVel) > 0.0001 then
		yawOffset += yawVel
		yawVel *= math.clamp(1 - dt * 6, 0, 1)
	end
	if rig and not planted then
		local py = rig:GetAttribute("BasePivotY") or (ORIGIN.Y + 2.8)
		rig:PivotTo(CFrame.new(basePos.X, py, basePos.Z) * CFrame.Angles(0, yawOffset, 0))
	end
end)

applyMode("Home")
]]
clientScript.Parent = sps

print("[GridironBackdrop][08] Installed StarterPlayerScripts.GridironShowcaseCamera.")
