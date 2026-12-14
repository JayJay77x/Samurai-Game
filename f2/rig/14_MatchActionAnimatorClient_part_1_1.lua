-- Gridiron rig + animations install chunk 14/15: MatchActionAnimatorClient part 1/1. Run chunks in order (edit mode).
local function at(path)
	local inst = game
	for name in string.gmatch(path, "[^%.]+") do
		inst = if inst == game then game:GetService(name) else inst:WaitForChild(name)
	end
	return inst
end
local parent = at("StarterPlayer.StarterPlayerScripts")
local s = parent:FindFirstChild("MatchActionAnimatorClient")
if s and not s:IsA("LocalScript") then s:Destroy(); s = nil end
if not s then s = Instance.new("LocalScript"); s.Name = "MatchActionAnimatorClient"; s.Parent = parent end
s.Source = ""
s:SetAttribute("InstallPart", 0)
assert(s:GetAttribute("InstallPart") == 0, "MatchActionAnimatorClient: run part 0 before part 1")
s.Source = s.Source .. [==[
-- LocalScript -> StarterPlayer.StarterPlayerScripts.MatchActionAnimatorClient
local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage:WaitForChild("MatchActionAnimator")).Start()
]==]
s:SetAttribute("InstallPart", 1)
s:SetAttribute("InstallPart", nil)
print("[Gridiron] installed MatchActionAnimatorClient (1 part(s))")
