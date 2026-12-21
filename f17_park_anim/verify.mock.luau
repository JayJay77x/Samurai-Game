local fs = require("@lune/fs")
local luau = require("@lune/luau")
local rbx = require("@lune/roblox")

local directory = "f17_park_anim/"
local chunks = {}
for _, name in ipairs(fs.readDir(directory)) do
	if name:match("^%d%d_.*%.luau$") then table.insert(chunks, name) end
end
table.sort(chunks)
assert(#chunks == 7)

local function compile(source, name, env)
	return luau.load(source, { debugName = name, environment = env })
end

for _, name in ipairs(chunks) do
	local source = fs.readFile(directory .. name)
	assert(#source < 8000, name .. " is at or above 8,000 bytes")
	compile(source, name)
	local embedded = 0
	for block in source:gmatch("%[(=+)%[") do
		local pattern = "%[" .. block .. "%[(.-)%]" .. block .. "%]"
		for code in source:gmatch(pattern) do compile(code, name .. " embedded") end
		for _ in source:gmatch(pattern) do embedded += 1 end
		break
	end
	print(("%s: %d bytes; outer + %d embedded compile OK"):format(name, #source, embedded))
end

local Instance, CFrame, Vector3 = rbx.Instance, rbx.CFrame, rbx.Vector3
rbx.implementMethod("Keyframe", "AddMarker", function(keyframe, marker)
	marker.Parent = keyframe
end)
rbx.implementMethod("Instance", "WaitForChild", function(parent, name)
	return assert(parent:FindFirstChild(name), name)
end)
rbx.implementProperty("Instance", "ChildAdded", function()
	return { Connect = function() end }
end)
rbx.implementMethod("Instance", "FindFirstAncestorWhichIsA", function(instance, class)
	local parent = instance.Parent
	while parent do
		if parent:IsA(class) then return parent end
		parent = parent.Parent
	end
	return nil
end)
local function make(class, name, parent)
	local item = Instance.new(class)
	item.Name, item.Parent = name, parent
	return item
end
local function near(a, b)
	assert(math.abs(a - b) < 0.001, ("%f differs from %f"):format(a, b))
end

local function verify(builderDir, install, parkChecks)
	local workspace = make("Workspace", "Workspace")
	local rs = make("ReplicatedStorage", "ReplicatedStorage")
	local storage = make("ServerStorage", "ServerStorage")
	local lighting = make("Lighting", "Lighting")
	local starter = make("StarterPlayer", "StarterPlayer")
	local scripts = make("StarterPlayerScripts", "StarterPlayerScripts", starter)
	local cs = {}
	function cs:AddTag(item, tag) item:AddTag(tag) end
	function cs:HasTag(item, tag) return item:HasTag(tag) end
	local run = { IsStudio = function() return true end, IsServer = function() return true end }
	local provider = { RegisterKeyframeSequence = function(_, sequence) return "mock://" .. sequence.Name end }
	local services = {
		ReplicatedStorage = rs, ServerStorage = storage, StarterPlayer = starter, Workspace = workspace,
		Lighting = lighting, CollectionService = cs, KeyframeSequenceProvider = provider,
		RunService = run, Players = {}, UserInputService = {},
	}
	local env = { workspace = workspace, game = { GetService = function(_, name) return assert(services[name], name) end } }
	for _, key in { "Instance", "CFrame", "Vector3", "Vector2", "Color3", "Enum", "UDim2" } do env[key] = rbx[key] end
	env.require = function(module)
		local scope = table.clone(env)
		scope.script = module
		return compile(module.Source, module.Name, scope)()
	end
	local function runChunk(path) compile(fs.readFile(path), path, env)() end

	local paths = fs.readDir(builderDir)
	table.sort(paths)
	for _, name in ipairs(paths) do
		if name:find("GridironAnimationBuilder") or name:find("MatchActionAnimator_part") then
			runChunk(builderDir .. name)
		end
	end
	local builder = rs.GridironAnimationBuilder
	local original = env.require(builder).Build()
	original.JukeLeft:SetAttribute("AssetId", "rbxassetid://123")
	local untouched = original.PowerHurdle
	local debug = make("BillboardGui", "BillboardGui", workspace)
	make("TextLabel", "Label", debug).Text = "ReverseHurdle"
	local sign = make("SurfaceGui", "Scoreboard", workspace)
	make("TextLabel", "Title", sign).Text = "HARBOR YARD"
	local map = make("Folder", "Map", workspace)
	local park, city, shop, display, legacyPad, night, bloom
	if parkChecks then
		runChunk("f15/03a_park_court_builder_module.luau")
		park = make("Folder", "Park", map)
		runChunk("f15/03b_park_courts_1v1_2v2.luau")
		runChunk("f15/04_park_courts_3v3_4v4.luau")
		runChunk("f15/05a_park_boardwalk_shops.luau")
		local legacy = make("Folder", "GotNextPads", make("Model", "PickupCourt_1", park))
		legacyPad = make("Part", "GotNextPad_C1_Home_1", legacy)
		legacyPad.Size, legacyPad.CFrame = Vector3.new(7, 0.3, 7), CFrame.new(0, 2, 0)
		legacyPad:SetAttribute("GotNextCourt", 1)
		legacyPad:SetAttribute("GotNextTeam", "Home")
		legacyPad:SetAttribute("GotNextSlot", 1)
		make("BillboardGui", "OldSpotLabel", legacyPad)
		local boulevard = make("Folder", "SunsetBoulevard", park)
		local lamp = make("Model", "Streetlamp_E_1", boulevard)
		make("Part", "Banner", lamp).Color = rbx.Color3.fromRGB(44, 214, 255)
		bloom = make("BloomEffect", "CyanBloom", lighting)
		night = make("ColorCorrectionEffect", "GridironNightColor", lighting)
		night.TintColor = rbx.Color3.fromRGB(82, 235, 255)
		city = make("Model", "CityCenter", map)
		shop = make("Model", "GearAndApparel", make("Folder", "Shops", city))
		shop:SetAttribute("ShopId", shop.Name)
		local floor = make("Part", "Floor", shop)
		floor.Size, floor.CFrame = Vector3.new(60, 0.55, 50), CFrame.new(0, 0.275, 0) * CFrame.Angles(0, math.pi / 2, 0)
		local interior = make("Model", "Interior", shop)
		display = make("Part", "Display", make("Model", "DisplayCase", interior))
		display.Size, display.CFrame = Vector3.new(3, 2, 3), CFrame.new(0, 3, 0)
	end

	local count, animatorSource, builderSource
	for pass = 1, 2 do
		for i = 1, install do runChunk(directory .. chunks[i]) end
		local A, B = env.require(rs.MatchActionAnimator), env.require(builder)
		local sequences = B.Ensure()
		assert(sequences.PowerHurdle == untouched and sequences.JukeLeft:GetAttribute("AssetId") == "rbxassetid://123")
		assert(A.Resolve("Juke", "Left") == "JukeLeft" and A.Resolve("Juke", "Right") == "JukeRight")
		assert(A.Resolve("PassBall") == "QBThrow" and A.Resolve("Throw") == "QBThrow")
		assert(A.Resolve("TD") == "TDCelebration" and not A.Config.SpawnPreviewDummy)
		for name, markerName in {
			JukeLeft = "AnkleBreakerCheck", JukeRight = "SpeedBurst", SpinMove = "EvasionEnd",
			StiffArm = "StiffArmHitStart", ReverseHurdle = "LandImpact", OneHandCatch = "CatchSnap",
			QBThrow = "ThrowRelease", TDCelebration = "LandImpact",
		} do
			local seq = assert(sequences:FindFirstChild(name), name)
			local found, frameCount = false, 0
			for _, kf in ipairs(seq:GetChildren()) do
				assert(kf.HumanoidRootPart.LowerTorso.UpperTorso.RightUpperArm.RightLowerArm.RightHand)
				assert(kf.HumanoidRootPart.LowerTorso.LeftUpperLeg.LeftLowerLeg.LeftFoot)
				found = found or kf:FindFirstChild(markerName) ~= nil
				frameCount += 1
			end
			assert(found and frameCount >= 6, name)
		end
		assert(not debug.Enabled and sign.Enabled and scripts.GridironHidePlayDebugLabels)
		if parkChecks then
			assert(#park.Courts:GetChildren() == 8)
			for _, court in ipairs(park.Courts:GetChildren()) do
				local n = tonumber(court:GetAttribute("CourtMode"):sub(1, 1))
				assert(court.Band_0.Color == court.Band_2.Color and court.Band_0.Color ~= court.Band_1.Color)
				assert(court.Band_0.Material == rbx.Enum.Material.Grass and not court.YL_5.CanCollide)
				near(court.YL_5.CFrame.Position.Y - court.YL_5.Size.Y / 2, 0.24)
				for teamIndex, team in ipairs({ "Home", "Away" }) do
					for slot = 1, n do
						local pad = if slot == 1 then court["QueuePad_" .. teamIndex] else court[("GotNext_%s_%d"):format(team, slot)]
						assert(pad:GetAttribute("GotNextCourt") == court.Name)
						assert(pad:GetAttribute("GotNextTeam") == team and pad:GetAttribute("GotNextSlot") == slot)
						assert(pad.GotNextMark.Face == rbx.Enum.NormalId.Top and cs:HasTag(pad, "GridironPark"))
						near(pad.CFrame.Position.Y - pad.Size.Y / 2, 0.16)
					end
				end
			end
			assert(not legacyPad.OldSpotLabel.Enabled and legacyPad:GetAttribute("GotNextCourt") == 1)
			assert(not bloom.Enabled and not night.Enabled and night.TintColor == rbx.Color3.new(1, 1, 1))
			near(lighting.ClockTime, 17.72)
			local snack = park.BoardwalkPlaza.Shop_SnackShack
			assert(not snack.Body.CanCollide and not snack.WindowGlow.CanCollide and snack.WalkableFloor.CanCollide)
			near(snack.Counter.CFrame.Position.Y - snack.Counter.Size.Y / 2, 0.5)
			near(shop.EntryLanding.CFrame.Position.Y + shop.EntryLanding.Size.Y / 2, 0.55)
			near(display.CFrame.Position.Y - display.Size.Y / 2, 0.55)
		end
		local total = #workspace:GetDescendants() + #rs:GetDescendants() + #lighting:GetDescendants() + #starter:GetDescendants()
		if pass == 1 then
			count, animatorSource, builderSource = total, rs.MatchActionAnimator.Source, builder.Source
		else
			assert(count == total and animatorSource == rs.MatchActionAnimator.Source and builderSource == builder.Source)
		end
	end
	print(builderDir .. " integration + double execution OK")
end

verify("f2/rig/", 7, true)
verify("anim/", 4, false)

local function signal()
	local callbacks = {}
	return {
		Connect = function(_, callback)
			table.insert(callbacks, callback)
			return { Disconnect = function() callbacks[table.find(callbacks, callback)] = false end }
		end,
		fire = function(...)
			for _, callback in ipairs(table.clone(callbacks)) do
				if callback then callback(...) end
			end
		end,
	}
end

local function verifyParkCamera()
	local workspace = make("Workspace", "Workspace")
	local starter = make("StarterPlayer", "StarterPlayer")
	local scripts = make("StarterPlayerScripts", "StarterPlayerScripts", starter)
	local starterGui = make("StarterGui", "StarterGui")
	local gui = make("ScreenGui", "GridironUI", starterGui)
	local root = make("Frame", "Root", gui)
	local modules = make("Folder", "GridironUIModules", gui)
	local playerGui = make("Folder", "PlayerGui")
	gui.Enabled, root.Visible = true, true
	local services = {
		StarterPlayer = starter, StarterGui = starterGui, RunService = { IsRunning = function() return false end },
	}
	local env = {
		workspace = workspace, Instance = Instance, Enum = rbx.Enum, CFrame = CFrame, Vector3 = Vector3,
		game = { PlaceId = 0, GetService = function(_, name) return assert(services[name], name) end },
		warn = error,
	}
	local function install(path, checkSize)
		local source = fs.readFile(path)
		if checkSize then assert(#source < 8000) end
		compile(source, path, env)()
	end

	install("f17_hub/07_stage_and_viewport.luau")
	install("f11/stage/08_showcase_camera_client.luau")
	install("f17_bugfix/00_fix_floating_character_p0.luau")
	local legacy, stage = scripts.GridironShowcaseCamera, modules.StageAndViewport
	local oldLegacy, oldStage = legacy.Source, stage.Source
	gui.Parent = playerGui
	local scenery = make("Model", "GridironShowcaseStage", workspace)
	local marker = make("Part", "Cam_Home", make("Folder", "CameraMarkers", scenery))
	marker.CFrame = CFrame.new(0, 223, 4010)
	local char = make("Model", "PlayerCharacter", workspace)
	local hum = make("Humanoid", "Humanoid", char)
	local hrp = make("Part", "HumanoidRootPart", char)
	hrp.Position = Vector3.new(0, 3, 1010)
	hrp.CFrame = CFrame.new(hrp.Position)
	local cameraTypes = rbx.Enum.CameraType

	local function start()
		local render = signal()
		local input = { InputBegan = signal(), InputChanged = signal(), InputEnded = signal() }
		local showcase = { SetMode = { Event = signal() }, RefreshRig = { Event = signal() } }
		local player = { Character = char, CameraMaxZoomDistance = 128, CharacterAdded = signal() }
		function player:WaitForChild(name) return assert(name == "PlayerGui" and playerGui) end
		services.Players = { LocalPlayer = player }
		services.RunService.RenderStepped = render
		services.UserInputService, services.Lighting = input, {}
		services.ReplicatedStorage = {
			WaitForChild = function(_, name) return assert(name == "GridironShowcase" and showcase) end,
			FindFirstChild = function() return nil end,
		}
		local camera = { ViewportSize = rbx.Vector2.new(1920, 1080), CFrame = CFrame.new(), CameraType = cameraTypes.Custom }
		local runtime = table.clone(env)
		runtime.workspace = {
			CurrentCamera = camera, StreamingEnabled = false,
			WaitForChild = function(_, name) return assert(workspace:FindFirstChild(name)) end,
			FindFirstChild = function(_, name) return workspace:FindFirstChild(name) end,
		}
		local controller = compile(stage.Source, stage.Name, runtime)()
		compile(legacy.Source, legacy.Name, runtime)()
		root.Visible = true
		controller.setShowcaseCamera(true)
		render.fire(1 / 60)
		assert(camera.CameraType == cameraTypes.Scriptable and (camera.CFrame.Position - hrp.Position).Magnitude > 2900)
		return controller, camera, render, player
	end

	local controller, camera, render = start()
	root.Visible = false
	controller.setShowcaseCamera(false)
	assert(camera.CameraType == cameraTypes.Custom and camera.CameraSubject == hum)
	render.fire(1 / 60)
	assert(camera.CameraType == cameraTypes.Scriptable and (camera.CFrame.Position - hrp.Position).Magnitude > 2900,
		"unpatched showcase camera retakes ownership after the release")

	gui.Parent = starterGui
	install("f17_bugfix/03_park_camera_handoff.luau", true)
	local newLegacy, newStage = legacy.Source, stage.Source
	assert(newLegacy ~= oldLegacy and newStage ~= oldStage)
	assert(newLegacy:find("-- f17_bugfix:p0_ground_rig", 1, true))
	assert(newLegacy:find("getTurfTopY() + (rig:GetPivot().Position.Y - getLowestFootY(rig))", 1, true))
	install("f17_bugfix/03_park_camera_handoff.luau", true)
	assert(newLegacy == legacy.Source and newStage == stage.Source)
	gui.Parent = playerGui

	local function assertGameplayCamera(cam)
		assert(cam.CameraType == cameraTypes.Custom and cam.CameraSubject == hum and cam.FieldOfView == 70)
		assert((cam.CFrame.Position - hrp.Position).Magnitude < 20)
		assert(cam.Focus.Position == hrp.Position + Vector3.new(0, 2, 0))
	end

	local player
	controller, camera, render, player = start()
	root.Visible = false
	controller.setShowcaseCamera(false)
	render.fire(1 / 60)
	assertGameplayCamera(camera)

	root.Visible = true
	controller.setShowcaseCamera(true)
	render.fire(1 / 60)
	assert(camera.CameraType == cameraTypes.Scriptable)
	root.Visible = false
	player.Character = nil
	controller.setShowcaseCamera(false)
	render.fire(1 / 60)
	player.Character = char
	hrp.Parent = nil
	render.fire(1 / 60)
	hrp.Parent = char
	render.fire(1 / 60)
	assertGameplayCamera(camera)
	local manual = CFrame.new(0, 12, 1025)
	camera.CFrame = manual
	render.fire(1 / 60)
	assert(camera.CFrame == manual)

	root.Visible = true
	controller.setShowcaseCamera(true)
	player.Character = nil
	root.Visible = false
	controller.setShowcaseCamera(false)
	root.Visible = true
	controller.setShowcaseCamera(true)
	player.Character = char
	render.fire(1 / 60)
	assert(camera.CameraType == cameraTypes.Scriptable)
	print("Park camera: reproduced stale showcase ownership; verified grounded patch compatibility, release, delayed rig, and reopening")
end

verifyParkCamera()
