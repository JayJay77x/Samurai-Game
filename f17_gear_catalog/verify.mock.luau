local fs = require("@lune/fs")
local luau = require("@lune/luau")
local rbx = require("@lune/roblox")
local folder = "f17_gear_catalog/"
local chunks = {}
for _, name in fs.readDir(folder) do
	if name:match("^%d%d_.*%.luau$") then table.insert(chunks, name) end
end
table.sort(chunks)
assert(#chunks == 10)

local function compile(source, name, env)
	return luau.load(source, { debugName = name, environment = env })
end

local Instance, Vector3, CFrame = rbx.Instance, rbx.Vector3, rbx.CFrame
local function make(class, name, parent)
	local item = Instance.new(class)
	item.Name, item.Parent = name, parent
	return item
end

rbx.implementMethod("Instance", "WaitForChild", function(parent, name)
	return assert(parent:FindFirstChild(name), name)
end)
rbx.implementMethod("BasePart", "GetPivot", function(part) return part.CFrame * part.PivotOffset end)
rbx.implementMethod("Model", "GetPivot", function(model) return model.WorldPivot end)

local rs, ss, storage = make("Folder", "ReplicatedStorage"), make("Folder", "ServerScriptService"), make("Folder", "ServerStorage")
local sg, sp, world = make("Folder", "StarterGui"), make("Folder", "StarterPlayer"), make("Folder", "Workspace")
local ui = make("ScreenGui", "GridironUI", sg)
local mods = make("Folder", "GridironUIModules", ui)
local layout = make("Folder", "ExistingLayout", ui)
local root = make("Folder", "GridironCosmetics", rs)
local players, onEquip, acknowledgement = {}, nil, nil
local function signal(connect)
	return { Connect = function(_, cb) if connect then connect(cb) end end }
end
players.PlayerAdded, players.PlayerRemoving = signal(), signal()
players.GetPlayers = function() return {} end
local saved, closing = {}, nil
local store = {
	GetAsync = function(_, key) return saved[key] end,
	SetAsync = function(_, key, id) saved[key] = id end,
}
local services = {
	ReplicatedStorage = rs, ServerScriptService = ss, ServerStorage = storage, Players = players,
	StarterGui = sg, StarterPlayer = sp, InsertService = {},
	RunService = { IsEdit = function() return true end, IsStudio = function() return false end, IsRunning = function() return false end },
	DataStoreService = { GetDataStore = function(_, name) assert(name == "GridironFaceChoice_v1"); return store end },
}
local env = {
	workspace = world,
	game = {
		PlaceId = 113912396823399,
		GetService = function(_, name) return assert(services[name], name) end,
		BindToClose = function(_, cb) closing = cb end,
	},
	task = { spawn = function(cb, ...) cb(...) end, defer = function(cb, ...) cb(...) end },
}
for _, key in { "Instance", "Vector3", "Vector2", "CFrame", "Enum", "Color3", "UDim", "UDim2" } do env[key] = rbx[key] end

local getRemote = make("RemoteFunction", "GetFreeCosmetics", rs)
make("RemoteEvent", "EquipCosmetic", rs)
local onCatalog
rbx.implementProperty("RemoteFunction", "OnServerInvoke", function() return onCatalog end, function(_, cb) onCatalog = cb end)
rbx.implementProperty("RemoteEvent", "OnServerEvent", function()
	return signal(function(cb) onEquip = cb end)
end)
rbx.implementMethod("RemoteEvent", "FireClient", function(_, _, result) acknowledgement = result end)

local cached = {}
env.require = function(module)
	if not cached[module] then
		local scope = table.clone(env)
		scope.script = module
		cached[module] = compile(module.Source, module.Name, scope)()
	end
	return cached[module]
end

local baseline = {
	OutfitUtil = "return { ClearOutfit = function() end, ApplyOutfit = function() return true end }",
	SkinToneUtil = "return { SetSkinTone = function() end, GetSkinTone = function() end, SyncFaceParts = function() end }",
}
for name, source in baseline do make("ModuleScript", name, root).Source = source end
make("Accessory", "TaperWaves", make("Folder", "Hairs", root))

local function run(path) compile(fs.readFile(path), path, env)() end
run("f3/cos/07_catalog_meta_and_hair_equip.luau")
run("f3/cos/08_cosmetics_server.luau")
run("f10/04_gd_outfits_catalog_and_apply.luau")
run("f11/m05/05b_match_arena.lua")
run("f17_screens/06_creator_look_step4.luau")
run("f17_screens/08_creator_logic_main.luau")
run("f17_screens/12_store_logic.luau")
run("f17_hub/07_stage_and_viewport.luau")
local server = ss:FindFirstChild("CosmeticsServer")
local header = "local COOLDOWN_SEC = 0.2\n"
for _, name in chunks do
	local path = folder .. name
	local source = fs.readFile(path)
	assert(#source < 8000 and not source:find("\r", 1, true), name)
	if name == "05_cosmetics_server.luau" then
		local original = server.Source
		run(path)
		compile(server.Source, "CosmeticsServer patched with original header")
		local first, last = original:find(header, 1, true)
		assert(first and first > 1)
		server.Source = header .. original:sub(1, first - 1) .. original:sub(last + 1)
	end
	run(path)
	local installed = if name == "05_cosmetics_server.luau" then server.Source else nil
	run(path)
	if installed then assert(server.Source == installed and installed:sub(1, #header) == header) end
	local embedded = 0
	if tonumber(name:sub(1, 2)) <= 4 or name == "07_gear_view.luau" then
		for block in source:gmatch("%[=%[(.-)%]=%]") do
			compile(block, name .. " embedded")
			embedded += 1
		end
		assert(embedded == 1)
	end
	print(("%s: %d LF bytes; outer + %d standalone embedded compiled"):format(name, #source, embedded))
end
run("f17_hair/01_build_athletic_hair.luau")
run("f17_hair/02_wire_athletic_hair.luau")
run("f17_hair/02_wire_athletic_hair.luau")
local scope = table.clone(env)
scope.script = server
compile(server.Source, server.Name .. " patched", scope)()
compile(storage:FindFirstChild("GridironQA_MatchArenaV3").Source, "QA match arena patched")
print("Assembled CosmeticsServer and QA match arena compile OK")
print("Gear installer accepts both CosmeticsServer layouts, including a first-line cooldown header")
for _, name in { "CreatorStep4", "CreatorLogic", "StoreLogic", "StageAndViewport" } do
	compile(mods:FindFirstChild(name).Source, name .. " patched")
end
assert(layout.Parent == ui)
print("Assembled PR #4 Look, Store and Locker patches compile OK; second install preserved layout")

local catalog = env.require(root:FindFirstChild("OutfitsCatalog"))
local preview = env.require(root:FindFirstChild("GearPreview"))
local geometry = env.require(root:FindFirstChild("GearGeometry"))
local prefs = env.require(ss:FindFirstChild("GearFacePreferences"))
assert(#catalog.List("Outfit") == 0 and #catalog.List("Face") == 0)
local pbr = make("Folder", "PBR", root)
local function shirt(name, parent, id)
	make("Shirt", name, parent).ShirtTemplate = "rbxassetid://" .. id
end
local function pants(name, parent, id)
	make("Pants", name, parent).PantsTemplate = "rbxassetid://" .. id
end
shirt("GD_WhiteTee", pbr, "101")
assert(#catalog.List("Outfit") == 0)
pants("GD_WhiteShorts", pbr, "102")
shirt("GD_BlackGoldJersey", pbr, "103")
pants("GD_BlackGoldPants", pbr, "104")
shirt("GD_EmeraldHoodie", pbr, "105")
pants("GD_EmeraldShorts", pbr, "106")
assert(#catalog.List("Outfit") == 3)
for _, id in { "GD_CrimsonHome", "GD_IceAway" } do
	local kit = make("Model", id, pbr)
	shirt("Shirt", kit, "107")
	pants("Pants", kit, "108")
end
assert(#catalog.List("Outfit") == 5)
for i, id in { "GD_Face", "GD_Face_Confident", "GD_Face_EyeBlack", "GD_Face_Veteran", "GD_Face_Smile" } do
	assert(catalog.Resolve("Face", id) == nil)
	make("Decal", id, pbr).Texture = "rbxassetid://" .. tostring(200 + i)
	assert(#catalog.List("Face") == i)
end

local function mesh(name, host, size, frame)
	local part = make("MeshPart", name, host)
	part.Size, part.CFrame, part.PivotOffset, part.Archivable = size, frame, CFrame.identity, true
	return part
end
for _, id in { "GD_FootballHelmet", "GD_Helmet_Midnight", "GD_FootballCleats", "GD_Cleats_BlackGold", "GD_ProFootball", "GD_Ball_NightPark", "GD_Ball_Championship" } do
	local asset = make("Model", id, pbr)
	asset.WorldPivot = CFrame.identity
	local part = mesh("Shell", asset, Vector3.new(5, 6, 7), CFrame.identity)
	make("SurfaceAppearance", "Maps", part)
	make("SpecialMesh", "IgnoreNestedScale", part)
	mesh("Trim", asset, Vector3.new(2, 2, 2), CFrame.new(1, 4, 2) * CFrame.Angles(0.1, 0.7, 0))
end
local function bounded(model, max)
	local lo, hi = { math.huge, math.huge, math.huge }, { -math.huge, -math.huge, -math.huge }
	for _, part in model:GetChildren() do
		local axes = { part.CFrame.RightVector, part.CFrame.UpVector, part.CFrame.LookVector }
		local half = part.Size / 2
		for i, axis in { "X", "Y", "Z" } do
			local radius = math.abs(axes[1][axis]) * half.X + math.abs(axes[2][axis]) * half.Y + math.abs(axes[3][axis]) * half.Z
			lo[i] = math.min(lo[i], part.CFrame.Position[axis] - radius)
			hi[i] = math.max(hi[i], part.CFrame.Position[axis] + radius)
		end
	end
	local dimensions = Vector3.new(hi[1] - lo[1], hi[2] - lo[2], hi[3] - lo[3])
	assert(dimensions.X <= max.X and dimensions.Y <= max.Y and dimensions.Z <= max.Z, tostring(dimensions))
	assert(model:FindFirstChild("Shell"):FindFirstChild("Maps"))
	assert(not model:FindFirstChild("Shell"):FindFirstChild("IgnoreNestedScale"))
end

local rig = make("Model", "Rig")
for _, name in { "Head", "LeftFoot", "RightFoot" } do
	make("Part", name, rig).CFrame = CFrame.identity
end
local oldFace = make("Decal", "face", rig:FindFirstChild("Head"))
oldFace.Face = rbx.Enum.NormalId.Front
local playerAttrs = {}
local user = {
	UserId = 42, Character = rig, Parent = players,
	GetAttribute = function(_, name) return playerAttrs[name] end,
	SetAttribute = function(_, name, value) playerAttrs[name] = value end,
}
players.LocalPlayer = user
local response = getRemote.OnServerInvoke(user)
assert(#response.Outfits == 10 and #response.Hairs == 6 and #response.Faces == 5)
assert(response.Hairs[1].id == "Low Taper Fade" and response.Hairs[5].id == "Curly Top")
assert(#response.Helmets == 2 and #response.Cleats == 2 and #response.Balls == 3)
onEquip(user, "Face", "GD_Face_Confident")
assert(acknowledgement.success and user:GetAttribute("EquippedFace") == "GD_Face_Confident")
assert(prefs.Load(user) == "GD_Face_Confident" and saved.user_42 == "GD_Face_Confident")
assert(rig:FindFirstChild("Head"):FindFirstChild("face").Texture == "rbxassetid://202")
assert(oldFace.Parent == nil)
assert(preview.Apply(rig, "Outfit", "GDBlackGold"))
assert(rig:FindFirstChildWhichIsA("Shirt").ShirtTemplate == "rbxassetid://103")
assert(rig:FindFirstChildWhichIsA("Pants").PantsTemplate == "rbxassetid://104")
for _, category in { "Helmet", "Cleats" } do
	for _, row in catalog.List(category) do
		assert(preview.Apply(rig, category, row.id))
		for _, model in rig:FindFirstChild("GridironPBR" .. category):GetChildren() do
			bounded(model, if category == "Helmet" then Vector3.new(1.58, 1.58, 1.78) else Vector3.new(0.60, 0.46, 1.18))
		end
	end
end
for _, row in catalog.List("Ball") do
	bounded(assert(preview.CloneBall(row.id, CFrame.identity)), Vector3.new(0.95, 0.65, 1.45))
end
local proxy = make("Part", "Football")
proxy.CFrame = CFrame.identity
assert(geometry.SkinBall("GD_Ball_Championship", proxy) and proxy.Transparency == 1)
bounded(proxy:FindFirstChild("GridironPBRBall"), Vector3.new(0.95, 0.65, 1.45))

local function mockArenaPart(class)
	assert(class == "Part")
	local frame, visuals = CFrame.identity, {}
	return setmetatable({
		IsA = function(_, name) return name == "BasePart" end,
		SetAttribute = function() end,
		FindFirstChild = function(_, name) return visuals[name] end,
		Destroy = function(self) self.Parent = nil end,
	}, {
		__index = function(_, key)
			if key == "Position" then return frame.Position end
			if key == "CFrame" then return frame end
			if key == "Visuals" then return visuals end
		end,
		__newindex = function(part, key, value)
			if key == "Position" then
				frame = CFrame.new(value) * frame.Rotation
			elseif key == "CFrame" then
				for _, mesh in visuals do mesh.CFrame = value * frame:ToObjectSpace(mesh.CFrame) end
				frame = value
			else
				rawset(part, key, value)
			end
		end,
	})
end
local matchModel = {}
local matchUser = { GetAttribute = function(_, key) if key == "EquippedBall" then return "GD_Ball_NightPark" end end }
local arenaEnv = table.clone(env)
arenaEnv.Instance = { new = mockArenaPart }
arenaEnv.game = { GetService = function(_, name)
	if name == "Workspace" then return { GetDescendants = function() return {} end } end
	if name == "Players" then return { GetPlayerFromCharacter = function(_, model)
		assert(model == matchModel)
		return matchUser
	end } end
	return env.game:GetService(name)
end }
arenaEnv.require = function(module)
	assert(module.Name == "GearGeometry")
	return { SkinBall = function(id, physical)
		assert(id == "GD_Ball_NightPark")
		physical.Visuals.GridironPBRBall = { CFrame = physical.CFrame * CFrame.new(0.3, 0, 0.2) }
		physical.Transparency = 1
		return true
	end }
end
local arenaModule = storage:FindFirstChild("GridironQA_MatchArenaV3")
local currentArena = arenaModule.Source
local oldArena, removed = currentArena:gsub('\t\telseif owned and physical:FindFirstChild%("GridironPBRBall"%) then\n\t\t\t%-%- f17 welded ball movement\n\t\t\tphysical.CFrame %+= pos %- physical.Position\n', "")
assert(removed == 1)
arenaModule.Source = oldArena
run(folder .. "06_qa_match_ball.luau")
assert(arenaModule.Source == currentArena)
local arena = compile(arenaModule.Source, "QA movement fixture", arenaEnv)()
local match = arena.open({}, { Parent = matchModel }, "2v2")
local _, physical = match.Kickoff()
local visual = assert(physical:FindFirstChild("GridironPBRBall"))
local offset = visual.CFrame.Position - physical.Position
for _, destination in { Vector3.new(12, 250, 5), Vector3.new(20, 257, -3) } do
	match.Move(destination)
	assert((physical.Position - destination).Magnitude < 0.001)
	assert((visual.CFrame.Position - destination - offset).Magnitude < 0.001, "Ball skin stayed behind its match proxy")
end
print("QA kickoff skin follows the proxy through carry and pass movement")

local view = env.require(mods:FindFirstChild("GearView"))
assert(view.CanPreview("Hair", "Short Waves") and view.CanPreview("Face", "GD_Face_Smile"))
local camera = make("Camera", "Camera")
camera.CFrame = CFrame.new(0, 0, -6)
local worldModel = make("WorldModel", "WorldModel")
local vp = {
	Name = "StoreViewport", CurrentCamera = camera,
	FindFirstChild = function(_, name) if name == "WorldModel" then return worldModel end end,
}
local original = rig:Clone()
original.Name, original.Parent = "PreviewRig", worldModel
make("Part", "HumanoidRootPart", original).CFrame = CFrame.identity
view.Select(vp, "Outfit", "GDEmerald")
view.Refresh(vp, true)
local rendered = worldModel:FindFirstChild("PreviewRig")
assert(rendered ~= original and rendered:FindFirstChildWhichIsA("Shirt").ShirtTemplate == "rbxassetid://105")
view.Select(vp, "Ball", "GD_Ball_NightPark")
view.Refresh(vp, true)
assert(worldModel:FindFirstChild("PreviewRig") == nil and worldModel:FindFirstChild("PBRBallPreview"))
view.Reset(vp)
assert(worldModel:FindFirstChild("PreviewRig") == original and original:FindFirstChildWhichIsA("Shirt").ShirtTemplate == "rbxassetid://103")
print("Store/Locker and Look shared preview swaps isolated outfit and ball models, and restores the base rig")

local hairFolder = root:FindFirstChild("Hairs")
for _, name in { "DreadsFreeformLocs", "LongDreads", "AthleticTwists", "BoxBraids", "Cornrows",
	"HighTopFade", "CurlyFro", "SlickBack", "BuzzCut" } do
	make("Accessory", name, hairFolder)
end
local lookObjects = {}
local lookEnv = table.clone(env)
local lookData = {
	mk = function(class, parent, props)
		local node = table.clone(props)
		node.ClassName, node.Parent = class, parent
		node.MouseButton1Click = { Connect = function(_, fn) node.Click = fn end }
		table.insert(lookObjects, node)
		return node
	end,
	clear = function() end, corner = function() end, stroke = function() end,
	HAIR_COLORS = { rbx.Color3.new() },
}
make("ModuleScript", "CreatorData", mods)
lookEnv.require = function(module)
	if module.Name == "CreatorData" then return lookData end
	return env.require(module)
end
lookEnv.script = mods:FindFirstChild("CreatorStep4")
local stepSource = lookEnv.script.Source
local oldStep, restored = stepSource:gsub('%-%- f17 full hair grid\n[^\n]+\n\t\tfor i = 1, #hairList do', "for i = 1, math.min(8, #hairList) do")
assert(restored == 1)
lookEnv.script.Source = oldStep
run(folder .. "08_myplayer_look.luau")
assert(lookEnv.script.Source == stepSource)
local creator = compile(stepSource, "CreatorStep4 full hair grid fixture", lookEnv)()
local hairNames = creator.getHairNames()
assert(#hairNames == 16 and hairNames[1] == "NONE" and hairNames[2] == "Low Taper Fade")
local host, look, syncCount = {}, { lookTab = "HAIR", hairIdx = 1 }, 0
creator.renderStep4(host, look, { cat = {}, tit = {}, desc = {}, body = {} }, hairNames,
	function() syncCount += 1 end, function() end, function() end)
local grid, tiles = nil, {}
for _, obj in lookObjects do
	if obj.Parent == host and obj.LayoutOrder == 2 then grid = obj end
end
assert(grid and grid.Size.Y.Offset >= 296, "Expanded hair grid would overlap the color row")
for _, obj in lookObjects do
	if obj.ClassName == "TextLabel" and obj.Parent.Parent == grid then tiles[obj.Text] = obj.Parent end
end
for i, name in hairNames do
	assert(tiles[name], "Missing selectable hair tile: " .. name)
	tiles[name].Click()
	assert(look.hairIdx == i)
end
assert(syncCount == #hairNames)
print("MyPlayer Look renders and selects every featured and legacy hair tile")

assert(not preview.Apply(rig, "Face", "unknown"))
assert(type(closing) == "function")
print("Catalog availability, existing hair, outfit/face equip, face DataStore and all gear bounds verified")
