-- Chunk 08: Install ServerScriptService.CosmeticsServer (Script)
-- Run in Roblox Studio Edit mode via run_code (self-contained, idempotent, < 8KB)

local ServerScriptService = game:GetService("ServerScriptService")

local serverSource = [[
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local root = ReplicatedStorage:WaitForChild("GridironCosmetics")
local hairsFolder = root:WaitForChild("Hairs")
local outfitsFolder = root:WaitForChild("Outfits")
local SkinToneUtil = require(root:WaitForChild("SkinToneUtil"))
local OutfitUtil = require(root:WaitForChild("OutfitUtil"))
local HairEquipUtil = require(root:WaitForChild("HairEquipUtil"))
local CatalogMeta = require(root:WaitForChild("CatalogMeta"))

local getRemote = ReplicatedStorage:WaitForChild("GetFreeCosmetics") :: RemoteFunction
local equipRemote = ReplicatedStorage:WaitForChild("EquipCosmetic") :: RemoteEvent

local lastAction: { [number]: number } = {}
local COOLDOWN_SEC = 0.2

local function serializeHair(acc: Instance)
	return {
		id = acc.Name,
		name = tostring(acc:GetAttribute("DisplayName") or acc.Name),
		category = "Hair",
		price = tonumber(acc:GetAttribute("Price")) or 0,
		free = acc:GetAttribute("IsFree") ~= false,
		creatorAssetId = tonumber(acc:GetAttribute("CreatorAssetId")) or 0,
		defaultColor = acc:GetAttribute("HairColor") or Color3.fromRGB(24, 20, 18),
		tags = tostring(acc:GetAttribute("Tags") or ""),
	}
end

local function serializeOutfit(folder: Instance)
	return {
		id = folder.Name,
		name = tostring(folder:GetAttribute("DisplayName") or folder.Name),
		description = tostring(folder:GetAttribute("Description") or ""),
		category = "Outfit",
		price = tonumber(folder:GetAttribute("Price")) or 0,
		free = folder:GetAttribute("IsFree") ~= false,
		primaryColor = folder:GetAttribute("PrimaryColor") or Color3.fromRGB(165, 28, 42),
		secondaryColor = folder:GetAttribute("SecondaryColor") or Color3.fromRGB(26, 28, 34),
		accentColor = folder:GetAttribute("AccentColor") or Color3.fromRGB(244, 246, 250),
		topStyle = tostring(folder:GetAttribute("TopStyle") or "Jersey"),
		bottomStyle = tostring(folder:GetAttribute("BottomStyle") or "Shorts"),
		jerseyNumber = tostring(folder:GetAttribute("JerseyNumber") or "1"),
	}
end

local function applyOutfit(character: Instance, outfitId: string): boolean
	local folder = outfitsFolder:FindFirstChild(outfitId)
	if not folder then
		return false
	end
	local ok = OutfitUtil.ApplyOutfit(character, folder)
	if ok then
		SkinToneUtil.SyncFaceParts(character)
	end
	return ok
end

local function applyPlayerCosmetics(player: Player, character: Instance)
	local savedSkin = player:GetAttribute("SkinTone")
	if typeof(savedSkin) == "Color3" then
		SkinToneUtil.SetSkinTone(character, savedSkin, true)
	else
		SkinToneUtil.SyncFaceParts(character)
	end

	local savedOutfit = player:GetAttribute("EquippedOutfit")
	if typeof(savedOutfit) == "string" and savedOutfit ~= "" then
		applyOutfit(character, savedOutfit)
	elseif not character:FindFirstChild("GridironOutfitDetails") then
		applyOutfit(character, "StarterJerseySet")
	end

	local savedHair = player:GetAttribute("EquippedHair")
	if typeof(savedHair) == "string" and savedHair ~= "" then
		local hairCol = player:GetAttribute("EquippedHairColor")
		HairEquipUtil.EquipHair(character, savedHair, if typeof(hairCol) == "Color3" then hairCol else nil)
	end
end

getRemote.OnServerInvoke = function(player: Player)
	local hairList = {}
	for _, id in ipairs(CatalogMeta.HairOrder) do
		local acc = hairsFolder:FindFirstChild(id)
		if acc then
			table.insert(hairList, serializeHair(acc))
		end
	end
	local outfitList = {}
	for _, id in ipairs(CatalogMeta.OutfitOrder) do
		local folder = outfitsFolder:FindFirstChild(id)
		if folder then
			table.insert(outfitList, serializeOutfit(folder))
		end
	end
	return {
		Hairs = hairList,
		Outfits = outfitList,
		Equipped = {
			Hair = tostring(player:GetAttribute("EquippedHair") or ""),
			Outfit = tostring(player:GetAttribute("EquippedOutfit") or "StarterJerseySet"),
			SkinTone = player:GetAttribute("SkinTone"),
		},
	}
end

equipRemote.OnServerEvent:Connect(function(player: Player, arg1: any, arg2: any, arg3: any)
	local now = os.clock()
	if lastAction[player.UserId] and (now - lastAction[player.UserId]) < COOLDOWN_SEC then
		return
	end
	lastAction[player.UserId] = now

	local category: string = ""
	local id: string = ""
	local color: Color3? = nil

	if typeof(arg1) == "table" then
		category = tostring(arg1.category or arg1.Category or "")
		id = tostring(arg1.id or arg1.Id or "")
		if tostring(arg1.action or "") == "Unequip" then
			id = ""
		end
		if typeof(arg1.color) == "Color3" then
			color = arg1.color
		end
	else
		category = tostring(arg1 or "")
		id = tostring(arg2 or "")
		if typeof(arg3) == "Color3" then
			color = arg3
		end
	end

	local character = player.Character
	if not character then
		return
	end

	local catLower = string.lower(category)
	if catLower == "hair" then
		if HairEquipUtil.EquipHair(character, id, color) then
			player:SetAttribute("EquippedHair", if string.lower(id) == "none" then "" else id)
			player:SetAttribute("EquippedHairColor", color)
		end
	elseif catLower == "outfit" or catLower == "clothes" then
		if applyOutfit(character, id) then
			player:SetAttribute("EquippedOutfit", id)
		end
	elseif catLower == "skintone" and typeof(color) == "Color3" then
		SkinToneUtil.SetSkinTone(character, color, true)
		player:SetAttribute("SkinTone", color)
	end
end)

Players.PlayerAdded:Connect(function(player: Player)
	player.CharacterAdded:Connect(function(character)
		applyPlayerCosmetics(player, character)
	end)
	if player.Character then
		applyPlayerCosmetics(player, player.Character)
	end
end)

Players.PlayerRemoving:Connect(function(player: Player)
	lastAction[player.UserId] = nil
end)
]]

local oldServer = ServerScriptService:FindFirstChild("CosmeticsServer")
if oldServer then
	oldServer:Destroy()
end
local srv = Instance.new("Script")
srv.Name = "CosmeticsServer"
srv.Source = serverSource
srv.Parent = ServerScriptService

print("[Chunk 08] Done: ServerScriptService.CosmeticsServer installed.")
