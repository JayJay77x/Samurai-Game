-- Studio Edit mode: run after the hair build and the CosmeticsServer installer.
local rs = game:GetService("ReplicatedStorage")
local root = rs:WaitForChild("GridironCosmetics")
local hairs = root:WaitForChild("Hairs")
local staging = root:WaitForChild("AthleticHairTemplates")
local util = root:WaitForChild("HairEquipUtil")
local catalog = root:WaitForChild("CatalogMeta")
local server = game:GetService("ServerScriptService"):WaitForChild("CosmeticsServer")

local names = { "Low Taper Fade", "Short Waves", "Cornrow Braids", "Sculpted Short Locs", "Curly Top" }
local featured = {}
for _, name in ipairs(names) do
	local a = staging:FindFirstChild(name) or hairs:FindFirstChild(name)
	assert(a and a:IsA("Accessory") and a:GetAttribute("AthleticHair"), "Run F17 Hair 01 first: " .. name)
	featured[name] = a
end

local function replace(source, anchor, replacement)
	local i, j = string.find(source, anchor, 1, true)
	assert(i and not string.find(source, anchor, j+1, true), "Unexpected cosmetics source: " .. anchor)
	return source:sub(1,i-1) .. replacement .. source:sub(j+1)
end

local utilSource = util.Source
if not utilSource:find("-- F17 athletic hair", 1, true) then
	utilSource = replace(utilSource, "local HairEquipUtil = {}", [=[
-- F17 athletic hair
local athletic = require(root:WaitForChild("AthleticHairEquip"))
local HairEquipUtil = {}
]=])
	utilSource = replace(utilSource, "	HairEquipUtil.ClearHair(character)", [=[
	local fitted = hairsFolder:FindFirstChild(hairId)
	if fitted and fitted:GetAttribute("AthleticHair") then
		return athletic.Equip(character, fitted, customColor, HairEquipUtil.ClearHair)
	end
	HairEquipUtil.ClearHair(character)
]=])
end

local catalogSource = catalog.Source
if not catalogSource:find("-- F17 athletic hair", 1, true) then
	local entries = {}
	for _, name in ipairs(names) do entries[#entries+1] = string.format("%q", name) end
	catalogSource = replace(catalogSource, "return CatalogMeta", string.format([=[
-- F17 athletic hair
local featured = { %s }
for _, id in ipairs(CatalogMeta.HairOrder or {}) do
	if not table.find(featured, id) then table.insert(featured, id) end
end
CatalogMeta.HairOrder = featured
return CatalogMeta
]=], table.concat(entries, ", ")))
end

local serverSource = server.Source
if not serverSource:find("-- F17 athletic hair", 1, true) then
	serverSource = replace(serverSource, "local COOLDOWN_SEC = 0.2", [=[
-- F17 athletic hair: MyPlayer sends SkinTone then Hair in the same callback.
local lastHairAction: {[number]: number} = {}
local COOLDOWN_SEC = 0.2
]=])
	serverSource = replace(serverSource, [=[
	local now = os.clock()
	if lastAction[player.UserId] and (now - lastAction[player.UserId]) < COOLDOWN_SEC then
		return
	end
	lastAction[player.UserId] = now

]=], "")
	serverSource = replace(serverSource, '	local catLower = string.lower(category)', [=[
	local catLower = string.lower(category)
	local actions = if catLower == "hair" then lastHairAction else lastAction
	local now = os.clock()
	if actions[player.UserId] and (now - actions[player.UserId]) < COOLDOWN_SEC then return end
	actions[player.UserId] = now
]=])
	serverSource = replace(serverSource, "	lastAction[player.UserId] = nil",
		"	lastAction[player.UserId] = nil\n	lastHairAction[player.UserId] = nil")
end

local equipSource = [==[
local M = {}

function M.Equip(character, template, color, clearHair)
	local head = character:FindFirstChild("Head")
	if not (head and head:IsA("BasePart")) then return false end
	local mesh = head:FindFirstChildOfClass("SpecialMesh")
	local classic = mesh and mesh.MeshType == Enum.MeshType.Head
	local scale = if classic then mesh.Scale.Y/1.22 else math.min(head.Size.X,head.Size.Y,head.Size.Z)/(1.2024*1.22)
	local offset = if classic then mesh.Offset else Vector3.zero
	local clone = template:Clone()
	local handle = clone.Handle
	handle.CFrame = head.CFrame * CFrame.new(offset)
	handle.HairAttachment.Position *= scale
	for _, p in ipairs(clone:GetChildren()) do
		local weld = p:FindFirstChild("HairPieceWeld")
		if weld then
			local rel = weld.C0
			weld.C0 = CFrame.new(rel.Position*scale) * rel.Rotation
			p.Size *= scale
			p.CFrame = handle.CFrame * weld.C0
			if typeof(color) == "Color3" then
				local shade = p:GetAttribute("HairShade")
				p.Color = if shade <= 1 then color:Lerp(Color3.new(), 1-shade) else color:Lerp(Color3.new(1,1,1), (shade-1)*.24)
			end
		end
	end
	local weld = Instance.new("Weld")
	weld.Name, weld.Part0, weld.Part1, weld.C0, weld.Parent = "AccessoryWeld", head, handle, CFrame.new(offset), handle
	clearHair(character)
	clone:SetAttribute("GridironEquippedHair", true)
	clone.Parent = character
	character:SetAttribute("EquippedHair", template.Name)
	return true
end

return M
]==]

local module = root:FindFirstChild("AthleticHairEquip") or Instance.new("ModuleScript")
module.Name, module.Source, module.Parent = "AthleticHairEquip", equipSource, root
for _, name in ipairs(names) do
	local old = hairs:FindFirstChild(name)
	if old and old ~= featured[name] then old:Destroy() end
	featured[name].Parent = hairs
end
util.Source, catalog.Source, server.Source = utilSource, catalogSource, serverSource
print("[F17 Hair 02] Registered five athletic styles for MyPlayer and Store.")
