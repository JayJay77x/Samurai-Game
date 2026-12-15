-- 15_store_logic.luau
-- Edit-mode idempotent chunk: installs GridironUIModules.StoreLogic (GridironCosmetics, GetFreeCosmetics, EquipCosmetic).

local StarterGui = game:GetService("StarterGui")
local mods = StarterGui:WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local old = mods:FindFirstChild("StoreLogic")
if old then old:Destroy() end

local src = [=[
local M = {}

local function commas(n: number): string
	local s = tostring(math.floor(tonumber(n) or 0))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (out:sub(1, 1) == ",") and out:sub(2) or out
end

function M.mount(ctx: { storeView: Frame, Remotes: any, toast: (string, string?) -> (), refreshViewports: () -> () })
	local sv, Remotes, toast = ctx.storeView, ctx.Remotes, ctx.toast
	local itemGrid = sv:WaitForChild("ItemGrid") :: ScrollingFrame
	local eqLabel = sv:WaitForChild("PreviewCard"):WaitForChild("EquippedLabel") :: TextLabel
	local equippedSet: { [string]: boolean } = {}
	local items: { any } = {}
	local selectedCat = "ALL"

	local function renderStore()
		for _, ch in ipairs(itemGrid:GetChildren()) do
			if not ch:IsA("UIGridLayout") then ch:Destroy() end
		end
		local list = (#items > 0) and items or {
			{ id = "gd_starter_tee", name = "GD White Tee", category = "JERSEYS", price = 0 },
			{ id = "gd_starter_shorts", name = "GD White Shorts", category = "SHORTS", price = 0 },
			{ id = "gd_night_cleats", name = "Night Turf Cleats", category = "CLEATS", price = 0 },
			{ id = "gd_pro_gloves", name = "Pro Grip Gloves", category = "GLOVES", price = 250 },
		}
		for i, item in ipairs(list) do
			local id = tostring(item.id or item.Id or item.Name or ("item_" .. i))
			local cat = string.upper(tostring(item.category or item.Category or item.Slot or "ALL"))
			local price = tonumber(item.price or item.Price or item.Cost or 0) or 0
			if selectedCat == "ALL" or (selectedCat == "FREE" and price == 0) or cat == selectedCat then
				local c = Instance.new("Frame"); c.BackgroundColor3 = Color3.fromHex("#0D121C"); c.BackgroundTransparency = 0.1; c.LayoutOrder = i; c.Parent = itemGrid
				local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(0, 14); cr.Parent = c
				local st = Instance.new("UIStroke"); st.Color = equippedSet[id] and Color3.fromHex("#22C55E") or Color3.fromHex("#293347"); st.Thickness = equippedSet[id] and 1.8 or 1; st.Parent = c

				local tg = Instance.new("TextLabel"); tg.Size = UDim2.new(1, -20, 0, 16); tg.Position = UDim2.fromOffset(12, 12); tg.BackgroundTransparency = 1
				tg.Font = Enum.Font.GothamBold; tg.TextSize = 10; tg.TextColor3 = Color3.fromHex("#FACC15"); tg.Text = cat .. (price == 0 and " · FREE" or (" · " .. commas(price) .. " GD")); tg.TextXAlignment = Enum.TextXAlignment.Left; tg.Parent = c

				local nm = Instance.new("TextLabel"); nm.Size = UDim2.new(1, -20, 0, 42); nm.Position = UDim2.fromOffset(12, 32); nm.BackgroundTransparency = 1
				nm.Font = Enum.Font.GothamBlack; nm.TextSize = 15; nm.TextWrapped = true; nm.TextColor3 = Color3.fromHex("#FFFFFF"); nm.Text = tostring(item.name or item.Name or id); nm.TextXAlignment = Enum.TextXAlignment.Left; nm.Parent = c

				local eq = Instance.new("TextButton"); eq.Size = UDim2.new(1, -24, 0, 32); eq.Position = UDim2.new(0, 12, 1, -12); eq.AnchorPoint = Vector2.new(0, 1)
				eq.BackgroundColor3 = equippedSet[id] and Color3.fromHex("#1E293B") or Color3.fromHex("#22C55E")
				eq.Font = Enum.Font.GothamBlack; eq.TextSize = 12; eq.TextColor3 = equippedSet[id] and Color3.fromHex("#22C55E") or Color3.fromHex("#052E16")
				eq.Text = equippedSet[id] and "EQUIPPED" or "EQUIP"; eq.AutoButtonColor = false; eq.Parent = c
				local ec = Instance.new("UICorner"); ec.CornerRadius = UDim.new(0, 16); ec.Parent = eq

				eq.MouseButton1Click:Connect(function()
					local ok, res = Remotes.equipCosmetic(id, cat)
					equippedSet[id] = true
					eqLabel.Text = "Equipped: " .. tostring(item.name or id)
					renderStore()
					ctx.refreshViewports()
					toast(ok and ("Equipped " .. tostring(item.name or id)) or tostring(res or "Equip requested"), "#22C55E")
				end)
			end
		end
	end

	for _, b in ipairs(sv:WaitForChild("CategoryBar"):GetChildren()) do
		if b:IsA("TextButton") then
			b.MouseButton1Click:Connect(function()
				selectedCat = b.Text
				for _, o in ipairs(sv.CategoryBar:GetChildren()) do
					if o:IsA("TextButton") then
						local on = (o == b)
						o.BackgroundColor3 = on and Color3.fromHex("#FFFFFF") or Color3.fromHex("#121722")
						o.TextColor3 = on and Color3.fromHex("#090D16") or Color3.fromHex("#CBD5E1")
					end
				end
				renderStore()
			end)
		end
	end

	task.spawn(function()
		local cat = Remotes.getCosmeticsCatalog()
		if type(cat) == "table" then
			for k, v in pairs(cat) do if type(v) == "table" then v.id = v.id or tostring(k); table.insert(items, v) end end
		end
		local okF, free = Remotes.getFreeCosmetics()
		if okF and type(free) == "table" then
			for k, v in pairs(free) do if type(v) == "table" then v.id = v.id or tostring(k); v.price = 0; table.insert(items, v) end end
		end
		renderStore()
	end)
end

return M
]=]

local m = Instance.new("ModuleScript"); m.Name = "StoreLogic"; m.Source = src; m.Parent = mods
print("[GridironUI 15] Installed StoreLogic.")
