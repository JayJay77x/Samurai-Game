-- Gridiron rig + animations install chunk 10/15: MatchActionAnimator part 3/5. Run chunks in order (edit mode).
local function at(path)
	local inst = game
	for name in string.gmatch(path, "[^%.]+") do
		inst = if inst == game then game:GetService(name) else inst:WaitForChild(name)
	end
	return inst
end
local parent = at("ReplicatedStorage")
local s = parent:FindFirstChild("MatchActionAnimator")
assert(s, "run the earlier chunks for MatchActionAnimator first")
assert(s:GetAttribute("InstallPart") == 2, "MatchActionAnimator: run part 2 before part 3")
s.Source = s.Source .. [==[
local TARGET_KEYS = { "Player", "player", "Target", "target", "Carrier", "carrier", "BallCarrier", "ballCarrier", "Character",
	"character", "Actor", "actor", "Humanoid", "humanoid", "UserId", "userId", "PlayerName", "playerName" }
local DIR_KEYS = { "Direction", "direction", "Dir", "dir", "Side", "side" }

local function dirFrom(v: any): string?
	if type(v) == "number" then
		return if v < 0 then "Left" elseif v > 0 then "Right" else nil
	elseif type(v) == "string" then
		local s = string.lower(v)
		return if string.find(s, "left") then "Left" elseif string.find(s, "right") then "Right" else nil
	elseif typeof(v) == "Vector3" or typeof(v) == "Vector2" then
		return dirFrom(v.X)
	end
	return nil
end

function A.Parse(args: { any }): { move: string?, raw: string?, character: Model?, direction: string? }
	local info = {} :: any
	local function actionable(x: any): boolean
		if type(x) ~= "string" then
			return false
		end
		local name = A.Resolve(x)
		return name ~= nil and not LOCOMOTION[norm(name)]
	end
	local function scan(v: any, depth: number)
		local tv = typeof(v)
		if tv == "Instance" then
			info.character = info.character or toCharacter(v)
		elseif tv == "string" then
			if not info.raw and actionable(v) then
				info.raw = v
			elseif not info.direction and dirFrom(v) and #v <= 5 then
				info.direction = dirFrom(v)
			elseif not info.character then
				info.character = toCharacter(v)
			end
		elseif tv == "table" and depth < 3 then
			for _, k in ACTION_KEYS do
				local x = v[k]
				if not info.raw and actionable(x) then
					info.raw = x
				end
			end
			for _, k in TARGET_KEYS do
				if not info.character and v[k] ~= nil then
					info.character = toCharacter(v[k])
				end
			end
			for _, k in DIR_KEYS do
				if not info.direction and v[k] ~= nil then
					info.direction = dirFrom(v[k])
				end
			end
			for _, x in v do
				if type(x) == "table" then
					scan(x, depth + 1)
				end
			end
		end
	end
	for i = 1, #args do
		scan(args[i], 0)
	end
	if info.raw and not info.direction then
		info.direction = dirFrom(info.raw)
	end
	info.move = info.raw
	return info
end

local relay: RemoteEvent? = nil

local function dispatch(args: { any }, fromPlayer: Player?, source: string)
	local ok, err = pcall(function()
		local info = A.Parse(args)
		if not info.move then
			return
		end
		local character = info.character
		if IS_SERVER then
			if not character and fromPlayer then
				character = fromPlayer.Character
			end
			if not character then
				return
			end
			local player = Players:GetPlayerFromCharacter(character)
			if player then
				if relay then
					relay:FireClient(player, info.move, info.direction)
				end
			else
				A.Play(character, info.move :: string, { direction = info.direction })
			end
		else
			local me = Players.LocalPlayer
			if not character and A.Config.AssumeLocalTargetWhenUnspecified then
				character = me.Character
			end
			if character and character == me.Character then
				A.Play(character, info.move :: string, { direction = info.direction })
			end
		end
		log(source, info.move, character and character.Name)
	end)
	if not ok then
		warn("[MatchActionAnimator] ignored MatchAction payload:", err)
	end
end

-- Public entry for game code that wants the same parsing: A.Trigger(player, "Hurdle")
function A.Trigger(...: any)
	dispatch(table.pack(...), nil, "Trigger")
end

-- ===================================================================== discovery
local hooked: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local hook: (Instance) -> ()

local function connectSignal(s: any, label: string): boolean
	local ts = typeof(s)
	if ts == "Instance" and (s:IsA("BindableEvent") or s:IsA("RemoteEvent")) then
		hook(s)
		return true
	elseif ts == "RBXScriptSignal" then
		s:Connect(function(...)
			dispatch(table.pack(...), nil, label)
		end)
		return true
	elseif ts == "table" then
		local connect = rawget(s, "Connect") or rawget(s, "connect")
		if connect == nil then
			local ok, c = pcall(function()
				return s.Connect
			end)
			connect = if ok then c else nil
		end
		if type(connect) == "function" then
			return (pcall(connect, s, function(...)
				dispatch(table.pack(...), nil, label)
			end))
		end
	end
	return false
end

local function hookModule(module: ModuleScript)
	local ok, mod = pcall(require, module)
	if not ok then
		warn("[MatchActionAnimator] could not require", module:GetFullName(), mod)
		return
	end
	if connectSignal(mod, "module") or type(mod) ~= "table" then
		return
	end
	local found = false
	for _, k in { "Event", "Signal", "OnAction", "ActionFired", "Fired", "OnFire", "Triggered", "OnMatchAction", "Changed", "Action" } do
		local okGet, s = pcall(function()
			return mod[k]
		end)
		if okGet and s ~= nil and connectSignal(s, "module." .. k) then
			found = true
		end
	end
	if found or not A.Config.WrapModuleFunctions or table.isfrozen(mod) then
		return
	end
	for _, k in { "Fire", "fire", "Trigger", "trigger", "Emit", "emit", "Dispatch", "dispatch" } do
		local original = rawget(mod, k)
		if type(original) == "function" then
			mod[k] = function(...)
				local results = table.pack(original(...))
				local args = table.pack(...)
				if args[1] == mod then
					table.remove(args, 1)
				end
				task.spawn(dispatch, args, nil, "module." .. k)
				return table.unpack(results, 1, results.n)
			end
			found = true
		end
	end
	if not found then
		warn("[MatchActionAnimator] MatchAction module exposes no signal; call MatchActionAnimator.Trigger from it")
	end
end

hook = function(inst: Instance)
	if hooked[inst] then
		return
	end
	hooked[inst] = true
	if inst:IsA("RemoteEvent") or inst:IsA("UnreliableRemoteEvent") then
		local remote = inst :: any
		if IS_SERVER then
			remote.OnServerEvent:Connect(function(player, ...)
				dispatch(table.pack(...), player, "remote")
			end)
		else
			remote.OnClientEvent:Connect(function(...)
				dispatch(table.pack(...), nil, "remote")
			end)
		end
	elseif inst:IsA("BindableEvent") then
		inst.Event:Connect(function(...)
			dispatch(table.pack(...), nil, "bindable")
		end)
	elseif inst:IsA("StringValue") then
		inst.Changed:Connect(function(v)
			dispatch({ v }, nil, "value")
		end)
]==]
s:SetAttribute("InstallPart", 3)
