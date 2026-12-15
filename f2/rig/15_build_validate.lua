-- Gridiron rig + animations install chunk 15/15: build + validate. Run chunks in order (edit mode).
local RS = game:GetService("ReplicatedStorage")
local rig = game:GetService("StarterPlayer"):FindFirstChild("StarterCharacter")
local B = require(RS.GridironAnimationBuilder:Clone())
local folder = B.Build(RS, rig)
local A = require(RS.MatchActionAnimator:Clone())
local n = #folder:GetChildren()
if rig then
	local ok, issues = A.Validate(rig)
	print("[Gridiron] Motor6D check on StarterCharacter:", ok and "OK" or table.concat(issues, "; "))
	print("[Gridiron] retargeted to", rig:GetFullName(), "| rest-pose corrections:", #B.LastReport == 0 and "none" or table.concat(B.LastReport, "; "))
else
	warn("[Gridiron] no StarterPlayer.StarterCharacter - run chunk 01 first; built for the default R15 rig")
end
print(string.format("[Gridiron] %d R15 animations (12 moves + Idle/Run/Sprint + Blank) in %s - press Play; LeftAlt + 1-9/0/-/= moves, LeftAlt + I/R/S locomotion, LeftAlt+P all", n, folder:GetFullName()))
