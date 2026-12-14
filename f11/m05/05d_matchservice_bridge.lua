local prefix = "[GridironFix][05d] "
local marker = "-- GridironQA: six-stage mode helpers v3"
if game.PlaceId ~= 113912396823399 or game:GetService("RunService"):IsRunning() then return end
local storage = game:GetService("ServerStorage")
local replacement = storage:FindFirstChild("GridironQA_SoloRuntimeV2")
if not replacement or not replacement:IsA("ModuleScript")
	or not replacement.Source:find("-- GridironQA: six-stage solo runtime v3", 1, true) then
	warn(prefix .. "Apply 05c first.")
	return
end
local target
for _, root in { game:GetService("ServerScriptService"), game:GetService("ReplicatedStorage"), storage } do
	for _, item in root:GetDescendants() do
		if item:IsA("LuaSourceContainer") and item.Name == "MatchService" then
			if target then warn(prefix .. "Ambiguous MatchService; no changes."); return end
			target = item
		end
	end
end
if not target or not target:IsA("ModuleScript") then warn(prefix .. "MatchService ModuleScript not found."); return end
local source = target.Source
if source:find(marker, 1, true) then print(prefix .. "Already upgraded."); return end

local oldMarker = "-- GridironQA: MatchService mode helpers v2"
local opener = "local function __gridironSoloV2(service: any, native: any, soloMethod: boolean, modeMethod: boolean): any\n"
local first, last = source:find(oldMarker .. "\n" .. opener, 1, true)
local finish
if last then
	local _, stop = source:find("\n\treturn service\nend\n", last + 1, true)
	finish = stop
end
if not first or not finish then
	warn(prefix .. "Expected 04b adapter not found; send MatchService diagnostics.")
	return
end
local adapter = oldMarker .. "\n" .. marker .. "\n" .. [==[
local function __gridironSoloV2(service: any, _native: any, _soloMethod: boolean, _modeMethod: boolean): any
	if type(service) ~= "table" then return service end
	if table.isfrozen(service) then service = table.clone(service) end
	local fallbackState: any
	local getNative = service.GetMatchState
	local function publish(state: any)
		fallbackState = state
		service.CurrentMatch = state
		for _, key in { "Phase", "Stage", "MatchState", "MatchPhase", "Passed", "PassComplete", "IsCarrying",
			"BallCarrier", "Football", "Touchdown", "HomeScore", "AwayScore", "Clock", "TimeRemaining" } do
			service[key] = state[key]
		end
		if service.State == nil or type(service.State) == "string" then service.State = state.Phase end
	end
	local function runtime(): any
		local run = game:GetService("RunService")
		if not run:IsRunning() or not run:IsServer() then return nil end
		local module = game:GetService("ServerStorage"):FindFirstChild("GridironQA_SoloRuntimeV2")
		return if module and module:IsA("ModuleScript") then require(module) else nil
	end
	local function start(player: any, mode: any, options: any)
		local api = runtime()
		if not api then return false, "Play server required" end
		if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= game:GetService("Players") then
			return false, "Expected a connected Player"
		end
		mode = if type(mode) == "string" and #mode > 0 and #mode <= 40 then mode else "Solo"
		return api.start(player, mode, options, publish, script)
	end
	if service.StartModeMatch == nil then
		function service.StartModeMatch(a: any, b: any, c: any, d: any)
			if a == service then return start(b, c, d) end
			return start(a, b, c)
		end
	end
	if service.StartSoloMatch == nil then
		function service.StartSoloMatch(a: any, b: any, c: any)
			if a == service then return start(b, "Solo", c) end
			return start(a, "Solo", b)
		end
	end
	if service.QueuePlayer == nil then
		function service.QueuePlayer(a: any, b: any, c: any)
			if a == service then return start(b, c, nil) end
			return start(a, b, nil)
		end
	end
	function service.GetMatchState(...: any)
		if fallbackState then return fallbackState end
		if type(getNative) == "function" then return getNative(...) end
		return service.CurrentMatch
	end
	for key, verb in { SnapBall = "snap", PassBall = "pass", ThrowBall = "throw", CarryBall = "carry" } do
		if service[key] == nil then
			service[key] = function(a: any, b: any, c: any)
				local api = runtime()
				if not api then return false, "Play server required" end
				if a == service then return api.action(b, verb, c) end
				return api.action(a, verb, b)
			end
		end
	end
	return service
end
]==]
target.Source = source:sub(1, first - 1) .. adapter .. source:sub(finish + 1)
print(prefix .. "Upgraded " .. target:GetFullName() .. " in place: Countdown -> Kickoff -> Snap -> Live -> Touchdown -> Ended.")
