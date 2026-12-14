-- Gridiron rig + animations install chunk 13/15: MatchActionAnimatorServer part 1/1. Run chunks in order (edit mode).
local function at(path)
	local inst = game
	for name in string.gmatch(path, "[^%.]+") do
		inst = if inst == game then game:GetService(name) else inst:WaitForChild(name)
	end
	return inst
end
local parent = at("ServerScriptService")
local s = parent:FindFirstChild("MatchActionAnimatorServer")
if s and not s:IsA("Script") then s:Destroy(); s = nil end
if not s then s = Instance.new("Script"); s.Name = "MatchActionAnimatorServer"; s.Parent = parent end
s.Source = ""
s:SetAttribute("InstallPart", 0)
assert(s:GetAttribute("InstallPart") == 0, "MatchActionAnimatorServer: run part 0 before part 1")
s.Source = s.Source .. [==[
-- Script -> ServerScriptService.MatchActionAnimatorServer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
-- Rebuilds (retargeted to StarterCharacter) only when missing, outdated or the rig changed.
require(ReplicatedStorage:WaitForChild("GridironAnimationBuilder")).Ensure(nil, StarterPlayer:FindFirstChild("StarterCharacter"))
require(ReplicatedStorage:WaitForChild("MatchActionAnimator")).Start()
]==]
s:SetAttribute("InstallPart", 1)
s:SetAttribute("InstallPart", nil)
print("[Gridiron] installed MatchActionAnimatorServer (1 part(s))")
