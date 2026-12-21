local run = game:GetService("RunService")
if run:IsRunning() or (game.PlaceId ~= 113912396823399 and game.PlaceId ~= 0) then
	warn("[GridironBackdrop][09] Run in Studio Edit mode on Gridiron only.")
	return
end

local stage = assert(workspace:FindFirstChild("GridironShowcaseStage"), "Run stage chunk 01 first.")
local turf = assert(stage:FindFirstChild("TurfField"), "Missing TurfField")
local origin = Vector3.new(stage:GetAttribute("OriginX"), stage:GetAttribute("OriginY"), stage:GetAttribute("OriginZ"))
local owner = "GridironEditableTurf09"
local function checkOwned(name)
	local node = turf:FindFirstChild(name)
	assert(not node or (node:IsA("Folder") and node:GetAttribute("ChunkOwner") == owner), name .. " is not owned by chunk 09")
	return node
end
local config = checkOwned("TurfConfig")
local oldPaint = checkOwned("TurfPaint")
if not config then
	config = Instance.new("Folder")
	config.Name = "TurfConfig"
	config:SetAttribute("ChunkOwner", owner)
	config.Parent = turf
end

local function setting(name, default)
	local value = config:GetAttribute(name)
	if value == nil then
		config:SetAttribute(name, default)
		return default
	end
	assert(typeof(value) == typeof(default), name .. " has an invalid attribute type")
	return value
end

local lightGreen = setting("LightGrass", Color3.fromRGB(55, 89, 36))
local darkGreen = setting("DarkGrass", Color3.fromRGB(40, 70, 31))
local stripeCount = math.clamp(math.round(setting("StripeCount", 14)), 1, 28)
local variation = math.clamp(setting("GrassVariation", 0.10), 0, 0.30)
local white = setting("PaintColor", Color3.fromRGB(247, 247, 238))
local borderWidth = math.clamp(setting("SidelineWidth", 0.45), 0.2, 1)

-- Refinish the existing playing surface without moving it or covering artwork.
for i = 1, 28 do
	local band = turf:FindFirstChild(string.format("TurfBand_%02d", i))
	if band and band:IsA("Part") and band:GetAttribute("MowStripe") then
		local isLight = math.floor((i - 1) * stripeCount / 28) % 2 == 0
		local shade = isLight and lightGreen or darkGreen
		local tint = variation * math.sin(i * 2.4)
		band.Material = Enum.Material.Grass
		band.Color = if tint < 0 then shade:Lerp(Color3.new(), -tint) else shade:Lerp(Color3.new(1, 1, 1), tint)
		band:SetAttribute("MowStripe", if isLight then "Light" else "Dark")
	end
end

local function finishPaint(part)
	part.Material = Enum.Material.Fabric
	part.Color = white
end

local lines = turf:FindFirstChild("YardLines")
if lines then
	for _, part in ipairs(lines:GetChildren()) do
		if not part:IsA("Part") then continue end
		if part.Name == "YardLine_Foreground" or part.Name:match("^YardLine_0[1-8]$") then
			finishPaint(part)
		elseif part.Name == "FieldNum_30" or part.Name == "FieldNum_40" then
			local surface = part:FindFirstChild("SurfaceGui")
			local label = surface and surface:FindFirstChild("TextLabel")
			if label and label:IsA("TextLabel") and label.Text == part.Name:sub(-2) then
				label.TextColor3 = white
				label.TextTransparency = 0.04
			end
		end
	end
end
local hashes = turf:FindFirstChild("HashMarks")
if hashes then
	for _, part in ipairs(hashes:GetChildren()) do
		if part.Name == "Hash" and part:IsA("Part") then finishPaint(part) end
	end
end

local paint = oldPaint
if not paint then
	paint = Instance.new("Folder")
	paint.Name = "TurfPaint"
	paint:SetAttribute("ChunkOwner", owner)
	paint.Parent = turf
end

-- Join the ends of the existing yard lines without extending into the end-zone apron.
for _, side in ipairs({ -1, 1 }) do
	local name = if side < 0 then "Sideline_L" else "Sideline_R"
	local border = paint:FindFirstChild(name)
	assert(not border or (border:IsA("Part") and border:GetAttribute("ChunkOwner") == owner), name .. " is not owned by chunk 09")
	if not border then
		border = Instance.new("Part")
		border.Name = name
		border:SetAttribute("ChunkOwner", owner)
	end
	border.Anchored = true
	border.CanCollide, border.CanTouch, border.CanQuery, border.CastShadow = false, false, false, false
	border.Size = Vector3.new(borderWidth, 0.032, 76)
	border.CFrame = CFrame.new(origin + Vector3.new(136 * side, 0.015, -26))
	finishPaint(border)
	border.Parent = paint
end

print("[GridironBackdrop][09] Refinished mow stripes and field paint.")
