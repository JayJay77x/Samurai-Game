local prefix = "[GridironFix][05b] "
if game.PlaceId ~= 113912396823399 or game:GetService("RunService"):IsRunning() then return end
local storage = game:GetService("ServerStorage")
local name = "GridironQA_MatchArenaV3"
local source = [==[
-- GridironQA: physical football and end-zone detection v3.1
local world = game:GetService("Workspace")
local Arena = {}
local up = Vector3.new(0, 1, 0)

local function horizontal(v)
	return Vector3.new(v.X, 0, v.Z)
end

local function part(parent, name, position, size, color)
	local obj = Instance.new("Part")
	obj.Name, obj.Size, obj.Position, obj.Color = name, size, position, color
	obj.Anchored, obj.CanCollide = true, false
	obj.Parent = parent
	return obj
end

function Arena.open(folder, root, mode)
	local zones, groups, chosen, distance = {}, {}, nil, math.huge
	for _, obj in world:GetDescendants() do
		if obj:IsA("BasePart") then
			local side = if obj.Name == "EndZone_Home" then "Home" elseif obj.Name == "EndZone_Away" then "Away" else nil
			if side then
				local group = groups[obj.Parent]
				if not group then group = {}; groups[obj.Parent] = group end
				group[side] = obj
			end
			local n = obj.Name:lower()
			if n == "footballfield" or n == "field" or n == "gridironfield" or n == "turf" or n == "pitch"
				or n:match("^pickupcourt_%d+$") then
				if math.min(obj.Size.X, obj.Size.Z) >= 16 and math.max(obj.Size.X, obj.Size.Z) >= 32 then
					local axis = if obj.Size.X >= obj.Size.Z then obj.CFrame.RightVector else obj.CFrame.LookVector
					local center = obj.Position + up * (obj.Size.Y / 2)
					local d = (root.Position - center).Magnitude
					if d < distance then
						local half = math.max(obj.Size.X, obj.Size.Z) / 2 - 2
						distance, chosen = d, { center = center, axis = axis, half = half, field = obj }
					end
				end
			end
		end
	end
	for _, group in groups do
		if group.Home and group.Away then
			local a, b = group.Home.Position, group.Away.Position
			local line = horizontal(b - a)
			local center = (a + b) / 2 + up * math.max(group.Home.Size.Y, group.Away.Size.Y) / 2
			local d = (root.Position - center).Magnitude
			if line.Magnitude >= 10 and d <= distance + 3 then
				distance = d
				chosen = { center = center, axis = line.Unit, half = line.Magnitude / 2, home = group.Home, away = group.Away }
			end
		end
	end
	if not chosen then
		local center = Vector3.new(0, 250, 0)
		local floor = part(folder, "PracticeField", center - up / 2, Vector3.new(120, 1, 54), Color3.fromRGB(40, 110, 62))
		floor.CanCollide = true
		chosen = { center = center, axis = Vector3.new(1, 0, 0), half = 53, field = floor }
	end
	local center, axis, half = chosen.center, horizontal(chosen.axis).Unit, chosen.half
	local lateral = Vector3.new(-axis.Z, 0, axis.X)
	local function at(x, y, z) return center + axis * x + up * y + lateral * z end
	if chosen.away then
		zones[chosen.home], zones[chosen.away] = "Home", "Away"
	else
		for _, side in { -1, 1 } do
			local team = if side == -1 then "Home" else "Away"
			local zone = part(folder, "EndZone_" .. team, at(side * half, 0.1, 0), Vector3.new(5, 0.2, 20),
				Color3.fromRGB(200, 170, 72))
			zone.CFrame = CFrame.fromMatrix(zone.Position, axis, up, lateral)
			zones[zone] = team
		end
	end
	local kickoffPosition = center + up * 2.5
	local spawn = at(-half * 0.28, 4, 0)
	local count = math.clamp(tonumber(mode:lower():match("^(%d+)v%d+$")) or 2, 2, 7)
	local bots = {}
	for _, side in { -1, 1 } do
		for i = 1, count - (if side == 1 then 1 else 0) do
			local home = side == 1
			local bot = part(folder, if home then "HomeBot" else "AwayBot",
				at(side * half * 0.12, 2.5, 4 * (i - 1)), Vector3.new(2.3, 4, 2.3),
				if home then Color3.fromRGB(47, 109, 232) else Color3.fromRGB(224, 74, 63))
			bot:SetAttribute("Team", if home then "Home" else "Away")
			table.insert(bots, { Part = bot, Home = home })
		end
	end
	local ball, physical, original, owned
	local function move(pos)
		if ball:IsA("Model") then
			ball:PivotTo(ball:GetPivot() + (pos - physical.Position))
		else
			physical.Position = pos
		end
	end
	local function release()
		if not physical then return end
		if owned then ball:Destroy()
		elseif ball.Parent and original then
			ball:PivotTo(original.Pivot)
			physical.Anchored, physical.CanTouch = original.Anchored, original.CanTouch
			physical.AssemblyLinearVelocity = original.Velocity
		end
	end
	local function kickoff()
		ball = world:FindFirstChild("Football")
		if ball then
			physical = if ball:IsA("BasePart") then ball elseif ball:IsA("Model")
				then ball.PrimaryPart or ball:FindFirstChildWhichIsA("BasePart", true) else nil
			assert(physical, "Existing Workspace.Football is not physical")
			original = { Pivot = ball:GetPivot(), Anchored = physical.Anchored,
				CanTouch = physical.CanTouch, Velocity = physical.AssemblyLinearVelocity }
		else
			ball = part(world, "Football", kickoffPosition, Vector3.new(1.6, 1.1, 1.1), Color3.fromRGB(117, 63, 33))
			ball.Shape, ball.CanTouch = Enum.PartType.Ball, true
			physical, owned = ball, true
		end
		physical.Anchored, physical.CanTouch = true, true
		move(kickoffPosition)
		return ball, physical
	end
	local function zoneAt(position)
		for zone, team in zones do
			if zone.Parent then
				local p, size = zone.CFrame:PointToObjectSpace(position), zone.Size / 2
				if math.abs(p.X) <= size.X + 0.5 and math.abs(p.Z) <= size.Z + 0.5
					and math.abs(p.Y) <= size.Y + 6 then return team end
			end
		end
		return nil
	end
	local speed = math.max(14, half / 9)
	local function advance(carrier, home, dt)
		local side = if home then 1 else -1
		local endZone = if home then chosen.away else chosen.home
		local goal = if endZone then endZone.Position + up * 2.5 else at(side * half, 2.5, 0)
		for _, bot in bots do
			if bot.Part.Parent ~= folder then continue end
			local aim = if bot.Part == carrier then goal else carrier.Position
			local offset = aim - bot.Part.Position
			local pace = speed * (if bot.Home then 1 else 0.65)
			if offset.Magnitude > 0.05 then
				bot.Part.Position += offset.Unit * math.min(offset.Magnitude, pace * dt)
			end
		end
		move(carrier.Position + up * 1.4)
	end
	local function flight(origin, target, receiver)
		if not receiver or receiver.Parent ~= folder then return nil end
		local destination = if typeof(target) == "Vector3" then target else receiver.Position + up
		if not ((destination - origin).Magnitude < 130) then return nil end
		local progress = 0
		return function(dt)
			while dt > 0 and progress < 1 do
				local step = math.min(dt, 0.05)
				dt -= step
				progress = math.min(1, progress + step / 1.1)
				local pos = origin:Lerp(destination, progress) + up * (32 * progress * (1 - progress))
				move(pos)
				local closest, distance = nil, 4
				for _, bot in bots do
					if bot.Part.Parent ~= folder then continue end
					local gap = (pos - (bot.Part.Position + up)).Magnitude
					if gap <= distance then closest, distance = bot, gap end
				end
				if closest then return true, closest end
			end
			return progress == 1
		end
	end
	return {
		Kickoff = kickoff, Release = release, Move = move, ZoneAt = zoneAt, Bots = bots,
		Spawn = spawn, Advance = advance, Flight = flight,
	}
end

return Arena
]==]
local module = storage:FindFirstChild(name)
if module then
	local header = module:IsA("ModuleScript") and module.Source:match("^[^\n]+")
	if header == source:match("^[^\n]+") then return end
	if header ~= "-- GridironQA: physical football and end-zone detection v3" then
		warn(prefix .. "Arena path occupied.")
		return
	end
else
	module = Instance.new("ModuleScript")
end
module.Name, module.Source, module.Parent = name, source, storage
print(prefix .. "Physical ball and end-zone detection ready.")
