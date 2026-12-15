local prefix = "[GridironFix][04b] "
local marker = "-- GridironQA: MatchService mode helpers v2"
if game.PlaceId ~= 113912396823399 or game:GetService("RunService"):IsRunning() then
	warn(prefix .. "Open Gridiron in Edit mode; no changes.")
	return
end

local storage = game:GetService("ServerStorage")
local runtime = storage:FindFirstChild("GridironQA_SoloRuntimeV2")
if not runtime or not runtime:IsA("ModuleScript") or not runtime.Source:find("-- GridironQA: scored solo runtime v2", 1, true) then
	warn(prefix .. "Run 04a first.")
	return
end

local target
for _, root in { "ServerScriptService", "ReplicatedStorage", "ServerStorage", "StarterPlayer" } do
	for _, item in game:GetService(root):GetDescendants() do
		if item:IsA("LuaSourceContainer") then
			if item.Name == "MatchService" and root ~= "StarterPlayer" then
				if target then
					warn(prefix .. "Ambiguous MatchService: " .. target:GetFullName() .. ", " .. item:GetFullName())
					return
				end
				target = item
			elseif item.Name == "MatchModeRouter" then
				local s = item.Source
				local uses = {}
				for _, key in { "StartSoloMatch", "StartModeMatch", "QueuePlayer", "GetMatchState", "CurrentMatch", "Stage", "Countdown", "Live" } do
					if s:find("%f[%w_]"..key.."%f[^%w_]") then table.insert(uses, key) end
				end
				print(prefix .. item:GetFullName() .. " references: " .. table.concat(uses, ", "))
			end
		end
	end
end
if not target or not target:IsA("ModuleScript") then
	warn(prefix .. "No unique server MatchService ModuleScript.")
	return
end
local source = target.Source
if source:find(marker, 1, true) then
	print(prefix .. "Already patched; no changes.")
	return
end

local function mask(input: string)
	local function skip(i: number): number?
		local c = input:sub(i, i)
		local comment = input:sub(i, i + 1) == "--"
		local eq = (comment or c == "[") and input:match("^%[(=*)%[", i + (if comment then 2 else 0))
		if eq then
			local _, last = input:find("]" .. eq .. "]", i + #eq + (if comment then 4 else 2), true)
			return if last then last + 1 else #input + 1
		elseif comment then
			return input:find("\n", i + 2, true) or #input + 1
		elseif c == "'" or c == '"' or c == "`" then
			local depth = 0
			i += 1
			while i <= #input do
				local ch = input:sub(i, i)
				if depth == 0 then
					if ch == c then return i + 1 end
					if c == "`" and ch == "{" then depth += 1 end
					i += if ch == "\\" then 2 else 1
				else
					local nextAt = skip(i)
					if nextAt then
						i = nextAt
					else
						if ch == "{" then depth += 1 elseif ch == "}" then depth -= 1 end
						i += 1
					end
				end
			end
			return i
		end
		return nil
	end
	local pieces, i, first = {}, 1, 1
	while i <= #input do
		local last = skip(i)
		if last then
			table.insert(pieces, input:sub(first, i - 1))
			table.insert(pieces, (input:sub(i, last - 1):gsub("[^\r\n]", " ")))
			first, i = last, last
		else
			i += 1
		end
	end
	table.insert(pieces, input:sub(first))
	return table.concat(pieces)
end

local code = mask(source)
local id = "([%a_][%w_]*)"
local first, receiver, last = code:match("\n[ \t]*()return[ \t]+" .. id .. "()[ \t]*;?%s*$")
if not first then
	first, receiver, last = code:match("\n[ \t]*()return[ \t]+table%.freeze%(%s*" .. id .. "%s*%)()[ \t]*;?%s*$")
end

local native, label = "nil", "practice runtime"
local function selectNative(name, syntax, params)
	local args = {}
	for arg in params:gmatch("[^,]+") do table.insert(args, (arg:gsub("%s+", ""))) end
	local lead = args[1]
	if not lead or #args > 3 then return end
	local initial = if lead:match(":{Player}$") or lead == "players" then "{ player }"
		elseif lead:match(":Player$") or lead == "player" then "player" else nil
	if not initial then return end
	local signature = initial
	for i = 2, #args do
		local param = args[i]:match("^([%w_]+)")
		if param ~= "mode" and param ~= "options" then return end
		signature ..= ", " .. param
	end
	label = name
	local call = if syntax == "local" then name else "service" .. syntax .. name
	native = "function(service: any, player: any, mode: any, options: any) return " .. call .. "(" .. signature .. ") end"
end
if receiver then
	for _, name in { "StartMatch", "BeginMatch", "startMatch", "beginMatch" } do
		for _, syntax in { ".", ":", "local" } do
			local pattern = if syntax == "local" then "\nlocal%s+function%s+" .. name
				else "%f[%w_]function%s+" .. receiver .. "%" .. syntax .. name
			local params = ("\n" .. code):match(pattern .. "%s*%(([^()]*)%)")
			if not params and syntax == "." then
				params = code:match("%f[%w_]" .. receiver .. "%." .. name .. "%s*=%s*function%s*%(([^()]*)%)")
			end
			if params then selectNative(name, syntax, params) end
			if native ~= "nil" then break end
		end
		if native ~= "nil" then break end
	end
end
local function isMethod(name)
	return receiver ~= nil and code:find("%f[%w_]function%s+" .. receiver .. "%s*:%s*" .. name .. "%s*%(") ~= nil
end

local adapter = marker .. "\n" .. [==[
local function __gridironSoloV2(service: any, native: any, soloMethod: boolean, modeMethod: boolean): any
	if type(service) ~= "table" then return service end
	if table.isfrozen(service) then service = table.clone(service) end
	local solo, modeMatch = service.StartSoloMatch, service.StartModeMatch
	local function publish(state)
		service.CurrentMatch, service.Stage, service.MatchState = state, state.Stage, state.MatchState
		for _, key in { "Stage", "MatchState", "Mode", "Countdown", "Clock", "TimeRemaining", "HomeScore", "AwayScore" } do
			script:SetAttribute(key, state[key])
		end
	end
	local function start(player, mode, options)
		local run = game:GetService("RunService")
		if not run:IsRunning() or not run:IsServer() then return false, "Play server required" end
		if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= game:GetService("Players") then
			return false, "Expected a connected Player"
		end
		mode = if type(mode) == "string" and #mode <= 40 and #mode > 0 then mode else "Solo"
		if type(modeMatch) == "function" then
			if modeMethod then return modeMatch(service, player, mode, options) end
			return modeMatch(player, mode, options)
		end
		if native then return native(service, player, mode, options) end
		if type(solo) == "function" and mode == "Solo" then
			if soloMethod then return solo(service, player, options) end
			return solo(player, options)
		end
		local runtime = game:GetService("ServerStorage"):FindFirstChild("GridironQA_SoloRuntimeV2")
		if not runtime then return false, "Practice runtime missing" end
		return require(runtime).start(player, mode, options, publish)
	end
	if service.StartModeMatch == nil then
		function service.StartModeMatch(a, b, c, d)
			if a == service then return start(b, c, d) end
			return start(a, b, c)
		end
	end
	if service.StartSoloMatch == nil then
		function service.StartSoloMatch(a, b, c)
			if a == service then return start(b, "Solo", c) end
			return start(a, "Solo", b)
		end
	end
	if service.QueuePlayer == nil then
		function service.QueuePlayer(a, b, c)
			if a == service then return start(b, c, nil) end
			return start(a, b, nil)
		end
	end
	if service.GetMatchState == nil then
		function service.GetMatchState() return service.CurrentMatch end
	end
	return service
end
]==]

if first and receiver and last then
	target.Source = source:sub(1, first - 1) .. adapter .. "return __gridironSoloV2(" .. receiver .. ", "
		.. native .. ", " .. tostring(isMethod("StartSoloMatch")) .. ", " .. tostring(isMethod("StartModeMatch")) .. ")" .. source:sub(last)
elseif not code:find("%f[%w_]export%s+type%s") then
	local at = code:match("^%s*()") or 1
	target.Source = source:sub(1, at - 1) .. adapter .. "local __gridironOriginalV2 = (function(...)\n"
		.. source:sub(at) .. "\nend)(...)\nreturn __gridironSoloV2(__gridironOriginalV2, nil, false, false)\n"
else
	warn(prefix .. "Send typed module return/export declarations.")
	return
end
print(prefix .. "Patched " .. target:GetFullName() .. "; start path: " .. label .. ".")
