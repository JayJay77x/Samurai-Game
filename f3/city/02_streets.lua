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

local streets = create("Folder", "Streets", cityRoot())
local tar = color(46, 49, 52)
local paving = color(153, 149, 140)
local lime = color(211, 205, 190)
local ivory = color(237, 229, 211)
local yellow = color(234, 177, 80)

local function pavingBlock(name, w, h, d, x, z, material, tint)
    return block(streets, name, w, h, d, x, h / 2, z, material, tint)
end

pavingBlock("StadiumAvenue", 80, 0.16, 257, 0, -368.5, "Asphalt", tar)
pavingBlock("MarketStreet", 840, 0.16, 54, 0, -524, "Asphalt", tar)
pavingBlock("WestLoop", 44, 0.16, 404, -398, -753, "Asphalt", tar)
pavingBlock("EastLoop", 44, 0.16, 404, 398, -753, "Asphalt", tar)
pavingBlock("SouthLoop", 840, 0.16, 46, 0, -978, "Asphalt", tar)
pavingBlock("SouthMarketWalk", 840, 0.55, 12, 0, -557, "Concrete", paving)

for _, side in {-1, 1} do
    pavingBlock("AvenueSidewalk", 20.8, 0.55, 257, side * 51.6, -368.5, "Concrete", paving)
    pavingBlock("AvenueCurb", 1.2, 0.63, 257, side * 40.6, -368.5, "Concrete", lime)
    pavingBlock("NorthMarketWalk", 358, 0.55, 11, side * 241, -491.5, "Concrete", paving)
    pavingBlock("LoopWalk", 13, 0.55, 404, side * 369.5, -753, "Concrete", paving)
    for _, z in {-281, -309, -337, -365, -393, -421, -449} do
        block(streets, "AvenueLaneDash", 0.46, 0.025, 12, side * 16, 0.1725, z, "Concrete", ivory, false)
    end
    for x = 50, 374, 24 do
        block(streets, "MarketLaneDash", 10, 0.025, 0.5, side * x, 0.1725, -524, "Concrete", yellow, false)
        block(streets, "LoopLaneDash", 10, 0.025, 0.5, side * x, 0.1725, -978, "Concrete", yellow, false)
    end
end
for _, z in {-251, -481} do
    for x = -34, 34, 8.5 do
        block(streets, "AvenueCrosswalk", 3.6, 0.03, 11, x, 0.175, z, "Concrete", ivory, false)
    end
end
for _, x in {-0.55, 0.55} do
    block(streets, "AvenueCenterLine", 0.4, 0.025, 205, x, 0.1725, -366, "Concrete", yellow, false)
end
for z = -545, -503, 6 do
    block(streets, "PlazaCrosswalk", 13, 0.03, 2.6, 0, 0.175, z, "Concrete", ivory, false)
end
