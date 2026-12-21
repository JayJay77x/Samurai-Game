assert(game:GetService("RunService"):IsEdit(), "Run in Studio Edit mode")
local storage = game:GetService("ServerStorage")
local module = storage:FindFirstChild("GridironQA_MatchArenaV3")
if not module then
	warn("[f17 gear] QA match arena not installed; skipping match ball hook")
	return
end
assert(module:IsA("ModuleScript"), "GridironQA_MatchArenaV3 must be a ModuleScript")
local source = module.Source
local hasSkins = source:find("-- f17 ball skins", 1, true)
if source:find("-- f17 welded ball movement", 1, true) then return end

local function replace(anchor, replacement)
	local first, last = source:find(anchor, 1, true)
	assert(first and not source:find(anchor, last + 1, true), "Unexpected match arena source near: " .. anchor)
	source = source:sub(1, first - 1) .. replacement .. source:sub(last + 1)
end

local movement = "\t\telse\n\t\t\tphysical.Position = pos\n\t\tend"
replace(movement, [=[
		elseif owned and physical:FindFirstChild("GridironPBRBall") then
			-- f17 welded ball movement
			physical.CFrame += pos - physical.Position
		else
			physical.Position = pos
		end]=])

if not hasSkins then
	local opening = 'local Arena = {}'
	replace(opening, opening .. [=[

-- f17 ball skins
local Players = game:GetService("Players")
local cosmetics = game:GetService("ReplicatedStorage"):WaitForChild("GridironCosmetics")
local Geometry = require(cosmetics:WaitForChild("GearGeometry"))
]=])

	local kickoff = "local function kickoff()"
	replace(kickoff, kickoff .. [=[

		local player = Players:GetPlayerFromCharacter(root.Parent)
		local id = player and player:GetAttribute("EquippedBall")
		if type(id) == "string" and id ~= "" then
			local proxy = Instance.new("Part")
			proxy.Name, proxy.Shape = "Football", Enum.PartType.Ball
			proxy.Size, proxy.Position = Vector3.new(0.95, 0.65, 1.45), kickoffPosition
			proxy.Anchored, proxy.CanCollide, proxy.CanTouch = true, false, true
			if Geometry.SkinBall(id, proxy) then
				ball, physical, owned = proxy, proxy, true
				proxy.Parent = folder
				return ball, physical
			end
			proxy:Destroy()
		end
]=])
end

module.Source = source
print("[f17 gear] Extended QA match kickoff and movement with equipped ball skins")
