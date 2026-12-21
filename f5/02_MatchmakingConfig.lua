local function ensure(parent, class, name)
	local object = parent:FindFirstChild(name)
	if object then
		assert(object:IsA(class), name .. " has the wrong class")
	else
		object = Instance.new(class)
		object.Name = name
		object.Parent = parent
	end
	return object
end
local object = ensure(game:GetService("ReplicatedStorage"), "ModuleScript", "MatchmakingConfig")
object.Source = [=[
local placeId = game.PlaceId

return {
	Namespace = "GridironMM_v1",
	PartyMaxSize = 11,
	InviteSeconds = 45,
	DocumentTTL = 240,
	BucketCapacity = 80,
	PollSeconds = 5,
	ClaimSeconds = 18,
	ClockSkewSeconds = 10,
	StoreRetry = { Attempts = 3, Initial = 0.35, Max = 2 },
	Teleport = { Attempts = 4, Initial = 1, Max = 8, DispatchSeconds = 35 },
	Park = {
		PlaceId = placeId, QueueTTL = 90, Buckets = 16, DefaultVariant = "2v2",
		Variants = {
			["2v2"] = { TeamSize = 2, MinPlayers = 4, MaxPlayers = 4 },
			["3v3"] = { TeamSize = 3, MinPlayers = 6, MaxPlayers = 6 },
		},
	},
	QuickMatch = {
		PlaceId = placeId, TeamSize = 4, MinPlayers = 4, MaxPlayers = 8,
		QueueTTL = 90, Buckets = 16,
	},
	MainMatch = {
		PlaceId = placeId, TeamSize = 11, MinPlayers = 12, MaxPlayers = 22,
		QueueTTL = 120, Buckets = 16,
	},
}
]=]
