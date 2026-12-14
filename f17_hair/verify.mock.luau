local fs = require("@lune/fs")
local luau = require("@lune/luau")
local rbx = require("@lune/roblox")
local Instance, Vector3, CFrame, Color3, Enum = rbx.Instance, rbx.Vector3, rbx.CFrame, rbx.Color3, rbx.Enum

local directory = "f17_hair/"
local paths = { "01_build_athletic_hair.luau", "02_wire_athletic_hair.luau" }
local names = { "Low Taper Fade", "Short Waves", "Cornrow Braids", "Sculpted Short Locs", "Curly Top" }
local function compile(source, name, env)
	return luau.load(source, { debugName = name, environment = env })
end

for _, name in ipairs(paths) do
	local source = fs.readFile(directory .. name)
	assert(#source < 8000 and not source:find("\r", 1, true), name .. " violates Edit chunk size/line endings")
	compile(source, name)
	local count = 0
	for equals, chunk in source:gmatch("%[(=*)%[(.-)%]%1%]") do
		-- The outer source contains substitutions as strings too; only these delimiters enclose full modules.
		if equals == "==" then
			compile(chunk, name .. " embedded")
			count += 1
		end
	end
	print(("%s: %d LF bytes; outer + %d embedded compile OK"):format(name, #source, count))
end

rbx.implementMethod("Instance", "WaitForChild", function(parent, name)
	return assert(parent:FindFirstChild(name), name)
end)

local function make(class, name, parent)
	local instance = Instance.new(class)
	instance.Name, instance.Parent = name, parent
	return instance
end

local rs = make("ReplicatedStorage", "ReplicatedStorage")
local sss = make("ServerScriptService", "ServerScriptService")
local sg = make("StarterGui", "StarterGui")
local mods = make("Folder", "GridironUIModules", make("ScreenGui", "GridironUI", sg))
local root = make("Folder", "GridironCosmetics", rs)
local hairs = make("Folder", "Hairs", root)
local legacy = make("Accessory", "BuzzCut", hairs)
legacy.AccessoryType = Enum.AccessoryType.Hair
make("Part", "Handle", legacy)
make("Folder", "StarterJerseySet", make("Folder", "Outfits", root))
make("ModuleScript", "CreatorData", mods).Source = "return {}"
make("ModuleScript", "OutfitUtil", root).Source = "return {ApplyOutfit = function() return true end}"
make("ModuleScript", "SkinToneUtil", root).Source = [[
return {
	SetSkinTone = function(rig, color) rig.Head.Color = color end,
	EnsureHairAttachment = function() return nil end,
}
]]
local getFree, equip
local signal = { Connect = function() end }
rbx.implementProperty("RemoteEvent", "OnServerEvent", function()
	return { Connect = function(_, f) equip = f end }
end)
rbx.implementProperty("RemoteFunction", "OnServerInvoke", function()
	return getFree
end, function(_, f) getFree = f end)

local services = {
	ReplicatedStorage = rs, ServerScriptService = sss, StarterGui = sg, InsertService = {},
	Players = { PlayerAdded = signal, PlayerRemoving = signal },
}
local clock = 1
local env = {
	Instance = Instance, Vector3 = Vector3, CFrame = CFrame, Color3 = Color3, Enum = Enum,
	Vector2 = rbx.Vector2, UDim2 = rbx.UDim2,
	game = { GetService = function(_, name) return assert(services[name], name) end },
	os = { clock = function() return clock end },
}
local modules = {}
env.require = function(mod)
	if modules[mod] == nil then
		local scope = table.clone(env)
		scope.script = mod
		modules[mod] = compile(mod.Source, mod.Name, scope)()
	end
	return modules[mod]
end
local function run(path)
	compile(fs.readFile(path), path, env)()
end
run("f3/cos/07_catalog_meta_and_hair_equip.luau")
run("f3/cos/08_cosmetics_server.luau")
run("f17_screens/06_creator_look_step4.luau")
local server = sss.CosmeticsServer
local baselineServerSource = server.Source
for _ = 1, 2 do
	for _, name in ipairs(paths) do run(directory .. name) end
	run(directory .. paths[2])
end
compile(server.Source, "CosmeticsServer baseline patched", env)

local liveHeader = "local COOLDOWN_SEC = 0.2\n"
local body, moved = baselineServerSource:gsub("local COOLDOWN_SEC = 0%.2\n", "", 1)
assert(moved == 1)
-- A mention of the declaration elsewhere must not make installation ambiguous.
server.Source = liveHeader .. "-- Server setting: local COOLDOWN_SEC = 0.2\n" .. body
run(directory .. paths[2])
local patchedLiveSource = server.Source
assert(patchedLiveSource:sub(1,#liveHeader) == liveHeader)
run(directory .. paths[2])
assert(server.Source == patchedLiveSource)
print("PASS: live-header CosmeticsServer patches idempotently without changing its cooldown declaration")

local creator = env.require(mods.CreatorStep4)
local choices = creator.getHairNames()
assert(#choices == 7 and choices[1] == "NONE")
assert(hairs.BuzzCut == legacy and #hairs:GetChildren() == 6)

compile(server.Source, server.Name, env)()
local rig = make("Model", "Athlete")
local head = make("Part", "Head", rig)
head.CFrame = CFrame.new(4, 6, -3) * CFrame.Angles(.2,.4,.1)
local mesh = make("SpecialMesh", "HeadMesh", head)
mesh.MeshType, mesh.Scale, mesh.Offset = Enum.MeshType.Head, Vector3.one*1.22, Vector3.new(.02,-.03,.01)
local player = { UserId = 17, Character = rig, attrs = {} }
function player:GetAttribute(key) return self.attrs[key] end
function player:SetAttribute(key, value) self.attrs[key] = value end
rbx.implementMethod("RemoteEvent", "FireServer", function(_, ...) equip(player, ...) end)

local store = getFree(player)
assert(#store.Hairs == 6 and store.Hairs[6].id == "BuzzCut", "Legacy Store card was lost")
assert(store.Outfits[1].id == "StarterJerseySet", "Outfit catalog was changed")
local color = Color3.fromRGB(94,63,35)
for i, name in ipairs(names) do
	assert(table.find(choices, name) and store.Hairs[i].id == name and store.Hairs[i].free)
	clock += 1
	creator.fireLookRemotes("sample", Color3.fromRGB(198, 146, 110), name, color)
	assert(getFree(player).Equipped.Hair == name and rig:GetAttribute("EquippedHair") == name)
	equip(player, { category = "Hair", id = "BuzzCut" })
	assert(rig:GetAttribute("EquippedHair") == name, "Hair cooldown must still throttle a repeat request")
	local clone = rig:FindFirstChildOfClass("Accessory")
	assert(clone.Name == name and clone.Handle.AccessoryWeld.Part0 == head)
	assert((clone.Handle.CFrame.Position - (head.CFrame*CFrame.new(mesh.Offset)).Position).Magnitude < .0001)
	assert(#clone:GetChildren() > 100)
	for _, child in ipairs(clone:GetChildren()) do
		if child ~= clone.Handle then
			assert(child.HairPieceWeld.Part0 == clone.Handle and child.HairPieceWeld.Part1 == child)
			assert(not child.CanCollide and not child.CanQuery and child.Massless)
			assert((child.CFrame.Position - (clone.Handle.CFrame*child.HairPieceWeld.C0).Position).Magnitude < .0001)
		end
	end
end
clock += 1
equip(player, "Hair", store.Hairs[1].id)
assert(rig:FindFirstChildOfClass("Accessory").Name == names[1])
clock += 1
equip(player, "Hair", "BuzzCut")
assert(rig:FindFirstChildOfClass("Accessory").Name == "BuzzCut")
print("PASS: repeat install, five MyPlayer/Store choices, same-tick SkinTone + Hair, head-local welds, Store equip and legacy compatibility")
