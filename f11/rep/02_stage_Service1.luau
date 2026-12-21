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
local part = stage:FindFirstChild("Service1")
if part then
	assert(part:IsA("StringValue"), "Rep installer part name is already in use")
else
	part = Instance.new("StringValue")
	part.Name = "Service1"
end
part.Value = ([[!local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local requireModule = require
local Config = requireModule(ReplicatedStorage:WaitForChild("RepConfig"))
local repUpdated = ReplicatedStorage:WaitForChild("RepUpdated")
local getRepProfile = ReplicatedStorage:WaitForChild("GetRepProfile")
local isStudio = RunService:IsStudio()

local STORE_NAME = "GridironRepRanked_v1"
local AUTOSAVE_SECONDS = 60
local MAX_TOTAL = 2 ^ 53 - 1
local MAX_AWARD = 1_000_000_000
local MAX_MATCH_STAT = 1000
local fields = { "Rep", "Wins", "Losses", "Touchdowns", "Completions" }
local modeWinReward = { Park = "ParkWin", QuickMatch = "QuickMatchWin", MainMatch = "MainMatchWin" }
local active = {}
local pending = {}
local closing = false

local function isInteger(value, max)
	return type(value) == "number" and value >= 0 and value <= max and value % 1 == 0
end

local function totals(raw)
	local result = {}
	for _, field in fields do
		local value = type(raw) == "table" and raw[field]
		result[field] = if isInteger(value, MAX_TOTAL) then value else 0
	end
	return result
end

local function profile(state)
	local values = {}
	for _, field in fields do
		values[field] = math.min(MAX_TOTAL, state.Base[field] + state.Delta[field])
	end
	local points = values.Rep
	local tier = Config.GetTierForRep(points)
	local progress, nextTier = Config.GetProgress(points)
	return {
		Rep = points,
		RepPoints = points,
		RepTier = tier.Name,
		RepNextTier = if nextTier then nextTier.Name else "",
		RepNextThreshold = if nextTier then nextTier.Threshold else 0,
		RepProgress = progress,
		RankedStats = {
			Wins = values.Wins,
			Losses = values.Losses,
			Touchdowns = values.Touchdowns,
			Completions = values.Completions,
		},
	}
end

local function publish(state, current, reason)
	local player = state.Player
	if active[player] ~= state or player.Parent ~= Players then
		return
	end
	for name, value in current do
		if name ~= "RankedStats" then
			player:SetAttribute(name, value)
		end
	end
	repUpdated:FireClient(player, current, reason)
end

local function save(state)
	if not state.Dirty or state.Saving then
		return
	end
	state.Saving = true
	local snapshot = table.clone(state.Delta)
	local ok, record = pcall(function()
		return state.Store:UpdateAsync(state.Key, function(previous)
			local current = totals(previous)
			local receipts = if type(previous) == "table" and type(previous.Receipts) == "table"
				then table.clone(previous.Receipts) else {}
			local applied = totals(receipts[state.Id])
			for _, field in fields do
				local change = math.max(0, snapshot[field] - applied[field])
				current[field] = math.min(MAX_TOTAL, current[field] + change)
				applied[field] = math.max(applied[field], snapshot[field])
			end
			receipts[state.Id] = applied
			current.Receipts = receipts
			return current
		end)
	end)
	state.Saving = false
	if not ok then
		warn("[RepService] Save failed for " .. state.Key .. ": " .. tostring(record))
		return
	end
	local before = profile(state)
	state.Dirty = false
	for _, field in fields do
		state.Base[field] = record[field] - snapshot[field]
		if state.Delta[field] ~= snapshot[field] then
			state.Dirty = true
		end
	end
	if not state.Dirty then
		pending[state] = nil
	end
	local after = profile(state)
	if before.Rep ~= after.Rep
		or before.RankedStats.Wins ~= after.RankedStats.Wins
		or before.RankedStats.Losses ~= after.RankedStats.Losses
		or before.RankedStats.Touchdowns ~= after.RankedStats.Touchdowns
		or before.RankedStats.Completions ~= after.RankedStats.Completions then
		publish(state, after, "DataStoreSync")
	end
end

local function loadPlayer(player)
	if closing or player.Parent ~= Players or active[player] then
		return
	end
	local state = {
		Player = player,
		Key = "player:" .. tostring(player.UserId),
		Id = HttpService:GenerateGUID(false),
		Delta = totals(nil),
		MatchIds = {},
	}
	active[player] = state
	local ok, record = pcall(function()
		state.Store = DataStoreService:GetDataStore(STORE_NAME)
		return state.Store:GetAsync(state.Key)
	end)
	if closing or active[player] ~= state then
		return
	end
	if not ok then
		state.Store = nil
		if not isStudio then
			warn("[RepService] Load failed for " .. state.Key .. ": " .. tostring(record))
			return
		end
		warn("[RepService] DataStore unavailable in Studio; using a session-only profile")
		record = nil
	end
	state.Base = totals(record)
	publish(state, profile(state), "Loaded")
end

local function readyState(player)
	if closing then
		return nil
	end
	local state = active[player]
	if state and state.Base then
		return state
	end
	return nil
end

local function award(state, changes, reason)
	for field, change in changes do
		if change > 0 then
			state.Delta[field] = math.min(MAX_TOTAL, state.Delta[field] + change)
		end
	end
	if state.Store then
		state.Dirty = true
		pending[state] = true
	end
	local current = profile(state)
	publish(state, current, reason)
	return true, current
end

local function AddRep(player, amount, reason)
	if not isInteger(amount, MAX_AWARD) or amount == 0 then
		return false, "InvalidAmount"
	end
	local state = readyState(player)
	if not state then
		return false, "ProfileUnavailable"
	end
	if type(reason) ~= "string" or #reason == 0 or #reason > 128 then
		reason = "AddRep"
	end
	return award(state, { Rep = amount }, reason)
end

local function validMatchId(matchId)
	return type(matchId) == "string" and #matchId > 0 and #matchId <= 128
end

local function AwardMatchRep(player, matchResult)
	if type(matchResult) ~= "table" or type(matchResult.Won) ~= "boolean"
		or (matchResult.Ranked ~= nil and type(matchResult.Ranked) ~= "boolean") then
		return false, "InvalidMatchResult"
	end
	local matchId = matchResult.MatchId
	local mode = matchResult.Mode
	local touchdowns = if matchResult.Touchdowns == nil then 0 else matchResult.Touchdowns
	local completions = if matchResult.Completions == nil then 0 else matchResult.Completions
	if not isInteger(touchdowns, MAX_MATCH_STAT) or not isInteger(completions, MAX_MATCH_STAT)
		or (mode ~= nil and not modeWinReward[mode]) or (matchId ~= nil and not validMatchId(matchId)) then
		return false, "InvalidMatchResult"
	end
	local state = readyState(player)
	if not state then
		return false, "ProfileUnavailable"
	end
	if matchId and state.MatchIds[matchId] then
		return false, "DuplicateMatch"
	end
	if matchId then
		state.MatchIds[matchId] = true
	end
	local rewards = Config.Rewards
	local won = matchResult.Won
]]):sub(2)
part.Parent = stage
