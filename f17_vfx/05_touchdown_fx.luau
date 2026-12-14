-- Gridiron VFX: install end-zone staging and camera shake (Studio Edit mode).
if game:GetService("RunService"):IsRunning() then return end
local folder = assert(game:GetService("ReplicatedStorage"):FindFirstChild("GridironVFX"), "Run chunk 01 first")
local source = [==[
local Run = game:GetService("RunService")
local Fx = require(script.Parent:WaitForChild("ParticleProfiles"))
local Motion = require(script.Parent:WaitForChild("MotionFX"))
local Score = {}

local function findZone(pos, team)
	local best, score = nil, 70
	local other = if team == "home" then "endzoneaway" elseif team == "away" then "endzonehome" else ""
	for _, item in workspace:GetDescendants() do
		if item:IsA("BasePart") then
			local name = item.Name:lower():gsub("[^%w]", "")
			if name == "endzonehome" or name == "endzoneaway" or name == "ezw" or name == "eze"
				or item:GetAttribute("GridironEndZone") == true then
				local near = item.CFrame:PointToObjectSpace(pos)
				local half = item.Size / 2
				local offset = Vector3.new(math.max(0, math.abs(near.X) - half.X), near.Y, math.max(0, math.abs(near.Z) - half.Z))
				local d = offset.Magnitude
				if name == other then d -= 8 end
				if d < score then best, score = item, d end
			end
		end
	end
	return best
end

local shakeTime, strength, prevCamera, applied, original = 0, 0
Run:BindToRenderStep("GridironVFXShake", Enum.RenderPriority.Camera.Value + 1, function(dt)
	local camera = workspace.CurrentCamera
	if prevCamera and prevCamera.CFrame == applied then prevCamera.CFrame = original end
	prevCamera = nil
	shakeTime = math.max(0, shakeTime - dt)
	if not camera or camera.CameraType == Enum.CameraType.Scriptable or shakeTime == 0 then return end
	local t = 0.42 - shakeTime
	local gain = strength * (shakeTime / 0.42)^2 * math.min(1, t * 45)
	original = camera.CFrame
	camera.CFrame = original * CFrame.new(math.sin(t * 56) * gain * 0.04, math.sin(t * 69) * gain * 0.06, 0)
		* CFrame.Angles(math.sin(t * 60) * gain * 0.008, math.sin(t * 45) * gain * 0.004, 0)
	applied, prevCamera = camera.CFrame, camera
end)

function Score.play(pos, team, actor, camera, style)
	local zone = findZone(pos or camera.CFrame.Position, if type(team) == "string" then team:lower() else "")
	if zone then
		local x = zone.Size.X >= zone.Size.Z
		local width = (if x then zone.Size.X else zone.Size.Z) * 0.32
		local axis = if x then zone.CFrame.RightVector else zone.CFrame.LookVector
		pos = zone.Position + Vector3.yAxis * (zone.Size.Y / 2 + 0.12)
		for i = -1, 1 do
			local jet = pos + axis * width * i
			if (jet - camera.CFrame.Position).Magnitude <= 260 then Fx.pyro(jet, style) end
		end
	elseif pos then
		local hit = Motion.ground(pos + Vector3.yAxis * 2, 10, actor)
		pos = if hit then hit.Position + hit.Normal * 0.12 else pos
		Fx.pyro(pos, style)
	else return nil end
	shakeTime, strength = 0.42, math.clamp(1 - (pos - camera.CFrame.Position).Magnitude / 120, 0, 1)
	return pos
end

return Score
]==]

local old = folder:FindFirstChild("TouchdownFX")
if old then
	assert(old:GetAttribute("GridironVFXOwned"), "TouchdownFX path is already in use")
	old:Destroy()
end
local module = Instance.new("ModuleScript")
module.Name, module.Source = "TouchdownFX", source
module:SetAttribute("GridironVFXOwned", true)
module.Parent = folder
print("[GridironVFX] Touchdown presentation installed.")
