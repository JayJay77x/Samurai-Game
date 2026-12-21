-- Gridiron animations install chunk 7/12: MatchActionAnimator part 2/4. Run chunks in order (edit mode).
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
assert(s:GetAttribute("InstallPart") == 1, "MatchActionAnimator: run part 1 before part 2")
s.Source = s.Source .. [==[
	local id: string? = nil
	if override ~= nil and override ~= "" and override ~= 0 then
		local n = tonumber(override)
		id = if n then "rbxassetid://" .. tostring(n) else tostring(override)
	elseif ks then
		local ok, res = pcall(function()
			return KeyframeSequenceProvider:RegisterKeyframeSequence(ks)
		end)
		id = if ok then res else nil
		if not ok then
			warn("[MatchActionAnimator] RegisterKeyframeSequence failed (publish and set AssetId for live games):", name, res)
		end
	end
	if not id then
		return nil, ks
	end
	local anim = Instance.new("Animation")
	anim.Name = name
	anim.AnimationId = id
	animations[name] = anim
	return anim, ks
end

-- ===================================================================== playback
local function toCharacter(v: any): Model?
	local t = typeof(v)
	if t == "Instance" then
		if v:IsA("Player") then
			return v.Character
		elseif v:IsA("Humanoid") then
			return v.Parent :: Model?
		elseif v:IsA("Model") and v:FindFirstChildOfClass("Humanoid") then
			return v
		elseif v:IsA("BasePart") and v.Parent and v.Parent:FindFirstChildOfClass("Humanoid") then
			return v.Parent :: Model?
		end
	elseif t == "number" then
		local p = Players:GetPlayerByUserId(v)
		return p and p.Character
	elseif t == "string" then
		local p = Players:FindFirstChild(v)
		return if p and p:IsA("Player") then p.Character else nil
	end
	return nil
end
A.ToCharacter = toCharacter

type State = { tracks: { [string]: AnimationTrack }, cooldown: { [string]: number }, busyUntil: number, current: AnimationTrack?, token: number }
local states: { [Humanoid]: State } = setmetatable({}, { __mode = "k" }) :: any

local function getAnimator(humanoid: Humanoid): Animator?
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		if IS_SERVER then
			animator = Instance.new("Animator")
			animator.Parent = humanoid
		else
			animator = humanoid:WaitForChild("Animator", 2) :: Animator?
		end
	end
	return animator
end

function A.Play(target: any, move: string, opts: { [string]: any }?): (boolean, string?)
	local o = opts or {}
	local character = toCharacter(target)
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return false, "no living humanoid"
	end
	if humanoid.RigType ~= Enum.HumanoidRigType.R15 then
		return false, "rig is not R15"
	end
	local name = A.Resolve(move, o.direction)
	if not name then
		return false, "unknown move " .. tostring(move)
	end
	local anim, ks = animationFor(name)
	if not anim or not ks then
		return false, "no animation for " .. name
	end
	local state = states[humanoid]
	if not state then
		state = { tracks = {}, cooldown = {}, busyUntil = 0, current = nil, token = 0 }
		states[humanoid] = state
	end
	local group = tostring(ks:GetAttribute("Group") or name)
	local overlay = ks:GetAttribute("Overlay") == true
	local now = os.clock()
	if not o.force then
		if (state.cooldown[name] or 0) > now or (state.cooldown[group] or 0) > now then
			return false, "cooldown"
		end
		if not overlay and now < state.busyUntil then
			return false, "busy"
		end
	end
	local track = state.tracks[name]
	if not track then
		local animator = getAnimator(humanoid)
		if not animator then
			return false, "no Animator"
		end
		local ok, res = pcall(function()
			return (animator :: Animator):LoadAnimation(anim)
		end)
		if not ok then
			return false, "LoadAnimation failed: " .. tostring(res)
		end
		track = res
		state.tracks[name] = track
	end
	local t = track :: AnimationTrack
	local speed = o.speed or 1
	local fadeIn = tonumber(ks:GetAttribute("FadeIn")) or 0.1
	local fadeOut = tonumber(ks:GetAttribute("FadeOut")) or 0.2
	local loops = tonumber(ks:GetAttribute("Loops")) or 1
	local length = tonumber(ks:GetAttribute("Length")) or (if t.Length > 0 then t.Length else 1)
	local ok, priority = pcall(function()
		return (Enum.AnimationPriority :: any)[ks:GetAttribute("PriorityName") or "Action"]
	end)
	t.Priority = if ok and priority then priority else ks.Priority
	t.Looped = loops > 1 or ks.Loop
	if not overlay and state.current and state.current ~= t and state.current.IsPlaying then
		state.current:Stop(fadeIn)
	end
	t:Play(fadeIn, o.weight or 1, speed)
	local duration = length * loops / speed
	state.cooldown[name] = now + (tonumber(ks:GetAttribute("Cooldown")) or 1)
	state.cooldown[group] = state.cooldown[name]
	if not overlay then
		state.current = t
		state.token += 1
		state.busyUntil = now + duration * (tonumber(ks:GetAttribute("Lock")) or 0.75)
	end
	local token = state.token
	-- Fade out before the last frame so the run/idle cycle blends back in smoothly.
	task.delay(math.max(duration - fadeOut, 0), function()
		if t.IsPlaying and (overlay or state.token == token) then
			t:Stop(fadeOut)
		end
	end)
	log("play", name, "on", character and character.Name)
	return true, name
end

-- ===================================================================== MatchAction parsing
local ACTION_KEYS = { "Action", "action", "ActionType", "actionType", "Type", "type", "Move", "move", "Name", "name",
	"Event", "event", "Kind", "kind", "Animation", "animation", "Play", "play" }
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
	local function scan(v: any, depth: number)
		local tv = typeof(v)
		if tv == "Instance" then
			info.character = info.character or toCharacter(v)
		elseif tv == "string" then
]==]
s:SetAttribute("InstallPart", 2)
