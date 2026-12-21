assert(game:GetService("RunService"):IsEdit(), "Run in Studio Edit mode")
local storage = game:GetService("ServerScriptService")
local server = assert(storage:FindFirstChild("CosmeticsServer"), "Install CosmeticsServer first")
assert(server:IsA("Script"), "CosmeticsServer must be a Script")
local source = server.Source
if source:find("-- f17 gear server", 1, true) then return end

local function replace(anchor, replacement)
	local first, last = source:find(anchor, 1, true)
	assert(first and not source:find(anchor, last + 1, true), "Unexpected CosmeticsServer source near: " .. anchor)
	source = source:sub(1, first - 1) .. replacement .. source:sub(last + 1)
end

local catalog = 'local CatalogMeta = require(root:WaitForChild("CatalogMeta"))'
replace(catalog, catalog .. [=[

-- f17 gear server
local GearPreview = require(root:WaitForChild("GearPreview"))
local FacePreferences = require(script.Parent:WaitForChild("GearFacePreferences"))
local lastGearAction = {}
]=])

local outfit = "local function applyOutfit(character: Instance, outfitId: string): boolean"
replace(outfit, outfit .. [=[

	if GearPreview.Apply(character, "Outfit", outfitId) then return true end
]=])

local player = "local function applyPlayerCosmetics(player: Player, character: Instance)"
replace(player, [=[
local function restoreGear(player, character)
	for _, category in { "Face", "Helmet", "Cleats", "Ball" } do
		local id = player:GetAttribute("Equipped" .. category)
		if type(id) == "string" and id ~= "" then GearPreview.Apply(character, category, id) end
	end
end

]=] .. player)
replace('\nend\n\ngetRemote.OnServerInvoke =', '\n\trestoreGear(player, character)\nend\n\ngetRemote.OnServerInvoke =')

local equipped = 'return {\n\t\tHairs = hairList,\n\t\tOutfits = outfitList,'
replace(equipped, 'local response = {\n\t\tHairs = hairList,\n\t\tOutfits = outfitList,')
replace('\nend\n\nequipRemote.OnServerEvent:Connect(', '\n\treturn GearPreview.AddToResponse(response, player)\nend\n\nequipRemote.OnServerEvent:Connect(')

local route = 'local catLower = string.lower(category)'
replace(route, [=[
if id == "" then
		local inferred = GearPreview.CategoryForId(category)
		if inferred then id, category = category, inferred end
	end
	local gearCategory = GearPreview.Category(category)
	if gearCategory and (gearCategory ~= "Outfit" or GearPreview.CategoryForId(id) == "Outfit") then
		local now = os.clock()
		if now - (lastGearAction[player.UserId] or -math.huge) < COOLDOWN_SEC then return end
		lastGearAction[player.UserId] = now
		if GearPreview.Apply(character, gearCategory, id) then
			player:SetAttribute("Equipped" .. gearCategory, id)
			if gearCategory == "Face" then FacePreferences.Save(player, id) end
			equipRemote:FireClient(player, { success = true, id = id, category = gearCategory })
			return
		elseif gearCategory ~= "Outfit" then
			equipRemote:FireClient(player, { success = false, id = id, category = gearCategory })
			return
		end
	end

	]=] .. route)

local join = "Players.PlayerAdded:Connect(function(player: Player)"
replace(join, [=[
local function onPlayerAdded(player: Player)
	task.spawn(function()
		local id = FacePreferences.Load(player)
		if not id or player.Parent ~= Players or player:GetAttribute("EquippedFace") ~= nil then return end
		if GearPreview.CategoryForId(id) ~= "Face" then return end
		player:SetAttribute("EquippedFace", id)
		if player.Character then GearPreview.Apply(player.Character, "Face", id) end
	end)
]=])
replace('\nend)\n\nPlayers.PlayerRemoving:Connect(', [=[

end
Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in Players:GetPlayers() do task.defer(onPlayerAdded, player) end

Players.PlayerRemoving:Connect(]=])
local cleanup = "Players.PlayerRemoving:Connect(function(player: Player)"
replace(cleanup, cleanup .. "\n\tlastGearAction[player.UserId] = nil")

server.Source = source
print("[f17 gear] Extended CosmeticsServer; legacy routes preserved")
