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

local landscape = create("Folder", "Landscape", cityRoot())
local optionalTreeAssetId = nil :: number?
local stone = color(151, 143, 124)
local dark = color(83, 80, 70)
local timber = color(147, 98, 63)
local bark = color(101, 75, 50)
local greens = {color(69, 102, 55), color(86, 122, 66), color(106, 132, 73)}

local treeTemplate
if optionalTreeAssetId then
    local ok, asset = pcall(function()
        return game:GetService("InsertService"):LoadAsset(optionalTreeAssetId)
    end)
    if ok and asset then
        local parts, simple = 0, true
        for _, object in asset:GetDescendants() do
            if object:IsA("BasePart") then
                parts += 1
            elseif not object:IsA("Model") and not object:IsA("Folder") then
                simple = false
            end
        end
        if simple and parts > 0 and parts <= 40 then
            local _, size = asset:GetBoundingBox()
            if size.X <= 16 and size.Z <= 16 and size.Y >= 6 and size.Y <= 25 then
                treeTemplate = asset
            end
        end
        if not treeTemplate then asset:Destroy() end
    end
end

local function planterTree(x, y, z, variant)
    local tree = create("Model", "TreePlanter", landscape)
    disk(tree, "PlanterFoot", 11, 0.45, 0, 0.225, 0, "Slate", dark)
    disk(tree, "PlanterBody", 10.7, 1.3, 0, 1.1, 0, "Concrete", stone)
    disk(tree, "PlanterRim", 11.3, 0.25, 0, 1.84, 0, "Concrete", stone)
    disk(tree, "Mulch", 9.6, 0.16, 0, 2.045, 0, "WoodPlanks", bark)
    if treeTemplate then
        local specimen = treeTemplate:Clone()
        specimen.Name = "Tree"
        CollectionService:AddTag(specimen, TAG)
        for _, item in specimen:GetDescendants() do
            CollectionService:AddTag(item, TAG)
            if item:IsA("BasePart") then
                item.Anchored = true
                item.Material = Enum.Material.Grass
            end
        end
        local bounds = specimen:GetBoundingBox()
        specimen:PivotTo(CFrame.new(-bounds.X, 0, -bounds.Z) * specimen:GetPivot())
        ground(specimen, 0, 2.125, 0)
        specimen.Parent = tree
    else
        local treeHeight = 9.5 + variant * 1.1
        rod(tree, "Trunk", Vector3.new(0, 2.05, 0), Vector3.new(0, treeHeight + 1, 0),
            0.67, "WoodPlanks", bark)
        for i = 1, 5 do
            local a = i * (math.pi * 2 / 5) + variant
            local endpoint = Vector3.new(math.cos(a) * 3.65, treeHeight + i % 2, math.sin(a) * 3.65)
            rod(tree, "Branch", Vector3.new(0, 5.8, 0), endpoint, 0.24, "WoodPlanks", bark)
            ball(tree, "CanopyLobe", 7.5, 6.6, 7.5, CFrame.new(endpoint),
                "Grass", greens[(i + variant) % #greens + 1])
        end
        ball(tree, "Crown", 9.6, 7.8, 9.6, CFrame.new(0, treeHeight + 3, 0), "Grass", greens[variant])
    end
    ground(tree, x, y, z)
end

local function bench(x, y, z, yaw)
    local model = create("Model", "PromenadeBench", landscape)
    for _, legX in {-3.3, 3.3} do
        for _, legZ in {-0.9, 0.9} do
            block(model, "Foot", 0.8, 0.24, 1.05, legX, 0.12, legZ, "Metal", dark)
            rod(model, "Leg", Vector3.new(legX, 0.19, legZ),
                Vector3.new(legX, 2.2, legZ * 0.83), 0.16, "Metal", dark)
        end
        block(model, "SeatBracket", 0.35, 0.24, 2.55, legX, 2.1, 0, "Metal", dark)
        rod(model, "BackBracket", Vector3.new(legX, 2, -0.9),
            Vector3.new(legX, 4.5, -1.42), 0.15, "Metal", dark)
    end
    for i = -2, 2 do
        block(model, "SeatSlat", 9.6, 0.28, 0.46, 0, 2.36, i * 0.49, "WoodPlanks", timber)
    end
    for i = 0, 2 do
        block(model, "BackSlat", 9.6, 0.48, 0.24, 0, 3.18 + i * 0.53, -1.12 - i * 0.09,
            "WoodPlanks", timber)
    end
    ground(model, x, y, z, yaw)
end

for _, side in {-1, 1} do
    local yaw = side * math.pi / 2
    for i, z in {-287, -332, -377, -422, -467} do
        planterTree(side * 55, 0.55, z, (i - 1) % 3 + 1)
    end
    for i, z in {-609, -653, -704, -755, -807} do
        planterTree(side * 95, 0.55, z, (i + 1) % 3 + 1)
        if i < 5 then bench(side * 93, 0.55, z - 15, -yaw) end
    end
    for i, z in {-587, -641, -695, -749, -803, -857, -911} do
        planterTree(side * 344, 0, z, (i - 1) % 3 + 1)
        planterTree(side * 283, 0, z, (i + 1) % 3 + 1)
    end
    for i, z in {-863, -898, -933} do
        planterTree(side * 35, 0, z, i)
        bench(side * 16, 0.55, z + 7, -yaw)
    end
end
if treeTemplate then treeTemplate:Destroy() end
