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
