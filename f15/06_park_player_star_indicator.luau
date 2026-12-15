-- Gridiron Park Upgrade — Chunk 06: Glowing Cyan Star-Circle Foot Indicator + Verification
-- Installs LocalScript "GridironFootIndicator" in StarterPlayer.StarterPlayerScripts
-- Renders a glowing electric-cyan 5-point star inside a glowing cyan ring with a forward
-- directional chevron (>) under the local player's feet, raycast-grounded on RenderStepped.

local CollectionService = game:GetService("CollectionService")
local StarterPlayer = game:GetService("StarterPlayer")
local StarterGui = game:GetService("StarterGui")
local PARK_TAG = "GridironPark"

local function tag(inst)
	CollectionService:AddTag(inst, PARK_TAG)
	return inst
end

local sps = StarterPlayer:FindFirstChildOfClass("StarterPlayerScripts")
assert(sps, "StarterPlayerScripts missing")

local old = sps:FindFirstChild("GridironFootIndicator")
if old then
	old:Destroy()
end

local ls = tag(Instance.new("LocalScript"))
ls.Name = "GridironFootIndicator"
ls.Source = [=[
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local CYAN = Color3.fromRGB(32, 224, 255)
local CORE = Color3.fromRGB(208, 250, 255)
local RING_R = 3.25
local RING_SEGS = 24
local STAR_R = 3.65

local function makeNeonPart(parent, name, size, color, trans)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Material = Enum.Material.Neon
	p.Color = color
	p.Transparency = trans or 0
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function createIndicatorModel()
	local model = Instance.new("Model")
	model.Name = "GridironFootStarIndicator"

	local offsets = {}

	local function addPart(name, size, relCF, col, trans)
		local p = makeNeonPart(model, name, size, col, trans)
		table.insert(offsets, { Part = p, Offset = relCF })
		return p
	end

	-- Outer glowing cyan circle ring (24 segments)
	local segLen = (2 * math.pi * RING_R) / RING_SEGS + 0.14
	for i = 0, RING_SEGS - 1 do
		local ang = (i / RING_SEGS) * math.pi * 2
		local rel = CFrame.Angles(0, ang, 0) * CFrame.new(0, 0, -RING_R)
		addPart("Ring_" .. i, Vector3.new(segLen, 0.05, 0.24), rel, CYAN, 0.05)
	end

	-- 5-point glowing star: 5 outer cyan points + 5 crisp inner white-cyan star blades
	-- Point 0 aligns forward (-Z) toward the directional chevron!
	for k = 0, 4 do
		local ang = (k / 5) * math.pi * 2
		local rot = CFrame.Angles(0, ang, 0)
		-- Outer star arm (tapered feel via 2 layered bars)
		addPart("StarBase_" .. k, Vector3.new(1.15, 0.06, STAR_R * 0.62), rot * CFrame.new(0, 0.01, -STAR_R * 0.34), CYAN, 0.08)
		addPart("StarTip_" .. k, Vector3.new(0.52, 0.065, STAR_R * 0.56), rot * CFrame.new(0, 0.015, -STAR_R * 0.68), CYAN, 0.04)
		addPart("StarInner_" .. k, Vector3.new(0.28, 0.07, STAR_R * 0.78), rot * CFrame.new(0, 0.022, -STAR_R * 0.44), CORE, 0.0)
	end

	-- Center star core disc + subtle cyan ground glow
	local hub = addPart("StarHub", Vector3.new(0.065, 2.5, 2.5), CFrame.new(0, 0.012, 0) * CFrame.Angles(0, 0, math.rad(90)), CYAN, 0.1)
	hub.Shape = Enum.PartType.Cylinder
	local pl = Instance.new("PointLight")
	pl.Color = CYAN
	pl.Brightness = 1.6
	pl.Range = 13
	pl.Shadows = false
	pl.Parent = hub

	-- Forward directional chevron (>) right in front of forward star tip (-Z)
	local chevZ = -(STAR_R + 0.85)
	addPart("ChevL", Vector3.new(0.24, 0.07, 1.05), CFrame.new(-0.34, 0.02, chevZ + 0.32) * CFrame.Angles(0, math.rad(-42), 0), CYAN, 0.0)
	addPart("ChevR", Vector3.new(0.24, 0.07, 1.05), CFrame.new(0.34, 0.02, chevZ + 0.32) * CFrame.Angles(0, math.rad(42), 0), CYAN, 0.0)

	model.Parent = workspace
	return model, offsets
end

local indicator, offsets = createIndicatorModel()
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function updateFilter(char)
	local list = { indicator }
	if char then
		table.insert(list, char)
	end
	rayParams.FilterDescendantsInstances = list
end

player.CharacterAdded:Connect(updateFilter)
if player.Character then
	updateFilter(player.Character)
end

RunService.RenderStepped:Connect(function()
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then
		return
	end

	local pos = hrp.Position
	local hit = workspace:Raycast(pos, Vector3.new(0, -18, 0), rayParams)
	local groundY = hit and (hit.Position.Y + 0.07) or (pos.Y - hum.HipHeight - (hrp.Size.Y * 0.5) + 0.07)

	-- Align forward (-Z) with character's horizontal look vector
	local look = hrp.CFrame.LookVector
	local flatLook = Vector3.new(look.X, 0, look.Z)
	if flatLook.Magnitude < 0.01 then
		flatLook = Vector3.new(0, 0, -1)
	else
		flatLook = flatLook.Unit
	end

	local baseCF = CFrame.lookAt(Vector3.new(pos.X, groundY, pos.Z), Vector3.new(pos.X, groundY, pos.Z) + flatLook)
	for _, entry in ipairs(offsets) do
		entry.Part.CFrame = baseCF * entry.Offset
	end
end)
]=]
ls.Parent = sps

-- Verification summary
local parkParts = 0
local parkRoot = workspace:FindFirstChild("Map") and workspace.Map:FindFirstChild("Park")
if parkRoot then
	for _, d in ipairs(parkRoot:GetDescendants()) do
		if d:IsA("BasePart") then
			parkParts += 1
		end
	end
end

local uiIntact = StarterGui:FindFirstChild("GridironUI") ~= nil
local stageIntact = workspace:FindFirstChild("GridironShowcaseStage") ~= nil
print(string.format("[GridironPark 06] Installed GridironFootIndicator LocalScript. Park BaseParts=%d | GridironUI intact=%s | GridironShowcaseStage intact=%s",
	parkParts, tostring(uiIntact), tostring(stageIntact)))
