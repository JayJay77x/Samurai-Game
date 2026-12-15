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
local rs = game:GetService("ReplicatedStorage")
local sss = game:GetService("ServerScriptService")
local remotes = ensure(rs, "Folder", "MatchmakingRemotes")
for _, name in { "QueueForMatch", "LeaveQueue", "PartyAction", "GetQueueStatus" } do
	ensure(remotes, "RemoteFunction", name)
end
ensure(remotes, "RemoteEvent", "MatchmakingStateChanged")
local packageFolder = ensure(sss, "Folder", "GridironMatchmaking")
local server = packageFolder:FindFirstChild("MatchmakingServer")
if server then
	assert(server:IsA("Script"), "MatchmakingServer has the wrong class")
	server.Disabled = true
end
ensure(packageFolder, "BindableEvent", "MatchmakingMatchStarted")
ensure(packageFolder, "BindableEvent", "MatchmakingPlayerArrived")
