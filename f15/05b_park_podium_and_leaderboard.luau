-- Gridiron Park Upgrade — Chunk 05b: Human-Scale Season Pass Podium, Starter Pack, Leaderboard & Benches
-- Golden SEASON PASS podium (2.1 studs tall), GD STARTER PACK / DAILY SPIN booth,
-- TOP 50 Leaderboard monolith & human-scale wooden plaza benches (seat at 1.8 studs).

local CollectionService = game:GetService("CollectionService")
local PARK_TAG = "GridironPark"
local PY = 0.32

local function tag(inst)
	CollectionService:AddTag(inst, PARK_TAG)
	return inst
end

local mapFolder = workspace:FindFirstChild("Map")
local parkRoot = mapFolder and mapFolder:FindFirstChild("Park")
assert(parkRoot, "Run Chunk 01 first")
local plaza = parkRoot:FindFirstChild("BoardwalkPlaza") or tag(Instance.new("Folder"))
plaza.Name = "BoardwalkPlaza"
plaza.Parent = parkRoot

local function part(parent, name, size, cf, col, mat, opts)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Anchored = name, size, cf, true
	p.Color, p.Material = col, mat
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if opts then for k, v in pairs(opts) do p[k] = v end end
	p.Parent = parent
	return tag(p)
end

local function box(parent, name, x0, x1, y0, y1, z0, z1, col, mat, opts)
	return part(parent, name, Vector3.new(x1 - x0, y1 - y0, z1 - z0),
		CFrame.new((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), col, mat, opts)
end

local function addBillboard(parent, offset, title, sub, col)
	local bb = tag(Instance.new("BillboardGui"))
	bb.Size, bb.StudsOffset, bb.MaxDistance, bb.AlwaysOnTop = UDim2.fromOffset(210, 58), offset, 150, false
	bb.Parent = parent
	local t1 = tag(Instance.new("TextLabel"))
	t1.Size, t1.BackgroundTransparency = UDim2.fromScale(1, 0.62), 1
	t1.Font, t1.TextScaled, t1.TextColor3, t1.TextStrokeTransparency, t1.Text = Enum.Font.GothamBlack, true, col, 0.1, title
	t1.Parent = bb
	local t2 = tag(Instance.new("TextLabel"))
	t2.Size, t2.Position, t2.BackgroundTransparency = UDim2.fromScale(1, 0.36), UDim2.fromScale(0, 0.64), 1
	t2.Font, t2.TextScaled, t2.TextColor3, t2.TextStrokeTransparency, t2.Text = Enum.Font.GothamBold, true, Color3.fromRGB(240, 242, 246), 0.25, sub
	t2.Parent = bb
end

local function addPrompt(p, action, obj)
	local pp = tag(Instance.new("ProximityPrompt"))
	pp.ActionText, pp.ObjectText, pp.MaxActivationDistance, pp.RequiresLineOfSight = action, obj, 18, false
	pp.Parent = p
end

-- 1. Human-Scale Glowing Golden SEASON PASS Podium (x = -148, z = 486)
local pod = tag(Instance.new("Model"))
pod.Name, pod.Parent = "SeasonPassPodium", plaza
local px, pz = -148, 486
part(pod, "Tier1", Vector3.new(0.8, 10.2, 10.2), CFrame.new(px, PY + 0.4, pz) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(24, 26, 32), Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })
part(pod, "GoldRing1", Vector3.new(0.28, 10.6, 10.6), CFrame.new(px, PY + 0.85, pz) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(255, 198, 44), Enum.Material.Neon, { Shape = Enum.PartType.Cylinder, CastShadow = false })
part(pod, "Tier2", Vector3.new(0.8, 7.8, 7.8), CFrame.new(px, PY + 1.35, pz) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(28, 30, 38), Enum.Material.Metal, { Shape = Enum.PartType.Cylinder })
local topDisc = part(pod, "GoldTop", Vector3.new(0.32, 6.4, 6.4), CFrame.new(px, PY + 1.9, pz) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(255, 206, 58), Enum.Material.Neon, { Shape = Enum.PartType.Cylinder, CastShadow = false })
local podLight = tag(Instance.new("PointLight"))
podLight.Color, podLight.Brightness, podLight.Range, podLight.Shadows = Color3.fromRGB(255, 196, 72), 3.2, 32, false
podLight.Parent = topDisc
addBillboard(topDisc, Vector3.new(0, 8.5, 0), "SEASON PASS", "GD PRO PASS  |  STREET PLAYER", Color3.fromRGB(255, 212, 62))
addPrompt(topDisc, "View Season Pass", "Season Pass")

-- 2. GD STARTER PACK / DAILY SPIN Booth (x = -268, z = 486)
local promo = tag(Instance.new("Model"))
promo.Name, promo.Parent = "StarterPackBooth", plaza
local pTable = box(promo, "DisplayTable", -273, -263, PY, 3.0, 483.5, 488.5, Color3.fromRGB(132, 84, 44), Enum.Material.WoodPlanks)
local pGlow = box(promo, "PrizeCrate", -270, -266, 3.0, 5.4, 484.8, 487.2, Color3.fromRGB(255, 184, 56), Enum.Material.Neon, { CastShadow = false })
local prL = tag(Instance.new("PointLight"))
prL.Color, prL.Brightness, prL.Range, prL.Shadows = Color3.fromRGB(255, 174, 62), 2.4, 26, false
prL.Parent = pGlow
addBillboard(pGlow, Vector3.new(0, 5.2, 0), "GD STARTER PACK", "DAILY SPIN  |  PARK REWARDS", Color3.fromRGB(255, 198, 68))
addPrompt(pTable, "Open Starter Pack", "GD Starter Pack")

-- 3. TOP 50 Leaderboard Monolith (x = -356, z = 484, 15 studs tall)
local lb = part(plaza, "Top50Leaderboard", Vector3.new(13, 15, 1.6),
	CFrame.new(-356, 7.8, 484) * CFrame.Angles(0, math.rad(28), 0),
	Color3.fromRGB(14, 16, 22), Enum.Material.SmoothPlastic)
local sg = tag(Instance.new("SurfaceGui"))
sg.Face, sg.LightInfluence, sg.Parent = Enum.NormalId.Front, 0, lb
local lbl = tag(Instance.new("TextLabel"))
lbl.Size, lbl.BackgroundTransparency = UDim2.fromScale(1, 1), 0.1
lbl.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
lbl.Font, lbl.TextScaled, lbl.TextColor3 = Enum.Font.GothamBlack, true, Color3.fromRGB(82, 234, 255)
lbl.Text = "TOP 50  •  GRIDIRON PARK\n1. GD_MVP      1840\n2. COAST_QB    1790\n3. SUNSET_WR   1745\n4. HARBOR_DB   1710"
lbl.Parent = sg

-- 4. Human-Scale Wooden Park Benches (6.8 wide x 2.0 deep, seat at 1.8, backrest at 3.4)
for _, bx in ipairs({ -296, -206, -98, 122, 248 }) do
	box(plaza, "BenchSeat_" .. bx, bx - 3.4, bx + 3.4, PY + 1.5, PY + 1.9, 502.5, 504.5, Color3.fromRGB(128, 84, 48), Enum.Material.WoodPlanks)
	box(plaza, "BenchBack_" .. bx, bx - 3.4, bx + 3.4, PY + 2.2, PY + 3.4, 502.3, 502.7, Color3.fromRGB(128, 84, 48), Enum.Material.WoodPlanks)
	box(plaza, "BenchLegL_" .. bx, bx - 3.0, bx - 2.5, PY, PY + 1.5, 502.6, 504.4, Color3.fromRGB(34, 36, 42), Enum.Material.Metal)
	box(plaza, "BenchLegR_" .. bx, bx + 2.5, bx + 3.0, PY, PY + 1.5, 502.6, 504.4, Color3.fromRGB(34, 36, 42), Enum.Material.Metal)
end

print("[GridironPark 05b] Built human-scale SEASON PASS podium, Starter Pack booth, TOP 50 Leaderboard & benches.")
