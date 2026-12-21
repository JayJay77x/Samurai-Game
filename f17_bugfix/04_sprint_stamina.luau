local run = game:GetService("RunService")
if not run:IsEdit() or game.PlaceId ~= 113912396823399 then return end

local StarterPlayer = game:GetService("StarterPlayer")
local sps = StarterPlayer:FindFirstChild("StarterPlayerScripts")
if not sps then return end

local source = [=[
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local SPRINT_SPD = 24
local DRAIN, REGEN, DELAY = 28, 22, 0.35
local SEGS, SPAN = 36, 216
local C_CYAN = Color3.fromRGB(0, 188, 245)
local C_AMBER = Color3.fromRGB(245, 158, 11)
local C_RED = Color3.fromRGB(239, 68, 68)
local C_TRACK = Color3.fromRGB(16, 20, 26)

local function circle(parent, sz, col, tr, z)
	local f = Instance.new("Frame")
	f.Size = UDim2.fromOffset(sz, sz)
	f.Position = UDim2.fromScale(0.5, 0.5)
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.BackgroundColor3 = col
	f.BackgroundTransparency = tr
	f.BorderSizePixel = 0
	f.ZIndex = z
	f.Parent = parent
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = f
	return f
end

local function buildRing()
	local part = Instance.new("Part")
	part.Name = "GridironFootStaminaRing"
	part.Size = Vector3.new(4.8, 0.04, 4.8)
	part.Anchored = true; part.CanCollide = false; part.CanTouch = false; part.CanQuery = false
	part.CastShadow = false; part.Transparency = 1
	part.Parent = workspace

	local sg = Instance.new("SurfaceGui")
	sg.Name = "StaminaRingGui"; sg.Face = Enum.NormalId.Top
	sg.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	sg.CanvasSize = Vector2.new(512, 512)
	sg.LightInfluence = 0.2; sg.Brightness = 1; sg.ClipsDescendants = true
	sg.Parent = part

	local root = Instance.new("Frame")
	root.Size = UDim2.fromOffset(512, 512); root.BackgroundTransparency = 1; root.Parent = sg

	circle(root, 492, Color3.fromRGB(8, 10, 14), 0.04, 1)

	local segs = {}
	local step = SPAN / SEGS
	for i = 1, SEGS do
		local deg = 90 + (SPAN * 0.5) - (i - 0.5) * step
		local rad = math.rad(deg)
		local s = Instance.new("Frame")
		s.Size = UDim2.fromOffset(26, 46)
		s.Position = UDim2.fromOffset(256 + math.cos(rad) * 209, 256 + math.sin(rad) * 209)
		s.AnchorPoint = Vector2.new(0.5, 0.5)
		s.Rotation = deg - 90
		s.BackgroundColor3 = C_CYAN; s.BorderSizePixel = 0; s.ZIndex = 3
		s.Parent = root
		segs[i] = s
	end

	circle(root, 368, Color3.fromRGB(8, 10, 14), 0.04, 4)
	local innerGlow = circle(root, 344, C_CYAN, 0.16, 5)

	local letters = { "S", "T", "A", "M", "I", "N", "A" }
	for idx, ch in ipairs(letters) do
		local off = (idx - 4) * 9.5
		local rad = math.rad(90 - off)
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromOffset(34, 34)
		lbl.Position = UDim2.fromOffset(256 + math.cos(rad) * 209, 256 + math.sin(rad) * 209)
		lbl.AnchorPoint = Vector2.new(0.5, 0.5); lbl.Rotation = -off
		lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextSize = 27
		lbl.TextColor3 = Color3.fromRGB(8, 12, 18); lbl.Text = ch; lbl.ZIndex = 8
		lbl.Parent = root
	end

	return part, segs, innerGlow
end

local ringPart, segs, innerGlow = buildRing()
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function setFilter(char: Model?)
	rayParams.FilterDescendantsInstances = char and { ringPart, char } or { ringPart }
end
player.CharacterAdded:Connect(setFilter)
if player.Character then setFilter(player.Character) end

local stamina, lastDrain, exhausted = 100, 0, false
local held = {}
local boostHumanoid, baseSpeed
local function restoreSpeed()
	if boostHumanoid and boostHumanoid.WalkSpeed == SPRINT_SPD then
		boostHumanoid.WalkSpeed = baseSpeed
	end
	boostHumanoid, baseSpeed = nil, nil
end

UIS.InputBegan:Connect(function(input, processed)
	local key = input.KeyCode
	if not processed and not UIS:GetFocusedTextBox() and (key == Enum.KeyCode.Q or key == Enum.KeyCode.ButtonL2) then
		held[input.KeyCode] = input.UserInputType
	end
end)
UIS.InputEnded:Connect(function(input)
	held[input.KeyCode] = nil
end)
UIS.GamepadDisconnected:Connect(function(gamepad)
	if held[Enum.KeyCode.ButtonL2] == gamepad then held[Enum.KeyCode.ButtonL2] = nil end
end)
UIS.WindowFocusReleased:Connect(function()
	table.clear(held)
	player:SetAttribute("MobileSprint", false)
end)

local function menuVisible()
	local pg = player:FindFirstChildOfClass("PlayerGui")
	local gui = pg and pg:FindFirstChild("GridironUI")
	local root = gui and gui:FindFirstChild("Root")
	return gui and gui:IsA("ScreenGui") and gui.Enabled and root and root:IsA("GuiObject") and root.Visible
end

local function updateAttributes(sprinting)
	player:SetAttribute("Stamina", math.round(stamina))
	player:SetAttribute("IsSprinting", sprinting)
end

local function reset()
	restoreSpeed()
	table.clear(held)
	stamina, lastDrain, exhausted = 100, 0, false
	player:SetAttribute("MobileSprint", false)
	updateAttributes(false)
end
player.CharacterRemoving:Connect(reset)

RunService.RenderStepped:Connect(function(dt)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then
		restoreSpeed()
		updateAttributes(false)
		ringPart.CFrame = CFrame.new(0, -500, 0)
		return
	end

	local blocked = menuVisible() or UIS:GetFocusedTextBox()
	if blocked then
		table.clear(held)
		if player:GetAttribute("MobileSprint") == true then player:SetAttribute("MobileSprint", false) end
	end
	local want = not blocked and (next(held) ~= nil or player:GetAttribute("MobileSprint") == true)
	local sprinting = want and not exhausted and hum.WalkSpeed > 0 and hum.MoveDirection.Magnitude > 0.05
	if boostHumanoid and boostHumanoid ~= hum then restoreSpeed() end
	if sprinting then
		stamina = math.max(0, stamina - DRAIN * dt)
		lastDrain = os.clock()
		exhausted = stamina == 0
		if not exhausted and hum.WalkSpeed < SPRINT_SPD then
			boostHumanoid, baseSpeed = hum, hum.WalkSpeed
			hum.WalkSpeed = SPRINT_SPD
		end
	else
		if os.clock() - lastDrain >= DELAY then stamina = math.min(100, stamina + REGEN * dt) end
		if not want and stamina >= 1.5 then exhausted = false end
	end
	if not sprinting or exhausted then restoreSpeed() end
	updateAttributes(sprinting and not exhausted)

	local ratio = stamina / 100
	local col = if ratio > 0.35 then C_CYAN elseif ratio > 0.15 then C_AMBER else C_RED
	local lit = math.round(ratio * SEGS)
	for i = 1, SEGS do segs[i].BackgroundColor3 = (i <= lit) and col or C_TRACK end
	innerGlow.BackgroundColor3 = col

	local pos = hrp.Position
	local hit = workspace:Raycast(pos, Vector3.new(0, -18, 0), rayParams)
	local gy = hit and (hit.Position.Y + 0.04) or (pos.Y - hum.HipHeight - (hrp.Size.Y * 0.5) + 0.04)
	local cam = workspace.CurrentCamera
	local look = cam and cam.CFrame.LookVector or hrp.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	flat = (flat.Magnitude < 0.01) and Vector3.new(0, 0, -1) or flat.Unit
	local o = Vector3.new(pos.X, gy, pos.Z)
	ringPart.CFrame = CFrame.lookAt(o, o + flat)
end)
]=]
local ls = sps:FindFirstChild("GridironFootIndicator")
if ls and not ls:IsA("LocalScript") then return end
if not ls then
	ls = Instance.new("LocalScript")
	ls.Name = "GridironFootIndicator"
end
if ls.Source ~= source then ls.Source = source end
ls.Parent = sps
local stale = sps:FindFirstChild("GridironStaminaRing")
if stale and stale:IsA("LocalScript") then stale:Destroy() end

local gui = game:GetService("StarterGui"):FindFirstChild("GridironUI")
local root = gui and gui:FindFirstChild("Root")
local views = root and root:FindFirstChild("Views")
local settings = views and views:FindFirstChild("SettingsView")
local controls = settings and settings:FindFirstChild("ControlsCard")
for _, item in controls and controls:GetDescendants() or {} do
	if item:IsA("TextLabel") and item.Text == "SHIFT / LT" then item.Text = "Q / LT" end
end
print("[GridironFix] Installed Q / LT / touch sprint stamina.")
