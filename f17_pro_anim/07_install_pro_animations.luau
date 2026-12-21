-- Studio command bar, Edit mode. Run after chunks 01–06 and the base rig/animation install.
local rs = game:GetService("ReplicatedStorage")
local starter = game:GetService("StarterPlayer")
local builder = assert(rs:FindFirstChild("GridironAnimationBuilder"), "Install GridironAnimationBuilder first")
local animator = assert(rs:FindFirstChild("MatchActionAnimator"), "Install MatchActionAnimator first")
for _, name in {"Catching", "QB", "Routes", "Defense", "Showcase"} do
	assert(rs:FindFirstChild("GridironPro" .. name), "Run pro data chunk for " .. name)
end
assert(rs:FindFirstChild("GridironMotor6DBlender"), "Run pro chunk 06 first")

local definitions = [==[
-- BEGIN f17_pro definitions
local function proGroup(suffix, moves)
	local snapshot = ReplicatedStorage:WaitForChild("GridironPro" .. suffix):Clone()
	local library = require(snapshot)
	snapshot:Destroy()
	local proNames = Builder.ProNames
	for _, row in moves do
		local name, group, priority, fadeIn, fadeOut, cooldown, lock, looped = table.unpack(row)
		local entry = {
			name = name, g = group, p = priority, fadeIn = fadeIn, fadeOut = fadeOut,
			cd = cooldown, lock = lock, loop = looped == true,
			kf = assert(library[name], "No authored frames for " .. name),
		}
		proNames[name] = true
		local index = nil
		for i, existing in ipairs(DEFS) do
			if existing.name == name then index = i; break end
		end
		if index then DEFS[index] = entry else table.insert(DEFS, entry) end
	end
end

Builder.ProNames = {}
proGroup("Catching", {
	{"StrideCatch", "Catch", "Action3", .08, .14, .65, .65},
	{"HighPointSnag", "Catch", "Action4", .09, .18, 1.1, .72},
	{"OneHandCatch", "Catch", "Action4", .09, .18, 1.15, .74},
	{"DivingCatch", "Catch", "Action4", .10, .20, 1.5, .82},
})
proGroup("QB", {
	{"QBPocketIdle", "QBReady", "Action", .18, .18, .22, 0, true},
	{"QBQuickSlant", "Throw", "Action3", .07, .13, .55, .58},
	{"QBDeepBomb", "Throw", "Action3", .10, .17, .96, .72},
	{"QBThrowOnRun", "Throw", "Action3", .08, .16, .85, .70},
})
proGroup("Routes", {
	{"WRStance", "RouteReady", "Action", .16, .15, .20, 0, true},
	{"JukeLeft", "Juke", "Action3", .07, .14, .70, .68},
	{"JukeRight", "Juke", "Action3", .07, .14, .70, .68},
	{"SpinMove", "Spin", "Action3", .08, .15, .85, .73},
	{"StiffArm", "StiffArm", "Action3", .07, .15, .70, .66},
	{"Truck", "Truck", "Action4", .09, .17, .95, .72},
	{"BallSecurityTuck", "BallSecurity", "Action3", .10, .16, .55, .60},
	{"ReverseHurdle", "Hurdle", "Action4", .09, .17, 1.0, .77},
	{"SprintLean", "Sprint", "Action", .13, .13, .20, 0, true},
})
proGroup("Defense", {
	{"Backpedal", "DefenseFootwork", "Action", .13, .13, .20, 0, true},
	{"PressJam", "Defense", "Action3", .07, .14, .64, .68},
	{"DiveTackle", "Defense", "Action4", .09, .19, 1.35, .80},
	{"HitStick", "Defense", "Action4", .08, .15, .75, .72},
	{"PassSwat", "Defense", "Action4", .08, .16, .96, .74},
})
proGroup("Showcase", {
	{"ShowcaseIdle", "Showcase", "Idle", .23, .24, .25, 0, true},
	{"TDFistPump", "Celebration", "Action3", .12, .23, 2.5, .70},
	{"TDGriddy", "Celebration", "Action3", .11, .23, 2.5, .70},
	{"TDBackflip", "Celebration", "Action4", .12, .23, 2.5, .78},
})
-- END f17_pro definitions
]==]

local config = [==[
-- BEGIN f17_pro animator config
A.Blender = require(ReplicatedStorage:WaitForChild("GridironMotor6DBlender"))
A.ProNames = require(ReplicatedStorage:WaitForChild("GridironAnimationBuilder")).ProNames
local order = {}
for _, name in A.Order do order[name] = true end
local additions = {}
for name in A.ProNames do
	A.Aliases[norm(name)] = name
	if not order[name] then table.insert(additions, name) end
end
table.sort(additions)
for _, name in additions do table.insert(A.Order, name) end
A.Aliases.qbthrow, A.Aliases.qbpass, A.Aliases.passball = "QBThrow", "QBThrow", "QBThrow"
A.Aliases.throwball, A.Aliases.pass, A.Aliases.throw = "QBThrow", "QBThrow", "QBThrow"
for _, alias in {"truckstick", "lowershoulder", "powertruck"} do A.Aliases[alias] = "Truck" end
for _, alias in {"balltuck", "ballsecurity", "protectball", "coverball"} do A.Aliases[alias] = "BallSecurityTuck" end
A.Aliases.tdcelebration, A.Aliases.touchdown, A.Aliases.td = "Celebration", "Celebration", "Celebration"
A.Aliases.catch, A.Aliases.defense = "Catch", "Defense"
-- END f17_pro animator config
]==]

local publishedCheck = [==[
-- BEGIN f17_pro published assets
local function proHasAsset(name)
	local id = A.Config.Overrides[name]
	local sequence = seqByNorm[norm(name)]
	if (id == nil or id == "") and sequence then id = sequence:GetAttribute("AssetId") end
	return id ~= nil and id ~= "" and id ~= 0
end
-- END f17_pro published assets
]==]

local aliasesBeforeLegacyNames = [==[
-- BEGIN f17_pro legacy alias precedence
if A.Aliases[n] == "QBThrow" then
	n = if IS_STUDIO or proHasAsset("QBQuickSlant") then "qbquickslant" else "qbthrow"
elseif n == "truck" and not IS_STUDIO and not proHasAsset("Truck") then
	n = "stiffarm"
elseif n == "tdcelebration" then
	n = norm(A.Aliases[n])
end
-- END f17_pro legacy alias precedence
]==]

local publishedGroup = [==[
-- BEGIN f17_pro published groups
if not IS_STUDIO and list and not (target == "juke" and direction) then
	local published = {}
	for _, name in list do
		if proHasAsset(name) then table.insert(published, name) end
	end
	if #published > 0 then
		return published[math.random(1, #published)]
	end
end
-- END f17_pro published groups
]==]

local studioOverride = [==[
-- BEGIN f17_pro Studio preview assets
if IS_STUDIO and A.ProNames[name] then
	override = nil
end
-- END f17_pro Studio preview assets
]==]

local function insert(source, anchor, block, name)
	local first, last = source:find("-- BEGIN f17_pro " .. name, 1, true)
	if first then
		local _, finish = source:find("-- END f17_pro " .. name .. "\n", last, true)
		assert(finish, "Incomplete f17_pro source block: " .. name)
		source = source:sub(1, first - 1) .. source:sub(finish + 1)
	end
	local at = assert(source:find(anchor, 1, true), "Unrecognized installed source: " .. name)
	return source:sub(1, at) .. block .. source:sub(at + 1)
end

local builderSource = insert(builder.Source, "\nreturn Builder", definitions, "definitions")
local animatorSource = insert(animator.Source, "\nreturn A\n", config, "animator config")
animatorSource = insert(animatorSource, "\nfunction A.Resolve", publishedCheck, "published assets")
animatorSource = insert(animatorSource, "\n\tif seqByNorm[n] then", aliasesBeforeLegacyNames, "legacy alias precedence")
animatorSource = insert(animatorSource, "\n\tif list and #list > 0 then", publishedGroup, "published groups")
animatorSource = insert(animatorSource, "\n\tlocal id: string? = nil", studioOverride, "Studio preview assets")

local snapshot = builder:Clone()
snapshot.Source = builderSource
local B = require(snapshot)
snapshot:Destroy()

local rig = starter:FindFirstChild("StarterCharacter")
local folder = rs:FindFirstChild(B.FOLDER_NAME)
local count = 0
if folder then
	local frames = if B.RigFrames then B.RigFrames(rig) else nil
	for _, d in ipairs(B.DEFS) do
		if B.ProNames[d.name] then
			local old = folder:FindFirstChild(d.name)
			local sequence = B.BuildSequence(d, frames)
			sequence:SetAttribute("AssetId", old and old:GetAttribute("AssetId") or "")
			if old then old:Destroy() end
			sequence.Parent = folder
			count += 1
		end
	end
else
	folder = B.Build(nil, rig)
	for name in B.ProNames do
		assert(folder:FindFirstChild(name), "Build did not create " .. name)
		count += 1
	end
end
builder.Source, animator.Source = builderSource, animatorSource
print(("[Gridiron f17_pro] Rebuilt %d R15 action sequences"):format(count))
