assert(game:GetService("RunService"):IsEdit(), "Run in Studio Edit mode")
local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local store = mods:WaitForChild("StoreLogic")
local source = store.Source
if source:find("-- f17 gear store", 1, true) then return end

local function replace(anchor, replacement)
	local first, last = source:find(anchor, 1, true)
	assert(first and not source:find(anchor, last + 1, true), "Unexpected PR #4 StoreLogic source near: " .. anchor)
	source = source:sub(1, first - 1) .. replacement .. source:sub(last + 1)
end

local icons = 'local Icons = require(script.Parent:WaitForChild("ScreenIcons"))'
replace(icons, icons .. [=[

-- f17 gear store
local GearView = require(script.Parent:WaitForChild("GearView"))
local player = game:GetService("Players").LocalPlayer
]=])
local selection = 'local selectedCat = "ALL"'
replace(selection, selection .. [=[

	local lockerOnly, seen, equippedByCategory = false, {}, {}
	local pc = sv:WaitForChild("PreviewCard")
	local vp = pc:WaitForChild("StoreViewport")
	local refreshBtn = pc:WaitForChild("RefreshRigBtn")
	local lockerBtn = refreshBtn:Clone()
	lockerBtn.Name, lockerBtn.Text = "LockerModeBtn", "OPEN LOCKER"
	lockerBtn.Size = UDim2.new(0.5, -18, refreshBtn.Size.Y.Scale, refreshBtn.Size.Y.Offset)
	refreshBtn.Size = lockerBtn.Size
	refreshBtn.Position = UDim2.new(0.5, 4, refreshBtn.Position.Y.Scale, refreshBtn.Position.Y.Offset)
	lockerBtn.Parent = pc

	local function markEquipped(category, id)
		local old = equippedByCategory[category]
		if old then equippedSet[old] = nil end
		equippedByCategory[category] = id
		if id and id ~= "" then equippedSet[id] = true end
	end
]=])
local condition = 'if selectedCat == "ALL" or (selectedCat == "FREE" and price == 0) or cat == selectedCat then'
replace(condition, 'if (not lockerOnly or (#items > 0 and (price == 0 or equippedSet[id]))) and (' ..
	'selectedCat == "ALL" or (selectedCat == "FREE" and price == 0) or cat == selectedCat) then')

local equip = "eq.MouseButton1Click:Connect(function()"
replace(equip, [=[
local equipCategory = item.equipCat
				if equipCategory and GearView.CanPreview(equipCategory, id) then
					local preview = eq:Clone()
					preview.Name, preview.Text = "Preview", "PREVIEW"
					preview.AnchorPoint, preview.Position = Vector2.zero, UDim2.fromOffset(12, 113)
					preview.Size = UDim2.new(1, -24, 0, 21)
					preview.BackgroundColor3, preview.TextColor3, preview.TextSize = H("#1E293B"), H("#E2E8F0"), 10
					preview.Parent = c
					preview.Activated:Connect(function()
						GearView.Select(vp, equipCategory, id)
						ctx.refreshViewports()
						eqLabel.Text = "Previewing: " .. tostring(item.name or id)
					end)
				end

				]=] .. equip)
local call = "local ok, res = Remotes.equipCosmetic(eqCat, id)"
replace(call, [=[
if GearView.IsPBR(eqCat, id) then
						eq.Text = "EQUIPPING…"
						GearView.Equip(eqCat, id, function(ok)
							if not ok then
								if eq.Parent then eq.Text = "RETRY EQUIP" end
								toast("Could not equip " .. tostring(item.name or id), "#F43F5E")
								return
							end
							markEquipped(eqCat, id)
							GearView.Select(vp, if eqCat == "Ball" then eqCat else nil, if eqCat == "Ball" then id else nil)
							eqLabel.Text = "Equipped: " .. tostring(item.name or id)
							renderStore(); ctx.refreshViewports()
							toast("Equipped " .. tostring(item.name or id), "#22C55E")
						end)
						return
					end
					]=] .. call)
replace("equippedSet[id] = true\n\t\t\t\t\t\teqLabel", "markEquipped(eqCat, id)\n\t\t\t\t\t\teqLabel")

local filter = 'for _, b in ipairs(sv:WaitForChild("CategoryBar"):GetChildren()) do'
replace(filter, [=[
lockerBtn.Activated:Connect(function()
		lockerOnly = not lockerOnly
		lockerBtn.Text = lockerOnly and "BACK TO STORE" or "OPEN LOCKER"
		eqLabel.Text = lockerOnly and "Locker · free and equipped gear" or "Store · browse all gear"
		renderStore()
	end)
	for _, category in { "Outfit", "Hair", "Face", "Helmet", "Cleats", "Ball" } do
		local attr = "Equipped" .. category
		player:GetAttributeChangedSignal(attr):Connect(function()
			markEquipped(category, player:GetAttribute(attr))
			renderStore()
			if sv.Visible then ctx.refreshViewports() end
		end)
	end

	]=] .. filter)

local oldCat = 'local srvCat = (rc == "HAIR" or eqCat == "Hair") and "Hair" or "Outfit"'
replace(oldCat, [=[
local gearCats = { FACE = "FACES", HELMET = "HELMETS", CLEATS = "CLEATS", BALL = "BALLS" }
		uiCat = gearCats[rc] or uiCat
		local srvCat = if rc == "HAIR" then "Hair" else eqCat
		local key = srvCat .. ":" .. id
		if seen[key] then return end
		seen[key] = true
]=])
local group = 'if free.Equipped.Outfit and free.Equipped.Outfit ~= "" then equippedSet[tostring(free.Equipped.Outfit)] = true end\n\t\t\t\tif free.Equipped.Hair and free.Equipped.Hair ~= "" then equippedSet[tostring(free.Equipped.Hair)] = true end'
replace(group, [=[
for _, category in { "Outfit", "Hair", "Face", "Helmet", "Cleats", "Ball" } do
					markEquipped(category, player:GetAttribute("Equipped" .. category) or free.Equipped[category])
				end]=])
local hair = 'for _, v in ipairs(free.Hairs or {}) do addItem(v, "GLOVES", "Hair", true) end'
replace(hair, hair .. [=[

				for _, category in { "Face", "Helmet", "Cleats", "Ball" } do
					local key = if category == "Cleats" then category else category .. "s"
					for _, v in ipairs(free[key] or {}) do addItem(v, key:upper(), category, true) end
				end
]=])

store.Source = source
print("[f17 gear] Patched PR #4 Store and Locker without rebuilding the layout")
