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
local function shelf(inside, x, z, accent, product)
    local display = create("Model", "MerchandiseShelves", inside)
    for _, dx in {-4.5, 4.5} do
        block(display, "Upright", 0.42, 8.5, 2.9, dx, 4.25, 0, "Metal", trim)
    end
    for i = 1, 3 do
        local y = 1.65 + (i - 1) * 2.6
        block(display, "DisplayShelf", 9.4, 0.35, 2.9, 0, y, 0, "WoodPlanks", oak)
        for j = -1, 1 do
            local u = j * 2.75
            if product == "Shirts" then
                for k = 1, 3 do
                    block(display, "FoldedJersey", 2.25, 0.18, 1.65, u, y + 0.085 + k * 0.18, 0,
                        "Concrete", if (i + j + k) % 2 == 0 then accent else pale)
                end
            elseif i < 3 then
                block(display, "Outsole", 0.97, 0.24, 1.85, u, y + 0.295, 0, "Concrete", pale)
                ball(display, "CleatUpper", 0.95, 0.67, 1.67, CFrame.new(u, y + 0.55, 0), "Slate", accent)
                ball(display, "Heel", 0.83, 0.73, 0.72, CFrame.new(u, y + 0.83, -0.43), "Slate", accent)
            else
                ball(display, "GlovePalm", 0.85, 0.4, 1.09, CFrame.new(u, y + 0.32, -0.32), "Concrete", accent)
                for f = 0, 3 do
                    ball(display, "GloveFinger", 0.19, 0.28, 0.65 - f * 0.055,
                        CFrame.new(u - 0.31 + f * 0.205, y + 0.29, 0.325), "Slate", pale)
                end
            end
        end
    end
    ground(display, x, 0.55, z)
end

local function mannequin(inside, x, z, tint, yaw)
    local model = create("Model", "JerseyMannequin", inside)
    disk(model, "DisplayBase", 4.9, 0.36, 0, 0.18, 0, "Slate", trim)
    for _, side in {-1, 1} do
        ball(model, "Shoe", 0.91, 0.52, 1.6, CFrame.new(side * 0.61, 0.56, 0.2), "Metal", trim)
        rod(model, "Leg", Vector3.new(side * 0.61, 0.65, 0), Vector3.new(side * 0.55, 3.35, 0),
            0.39, "Concrete", pale)
        rod(model, "Arm", Vector3.new(side * 1.4, 4.9, 0), Vector3.new(side * 1.82, 3.35, 0.12),
            0.27, "Concrete", pale)
        ball(model, "ShoulderPad", 1.05, 0.95, 1.2, CFrame.new(side * 1.2, 5.03, 0), "Slate", tint)
    end
    ball(model, "JerseyTorso", 2.72, 2.8, 1.22, CFrame.new(0, 4.24, 0), "Concrete", tint)
    disk(model, "Neck", 0.63, 0.48, 0, 5.64, 0, "Concrete", pale)
    ball(model, "Head", 1.12, 1.42, 1.1, CFrame.new(0, 6.35, 0), "Concrete", pale)
    ground(model, x, 0.55, z, yaw)
end

room("GearAndApparel", function(inside, accent)
    counter(inside, accent, 16, -13, "Browse gear")
    for _, z in {-17, -6} do shelf(inside, -19, z, accent, "Shirts") end
    mannequin(inside, -17, 17, accent, 0.2)
    mannequin(inside, 17, 17, color(132, 65, 56), -0.25)
end)

room("ProCleatsAndGloves", function(inside, accent)
    counter(inside, accent, 16, -13, "Browse cleats and gloves")
    for _, x in {-18, 18} do
        for _, z in {14, 2} do shelf(inside, x, z, accent, "Cleats") end
    end
end)
