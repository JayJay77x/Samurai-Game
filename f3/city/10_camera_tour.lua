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

local module = create("ModuleScript", "CameraTour", cityRoot())
module.Source = [=[
local tour = {}

function tour.GetCameraTour()
    return {
        {Name = "01 Stadium Avenue", CFrame = CFrame.lookAt(Vector3.new(0, 23, -257), Vector3.new(0, 10, -540))},
        {Name = "02 District Overview", CFrame = CFrame.lookAt(Vector3.new(236, 162, -450), Vector3.new(0, 0, -735))},
        {Name = "03 Fountain and Plaza", CFrame = CFrame.lookAt(Vector3.new(48, 16, -638), Vector3.new(0, 6, -704))},
        {Name = "04 West Shopfronts", CFrame = CFrame.lookAt(Vector3.new(-111, 12, -596), Vector3.new(-145, 7, -717))},
        {Name = "05 Gear Interior", CFrame = CFrame.lookAt(Vector3.new(-144, 7, -625), Vector3.new(-185, 5, -635))},
        {Name = "06 East Cafeside", CFrame = CFrame.lookAt(Vector3.new(110, 11, -796), Vector3.new(144, 8, -737))},
    }
end

return tour
]=]
