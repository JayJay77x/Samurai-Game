local run=game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(),"Run in Studio edit mode.")
assert(game.PlaceId==113912396823399,"Open Gridiron (113912396823399).")
local ui=game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R06Step")==4,"Run R06e first.")
local rs=game:GetService("ReplicatedStorage")
for _, name in ipairs({"PlayNowRequest","GetMatchModes","MatchModeConfig","QueueForMatch","LeaveQueue",
	"PartyAction","GetQueueStatus","MatchmakingStateChanged"}) do
	local endpoint=rs:FindFirstChild(name)
	print("R07 CONTRACT:",name,endpoint and endpoint.ClassName or "missing")
	if name=="MatchModeConfig" and endpoint then
		for _, child in ipairs(endpoint:GetChildren()) do print("  ",child.Name,child.ClassName) end
		if endpoint:IsA("ModuleScript") then
			local ok,source=pcall(function() return endpoint.Source end)
			print(ok and ("  Source available in Studio (%d bytes); inspect in the script editor."):format(#source)
				or "  Source unavailable.")
		end
	end
end
