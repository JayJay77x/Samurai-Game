-- f17_gameplay/07a_cosmetics_server.luau
-- Edit-mode idempotent chunk (<8KB): upgrades CosmeticsServer onto DataSystems.DataManager
-- with ownership checks on priced outfits/gear and ProfileLoaded re-apply on join.

local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")

for _, d in ipairs({ { "RemoteFunction", "GetFreeCosmetics" }, { "RemoteEvent", "EquipCosmetic" } }) do
	local ex = RS:FindFirstChild(d[2])
	if not (ex and ex:IsA(d[1])) then
		if ex then ex:Destroy() end
		local r = Instance.new(d[1]); r.Name = d[2]; r.Parent = RS
	end
end

local oldSrv = SSS:FindFirstChild("CosmeticsServer")
if oldSrv then oldSrv:Destroy() end

local srv = Instance.new("Script")
srv.Name = "CosmeticsServer"
srv.Source = [=[
local Players = game:GetService("Players")
local Http = game:GetService("HttpService")
local RS = game:GetService("ReplicatedStorage")
local SSS = game:GetService("ServerScriptService")

local root = RS:WaitForChild("GridironCosmetics")
local hairsF, outfitsF, gearF = root:FindFirstChild("Hairs"), root:WaitForChild("Outfits"), root:FindFirstChild("Gear")
local SkinToneUtil = require(root:WaitForChild("SkinToneUtil"))
local OutfitUtil = require(root:WaitForChild("OutfitUtil"))
local GearUtil = require(root:WaitForChild("GearUtil"))
local CatalogMeta = require(root:WaitForChild("CatalogMeta"))
local hMod = root:FindFirstChild("HairEquipUtil")
local HairUtil = if hMod and hMod:IsA("ModuleScript") then require(hMod) else nil
local dsF = SSS:FindFirstChild("DataSystems")
local dmMod = dsF and dsF:FindFirstChild("DataManager")
local DM = if dmMod and dmMod:IsA("ModuleScript") then require(dmMod) else nil

local getRem = RS:WaitForChild("GetFreeCosmetics") :: RemoteFunction
local eqRem = RS:WaitForChild("EquipCosmetic") :: RemoteEvent
local lastAct: { [number]: number } = {}

local function resolveOutfit(id: string): Instance?
	local m = (CatalogMeta.LegacyAliases and CatalogMeta.LegacyAliases[id]) or id
	return outfitsF:FindFirstChild(m) or outfitsF:FindFirstChild(CatalogMeta.DefaultOutfit)
end

local function isOwned(pl: Player, item: Instance?): boolean
	if not item then return false end
	local price = tonumber(item:GetAttribute("Price")) or 0
	if price <= 0 or item:GetAttribute("IsFree") == true then return true end
	local prof = DM and DM.GetProfile(pl)
	return prof ~= nil and type(prof.OwnedItems) == "table" and prof.OwnedItems[item.Name] == true
end

local function applyAll(pl: Player, ch: Instance)
	local sk = pl:GetAttribute("SkinTone")
	if typeof(sk) == "Color3" then SkinToneUtil.SetSkinTone(ch, sk, true) else SkinToneUtil.SyncFaceParts(ch) end
	local of = resolveOutfit(tostring(pl:GetAttribute("EquippedOutfit") or CatalogMeta.DefaultOutfit))
	if of and isOwned(pl, of) then OutfitUtil.ApplyOutfit(ch, of) end
	local sh = tostring(pl:GetAttribute("EquippedHair") or "")
	if HairUtil and sh ~= "" then
		local hc = pl:GetAttribute("EquippedHairColor")
		HairUtil.EquipHair(ch, sh, if typeof(hc) == "Color3" then hc else nil)
	end
	local gj = pl:GetAttribute("EquippedGearJSON")
	if type(gj) == "string" and #gj > 2 then
		local ok, t = pcall(Http.JSONDecode, Http, gj)
		if ok and type(t) == "table" then GearUtil.ApplyGearTable(ch, t) end
	end
end

getRem.OnServerInvoke = function(pl: Player)
	local hairs, outfits, gear = {}, {}, {}
	if hairsF then
		for _, id in ipairs(CatalogMeta.HairOrder) do
			local a = hairsF:FindFirstChild(id)
			if a then table.insert(hairs, { id = a.Name, name = tostring(a:GetAttribute("DisplayName") or a.Name), category = "Hair", price = 0, free = true }) end
		end
	end
	for _, id in ipairs(CatalogMeta.OutfitOrder) do
		local f = outfitsF:FindFirstChild(id)
		if f then table.insert(outfits, { id = f.Name, name = tostring(f:GetAttribute("DisplayName") or f.Name), category = "Outfit", price = tonumber(f:GetAttribute("Price")) or 0, free = f:GetAttribute("IsFree") ~= false, primaryColor = f:GetAttribute("PrimaryColor"), secondaryColor = f:GetAttribute("SecondaryColor"), accentColor = f:GetAttribute("AccentColor") }) end
	end
	if gearF then
		for _, f in ipairs(gearF:GetChildren()) do
			table.insert(gear, { id = f.Name, name = tostring(f:GetAttribute("DisplayName") or f.Name), slot = tostring(f:GetAttribute("Slot") or ""), category = "Gear", price = tonumber(f:GetAttribute("Price")) or 0, free = f:GetAttribute("IsFree") ~= false })
		end
	end
	return { Hairs = hairs, Outfits = outfits, Gear = gear, Equipped = { Hair = tostring(pl:GetAttribute("EquippedHair") or ""), FacialHair = tostring(pl:GetAttribute("EquippedFacialHair") or "None"), Outfit = tostring(pl:GetAttribute("EquippedOutfit") or CatalogMeta.DefaultOutfit), SkinTone = pl:GetAttribute("SkinTone") } }
end

eqRem.OnServerEvent:Connect(function(pl: Player, a1: any, a2: any, a3: any)
	local now = os.clock()
	if lastAct[pl.UserId] and (now - lastAct[pl.UserId]) < 0.15 then return end
	lastAct[pl.UserId] = now
	local cat, id, slot, col = "", "", "", nil
	if typeof(a1) == "table" then
		cat, id, slot = tostring(a1.category or a1.Category or ""), tostring(a1.id or a1.Id or ""), tostring(a1.slot or a1.Slot or "")
		if tostring(a1.action or "") == "Unequip" then id = "" end
		if typeof(a1.color) == "Color3" then col = a1.color end
	else
		cat, id = tostring(a1 or ""), tostring(a2 or "")
		if typeof(a3) == "Color3" then col = a3 end
	end
	local ch, low = pl.Character, string.lower(cat)
	if low == "skintone" and typeof(col) == "Color3" then
		pl:SetAttribute("SkinTone", col); if ch then SkinToneUtil.SetSkinTone(ch, col, true) end
		if DM then DM.ApplyClientPatch(pl, { SkinTone = col }) end
	elseif low == "hair" then
		local v = (string.lower(id) == "none") and "" or id
		pl:SetAttribute("EquippedHair", v); if col then pl:SetAttribute("EquippedHairColor", col) end
		if ch and HairUtil then HairUtil.EquipHair(ch, v, col) end
		if DM then DM.ApplyClientPatch(pl, { Hair = v, HairColor = col }) end
	elseif low == "facialhair" then
		pl:SetAttribute("EquippedFacialHair", id)
		if DM then DM.ApplyClientPatch(pl, { FacialHair = id, FacialHairColor = col }) end
	elseif low == "outfit" or low == "clothes" then
		local of = resolveOutfit(id)
		if of and isOwned(pl, of) then
			pl:SetAttribute("EquippedOutfit", of.Name); if ch then OutfitUtil.ApplyOutfit(ch, of) end
			if DM then DM.ApplyClientPatch(pl, { EquippedOutfit = of.Name }) end
		end
	elseif low == "gear" and slot ~= "" then
		local gi = (id == "") and nil or (gearF and gearF:FindFirstChild(id))
		if id == "" or isOwned(pl, gi) then
			if ch then GearUtil.ApplySlot(ch, slot, id) end
			if DM then DM.ApplyClientPatch(pl, { EquippedGear = { [slot] = id } }) end
		end
	end
end)

Players.PlayerAdded:Connect(function(p)
	p.CharacterAdded:Connect(function(c) task.defer(applyAll, p, c) end)
	p:GetAttributeChangedSignal("ProfileLoaded"):Connect(function()
		if p:GetAttribute("ProfileLoaded") == true and p.Character then applyAll(p, p.Character) end
	end)
	if p.Character then applyAll(p, p.Character) end
end)
Players.PlayerRemoving:Connect(function(p) lastAct[p.UserId] = nil end)
]=]
srv.Parent = SSS
print("[f17_gameplay 07a] Upgraded CosmeticsServer onto DataSystems.DataManager.")
