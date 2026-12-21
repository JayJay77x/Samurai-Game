assert(game.PlaceId == 113912396823399, "Open the Gridiron place before installing Rep")
assert(game:GetService("RunService"):IsEdit(), "Install Rep in Studio Edit mode")
local replicated = game:GetService("ReplicatedStorage")
local scripts = game:GetService("ServerScriptService")
local storage = game:GetService("ServerStorage")
local stage = storage:FindFirstChild("_GridironRepInstall_12d04c38f2babdaf")
assert(not stage or stage:IsA("Folder"), "Rep installer staging name is already in use")

local function checkedChild(parent, name, class)
	local child = parent and parent:FindFirstChild(name)
	assert(not child or child.ClassName == class, name .. " already exists as another class")
	return child
end

local function matches(value, length, expected)
	if #value ~= length then
		return false
	end
	local hash = 0
	for index = 1, #value do
		hash = (hash * 131 + string.byte(value, index)) % 2147483647
	end
	return hash == expected
end

local function resolve(existing, names, length, hash)
	if existing and matches(existing.Source, length, hash) then
		return existing.Source
	end
	local values = {}
	for _, name in names do
		local part = checkedChild(stage, name, "StringValue")
		assert(part, "Missing Rep installer chunk for " .. name .. "; run chunks in order")
		table.insert(values, part.Value)
	end
	local source = table.concat(values)
	assert(matches(source, length, hash), "Staged Rep source is invalid; rerun the staging chunks")
	return source
end

local function ensure(parent, child, name, class)
	if not child then
		child = Instance.new(class)
		child.Name = name
		child.Parent = parent
	end
	return child
end

local config = checkedChild(replicated, "RepConfig", "ModuleScript")
local service = checkedChild(scripts, "RepService", "Script")
local updated = checkedChild(replicated, "RepUpdated", "RemoteEvent")
local getProfile = checkedChild(replicated, "GetRepProfile", "RemoteFunction")
local addRep = checkedChild(service, "AddRep", "BindableFunction")
local awardMatch = checkedChild(service, "AwardMatchRep", "BindableFunction")
local configSource = resolve(config, { "Config1" }, 1239, 368292043)
local serviceSource = resolve(service, { "Service1", "Service2" }, 9044, 451808761)

config = ensure(replicated, config, "RepConfig", "ModuleScript")
if config.Source ~= configSource then
	config.Source = configSource
end
ensure(replicated, updated, "RepUpdated", "RemoteEvent")
ensure(replicated, getProfile, "GetRepProfile", "RemoteFunction")
service = ensure(scripts, service, "RepService", "Script")
ensure(service, addRep, "AddRep", "BindableFunction")
ensure(service, awardMatch, "AwardMatchRep", "BindableFunction")
if service.Source ~= serviceSource then
	service.Source = serviceSource
end
service.Disabled = false
if stage then
	stage:Destroy()
end
print("Gridiron Rep / Ranked backend installed")
