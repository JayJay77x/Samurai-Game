-- Chunk 02: Install ReplicatedStorage.GridironCosmetics.OutfitDetails (ModuleScript)
-- Run in Roblox Studio Edit mode via run_code (self-contained, idempotent, < 8KB)

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local root = ReplicatedStorage:FindFirstChild("GridironCosmetics")
if not root then
	root = Instance.new("Folder")
	root.Name = "GridironCosmetics"
	root.Parent = ReplicatedStorage
end

local outfitDetailsSource = [[
local OutfitDetails = {}

local FACES = {
	Enum.NormalId.Front,
	Enum.NormalId.Back,
	Enum.NormalId.Left,
	Enum.NormalId.Right,
	Enum.NormalId.Top,
	Enum.NormalId.Bottom,
}

function OutfitDetails.ClearTextures(part: BasePart)
	for _, c in ipairs(part:GetChildren()) do
		if c:IsA("Texture") and c.Name == "GridironFabricTex" then
			c:Destroy()
		end
	end
end

function OutfitDetails.ApplyFabricTex(part: BasePart, tint: Color3, texId: string, tile: number, trans: number)
	OutfitDetails.ClearTextures(part)
	for _, face in ipairs(FACES) do
		local t = Instance.new("Texture")
		t.Name = "GridironFabricTex"
		t.Face = face
		t.Texture = texId
		t.Color3 = tint
		t.StudsPerTileU = tile
		t.StudsPerTileV = tile
		t.Transparency = trans
		t.Parent = part
	end
end

local function weldPart(parent: Instance, host: BasePart, name: string, size: Vector3, offset: CFrame, color: Color3, mat: Enum.Material): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = color
	p.Material = mat
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.Anchored = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CFrame = host.CFrame * offset
	p.Parent = parent

	local w = Instance.new("WeldConstraint")
	w.Part0 = host
	w.Part1 = p
	w.Parent = p
	return p
end

local function addNumberGui(part: BasePart, face: Enum.NormalId, numText: string, textColor: Color3, labelText: string?)
	local sg = Instance.new("SurfaceGui")
	sg.Name = "GridironJerseyNum_" .. face.Name
	sg.Face = face
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 50
	sg.Parent = part

	if labelText then
		local lbl = Instance.new("TextLabel")
		lbl.Name = "Wordmark"
		lbl.BackgroundTransparency = 1
		lbl.Size = UDim2.new(1, 0, 0.25, 0)
		lbl.Position = UDim2.new(0, 0, 0.06, 0)
		lbl.Text = labelText
		lbl.TextColor3 = textColor
		lbl.TextScaled = true
		lbl.Font = Enum.Font.GothamBold
		lbl.Parent = sg
	end

	local num = Instance.new("TextLabel")
	num.Name = "Number"
	num.BackgroundTransparency = 1
	num.Size = UDim2.new(0.8, 0, 0.62, 0)
	num.Position = UDim2.new(0.1, 0, 0.3, 0)
	num.Text = numText
	num.TextColor3 = textColor
	num.TextScaled = true
	num.Font = Enum.Font.GothamBlack
	num.Parent = sg
end

function OutfitDetails.Build3DDetails(rig: Instance, primary: Color3, secondary: Color3, accent: Color3, jerseyNum: string, topStyle: string, texId: string)
	local details = Instance.new("Folder")
	details.Name = "GridironOutfitDetails"
	details.Parent = rig

	local ut = rig:FindFirstChild("UpperTorso")
	if ut and ut:IsA("BasePart") then
		local sx, sy, sz = ut.Size.X, ut.Size.Y, ut.Size.Z
		weldPart(details, ut, "Collar", Vector3.new(sx * 0.56, 0.16, sz * 0.86), CFrame.new(0, sy * 0.5, 0), accent, Enum.Material.Fabric)
		if topStyle == "Hoodie" then
			weldPart(details, ut, "HoodBack", Vector3.new(sx * 0.68, 0.42, 0.52), CFrame.new(0, sy * 0.44, sz * 0.56) * CFrame.Angles(math.rad(-18), 0, 0), primary, Enum.Material.Fabric)
			weldPart(details, ut, "KangarooPocket", Vector3.new(sx * 0.66, sy * 0.32, 0.12), CFrame.new(0, -sy * 0.28, -sz * 0.52), secondary, Enum.Material.Fabric)
			weldPart(details, ut, "DrawstringL", Vector3.new(0.05, 0.46, 0.05), CFrame.new(-0.14, sy * 0.22, -sz * 0.53), accent, Enum.Material.Fabric)
			weldPart(details, ut, "DrawstringR", Vector3.new(0.05, 0.46, 0.05), CFrame.new(0.14, sy * 0.22, -sz * 0.53), accent, Enum.Material.Fabric)
		else
			weldPart(details, ut, "ShoulderStripeL", Vector3.new(0.16, 0.12, sz * 1.04), CFrame.new(-sx * 0.44, sy * 0.46, 0), accent, Enum.Material.Fabric)
			weldPart(details, ut, "ShoulderStripeR", Vector3.new(0.16, 0.12, sz * 1.04), CFrame.new(sx * 0.44, sy * 0.46, 0), accent, Enum.Material.Fabric)
			local plate = weldPart(details, ut, "NumberPlate", Vector3.new(sx * 0.84, sy * 0.78, sz + 0.04), CFrame.new(0, -0.04, 0), primary, Enum.Material.Fabric)
			OutfitDetails.ApplyFabricTex(plate, accent, texId, 1.3, 0.84)
			addNumberGui(plate, Enum.NormalId.Front, jerseyNum, accent, "GRIDIRON")
			addNumberGui(plate, Enum.NormalId.Back, jerseyNum, accent, nil)
		end
	end

	local lt = rig:FindFirstChild("LowerTorso")
	if lt and lt:IsA("BasePart") then
		weldPart(details, lt, "Waistband", Vector3.new(lt.Size.X + 0.06, 0.18, lt.Size.Z + 0.06), CFrame.new(0, -lt.Size.Y * 0.2, 0), accent, Enum.Material.Fabric)
	end

	for _, legName in ipairs({ "LeftUpperLeg", "RightUpperLeg" }) do
		local leg = rig:FindFirstChild(legName)
		if leg and leg:IsA("BasePart") then
			local side = if legName == "LeftUpperLeg" then -1 else 1
			weldPart(details, leg, legName .. "_Stripe", Vector3.new(0.08, leg.Size.Y * 0.88, 0.18), CFrame.new(side * (leg.Size.X * 0.5 + 0.01), 0, 0), primary, Enum.Material.Fabric)
			if topStyle == "Compression" then
				weldPart(details, leg, legName .. "_ThighPad", Vector3.new(leg.Size.X * 0.72, leg.Size.Y * 0.45, 0.1), CFrame.new(0, 0.05, -leg.Size.Z * 0.51), accent, Enum.Material.Leather)
			end
		end
	end

	for _, footName in ipairs({ "LeftFoot", "RightFoot" }) do
		local foot = rig:FindFirstChild(footName)
		if foot and foot:IsA("BasePart") then
			local fx, fy, fz = foot.Size.X, foot.Size.Y, foot.Size.Z
			weldPart(details, foot, footName .. "_CleatUpper", Vector3.new(fx + 0.08, fy + 0.06, fz + 0.14), CFrame.new(0, 0.01, -0.04), secondary, Enum.Material.Leather)
			weldPart(details, foot, footName .. "_CleatStripe", Vector3.new(fx + 0.11, fy * 0.34, fz * 0.66), CFrame.new(0, 0.02, -0.04), primary, Enum.Material.Leather)
			weldPart(details, foot, footName .. "_Laces", Vector3.new(fx * 0.52, 0.05, fz * 0.45), CFrame.new(0, fy * 0.54, -0.06), accent, Enum.Material.Fabric)
			weldPart(details, foot, footName .. "_Sole", Vector3.new(fx + 0.1, 0.08, fz + 0.16), CFrame.new(0, -fy * 0.52, -0.04), accent, Enum.Material.Plastic)
		end
	end
end

return OutfitDetails
]]

local old = root:FindFirstChild("OutfitDetails")
if old then
	old:Destroy()
end
local mod = Instance.new("ModuleScript")
mod.Name = "OutfitDetails"
mod.Source = outfitDetailsSource
mod.Parent = root
print("[Chunk 02] Done: ReplicatedStorage.GridironCosmetics.OutfitDetails installed.")
