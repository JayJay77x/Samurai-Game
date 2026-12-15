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
local function barberStation(inside, x, accent)
    local booth = create("Model", "BarberStation", inside)
    block(booth, "MirrorBacking", 10.5, 8, 0.48, 0, 8.5, -23.31, "Metal", trim)
    local mirror = block(booth, "BeveledMirror", 9.8, 7.3, 0.12, 0, 8.5, -23.02, "Glass", color(156, 184, 189))
    mirror.Reflectance = 0.43
    block(booth, "Workstation", 10.5, 3.2, 2.4, 0, 2.15, -22.3, "WoodPlanks", oak)
    block(booth, "Worktop", 10.65, 0.74, 2.65, 0, 4.12, -22.3, "Slate", trim)
    for i = 1, 4 do
        disk(booth, "ProductBottle", 0.38 + i * 0.06, 0.75 + i * 0.16,
            i * 0.8, 4.865 + i * 0.08, -22.5, "Glass", if i % 2 == 0 then accent else pale)
    end
    ground(booth, x, 0.55, 0)

    local chair = create("Model", "HydraulicBarberChair", inside)
    disk(chair, "ChairBase", 4.35, 0.3, 0, 0.15, 0, "Metal", trim)
    disk(chair, "HydraulicColumn", 0.94, 1.8, 0, 1.2, 0, "Metal", pale)
    block(chair, "SeatPan", 3.25, 0.38, 3.1, 0, 2.27, 0, "Metal", trim)
    ball(chair, "SeatCushion", 3.4, 0.9, 3.2, CFrame.new(0, 2.74, 0), "Slate", accent)
    ball(chair, "BackCushion", 3.25, 3.3, 0.95, CFrame.new(0, 4.03, -1.15) * CFrame.Angles(-0.13, 0, 0),
        "Slate", accent)
    rod(chair, "BackStay", Vector3.new(0, 2.32, -1.4), Vector3.new(0, 4.5, -1.36), 0.16, "Metal", trim)
    for _, side in {-1, 1} do
        rod(chair, "ArmSupport", Vector3.new(side * 1.6, 2.25, 0),
            Vector3.new(side * 1.75, 3.75, 0), 0.13, "Metal", pale)
        block(chair, "ArmPad", 0.55, 0.36, 2.15, side * 1.75, 3.75, 0, "Slate", accent)
    end
    rod(chair, "FootrestLink", Vector3.new(0, 2.2, 1.5), Vector3.new(0, 1.24, 2.28), 0.13, "Metal", pale)
    block(chair, "Footrest", 2.4, 0.27, 1.1, 0, 1.18, 2.26, "Metal", trim)
    ground(chair, x, 0.55, -15, math.pi)
end

room("Barbershop", function(inside, accent)
    counter(inside, accent, 16, 3, "Browse hairs and dreads")
    for _, x in {-19, -6.5, 9, 21.5} do barberStation(inside, x, accent) end
end)

room("CodeKiosk", function(inside, accent)
    counter(inside, accent, 16, -9, "Redeem a code")
    for _, x in {-20, -11} do
        local terminal = create("Model", "RewardTerminal", inside)
        disk(terminal, "TerminalFoot", 3.8, 0.36, 0, 0.18, 0, "Slate", trim)
        block(terminal, "Stem", 1.8, 3.6, 1.2, 0, 2.15, 0, "Metal", trim)
        block(terminal, "Console", 3.5, 2.35, 0.78, 0, 4.65, 0.05, "Metal", accent)
        block(terminal, "ScreenGlass", 3, 1.8, 0.1, 0, 4.69, 0.48, "Glass", color(92, 153, 136))
        block(terminal, "Reader", 2.6, 0.28, 0.7, 0, 3.45, 0.44, "Metal", pale)
        ground(terminal, x, 0.55, 8, math.rad(18))
    end
end)
