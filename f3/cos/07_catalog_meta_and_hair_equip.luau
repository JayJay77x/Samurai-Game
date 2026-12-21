-- Chunk 07: Install CatalogMeta, HairEquipUtil, and Remotes (GetFreeCosmetics, EquipCosmetic)
-- Run in Roblox Studio Edit mode via run_code (self-contained, idempotent, < 8KB)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local root = ReplicatedStorage:FindFirstChild("GridironCosmetics")
if not root then
	root = Instance.new("Folder")
	root.Name = "GridironCosmetics"
	root.Parent = ReplicatedStorage
end

local function ensureRemote(parent: Instance, className: string, name: string)
	local existing = parent:FindFirstChild(name)
	if existing and existing.ClassName == className then
		return existing
	end
	if existing then
		existing:Destroy()
	end
	local r = Instance.new(className)
	r.Name = name
	r.Parent = parent
	return r
end

ensureRemote(ReplicatedStorage, "RemoteFunction", "GetFreeCosmetics")
ensureRemote(ReplicatedStorage, "RemoteEvent", "EquipCosmetic")

local catalogMetaSource = [[
local CatalogMeta = {}

CatalogMeta.HairOrder = {
	"DreadsFreeformLocs",
	"LongDreads",
	"AthleticTwists",
	"BoxBraids",
	"Cornrows",
	"HighTopFade",
	"TaperWaves",
	"CurlyFro",
	"SlickBack",
	"BuzzCut",
}

CatalogMeta.OutfitOrder = {
	"StarterJerseySet",
	"AwayJerseySet",
	"PracticeHoodieSet",
	"CompressionProSet",
}

return CatalogMeta
]]

local oldMeta = root:FindFirstChild("CatalogMeta")
if oldMeta then
	oldMeta:Destroy()
end
local metaMod = Instance.new("ModuleScript")
metaMod.Name = "CatalogMeta"
metaMod.Source = catalogMetaSource
metaMod.Parent = root

local hairEquipSource = [[
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local InsertService = game:GetService("InsertService")

local root = ReplicatedStorage:WaitForChild("GridironCosmetics")
local hairsFolder = root:WaitForChild("Hairs")
local SkinToneUtil = require(root:WaitForChild("SkinToneUtil"))

local HairEquipUtil = {}

function HairEquipUtil.ClearHair(character: Instance)
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Accessory") then
			if child:GetAttribute("GridironEquippedHair") == true or child.AccessoryType == Enum.AccessoryType.Hair then
				child:Destroy()
			end
		end
	end
end

local function cloneHairAccessory(template: Instance): Accessory?
	local assetId = tonumber(template:GetAttribute("CreatorAssetId")) or 0
	if assetId > 0 then
		local ok, model = pcall(function()
			return InsertService:LoadAsset(assetId)
		end)
		if ok and model then
			local found = model:FindFirstChildOfClass("Accessory")
			if found then
				local cloned = found:Clone()
				model:Destroy()
				return cloned
			end
			model:Destroy()
		end
	end
	if template:IsA("Accessory") then
		return template:Clone()
	end
	return nil
end

function HairEquipUtil.EquipHair(character: Instance, hairId: string, customColor: Color3?): boolean
	HairEquipUtil.ClearHair(character)
	if hairId == "" or string.lower(hairId) == "none" then
		character:SetAttribute("EquippedHair", "")
		return true
	end
	local template = hairsFolder:FindFirstChild(hairId)
	if not template then
		return false
	end
	local head = character:FindFirstChild("Head")
	if not (head and head:IsA("BasePart")) then
		return false
	end
	local headAtt = SkinToneUtil.EnsureHairAttachment(character)
	local clone = cloneHairAccessory(template)
	if not clone then
		return false
	end

	clone:SetAttribute("GridironEquippedHair", true)
	clone:SetAttribute("CosmeticId", hairId)

	if typeof(customColor) == "Color3" then
		for _, desc in ipairs(clone:GetDescendants()) do
			if desc:IsA("BasePart") and desc.Material ~= Enum.Material.Metal then
				desc.Color = customColor
			end
		end
	end

	local hum = character:FindFirstChildOfClass("Humanoid")
	local attached = false
	if hum then
		local ok = pcall(function()
			hum:AddAccessory(clone)
		end)
		if ok and clone.Parent == character then
			attached = true
		end
	end

	local handle = clone:FindFirstChild("Handle")
	if handle and handle:IsA("BasePart") then
		if not attached then
			clone.Parent = character
		end
		local hasWeld = handle:FindFirstChildOfClass("Weld") or handle:FindFirstChildOfClass("WeldConstraint")
		if not hasWeld then
			local hAtt = handle:FindFirstChild("HairAttachment")
			local hCF = if (hAtt and hAtt:IsA("Attachment")) then hAtt.CFrame else CFrame.new(0, -0.15, 0)
			local targetCF = if headAtt then (head.CFrame * headAtt.CFrame * hCF:Inverse()) else (head.CFrame * CFrame.new(0, head.Size.Y * 0.5, 0))
			handle.CFrame = targetCF
			local w = Instance.new("WeldConstraint")
			w.Name = "GridironHairWeld"
			w.Part0 = head
			w.Part1 = handle
			w.Parent = handle
		end
	end

	character:SetAttribute("EquippedHair", hairId)
	return true
end

return HairEquipUtil
]]

local oldHairEquip = root:FindFirstChild("HairEquipUtil")
if oldHairEquip then
	oldHairEquip:Destroy()
end
local hairEquipMod = Instance.new("ModuleScript")
hairEquipMod.Name = "HairEquipUtil"
hairEquipMod.Source = hairEquipSource
hairEquipMod.Parent = root

print("[Chunk 07] Done: CatalogMeta, HairEquipUtil, GetFreeCosmetics, and EquipCosmetic installed.")
