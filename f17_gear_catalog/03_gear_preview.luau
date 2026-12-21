assert(game:GetService("RunService"):IsEdit(), "Run in Studio Edit mode")
local root = assert(game:GetService("ReplicatedStorage"):FindFirstChild("GridironCosmetics"), "Install GridironCosmetics first")
local module = root:FindFirstChild("GearPreview") or Instance.new("ModuleScript")
assert(module:IsA("ModuleScript"), "GearPreview must be a ModuleScript")
module.Name = "GearPreview"
module.Source = [=[
local root = script.Parent
local Catalog = require(root:WaitForChild("OutfitsCatalog"))
local Geometry = require(root:WaitForChild("GearGeometry"))
local OutfitUtil = require(root:WaitForChild("OutfitUtil"))
local SkinToneUtil = require(root:WaitForChild("SkinToneUtil"))
local Preview = { CloneBall = Geometry.CloneBall }
local categories = { "Outfit", "Face", "Helmet", "Cleats", "Ball" }
local byName = {}
for _, name in categories do byName[name:lower()] = name end
byName.clothes, byName.helmets, byName.balls = "Outfit", "Helmet", "Ball"

function Preview.Category(name)
	return byName[name:lower()]
end

function Preview.CategoryForId(id)
	for _, category in categories do
		if Catalog.Resolve(category, id) then return category end
	end
end

function Preview.List(category)
	return Catalog.List(category)
end

function Preview.AddToResponse(response, player)
	for _, category in categories do
		local list = Catalog.List(category)
		if category == "Outfit" then
			local replaced = {}
			for _, row in list do replaced[row.id] = true end
			for _, row in response.Outfits do
				if not replaced[row.id] then table.insert(list, row) end
			end
			response.Outfits = list
		else
			local key = if category == "Cleats" then category else category .. "s"
			response[key] = list
			response.Equipped[category] = player:GetAttribute("Equipped" .. category) or ""
		end
	end
	return response
end

function Preview.Apply(rig, category, id)
	local asset = Catalog.Resolve(category, id)
	if not asset then return false end
	if category == "Outfit" then
		OutfitUtil.ClearOutfit(rig)
		for _, child in rig:GetChildren() do
			if child:IsA("Shirt") or child:IsA("Pants") then
				child:Destroy()
			elseif child:IsA("BasePart") then
				child:SetAttribute("GDGarmentCovered", nil)
			end
		end
		SkinToneUtil.SetSkinTone(rig, SkinToneUtil.GetSkinTone(rig), true)
		local shirt, pants = Instance.new("Shirt"), Instance.new("Pants")
		shirt.Name, shirt.ShirtTemplate, shirt.Parent = "GDClassicShirt", asset.Shirt, rig
		pants.Name, pants.PantsTemplate, pants.Parent = "GDClassicPants", asset.Pants, rig
	elseif category == "Face" then
		local head = rig:FindFirstChild("Head")
		if not (head and head:IsA("BasePart")) then return false end
		local face = Instance.new("Decal")
		face.Name, face.Face, face.Texture = "face", Enum.NormalId.Front, asset.Texture
		face.Color3, face.Transparency = asset.Color3, asset.Transparency
		for _, child in head:GetChildren() do
			if child:IsA("Decal") and child.Face == Enum.NormalId.Front then child:Destroy() end
		end
		face.Parent = head
	elseif category == "Ball" then
		local probe = Geometry.CloneBall(id, CFrame.identity)
		if not probe then return false end
		probe:Destroy()
	elseif not Geometry.Equip(rig, category, id) then
		return false
	end
	rig:SetAttribute("Equipped" .. category, id)
	return true
end

return Preview
]=]
module.Parent = root
print("[f17 gear] Installed GearPreview")
