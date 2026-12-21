--!strict
local parent = game:GetService("ReplicatedStorage")
local target = parent:FindFirstChild("MonetizationConfig")
assert(target and target:IsA("ModuleScript"), "Run the first MonetizationConfig chunk")
assert(target:GetAttribute("GridironMonetizationChunk") == 1, "Run MonetizationConfig chunks in order")
local source = [===[	product("tier_skip_5", "+5 Season Tiers", 199, "Season", "Advance 5 Season 1 tiers.", 5, { tiers = 5 }),
	product("gear_crate_1", "Gridiron Gear Crate (1x)", 79, "Crates", "One cosmetic Gear Crate.", 1, { crates = 1 }, { paidRandom = true }),
	product("gear_crate_5", "Gridiron Gear Crates (5x)", 349, "Crates", "Five cosmetic Gear Crates, including one guaranteed Epic or higher.", 5, { crates = 5, epicPlusCrates = 1 }, { paidRandom = true }),
	product("streak_shield", "Win-Streak Shield", 39, "Park", "Preserve your Park streak after one loss; one use per streak.", 1, { streakShields = 1 }),
	product("reset_record", "Reset Park Record", 75, "Park", "Reset public Park wins and losses; keep OVR, Rep, and gear.", 1, { resetParkRecord = true }),
	product("starter_bundle", "Rookie Kickoff Bundle", 149, "Bundle", "5,000 Coins, 3 Skill Points, and the Neon Visor.", 1, { coins = 5000, skillPoints = 3, cosmetics = flags("neon_visor") }, { oneTime = true }),
	product("gift_season_pass", "Gift Season 1 Pass", 499, "Season", "Give the Season 1 Pro Pass to another player in this server.", 1, { flags = flags("season1_pass") }, { needsRecipient = true }),
})

local function isConfigured(id: number): boolean
	return id > 0 and id < math.huge and id % 1 == 0
end

local keys: {[string]: Offering} = {}
local passIds: {[number]: GamePassDef} = {}
local productIds: {[number]: DevProductDef} = {}
for _, item in passes do
	keys[item.key] = item
	if isConfigured(item.passId) then
		assert(not passIds[item.passId], "Duplicate Gridiron game pass ID: " .. item.passId)
		passIds[item.passId] = item
	else
		assert(item.passId == 0, "Invalid Gridiron game pass ID: " .. item.key)
	end
end
for _, item in products do
	keys[item.key] = item
	if isConfigured(item.productId) then
		assert(not productIds[item.productId], "Duplicate Gridiron developer product ID: " .. item.productId)
		productIds[item.productId] = item
	else
		assert(item.productId == 0, "Invalid Gridiron developer product ID: " .. item.key)
	end
end

return table.freeze({
	GamePasses = passes,
	DevProducts = products,
	Season1 = table.freeze({ maxTier = 25, premiumTrack = "season1_pass", tier10Celebration = "backflip_spike_td" }),
	DoubleCoinSources = table.freeze({ park = true, daily = true, streak_buster = true }),
	CrateOdds = CRATE_ODDS,
	byKey = function(key: string): Offering? return keys[key] end,
	byPassId = function(id: number): GamePassDef? return passIds[id] end,
	byProductId = function(id: number): DevProductDef? return productIds[id] end,
	isConfigured = isConfigured,
	isPlaceholder = function(id: number): boolean return id == 0 end,
})
]===]
target.Source = target.Source .. source
target:SetAttribute("GridironMonetizationChunk", 2)
