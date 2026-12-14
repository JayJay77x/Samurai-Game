-- Gridiron animations install chunk 6/12: MatchActionAnimator part 1/4. Run chunks in order (edit mode).
local function at(path)
	local inst = game
	for name in string.gmatch(path, "[^%.]+") do
		inst = if inst == game then game:GetService(name) else inst:WaitForChild(name)
	end
	return inst
end
local parent = at("ReplicatedStorage")
local s = parent:FindFirstChild("MatchActionAnimator")
if s and not s:IsA("ModuleScript") then s:Destroy() s = nil end
if not s then s = Instance.new("ModuleScript") s.Name = "MatchActionAnimator" s.Parent = parent end
s.Source = ""
s:SetAttribute("InstallPart", 0)
assert(s:GetAttribute("InstallPart") == 0, "MatchActionAnimator: run part 0 before part 1")
s.Source = s.Source .. [==[
--[[
	MatchActionAnimator  (ModuleScript -> ReplicatedStorage.MatchActionAnimator)

	Plays Gridiron's R15 football animations when the game's MatchAction fires.
	Start it from both sides (bootstraps: MatchActionAnimatorServer / MatchActionAnimatorClient):
	  * Finds every instance named in Config.MatchActionNames (RemoteEvent, UnreliableRemoteEvent,
	    BindableEvent, StringValue, ModuleScript or a Folder of those), now and when added later.
	    It only adds listeners (or, opt-in, pass-through wrappers on module emit functions), so
	    existing game scripts keep working unchanged.
	  * The client animates its own character (Animator replication shows it to everyone); the
	    server animates NPC rigs and relays player-targeted actions it hears to that player.
	  * Payload is parsed loosely: ("Hurdle"), (player, "SpinMove"), ({Action="Juke", Player=p,
	    Direction="Left"}), ({Type="Touchdown", Data={UserId=1}}) ...

	API: Start(), Play(target, move, opts?), Trigger(...), PreviewAll(target?), Validate(rig), Resolve(name)
	Studio harness: hold Left Alt + 1..9, 0, -, = to play each move; Left Alt + P previews all.
	The server spawns an anchored R15 preview dummy that loops every move (Studio only).
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")

local IS_SERVER = RunService:IsServer()
local IS_STUDIO = RunService:IsStudio()

local A = {}
A.Config = {
	FolderName = "GridironAnimations",
	BuilderName = "GridironAnimationBuilder",
	MatchActionNames = { "MatchAction", "MatchActions", "MatchActionEvent", "MatchActionRemote" },
	RelayEventName = "GridironAnimationRelay",
	-- Client: a MatchAction payload that names nobody animates the local player.
	AssumeLocalTargetWhenUnspecified = true,
	RequireMatchActionModule = true,
	WrapModuleFunctions = true,
	StudioHarness = true,
	HarnessModifier = Enum.KeyCode.LeftAlt,
	SpawnPreviewDummy = true,
	-- Published animation ids (win over the Studio-registered KeyframeSequence), e.g. Griddy = "rbxassetid://123".
	Overrides = {} :: { [string]: string | number },
	Debug = false,
}

A.Order = { "ReverseHurdle", "PowerHurdle", "OneHandCatch", "HighPointSnag", "SpinMove", "StiffArm", "BeastQuake",
	"JukeLeft", "JukeRight", "Griddy", "Backflip", "PeaceSign" }

-- normalized alias -> move name or group name (groups pick a random variant)
A.Aliases = {
	hurdle = "Hurdle", leap = "Hurdle", jumpover = "Hurdle", hurdlejump = "Hurdle",
	reversehurdle = "ReverseHurdle", nolookhurdle = "ReverseHurdle", backhurdle = "ReverseHurdle", saquon = "ReverseHurdle",
	powerhurdle = "PowerHurdle", forwardhurdle = "PowerHurdle",
	catch = "Catch", onehand = "OneHandCatch", onehanded = "OneHandCatch", onehandedcatch = "OneHandCatch", obj = "OneHandCatch",
	spectacularcatch = "Catch", highpoint = "HighPointSnag", contestedcatch = "HighPointSnag", jumpball = "HighPointSnag", snag = "HighPointSnag",
	spin = "SpinMove", houdini = "SpinMove",
	stiff = "StiffArm", truck = "StiffArm", stiffarms = "StiffArm", beastmode = "BeastQuake",
	juke = "Juke", cut = "Juke", jukeleft = "JukeLeft", cutleft = "JukeLeft", leftjuke = "JukeLeft",
	jukeright = "JukeRight", cutright = "JukeRight", rightjuke = "JukeRight",
	flip = "Backflip", peace = "PeaceSign", taunt = "PeaceSign", breakaway = "PeaceSign",
	touchdown = "Celebration", td = "Celebration", celebrate = "Celebration", celebration = "Celebration",
	score = "Celebration", scored = "Celebration",
}

local function log(...)
	if A.Config.Debug then
		print("[MatchActionAnimator]", ...)
	end
end

local function norm(s: string): string
	return (string.gsub(string.lower(s), "[^%w]", ""))
end

-- ===================================================================== sequences
local folder: Instance? = nil
local seqByNorm: { [string]: KeyframeSequence } = {}
local groups: { [string]: { string } } = {}

local function indexFolder(f: Instance)
	folder = f
	table.clear(seqByNorm)
	table.clear(groups)
	for _, ks in f:GetChildren() do
		if ks:IsA("KeyframeSequence") then
			seqByNorm[norm(ks.Name)] = ks
			local g = norm(tostring(ks:GetAttribute("Group") or ks.Name))
			groups[g] = groups[g] or {}
			table.insert(groups[g], ks.Name)
		end
	end
end

function A.GetFolder(): Instance?
	if folder and folder.Parent then
		return folder
	end
	local f = ReplicatedStorage:FindFirstChild(A.Config.FolderName)
	if not f and not IS_SERVER then
		f = ReplicatedStorage:WaitForChild(A.Config.FolderName, 5)
	end
	if not f then
		local builder = ReplicatedStorage:FindFirstChild(A.Config.BuilderName)
		if builder and builder:IsA("ModuleScript") then
			local ok, B = pcall(require, builder)
			if ok and type(B) == "table" then
				local ok2, built = pcall(B.Ensure)
				f = if ok2 then built else nil
			end
		end
	end
	if f then
		indexFolder(f)
		f.ChildAdded:Connect(function()
			indexFolder(f)
		end)
	else
		warn("[MatchActionAnimator] ReplicatedStorage." .. A.Config.FolderName .. " missing; run GridironAnimationBuilder")
	end
	return f
end

-- Resolve any action name to a concrete move (group -> random variant; Juke uses direction).
function A.Resolve(name: string, direction: string?): string?
	if not A.GetFolder() then
		return nil
	end
	local n = norm(name)
	if seqByNorm[n] then
		return seqByNorm[n].Name
	end
	local alias = A.Aliases[n]
	local target = if alias then norm(alias) else n
	if seqByNorm[target] then
		return seqByNorm[target].Name
	end
	local list = groups[target]
	if list and #list > 0 then
		if target == "juke" and direction then
			return if direction == "Left" then "JukeLeft" else "JukeRight"
		end
		return list[math.random(1, #list)]
	end
	return nil
end

local animations: { [string]: Animation } = {}
local function animationFor(name: string): (Animation?, KeyframeSequence?)
	local ks = seqByNorm[norm(name)]
	if animations[name] then
		return animations[name], ks
	end
	local override = A.Config.Overrides[name]
	if (override == nil or override == "") and ks then
		override = ks:GetAttribute("AssetId")
	end
]==]
s:SetAttribute("InstallPart", 1)
