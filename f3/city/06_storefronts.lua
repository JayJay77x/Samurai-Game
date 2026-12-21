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
local specs = {
    {id = "GearAndApparel", title = "Gear & Apparel Shop", side = -1, z = -625,
        floor = "WoodPlanks", floorTint = color(161, 129, 94), brick = color(138, 86, 65), accent = color(49, 74, 62)},
    {id = "Barbershop", title = "Barbershop (Hairs & Dreads)", side = -1, z = -712,
        floor = "Slate", floorTint = color(121, 121, 116), brick = color(135, 106, 87), accent = color(58, 63, 71)},
    {id = "ProCleatsAndGloves", title = "Pro Cleats & Gloves", side = -1, z = -799,
        floor = "Concrete", floorTint = color(117, 119, 121), brick = color(106, 108, 105), accent = color(40, 62, 78)},
    {id = "CodeKiosk", title = "Code Kiosk / Rewards Booth", side = 1, z = -625,
        floor = "Slate", floorTint = color(133, 128, 115), brick = color(150, 111, 74), accent = color(103, 67, 43)},
    {id = "StadiumCafe", title = "Stadium Cafe / Lounge", side = 1, z = -755,
        floor = "WoodPlanks", floorTint = color(141, 111, 84), brick = color(126, 83, 69), accent = color(93, 54, 57)},
}
local function storefront(shops, spec)
    local shop = create("Model", spec.id, shops)
    shop:SetAttribute("DisplayName", spec.title)
    shop:SetAttribute("Accent", spec.accent)
    shop:SetAttribute("ShopId", spec.id)
    shop:SetAttribute("DoorWidth", 12)
    shop:SetAttribute("DoorHeight", 12)
    local trim = color(49, 54, 53)
    local plaster = color(211, 202, 180)
    local cream = color(242, 223, 185)
    local window = color(129, 161, 169)

    local function box(name, w, h, d, x, y, z, material, tint, collides)
        return block(shop, name, w, h, d, x, y, z, material, tint, collides)
    end

    box("Floor", 60, 0.55, 50, 0, 0.275, 0, spec.floor, spec.floorTint)
    box("RearBrick", 60, 18.45, 1.2, 0, 9.775, -24.4, "Brick", spec.brick)
    box("RearInterior", 57.6, 18.45, 0.25, 0, 9.775, -23.675, "Concrete", plaster)
    box("FacadeLintel", 60, 7, 1.2, 0, 15.5, 24.4, "Brick", spec.brick)
    for _, side in {-1, 1} do
        box("SideBrick", 1.2, 18.45, 47.6, side * 29.4, 9.775, 0, "Brick", spec.brick)
        box("SideInterior", 0.25, 18.45, 47.6, side * 28.675, 9.775, 0, "Concrete", plaster)
        box("FacadePier", 2.4, 11.45, 1.2, side * 28.8, 6.275, 24.4, "Brick", spec.brick)
        box("ShowWindowSill", 21.6, 2.45, 1.2, side * 16.8, 1.775, 24.4, "Concrete", spec.accent)
        local pane = box("ShowWindowGlass", 21.6, 9, 0.32, side * 16.8, 7.5, 24.4, "Glass", window)
        pane.Transparency = 0.58
        for _, x in {6.34, 13.2, 20.4, 27.2} do
            box("WindowMullion", 0.68, 9, 0.62, side * x, 7.5, 24.4, "Metal", trim)
        end
        box("WindowTransom", 21.6, 0.32, 0.62, side * 16.8, 10.5, 24.4, "Metal", trim)
        box("DoorJamb", 0.68, 11.45, 1.25, side * 6.34, 6.275, 24.4, "Metal", trim)
        box("FacadePilaster", 1.55, 18.45, 0.5, side * 28.8, 9.775, 25.15, "Slate", spec.accent)
    end
    box("RoofSlab", 60, 0.9, 50, 0, 19.45, 0, "Slate", trim)
    box("CrownMolding", 60, 0.45, 0.65, 0, 19.05, 25.05, "Concrete", spec.accent)
    box("AwningFascia", 55.3, 0.8, 4.6, 0, 12.5, 26.55, "Metal", spec.accent)
    for _, z in {-14, 5, 17} do
        for _, x in {-16, 16} do
            box("CeilingMount", 5, 0.45, 3, x, 18.775, z, "Metal", trim)
            local lens = box("CeilingLight", 4.45, 0.26, 2.5, x, 18.42, z, "Glass", cream)
            warmLight(lens, 29, 2.2)
        end
    end

    local sign = box("WallSign", 49, 4.5, 0.5, 0, 15.8, 25.19, "Metal", spec.accent)
    local surface = create("SurfaceGui", "StorefrontLettering", sign)
    surface.Face = Enum.NormalId.Back
    surface.CanvasSize = Vector2.new(1470, 135)
    local label = create("TextLabel", "ShopName", surface)
    label.Size = UDim2.fromScale(0.95, 1)
    label.Position = UDim2.fromScale(0.025, 0)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.GothamBold
    label.TextColor3 = cream
    label.TextScaled = true
    label.Text = spec.title

    local yaw = -spec.side * math.pi / 2
    local x = spec.side * 165
    shop:SetAttribute("BuildingFrame", CFrame.new(x, 0, spec.z) * CFrame.Angles(0, yaw, 0))
    ground(shop, x, 0, spec.z, yaw)
end

local shops = create("Folder", "Shops", cityRoot())
for _, spec in specs do storefront(shops, spec) end
