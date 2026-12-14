assert(game.PlaceId == 113912396823399, "Open the Gridiron place before installing Rep")
assert(game:GetService("RunService"):IsEdit(), "Install Rep in Studio Edit mode")
local storage = game:GetService("ServerStorage")
local stage = storage:FindFirstChild("_GridironRepInstall_12d04c38f2babdaf")
if stage then
	assert(stage:IsA("Folder"), "Rep installer staging name is already in use")
else
	stage = Instance.new("Folder")
	stage.Name = "_GridironRepInstall_12d04c38f2babdaf"
	stage.Parent = storage
end
local part = stage:FindFirstChild("Config1")
if part then
	assert(part:IsA("StringValue"), "Rep installer part name is already in use")
else
	part = Instance.new("StringValue")
	part.Name = "Config1"
end
part.Value = ([[!local Tiers = table.freeze({
	table.freeze({ Name = "Rookie", Threshold = 0, Color = Color3.fromRGB(164, 174, 184), BadgeKey = "rookie" }),
	table.freeze({ Name = "Pro", Threshold = 500, Color = Color3.fromRGB(77, 163, 255), BadgeKey = "pro" }),
	table.freeze({ Name = "All-Star", Threshold = 1500, Color = Color3.fromRGB(180, 112, 255), BadgeKey = "all-star" }),
	table.freeze({ Name = "Legend", Threshold = 4000, Color = Color3.fromRGB(255, 200, 71), BadgeKey = "legend" }),
})

local RepConfig = {
	Tiers = Tiers,
	Rewards = table.freeze({
		Win = 100,
		Loss = 25,
		Touchdown = 30,
		Completion = 5,
		ParkWin = 25,
		QuickMatchWin = 50,
		MainMatchWin = 100,
	}),
}

local function tierIndex(rep: number): number
	for index = #Tiers, 2, -1 do
		if rep >= Tiers[index].Threshold then
			return index
		end
	end
	return 1
end

function RepConfig.GetTierForRep(rep: number)
	return Tiers[tierIndex(rep)]
end

function RepConfig.GetProgress(rep: number)
	local index = tierIndex(rep)
	local tier = Tiers[index]
	local nextTier = Tiers[index + 1]
	if not nextTier then
		return 1, nil
	end
	return math.clamp((math.max(0, rep) - tier.Threshold) / (nextTier.Threshold - tier.Threshold), 0, 1), nextTier
end

return table.freeze(RepConfig)
]]):sub(2)
part.Parent = stage
