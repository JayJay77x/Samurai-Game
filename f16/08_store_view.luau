-- 08_store_view.luau
-- Edit-mode idempotent chunk: builds StoreView (category bar, item grid, StarterCharacter StoreViewport).

local StarterGui = game:GetService("StarterGui")
local StarterPlayer = game:GetService("StarterPlayer")
local views = StarterGui:WaitForChild("GridironUI"):WaitForChild("Root"):WaitForChild("Views")

local old = views:FindFirstChild("StoreView")
if old then old:Destroy() end

local function corner(p: Instance, px: number)
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, px); c.Parent = p
end
local function stroke(p: Instance, hex: string, t: number, tr: number?)
	local s = Instance.new("UIStroke"); s.Color = Color3.fromHex(hex); s.Thickness = t; s.Transparency = tr or 0; s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = p
end

local function populateViewport(vp: ViewportFrame)
	for _, ch in ipairs(vp:GetChildren()) do
		if ch:IsA("WorldModel") or ch:IsA("Model") or ch:IsA("Camera") then ch:Destroy() end
	end
	local wm = Instance.new("WorldModel"); wm.Name = "WorldModel"; wm.Parent = vp
	local cam = Instance.new("Camera"); cam.Name = "ViewportCamera"; cam.FieldOfView = 34; cam.Parent = vp
	vp.CurrentCamera = cam
	local sc = StarterPlayer:FindFirstChild("StarterCharacter")
	if sc then
		local prev = sc.Archivable; sc.Archivable = true
		local clone = sc:Clone(); sc.Archivable = prev
		if clone then
			for _, d in ipairs(clone:GetDescendants()) do
				if d:IsA("BaseScript") or d:IsA("Sound") then d:Destroy()
				elseif d:IsA("BasePart") then d.Anchored = true end
			end
			clone.Name = "PreviewRig"; clone.Parent = wm
			local cf, sz = clone:GetBoundingBox()
			local dist = math.max(sz.Y * 1.48, 7.2)
			cam.CFrame = CFrame.lookAt(cf.Position + Vector3.new(0, sz.Y * 0.08, dist), cf.Position + Vector3.new(0, sz.Y * 0.02, 0))
		end
	end
end

local sv = Instance.new("Frame")
sv.Name = "StoreView"
sv.Size = UDim2.fromScale(1, 1)
sv.BackgroundTransparency = 1
sv.Visible = false
sv.Parent = views

local cb = Instance.new("Frame"); cb.Name = "CategoryBar"; cb.Size = UDim2.new(0.66, 0, 0, 34); cb.BackgroundTransparency = 1; cb.Parent = sv
local cl = Instance.new("UIListLayout"); cl.FillDirection = Enum.FillDirection.Horizontal; cl.Padding = UDim.new(0, 8); cl.Parent = cb

for i, cat in ipairs({ "ALL", "FREE", "JERSEYS", "SHORTS", "CLEATS", "GLOVES", "BALLS" }) do
	local b = Instance.new("TextButton"); b.Name = "Cat_" .. cat; b.Size = UDim2.fromOffset(80, 30)
	b.BackgroundColor3 = (i == 1) and Color3.fromHex("#FFFFFF") or Color3.fromHex("#121722"); b.BackgroundTransparency = (i == 1) and 0 or 0.18
	b.Font = Enum.Font.GothamBold; b.TextSize = 11; b.TextColor3 = (i == 1) and Color3.fromHex("#090D16") or Color3.fromHex("#CBD5E1")
	b.Text = cat; b.AutoButtonColor = false; b.LayoutOrder = i; b.Parent = cb; corner(b, 15); stroke(b, (i == 1) and "#FFFFFF" or "#293347", 1, 0.2)
end

local ig = Instance.new("ScrollingFrame"); ig.Name = "ItemGrid"; ig.Size = UDim2.new(0.66, 0, 1, -44); ig.Position = UDim2.fromOffset(0, 42)
ig.BackgroundTransparency = 1; ig.BorderSizePixel = 0; ig.ScrollBarThickness = 3; ig.CanvasSize = UDim2.fromOffset(0, 0); ig.AutomaticCanvasSize = Enum.AutomaticSize.Y; ig.Parent = sv
local igl = Instance.new("UIGridLayout"); igl.CellSize = UDim2.fromOffset(182, 168); igl.CellPadding = UDim2.fromOffset(12, 12); igl.SortOrder = Enum.SortOrder.LayoutOrder; igl.Parent = ig

local pc = Instance.new("Frame"); pc.Name = "PreviewCard"; pc.Size = UDim2.new(0.32, 0, 1, 0); pc.Position = UDim2.new(0.68, 0, 0, 0)
pc.BackgroundColor3 = Color3.fromHex("#0A0E17"); pc.BackgroundTransparency = 0.16; pc.Parent = sv; corner(pc, 16); stroke(pc, "#293347", 1.2, 0.15)

local pt = Instance.new("TextLabel"); pt.Size = UDim2.new(1, -24, 0, 22); pt.Position = UDim2.fromOffset(16, 14); pt.BackgroundTransparency = 1
pt.Font = Enum.Font.GothamBlack; pt.TextSize = 14; pt.RichText = true; pt.Text = "<i>LOCKER PREVIEW</i>"; pt.TextColor3 = Color3.fromHex("#FACC15"); pt.TextXAlignment = Enum.TextXAlignment.Left; pt.Parent = pc

local vp = Instance.new("ViewportFrame"); vp.Name = "StoreViewport"; vp.Size = UDim2.new(1, -24, 1, -100); vp.Position = UDim2.fromOffset(12, 38)
vp.BackgroundTransparency = 1; vp.LightColor = Color3.fromRGB(255, 248, 232); vp.Ambient = Color3.fromRGB(165, 185, 220); vp.Parent = pc
populateViewport(vp)

local eq = Instance.new("TextLabel"); eq.Name = "EquippedLabel"; eq.Size = UDim2.new(1, -24, 0, 18); eq.Position = UDim2.new(0, 12, 1, -54); eq.BackgroundTransparency = 1
eq.Font = Enum.Font.GothamBold; eq.TextSize = 11; eq.TextColor3 = Color3.fromHex("#CBD5E1"); eq.Text = "GD Starter Kit Equipped"; eq.Parent = pc

local rb = Instance.new("TextButton"); rb.Name = "RefreshRigBtn"; rb.Size = UDim2.new(1, -28, 0, 32); rb.Position = UDim2.new(0, 14, 1, -12); rb.AnchorPoint = Vector2.new(0, 1)
rb.BackgroundColor3 = Color3.fromHex("#1E2534"); rb.Font = Enum.Font.GothamBold; rb.TextSize = 11; rb.TextColor3 = Color3.fromHex("#F8FAFC"); rb.Text = "REFRESH PREVIEW"; rb.AutoButtonColor = false; rb.Parent = pc; corner(rb, 16)

print("[GridironUI 08] Built StoreView + StarterCharacter StoreViewport.")
