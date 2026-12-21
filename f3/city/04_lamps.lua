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

local function disk(parent, name, diameter, height, x, y, z, material, tint)
    return part(parent, name, Vector3.new(height, diameter, diameter),
        CFrame.new(x, y, z) * CFrame.Angles(0, 0, math.pi / 2), material, tint, "Cylinder")
end

local function ball(parent, name, w, h, d, frame, material, tint)
    return part(parent, name, Vector3.new(w, h, d), frame, material, tint, "Ball")
end

local function rod(parent, name, a, b, radius, material, tint)
    local axis = (b - a).Unit
    local up = math.abs(axis.Y) > 0.98 and Vector3.zAxis or Vector3.yAxis
    return part(parent, name, Vector3.new((b - a).Magnitude, radius * 2, radius * 2),
        CFrame.fromMatrix((a + b) / 2, axis, (up - axis * axis:Dot(up)).Unit), material, tint, "Cylinder")
end

local function ground(model, x, y, z, yaw)
    local bounds, size = model:GetBoundingBox()
    model:PivotTo(CFrame.new(x, y - (bounds.Y - size.Y / 2), z)
        * CFrame.Angles(0, yaw or 0, 0) * model:GetPivot())
end

local function warmLight(parent, range, brightness)
    local light = create("PointLight", "WarmLight", parent)
    light.Color = color(255, 222, 166)
    light.Range = range
    light.Brightness = brightness
    light.Shadows = true
end
local lighting = create("Folder", "StreetLighting", cityRoot())
local iron = color(58, 62, 59)
local brass = color(149, 112, 63)
local cream = color(255, 217, 151)

local function streetlamp(x, y, z, yaw)
    local lamp = create("Model", "LanternStreetlamp", lighting)
    disk(lamp, "StonePlinth", 3.05, 0.45, 0, 0.225, 0, "Slate", iron)
    disk(lamp, "ColumnBase", 1.4, 3.1, 0, 2, 0, "Metal", iron)
    disk(lamp, "Column", 0.65, 15.3, 0, 10.15, 0, "Metal", iron)
    for _, height in {0.6, 2.8, 13.8, 16.6} do
        disk(lamp, "ColumnCollar", if height < 3 then 1.65 else 0.9, 0.22,
            0, height, 0, "Metal", brass)
    end
    rod(lamp, "Arm", Vector3.new(0, 16.2, 0), Vector3.new(3.5, 16.2, 0), 0.19, "Metal", iron)
    rod(lamp, "Brace", Vector3.new(0, 14.1, 0), Vector3.new(2.75, 16.2, 0), 0.14, "Metal", iron)
    ball(lamp, "PoleFinial", 1.05, 1.25, 1.05, CFrame.new(0, 18, 0), "Metal", brass)
    disk(lamp, "LanternHat", 2.65, 0.35, 3.4, 16.02, 0, "Metal", iron)
    local lens = ball(lamp, "LanternLens", 2, 2.2, 2, CFrame.new(3.4, 14.9, 0), "Glass", cream)
    warmLight(lens, 34, 2.5)
    for _, offset in {-0.83, 0.83} do
        rod(lamp, "LanternRib", Vector3.new(3.4, 15.9, offset),
            Vector3.new(3.4, 14, offset * 0.6), 0.1, "Metal", iron)
    end
    disk(lamp, "LanternBase", 1.4, 0.23, 3.4, 13.9, 0, "Metal", iron)
    ground(lamp, x, y, z, yaw)
end

for _, side in {-1, 1} do
    local yaw = if side == 1 then math.pi else 0
    for _, z in {-267, -312, -357, -402, -447, -491} do
        streetlamp(side * 45, 0.55, z, yaw)
    end
    for _, x in {95, 183, 275, 365} do
        streetlamp(side * x, 0.55, -555, -math.pi / 2)
    end
    for _, z in {-590, -668, -746, -825} do
        streetlamp(side * 79, 0.55, z, yaw)
    end
    for _, z in {-600, -690, -780, -870, -925} do
        streetlamp(side * 372, 0.55, z, yaw + math.pi)
    end
    streetlamp(side * 18, 0.55, -909, yaw)
end
