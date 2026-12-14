-- Studio command bar, edit mode. Polish f15 named courts and preserve existing queue triggers.
local cs = game:GetService("CollectionService")
local map = assert(workspace:FindFirstChild("Map"), "Missing Workspace.Map")
local park = assert(map:FindFirstChild("Park"), "Install f15 park first")
local courts = assert(park:FindFirstChild("Courts"), "Install f15 named courts first")
local rgb = Color3.fromRGB
local V3 = Vector3.new
local EM = Enum.Material
local padColor = { Home = rgb(93, 163, 206), Away = rgb(232, 153, 85) }

local function asPart(instance)
	return if instance and instance:IsA("BasePart") then instance else nil
end

local function upsert(parent, class, name)
	local item = parent:FindFirstChild(name) or Instance.new(class)
	assert(item:IsA(class), "Unexpected " .. name .. " class")
	item.Name, item.Parent = name, parent
	cs:AddTag(item, "GridironPark")
	return item
end

local function paint(line, color)
	line.Color, line.Material = color, EM.SmoothPlastic
	line.CanCollide, line.CanTouch, line.CanQuery, line.CastShadow = false, false, false, false
end

local function decorate(pad, courtId, team, slot, supportY)
	local cf, size = pad.CFrame, pad.Size
	pad.Anchored, pad.CanCollide, pad.Transparency, pad.CastShadow = true, true, 0, false
	pad.Material, pad.Color = EM.Concrete, rgb(37, 44, 46)
	pad.Size = V3(size.X, 0.16, size.Z)
	pad.CFrame = cf + V3(0, supportY + 0.08 - cf.Position.Y, 0)
	pad:SetAttribute("GotNextCourt", courtId)
	pad:SetAttribute("GotNextTeam", team)
	pad:SetAttribute("GotNextSlot", slot)
	for _, d in ipairs(pad:GetDescendants()) do
		if d:IsA("BillboardGui") or (d:IsA("SurfaceGui") and d.Name ~= "GotNextMark") or d:IsA("Light") then
			d.Enabled = false
		elseif d:IsA("ProximityPrompt") then
			d.RequiresLineOfSight = false
		end
	end
	local face = upsert(pad, "SurfaceGui", "GotNextMark")
	face.Face, face.Enabled, face.LightInfluence, face.AlwaysOnTop = Enum.NormalId.Top, true, 0.25, false
	face.CanvasSize = Vector2.new(320, 320)
	local label = upsert(face, "TextLabel", "Slot")
	label.Size, label.Position = UDim2.fromScale(0.88, 0.88), UDim2.fromScale(0.06, 0.06)
	label.Text, label.TextColor3 = ("GOT NEXT\n%s %02d"):format(team:upper(), slot), padColor[team]
	label.BackgroundTransparency, label.TextScaled, label.Font = 1, true, Enum.Font.GothamBold
	local border = upsert(label, "UIStroke", "Rim")
	border.ApplyStrokeMode, border.Color, border.Thickness = Enum.ApplyStrokeMode.Border, padColor[team], 3
end

local polished = 0
for _, court in ipairs(courts:GetChildren()) do
	local mode = court:GetAttribute("CourtMode")
	local teamSize = if type(mode) == "string" then tonumber(mode:match("^([1-4])v[1-4]$")) else nil
	if court:GetAttribute("ParkCourt") == true and teamSize then
		local apron = assert(asPart(court:FindFirstChild("Apron")), court.Name .. " has no apron")
		local supportY = apron.CFrame.Position.Y + apron.Size.Y / 2
		local top
		for i = 0, 9 do
			local band = assert(asPart(court:FindFirstChild("Band_" .. i)), court.Name .. " has missing turf bands")
			band.Material, band.Color = EM.Grass, if i % 2 == 0 then rgb(67, 109, 56) else rgb(56, 94, 48)
			top = band.CFrame.Position.Y + band.Size.Y / 2
		end
		for _, p in ipairs(court:GetChildren()) do
			if p:IsA("BasePart") then
				if p.Name:match("^YL_%d+$") or table.find({ "SideN", "SideS", "EndW", "EndE" }, p.Name) then
					paint(p, rgb(246, 244, 229))
					p.Transparency = 0
					p.CFrame = p.CFrame + V3(0, top + p.Size.Y / 2 - p.CFrame.Position.Y, 0)
				elseif p.Name:match("^Swirl_%d+$") or p.Name == "MidGD" then
					p.Transparency, p.CanCollide, p.CanTouch, p.CanQuery = 1, false, false, false
					for _, gui in ipairs(p:GetChildren()) do
						if gui:IsA("SurfaceGui") then gui.Enabled = false end
					end
				end
			end
		end

		local home = assert(asPart(court:FindFirstChild("QueuePad_1")), court.Name .. " has no home queue pad")
		local away = assert(asPart(court:FindFirstChild("QueuePad_2")), court.Name .. " has no away queue pad")
		local spacing = 5.5
		for idx, existing in ipairs({ home, away }) do
			local team = if idx == 1 then "Home" else "Away"
			local sign = if idx == 1 then -1 else 1
			local x, z = existing.CFrame.Position.X, existing.CFrame.Position.Z
			existing.Size = V3(4.8, existing.Size.Y, 4.8)
			decorate(existing, court.Name, team, 1, supportY)
			for slot = 2, teamSize do
				local pad = upsert(court, "Part", ("GotNext_%s_%d"):format(team, slot))
				pad.Size, pad.CFrame = V3(4.8, 0.16, 4.8), CFrame.new(x, supportY, z + sign * spacing * (slot - 1))
				pad:SetAttribute("ParkCourt", true)
				pad:SetAttribute("CourtName", court:GetAttribute("CourtName"))
				pad:SetAttribute("CourtMode", mode)
				decorate(pad, court.Name, team, slot, supportY)
			end
		end
		polished += 1
	end
end
assert(polished > 0, "No named f15 courts found")

for _, model in ipairs(park:GetChildren()) do
	local legacy = model:FindFirstChild("GotNextPads")
	if legacy then
		for _, pad in ipairs(legacy:GetChildren()) do
			if pad:IsA("BasePart") then
				local team, slot = pad:GetAttribute("GotNextTeam"), pad:GetAttribute("GotNextSlot")
				if padColor[team] and type(slot) == "number" then
					decorate(pad, pad:GetAttribute("GotNextCourt"), team, slot, 0)
				elseif pad.Name:match("^GotNextPad_.+_R[NSEW]$") then
					pad.Transparency, pad.CanCollide = 1, false
				end
			end
		end
	end
end
print(("[Gridiron f17] Polished turf and Got Next on %d named courts"):format(polished))
