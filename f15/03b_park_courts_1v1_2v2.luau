-- Gridiron Park Upgrade — Chunk 03b: 1v1 & 2v2 Named Custom-Turf Courts (East Side)
-- Builds HARBOR YARD (1v1), IRON DOCK (1v1), PIER FIELD (2v2), FLOODLIGHT LOT (2v2).

local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")
local PARK_TAG = "GridironPark"

local function tag(inst)
	CollectionService:AddTag(inst, PARK_TAG)
	return inst
end

local mapFolder = workspace:FindFirstChild("Map")
local parkRoot = mapFolder and mapFolder:FindFirstChild("Park")
assert(parkRoot, "Run Chunk 01 first")

local mod = ServerStorage:FindFirstChild("GridironParkCourtBuilder")
assert(mod, "Run Chunk 03a first")
local CourtBuilder = require(mod)

local courtsFolder = parkRoot:FindFirstChild("Courts") or tag(Instance.new("Folder"))
courtsFolder.Name = "Courts"
courtsFolder.Parent = parkRoot

local eastCourts = {
	{
		Id = "Court_1v1_HarborYard", Name = "HARBOR YARD", Mode = "1v1",
		CenterX = 220, CenterZ = 575,
		TurfA = Color3.fromRGB(26, 86, 42), TurfB = Color3.fromRGB(20, 72, 34),
		EndzoneCol = Color3.fromRGB(22, 68, 34),
		TextCol = Color3.fromRGB(244, 246, 248), StrokeCol = Color3.fromRGB(218, 92, 24),
		AccentCol = Color3.fromRGB(238, 126, 36),
	},
	{
		Id = "Court_1v1_IronDock", Name = "IRON DOCK", Mode = "1v1",
		CenterX = 220, CenterZ = 701,
		TurfA = Color3.fromRGB(34, 38, 46), TurfB = Color3.fromRGB(26, 30, 38),
		EndzoneCol = Color3.fromRGB(46, 38, 22),
		TextCol = Color3.fromRGB(255, 206, 62), StrokeCol = Color3.fromRGB(16, 16, 20),
		AccentCol = Color3.fromRGB(248, 194, 48),
	},
	{
		Id = "Court_2v2_PierField", Name = "PIER FIELD", Mode = "2v2",
		CenterX = 220, CenterZ = 827,
		TurfA = Color3.fromRGB(24, 62, 118), TurfB = Color3.fromRGB(18, 50, 98),
		EndzoneCol = Color3.fromRGB(14, 40, 84),
		TextCol = Color3.fromRGB(82, 232, 255), StrokeCol = Color3.fromRGB(10, 18, 36),
		AccentCol = Color3.fromRGB(48, 212, 255),
	},
	{
		Id = "Court_2v2_FloodlightLot", Name = "FLOODLIGHT LOT", Mode = "2v2",
		CenterX = 220, CenterZ = 953,
		TurfA = Color3.fromRGB(32, 96, 54), TurfB = Color3.fromRGB(24, 80, 44),
		EndzoneCol = Color3.fromRGB(24, 58, 36),
		TextCol = Color3.fromRGB(172, 255, 96), StrokeCol = Color3.fromRGB(12, 24, 16),
		AccentCol = Color3.fromRGB(118, 238, 84),
	},
}

for _, spec in ipairs(eastCourts) do
	CourtBuilder.BuildCourt(courtsFolder, spec)
end

print("[GridironPark 03b] Built 4 East courts: HARBOR YARD (1v1), IRON DOCK (1v1), PIER FIELD (2v2), FLOODLIGHT LOT (2v2).")
