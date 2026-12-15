local prefix = "[GridironFix][05c] "
if game.PlaceId ~= 113912396823399 or game:GetService("RunService"):IsRunning() then return end
local storage = game:GetService("ServerStorage")
local name = "GridironQA_SoloRuntimeV2"
local source = [==[
-- GridironQA: six-stage solo runtime v3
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
	local arena, moved, physical, touchSide
	local connections = {}
	local pivot = character:GetPivot()
	local phaseTime, liveTime = 0, 0
	local carrier, receiver, flight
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
	local function carry(part, name)
		carrier, flight = part, nil
		physical.Anchored = true
		state.IsCarrying, state.BallCarrier = true, name
		arena.Move(part.Position + up * 1.4)
	end
	local function pass(target)
		local origin = physical.Position
		local aimed = typeof(target) == "Vector3" and (target - origin).Magnitude < 130
		local destination = if aimed then target else receiver.Position + up
		flight = { Origin = origin, Target = destination, Time = 0 }
		carrier = nil
		state.Passed, state.IsCarrying, state.BallCarrier = true, false, nil
		arena.Launch(destination)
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
				table.insert(connections, physical.Touched:Connect(function(hit)
					if state.Phase == "Live" and arena.Zones[hit] then touchSide = arena.Zones[hit] end
				end))
				send("Kickoff")
			else send() end
		elseif phase == "Kickoff" then
			if phaseTime >= kickoff then send("Snap") end
		elseif phase == "Snap" then
			if phaseTime >= snap or (state.Snapped and phaseTime >= math.min(snap, 0.35)) then
				state.Snapped = true
				carry(root, player.Name)
				send("Live")
			end
		elseif phase == "Live" then
			liveTime += dt
			state.Clock = math.max(0, duration - liveTime)
			state.TimeRemaining = state.Clock
			local zone = touchSide or arena.ZoneAt(physical.Position) or (carrier and arena.ZoneAt(carrier.Position))
			if zone then return touchdown(zone) end
			if state.Clock == 0 then return done("TimeExpired", true) end
			if flight then
				flight.Time += dt
				local t = math.min(1, flight.Time / 1.1)
				local pos = flight.Origin:Lerp(flight.Target, t) + up * (8 * 4 * t * (1 - t))
				arena.Move(pos)
				if t == 1 then
					state.PassComplete = true
					receiver.Position = pos
					carry(receiver, receiver.Name)
				end
			elseif carrier then
				arena.Advance(carrier, dt)
				if not state.Passed and liveTime >= 2.5 then return pass() end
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
			elseif state.Phase == "Live" then
				if (action == "pass" or action == "throw" or action == "passball" or action == "throwball")
					and carrier == root then return pass(target) end
				if (action == "carry" or action == "carryball") and not flight
					and (physical.Position - root.Position).Magnitude < 10 then
					carry(root, player.Name)
					send()
					return true
				end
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
local module = storage:FindFirstChild(name)
if not module or not module:IsA("ModuleScript") or not storage:FindFirstChild("GridironQA_MatchArenaV3")
	or not storage:FindFirstChild("GridironQA_MatchProtocolV3") then warn(prefix .. "Apply 04a, 05a and 05b first."); return end
if module.Source == source then print(prefix .. "Already upgraded."); return end
if not module.Source:find("-- GridironQA: scored solo runtime v2", 1, true) then
	warn(prefix .. "Runtime source differs.")
	return
end
module.Source = source
print(prefix .. "Run 05d.")
