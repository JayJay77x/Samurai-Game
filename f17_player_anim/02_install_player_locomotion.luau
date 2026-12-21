-- Studio Command Bar, Edit mode. Install character-local locomotion.
assert(not game:GetService("RunService"):IsRunning(), "Stop Play before installing locomotion")
local rig = assert(game:GetService("StarterPlayer"):FindFirstChild("StarterCharacter"), "Repair StarterCharacter first")
local humanoid = rig:FindFirstChildOfClass("Humanoid")
assert(humanoid and humanoid:FindFirstChildOfClass("Animator"), "Run chunk 01 first")
local name = "GridironPlayerLocomotion"
local controller = rig:FindFirstChild(name)
assert(not controller or controller:IsA("LocalScript"), "Unexpected StarterCharacter." .. name)

local source = [==[
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local character = script.Parent
local player = Players.LocalPlayer
if not player or player.Character ~= character then return end

local humanoid = character:WaitForChild("Humanoid")
local root = character:WaitForChild("HumanoidRootPart")
local animator = humanoid:WaitForChild("Animator")
local state = Enum.HumanoidStateType
local priority = Enum.AnimationPriority
local clips = {
	Idle = { 507766666, priority.Idle, true },
	Run = { 507767714, priority.Movement, true },
	Sprint = { 656118852, priority.Movement, true },
	Jump = { 507765000, priority.Movement, false },
	Fall = { 507767968, priority.Movement, true },
}
local tracks = {}
for key, clip in clips do
	local animation = Instance.new("Animation", script)
	animation.Name = key
	animation.AnimationId = "rbxassetid://" .. clip[1]
	local ok, track = pcall(animator.LoadAnimation, animator, animation)
	if ok then
		track.Priority, track.Looped = clip[2], clip[3]
		tracks[key] = track
	else
		warn("[Player animation] Could not load " .. key .. ": " .. tostring(track))
	end
end

local function ready(key)
	local track = tracks[key]
	return track and track.Length > 0
end

local current, rate
local running, sprinting = false, false
local jumpTime = 0
local function update(dt)
	local velocity = root.AssemblyLinearVelocity
	local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
	local pose, nextRate = nil, 1
	local motion = humanoid:GetState()
	jumpTime = math.max(0, jumpTime - dt)
	if motion == state.Running or motion == state.Landed then
		local moving = humanoid.MoveDirection.Magnitude > 0.01
		running = moving and speed > (if running then 0.5 else 1)
		sprinting = running and speed >= (if sprinting then 17 else 18)
		if sprinting and ready("Sprint") then
			pose, nextRate = "Sprint", math.clamp(speed / 24, 0.75, 1.5)
		elseif running then
			pose, nextRate = "Run", math.clamp(speed / 16, 0.6, 1.65)
		else
			pose = "Idle"
		end
	elseif motion == state.Jumping then
		pose = "Jump"
		if current ~= "Jump" then jumpTime = 0.25 end
	elseif motion == state.Freefall then
		pose = if jumpTime > 0 and current == "Jump" then "Jump" else "Fall"
	end
	if pose and not ready(pose) then pose = nil end

	local track = pose and tracks[pose]
	if current ~= pose then
		local previous = current and tracks[current]
		local stridePhase
		if previous and (current == "Run" or current == "Sprint") and (pose == "Run" or pose == "Sprint") then
			stridePhase = previous.TimePosition / previous.Length
		end
		local fade = if pose == "Jump" then 0.10 else 0.18
		if track then
			track:Play(fade, 1, nextRate)
			if stridePhase then track.TimePosition = stridePhase * track.Length end
		end
		if previous then previous:Stop(fade) end
		current, rate = pose, nextRate
	elseif track and math.abs(nextRate - rate) >= 0.04 then
		track:AdjustSpeed(nextRate)
		rate = nextRate
	end
end

local frame, died, removing
local function stop()
	frame:Disconnect()
	died:Disconnect()
	removing:Disconnect()
	for _, track in tracks do track:Stop(0.12) end
end
frame = RunService.PreAnimation:Connect(update)
died = humanoid.Died:Connect(stop)
removing = player.CharacterRemoving:Connect(function(old)
	if old == character then stop() end
end)
]==]

local actions = game:GetService("ReplicatedStorage"):FindFirstChild("MatchActionAnimator")
local patched
if actions and actions:IsA("ModuleScript") then
	local text = actions.Source
	local marker = "-- Gridiron player locomotion handoff"
	if text:find("function A.StartLocomotion", 1, true) and not text:find(marker, 1, true) then
		local signature = "function A.StartLocomotion(character: Model): boolean"
		local _, last = text:find(signature .. "\n", 1, true)
		assert(last, "Unrecognized MatchActionAnimator.StartLocomotion signature")
		patched = text:sub(1, last) .. [==[
	-- Gridiron player locomotion handoff
	local playerController = character:FindFirstChild("GridironPlayerLocomotion")
	if not IS_SERVER and playerController and playerController:IsA("LocalScript") and playerController.Enabled then
		return false
	end
]==] .. text:sub(last + 1)
	end
end
if not controller then
	controller = Instance.new("LocalScript")
	controller.Name = name
end
controller.Source = source
controller.Enabled = true
controller.Parent = rig
if patched then actions.Source = patched end
print("[Player animation] Installed idle/run/sprint/jump/fall for StarterCharacter")
