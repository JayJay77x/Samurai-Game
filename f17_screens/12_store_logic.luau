-- 12_store_logic.luau
-- Idempotent chunk: installs GridironUIModules.StoreLogic.

local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local old = mods:FindFirstChild("StoreLogic"); if old then old:Destroy() end

local src = [=[
local Icons = require(script.Parent:WaitForChild("ScreenIcons"))
local H = Color3.fromHex
local M = {}

local ACCENTS = { JERSEYS = "#3B82F6", SHORTS = "#22C55E", CLEATS = "#F97316", GLOVES = "#A855F7", BALLS = "#FACC15" }

local function commas(n: number): string
	local s = tostring(math.floor(tonumber(n) or 0))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (out:sub(1, 1) == ",") and out:sub(2) or out
end

function M.mount(ctx: { storeView: Frame, Remotes: any, toast: (string, string?) -> (), refreshViewports: () -> () })
	local sv, Remotes, toast = ctx.storeView, ctx.Remotes, ctx.toast
	local itemGrid = sv:WaitForChild("ItemGrid") :: ScrollingFrame
	local eqLabel = sv:WaitForChild("PreviewCard"):WaitForChild("EquippedLabel") :: TextLabel
	local equippedSet: { [string]: boolean } = { gd_starter_tee = true, gd_starter_shorts = true }
	local items: { any } = {}
	local selectedCat = "ALL"

	local function renderStore()
		for _, ch in ipairs(itemGrid:GetChildren()) do
			if not ch:IsA("UIGridLayout") and not ch:IsA("UIPadding") then ch:Destroy() end
		end
		local list = (#items > 0) and items or {
			{ id = "gd_starter_tee", name = "GD White Starter Tee", category = "JERSEYS", price = 0 },
			{ id = "gd_starter_shorts", name = "GD White Turf Shorts", category = "SHORTS", price = 0 },
			{ id = "gd_night_cleats", name = "Night Turf Cleats", category = "CLEATS", price = 0 },
			{ id = "gd_pro_gloves", name = "Pro Grip Gloves", category = "GLOVES", price = 250 },
			{ id = "gd_gold_jersey", name = "GD Gold Edition Jersey", category = "JERSEYS", price = 500 },
			{ id = "gd_game_ball", name = "Gridiron Pro Leather", category = "BALLS", price = 350 },
		}
		for i, item in ipairs(list) do
			local id = tostring(item.id or item.Id or item.Name or ("item_" .. i))
			local cat = string.upper(tostring(item.category or item.Category or item.Slot or "JERSEYS"))
			local price = tonumber(item.price or item.Price or item.Cost or 0) or 0
			if selectedCat == "ALL" or (selectedCat == "FREE" and price == 0) or cat == selectedCat then
				local acc = ACCENTS[cat] or "#FACC15"
				local isEq = equippedSet[id] == true
				local c = Instance.new("Frame"); c.BackgroundColor3 = H("#0D1320"); c.BackgroundTransparency = 0.08; c.LayoutOrder = i; c.Parent = itemGrid
				local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(0, 14); cr.Parent = c
				local st = Instance.new("UIStroke"); st.Color = H(isEq and "#22C55E" or "#29344A"); st.Thickness = isEq and 2 or 1.1; st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; st.Parent = c

				local ic = Icons.build(c, cat, acc, 40); ic.Position = UDim2.fromOffset(12, 12)
				local pill = Instance.new("TextLabel"); pill.Size = UDim2.fromOffset(74, 20); pill.Position = UDim2.new(1, -12, 0, 12); pill.AnchorPoint = Vector2.new(1, 0)
				pill.BackgroundColor3 = H(price == 0 and "#0F2D1E" or "#261F0B")
				pill.Font = Enum.Font.GothamBlack; pill.TextSize = 10; pill.TextColor3 = H(price == 0 and "#22C55E" or "#FACC15")
				pill.Text = price == 0 and "FREE" or (commas(price) .. " GD"); pill.Parent = c
				local pcr = Instance.new("UICorner"); pcr.CornerRadius = UDim.new(0, 10); pcr.Parent = pill

				local tg = Instance.new("TextLabel"); tg.Size = UDim2.new(1, -24, 0, 14); tg.Position = UDim2.fromOffset(12, 60); tg.BackgroundTransparency = 1
				tg.Font = Enum.Font.GothamBold; tg.TextSize = 10; tg.TextColor3 = H(acc); tg.Text = cat; tg.TextXAlignment = Enum.TextXAlignment.Left; tg.Parent = c

				local nm = Instance.new("TextLabel"); nm.Size = UDim2.new(1, -24, 0, 38); nm.Position = UDim2.fromOffset(12, 76); nm.BackgroundTransparency = 1
				nm.Font = Enum.Font.GothamBlack; nm.TextSize = 14; nm.TextWrapped = true; nm.TextColor3 = Color3.new(1, 1, 1); nm.Text = tostring(item.name or item.Name or id); nm.TextXAlignment = Enum.TextXAlignment.Left; nm.TextYAlignment = Enum.TextYAlignment.Top; nm.Parent = c

				local eq = Instance.new("TextButton"); eq.Size = UDim2.new(1, -24, 0, 32); eq.Position = UDim2.new(0, 12, 1, -12); eq.AnchorPoint = Vector2.new(0, 1)
				eq.BackgroundColor3 = H(isEq and "#13261E" or "#22C55E")
				eq.Font = Enum.Font.GothamBlack; eq.TextSize = 12; eq.TextColor3 = H(isEq and "#22C55E" or "#052E16")
				eq.Text = isEq and "EQUIPPED" or "EQUIP"; eq.AutoButtonColor = false; eq.Parent = c
				local ec = Instance.new("UICorner"); ec.CornerRadius = UDim.new(0, 16); ec.Parent = eq

				eq.MouseButton1Click:Connect(function()
					local eqCat = tostring(item.equipCat or (cat == "HAIR" and "Hair" or "Outfit"))
					local ok, res = Remotes.equipCosmetic(eqCat, id)
					if ok then
						equippedSet[id] = true
						eqLabel.Text = "Equipped: " .. tostring(item.name or id)
						renderStore(); ctx.refreshViewports()
					end
					toast(ok and ("Equipped " .. tostring(item.name or id)) or tostring(res or "Equip failed"), ok and "#22C55E" or "#F43F5E")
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
						o.BackgroundColor3 = on and Color3.new(1, 1, 1) or H("#111722")
						o.BackgroundTransparency = on and 0 or 0.14
						o.TextColor3 = H(on and "#090D16" or "#CBD5E1")
					end
				end
				renderStore()
			end)
		end
	end

	local function addItem(raw: any, defCat: string, eqCat: string, forceFree: boolean)
		if type(raw) ~= "table" then return end
		local id = tostring(raw.id or raw.Id or raw.Name or "")
		if id == "" then return end
		local rc = string.upper(tostring(raw.category or raw.Category or raw.Slot or ""))
		local uiCat = (rc == "" or rc == "OUTFIT" or rc == "CLOTHES" or rc == "HAIR") and defCat or rc
		local srvCat = (rc == "HAIR" or eqCat == "Hair") and "Hair" or "Outfit"
		table.insert(items, { id = id, name = tostring(raw.name or raw.Name or raw.displayName or id), category = uiCat, equipCat = srvCat, price = forceFree and 0 or (tonumber(raw.price or raw.Price or raw.Cost or 0) or 0) })
	end

	task.spawn(function()
		local cat = Remotes.getCosmeticsCatalog()
		if type(cat) == "table" then
			if type(cat.Hairs) == "table" or type(cat.Outfits) == "table" then
				for _, v in ipairs(cat.Outfits or {}) do addItem(v, "JERSEYS", "Outfit", false) end
				for _, v in ipairs(cat.Hairs or {}) do addItem(v, "GLOVES", "Hair", false) end
			else
				for k, v in pairs(cat) do if type(v) == "table" then v.id = v.id or tostring(k); addItem(v, "JERSEYS", "Outfit", false) end end
			end
		end
		local okF, free = Remotes.getFreeCosmetics()
		if okF and type(free) == "table" then
			if type(free.Equipped) == "table" then
				if free.Equipped.Outfit and free.Equipped.Outfit ~= "" then equippedSet[tostring(free.Equipped.Outfit)] = true end
				if free.Equipped.Hair and free.Equipped.Hair ~= "" then equippedSet[tostring(free.Equipped.Hair)] = true end
			end
			if type(free.Hairs) == "table" or type(free.Outfits) == "table" then
				for _, v in ipairs(free.Outfits or {}) do addItem(v, "JERSEYS", "Outfit", true) end
				for _, v in ipairs(free.Hairs or {}) do addItem(v, "GLOVES", "Hair", true) end
			else
				for k, v in pairs(free) do if k ~= "Equipped" and type(v) == "table" then v.id = v.id or tostring(k); addItem(v, "JERSEYS", "Outfit", true) end end
			end
		end
		renderStore()
	end)
end

return M
]=]

local m = Instance.new("ModuleScript"); m.Name = "StoreLogic"; m.Source = src; m.Parent = mods
print("[f17_screens 12] Installed StoreLogic.")
