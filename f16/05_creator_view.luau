-- 05_creator_view.luau
-- Edit-mode idempotent chunk: builds 6-step CreatorView + ProfileViewport from StarterPlayer.StarterCharacter.

local StarterGui = game:GetService("StarterGui")
local StarterPlayer = game:GetService("StarterPlayer")
local views = StarterGui:WaitForChild("GridironUI"):WaitForChild("Root"):WaitForChild("Views")
local old = views:FindFirstChild("CreatorView")
if old then old:Destroy() end

local function mk(cls: string, parent: Instance, props: { [string]: any }): any
	local inst = Instance.new(cls)
	for k, v in pairs(props) do (inst :: any)[k] = v end
	inst.Parent = parent
	return inst
end
local function corner(p: Instance, px: number) mk("UICorner", p, { CornerRadius = UDim.new(0, px) }) end
local function stroke(p: Instance, hex: string, t: number, tr: number?)
	mk("UIStroke", p, { Color = Color3.fromHex(hex), Thickness = t, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

local function populateViewport(vp: ViewportFrame)
	for _, ch in ipairs(vp:GetChildren()) do
		if ch:IsA("WorldModel") or ch:IsA("Model") or ch:IsA("Camera") then ch:Destroy() end
	end
	local wm = mk("WorldModel", vp, { Name = "WorldModel" })
	local cam = mk("Camera", vp, { Name = "ViewportCamera", FieldOfView = 34 })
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

local cv = mk("Frame", views, { Name = "CreatorView", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false })
local sb = mk("Frame", cv, { Name = "StepBar", Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1 })
mk("UIListLayout", sb, { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Center })

for i, st in ipairs({ { "POSITION", 106 }, { "PLAY STYLE", 118 }, { "BODY", 88 }, { "LOOK", 88 }, { "RATINGS", 104 }, { "FINISH", 92 } }) do
	local p = mk("TextButton", sb, { Name = "Step_" .. i, Size = UDim2.fromOffset(st[2], 32), BackgroundColor3 = Color3.fromHex(i == 1 and "#FFFFFF" or "#121722"), BackgroundTransparency = i == 1 and 0 or 0.18, Text = "", AutoButtonColor = false, LayoutOrder = i })
	corner(p, 16); stroke(p, i == 1 and "#FFFFFF" or "#293347", 1, 0.2)
	local b = mk("TextLabel", p, { Name = "Badge", Size = UDim2.fromOffset(18, 18), Position = UDim2.new(0, 7, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = Color3.fromHex(i == 1 and "#090D16" or "#1F2937"), Font = Enum.Font.GothamBlack, TextSize = 10, TextColor3 = Color3.fromHex("#FFFFFF"), Text = tostring(i) })
	corner(b, 9)
	mk("TextLabel", p, { Name = "Label", Size = UDim2.new(1, -30, 1, 0), Position = UDim2.fromOffset(28, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.fromHex(i == 1 and "#090D16" or "#CBD5E1"), Text = st[1], TextXAlignment = Enum.TextXAlignment.Left })
end

local body = mk("Frame", cv, { Name = "Body", Size = UDim2.new(1, 0, 1, -94), Position = UDim2.fromOffset(0, 46), BackgroundTransparency = 1 })
mk("ScrollingFrame", body, { Name = "StepHost", Size = UDim2.new(0.39, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.fromOffset(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y })

local ctr = mk("Frame", body, { Name = "CenterStage", Size = UDim2.new(0.24, 0, 1, 0), Position = UDim2.new(0.395, 0, 0, 0), BackgroundTransparency = 1 })
local vp = mk("ViewportFrame", ctr, { Name = "ProfileViewport", Size = UDim2.new(1, 0, 1, -24), BackgroundTransparency = 1, LightColor = Color3.fromRGB(255, 248, 232), Ambient = Color3.fromRGB(165, 185, 220) })
populateViewport(vp)
mk("TextLabel", ctr, { Size = UDim2.new(1, 0, 0, 18), Position = UDim2.new(0, 0, 1, -18), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Color3.fromHex("#94A3B8"), Text = "Drag your player to turn him" })

local det = mk("Frame", body, { Name = "DetailCard", Size = UDim2.new(0.35, 0, 1, 0), Position = UDim2.new(0.65, 0, 0, 0), BackgroundColor3 = Color3.fromHex("#0A0E17"), BackgroundTransparency = 0.14 })
corner(det, 16); stroke(det, "#293347", 1.2, 0.15)
mk("UIPadding", det, { PaddingTop = UDim.new(0, 16), PaddingBottom = UDim.new(0, 16), PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 18) })
mk("TextLabel", det, { Name = "CategoryTag", Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.fromHex("#FACC15"), Text = "YOUR POSITION", TextXAlignment = Enum.TextXAlignment.Left })
mk("TextLabel", det, { Name = "DetailTitle", Size = UDim2.new(1, 0, 0, 28), Position = UDim2.fromOffset(0, 18), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 22, RichText = true, Text = "<i>Quarterback</i>", TextColor3 = Color3.fromHex("#FFFFFF"), TextXAlignment = Enum.TextXAlignment.Left })
mk("TextLabel", det, { Name = "DetailDesc", Size = UDim2.new(1, 0, 0, 42), Position = UDim2.fromOffset(0, 50), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12, TextWrapped = true, TextColor3 = Color3.fromHex("#CBD5E1"), Text = "Throws the ball to teammates.", TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top })
local db = mk("ScrollingFrame", det, { Name = "DetailBody", Size = UDim2.new(1, 0, 1, -104), Position = UDim2.fromOffset(0, 98), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.fromOffset(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y })
mk("UIListLayout", db, { Padding = UDim.new(0, 10) })

local ft = mk("Frame", cv, { Name = "CreatorFooter", Size = UDim2.new(1, 0, 0, 38), Position = UDim2.new(0, 0, 1, -38), BackgroundTransparency = 1 })
local function fBtn(n: string, t: string, bg: string, fg: string, pos: UDim2, anc: Vector2, w: number, vis: boolean)
	local b = mk("TextButton", ft, { Name = n, Size = UDim2.fromOffset(w, 36), Position = pos, AnchorPoint = anc, BackgroundColor3 = Color3.fromHex(bg), Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.fromHex(fg), Text = t, AutoButtonColor = false, Visible = vis })
	corner(b, 18)
end
fBtn("AutoSpendBtn", "Auto Spend", "#121722", "#F8FAFC", UDim2.fromOffset(0, 0), Vector2.new(0, 0), 112, false)
fBtn("ResetBtn", "Reset", "#121722", "#CBD5E1", UDim2.fromOffset(120, 0), Vector2.new(0, 0), 82, false)
fBtn("StepBackBtn", "Back", "#E11D48", "#FFFFFF", UDim2.new(0.5, 0, 0, 0), Vector2.new(0.5, 0), 140, true)
fBtn("StepNextBtn", "Next", "#22C55E", "#052E16", UDim2.new(1, 0, 0, 0), Vector2.new(1, 0), 140, true)
mk("TextLabel", ft, { Name = "PointsHint", Size = UDim2.fromOffset(140, 36), Position = UDim2.new(1, -150, 0, 0), AnchorPoint = Vector2.new(1, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = Color3.fromHex("#94A3B8"), Text = "", TextXAlignment = Enum.TextXAlignment.Right })

print("[GridironUI 05] Built CreatorView.")
