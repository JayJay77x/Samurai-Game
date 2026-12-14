local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")
local TAG = "GridironCity"

local function create(className, name, parent)
    local object = Instance.new(className)
    object.Name = name
    CollectionService:AddTag(object, TAG)
    object.Parent = parent
    return object
end

local function cityRoot()
    local map = Workspace:FindFirstChild("Map")
    local city = map and map:FindFirstChild("CityCenter")
    assert(city and city:IsA("Model") and CollectionService:HasTag(city, TAG),
        "Run chunk 01 before building the CityCenter")
    return city
end

local function color(r, g, b)
    return Color3.fromRGB(r, g, b)
end

local function part(parent, name, size, frame, material, tint, shape, collides)
    local p = create("Part", name, parent)
    p.Anchored = true
    p.Size = size
    p.CFrame = frame
    p.Material = Enum.Material[material]
    p.Color = tint
    if shape then p.Shape = Enum.PartType[shape] end
    if collides == false then p.CanCollide = false end
    return p
end

local function block(parent, name, w, h, d, x, y, z, material, tint, collides)
    return part(parent, name, Vector3.new(w, h, d), CFrame.new(x, y, z), material, tint, nil, collides)
end

local function disk(parent, name, diameter, height, x, y, z, material, tint)
    return part(parent, name, Vector3.new(height, diameter, diameter),
        CFrame.new(x, y, z) * CFrame.Angles(0, 0, math.pi / 2), material, tint, "Cylinder")
end

local function ball(parent, name, w, h, d, frame, material, tint)
    return part(parent, name, Vector3.new(w, h, d), frame, material, tint, "Ball")
end

local function ground(model, x, y, z, yaw)
    local bounds, size = model:GetBoundingBox()
    model:PivotTo(CFrame.new(x, y - (bounds.Y - size.Y / 2), z)
        * CFrame.Angles(0, yaw or 0, 0) * model:GetPivot())
end

local plaza = create("Folder", "MainPlacePlaza", cityRoot())
local slate = color(120, 118, 115)
local pale = color(188, 178, 157)
local border = color(91, 88, 85)
local bronze = color(139, 103, 58)
local copper = color(171, 123, 67)

block(plaza, "PlazaPaving", 280, 0.55, 282, 0, 0.275, -704, "Cobblestone", slate)
block(plaza, "SouthPromenade", 46, 0.55, 117, 0, 0.275, -903.5, "Slate", slate)
for _, x in {-136, 136} do
    block(plaza, "PavingBorder", 1.5, 0.02, 282, x, 0.56, -704, "Slate", pale, false)
end
for _, z in {-568, -840} do
    block(plaza, "PavingBorder", 270, 0.02, 1.5, 0, 0.56, z, "Slate", pale, false)
end

local fountain = create("Model", "GridironFountain", plaza)
disk(fountain, "StoneApron", 61, 0.32, 0, 0.16, 0, "Slate", pale)
disk(fountain, "Basin", 50, 1.6, 0, 1.12, 0, "Concrete", border)
local water = disk(fountain, "WaterSurface", 47, 0.22, 0, 2.03, 0, "Glass", color(62, 137, 150))
water.Reflectance = 0.18
for i = 0, 31 do
    local angle = i * math.pi / 16
    part(fountain, "BasinCoping", Vector3.new(4.9, 0.75, 1.9),
        CFrame.Angles(0, angle, 0) * CFrame.new(0, 2.12, 24.15), "Concrete", pale)
end
disk(fountain, "PedestalFoot", 14, 0.6, 0, 2.28, 0, "Slate", border)
disk(fountain, "Pedestal", 10, 2.7, 0, 3.93, 0, "Concrete", pale)
disk(fountain, "Capital", 12, 0.8, 0, 5.68, 0, "Slate", border)
local tilt = CFrame.new(0, 11.9, 0) * CFrame.Angles(0, 0, math.rad(24))
ball(fountain, "BronzeFootball", 17, 12, 12, tilt, "Metal", bronze)
for i = -3, 3 do
    local y = 6 * math.sqrt(1 - (i * 0.95 / 8.5) ^ 2)
    part(fountain, "CrossStitch", Vector3.new(0.32, 0.22, 1.9),
        tilt * CFrame.new(i * 0.95, y, 0), "Metal", pale, nil, false)
end
part(fountain, "LongStitch", Vector3.new(6.3, 0.2, 0.32),
    tilt * CFrame.new(0, 5.66, 0), "Metal", pale, nil, false)
for i = 0, 7 do
    local angle = i * math.pi / 4
    local x, z = math.cos(angle) * 17, math.sin(angle) * 17
    local nozzle = disk(fountain, "BronzeNozzle", 1.3, 0.64, x, 2.35, z, "Metal", copper)
    local spray = create("ParticleEmitter", "FountainSpray", nozzle)
    spray.Color = ColorSequence.new(color(202, 237, 241))
    spray.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    spray.EmissionDirection = Enum.NormalId.Right
    spray.Acceleration = Vector3.new(0, -19, 0)
    spray.Speed = NumberRange.new(9, 11)
    spray.Lifetime = NumberRange.new(0.7, 1)
    spray.SpreadAngle = Vector2.new(10, 10)
    spray.Size = NumberSequence.new(0.28)
    spray.Rate = 16
end
ground(fountain, 0, 0.55, -704)

for i, position in {{-17, -601}, {17, -601}, {-17, -807}, {17, -807}} do
    local spawn = create("SpawnLocation", "CitySpawn" .. i, plaza)
    spawn.Anchored = true
    spawn.Neutral = true
    spawn.Duration = 0
    spawn.Size = Vector3.new(8, 0.18, 8)
    spawn.CFrame = CFrame.new(position[1], 0.64, position[2])
    spawn.Material = Enum.Material.Slate
    spawn.Transparency = 1
    spawn.CanCollide = false
end
