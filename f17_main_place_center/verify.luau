local fs = require("@lune/fs")
local luau = require("@lune/luau")
local rbx = require("@lune/roblox")
local dir = "f17_main_place_center/"
local chunks = {}
local function compile(source, name, env)
	return luau.load(source, {debugName = name, environment = env})
end
for _, name in ipairs(fs.readDir(dir)) do
	if name:match("^%d%d_.*%.luau$") then table.insert(chunks, name) end
end
table.sort(chunks)
assert(#chunks == 5)
for _, name in ipairs(chunks) do
	local source = fs.readFile(dir .. name)
	assert(#source < 8000 and not source:find("\r", 1, true), name)
	compile(source, name)
	local embedded = 0
	for code in source:gmatch("%[=%[(.-)%]=%]") do
		compile(code, name .. " embedded")
		embedded += 1
	end
	print(("%s: %d LF bytes; outer + %d embedded compile OK"):format(name, #source, embedded))
end

local function make(parent, class, name)
	local item = rbx.Instance.new(class)
	item.Name, item.Parent = name or class, parent
	return item
end
local function child(parent, name)
	return assert(parent:FindFirstChild(name), name)
end
local dm = rbx.Instance.new("DataModel")
local services = {}
for _, name in ipairs({"Workspace", "Lighting", "ServerStorage", "ReplicatedStorage",
	"ServerScriptService", "StarterPlayer", "StarterGui"}) do
	services[name] = make(dm, name)
end
local starterScripts = make(services.StarterPlayer, "StarterPlayerScripts")
local starterUI = make(services.StarterGui, "ScreenGui", "GridironUI")
local dataManager = make(services.ServerScriptService, "ModuleScript", "DataManager")
local function signal()
	local handlers = {}
	return {
		Connect = function(_, fn) table.insert(handlers, fn) end,
		emit = function(_, ...)
			for _, fn in ipairs(handlers) do fn(...) end
		end,
	}
end
local proximity, onClient, bindable = signal(), signal(), signal()
local player = make(nil, "Player")
services.Players = {LocalPlayer = player}
services.ProximityPromptService = {PromptTriggered = proximity}
services.CollectionService = {AddTag = function() end, GetTagged = function() return {} end}
rbx.implementMethod("Instance", "WaitForChild", child)
rbx.implementProperty("RemoteEvent", "OnClientEvent", function() return onClient end)
rbx.implementProperty("BindableEvent", "Event", function() return bindable end)
rbx.implementMethod("RemoteEvent", "FireClient", function(_, recipient, route)
	assert(recipient == player and type(route) == "string")
	onClient:emit(route)
end)
rbx.implementMethod("BindableEvent", "Fire", function(_, route) bindable:emit(route) end)

local env = table.clone(rbx)
env.game = {GetService = function(_, name) return assert(services[name], name) end}
env.workspace = services.Workspace
env.require = function(module) return compile(module.Source, module.Name, env)() end
local function run(path)
	compile(fs.readFile(path), path, env)()
end
for _, name in ipairs({"01_park_lighting_and_base", "02a_park_boulevard_road", "03a_park_court_builder_module",
	"03b_park_courts_1v1_2v2", "04_park_courts_3v3_4v4", "05a_park_boardwalk_shops"}) do
	run("f15/" .. name .. ".luau")
end

local function bounds(p, axis)
	return p.CFrame.Position[axis] - p.Size[axis]/2, p.CFrame.Position[axis] + p.Size[axis]/2
end
local function near(a, b)
	assert(math.abs(a-b) < 0.001, ("%f != %f"):format(a, b))
end
local map = child(services.Workspace, "Map")
local park = child(map, "Park")
local street = child(park, "SunsetBoulevard")
local courts = child(park, "Courts")
local routes = {GDProShop = "Store", BarberAndLookStudio = "MyPlayerLook", GearAndBallVault = "Locker"}
local prompts = {}
local previousBindable
for pass = 1, 2 do
	for _, name in ipairs(chunks) do run(dir .. name) end
	local plaza = child(map, "MainPlaceCenter")
	local out = child(plaza, "Concourse")
	local turf = child(child(plaza, "CombineTrainingTunnel"), "TurfRunway")
	near(select(2, bounds(child(out, "ConcourseSlab"), "Z")), bounds(turf, "Z"))
	near(select(2, bounds(turf, "Z")), bounds(child(street, "WetAsphaltRoad"), "Z"))
	for _, p in ipairs(plaza:GetDescendants()) do
		if p:IsA("BasePart") then
			assert(p.Anchored and not p.CanTouch)
		end
	end
	local shops = child(plaza, "Storefronts")
	assert(#shops:GetChildren() == 3)
	for _, shop in ipairs(shops:GetChildren()) do
		local route = assert(routes[shop.Name])
		local p = child(child(child(shop, "Interior"), "ServiceMarker"), "PlazaShopPrompt")
		assert(p:IsA("ProximityPrompt") and p:GetAttribute("PlazaDestination") == route)
		prompts[route] = p
		for _, wall in ipairs(shop:GetChildren()) do
			if wall.Name == "ShowWindow" or wall.Name == "SillWall" then
				local x0, x1 = bounds(wall, "X")
				local cx = ({GDProShop=-56, BarberAndLookStudio=0, GearAndBallVault=56})[shop.Name]
				assert(x1 <= cx-5.99 or x0 >= cx+5.99, "Shop doorway is obstructed")
			end
		end
	end
	local links = child(plaza, "CourtApproaches")
	assert(#links:GetChildren() == 8)
	for _, link in ipairs(links:GetChildren()) do
		local apron = child(child(courts, link.Name), "Apron")
		local linkFloor = child(link, "GateApron")
		local x0, x1 = bounds(linkFloor, "X")
		local a0, a1 = bounds(apron, "X")
		near(linkFloor.CFrame.Position.Z, apron.CFrame.Position.Z)
		near(select(2, bounds(linkFloor, "Y")), select(2, bounds(apron, "Y")))
		if x0 > 0 then near(x0, 42); near(x1, a0) else near(x1, -42); near(x0, a1) end
	end
	local nav = child(child(services.ReplicatedStorage, "GridironPlazaNavigation"), "PlazaNavigate")
	if pass == 2 then assert(nav == previousBindable) end
	previousBindable = nav
end
assert(child(services.StarterGui, "GridironUI") == starterUI and #starterUI:GetChildren() == 0)
assert(child(services.ServerScriptService, "DataManager") == dataManager)
print("DataModel: two installs; grounded sections, open shops, eight existing court connections, protected objects OK")

local server = child(services.ServerScriptService, "GridironPlazaPromptRouter")
local client = child(starterScripts, "GridironPlazaNavigation")
compile(server.Source, server.Name, env)()
compile(client.Source, client.Name, env)()
local seen = {}
bindable:Connect(function(route) table.insert(seen, route) end)
proximity:emit(prompts.Store, player)
assert(seen[1] == "Store")
local fake = make(services.Workspace, "ProximityPrompt", "PlazaShopPrompt")
fake:SetAttribute("PlazaDestination", "Store")
proximity:emit(fake, player)
onClient:emit(false)
assert(#seen == 1)

local ui = make(make(player, "PlayerGui"), "ScreenGui", "GridironUI")
local root = make(ui, "Frame", "Root")
local views = make(root, "Frame", "Views")
local store, creator, look, locker
store = make(views, "Frame", "StoreView")
creator = make(views, "Frame", "CreatorView")
root.Visible = false
proximity:emit(prompts.Store, player)
assert(root.Visible and store.Visible and not creator.Visible and seen[2] == "Store")
proximity:emit(prompts.MyPlayerLook, player)
assert(creator.Visible and not store.Visible and seen[3] == "MyPlayerLook")
look = make(creator, "Frame", "LookView")
look.Visible = false
proximity:emit(prompts.MyPlayerLook, player)
assert(creator.Visible and look.Visible)
locker = make(store, "Frame", "LockerView")
locker.Visible = false
proximity:emit(prompts.Locker, player)
assert(store.Visible and locker.Visible and not creator.Visible and seen[5] == "Locker")
proximity:emit(prompts.Store, player)
assert(not locker.Visible)
previousBindable:SetAttribute("HandledByGridironUI", true)
proximity:emit(prompts.MyPlayerLook, player)
assert(store.Visible and not creator.Visible and seen[7] == "MyPlayerLook")
print("Navigation: authenticated plaza prompt ancestry, exact route relay, missing UI and Art Bot takeover OK")
