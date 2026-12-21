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

local map = Workspace:FindFirstChild("Map")
local previous = map and map:FindFirstChild("CityCenter")
if previous then
    assert(CollectionService:HasTag(previous, TAG), "CityCenter already exists without the GridironCity tag")
    for _, object in previous:GetDescendants() do
        assert(CollectionService:HasTag(object, TAG) and not CollectionService:HasTag(object, "GridironPark")
            and object.Name ~= "FootballField" and object.Name ~= "StarterGui",
            "CityCenter contains protected or untagged content; move it out before rebuilding")
    end
    assert(not CollectionService:HasTag(previous, "GridironPark"), "CityCenter is protected by GridironPark")
    previous:Destroy()
end
if not map then map = create("Folder", "Map", Workspace) end
local city = create("Model", "CityCenter", map)
local grade = create("Folder", "Ground", city)
block(grade, "CityFoundation", 900, 2, 650, 0, -1, -725, "Grass", color(71, 91, 59))
block(grade, "StadiumApproachFoundation", 128, 2, 160, 0, -1, -320, "Concrete", color(141, 139, 131))
