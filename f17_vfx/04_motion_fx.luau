-- Gridiron VFX: install cleat contact and spiral flight sampling (Studio Edit mode).
if game:GetService("RunService"):IsRunning() then return end
local folder = assert(game:GetService("ReplicatedStorage"):FindFirstChild("GridironVFX"), "Run chunk 01 first")
local source = [==[
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local Ball = require(script.Parent:WaitForChild("FootballFinish"))
local Fx = require(script.Parent:WaitForChild("ParticleProfiles"))
local Styles = require(script.Parent:WaitForChild("StyleProfiles"))
local Motion, states = {}, setmetatable({}, { __mode = "k" })
local ray = RaycastParams.new()
ray.FilterType, ray.IgnoreWater, ray.RespectCanCollide = Enum.RaycastFilterType.Exclude, true, true

local function flat(v) return Vector3.new(v.X, 0, v.Z) end
function Motion.root(character)
	local part = character and character:FindFirstChild("HumanoidRootPart")
	return if part and part:IsA("BasePart") then part else nil
end

function Motion.ground(pos, range, extra)
	local excluded = {}
	for _, player in Players:GetPlayers() do
		if player.Character then table.insert(excluded, player.Character) end
	end
	if extra then table.insert(excluded, extra) end
	local football = workspace:FindFirstChild("Football")
	if football then table.insert(excluded, football) end
	ray.FilterDescendantsInstances = excluded
	local hit = workspace:Raycast(pos, Vector3.new(0, -range, 0), ray)
	if not hit then return nil, false end
	local turf = hit.Material == Enum.Material.Grass or hit.Material == Enum.Material.LeafyGrass
	local item = hit.Instance
	while item and item ~= workspace and not turf do
		local name = item.Name:lower()
		turf = item:GetAttribute("GridironTurf") == true or name == "practicefield"
			or name == "footballfield" or name == "gridironfield" or name == "turf"
		item = item.Parent
	end
	return hit, turf
end

local function state(character)
	local s = states[character]
	if not s then s = { last = -math.huge, left = false }; states[character] = s end
	return s
end

function Motion.step(character, hard)
	local root = Motion.root(character)
	if not root then return end
	local s = state(character)
	local now = os.clock()
	if now - s.last < (if hard then 0.14 else 0.24) then return end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return end
	s.left = not s.left
	local foot = character:FindFirstChild(if s.left then "LeftFoot" else "RightFoot")
		or character:FindFirstChild(if s.left then "Left Leg" else "Right Leg")
	local origin = if foot and foot:IsA("BasePart") then foot.Position + Vector3.yAxis * 0.55
		else root.Position + root.CFrame.RightVector * (if s.left then -0.46 else 0.46)
	local hit, turf = Motion.ground(origin, if foot and foot:IsA("BasePart") then foot.Size.Y / 2 + 0.95
		else math.max(3.4, root.Size.Y / 2 + humanoid.HipHeight + 0.65), character)
	if hit and turf then
		s.last = now
		Fx.cleats(hit.Position + hit.Normal * 0.05, flat(root.AssemblyLinearVelocity), hard, Styles.forCharacter(character))
	end
end

local function footprint(camera)
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = Motion.root(character)
		if root and (root.Position - camera.CFrame.Position).Magnitude < 120 then
			local s = state(character)
			local velocity, forward = flat(root.AssemblyLinearVelocity), flat(root.CFrame.LookVector)
			local speed = velocity.Magnitude
			local cut = s.velocity and s.velocity.Magnitude >= 10 and speed >= 9 and s.velocity.Unit:Dot(velocity.Unit) < 0.76
			local spin = s.forward and speed >= 8 and s.forward:Dot(forward) < 0.65
			s.velocity, s.forward = velocity, forward
			if cut or spin or speed >= 18 then Motion.step(character, cut or spin) end
		elseif character then
			states[character] = nil
		end
	end
end

local hub, strands, body, lastPosition, angle, velocity, flying
local launchStyle, launchTime, carryStyle
function Motion.pass(style)
	launchStyle, launchTime = style, os.clock()
end
local function build()
	if hub then return end
	hub = Instance.new("Part")
	hub.Name, hub.Size, hub.Transparency = "GridironVFXSpiral", Vector3.one * 0.1, 1
	hub.Anchored, hub.CanCollide, hub.CanTouch, hub.CanQuery, hub.CastShadow = true, false, false, false, false
	strands, angle = {}, 0
	for i = 1, 2 do
		local a, b, trail = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Trail")
		a.Parent, b.Parent = hub, hub
		trail.Attachment0, trail.Attachment1, trail.Enabled = a, b, false
		trail.MinLength, trail.FaceCamera = 0.05, false
		trail.WidthScale = NumberSequence.new(1, 0.1)
		trail.Parent = hub
		strands[i] = {a, b, trail}
	end
	hub.Parent = workspace
end

local function disable(clear)
	for _, strand in strands or {} do
		strand[3].Enabled = false
		if clear then strand[3]:Clear() end
	end
	flying = false
end

local function flight(dt, camera)
	local target = Ball.part(workspace:FindFirstChild("Football"))
	if target ~= body then
		disable(true)
		body, lastPosition, velocity = target, nil, Vector3.zero
		carryStyle = nil
	end
	if not body then return end
	local pos = body.Position
	local delta = lastPosition and (pos - lastPosition)
	lastPosition = pos
	if delta and delta.Magnitude > math.max(16, dt * 260) then
		velocity = Vector3.zero
		disable(true)
		return
	end
	local measured = if delta then delta / math.max(dt, 1/240) else Vector3.zero
	velocity = velocity:Lerp(measured, 1 - math.exp(-dt * 16))
	local physical = body.AssemblyLinearVelocity
	local v = if not body.Anchored and physical.Magnitude >= 25 then physical else velocity
	local phase = workspace:GetAttribute("MatchPhase")
	local carried = workspace:GetAttribute("IsCarrying") == true or body:GetAttribute("IsCarrying") == true
	if carried then carryStyle = Styles.forPlayer(Styles.carrier()) end
	if phase == "Kickoff" or phase == "Ended" then launchStyle, carryStyle = nil, nil end
	if carried or phase == "Kickoff" or phase == "Countdown" or phase == "Snap"
		or phase == "Ended" or phase == "Touchdown" or v.Magnitude < (if flying then 30 else 40)
		or (camera.CFrame.Position - pos).Magnitude > 240 then
		disable(false)
		return
	end
	build()
	if not flying then
		local style = (launchStyle and os.clock() - launchTime < 1.2 and launchStyle)
			or carryStyle or Styles.forPlayer(Styles.carrier())
		launchStyle, carryStyle = nil, nil
		for _, strand in strands do Styles.trail(strand[3], style) end
	end
	flying = true
	local radius = math.clamp(math.min(body.Size.X, body.Size.Y, body.Size.Z) * 0.52, 0.11, 0.75)
	hub.CFrame = CFrame.lookAt(pos, pos + v, if math.abs(v.Unit.Y) > 0.98 then Vector3.xAxis else Vector3.yAxis)
	angle += dt * math.clamp(v.Magnitude * 0.70, 24, 65)
	for i, strand in strands do
		local theta = angle + (i - 1) * math.pi
		local radial = Vector3.new(math.cos(theta), math.sin(theta), 0)
		strand[1].Position, strand[2].Position = radial * radius * 0.83, radial * radius * 1.02
		strand[3].Enabled = true
	end
end

function Motion.start()
	local elapsed = 0
	Run.RenderStepped:Connect(function(dt)
		local camera = workspace.CurrentCamera
		if not camera then return end
		flight(dt, camera)
		elapsed += dt
		if elapsed >= 0.065 then
			elapsed = 0
			footprint(camera)
		end
	end)
end

return Motion
]==]

local old = folder:FindFirstChild("MotionFX")
if old then
	assert(old:GetAttribute("GridironVFXOwned"), "MotionFX path is already in use")
	old:Destroy()
end
local module = Instance.new("ModuleScript")
module.Name, module.Source = "MotionFX", source
module:SetAttribute("GridironVFXOwned", true)
module.Parent = folder
print("[GridironVFX] Motion profiles installed.")
