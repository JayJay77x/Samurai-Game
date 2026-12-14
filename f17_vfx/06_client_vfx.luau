-- Gridiron VFX: connect presentation to match cues (Studio Edit mode).
if game:GetService("RunService"):IsRunning() then return end
local starter = game:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts")
assert(starter, "StarterPlayerScripts is missing")
local source = [==[
local Players = game:GetService("Players")
local rs = game:GetService("ReplicatedStorage")
local folder = rs:WaitForChild("GridironVFX")
local Cue = folder:WaitForChild("Cue")
local Ball = require(folder:WaitForChild("FootballFinish"))
local Fx = require(folder:WaitForChild("ParticleProfiles"))
local Motion = require(folder:WaitForChild("MotionFX"))
local Score = require(folder:WaitForChild("TouchdownFX"))
local Styles = require(folder:WaitForChild("StyleProfiles"))
local aliases = {
	sprint = "cleat", sprintstart = "cleat", cut = "cleat", cutleft = "cleat", cutright = "cleat",
	juke = "cleat", jukeleft = "cleat", jukeright = "cleat", leftjuke = "cleat", rightjuke = "cleat",
	spin = "cleat", spinmove = "cleat", houdini = "cleat",
	onehand = "catch", onehanded = "catch", onehandcatch = "catch", onehandedcatch = "catch",
	contestedcatch = "catch", highpointsnag = "catch", jumpball = "catch",
	hitstick = "impact", hitsticktackle = "impact",
	touchdown = "td", td = "td",
	pass = "pass", passball = "pass", qbthrow = "pass", qbpass = "pass", throw = "pass", throwball = "pass",
}
local function norm(s) return s:lower():gsub("[^%w]", "") end
local function canonical(value)
	return if type(value) == "string" then aliases[norm(value)] else nil
end
local function target(value, data)
	if typeof(value) == "Instance" then
		if value:IsA("Player") then data.player = data.player or value
		elseif value:IsA("Model") then data.actor = data.actor or value end
	elseif type(value) == "number" then
		data.player = data.player or Players:GetPlayerByUserId(value)
	elseif type(value) == "string" then
		local player = Players:FindFirstChild(value)
		if player and player:IsA("Player") then data.player = data.player or player end
	end
end
local function vector(v)
	return typeof(v) == "Vector3" and v.Magnitude < 1e6
end
local function decode(...)
	local data = {}
	local function read(allowName, value, depth)
		if depth >= 3 then return end
		if type(value) == "table" then
			data.kind = data.kind or canonical(value.Action or value.action or value.Move or value.Type)
			target(value.Player or value.UserId or value.Thrower or value.Scorer or value.Receiver or value.Tackler, data)
			target(value.Character or value.Target, data)
			data.team = data.team or value.Team or value.TouchdownTeam
			data.hand = data.hand or value.Hand
			read(false, value.Position or value.position, depth + 1)
			read(false, value.Data, depth + 1)
		elseif vector(value) then
			data.pos = data.pos or value
		elseif typeof(value) == "Instance" then
			target(value, data)
			if not data.pos and value:IsA("BasePart") then data.pos = value.Position end
		elseif type(value) == "string" then
			local name = norm(value)
			data.kind = data.kind or aliases[name]
			if name == "home" or name == "away" then data.team = data.team or value
			elseif allowName and not aliases[name] then target(value, data) end
		end
	end
	for index = 1, select("#", ...) do read(true, select(index, ...), 0) end
	data.actor = data.actor or (data.player and data.player.Character)
	return data
end
local last = {}
local function profile(data)
	if data.player then return Styles.forPlayer(data.player) end
	if data.actor then return Styles.forCharacter(data.actor) end
	return Styles.forPlayer(if data.kind == "impact" then Styles.solo() else Styles.carrier())
end
local function dispatch(data)
	local kind, actor, camera = data.kind, data.actor, workspace.CurrentCamera
	if not kind or not camera then return end
	if kind == "pass" then Motion.pass(profile(data)); return end
	local root = Motion.root(actor)
	if kind == "cleat" then
		actor = actor or Players.LocalPlayer.Character
		root = Motion.root(actor)
		if root and (root.Position - camera.CFrame.Position).Magnitude < 120 then Motion.step(actor, true) end
		return
	end
	local ball = Ball.part(workspace:FindFirstChild("Football"))
	local pos = data.pos
	if not pos and kind == "catch" and actor then
		local side = if type(data.hand) == "string" and data.hand:lower() == "left" then "Left" else "Right"
		local hand = actor:FindFirstChild(side .. "Hand") or actor:FindFirstChild(side .. " Arm")
		if ball and root and (ball.Position - root.Position).Magnitude < 6 then pos = ball.Position
		elseif hand and hand:IsA("BasePart") then pos = hand.Position end
	end
	pos = pos or (root and root.Position) or (kind ~= "impact" and ball and ball.Position)
	if pos and (pos - camera.CFrame.Position).Magnitude > (if kind == "td" then 260 else 140) then return end
	if not pos and kind ~= "td" then return end
	local now, recent = os.clock(), last[kind]
	if recent and now - recent.time < (if kind == "td" then 1.4 else 0.18)
		and (kind == "td" or (pos - recent.pos).Magnitude < 8) then return end
	local style = profile(data)
	if kind == "td" then
		pos = Score.play(pos, data.team, actor, camera, style)
		if not pos then return end
	elseif kind == "impact" then
		local hit, turf = Motion.ground(pos + Vector3.yAxis * 2, 10, actor)
		Fx.impact(if hit then hit.Position else pos, if hit then hit.Normal else Vector3.yAxis, turf, style)
	else
		Fx.catch(pos, style)
	end
	last[kind] = {time = now, pos = pos}
end

Cue.OnClientEvent:Connect(function(...) dispatch(decode(...)) end)
local function touchdown(...) dispatch(decode("Touchdown", ...)) end
local hooked = setmetatable({}, {__mode = "k"})
local function watch(item)
	if hooked[item] or item == Cue or not (item:IsA("RemoteEvent") or item:IsA("UnreliableRemoteEvent")) then return end
	local name = item.Name
	local parent = item.Parent
	if name == "Touchdown" or name == "TouchdownEvent" then
		item.OnClientEvent:Connect(touchdown)
	elseif name == "GridironAnimationRelay" then
		item.OnClientEvent:Connect(function(action)
			if canonical(action) == "cleat" then dispatch({kind = "cleat"}) end
		end)
	elseif name:match("^MatchActions?$") or name == "MatchActionEvent" or name == "MatchActionRemote"
		or name == "HitStick" or name == "HitStickEvent" or name == "HitStickTackle"
		or name == "OneHandCatch" or name == "OneHandCatchEvent"
		or name == "ContestedCatch" or name == "ContestedCatchEvent"
		or (parent and (parent.Name == "MatchAction" or parent.Name == "MatchActions")) then
		local action = name:gsub("Event$", "")
		item.OnClientEvent:Connect(function(...) dispatch(decode(action, ...)) end)
	else return end
	hooked[item] = true
end
for _, container in { rs, workspace } do
	for _, item in container:GetDescendants() do watch(item) end
	container.DescendantAdded:Connect(watch)
end
workspace:GetAttributeChangedSignal("MatchPhase"):Connect(function()
	if workspace:GetAttribute("MatchPhase") == "Touchdown" then
		task.defer(function() touchdown(workspace:GetAttribute("TouchdownTeam")) end)
	end
end)
Motion.start()
]==]

local old = starter:FindFirstChild("GridironVFXClient")
if old then
	assert(old:GetAttribute("GridironVFXOwned"), "GridironVFXClient path is already in use")
	old:Destroy()
end
local client = Instance.new("LocalScript")
client.Name, client.Source = "GridironVFXClient", source
client:SetAttribute("GridironVFXOwned", true)
client.Parent = starter
print("[GridironVFX] Client effects installed.")
