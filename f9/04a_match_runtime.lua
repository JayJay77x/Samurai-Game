local prefix = "[GridironFix][04a] "
if game.PlaceId ~= 113912396823399 or game:GetService("RunService"):IsRunning() then
	warn(prefix .. "Open Gridiron in Edit mode; no changes.")
	return
end
local storage = game:GetService("ServerStorage")
local name = "GridironQA_SoloRuntimeV2"
local source = [==[
-- GridironQA: scored solo runtime v2
local world = game:GetService("Workspace")
local run = game:GetService("RunService")
local players = game:GetService("Players")
local active
local Runtime = {}

local function limit(value, default, lo, hi)
	return if type(value) == "number" and value == value then math.clamp(value, lo, hi) else default
end

local function part(parent, name, size, position, color, solid)
	local obj = Instance.new("Part")
	obj.Name, obj.Size, obj.Position, obj.Color = name, size, position, color
	obj.Anchored, obj.CanCollide, obj.CanTouch = true, solid, false
	obj.Parent = parent
	return obj
end

local function field(folder)
	local best
	for _, obj in world:GetDescendants() do
		local name = obj.Name:lower()
		if obj:IsA("BasePart") and (name == "field" or name == "footballfield" or name == "gridironfield"
			or name == "turf" or name == "pitch") and math.min(obj.Size.X, obj.Size.Z) >= 24
			and math.max(obj.Size.X, obj.Size.Z) >= 60 then
			if not best or obj.Size.X * obj.Size.Z > best.Size.X * best.Size.Z then best = obj end
		end
	end
	if not best then
		best = part(folder, "PracticeField", Vector3.new(140, 1, 72), Vector3.new(0, 250, 0),
			Color3.fromRGB(40, 113, 58), true)
	end
	local frame = best.CFrame * CFrame.new(0, best.Size.Y / 2, 0)
	if best.Size.Z > best.Size.X then frame *= CFrame.Angles(0, math.pi / 2, 0) end
	return frame, math.max(best.Size.X, best.Size.Z) / 2 - 4, math.min(best.Size.X, best.Size.Z) / 2 - 4
end

function Runtime.start(player, mode, options, publish)
	if active then
		if active.Player == player then return true, active end
		return false, "Practice match active"
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not root:IsA("BasePart") or not humanoid or humanoid.Health <= 0 then
		return false, "Character not ready"
	end
	local config = if type(options) == "table" then options else {}
	local countdown = limit(config.CountdownSeconds or config.Countdown, 3, 0.1, 15)
	local duration = limit(config.MatchSeconds or config.Duration, 90, 1, 600)
	local scoreLimit = limit(config.ScoreLimit, 21, 7, 100)
	local size = tonumber(mode:lower():match("^(%d+)%s*v%s*%d+$")) or 2
	size = math.clamp(size, 1, 7)
	local state = {
		Player = player, Mode = mode, Stage = "Countdown", MatchState = "Countdown",
		Countdown = countdown, Clock = duration, TimeRemaining = duration, HomeScore = 0, AwayScore = 0,
	}
	local folder = Instance.new("Folder")
	folder.Name = "GridironQA_Practice"
	local oldPivot = character:GetPivot()
	local connection, moved
	active = state
	local function finish(reason)
		if connection then connection:Disconnect() end
		active = nil
		folder:Destroy()
		if moved and player.Parent == players and player.Character == character and humanoid.Health > 0 then
			character:PivotTo(oldPivot)
		end
		state.Stage, state.MatchState, state.Reason = "Ended", "Ended", reason
		publish(state)
	end
	local success, err = pcall(function()
		local frame, goal, width = field(folder)
		local function at(x, z, y) return frame:PointToWorldSpace(Vector3.new(x, y, z)) end
		local spawn = at(-goal * 0.42, 0, 4)
		for _, obj in world:GetDescendants() do
			local n = obj.Name:lower()
			if obj:IsA("BasePart") and (n == "matchspawn" or n == "fieldspawn" or n == "homespawn") then
				local localPos = frame:PointToObjectSpace(obj.Position)
				if math.abs(localPos.X) < goal and math.abs(localPos.Z) < width and math.abs(localPos.Y) < 12 then
					spawn = obj.Position + Vector3.new(0, 4, 0)
					break
				end
			end
		end
		local home, away = Color3.fromRGB(45, 109, 232), Color3.fromRGB(214, 70, 58)
		local actors = { { root = root, side = 1 } }
		for _, side in { 1, -1 } do
			for i = 1, size - (if side == 1 then 1 else 0) do
				local start = at(-side * goal * 0.38, (i / (size + 1) - 0.5) * width, 2.5)
				local bot = part(folder, if side == 1 then "HomeBot" else "AwayBot",
					Vector3.new(2.5, 4.5, 2.5), start, if side == 1 then home else away, false)
				bot:SetAttribute("Team", if side == 1 then "Home" else "Away")
				table.insert(actors, { root = bot, side = side, start = start })
			end
		end
		local center = at(0, 0, 1.5)
		local ball = part(folder, "PracticeFootball", Vector3.new(1.6, 1.1, 1.1), center, Color3.fromRGB(119, 68, 38), false)
		ball.Shape = Enum.PartType.Ball
		local carry, cooldown, elapsed = nil, 0, 0
		local function tick(dt)
			if player.Parent ~= players or player.Character ~= character or humanoid.Health <= 0 or not root.Parent then
				return finish("PlayerUnavailable")
			end
			if state.Stage == "Countdown" then
				state.Countdown = math.max(0, state.Countdown - dt)
				if state.Countdown == 0 then state.Stage, state.MatchState = "Live", "Live" end
				return publish(state)
			end
			state.Clock = math.max(0, state.Clock - dt)
			state.TimeRemaining = state.Clock
			if state.Clock == 0 then return finish("TimeExpired") end
			cooldown = math.max(0, cooldown - dt)
			local contact, nearest, dist = carry and carry.root.Position or ball.Position, nil, 5
			for i, actor in actors do
				if i > 1 then
					local goalPos = at(actor.side * (goal + 1), 0, 2.5)
					local aim = if carry == actor then goalPos elseif not carry or carry.side ~= actor.side then contact
						else (contact + goalPos) / 2
					local delta = Vector3.new(aim.X, actor.root.Position.Y, aim.Z) - actor.root.Position
					if delta.Magnitude > 0.01 then
						actor.root.Position += delta.Unit * math.min(delta.Magnitude, 13 * dt)
					end
				end
				if not carry or actor.side ~= carry.side then
					local distance = (actor.root.Position - contact).Magnitude
					if distance < dist then nearest, dist = actor, distance end
				end
			end
			if cooldown == 0 and nearest then carry, cooldown = nearest, 1.6 end
			if carry then
				ball.Position = carry.root.Position + Vector3.new(0, 1.4, 0)
				local point = frame:PointToObjectSpace(carry.root.Position)
				if point.X * carry.side >= goal and math.abs(point.Z) <= width then
					if carry.side == 1 then state.HomeScore += 7 else state.AwayScore += 7 end
					if math.max(state.HomeScore, state.AwayScore) >= scoreLimit then return finish("ScoreLimit") end
					carry, cooldown, ball.Position = nil, 1, center
					for _, actor in actors do if actor.start then actor.root.Position = actor.start end end
					character:PivotTo(CFrame.new(spawn))
				elseif math.abs(point.Z) > width + 4 or math.abs(point.X) > goal + 6 or math.abs(point.Y) > 20 then
					carry, cooldown, ball.Position = nil, 1, center
					character:PivotTo(CFrame.new(spawn))
				end
			end
			publish(state)
		end
		folder.Parent = world
		moved = true
		character:PivotTo(CFrame.new(spawn))
		publish(state)
		connection = run.Heartbeat:Connect(function(dt)
			elapsed += dt
			if elapsed < 0.1 then return end
			local step = elapsed
			elapsed = 0
			local ok, failure = pcall(tick, step)
			if not ok then
				warn("[GridironFix] " .. tostring(failure))
				if active == state then finish("RuntimeError") end
			end
		end)
	end)
	if not success then
		finish("SetupFailed")
		warn("[GridironFix] " .. tostring(err))
		return false, "Practice setup failed"
	end
	return true, state
end

return Runtime
]==]

local existing = storage:FindFirstChild(name)
if existing then
	if not existing:IsA("ModuleScript") or existing.Source ~= source then
		warn(prefix .. "Name occupied.")
	else
		print(prefix .. "Already installed.")
	end
	return
end
local module = Instance.new("ModuleScript")
module.Name, module.Source, module.Parent = name, source, storage
print(prefix .. module:GetFullName())
