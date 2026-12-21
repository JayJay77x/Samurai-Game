local run=game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(),"Run in Studio edit mode.")
assert(game.PlaceId==113912396823399,"Open Gridiron (113912396823399).")
local ui=game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R05Step")==4,"Run R05d first.")
local storage=game:GetService("ReplicatedStorage")
local targets={GridironCosmetics=true,GetFreeCosmetics=true,EquipCosmetic=true,RedeemCode=true,MatchModeRouter=true}
local found={}
local seen={}
local function describe(node)
	if seen[node] then return end
	seen[node]=true
	print("R06 CONTRACT:",node:GetFullName(),node.ClassName)
	if node:IsA("ModuleScript") then
		local ok,source=pcall(function() return node.Source end)
		print(ok and ("  Module source readable (%s bytes); review signatures locally."):format(#source)
			or "  Module source unavailable.")
	end
end
for _, n in ipairs(storage:GetDescendants()) do
	if targets[n.Name] then
		found[n.Name]=(found[n.Name] or 0)+1
		describe(n)
		for _, child in ipairs(n:GetDescendants()) do describe(child) end
	end
end
for name in pairs(targets) do
	if not found[name] then warn("R06 CONTRACT: not found: "..name)
	elseif found[name]>1 then warn("R06 CONTRACT: multiple instances named "..name) end
end
local rig=game:GetService("StarterPlayer"):FindFirstChild("StarterCharacter")
print("R06 StarterCharacter:",rig and rig.ClassName or "missing")
print("R06 diagnostic is read-only. For troubleshooting, share endpoint paths, argument/response shapes and event names, not whole module sources.")
