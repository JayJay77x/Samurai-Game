assert(game:GetService("RunService"):IsEdit(), "Run in Studio Edit mode")
local root = assert(game:GetService("ReplicatedStorage"):FindFirstChild("GridironCosmetics"), "Install GridironCosmetics first")
local module = root:FindFirstChild("OutfitsCatalog") or Instance.new("ModuleScript")
assert(module:IsA("ModuleScript"), "OutfitsCatalog must be a ModuleScript")
module.Name = "OutfitsCatalog"
module.Source = [=[
local root = script.Parent
local Catalog = {}
local definitions = {
	Outfit = {
		{ "GDStarterWhite", "GD Classic White Tee & Shorts", "GD_WhiteTee", "GD_WhiteShorts" },
		{ "GDBlackGold", "GD Black & Gold Jersey & Pants", "GD_BlackGoldJersey", "GD_BlackGoldPants" },
		{ "GDEmerald", "GD Emerald Hoodie & Shorts", "GD_EmeraldHoodie", "GD_EmeraldShorts" },
		{ "GDCrimsonHome", "GD Crimson Home", "GD_CrimsonHome" },
		{ "GDIceAway", "GD Ice Away", "GD_IceAway" },
	},
	Face = {
		{ "GD_Face", "GD Game Face" },
		{ "GD_Face_Confident", "GD Confident" },
		{ "GD_Face_EyeBlack", "GD Eye Black" },
		{ "GD_Face_Veteran", "GD Veteran" },
		{ "GD_Face_Smile", "GD Smile" },
	},
	Helmet = {
		{ "GD_FootballHelmet", "GD Football Helmet" },
		{ "GD_Helmet_Midnight", "GD Midnight Helmet" },
	},
	Cleats = {
		{ "GD_FootballCleats", "GD Football Cleats" },
		{ "GD_Cleats_BlackGold", "GD Black & Gold Cleats" },
	},
	Ball = {
		{ "GD_ProFootball", "GD Pro Football" },
		{ "GD_Ball_NightPark", "GD Night Park Football" },
		{ "GD_Ball_Championship", "GD Championship Football" },
	},
}

local function firstOf(asset, class)
	return asset and (if asset:IsA(class) then asset else asset:FindFirstChildWhichIsA(class, true))
end

local function clothing(asset, class)
	local item = firstOf(asset, class)
	local property = class .. "Template"
	local value = item and item[property] or asset and asset:GetAttribute(property .. "Id")
	return if type(value) == "string" and value ~= "" then value else nil
end

local function resolve(category, row)
	local pbr = root:FindFirstChild("PBR")
	local asset = pbr and pbr:FindFirstChild(row[3] or row[1])
	if not asset then return nil end
	if category == "Outfit" then
		local pantsAsset = if row[4] then pbr:FindFirstChild(row[4]) else asset
		local shirt, pants = clothing(asset, "Shirt"), clothing(pantsAsset, "Pants")
		if shirt and pants then return { Shirt = shirt, Pants = pants } end
	elseif category == "Face" then
		local decal = firstOf(asset, "Decal")
		if decal and decal.Texture ~= "" then return decal end
	elseif firstOf(asset, "MeshPart") then
		return asset
	end
	return nil
end

function Catalog.Resolve(category, id)
	for _, row in definitions[category] or {} do
		if row[1] == id then return resolve(category, row) end
	end
	return nil
end

function Catalog.List(category)
	local items = {}
	for _, row in definitions[category] or {} do
		if resolve(category, row) then
			table.insert(items, { id = row[1], name = row[2], category = category, price = 0, free = true })
		end
	end
	return items
end

return Catalog
]=]
module.Parent = root
print("[f17 gear] Installed OutfitsCatalog")
