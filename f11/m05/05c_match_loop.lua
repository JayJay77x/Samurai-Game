local prefix = "[GridironFix][05c] "
if game.PlaceId ~= 113912396823399 or game:GetService("RunService"):IsRunning() then return end
local storage = game:GetService("ServerStorage")
local source = [==[
-- GridironQA: six-stage solo runtime v3.1
local run = game:GetService("RunService")
local world = game:GetService("Workspace")
local players = game:GetService("Players")
local storage = game:GetService("ServerStorage")
local Protocol = require(storage:FindFirstChild("GridironQA_MatchProtocolV3"))
local Arena = require(storage:FindFirstChild("GridironQA_MatchArenaV3"))
local Runtime = {}
local active, handler
local up = Vector3.new(0, 1, 0)

local function option(value, default, min, max)
	return if type(value) == "number" and value == value then math.clamp(value, min, max) else default
end

function Runtime.action(player, name, target)
	if active and active.Player == player and handler then return handler(name, target) end
	return false, "No active solo match"
end

function Runtime.start(player, mode, options, publish, module)
	if active then
		if active.Player == player then return true, active end
		return false, "Solo match active"
	end
	if not module then return false, "Apply 05d" end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not root:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then
		return false, "Character not ready"
	end
	local config = if type(options) == "table" then options else {}
	local countdown = option(config.CountdownSeconds or config.Countdown, 3, 0.1, 15)
	local kickoff = option(config.KickoffSeconds, 3, 0.1, 12)
	local snap = option(config.SnapSeconds, 3, 0.1, 12)
	local celebration = option(config.TouchdownSeconds, 2.5, 0.1, 8)
	local duration = option(config.MatchSeconds or config.Duration, 34, 1, 90)
	local state = {
		Player = player, Mode = mode, Countdown = countdown, Clock = duration, TimeRemaining = duration,
		HomeScore = 0, AwayScore = 0, Passed = false, PassComplete = false, IsCarrying = false, Touchdown = false,
	}
	local folder = Instance.new("Folder")
	folder.Name = "GridironQA_Practice"
	local arena, moved, physical
	local connections = {}
	local pivot = character:GetPivot()
	local phaseTime, liveTime = 0, 0
	local carrier, home, receiver, flight
	active = state
	local function send(phase)
		local changed = phase ~= nil and phase ~= state.Phase
		if changed then
			phaseTime = 0
			state.Phase, state.Stage, state.MatchState, state.MatchPhase = phase, phase, phase, phase
		end
		publish(state)
		Protocol.publish(state, module, changed)
	end
	local function done(reason, reward)
		if active ~= state then return end
		handler = nil
		state.Reason, state.IsCarrying, state.BallCarrier = reason, false, nil
		for _, connection in connections do connection:Disconnect() end
		if arena then arena.Release() end
		folder:Destroy()
		if moved and player.Parent == players and player.Character == character and humanoid.Health > 0 then
			character:PivotTo(pivot)
		end
		send("Ended")
		if reward and player.Parent == players then Protocol.reward(player, state, module) end
		active = nil
	end
	local function carry(part, isHome)
		carrier, home, flight = part, isHome, nil
		state.IsCarrying = part ~= nil
		state.BallCarrier = if part == root then player.Name elseif part then part.Name else nil
		if part then arena.Move(part.Position + up * 1.4) end
	end
	local function pass(target)
		local advance = arena.Flight(physical.Position, target, receiver)
		if not advance then return false end
		carry(nil)
		flight = advance
		state.Passed, state.PassComplete = true, false
		send()
		return true
	end
	local function touchdown(zone)
		local team = if zone == "Away" then "Home" else "Away"
		local key = team .. "Score"
		state[key] += 7
		state.Touchdown, state.TouchdownTeam = true, team
		send("Touchdown")
	end
	local function tick(dt)
		if player.Parent ~= players or player.Character ~= character or humanoid.Health <= 0 or not root.Parent then
			return done("PlayerUnavailable", false)
		end
		phaseTime += dt
		local phase = state.Phase
		if phase == "Countdown" then
			state.Countdown = math.max(0, countdown - phaseTime)
			if state.Countdown == 0 then
				state.Football, physical = arena.Kickoff()
				send("Kickoff")
			else send() end
		elseif phase == "Kickoff" then
			if phaseTime >= kickoff then send("Snap") end
		elseif phase == "Snap" then
			if phaseTime >= snap or (state.Snapped and phaseTime >= math.min(snap, 0.35)) then
				state.Snapped = true
				carry(root, true)
				send("Live")
			end
		elseif phase == "Live" then
			liveTime += dt
			state.Clock = math.max(0, duration - liveTime)
			state.TimeRemaining = state.Clock
			if carrier and carrier ~= root and carrier.Parent ~= folder then carry(nil) end
			local goal = if home then "Away" else "Home"
			if carrier and arena.ZoneAt(carrier.Position) == goal then return touchdown(goal) end
			if state.Clock == 0 then return done("TimeExpired", true) end
			if flight then
				local landed, catcher = flight(dt)
				if landed then
					state.PassComplete = catcher ~= nil and catcher.Home
					if catcher then carry(catcher.Part, catcher.Home) else carry(root, true) end
				end
			elseif carrier then
				arena.Advance(carrier, home, dt)
				if not state.Passed and liveTime >= 2.5 and pass() then return end
			end
			send()
		elseif phase == "Touchdown" and phaseTime >= celebration then
			done("Touchdown", true)
		end
	end
	local ok, failure = pcall(function()
		arena = Arena.open(folder, root, mode)
		for _, bot in arena.Bots do if bot.Home then receiver = bot.Part; break end end
		folder.Parent = world
		moved = true
		character:PivotTo(CFrame.new(arena.Spawn))
		handler = function(action, target)
			if type(action) ~= "string" then return false end
			action = action:lower()
			if (action == "snap" or action == "snapball") and state.Phase == "Snap" then
				state.Snapped = true
				return true
			elseif state.Phase == "Live" and player.Character == character and root.Parent and humanoid.Health > 0 then
				if (action == "pass" or action == "throw" or action == "passball" or action == "throwball")
					and carrier == root then return pass(target) end
				if action == "tackle" and carrier and not home and carrier.Parent == folder
					and (carrier.Position - root.Position).Magnitude <= 5 then
					carry(nil)
				elseif (action == "carry" or action == "carryball") and not carrier and not flight
					and (physical.Position - root.Position).Magnitude < 10 then
					carry(root, true)
				else
					return false
				end
				send()
				return true
			end
			return false
		end
		Protocol.clearRewards(player, module)
		send("Countdown")
		for _, connection in Protocol.connect(player, handler) do table.insert(connections, connection) end
		local elapsed = 0
		table.insert(connections, run.Heartbeat:Connect(function(dt)
			elapsed += dt
			if elapsed < 0.05 then return end
			local step = elapsed
			elapsed = 0
			local tickOk, err = pcall(tick, step)
			if not tickOk then warn("[GridironFix] " .. tostring(err)); done("RuntimeError", false) end
		end))
	end)
	if not ok then
		warn("[GridironFix] " .. tostring(failure))
		done("SetupFailed", false)
		return false, "Solo setup failed"
	end
	return true, state
end

return Runtime
]==]
local module = storage:FindFirstChild("GridironQA_SoloRuntimeV2")
if not module or not module:IsA("ModuleScript") or not storage:FindFirstChild("GridironQA_MatchArenaV3")
	or not storage:FindFirstChild("GridironQA_MatchProtocolV3") then warn(prefix .. "Apply 04a, 05a and 05b first."); return end
local header = module.Source:match("^%-%- GridironQA: ([^\n]+)")
if header == "six-stage solo runtime v3.1" then return end
if header ~= "scored solo runtime v2" and header ~= "six-stage solo runtime v3" then
	warn(prefix .. "Unknown runtime."); return
end
module.Source = source
print(prefix .. "Run 05d.")
