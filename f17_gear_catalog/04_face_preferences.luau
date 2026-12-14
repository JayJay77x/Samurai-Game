assert(game:GetService("RunService"):IsEdit(), "Run in Studio Edit mode")
local storage = game:GetService("ServerScriptService")
local module = storage:FindFirstChild("GearFacePreferences") or Instance.new("ModuleScript")
assert(module:IsA("ModuleScript"), "GearFacePreferences must be a ModuleScript")
module.Name = "GearFacePreferences"
module.Source = [=[
local Players = game:GetService("Players")
local studio = game:GetService("RunService"):IsStudio()
local store = if not studio then game:GetService("DataStoreService"):GetDataStore("GridironFaceChoice_v1") else nil
local FacePreferences = {}
local pending = {}

local function key(player)
	return "user_" .. tostring(player.UserId)
end

function FacePreferences.Load(player)
	if not store then return nil end
	local ok, value = pcall(store.GetAsync, store, key(player))
	if not ok then warn("[Gridiron gear] Could not load face choice") end
	return if ok and type(value) == "string" then value else nil
end

local function flush(player, state)
	if state.writing then return end
	state.writing = true
	local attempts = 0
	while state.id do
		local id = state.id
		if pcall(store.SetAsync, store, key(player), id) then
			if state.id == id then state.id = nil end
			attempts = 0
		else
			attempts += 1
			if attempts >= 3 then
				warn("[Gridiron gear] Could not save face choice")
				break
			end
			task.wait(attempts)
		end
	end
	state.writing = false
	if not state.id or player.Parent ~= Players then pending[player] = nil end
end

function FacePreferences.Save(player, id)
	if not store then return end
	local state = pending[player] or {}
	state.id = id
	pending[player] = state
	task.spawn(flush, player, state)
end

if store then
	Players.PlayerRemoving:Connect(function(player)
		local state = pending[player]
		if state then flush(player, state) end
	end)
	game:BindToClose(function()
		for player, state in pending do task.spawn(flush, player, state) end
		local deadline = os.clock() + 25
		while next(pending) and os.clock() < deadline do task.wait(0.1) end
	end)
end

return FacePreferences
]=]
module.Parent = storage
print("[f17 gear] Installed GearFacePreferences")
