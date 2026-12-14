-- f17_gameplay/03_foot_stamina_ring.luau
-- Edit-mode idempotent chunk (<8KB): replaces the bright cyan star indicator with a crisp
-- circular STAMINA arc ring under the player's feet (SurfaceGui, zero PointLight glare,
-- curved "STAMINA" text, live Q/mobile sprint stamina).

local StarterPlayer = game:GetService("StarterPlayer")
local sps = StarterPlayer:FindFirstChildOfClass("StarterPlayerScripts")
assert(sps, "StarterPlayerScripts missing")

for _, name in ipairs({ "GridironFootIndicator", "GridironStaminaRing" }) do
	local old = sps:FindFirstChild(name)
	if old then old:Destroy() end
end
local staleWs = workspace:FindFirstChild("GridironFootStarIndicator")
if staleWs then staleWs:Destroy() end

local ls = Instance.new("LocalScript")
ls.Name = "GridironFootIndicator"
ls.Source = [=[
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local NORMAL_SPD, SPRINT_SPD = 16, 24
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
	circle(root, 224, Color3.fromRGB(18, 42, 46), 0.45, 6)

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

local stamina, lastDrain, keySprint = 100, 0, false
UIS.InputBegan:Connect(function(inp, gpe) if not gpe and inp.KeyCode == Enum.KeyCode.Q then keySprint = true end end)
UIS.InputEnded:Connect(function(inp) if inp.KeyCode == Enum.KeyCode.Q then keySprint = false end end)

RunService.RenderStepped:Connect(function(dt)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then
		ringPart.CFrame = CFrame.new(0, -500, 0)
		return
	end

	local want = keySprint or (player:GetAttribute("MobileSprint") == true)
	local sprinting = want and hum.MoveDirection.Magnitude > 0.05 and stamina > 1.5
	if sprinting then
		stamina = math.max(0, stamina - DRAIN * dt)
		lastDrain = os.clock()
		if hum.WalkSpeed < SPRINT_SPD then hum.WalkSpeed = SPRINT_SPD end
	else
		if hum.WalkSpeed > NORMAL_SPD and hum.WalkSpeed <= SPRINT_SPD + 0.5 then hum.WalkSpeed = NORMAL_SPD end
		if os.clock() - lastDrain >= DELAY then stamina = math.min(100, stamina + REGEN * dt) end
	end

	player:SetAttribute("Stamina", math.round(stamina))
	player:SetAttribute("IsSprinting", sprinting)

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
ls.Parent = sps

print("[f17_gameplay 03] Installed circular STAMINA foot ring + live sprint stamina.")
