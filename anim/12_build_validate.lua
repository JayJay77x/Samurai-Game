-- Gridiron animations install chunk 12/12: build + validate. Run chunks in order (edit mode).
local function at(path)
	local inst = game
	for name in string.gmatch(path, "[^%.]+") do
		inst = if inst == game then game:GetService(name) else inst:WaitForChild(name)
	end
	return inst
end
local RS = game:GetService("ReplicatedStorage")
local B = require(RS.GridironAnimationBuilder:Clone())
local folder = B.Build(RS)
local A = require(RS.MatchActionAnimator:Clone())
local n = 0
for _, ks in folder:GetChildren() do n += 1 end
local checked = false
for _, m in workspace:GetDescendants() do
	if m:IsA("Humanoid") and m.RigType == Enum.HumanoidRigType.R15 and not game:GetService("Players"):GetPlayerFromCharacter(m.Parent) then
		local ok, issues = A.Validate(m.Parent)
		print("[Gridiron] Motor6D check on", m.Parent:GetFullName(), ok and "OK" or table.concat(issues, "\n"))
		checked = true
		break
	end
end
if not checked then print("[Gridiron] no R15 NPC in Workspace to validate against (Play mode spawns a preview dummy)") end
print(string.format("[Gridiron] %d R15 animations ready in %s - press Play; hold LeftAlt + 1-9/0/-/= to preview, LeftAlt+P for all", n, folder:GetFullName()))
