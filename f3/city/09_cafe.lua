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

local shops = assert(cityRoot():FindFirstChild("Shops"), "Run chunk 06 before furnishing shops")
local trim = color(52, 55, 56)
local oak = color(146, 105, 69)
local pale = color(211, 202, 185)

local function room(id, furnish)
    local shop = assert(shops:FindFirstChild(id), "Missing storefront " .. id)
    local inside = create("Model", "Interior", shop)
    furnish(inside, shop:GetAttribute("Accent"))
    inside:PivotTo(shop:GetAttribute("BuildingFrame") * inside:GetPivot())
end

local function counter(inside, accent, x, z, action)
    local model = create("Model", "ServiceCounter", inside)
    block(model, "Cabinet", 12, 3.7, 3.5, 0, 1.85, 0, "WoodPlanks", oak)
    local top = block(model, "StoneCountertop", 12.5, 0.42, 4, 0, 3.91, 0, "Slate", accent)
    block(model, "Register", 2.5, 1.05, 1.3, 3.3, 4.645, 0, "Metal", trim)
    local at = create("Attachment", "CustomerInteraction", top)
    at.Position = Vector3.new(0, 0.35, 1.65)
    local prompt = create("ProximityPrompt", "ShopPrompt", at)
    prompt.ActionText = action
    prompt.ObjectText = inside.Parent:GetAttribute("DisplayName")
    prompt.MaxActivationDistance = 8
    prompt:SetAttribute("ShopId", inside.Parent.Name)
    ground(model, x, 0.55, z)
end
local function diningSet(inside, x, z, accent)
    local tableModel = create("Model", "BistroTable", inside)
    disk(tableModel, "Foot", 3.15, 0.25, 0, 0.125, 0, "Metal", trim)
    disk(tableModel, "Pedestal", 0.59, 3.3, 0, 1.9, 0, "Metal", trim)
    disk(tableModel, "RoundTabletop", 5.2, 0.44, 0, 3.77, 0, "WoodPlanks", oak)
    disk(tableModel, "Coaster", 0.95, 0.09, 1.05, 4.035, 0.6, "Slate", accent)
    disk(tableModel, "CeramicMug", 0.69, 0.81, 1.05, 4.48, 0.6, "Concrete", pale)
    disk(tableModel, "Coffee", 0.54, 0.05, 1.05, 4.88, 0.6, "Slate", color(94, 61, 48))
    ground(tableModel, x, 0.55, z)
    for _, side in {-1, 1} do
        local chair = create("Model", "BistroChair", inside)
        for _, dx in {-0.91, 0.91} do
            for _, dz in {-0.83, 0.83} do
                rod(chair, "Leg", Vector3.new(dx, 0.12, dz), Vector3.new(dx * 0.85, 2.05, dz * 0.85),
                    0.15, "Metal", trim)
            end
            rod(chair, "BackSupport", Vector3.new(dx * 0.85, 1.75, -0.71),
                Vector3.new(dx, 4.05, -1.02), 0.14, "Metal", trim)
        end
        block(chair, "Cushion", 2.25, 0.34, 2.1, 0, 2.12, 0, "Slate", accent)
        block(chair, "Backrest", 2.25, 0.72, 0.31, 0, 3.74, -0.98, "WoodPlanks", oak)
        ground(chair, x + side * 4.05, 0.55, z, -side * math.pi / 2)
    end
end

room("StadiumCafe", function(inside, accent)
    counter(inside, accent, 17, -13, "Browse cafe")
    for _, x in {-16, 16} do
        for _, z in {7, 17} do diningSet(inside, x, z, accent) end
    end
    for _, x in {-19, -9} do
        local couch = create("Model", "LoungeBanquette", inside)
        block(couch, "Plinth", 8.4, 0.54, 3.3, 0, 0.27, 0, "WoodPlanks", oak)
        block(couch, "UpholsteredBase", 9, 1.65, 3.7, 0, 1.365, 0, "Slate", accent)
        for _, dx in {-2.2, 2.2} do
            block(couch, "SeatCushion", 4.25, 0.44, 3.33, dx, 2.4, 0.16, "Slate", accent)
            block(couch, "BackCushion", 4.25, 2.6, 0.7, dx, 3.5, -1.43, "Slate", accent)
        end
        ground(couch, x, 0.55, -21)
    end
end)
