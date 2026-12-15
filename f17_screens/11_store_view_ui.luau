-- 11_store_view_ui.luau
-- Edit-mode idempotent chunk: rebuilds Root.Views.StoreView (full-viewport unclipped 3-column
-- item grid, category filter bar, and crisp HRP-framed StarterCharacter StoreViewport).

local StarterGui = game:GetService("StarterGui")
local StarterPlayer = game:GetService("StarterPlayer")
local views = StarterGui:WaitForChild("GridironUI"):WaitForChild("Root"):WaitForChild("Views")
local old = views:FindFirstChild("StoreView")
if old then old:Destroy() end

local function mk(cls: string, p: Instance, pr: { [string]: any }): any
	local i = Instance.new(cls)
	for k, v in pairs(pr) do (i :: any)[k] = v end
	i.Parent = p; return i
end
local function cr(p: Instance, n: number) mk("UICorner", p, { CornerRadius = UDim.new(0, n) }) end
local function st(p: Instance, h: string, t: number, tr: number?)
	mk("UIStroke", p, { Color = Color3.fromHex(h), Thickness = t, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

local function populateViewport(vp: ViewportFrame)
	local wm = mk("WorldModel", vp, { Name = "WorldModel" })
	local cam = mk("Camera", vp, { Name = "ViewportCamera", FieldOfView = 32 })
	vp.CurrentCamera = cam
	local sc = StarterPlayer:FindFirstChild("StarterCharacter") or workspace:FindFirstChild("football player rig 2")
	if not sc then return end
	local prev = sc.Archivable; sc.Archivable = true
	local clone = sc:Clone(); sc.Archivable = prev
	if not clone then return end
	local hrp0 = (clone:FindFirstChild("HumanoidRootPart") or clone:FindFirstChild("UpperTorso")) :: BasePart?
	local refPos = hrp0 and hrp0.Position or nil
	for _, c in ipairs(clone:GetChildren()) do if c:IsA("BodyColors") then c:Destroy() end end
	for _, d in ipairs(clone:GetDescendants()) do
		if d:IsA("BaseScript") or d:IsA("Sound") or d:IsA("BillboardGui") or d:IsA("PointLight") then d:Destroy()
		elseif d:IsA("BasePart") then
			if refPos and (d.Position - refPos).Magnitude > 12 then d:Destroy()
			else
				d.Anchored = true; d.CanCollide = false
				if string.find(string.lower(d.Name), "brow", 1, true) then
					d.Color = Color3.fromRGB(28, 22, 20); d.Material = Enum.Material.SmoothPlastic
				end
			end
		end
	end
	clone.Name = "PreviewRig"; clone.Parent = wm
	local hrp = (clone:FindFirstChild("HumanoidRootPart") or clone:FindFirstChild("UpperTorso") or clone.PrimaryPart) :: BasePart?
	local center = hrp and hrp.Position or clone:GetBoundingBox().Position
	local fwd = hrp and hrp.CFrame.LookVector or Vector3.new(0, 0, -1)
	local eye = center + (CFrame.Angles(0, math.rad(-14), 0):VectorToWorldSpace(fwd) * 8.2) + Vector3.new(0, 0.35, 0)
	cam.CFrame = CFrame.lookAt(eye, center + Vector3.new(0, 0.15, 0))
end

local sv = mk("Frame", views, { Name = "StoreView", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false })
local cb = mk("Frame", sv, { Name = "CategoryBar", Size = UDim2.new(0.65, 0, 0, 34), BackgroundTransparency = 1 })
mk("UIListLayout", cb, { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 7), VerticalAlignment = Enum.VerticalAlignment.Center })

for i, cat in ipairs({ { "ALL", 60 }, { "FREE", 64 }, { "JERSEYS", 84 }, { "SHORTS", 78 }, { "CLEATS", 76 }, { "GLOVES", 78 }, { "BALLS", 70 } }) do
	local b = mk("TextButton", cb, { Name = "Cat_" .. cat[1], Size = UDim2.fromOffset(cat[2], 30), BackgroundColor3 = Color3.fromHex(i == 1 and "#FFFFFF" or "#111722"), BackgroundTransparency = i == 1 and 0 or 0.14, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.fromHex(i == 1 and "#090D16" or "#CBD5E1"), Text = cat[1], AutoButtonColor = false, LayoutOrder = i })
	cr(b, 15); st(b, i == 1 and "#FFFFFF" or "#29344A", 1.1, i == 1 and 0 or 0.2)
end

local ig = mk("ScrollingFrame", sv, { Name = "ItemGrid", Size = UDim2.new(0.65, 0, 1, -44), Position = UDim2.fromOffset(0, 42), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.fromOffset(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y })
mk("UIPadding", ig, { PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 6) })
mk("UIGridLayout", ig, { CellSize = UDim2.new(0.316, 0, 0, 178), CellPadding = UDim2.new(0.024, 0, 0, 12), SortOrder = Enum.SortOrder.LayoutOrder })

local pc = mk("Frame", sv, { Name = "PreviewCard", Size = UDim2.new(0.33, 0, 1, 0), Position = UDim2.new(0.67, 0, 0, 0), BackgroundColor3 = Color3.fromHex("#090E18"), BackgroundTransparency = 0.1 })
cr(pc, 16); st(pc, "#2A354D", 1.3, 0.12)
mk("TextLabel", pc, { Size = UDim2.new(1, -32, 0, 22), Position = UDim2.fromOffset(18, 14), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 14, RichText = true, Text = "<i>LOCKER PREVIEW</i>", TextColor3 = Color3.fromHex("#FACC15"), TextXAlignment = Enum.TextXAlignment.Left })
mk("TextLabel", pc, { Size = UDim2.new(1, -32, 0, 14), Position = UDim2.fromOffset(18, 35), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = Color3.fromHex("#94A3B8"), Text = "Drag to rotate your player", TextXAlignment = Enum.TextXAlignment.Left })

local vp = mk("ViewportFrame", pc, { Name = "StoreViewport", Size = UDim2.new(1, -24, 1, -130), Position = UDim2.fromOffset(12, 52), BackgroundTransparency = 1, LightColor = Color3.fromRGB(255, 250, 242), Ambient = Color3.fromRGB(186, 196, 214), LightDirection = Vector3.new(-0.35, -0.75, -0.95) })
populateViewport(vp)

mk("TextLabel", pc, { Name = "EquippedLabel", Size = UDim2.new(1, -28, 0, 20), Position = UDim2.new(0, 14, 1, -58), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.fromHex("#E2E8F0"), Text = "GD Starter Kit Equipped" })
local rb = mk("TextButton", pc, { Name = "RefreshRigBtn", Size = UDim2.new(1, -28, 0, 34), Position = UDim2.new(0, 14, 1, -14), AnchorPoint = Vector2.new(0, 1), BackgroundColor3 = Color3.fromHex("#1E293B"), Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.fromHex("#F8FAFC"), Text = "REFRESH PREVIEW", AutoButtonColor = false })
cr(rb, 17); st(rb, "#334155", 1, 0.2)

print("[f17_screens 11] Rebuilt StoreView.")
