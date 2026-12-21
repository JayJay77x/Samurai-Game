local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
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

local buttonClicks = {}
rbx.implementProperty("TextButton", "MouseButton1Click", function(button)
	if not buttonClicks[button] then buttonClicks[button] = signal() end
	return buttonClicks[button]
end)

local function verifyParkCamera(revision, groundingRevision, homeRevision)
	local workspace = make("Workspace", "Workspace")
	local starter = make("StarterPlayer", "StarterPlayer")
	local scripts = make("StarterPlayerScripts", "StarterPlayerScripts", starter)
	local starterGui = make("StarterGui", "StarterGui")
	local gui = make("ScreenGui", "GridironUI", starterGui)
	local root = make("Frame", "Root", gui)
	local modules = make("Folder", "GridironUIModules", gui)
	local playerGui = make("Folder", "PlayerGui")
	local matchHud = make("ScreenGui", "GridironMatchHUD", playerGui)
	local noOp = function() end
	gui.Enabled, root.Visible = true, true
	make("UIScale", "ResponsiveScale", root)
	local header = make("Frame", "Header", root)
	make("TextLabel", "PageTitle", header)
	make("TextLabel", "PageSubtitle", header)
	local profile = make("TextButton", "ProfileChip", make("Frame", "RightCluster", header))
	make("TextLabel", "PlayerName", profile)
	make("Frame", "NavBar", root)
	make("TextButton", "BackBtn", make("Frame", "BottomBar", root))
	make("Frame", "QueueBanner", root)
	make("Frame", "ToastHost", gui)
	local parkHud = make("Frame", "ParkHUD", gui)
	local hubToggle = make("TextButton", "HubToggleBtn", parkHud)
	make("TextLabel", "NameLabel", make("TextButton", "MyProfileCard", parkHud))
	local views = make("Frame", "Views", root)
	for _, name in { "Hub", "Creator", "Play", "Store", "Season", "Settings" } do
		make("Frame", name .. "View", views)
	end
	local grid = make("Frame", "CardGrid", views.HubView)
	for _, name in { "PlayNow", "MyPlayer", "Store", "SeasonPass" } do
		make("TextButton", name .. "Card", grid)
	end
	local play = make("TextButton", "ActionBtn", grid.PlayNowCard)
	make("TextButton", "SwitchBtn", make("Frame", "ActiveBuildCard", views.HubView))
	make("ViewportFrame", "ProfileViewport", make("Frame", "CenterStage", make("Frame", "Body", views.CreatorView)))
	local preview = make("Frame", "PreviewCard", views.StoreView)
	make("ViewportFrame", "StoreViewport", preview)
	make("TextButton", "RefreshRigBtn", preview)
	for _, name in { "RemotesBridge", "BuildCardSync", "CreatorLogic", "StoreLogic", "RepAndModals", "MatchmakingLogic", "ResponsiveAndHover" } do
		make("ModuleScript", name, modules)
	end
	local services = {
		StarterPlayer = starter, StarterGui = starterGui, ServerStorage = make("ServerStorage", "ServerStorage"),
		RunService = { IsRunning = function() return false end, IsStudio = function() return true end },
		GuiService = { GetGuiInset = function() return rbx.Vector2.zero end }, TweenService = {},
	}
	local env = {
		workspace = workspace, Instance = Instance, Enum = rbx.Enum, CFrame = CFrame, Vector3 = Vector3,
		Vector2 = rbx.Vector2, UDim = rbx.UDim, UDim2 = rbx.UDim2, Color3 = rbx.Color3,
		TweenInfo = { new = function(...) return { ... } end }, task = { spawn = noOp },
		RaycastParams = { new = function() return {} end },
		game = { PlaceId = 113912396823399, GetService = function(_, name) return assert(services[name], name) end },
		warn = error,
	}
	local function install(path, checkSize, ref)
		local source
		if ref then
			local result = process.exec("git", { "show", ref .. ":" .. path })
			assert(result.ok, result.stderr)
			source = result.stdout
		else
			source = fs.readFile(path)
		end
		if checkSize then assert(#source < 8000) end
		compile(source, path, env)()
	end

	local stagePath = "f17_hub/07_stage_and_viewport.luau"
	local cameraPath = "f11/stage/08_showcase_camera_client.luau"
	local p0Path = "f17_bugfix/00_fix_floating_character_p0.luau"
	local handoffPath = "f17_bugfix/03_park_camera_handoff.luau"
	install(stagePath, false, homeRevision)
	if homeRevision then
		rbx.implementProperty("TextButton", "Destroying", signal)
		install("f17_hub/07b_responsive_and_hover.luau", true, homeRevision)
	end
	install("f17_hub/08_hub_controller_patch.luau", true, homeRevision)
	local scenery = make("Model", "GridironShowcaseStage", workspace)
	local stand = make("Part", "RigStandPoint", scenery)
	stand.Position = Vector3.new(0, 220, 4000)
	stand.CFrame, stand.Size = CFrame.new(stand.Position), Vector3.new(3, .1, 3)
	local rig, stance, plantedPose
	if groundingRevision then
		local turf = make("Folder", "TurfField", scenery)
		local support = make("Part", "TurfBand", turf)
		support.Position, support.Size = Vector3.new(0, 219.5, 4000), Vector3.new(280, 1, 6.5)
		support.CanCollide = true
		local turfY = support.Position.Y + support.Size.Y / 2
		local starterCharacter = make("Model", "StarterCharacter", starter)
		make("Humanoid", "Humanoid", starterCharacter)
		local function part(name, position, size, parent)
			local p = make("Part", name, starterCharacter)
			p.Position, p.CFrame, p.Size = position, CFrame.new(position), size or Vector3.one
			if parent then
				local motor = make("Motor6D", name .. "Joint", p)
				motor.Part0, motor.Part1, motor.C0 = parent, p, CFrame.identity
			end
			return p
		end
		part("HumanoidRootPart", Vector3.new(0, 2.5, 0))
		local hips = part("LowerTorso", Vector3.new(0, 2.5, 0))
		local chest = part("UpperTorso", Vector3.new(0, 3.5, 0), nil, hips)
		part("Head", Vector3.new(0, 4.8, 0), nil, chest)
		for sideIndex, side in ipairs({ "Left", "Right" }) do
			local x = sideIndex == 1 and -1 or 1
			local upper = part(side .. "UpperArm", Vector3.new(x, 3.5, 0), nil, chest)
			local lower = part(side .. "LowerArm", Vector3.new(x, 2.75, 0), nil, upper)
			part(side .. "Hand", Vector3.new(x, 2, 0), nil, lower)
			part(side .. "UpperLeg", Vector3.new(x / 2, 1.8, 0))
			part(side .. "LowerLeg", Vector3.new(x / 2, 1, 0))
			part(side .. "Foot", Vector3.new(x / 2, .3, 0), Vector3.new(.7, .6, 1))
		end
		rbx.implementMethod("Workspace", "Raycast", function(_, _, _, params)
			assert(params.FilterType == rbx.Enum.RaycastFilterType.Include and params.RespectCanCollide)
			assert(params.FilterDescendantsInstances[1] == turf)
			return { Instance = support, Position = Vector3.new(0, turfY, 4000) }
		end)
		rbx.implementProperty("Workspace", "CurrentCamera", function() return nil end)
		rbx.implementMethod("Model", "GetPivot", function(model) return model.PrimaryPart.CFrame end)
		rbx.implementMethod("Model", "GetBoundingBox", function(model) return model:GetPivot(), Vector3.new(2, 5.3, 1) end)
		rbx.implementMethod("Model", "PivotTo", function(model, cf)
			local previous = model:GetPivot()
			for _, p in model:GetChildren() do
				if p:IsA("BasePart") then
					p.CFrame = cf * previous:ToObjectSpace(p.CFrame)
					p.Position = p.CFrame.Position
				end
			end
		end)
		install("f11/stage/06_showcase_rig_and_camera_markers.luau", true, groundingRevision)
		rig = scenery.ShowcaseRig
		plantedPose = { turfY = turfY, root = rig.HumanoidRootPart.CFrame,
			left = rig.LeftFoot.CFrame, right = rig.RightFoot.CFrame }
	end
	install(cameraPath, true, revision)
	local plainLegacy = scripts.GridironShowcaseCamera.Source
	if groundingRevision then
		install("f11/stage/09_rig2_showcase_stance.luau", true, revision)
		stance = scripts.GridironRig2Stance
	end
	install(p0Path)
	local legacy, stage = scripts.GridironShowcaseCamera, modules.StageAndViewport
	local oldLegacy, oldStage = legacy.Source, stage.Source
	gui.Parent = playerGui
	local marker
	if groundingRevision then
		marker = scenery.CameraMarkers.Cam_Home
	else
		marker = make("Part", "Cam_Home", make("Folder", "CameraMarkers", scenery))
		marker.CFrame = CFrame.lookAt(stand.Position + Vector3.new(-3, 3, 10), stand.Position)
	end
	if revision and not groundingRevision then
		rig = make("Model", "ShowcaseRig", scenery)
		rig:SetAttribute("Rig2Showcase", true)
		local rigRoot = make("Part", "HumanoidRootPart", rig)
		rigRoot.Position = stand.Position + Vector3.new(0, 3, 0)
		rigRoot.CFrame = CFrame.new(rigRoot.Position)
	end
	local char = make("Model", "PlayerCharacter", workspace)
	local hum = make("Humanoid", "Humanoid", char)
	local hrp = make("Part", "HumanoidRootPart", char)
	hrp.Position = Vector3.new(0, 3, 1010)
	hrp.CFrame = CFrame.new(hrp.Position)
	local cameraTypes = rbx.Enum.CameraType
	local function assertPlanted(label)
		if not plantedPose then return end
		assert(scenery.ShowcaseRig == rig and rig:GetAttribute("Rig2Showcase"), label .. ": lost tagged clone")
		assert(rig.Humanoid.EvaluateStateMachine == false and rig.Humanoid.AutomaticScalingEnabled == false,
			label .. ": Humanoid can move or rescale the planted clone")
		for _, foot in { rig.LeftFoot, rig.RightFoot } do
			local gap = foot.Position.Y - foot.Size.Y / 2 - plantedPose.turfY
			assert(math.abs(gap) < .001, ("%s: %s sole gap %.6f studs"):format(label, foot.Name, gap))
		end
		assert(rig.HumanoidRootPart.CFrame == plantedPose.root and rig.LeftFoot.CFrame == plantedPose.left
			and rig.RightFoot.CFrame == plantedPose.right, label .. ": root or cleats moved")
	end
	assertPlanted("after P0 Edit chunk")

	local function start()
		local render = signal()
		local input = { InputBegan = signal(), InputChanged = signal(), InputEnded = signal() }
		local showcase = { SetMode = { Event = signal() }, RefreshRig = { Event = signal() } }
		local player = { Character = char, CameraMaxZoomDistance = 128, CharacterAdded = signal(), DisplayName = "Player" }
		function player:WaitForChild(name) return assert(name == "PlayerGui" and playerGui) end
		function player:FindFirstChildOfClass(name) return name == "PlayerGui" and playerGui or nil end
		function player:GetAttribute(name) return name == "HasGridironBuild" end
		function player:GetAttributeChangedSignal() return signal() end
		services.Players = { LocalPlayer = player }
		services.RunService.RenderStepped = render
		services.RunService.BindToRenderStep = function(_, _, _, callback) render:Connect(callback) end
		services.UserInputService, services.Lighting = input, {}
		services.ReplicatedStorage = {
			WaitForChild = function(_, name) return assert(name == "GridironShowcase" and showcase) end,
			FindFirstChild = function() return nil end,
		}
		local camera = {
			ViewportSize = rbx.Vector2.new(1920, 1080), CFrame = CFrame.new(), CameraType = cameraTypes.Custom,
			GetPropertyChangedSignal = signal,
		}
		local runtime = table.clone(env)
		local state = { plays = 0, grounds = 0, stanceFrames = 0 }
		local dependencies = {
			RemotesBridge = { playNow = function(mode) assert(mode == "Park"); state.plays += 1 end },
			BuildCardSync = { apply = noOp, toast = noOp },
			CreatorLogic = { mount = noOp }, StoreLogic = { mount = noOp }, RepAndModals = { mount = noOp },
			MatchmakingLogic = { mount = noOp },
			ResponsiveAndHover = {
				fitViewport = noOp, bindCardHovers = noOp, groundRig = function() state.grounds += 1 end,
			},
		}
		runtime.require = function(module) return assert(dependencies[module.Name], module.Name) end
		runtime.workspace = {
			CurrentCamera = camera, StreamingEnabled = false,
			WaitForChild = function(_, name) return assert(workspace:FindFirstChild(name)) end,
			FindFirstChild = function(_, name) return workspace:FindFirstChild(name) end,
			BulkMoveTo = function(_, parts, positions)
				state.stanceFrames += 1
				for i, p in ipairs(parts) do
					assert(p ~= rig.HumanoidRootPart and p ~= rig.LeftFoot and p ~= rig.RightFoot)
					p.CFrame, p.Position = positions[i], positions[i].Position
				end
			end,
		}
		runtime.script = stage
		if homeRevision then
			local responsive = modules.ResponsiveAndHover
			local liveResponsive = compile(responsive.Source, responsive.Name, runtime)()
			local groundRig = liveResponsive.groundRig
			liveResponsive.groundRig = function(...)
				state.grounds += 1
				return groundRig(...)
			end
			dependencies.ResponsiveAndHover = liveResponsive
		end
		local controller = compile(stage.Source, stage.Name, runtime)()
		controller.refreshAll, controller.refreshViewport, controller.bindDragOrbit = noOp, noOp, noOp
		dependencies.StageAndViewport = controller
		if stance then compile(stance.Source, stance.Name, runtime)() end
		compile(legacy.Source, legacy.Name, runtime)()
		local hubRuntime = table.clone(runtime)
		hubRuntime.script = gui.GridironUIController
		compile(hubRuntime.script.Source, hubRuntime.script.Name, hubRuntime)()
		render.fire(1 / 60)
		assert(root.Visible and not parkHud.Visible and not matchHud.Enabled)
		assert(camera.CameraType == cameraTypes.Scriptable and (camera.CFrame.Position - hrp.Position).Magnitude > 2900)
		return camera, render, player, input, state
	end

	local function drag(input, render)
		local types = rbx.Enum.UserInputType
		input.InputBegan.fire({ UserInputType = types.MouseButton1, Position = Vector3.zero }, false)
		input.InputChanged.fire({ UserInputType = types.MouseMovement, Position = Vector3.new(75, 0, 0) })
		render.fire(.2)
		input.InputEnded.fire({ UserInputType = types.MouseButton1 })
	end

	local camera, render, player, input, state = start()
	if homeRevision then assert(grid:GetAttribute("ResponsiveApplied") == true and play.Size.X.Offset == 64) end
	if revision then
		drag(input, render)
		assert(camera.CFrame == marker.CFrame, "unpatched hub writer overwrites the planted orbit")
		assert(state.grounds > 0, "unpatched hub repeatedly grounds the planted rig")
	end
	play.MouseButton1Click.fire()
	assert(state.plays == 1 and gui.Enabled and not root.Visible and parkHud.Visible and matchHud.Enabled)
	assert(camera.CameraType == cameraTypes.Custom and camera.CameraSubject == hum)
	render.fire(1 / 60)
	assert(camera.CameraType == cameraTypes.Scriptable and (camera.CFrame.Position - hrp.Position).Magnitude > 2900,
		"unpatched showcase camera retakes ownership after the release")

	gui.Parent = starterGui
	install(handoffPath, true)
	local newLegacy, newStage = legacy.Source, stage.Source
	assert(newLegacy ~= oldLegacy and newStage ~= oldStage)
	assert(newLegacy:find("-- f17_bugfix:p0_ground_rig", 1, true))
	assert(newLegacy:find("getTurfTopY() + (rig:GetPivot().Position.Y - getLowestFootY(rig))", 1, true))
	install(handoffPath, true)
	assert(newLegacy == legacy.Source and newStage == stage.Source)
	gui.Parent = playerGui

	local function assertGameplayCamera(cam)
		assert(cam.CameraType == cameraTypes.Custom and cam.CameraSubject == hum and cam.FieldOfView == 70)
		assert((cam.CFrame.Position - hrp.Position).Magnitude < 20)
		assert(cam.Focus.Position == hrp.Position + Vector3.new(0, 2, 0))
	end

	camera, render, player, input, state = start()
	local function assertStance(label)
		if not stance then return end
		local before, chest = state.stanceFrames, rig.UpperTorso.CFrame
		render.fire(.2)
		render.fire(.2)
		assert(state.stanceFrames > before and rig.UpperTorso.CFrame ~= chest, label .. ": stance stopped")
		assert(state.grounds == 0, label .. ": hub called legacy regrounding")
		assertPlanted(label)
	end
	assertStance("Home before Park")
	if revision then
		local function assertOrbit(base)
			local expected = CFrame.new(stand.Position) * CFrame.Angles(0, -75 * .011, 0)
				* CFrame.new(stand.Position):ToObjectSpace(base)
			assert((camera.CFrame.Position - expected.Position).Magnitude < 0.01,
				("hub lost the planted orbit: %s vs %s"):format(tostring(camera.CFrame.Position), tostring(expected.Position)))
			assert(state.grounds == 0, "hub must not reground the planted rig")
		end
		drag(input, render)
		assertOrbit(marker.CFrame)
		camera.ViewportSize = rbx.Vector2.new(1080, 1920)
		render.fire(0)
		local rigRoot = rig.HumanoidRootPart
		local front = rigRoot.CFrame.LookVector
		front = Vector3.new(front.X, 0, front.Z).Unit
		assertOrbit(CFrame.lookAt(rigRoot.Position + front * 11.4 + Vector3.new(0, .7, 0),
			rigRoot.Position + Vector3.new(0, -1.25, 0)))
		camera.ViewportSize = rbx.Vector2.new(1920, 1080)
	end
	play.MouseButton1Click.fire()
	assert(state.plays == 1 and gui.Enabled and not root.Visible and parkHud.Visible and matchHud.Enabled)
	render.fire(1 / 60)
	assertGameplayCamera(camera)

	hubToggle.MouseButton1Click.fire()
	render.fire(1 / 60)
	assert(root.Visible and not parkHud.Visible and not matchHud.Enabled and camera.CameraType == cameraTypes.Scriptable)
	assertStance("Home after Park HUD return")
	player.Character = nil
	play.MouseButton1Click.fire()
	assert(state.plays == 2 and not root.Visible)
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

	input.InputBegan.fire({ KeyCode = rbx.Enum.KeyCode.M }, false)
	assertStance("Home after M return")
	player.Character = nil
	play.MouseButton1Click.fire()
	hubToggle.MouseButton1Click.fire()
	player.Character = char
	render.fire(1 / 60)
	assert(root.Visible and camera.CameraType == cameraTypes.Scriptable)
	assertStance("Home after pending-handoff reopen")
	print(("Park camera (%s): real f17 hub controller; grounding patch, Home -> Park -> Home, delayed rig and reopen OK"):format(revision or "baseline"))
	if revision then print("Rig 2: reproduced the hub/orbit overwrite; verified planted orbit in landscape and portrait") end
	if groundingRevision then
		print(("Rig 2 (%s): both sole gaps <0.001 studs, root and feet unchanged; stance active before and after Park returns"):format(groundingRevision))
	end
	if homeRevision then
		gui.Parent = starterGui
		marker.Position = marker.CFrame.Position
		install(stagePath, false, homeRevision)
		install("f11/stage/06_showcase_rig_and_camera_markers.luau", true, groundingRevision)
		install(cameraPath, true, revision)
		install("f11/stage/09_rig2_showcase_stance.luau", true, revision)
		assert(modules.StageAndViewport.Source == oldStage and scripts.GridironShowcaseCamera.Source == plainLegacy)
		rig = scenery.ShowcaseRig
		assertPlanted("both patches rolled back")
		install(p0Path)
		assert(modules.StageAndViewport.Source == oldStage and scripts.GridironShowcaseCamera.Source == oldLegacy)
		install(handoffPath)
		assert(modules.StageAndViewport.Source == newStage and scripts.GridironShowcaseCamera.Source == newLegacy)
		install(cameraPath, true, revision)
		install(handoffPath)
		local cameraOnly = scripts.GridironShowcaseCamera.Source
		assert(modules.StageAndViewport.Source == newStage)
		assert(cameraOnly:find("-- f17_bugfix:park_camera_yield", 1, true)
			and not cameraOnly:find("-- f17_bugfix:p0_ground_rig", 1, true))
		assertPlanted("P0-only rollback")
		print(("Home (%s): actual StageAndViewport, ResponsiveAndHover and controller; rollback restores original camera sources and planted pose"):format(homeRevision))
	end
end

verifyParkCamera()
if process.args[1] then verifyParkCamera(process.args[1], process.args[2], process.args[3]) end

local function verifyDiagnostic()
	local ticks, rays, lines = 0, 0, {}
	local function readonly(class, fields, children, attrs)
		fields = fields or {}
		fields.FindFirstChild = function(_, name) return children and children[name] end
		fields.FindFirstChildOfClass = fields.FindFirstChild
		fields.IsA = function(_, candidate) return candidate == class end
		fields.GetAttribute = function(_, name) return attrs and attrs[name] end
		return table.freeze(fields)
	end
	local function part(x, y)
		return readonly("BasePart", { Position = Vector3.new(x, y, 0), CFrame = CFrame.new(x, y, 0), Size = Vector3.one })
	end
	local turf = readonly("Folder")
	local hum = readonly("Humanoid", { GetFullName = function() return "Workspace.Player.Humanoid" end })
	local rig = readonly("Model", {}, {
		HumanoidRootPart = part(0, 222.5), LeftFoot = part(-.5, 220.5), RightFoot = part(.5, 220.5),
		LowerTorso = part(0, 222.5), UpperTorso = part(0, 223.5),
	}, { Rig2Showcase = true })
	local types = rbx.Enum.CameraType
	local cameras = {
		table.freeze({ CameraType = types.Scriptable, CFrame = CFrame.new(3000, 5, 0) }),
		table.freeze({ CameraType = types.Custom, CFrame = CFrame.new(0, 3, 12), CameraSubject = hum }),
	}
	local courts = readonly("Folder", { GetDescendants = function() return { true, true } end })
	local world = setmetatable({}, {
		__index = function(_, key)
			if key == "CurrentCamera" then return cameras[ticks >= 10 and ticks < 30 and 2 or 1] end
			if key == "StreamingEnabled" then return true end
			if key == "FindFirstChild" then
				return function(_, name)
					if name == "GridironShowcaseStage" then return readonly("Model", {}, { ShowcaseRig = rig, TurfField = turf }) end
					if name == "Map" then return readonly("Folder", {}, { Park = readonly("Folder", {}, { Courts = courts }) }) end
				end
			end
			if key == "Raycast" then
				return function(_, _, _, params)
					assert(params.FilterDescendantsInstances[1] == turf and params.RespectCanCollide)
					rays += 1
					return table.freeze({ Position = Vector3.new(0, 220, 0) })
				end
			end
		end,
		__newindex = function() error("diagnostic tried to write to Workspace") end,
	})
	local player = table.freeze({
		Character = readonly("Model", {}, { Humanoid = hum, HumanoidRootPart = part(0, 3) }),
		FindFirstChild = function(_, name)
			if name == "PlayerScripts" then
				return readonly("Folder", {}, { GridironRig2Stance = readonly("LocalScript", { Enabled = true }) })
			end
			assert(name == "PlayerGui")
			local home = ticks < 10 or ticks >= 30
			local ui = readonly("ScreenGui", { Enabled = true }, { Root = readonly("GuiObject", { Visible = home }) },
				{ GridironHubOwnsCamera = home, GridironRig2Orbit = CFrame.identity })
			return readonly("Folder", {}, { GridironUI = ui })
		end,
	})
	local active = true
	local function running() return active end
	local services = {
		RunService = table.freeze({ IsStudio = running, IsClient = running, IsRunning = running }),
		Players = table.freeze({ LocalPlayer = player }),
	}
	local env = {
		game = table.freeze({ GetService = function(_, name) return assert(services[name]) end }),
		workspace = world, Vector3 = Vector3, Enum = rbx.Enum, RaycastParams = { new = function() return {} end },
		task = { wait = function(seconds) assert(seconds == .25); ticks += 1 end },
		print = function(line) table.insert(lines, line) end, warn = function(line) table.insert(lines, line) end,
	}
	local path = "f17_bugfix/diag_home_rig2_camera.client.luau"
	local run = compile(fs.readFile(path), path, env)
	run()
	assert(ticks == 39 and rays == 120 and #lines == 41 and lines[41] == "[Gridiron diag] Done (40 samples).")
	assert(lines[1]:find("Root.Visible=true", 1, true) and lines[1]:find("ownerHint=hub+rig2-orbit", 1, true))
	assert(lines[11]:find("Root.Visible=false", 1, true) and lines[11]:find("ownerHint=gameplay", 1, true))
	assert(lines[11]:find("subject=Workspace.Player.Humanoid HRP_distance=12.0000", 1, true))
	assert(lines[31]:find("ownerHint=hub+rig2-orbit", 1, true)
		and lines[31]:find("turfGap(root/L/R)=2.5000/0.0000/0.0000 stanceEnabled=true", 1, true)
		and lines[31]:find("parkCourtsDescendants=2 streaming=true", 1, true))
	active = false
	run()
	assert(ticks == 39 and rays == 120 and #lines == 42 and lines[42]:find("Studio Play client", 1, true))
	print("Studio diagnostic: Home -> Park -> Home; 40 read-only samples, 39 waits, then exits; rejects non-client Play")
end

verifyDiagnostic()
