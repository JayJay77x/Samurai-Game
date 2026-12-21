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
	local object = { Name = name, entries = {}, descendants = {} }
	if parent then
		parent.entries[name] = object
		table.insert(parent.descendants, object)
	end
	function object:IsA(candidate)
		return class == candidate or (class == "Motor6D" and candidate == "JointInstance")
	end
	function object:FindFirstChild(child) return self.entries[child] end
	object.WaitForChild = object.FindFirstChild
	function object:GetDescendants() return self.descendants end
	function object:IsDescendantOf(ancestor) return parent == ancestor end
	function object:GetAttribute(attribute) return self[attribute] end
	return object
end

local function checkStarterFallback()
	local editWorld, starterPlayer, storage = node("Workspace"), node("StarterPlayer"), node("ServerStorage")
	local editStage = node("Model", editWorld, "GridironShowcaseStage")
	local markers = node("Folder", editStage, "CameraMarkers")
	function markers:ClearAllChildren() end
	local initial = node("Model", editStage, "ShowcaseRig")
	local function destroy(model)
		assert(editStage.entries.ShowcaseRig == model)
		editStage.entries.ShowcaseRig = nil
		model.destroyed = true
	end
	initial.Destroy = destroy
	local starter = node("Model", starterPlayer, "StarterCharacter")
	starter.Archivable = false
	function starter:GetFullName() return "StarterPlayer.StarterCharacter" end
	function starter:Clone()
		assert(self.Archivable and not self.destroyed)
		local clone = node("Model")
		local pivot = CFrame.identity
		function clone:SetAttribute(key, val) self[key] = val end
		function clone:FindFirstChildOfClass() return nil end
		function clone:GetBoundingBox() return pivot, V(1, 5.369, 1) end
		function clone:GetPivot() return pivot end
		function clone:PivotTo(cf) pivot = cf end
		clone.Destroy = destroy
		return setmetatable(clone, {
			__newindex = function(model, key, value)
				rawset(model, key, value)
				if key == "Parent" then value.entries[model.Name] = model end
			end,
		})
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
		Instance = { new = function() return { SetAttribute = function() end } end },
	} })
	install()
	local clone = assert(editStage:FindFirstChild("ShowcaseRig"))
	assert(clone.Rig2Showcase and initial.destroyed and not starter.Archivable)
	install()
	local replacement = assert(editStage:FindFirstChild("ShowcaseRig"))
	assert(replacement.Rig2Showcase and clone.destroyed and replacement ~= clone)
	assert(starterPlayer:FindFirstChild("StarterCharacter") == starter and not starter.Archivable)
	print("StarterCharacter-only Edit mode: installed and replaced tagged ShowcaseRig")
end
checkStarterFallback()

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

local workspace = node("Workspace")
local stage = node("Model", workspace, "GridironShowcaseStage")
local rig = node("Model", stage, "ShowcaseRig")
local objects = {}
local function part(name, pos, size)
	local p = node("BasePart", rig, name)
	p.CFrame, p.Size, p.Anchored = CFrame.new(pos), size, true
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

local gearPairs, feet = {}, {}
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
	local foot = part(side .. "Foot", V(s * .392, y - 3.008, -.082), V(.724, .674, 1.076))
	feet[foot] = foot.CFrame
	for _, gear in ipairs({ cap, breastplate, helmet, mask }) do
		for _, limb in ipairs({ upper, fore, hand }) do pair(gear, limb) end
	end
	for _, gear in ipairs({ cap, breastplate }) do
		for _, hel in ipairs({ helmet, mask }) do pair(gear, hel) end
		pair(gear, head)
	end
end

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
render(.01)
assert(writes == 0, "left a non-rig-2 showcase unchanged")
rig.Rig2Showcase = true
local sampleCount = 336
local samples, initial, dimensions = {}, {}, {}
local min, yawMax = math.huge, 0
local warmup = 36
for k = -warmup, sampleCount do
	render(5.6 / sampleCount)
	for f, original in pairs(feet) do
		assert(f.CFrame == original and math.abs(f.CFrame.Position.Y - f.Size.Y / 2) < 1e-5)
	end
	for _, p in ipairs(gearPairs) do
		local gap = separation(p[1], p[2])
		assert(gap > 0, ("%s clips %s on frame %d (%.4f studs)"):format(p[1].Name, p[2].Name, k, gap))
		min = math.min(min, gap)
	end
	local _, yaw = torso.CFrame:ToOrientation()
	yawMax = math.max(yawMax, math.abs(yaw))
	local frame = {}
	for name, object in pairs(objects) do
		local c = { object.CFrame:GetComponents() }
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
print(("Rig 2 proxy: %d loop samples plus entry, feet fixed at turf, %.1f° twist, seamless loop, min gear gap %.4f studs")
	:format(sampleCount + 1, math.deg(yawMax), min))
if process.args[1] then
	fs.writeFile(process.args[1], serde.encode("json", { dimensions = dimensions, frames = samples, gap = min }))
end
