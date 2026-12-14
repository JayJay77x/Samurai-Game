--!strict
local parent = game:GetService("ServerScriptService")
local target = parent:FindFirstChild("MonetizationServer")
assert(target and target:IsA("ModuleScript"), "Run the first MonetizationServer chunk")
assert(target:GetAttribute("GridironMonetizationChunk") == 1, "Run MonetizationServer chunks in order")
local source = [===[		for _, flag in (rules.flags or {}) do state.flags[flag] = true end
		for _, id in (rules.cosmetics or {}) do state.cosmetics[id] = true end
		if rules.resetParkRecord then
			state.parkWins = 0
			state.parkLosses = 0
		end
	end

	local function fulfillGift(session: Session, item: any, purchaseId: string): boolean
		local buyerId = session.player.UserId
		local claimed = update(buyerId, function(state)
			if not active(session) then return false end
			local existing = state.receipts[purchaseId]
			if existing then return existing.productId == item.productId end
			local gift = state.pendingGift
			if not gift or gift.purchaseId then return false end
			gift.purchaseId = purchaseId
			state.receipts[purchaseId] = { productId = item.productId, done = false, recipientId = gift.recipientId }
			return true
		end)
		if not claimed then return false end
		local receipt = claimed.receipts[purchaseId]
		if receipt.done then return true end
		local recipientId = receipt.recipientId
		if not recipientId or not active(session) then return false end

		-- The recipient need not be online after validation at prompt time. The
		-- recipient ledger makes a retry after their write but before buyer commit safe.
		local received = update(recipientId, function(state)
			if not active(session) then return false end
			local existing = state.receipts[purchaseId]
			if existing then return existing.productId == item.productId and existing.done end
			reward(state, item.reward)
			state.receipts[purchaseId] = { productId = item.productId, done = true }
			return true
		end)
		if not received then return false end
		local finalized = update(buyerId, function(state)
			if not active(session) then return false end
			local entry = state.receipts[purchaseId]
			if not entry or entry.productId ~= item.productId or entry.recipientId ~= recipientId then return false end
			entry.done = true
			if state.pendingGift and state.pendingGift.purchaseId == purchaseId then state.pendingGift = nil end
			return true
		end)
		return finalized ~= nil
	end

	local function receipt(info: any)
		local userId, productId, purchaseId = info.PlayerId, info.ProductId, info.PurchaseId
		if type(userId) ~= "number" or type(productId) ~= "number" or not config.isConfigured(productId)
			or type(purchaseId) ~= "string" or purchaseId == "" then
			return pending
		end
		local item = config.byProductId(productId)
		local session = sessions[userId]
		if not item or not session or not active(session) or not session.state then return pending end
		local cached = session.granted[purchaseId]
		if cached then return if cached == productId then granted else pending end
		if session.busy then return pending end
		session.busy = true
		local ok, complete = pcall(function()
			if item.needsRecipient then return fulfillGift(session, item, purchaseId) end
			local state = update(userId, function(value)
				if not active(session) then return false end
				local existing = value.receipts[purchaseId]
				if existing then return existing.productId == productId and existing.done end
				if not item.oneTime or not value.oneTime[item.key] then
					reward(value, item.reward)
					if item.oneTime then value.oneTime[item.key] = true end
				end
				if item.key == "starter_bundle" then value.pendingStarter = nil end
				value.receipts[purchaseId] = { productId = productId, done = true }
				return true
			end)
			return state ~= nil
		end)
		session.busy = false
		if not ok then env.log("Receipt fulfillment failed", complete) end
		-- If the player left after commit, Roblox can retry against the durable ledger.
		if not ok or not complete or not active(session) then return pending end
		if #session.cacheOrder >= 128 then
			local evicted = table.remove(session.cacheOrder, 1)
			if evicted then session.granted[evicted] = nil end
		end
		session.granted[purchaseId] = productId
		table.insert(session.cacheOrder, purchaseId)
		return granted
	end

	local function ownsPass(session: Session, passId: number, retryUnowned: boolean): boolean?
		for attempt = 1, 3 do
			if not active(session) then return nil end
			local ok, own = pcall(market.UserOwnsGamePassAsync, market, session.player.UserId, passId)
			if ok and (own or not retryUnowned or attempt == 3) then return own end
			if not ok and attempt == 3 then env.log("Game pass ownership check failed", own) end
			if attempt < 3 then env.wait(attempt) end
		end
		return nil
	end

	local function grantPass(session: Session, item: any)
		for attempt = 1, 3 do
			if not active(session) then return end
			if session.state then
				if session.state.passes[item.key] then return end
				local state = update(session.player.UserId, function(value)
					if not active(session) then return false end
					if not value.passes[item.key] then
						reward(value, item.reward)
						value.passes[item.key] = true
					end
					return true
				end)
				if state then return end
			end
			if attempt < 3 then env.wait(attempt) end
		end
	end

	local function load(player: any)
		if sessions[player.UserId] and sessions[player.UserId].player == player then return end
		if players:GetPlayerByUserId(player.UserId) ~= player then return end
		local session: Session = {
			player = player, busy = false, nextPrompt = 0, nextQuery = {}, granted = {}, cacheOrder = {},
		}
		sessions[player.UserId] = session
		local delay = 1
		while active(session) and not session.state do
			local ok, state = pcall(data.Get, player.UserId)
			if not active(session) then return end
			if ok then
				publish(player.UserId, initialize(state))
				break
			end
			env.log("PlayerData.Get failed", state)
			env.wait(delay)
			delay = math.min(30, delay * 2)
		end
		for _, item in config.GamePasses do
			if not active(session) then return end
			if config.isConfigured(item.passId) and session.state and not session.state.passes[item.key] then
				if ownsPass(session, item.passId, false) then grantPass(session, item) end
			end
		end
	end

	local function validOdds(odds: any): boolean
		if type(odds) ~= "table" then return false end
		local sum = 0
		for key, value in odds do
			if type(key) ~= "string" or type(value) ~= "number" or not (value > 0 and value <= 100) then
				return false
			end
			sum += value
		end
]===]
target.Source = target.Source .. source
target:SetAttribute("GridironMonetizationChunk", 2)
