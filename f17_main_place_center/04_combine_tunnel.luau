-- Studio command bar, edit mode. Connect the plaza to the named Park court gates.
local map = assert(workspace:FindFirstChild("Map"), "Run chunk 01")
local plaza = assert(map:FindFirstChild("MainPlaceCenter"), "Run chunk 01")
local park = assert(map:FindFirstChild("Park"), "Install f15 Park")
local courts = assert(park:FindFirstChild("Courts"), "Install the f15 named courts")
local B = require(assert(game:GetService("ServerStorage"):FindFirstChild("GridironPlazaBuilder"), "Run chunk 01"))
local rgb, mat, v3 = Color3.fromRGB, Enum.Material, Vector3.new
local out = B.section(plaza, "CombineTrainingTunnel")
local box, floor = B.box, B.floor
local turf, steel, stripe = rgb(54, 83, 55), rgb(59, 64, 65), rgb(231, 225, 203)
local function tunnel(name, x0, x1, y0, y1, z0, z1, color, material, solid)
	return box(out, name, x0, x1, floor+y0, floor+y1, z0, z1, color, material, solid)
end

tunnel("TurfRunway", -11, 11, -1.68, 0, 208, 240, turf, mat.Grass, true)
for _, x in ipairs({-9, 9}) do
	tunnel("Sideline", x-0.12, x+0.12, 0, 0.018, 208.1, 239.9, stripe, mat.SmoothPlastic, false)
end
for z = 209, 239, 5 do
	for _, x in ipairs({-4, 4}) do
		tunnel("TurfHash", x-0.7, x+0.7, 0, 0.02, z-0.11, z+0.11, stripe, mat.SmoothPlastic, false)
	end
end
for _, x in ipairs({-10.4, 10.4}) do
	tunnel("TunnelWall", x-0.6, x+0.6, 0, 9, 210, 238, steel, mat.Metal, true)
	tunnel("BaseRail", x-0.65, x+0.65, 0.22, 0.62, 210, 238, B.ink, mat.Metal, false)
end

local radius, segments = 10.4, 10
local length = 2 * radius * math.tan(math.pi / (2*segments))
for i = 1, segments do
	local angle = math.pi * (i-0.5)/segments
	local center = CFrame.new(math.cos(angle)*radius, floor+9+math.sin(angle)*radius, 224)
		* CFrame.Angles(0, 0, angle + math.pi/2)
	B.part(out, "CanopySegment", v3(length+0.12, 0.6, 28), center, steel, mat.Metal, true)
	for _, dz in ipairs({-13.3, -6.5, 6.5, 13.3}) do
		B.part(out, "ArchRib", v3(length+0.22, 0.85, 0.68), center*CFrame.new(0, 0, dz), B.ink, mat.Metal, false)
	end
end
for z = 212, 237, 5 do
	for _, x in ipairs({-2.3, 2.3}) do
		tunnel("PendantMount", x-0.08, x+0.08, 16.65, 19.15, z-0.08, z+0.08, steel, mat.Metal, false)
	end
	local fixture = tunnel("RunwayLight", -3.25, 3.25, 16.45, 16.65, z-0.15, z+0.15, B.warm, mat.Neon, false)
	B.light(fixture, "WarmRunwayWash", Enum.NormalId.Bottom, 24, 2.2, 105)
end
tunnel("EntryBeam", -10.85, 10.85, 8.45, 9.05, 210, 210.7, B.ink, mat.Metal, true)
for _, x in ipairs({-7.7, 7.7}) do
	tunnel("MarqueeMount", x-0.18, x+0.18, 9.05, 10.7, 210.1, 210.6, B.ink, mat.Metal, false)
	tunnel("DirectoryMount", x-0.13, x+0.13, 13.05, 16.25, 237.5, 237.8, B.ink, mat.Metal, false)
end
local marque = tunnel("TrainingMarquee", -8.6, 8.6, 10.7, 13.3, 210, 210.7, B.ink, mat.Metal, true)
B.sign(marque, Enum.NormalId.Front, "COMBINE TRAINING TUNNEL", B.warm)
local exit = tunnel("CourtDirectory", -8.6, 8.6, 10.1, 13.05, 237.4, 238, B.ink, mat.Metal, true)
B.sign(exit, Enum.NormalId.Front, "PARK COURTS  /  STRAIGHT AHEAD\n3v3 · 4v4 WEST   |   1v1 · 2v2 EAST", B.warm)
B.sign(exit, Enum.NormalId.Back, "MAIN PLACE CENTER", B.warm)

local links = B.section(plaza, "CourtApproaches")
for _, court in ipairs(courts:GetChildren()) do
	local apron, mode = court:FindFirstChild("Apron"), court:GetAttribute("CourtMode")
	if not (apron and apron:IsA("BasePart") and type(mode) == "string" and court:GetAttribute("ParkCourt") == true) then
		continue
	end
	local c, size = apron.CFrame.Position, apron.Size
	local side = if c.X > 0 then 1 else -1
	local gateX, roadX = c.X-side*size.X/2, side*42
	local x0, x1 = math.min(gateX, roadX), math.max(gateX, roadX)
	local top = c.Y+size.Y/2
	local link = B.new(links, "Model", court.Name)
	box(link, "GateApron", x0, x1, -0.2, top, c.Z-8.8, c.Z+8.8, rgb(116, 115, 104), mat.Concrete, true)
	for _, z in ipairs({c.Z-8.1, c.Z+8.1}) do
		box(link, "EdgeInlay", x0, x1, top, top+0.02, z-0.1, z+0.1, B.gold, mat.Metal, false)
	end
	local gx = (x0+x1)/2
	box(link, "MarkerPost", gx-0.22, gx+0.22, top, 4, c.Z+9.3, c.Z+9.75, B.ink, mat.Metal, true)
	local plaque = box(link, "GateMarker", gx-4.65, gx+4.65, 3.8, 6.4, c.Z+9.35, c.Z+9.7, B.ink, mat.Metal, false)
	local name = court:GetAttribute("CourtName")
	local title = mode .. "  /  " .. (if type(name) == "string" then name else court.Name)
	B.sign(plaque, Enum.NormalId.Front, title, B.warm)
	B.sign(plaque, Enum.NormalId.Back, title, B.warm)
end
print("[Main Place Center] Combine Training Tunnel and named court approaches installed")
