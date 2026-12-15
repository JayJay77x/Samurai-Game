-- Chunk 04: Install 6 GD-Branded Outfits, Update CatalogMeta & CosmeticsServer, Apply GDStarterWhite
-- Run in Roblox Studio Edit mode via run_code (self-contained, idempotent, < 8 KB)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayer = game:GetService("StarterPlayer")

local root = ReplicatedStorage:FindFirstChild("GridironCosmetics")
assert(root, "[Chunk 04] GridironCosmetics missing; run Chunks 01-03 first.")

local outfitsFolder = root:FindFirstChild("Outfits")
if not outfitsFolder then
	outfitsFolder = Instance.new("Folder")
	outfitsFolder.Name = "Outfits"
	outfitsFolder.Parent = root
end

local GD_OUTFITS = {
	{
		id = "GDStarterWhite",
		name = "GD Classic White Tee & Shorts",
		desc = "Clean white GD-branded short-sleeve T-shirt with chest monogram, white athletic shorts, and white cleats.",
		primary = Color3.fromRGB(246, 248, 250),
		secondary = Color3.fromRGB(242, 245, 248),
		logo = Color3.fromRGB(16, 20, 28),
		accent = Color3.fromRGB(34, 197, 94),
		shoe = Color3.fromRGB(238, 240, 244),
		topStyle = "Tee",
		bottomStyle = "Shorts",
	},
	{
		id = "GDStarterWhitePants",
		name = "GD Classic White Tee & Pants",
		desc = "Clean white GD-branded short-sleeve T-shirt with chest monogram, white athletic training pants, and white cleats.",
		primary = Color3.fromRGB(246, 248, 250),
		secondary = Color3.fromRGB(238, 241, 245),
		logo = Color3.fromRGB(16, 20, 28),
		accent = Color3.fromRGB(34, 197, 94),
		shoe = Color3.fromRGB(238, 240, 244),
		topStyle = "Tee",
		bottomStyle = "Pants",
	},
	{
		id = "GDNightSeriesBlack",
		name = "GD Night Series Blackout",
		desc = "Matte charcoal-black GD athletic tee with white/emerald monogram, stealth black shorts, and blackout trainers.",
		primary = Color3.fromRGB(24, 28, 36),
		secondary = Color3.fromRGB(18, 21, 28),
		logo = Color3.fromRGB(244, 247, 250),
		accent = Color3.fromRGB(34, 197, 94),
		shoe = Color3.fromRGB(26, 30, 38),
		topStyle = "Tee",
		bottomStyle = "Shorts",
	},
	{
		id = "GDHarborEmerald",
		name = "GD Harbor Field Emerald",
		desc = "Signature Gridiron dark emerald GD tee with white/gold monogram, crisp white shorts, and emerald cleats.",
		primary = Color3.fromRGB(18, 78, 62),
		secondary = Color3.fromRGB(244, 246, 249),
		logo = Color3.fromRGB(246, 248, 250),
		accent = Color3.fromRGB(250, 204, 21),
		shoe = Color3.fromRGB(22, 72, 58),
		topStyle = "Tee",
		bottomStyle = "Shorts",
	},
	{
		id = "GDProCompression",
		name = "GD Pro Combine Compression",
		desc = "Fitted royal-navy GD combine tee with crisp white monogram, graphite compression tights, and navy cleats.",
		primary = Color3.fromRGB(24, 52, 108),
		secondary = Color3.fromRGB(24, 27, 34),
		logo = Color3.fromRGB(246, 248, 250),
		accent = Color3.fromRGB(56, 189, 248),
		shoe = Color3.fromRGB(24, 52, 108),
		topStyle = "Tee",
		bottomStyle = "Compression",
	},
	{
		id = "GDSidelineHoodie",
		name = "GD Sideline Tech Fleece",
		desc = "Heather slate-grey long-sleeve GD tech fleece with white/gold monogram, jet-black shorts, and dark trainers.",
		primary = Color3.fromRGB(68, 74, 84),
		secondary = Color3.fromRGB(20, 22, 28),
		logo = Color3.fromRGB(246, 248, 250),
		accent = Color3.fromRGB(250, 204, 21),
		shoe = Color3.fromRGB(28, 30, 36),
		topStyle = "Hoodie",
		bottomStyle = "Shorts",
	},
	{
		id = "GDCrimsonHome",
		name = "GD Gameday Crimson Kit",
		desc = "Deep gameday crimson GD athletic tee with crisp white monogram, white athletic shorts, and crimson cleats.",
		primary = Color3.fromRGB(152, 28, 42),
		secondary = Color3.fromRGB(244, 246, 249),
		logo = Color3.fromRGB(246, 248, 250),
		accent = Color3.fromRGB(250, 204, 21),
		shoe = Color3.fromRGB(140, 26, 38),
		topStyle = "Tee",
		bottomStyle = "Shorts",
	},
}

outfitsFolder:ClearAllChildren()
for _, spec in ipairs(GD_OUTFITS) do
	local f = Instance.new("Folder")
	f.Name = spec.id
	f:SetAttribute("CosmeticId", spec.id)
	f:SetAttribute("DisplayName", spec.name)
	f:SetAttribute("Category", "Outfit")
	f:SetAttribute("Description", spec.desc)
	f:SetAttribute("Brand", "GD")
	f:SetAttribute("Price", 0)
	f:SetAttribute("IsFree", true)
	f:SetAttribute("PrimaryColor", spec.primary)
	f:SetAttribute("SecondaryColor", spec.secondary)
	f:SetAttribute("LogoColor", spec.logo)
	f:SetAttribute("AccentColor", spec.accent)
	f:SetAttribute("ShoeColor", spec.shoe)
	f:SetAttribute("TopStyle", spec.topStyle)
	f:SetAttribute("BottomStyle", spec.bottomStyle)
	f:SetAttribute("ShirtTemplateId", "")
	f:SetAttribute("PantsTemplateId", "")
	f.Parent = outfitsFolder
end

-- Update CatalogMeta to list all 6 GD outfits (preserving existing 10 hairs)
local catalogMod = root:FindFirstChild("CatalogMeta")
if catalogMod and catalogMod:IsA("ModuleScript") then
	catalogMod.Source = [[
local CatalogMeta = {}
CatalogMeta.HairOrder = {
	"DreadsFreeformLocs", "LongDreads", "AthleticTwists", "BoxBraids", "Cornrows",
	"HighTopFade", "TaperWaves", "CurlyFro", "SlickBack", "BuzzCut",
}
CatalogMeta.OutfitOrder = {
	"GDStarterWhite", "GDStarterWhitePants", "GDNightSeriesBlack",
	"GDHarborEmerald", "GDProCompression", "GDSidelineHoodie", "GDCrimsonHome",
}
CatalogMeta.DefaultOutfit = "GDStarterWhite"
CatalogMeta.LegacyAliases = {
	StarterJerseySet = "GDStarterWhite",
	AwayJerseySet = "GDHarborEmerald",
	PracticeHoodieSet = "GDSidelineHoodie",
	CompressionProSet = "GDProCompression",
}
return CatalogMeta
]]
end

-- Patch CosmeticsServer default outfit & legacy alias support if present
local srv = ServerScriptService:FindFirstChild("CosmeticsServer")
if srv and srv:IsA("Script") then
	local src = srv.Source
	src = string.gsub(src, '"StarterJerseySet"', '"GDStarterWhite"')
	src = string.gsub(src, '"GridironOutfitDetails"', '"GDOutfitBranding"')
	if not string.find(src, "LegacyAliases", 1, true) then
		src = string.gsub(
			src,
			"local folder = outfitsFolder:FindFirstChild%(outfitId%)",
			"local mapped = (CatalogMeta.LegacyAliases and CatalogMeta.LegacyAliases[outfitId]) or outfitId\n\tlocal folder = outfitsFolder:FindFirstChild(mapped)"
		)
	end
	srv.Source = src
end

-- Apply GDStarterWhite immediately to StarterCharacter and Workspace["football player rig 2"]
local outfitUtilMod = root:FindFirstChild("OutfitUtil")
local starterSet = outfitsFolder:FindFirstChild("GDStarterWhite")
if outfitUtilMod and outfitUtilMod:IsA("ModuleScript") and starterSet then
	local tmp = outfitUtilMod:Clone()
	local ok, OutfitUtil = pcall(require, tmp)
	tmp:Destroy()
	if ok and OutfitUtil then
		for _, entry in ipairs({
			{ rig = StarterPlayer:FindFirstChild("StarterCharacter"), label = "StarterPlayer.StarterCharacter" },
			{ rig = workspace:FindFirstChild("football player rig 2"), label = 'Workspace["football player rig 2"]' },
		}) do
			if entry.rig then
				OutfitUtil.ApplyOutfit(entry.rig, starterSet)
				print("[Chunk 04] Applied GDStarterWhite to " .. entry.label)
			end
		end
	else
		warn("[Chunk 04] Could not require OutfitUtil: " .. tostring(OutfitUtil))
	end
end

print("[Chunk 04] Done: 6 GD-branded outfits installed & GDStarterWhite applied.")
