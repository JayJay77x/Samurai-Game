-- f17_gameplay/06b_outfits_and_gear_catalog.luau
-- Edit-mode idempotent chunk (<8KB): populates ReplicatedStorage.GridironCosmetics.Outfits
-- (7 GD kits including GDStarterWhite & Pro Jerseys), Gear (15 locker items), and CatalogMeta.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local root = ReplicatedStorage:WaitForChild("GridironCosmetics")

local outfits = root:FindFirstChild("Outfits") or Instance.new("Folder")
outfits.Name = "Outfits"; outfits.Parent = root
outfits:ClearAllChildren()

local OUTFIT_SPECS = {
	{ id = "GDStarterWhite", name = "GD Classic White Tee & Shorts", p = Color3.fromRGB(246, 248, 250), s = Color3.fromRGB(242, 245, 248), l = Color3.fromRGB(14, 22, 38), a = Color3.fromRGB(34, 197, 94), sh = Color3.fromRGB(242, 244, 248), sk = Color3.fromRGB(245, 247, 250), ts = "Tee", bs = "Shorts", num = "1", price = 0 },
	{ id = "GDProJerseyWhite", name = "GD Home #1 Pro Jersey", p = Color3.fromRGB(246, 248, 250), s = Color3.fromRGB(18, 22, 30), l = Color3.fromRGB(18, 22, 30), a = Color3.fromRGB(220, 38, 38), sh = Color3.fromRGB(210, 28, 38), sk = Color3.fromRGB(245, 247, 250), ts = "Jersey", bs = "Shorts", num = "1", price = 0 },
	{ id = "GDProJerseyRed", name = "GD Gameday #7 Crimson Kit", p = Color3.fromRGB(198, 24, 34), s = Color3.fromRGB(198, 24, 34), l = Color3.fromRGB(250, 250, 252), a = Color3.fromRGB(246, 248, 250), sh = Color3.fromRGB(206, 26, 36), sk = Color3.fromRGB(20, 22, 28), ts = "Jersey", bs = "Pants", num = "7", price = 250 },
	{ id = "GDNightSeriesBlack", name = "GD Night Series Blackout", p = Color3.fromRGB(24, 28, 36), s = Color3.fromRGB(18, 21, 28), l = Color3.fromRGB(244, 247, 250), a = Color3.fromRGB(34, 197, 94), sh = Color3.fromRGB(24, 28, 36), sk = Color3.fromRGB(24, 28, 36), ts = "Tee", bs = "Shorts", num = "12", price = 0 },
	{ id = "GDHarborEmerald", name = "GD Harbor Field Emerald", p = Color3.fromRGB(18, 78, 62), s = Color3.fromRGB(244, 246, 249), l = Color3.fromRGB(246, 248, 250), a = Color3.fromRGB(250, 204, 21), sh = Color3.fromRGB(22, 72, 58), sk = Color3.fromRGB(245, 247, 250), ts = "Tee", bs = "Shorts", num = "4", price = 0 },
	{ id = "GDProCompression", name = "GD Pro Combine Compression", p = Color3.fromRGB(24, 52, 108), s = Color3.fromRGB(24, 27, 34), l = Color3.fromRGB(246, 248, 250), a = Color3.fromRGB(56, 189, 248), sh = Color3.fromRGB(24, 52, 108), sk = Color3.fromRGB(245, 247, 250), ts = "Tee", bs = "Compression", num = "10", price = 0 },
	{ id = "GDSidelineHoodie", name = "GD Sideline Tech Fleece", p = Color3.fromRGB(68, 74, 84), s = Color3.fromRGB(20, 22, 28), l = Color3.fromRGB(246, 248, 250), a = Color3.fromRGB(250, 204, 21), sh = Color3.fromRGB(28, 30, 36), sk = Color3.fromRGB(245, 247, 250), ts = "Hoodie", bs = "Shorts", num = "8", price = 0 },
}

for _, sp in ipairs(OUTFIT_SPECS) do
	local f = Instance.new("Folder"); f.Name = sp.id
	f:SetAttribute("CosmeticId", sp.id); f:SetAttribute("DisplayName", sp.name)
	f:SetAttribute("Category", "Outfit"); f:SetAttribute("Brand", "GD")
	f:SetAttribute("Price", sp.price); f:SetAttribute("IsFree", sp.price == 0)
	f:SetAttribute("PrimaryColor", sp.p); f:SetAttribute("SecondaryColor", sp.s)
	f:SetAttribute("LogoColor", sp.l); f:SetAttribute("AccentColor", sp.a)
	f:SetAttribute("ShoeColor", sp.sh); f:SetAttribute("SockColor", sp.sk)
	f:SetAttribute("TopStyle", sp.ts); f:SetAttribute("BottomStyle", sp.bs)
	f:SetAttribute("JerseyNumber", sp.num); f.Parent = outfits
end

local gearFolder = root:FindFirstChild("Gear") or Instance.new("Folder")
gearFolder.Name = "Gear"; gearFolder.Parent = root
gearFolder:ClearAllChildren()

local GEAR_SPECS = {
	{ id = "GDHelmetRed", name = "GD Starter Red Helmet", slot = "Helmet", p = Color3.fromRGB(198, 24, 34), a = Color3.fromRGB(246, 248, 250), price = 0 },
	{ id = "GDHelmetWhite", name = "GD Pearl White Helmet", slot = "Helmet", p = Color3.fromRGB(246, 248, 250), a = Color3.fromRGB(34, 197, 94), price = 0 },
	{ id = "GDHelmetBlack", name = "GD Matte Blackout Helmet", slot = "Helmet", p = Color3.fromRGB(22, 26, 34), a = Color3.fromRGB(250, 204, 21), price = 150 },
	{ id = "GDVisorSmoke", name = "GD Smoke Tinted Visor", slot = "Visor", p = Color3.fromRGB(16, 20, 28), a = Color3.fromRGB(255, 255, 255), price = 100 },
	{ id = "GDSleeveBlueBand", name = "GD Blue Banded Forearm Sleeve", slot = "LeftArm", p = Color3.fromRGB(20, 24, 32), a = Color3.fromRGB(37, 99, 235), price = 0 },
	{ id = "GDSleeveGreenBand", name = "GD Green Banded Forearm Sleeve", slot = "RightArm", p = Color3.fromRGB(20, 24, 32), a = Color3.fromRGB(34, 197, 94), price = 0 },
	{ id = "GDSleeveWhite", name = "GD Endurance White Sleeve", slot = "LeftArm", p = Color3.fromRGB(244, 246, 250), a = Color3.fromRGB(148, 163, 184), price = 0 },
	{ id = "GDGloveWhite", name = "GD Pro Grip White Gloves", slot = "LeftGlove", p = Color3.fromRGB(246, 248, 250), a = Color3.fromRGB(34, 197, 94), price = 0 },
	{ id = "GDGloveBlack", name = "GD Stealth Grip Gloves", slot = "RightGlove", p = Color3.fromRGB(22, 26, 34), a = Color3.fromRGB(250, 204, 21), price = 0 },
	{ id = "GDLegBandMagenta", name = "GD Magenta Leg Band", slot = "LeftLeg", p = Color3.fromRGB(168, 32, 168), a = Color3.fromRGB(255, 255, 255), price = 0 },
	{ id = "GDCrewWhite", name = "GD Athletic White Crew Socks", slot = "Socks", p = Color3.fromRGB(245, 247, 250), a = Color3.fromRGB(20, 24, 32), price = 0 },
	{ id = "GDCrewBlack", name = "GD Athletic Black Crew Socks", slot = "Socks", p = Color3.fromRGB(20, 24, 32), a = Color3.fromRGB(245, 247, 250), price = 0 },
	{ id = "GDCleatWhite", name = "GD Classic White Cleats", slot = "Cleats", p = Color3.fromRGB(246, 248, 250), a = Color3.fromRGB(34, 197, 94), price = 0 },
	{ id = "GDCleatThunderRed", name = "GD Thunder LT Red Cleats", slot = "Cleats", p = Color3.fromRGB(210, 26, 38), a = Color3.fromRGB(250, 250, 252), price = 0 },
	{ id = "GDCleatStealth", name = "GD Stealth Blackout Cleats", slot = "Cleats", p = Color3.fromRGB(22, 26, 34), a = Color3.fromRGB(250, 204, 21), price = 0 },
}

for _, g in ipairs(GEAR_SPECS) do
	local f = Instance.new("Folder"); f.Name = g.id
	f:SetAttribute("CosmeticId", g.id); f:SetAttribute("DisplayName", g.name)
	f:SetAttribute("Slot", g.slot); f:SetAttribute("Category", "Gear")
	f:SetAttribute("Price", g.price); f:SetAttribute("IsFree", g.price == 0)
	f:SetAttribute("PrimaryColor", g.p); f:SetAttribute("AccentColor", g.a)
	f.Parent = gearFolder
end

local oldMeta = root:FindFirstChild("CatalogMeta")
if oldMeta then oldMeta:Destroy() end
local meta = Instance.new("ModuleScript"); meta.Name = "CatalogMeta"
meta.Source = [=[
local CatalogMeta = {}
CatalogMeta.HairOrder = {
	"DreadsFreeformLocs", "LongDreads", "AthleticTwists", "BoxBraids", "Cornrows",
	"HighTopFade", "TaperWaves", "CurlyFro", "SlickBack", "BuzzCut",
}
CatalogMeta.OutfitOrder = {
	"GDStarterWhite", "GDProJerseyWhite", "GDProJerseyRed",
	"GDNightSeriesBlack", "GDHarborEmerald", "GDProCompression", "GDSidelineHoodie",
}
CatalogMeta.DefaultOutfit = "GDStarterWhite"
CatalogMeta.LegacyAliases = {
	StarterJerseySet = "GDStarterWhite", GDStarterWhitePants = "GDStarterWhite",
	GDCrimsonHome = "GDProJerseyRed", AwayJerseySet = "GDHarborEmerald",
	PracticeHoodieSet = "GDSidelineHoodie", CompressionProSet = "GDProCompression",
}
return CatalogMeta
]=]
meta.Parent = root

print("[f17_gameplay 06b] Populated 7 GD Outfits + 15 Locker Gear items + CatalogMeta.")
