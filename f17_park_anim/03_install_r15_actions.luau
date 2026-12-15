-- Studio command bar, edit mode. Integrate with MatchActionAnimator (anim/ or f2/rig/).
local rs = game:GetService("ReplicatedStorage")
local starter = game:GetService("StarterPlayer")
local builder = assert(rs:FindFirstChild("GridironAnimationBuilder"), "Install GridironAnimationBuilder first")
local animator = assert(rs:FindFirstChild("MatchActionAnimator"), "Install MatchActionAnimator first")
assert(rs:FindFirstChild("GridironR15Footwork"), "Run chunk 01 first")
assert(rs:FindFirstChild("GridironR15AirBallScore"), "Run chunk 02 first")

local definitions = [==[
-- BEGIN f17 R15 definitions
local footwork = require(ReplicatedStorage:WaitForChild("GridironR15Footwork"))
local airBall = require(ReplicatedStorage:WaitForChild("GridironR15AirBallScore"))
for _, definition in ipairs(DEFS) do
	definition.kf = footwork[definition.name] or airBall[definition.name] or definition.kf
end
def("QBThrow", { g = "Throw", p = "Action3", fadeIn = 0.06, fadeOut = 0.15, cd = 0.7, lock = 0.65, kf = airBall.QBThrow })
def("TDCelebration", { g = "Celebration", p = "Action3", fadeIn = 0.1, fadeOut = 0.2, cd = 3, lock = 0.55, kf = airBall.TDCelebration })
-- END f17 R15 definitions
]==]
local config = [==[
-- BEGIN f17 animator config
A.Config.SpawnPreviewDummy = false
A.Aliases.qbpass, A.Aliases.passball, A.Aliases.throwball = "QBThrow", "QBThrow", "QBThrow"
A.Aliases.pass, A.Aliases.throw = "QBThrow", "QBThrow"
A.Aliases.touchdown, A.Aliases.td = "TDCelebration", "TDCelebration"
table.insert(A.Order, "QBThrow")
table.insert(A.Order, "TDCelebration")
-- END f17 animator config
]==]

local studioOverride = [==[
-- BEGIN f17 Studio preview assets
if IS_STUDIO and (name == "JukeLeft" or name == "JukeRight" or name == "SpinMove" or name == "StiffArm"
	or name == "ReverseHurdle" or name == "OneHandCatch" or name == "QBThrow" or name == "TDCelebration") then
	override = nil
end
-- END f17 Studio preview assets
]==]

local function insert(source, anchor, block, name)
	local start, stop = source:find("-- BEGIN f17 " .. name, 1, true)
	if start then
		local _, finish = source:find("-- END f17 " .. name .. "\n", stop, true)
		assert(finish, "Incomplete f17 source block: " .. name)
		source = source:sub(1, start - 1) .. source:sub(finish + 1)
	end
	local at = assert(source:find(anchor, 1, true), "Unrecognized installed source: " .. name)
	return source:sub(1, at) .. block .. source:sub(at + 1)
end

local builderSource = insert(builder.Source, "\nreturn Builder", definitions, "R15 definitions")
local animatorSource = insert(animator.Source, "\nreturn A\n", config, "animator config")
animatorSource = insert(animatorSource, "\n\tlocal id: string? = nil", studioOverride, "Studio preview assets")
builder.Source, animator.Source = builderSource, animatorSource

local snapshot = builder:Clone()
local B = require(snapshot)
snapshot:Destroy()
local rig = starter:FindFirstChild("StarterCharacter")
local frames = if B.RigFrames then B.RigFrames(rig) else nil
local folder = rs:FindFirstChild(B.FOLDER_NAME) or B.Ensure(nil, rig)
local authoredNames = {
	JukeLeft = true, JukeRight = true, SpinMove = true, StiffArm = true,
	ReverseHurdle = true, OneHandCatch = true, QBThrow = true, TDCelebration = true,
}
local count = 0
for _, d in ipairs(B.DEFS) do
	if authoredNames[d.name] then
		local old = folder:FindFirstChild(d.name)
		local sequence = B.BuildSequence(d, frames)
		sequence:SetAttribute("AssetId", old and old:GetAttribute("AssetId") or "")
		if old then old:Destroy() end
		sequence.Parent = folder
		count += 1
	end
end
print(("[Gridiron f17] Rebuilt %d R15 action sequences"):format(count))
