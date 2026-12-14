--!strict
local parent = game:GetService("ServerScriptService")
local target = parent:FindFirstChild("MonetizationServer")
if not target then
	target = Instance.new("ModuleScript")
	target.Name = "MonetizationServer"
	target.Parent = parent
end
assert(target:IsA("ModuleScript"), "Conflicting MonetizationServer instance")
target:SetAttribute("GridironMonetizationChunk", 0)
assert(target:GetAttribute("GridironMonetizationChunk") == 0, "Run MonetizationServer chunks in order")
local source = [===[--!strict
-- ModuleScript in ServerScriptService; call require(MonetizationServer).Start() once.
-- ReplicatedStorage.Monetization UI API (keys are strings from MonetizationConfig):
--   GetCatalog:InvokeServer() -> {ok, gamePasses, devProducts, crateOdds}
--   GetEntitlements:InvokeServer() -> {ok, state?} or {ok=false, reason}
--   PromptPurchase:FireServer(key, recipientUserId?) -- recipient only for gifts
--   PurchaseStatus.OnClientEvent(key, status) -- prompted or rejection reason
--   EntitlementsUpdated.OnClientEvent(state) -- full public snapshot
-- A prompt close is not fulfillment. Render from the snapshot, never grant from UI.
-- For timed shop offers/record-reset confirmation use the corresponding Park UI.
-- Gift/starter/crate SKUs should only be sold in experience, not on the Roblox Store.
-- Do not replace ProcessReceipt elsewhere or remove old live product IDs.
--
-- Optional integration: ServerScriptService.MonetizationPlayerData ModuleScript
-- can supply Get(userId) and Update(userId, transform). Both may yield/throw.
-- Update must atomically persist reward + receipt on the same profile key, retry
-- pure non-yielding transforms on conflict, and return the committed profile (nil
-- on cancellation), not just queue a save. Preserve its other profile fields.
-- If Get/Update cannot access authoritative data, throw so Roblox can retry.
-- The default uses a standalone DataStore; wire gameplay to the Start() API
-- or install this adapter before sales so rewards affect the live game profile.
-- Keep receipt IDs permanently. Monitor profile size (4 MB Roblox key limit).

type Dict<T> = {[string]: T}
type ReceiptEntry = { productId: number, done: boolean, recipientId: number? }
type Gift = { token: string, recipientId: number, purchaseId: string? }
type State = {
	revision: number, coins: number, skillPoints: number, seasonTier: number,
	crates: number, epicPlusCrates: number, streakShields: number, shieldedStreaks: Dict<boolean>,
	parkWins: number, parkLosses: number, parkGamesPlayed: number, buildSlots: number,
	coinMultiplier: number, flags: Dict<boolean>, cosmetics: Dict<boolean>,
	passes: Dict<boolean>, oneTime: Dict<boolean>, receipts: Dict<ReceiptEntry>, pendingGift: Gift?,
	pendingStarter: string?,
}
type Adapter = {
	Get: (number) -> State?,
	Update: (number, (State?) -> State?) -> State?,
}
type Session = {
	player: any, state: State?, busy: boolean, nextPrompt: number, nextQuery: Dict<number>,
	prompt: { kind: string, id: number, reservation: { kind: "gift" | "starter", token: string }? }?,
	granted: Dict<number>, cacheOrder: {string},
}

local function initialize(raw: State?): State
	local state = (raw or {}) :: State
	state.revision = state.revision or 0
	state.coins = state.coins or 0
	state.skillPoints = state.skillPoints or 0
	state.seasonTier = state.seasonTier or 0
	state.crates = state.crates or 0
	state.epicPlusCrates = state.epicPlusCrates or 0
	state.streakShields = state.streakShields or 0
	state.shieldedStreaks = state.shieldedStreaks or {}
	state.parkWins = state.parkWins or 0
	state.parkLosses = state.parkLosses or 0
	state.parkGamesPlayed = state.parkGamesPlayed or 0
	state.buildSlots = state.buildSlots or 0
	state.coinMultiplier = state.coinMultiplier or 1
	state.flags = state.flags or {}
	state.cosmetics = state.cosmetics or {}
	state.passes = state.passes or {}
	state.oneTime = state.oneTime or {}
	state.receipts = state.receipts or {}
	return state
end

local function snapshot(state: State)
	return {
		coins = state.coins, skillPoints = state.skillPoints, seasonTier = state.seasonTier,
		crates = state.crates, epicPlusCrates = state.epicPlusCrates, streakShields = state.streakShields,
		parkWins = state.parkWins, parkLosses = state.parkLosses, parkGamesPlayed = state.parkGamesPlayed,
		buildSlots = state.buildSlots, coinMultiplier = state.coinMultiplier,
		flags = table.clone(state.flags), cosmetics = table.clone(state.cosmetics),
		ownedGamePasses = table.clone(state.passes), oneTimePurchases = table.clone(state.oneTime),
	}
end

type QueryFailure = { ok: false, reason: string }
type CatalogResult = QueryFailure | { ok: true, gamePasses: any, devProducts: any, crateOdds: any }
type EntitlementsResult = QueryFailure | { ok: true, state: typeof(snapshot(nil :: any)) }

local function start(config: any, env: any)
	local data: Adapter = env.data
	local market, players, policy, remotes = env.market, env.players, env.policy, env.remotes
	local granted, pending = env.granted, env.pending
	local sessions: {[number]: Session} = {}

	local function active(session: Session): boolean
		local player = session.player
		return sessions[player.UserId] == session and players:GetPlayerByUserId(player.UserId) == player
	end

	local function publish(userId: number, state: State)
		local session = sessions[userId]
		if session and active(session) and (not session.state or state.revision >= session.state.revision) then
			session.state = state
			local ok, err = pcall(remotes.EntitlementsUpdated.FireClient, remotes.EntitlementsUpdated, session.player, snapshot(state))
			if not ok then env.log("EntitlementsUpdated failed", err) end
		end
	end

	-- Transforms can be replayed by UpdateAsync. No side effects inside them.
	local function update(userId: number, transform: (State) -> boolean): State?
		local ok, state = pcall(data.Update, userId, function(raw: State?): State?
			local value = initialize(raw)
			if not transform(value) then return nil end
			value.revision += 1
			return value
		end)
		if not ok then
			env.log("PlayerData.Update failed", state)
			return nil
		end
		if state then publish(userId, state) end
		return state
	end

	local function reward(state: State, rules: any)
		state.coins += rules.coins or 0 -- Paid Coins are never multiplied.
		state.skillPoints += rules.skillPoints or 0
		state.seasonTier = math.min(config.Season1.maxTier, state.seasonTier + (rules.tiers or 0))
		state.crates += rules.crates or 0
		state.epicPlusCrates += rules.epicPlusCrates or 0
		state.streakShields += rules.streakShields or 0
		state.buildSlots += rules.buildSlots or 0
		state.coinMultiplier = math.max(state.coinMultiplier, rules.coinMultiplier or 1)
]===]
target.Source = source
target:SetAttribute("GridironMonetizationChunk", 1)
