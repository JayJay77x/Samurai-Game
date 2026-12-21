local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")

local path = "f11/stage/"
local placement, cameraRuntime, runtime
for _, name in ipairs({
	"06_showcase_rig_and_camera_markers.luau",
	"08_showcase_camera_client.luau",
	"09_rig2_showcase_stance.luau",
}) do
	local source = fs.readFile(path .. name)
	if name:sub(1, 2) == "06" then placement = source end
	assert(#source < 8000 and not source:find("\r", 1, true), name .. ": expected LF and <8,000 bytes")
	luau.compile(source)
	local embedded, count = source:match("%.Source = %[(=*)%["), 0
	if embedded then
		for code in source:gmatch("%[" .. embedded .. "%[(.-)%]" .. embedded .. "%]") do
			luau.compile(code)
			count += 1
			if name:sub(1, 2) == "08" then cameraRuntime = code end
			if name:sub(1, 2) == "09" then runtime = code end
		end
	end
	print(("%s: %d bytes, LF, outer and %d embedded compiled"):format(name, #source, count))
end

local CFrame, V = roblox.CFrame, roblox.Vector3.new
local function node(class, parent, name)
	local object = { Name = name, entries = {} }
	function object:IsA(candidate)
		return class == candidate or (class == "Motor6D" and candidate == "JointInstance")
			or (class == "LocalScript" and candidate == "BaseScript")
	end
	function object:FindFirstChild(child) return self.entries[child] end
	object.WaitForChild = object.FindFirstChild
	function object:GetDescendants()
		local descendants = {}
		local function collect(n)
			for _, child in pairs(n.entries) do
				table.insert(descendants, child)
				collect(child)
			end
		end
		collect(self)
		return descendants
	end
	function object:IsDescendantOf(ancestor)
		local n = self.Parent
		while n do
			if n == ancestor then return true end
			n = n.Parent
		end
		return false
	end
	function object:GetAttribute(attribute) return self[attribute] end
	function object:SetAttribute(attribute, value) self[attribute] = value end
	function object:Destroy() self.Parent = nil; self.destroyed = true end
	setmetatable(object, {
		__index = function(self, key)
			if key == "Parent" then return rawget(self, "_parent") end
		end,
		__newindex = function(self, key, value)
			if key ~= "Parent" then rawset(self, key, value); return end
			local previous = self.Parent
			if previous then previous.entries[self.Name] = nil end
			if value then value.entries[self.Name] = self end
			rawset(self, "_parent", value)
		end,
	})
	object.Parent = parent
	return object
end

local function checkStarterFallback(makeRig)
	local editWorld, starterPlayer, storage = node("Workspace"), node("StarterPlayer"), node("ServerStorage")
	local editStage = node("Model", editWorld, "GridironShowcaseStage")
	local stand = node("BasePart", editStage, "RigStandPoint")
	stand.CFrame = CFrame.new(0, 220, 4000)
	stand.Position = stand.CFrame.Position
	local turf = node("Folder", editStage, "TurfField")
	local turfY = 220
	local band = node("BasePart", turf, "TurfBand_04")
	band.Position, band.Size = V(0, turfY - .5, 4000), V(280, 1, 6.5)
	local apron = node("BasePart", turf, "SidelineApron")
	apron.Position, apron.Size = V(0, turfY - .5, 3928), V(280, 1.02, 14)
	local lines = node("Folder", turf, "YardLines")
	local hash = node("Folder", turf, "HashMarks")
	local paint = node("BasePart", lines, "YardLine")
	paint.Position, paint.Size = V(0, turfY + .016, 4000), V(280, .032, .55)
	function editWorld:Raycast(origin, direction, params)
		assert(params.FilterType == "include" and params.RespectCanCollide)
		assert(params.FilterDescendantsInstances[1] == turf)
		assert(origin.X == stand.Position.X and origin.Z == stand.Position.Z)
		assert(origin.Y > turfY and origin.Y + direction.Y < turfY)
		return { Position = V(origin.X, turfY, origin.Z) }
	end
	local markers = node("Folder", editStage, "CameraMarkers")
	function markers:ClearAllChildren()
		for _, marker in ipairs(self:GetDescendants()) do marker:Destroy() end
	end
	local initial = node("Model", editStage, "ShowcaseRig")
	local starter = node("Model", starterPlayer, "StarterCharacter")
	starter.Archivable = false
	function starter:GetFullName() return "StarterPlayer.StarterCharacter" end
	local objects, gearPairs
	function starter:Clone()
		assert(self.Archivable and not self.destroyed)
		local clone
		clone, objects, gearPairs = makeRig()
		local animate = node("LocalScript", clone, "Animate")
		clone.mockAnimate = animate
		local hum = node("Humanoid", clone, "Humanoid")
		hum.HipHeight, hum.EvaluateStateMachine, hum.AutomaticScalingEnabled = 1.95, true, true
		local pivot = CFrame.identity
		function clone:FindFirstChildOfClass() return hum end
		function clone:GetBoundingBox() return pivot, V(1, 5.369, 1) end
		function clone:GetPivot() return pivot end
		function clone:PivotTo(cf)
			for _, p in pairs(objects) do
				p.CFrame = cf * pivot:ToObjectSpace(p.CFrame)
				p.Position = p.CFrame.Position
			end
			pivot = cf
			self.pivots = (self.pivots or 0) + 1
		end
		return clone
	end
	local services = {
		RunService = { IsRunning = function() return false end },
		StarterPlayer = starterPlayer,
		ServerStorage = storage,
	}
	local install = luau.load(assert(placement), { environment = {
		game = { PlaceId = 113912396823399, GetService = function(_, name) return assert(services[name]) end },
		workspace = editWorld,
		CFrame = CFrame,
		Vector3 = roblox.Vector3,
		Instance = { new = node },
		RaycastParams = { new = function() return {} end },
		Enum = {
			RaycastFilterType = { Include = "include" },
			HumanoidDisplayDistanceType = { None = "none" },
			HumanoidHealthDisplayType = { AlwaysOff = "off" },
		},
	} })
	install()
	local clone = assert(editStage:FindFirstChild("ShowcaseRig"))
	assert(clone.Rig2Showcase and initial.destroyed and not starter.Archivable)
	install()
	local replacement = assert(editStage:FindFirstChild("ShowcaseRig"))
	assert(replacement.Rig2Showcase and clone.destroyed and replacement ~= clone)
	assert(starterPlayer:FindFirstChild("StarterCharacter") == starter and not starter.Archivable)
	assert(lines.Parent == editStage and hash.Parent == editStage and paint.Parent == lines)
	assert(replacement.GroundedTurfY == turfY and replacement.mockAnimate.destroyed)
	local hum = replacement:FindFirstChildOfClass()
	assert(hum.HipHeight == 1.95 and not hum.EvaluateStateMachine and not hum.AutomaticScalingEnabled)
	for _, part in pairs(objects) do assert(part.Anchored and not part.CanCollide) end
	print("StarterCharacter-only Edit mode: cloned at turf Y 220, stripped Animate, anchored all parts, disabled Humanoid motion")
	return editWorld, editStage, replacement, objects, gearPairs, turfY
end

local function installCamera(world)
	local function signal()
		return { Connect = function(self, callback) self.fire = callback end }
	end
	local mouse = { MouseButton1 = "button", MouseMovement = "movement" }
	local inputs = { InputBegan = signal(), InputChanged = signal(), InputEnded = signal() }
	local step = signal()
	local player = node("Player")
	node("PlayerGui", player, "PlayerGui")
	player.CharacterAdded = signal()
	local storage = node("ReplicatedStorage")
	local api = node("Folder", storage, "GridironShowcase")
	api.SetMode, api.RefreshRig = { Event = signal() }, { Event = signal() }
	local services = {
		Players = { LocalPlayer = player },
		RunService = { RenderStepped = step },
		UserInputService = inputs,
		ReplicatedStorage = storage,
	}
	luau.load(assert(cameraRuntime), { environment = {
		game = { GetService = function(_, name) return services[name] end },
		workspace = world,
		CFrame = CFrame,
		Vector3 = roblox.Vector3,
		Enum = { CameraType = { Scriptable = "scriptable" }, UserInputType = mouse },
	} })()
	return step, inputs, mouse, api.RefreshRig.Event
end

local function checkDragOrbit()
	local world = node("Workspace")
	local stage = node("Model", world, "GridironShowcaseStage")
	local stand = node("BasePart", stage, "RigStandPoint")
	stand.Position = V(2, 220, 4005)
	local markers = node("Folder", stage, "CameraMarkers")
	local home = node("BasePart", markers, "Cam_Home")
	home.CFrame = CFrame.lookAt(stand.Position + V(-3, 3, 10), stand.Position)
	local showcase = node("Model", stage, "ShowcaseRig")
	showcase.Rig2Showcase = true
	function showcase:PivotTo(cf) self.pivot = cf end
	world.CurrentCamera = {}
	local step, inputs, mouse = installCamera(world)
	step.fire(.2)
	local initial = world.CurrentCamera.CFrame.Position
	inputs.InputBegan.fire({ UserInputType = mouse.MouseButton1, Position = V(0, 0, 0) }, false)
	inputs.InputChanged.fire({ UserInputType = mouse.MouseMovement, Position = V(75, 0, 0) })
	step.fire(.2)
	local rotated = world.CurrentCamera.CFrame
	local expected = stand.Position
		+ CFrame.Angles(0, -75 * .011, 0):VectorToWorldSpace(initial - stand.Position)
	assert((rotated.Position - expected).Magnitude < .01 and not showcase.pivot)
	inputs.InputChanged.fire({ UserInputType = mouse.MouseMovement, Position = V(75 + math.pi / .011, 0, 0) })
	local function radius(position)
		local v = position - stand.Position
		return V(v.X, 0, v.Z).Magnitude
	end
	for _ = 1, 12 do
		step.fire(1 / 60)
		local view = world.CurrentCamera.CFrame
		assert(math.abs(radius(view.Position) - radius(rotated.Position)) < .01, "orbit cut inside the arc")
		assert(view.LookVector:Dot((stand.Position - view.Position).Unit) > math.cos(math.rad(10)),
			"rapid drag turned the camera away from the stand")
	end
	print("Fast drag: maintained the orbit radius and aimed within 10° of the stand")
	showcase.Rig2Showcase = false
	step.fire(.2)
	assert((world.CurrentCamera.CFrame.Position - initial).Magnitude < .01 and showcase.pivot)
	print("Camera drag: orbits around the stand for rig 2; pivots the untagged fallback")
end
checkDragOrbit()

local function makeRig()
	local rig = node("Model")
	local objects = {}
	local function part(name, pos, size)
		local p = node("BasePart", rig, name)
		p.CFrame, p.Position, p.Size, p.Anchored = CFrame.new(pos), pos, size, false
		objects[name] = p
		return p
	end
	local function joint(class, a, b, pivot)
		local j = node(class, rig, b.Name .. class)
		j.Part0, j.Part1 = a, b
		j.C0 = CFrame.new(pivot or V())
	end
	local function motor(a, b, pivot) joint("Motor6D", a, b, pivot) end
	local function weld(a, b) joint("WeldConstraint", a, b) end

	-- Foot and head dimensions/offsets come from the place; other dimensions are proxy geometry.
	local y = 3.345
	local lower = part("LowerTorso", V(0, y - .8, 0), V(1.44, .71, .86))
	part("HumanoidRootPart", V(0, y - .8, 0), V(1.4, 1.2, .8))
	local torso = part("UpperTorso", V(0, y, 0), V(1.73, 1.28, .92))
	motor(lower, torso, V(0, .27, 0))
	local head = part("Head", V(0, y + 1.434, .039), V(1.18, 1.18, 1.18))
	motor(torso, head, V(0, .70, 0))
	local helmet = part("Helmet", V(0, y + 1.59, .015), V(1.40, 1.48, 1.42))
	local mask = part("FaceMask", V(0, y + 1.24, -.72), V(1.22, .67, .39))
	weld(head, helmet)
	weld(helmet, mask)
	local breastplate = part("Breastplate", V(0, y + .38, 0), V(1.48, .77, 1.11))
	weld(torso, breastplate)

	local gearPairs = {}
	local function pair(a, b) table.insert(gearPairs, { a, b }) end
	for _, side in ipairs({ "Left", "Right" }) do
		local s = side == "Left" and -1 or 1
		local cap = part(side .. "Pad", V(s * 1.032, y + .596, 0), V(.61, .38, 1.03))
		weld(torso, cap)
		local upper = part(side .. "UpperArm", V(s * .98, y - .14, 0), V(.44, .93, .51))
		local fore = part(side .. "LowerArm", V(s * .98, y - 1.05, 0), V(.43, .86, .47))
		local hand = part(side .. "Hand", V(s * .98, y - 1.65, 0), V(.39, .35, .41))
		motor(torso, upper, V(s * .98, .43, 0))
		motor(upper, fore, V(0, -.48, 0))
		motor(fore, hand, V(0, -.44, 0))
		part(side .. "UpperLeg", V(s * .40, 1.94, 0), V(.68, 1.25, .76))
		part(side .. "LowerLeg", V(s * .392, .92, .035), V(.54, 1.16, .62))
		part(side .. "Foot", V(s * .392, y - 3.008, -.082), V(.724, .674, 1.076))
		for _, gear in ipairs({ cap, breastplate, helmet, mask }) do
			for _, limb in ipairs({ upper, fore, hand }) do pair(gear, limb) end
		end
		for _, gear in ipairs({ cap, breastplate }) do
			for _, hel in ipairs({ helmet, mask }) do pair(gear, hel) end
			pair(gear, head)
		end
	end
	return rig, objects, gearPairs
end

local workspace, stage, rig, objects, gearPairs, turfY = checkStarterFallback(makeRig)
local feet = { [objects.LeftFoot] = objects.LeftFoot.CFrame, [objects.RightFoot] = objects.RightFoot.CFrame }
local torso = objects.UpperTorso
local bindChest = torso.CFrame
workspace.CurrentCamera = {}
local cameraStep, inputs, mouse, refresh = installCamera(workspace)
local legacySource = fs.readFile("f17_hub/07b_responsive_and_hover.luau")
local legacyGround = luau.load("local M = {}\n" .. assert(legacySource:match("(function M%.groundRig%b().-\nend)"))
	.. "\nreturn M.groundRig", { environment = { CFrame = CFrame } })()

local function axes(cf) return { cf.RightVector, cf.UpVector, cf.LookVector } end
local function separation(a, b)
	local aa, ab = axes(a.CFrame), axes(b.CFrame)
	local candidates = { table.unpack(aa) }
	table.move(ab, 1, 3, 4, candidates)
	for _, u in ipairs(aa) do
		for _, v in ipairs(ab) do table.insert(candidates, u:Cross(v)) end
	end
	local d, best = a.CFrame.Position - b.CFrame.Position, -math.huge
	local function extent(p, ax, n)
		return (p.Size.X * math.abs(ax[1]:Dot(n)) + p.Size.Y * math.abs(ax[2]:Dot(n))
			+ p.Size.Z * math.abs(ax[3]:Dot(n))) / 2
	end
	for _, axis in ipairs(candidates) do
		if axis.Magnitude > 1e-5 then
			local n = axis.Unit
			best = math.max(best, math.abs(d:Dot(n)) - extent(a, aa, n) - extent(b, ab, n))
		end
	end
	return best
end

local render, writes = nil, 0
function workspace:BulkMoveTo(parts, frames)
	writes += 1
	for i, p in ipairs(parts) do
		assert(not feet[p], p.Name .. " was written")
		p.CFrame = frames[i]
		p.Position = p.CFrame.Position
	end
end
local run = { BindToRenderStep = function(_, _, _, callback) render = callback end }
local env = {
	CFrame = CFrame,
	Enum = { BulkMoveMode = { FireCFrameChanged = 0 }, RenderPriority = { Camera = { Value = 200 } } },
	game = { GetService = function(_, name) assert(name == "RunService"); return run end },
	workspace = workspace,
}
luau.load(assert(runtime), { environment = env })()
rig.Rig2Showcase = false
render(.01)
assert(writes == 0, "left a non-rig-2 showcase unchanged")
rig.Rig2Showcase = true
local placementPivots = rig.pivots
local stand = stage:FindFirstChild("RigStandPoint").Position
local poseSpace = CFrame.new(V(stand.X, turfY, stand.Z)) * rig:GetPivot().Rotation
local dt = 1/60
local sampleCount = 336
local samples, initial, dimensions, soles = {}, {}, {}, {}
local min, yawMax, maxHeight, maxDrift = math.huge, 0, 0, 0
local warmup = 36
for k = -warmup, sampleCount do
	if k == 90 then
		inputs.InputBegan.fire({ UserInputType = mouse.MouseButton1, Position = V(0, 0, 0) }, false)
	elseif k == 120 then
		inputs.InputChanged.fire({ UserInputType = mouse.MouseMovement, Position = V(math.pi / .011, 0, 0) })
		refresh.fire(node("Model"))
	elseif k == 140 then
		inputs.InputEnded.fire({ UserInputType = mouse.MouseButton1 })
	end
	legacyGround(stage, rig)
	cameraStep.fire(dt)
	render(dt)
	assert(rig.pivots == placementPivots and stage:FindFirstChild("ShowcaseRig") == rig,
		"runtime moved or replaced the placed rig")
	local measurement = { t = k * dt }
	for f, original in pairs(feet) do
		local cf, half = f.CFrame, f.Size / 2
		local height = cf.Position.Y - math.abs(cf.RightVector.Y) * half.X - math.abs(cf.UpVector.Y) * half.Y
			- math.abs(cf.LookVector.Y) * half.Z - turfY
		local delta = cf.Position - original.Position
		local drift = V(delta.X, 0, delta.Z).Magnitude
		assert(math.abs(height) <= .01, ("%s missed the turf by %.6f studs on sample %d"):format(f.Name, height, k))
		assert(drift == 0 and cf == original, ("%s moved on sample %d"):format(f.Name, k))
		maxHeight = math.max(maxHeight, math.abs(height))
		maxDrift = math.max(maxDrift, drift)
		measurement[f.Name] = { height = height, drift = drift }
	end
	table.insert(soles, measurement)
	for _, p in ipairs(gearPairs) do
		local gap = separation(p[1], p[2])
		assert(gap > 0, ("%s clips %s on frame %d (%.4f studs)"):format(p[1].Name, p[2].Name, k, gap))
		min = math.min(min, gap)
	end
	local _, yaw = bindChest:ToObjectSpace(torso.CFrame):ToOrientation()
	yawMax = math.max(yawMax, math.abs(yaw))
	local frame = {}
	for name, object in pairs(objects) do
		local c = { poseSpace:ToObjectSpace(object.CFrame):GetComponents() }
		if k == 0 then
			initial[name] = c
			dimensions[name] = { object.Size.X, object.Size.Y, object.Size.Z }
		elseif k == sampleCount then
			for i, x in ipairs(c) do assert(math.abs(x - initial[name][i]) < 1e-5, name .. " snaps at the loop") end
		end
		frame[name] = c
	end
	if k >= 0 and k < sampleCount and k % 2 == 0 then table.insert(samples, frame) end
end
assert(math.deg(yawMax) > 16, "torso did not rotate")
print(("Grounded clone: %d samples with Hub grounding, 180° orbit drag and refresh; max sole error %.6f studs, max XZ drift %.6f studs, zero runtime pivots")
	:format(#soles, maxHeight, maxDrift))
print(("Rig 2 proxy: %d loop samples plus entry, feet fixed at turf, %.1f° twist, seamless loop, min gear gap %.4f studs")
	:format(sampleCount + 1, math.deg(yawMax), min))
if process.args[1] then
	fs.writeFile(process.args[1], serde.encode("json", {
		dimensions = dimensions, frames = samples, gap = min, turfY = turfY, soles = soles,
		maxHeight = maxHeight, maxDrift = maxDrift, drag = { 90 * dt, 140 * dt }, snap = 120 * dt,
	}))
end
