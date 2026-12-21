--!strict
local parent = game:GetService("ServerScriptService")
local target = parent:FindFirstChild("MonetizationServer")
assert(target and target:IsA("ModuleScript"), "Run the first MonetizationServer chunk")
assert(target:GetAttribute("GridironMonetizationChunk") == 3, "Run MonetizationServer chunks in order")
local source = [===[		local safeKey = if type(key) == "string" and #key <= 48 then key else ""
		local item = config.byKey(safeKey)
		local status = "unknown_key"
		if item then
			if session.prompt or session.busy then
				status = "purchase_pending"
			else
				session.busy = true
				local ok, result = pcall(prompt, session, item, recipientId)
				session.busy = false
				status = if ok then result else "prompt_unavailable"
				if not ok then env.log("Purchase prompt failed", result) end
			end
		end
		if active(session) then
			local ok, err = pcall(remotes.PurchaseStatus.FireClient, remotes.PurchaseStatus, player, safeKey, status)
			if not ok then env.log("PurchaseStatus failed", err) end
		end
	end)

	market.PromptProductPurchaseFinished:Connect(function(userId: number, productId: number, bought: boolean)
		local session = sessions[userId]
		local opened = session and session.prompt
		if not session or not opened or opened.kind ~= "product" or opened.id ~= productId then return end
		session.prompt = nil
		local reservation = opened.reservation
		if not bought and reservation then
			for attempt = 1, 3 do
				clearReservation(userId, reservation.kind, reservation.token)
				local state = session.state
				if not state then return end
				if reservation.kind == "gift" then
					local gift = state.pendingGift
					if not gift or gift.token ~= reservation.token or gift.purchaseId then return end
				elseif state.pendingStarter ~= reservation.token then
					return
				end
				if attempt < 3 then env.wait(attempt) end
			end
		end
	end)
	market.PromptGamePassPurchaseFinished:Connect(function(player: any, passId: number, bought: boolean)
		local session = getSession(player)
		local item = config.byPassId(passId)
		if not session or not item then return end
		if session.prompt and session.prompt.kind == "pass" and session.prompt.id == passId then session.prompt = nil end
		if bought and ownsPass(session, passId, true) then grantPass(session, item) end
	end)

	market.ProcessReceipt = function(info: any)
		local ok, result = pcall(receipt, info)
		if ok then return result end
		env.log("ProcessReceipt failed", result)
		return pending
	end
	players.PlayerRemoving:Connect(function(player: any)
		local session = sessions[player.UserId]
		if session and session.player == player then sessions[player.UserId] = nil end
	end)
	players.PlayerAdded:Connect(load)
	for _, player in players:GetPlayers() do env.spawn(load, player) end

	-- Server-only integrations. Use server-generated streak IDs, unique for each
	-- distinct Park win streak. Call ConsumeStreakShield when settling its loss
	-- (after the optional 5s offer); true means preserve the streak.
	return table.freeze({
		GetState = function(player: any)
			local session = getSession(player)
			return if session and session.state then snapshot(session.state) else nil
		end,
		-- Apply this multiplier only to server-awarded Park/daily/bounty coins.
		GetCoinMultiplier = function(player: any, source: string): number
			local session = getSession(player)
			if not session or not session.state or config.DoubleCoinSources[source] ~= true then return 1 end
			return session.state.coinMultiplier
		end,
		RecordParkGame = function(player: any, won: boolean)
			local session = getSession(player)
			if not session or not session.state then return false end
			return update(player.UserId, function(state)
				if not active(session) then return false end
				state.parkGamesPlayed += 1
				if won then state.parkWins += 1 else state.parkLosses += 1 end
				return true
			end) ~= nil
		end,
		ConsumeStreakShield = function(player: any, streakId: string): boolean
			local session = getSession(player)
			if not session or not session.state or streakId == "" or #streakId > 100 then return false end
			return update(player.UserId, function(state)
				if not active(session) or state.streakShields == 0 or state.shieldedStreaks[streakId] then return false end
				state.streakShields -= 1
				state.shieldedStreaks[streakId] = true
				return true
			end) ~= nil
		end,
	})
end

local runtime: any = nil
local loadModule: (any) -> any = require

return table.freeze({
	-- Injectable runtime factory used by the Luau CLI tests.
	StartWithServices = start,
	Start = function()
		if runtime then return runtime end
		local replicated = game:GetService("ReplicatedStorage")
		local serverScripts = game:GetService("ServerScriptService")
		local configModule = replicated:WaitForChild("MonetizationConfig")
		assert(configModule:IsA("ModuleScript"), "MonetizationConfig must be a ModuleScript")
		local config = loadModule(configModule)
		-- Re-check after the yielding WaitForChild/require if another server script called Start.
		local hook = serverScripts:FindFirstChild("MonetizationPlayerData")
		local adapter: Adapter
		if hook then
			assert(hook:IsA("ModuleScript"), "MonetizationPlayerData must be a ModuleScript")
			adapter = loadModule(hook)
			assert(type(adapter.Get) == "function" and type(adapter.Update) == "function", "Invalid MonetizationPlayerData")
		else
			local store = game:GetService("DataStoreService"):GetDataStore("GridironMonetization_v1")
			adapter = {
				Get = function(userId: number) return store:GetAsync("user:" .. userId) end,
				Update = function(userId: number, transform: (State?) -> State?) return store:UpdateAsync("user:" .. userId, transform) end,
			}
		end
		if runtime then return runtime end
		assert(not replicated:FindFirstChild("Monetization"), "Remove the conflicting ReplicatedStorage.Monetization instance")
		local folder = Instance.new("Folder")
		folder.Name = "Monetization"
		local remotes = {}
		for _, name in {"GetCatalog", "GetEntitlements"} do
			local remote = Instance.new("RemoteFunction")
			remote.Name = name
			remote.Parent = folder
			remotes[name] = remote
		end
		for _, name in {"PromptPurchase", "PurchaseStatus", "EntitlementsUpdated"} do
			local remote = Instance.new("RemoteEvent")
			remote.Name = name
			remote.Parent = folder
			remotes[name] = remote
		end
		local http = game:GetService("HttpService")
		runtime = start(config, {
			data = adapter, remotes = remotes,
			market = game:GetService("MarketplaceService"), players = game:GetService("Players"),
]===]
target.Source = target.Source .. source
target:SetAttribute("GridironMonetizationChunk", 4)
