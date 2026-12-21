--!strict
local parent = game:GetService("ServerScriptService")
local target = parent:FindFirstChild("MonetizationServer")
assert(target and target:IsA("ModuleScript"), "Run the first MonetizationServer chunk")
assert(target:GetAttribute("GridironMonetizationChunk") == 2, "Run MonetizationServer chunks in order")
local source = [===[		return math.abs(sum - 100) < 0.000001
	end

	local function clearReservation(userId: number, kind: "gift" | "starter", token: string)
		update(userId, function(state)
			if kind == "gift" then
				local gift = state.pendingGift
				if not gift or gift.token ~= token or gift.purchaseId then return false end
				state.pendingGift = nil
			else
				if state.pendingStarter ~= token then return false end
				state.pendingStarter = nil
			end
			return true
		end)
	end

	local function prompt(session: Session, item: any, recipientId: any): string
		local player = session.player
		local state = session.state
		if not state then return "data_not_ready" end
		if item.kind == "pass" then
			if not config.isConfigured(item.passId) then return "placeholder_id" end
			if recipientId ~= nil then return "unexpected_recipient" end
			if state.passes[item.key] or (item.key == "season1_pass" and state.flags.season1_pass) then
				return "already_owned"
			end
			local own = ownsPass(session, item.passId, false)
			if own == nil then return "ownership_unavailable" end
			if own then
				grantPass(session, item)
				return "already_owned"
			end
			if not active(session) then return "player_left" end
			session.prompt = { kind = "pass", id = item.passId }
			local ok, err = pcall(market.PromptGamePassPurchase, market, player, item.passId)
			if ok then return "prompted" end
			session.prompt = nil
			env.log("PromptGamePassPurchase failed", err)
			return "prompt_unavailable"
		end

		if not config.isConfigured(item.productId) then return "placeholder_id" end
		if item.oneTime and state.oneTime[item.key] then return "already_purchased" end
		if item.key == "starter_bundle" and state.parkGamesPlayed < 1 then return "play_first_park_game" end
		if item.paidRandom then
			local odds = config.CrateOdds
			if not validOdds(odds.normal) or ((item.reward.epicPlusCrates or 0) > 0 and not validOdds(odds.epicPlus)) then
				return "crate_odds_unavailable"
			end
			local ok, info = pcall(policy.GetPolicyInfoForPlayerAsync, policy, player)
			if not ok or type(info) ~= "table" or info.ArePaidRandomItemsRestricted ~= false then
				return "paid_random_unavailable"
			end
		end
		local reservation: { kind: "gift" | "starter", token: string }? = nil
		if item.needsRecipient then
			if type(recipientId) ~= "number" or not config.isConfigured(recipientId) or recipientId == player.UserId then
				return "invalid_recipient"
			end
			local recipient = sessions[recipientId]
			if not recipient or not active(recipient) or not recipient.state then return "recipient_unavailable" end
			if recipient.state.flags.season1_pass then return "recipient_already_owns_pass" end
			for _, key in {"season1_pass", "season1_pass_plus"} do
				local pass = config.byKey(key)
				if pass and config.isConfigured(pass.passId) then
					local own = ownsPass(recipient, pass.passId, false)
					if own == nil then return "recipient_unavailable" end
					if own then return "recipient_already_owns_pass" end
				end
			end
			if not active(session) or not active(recipient) then return "recipient_unavailable" end
			if session.state and session.state.pendingGift then return "gift_pending" end
			local giftToken: string = env.newToken()
			local reserved = update(player.UserId, function(value)
				if not active(session) or not active(recipient) or value.pendingGift then return false end
				value.pendingGift = { token = giftToken, recipientId = recipientId }
				return true
			end)
			if not reserved then return "gift_unavailable" end
			reservation = { kind = "gift", token = giftToken }
			if not active(recipient) then
				clearReservation(player.UserId, "gift", giftToken)
				return "recipient_unavailable"
			end
		elseif recipientId ~= nil then
			return "unexpected_recipient"
		elseif item.key == "starter_bundle" then
			if state.pendingStarter then return "purchase_pending" end
			local token: string = env.newToken()
			local reserved = update(player.UserId, function(value)
				if not active(session) or value.oneTime[item.key] or value.pendingStarter or value.parkGamesPlayed < 1 then
					return false
				end
				value.pendingStarter = token
				return true
			end)
			if not reserved then return "purchase_unavailable" end
			reservation = { kind = "starter", token = token }
		end
		if not active(session) then
			if reservation then clearReservation(player.UserId, reservation.kind, reservation.token) end
			return "player_left"
		end
		session.prompt = { kind = "product", id = item.productId, reservation = reservation }
		local ok, err = pcall(market.PromptProductPurchase, market, player, item.productId)
		if ok then return "prompted" end
		session.prompt = nil
		if reservation then clearReservation(player.UserId, reservation.kind, reservation.token) end
		env.log("PromptProductPurchase failed", err)
		return "prompt_unavailable"
	end

	local function getSession(player: any): Session?
		local session = sessions[player.UserId]
		return if session and session.player == player and active(session) then session else nil
	end

	local function canQuery(player: any, name: string): boolean
		local session = getSession(player)
		local now = env.clock()
		if not session or now < (session.nextQuery[name] or 0) then return false end
		session.nextQuery[name] = now + 0.5
		return true
	end

	remotes.GetCatalog.OnServerInvoke = function(player: any): CatalogResult
		if not canQuery(player, "catalog") then return { ok = false, reason = "query_unavailable" } end
		return { ok = true, gamePasses = config.GamePasses, devProducts = config.DevProducts, crateOdds = config.CrateOdds }
	end
	remotes.GetEntitlements.OnServerInvoke = function(player: any): EntitlementsResult
		if not canQuery(player, "entitlements") then return { ok = false, reason = "query_unavailable" } end
		local session = getSession(player)
		if not session or not session.state then return { ok = false, reason = "data_not_ready" } end
		return { ok = true, state = snapshot(session.state) }
	end

	remotes.PromptPurchase.OnServerEvent:Connect(function(player: any, key: any, recipientId: any)
		local session = getSession(player)
		local now = env.clock()
		if not session or now < session.nextPrompt then return end
		session.nextPrompt = now + 2
]===]
target.Source = target.Source .. source
target:SetAttribute("GridironMonetizationChunk", 3)
