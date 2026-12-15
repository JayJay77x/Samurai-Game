--!strict
local parent = game:GetService("ReplicatedStorage")
local target = parent:FindFirstChild("MonetizationConfig")
if not target then
	target = Instance.new("ModuleScript")
	target.Name = "MonetizationConfig"
	target.Parent = parent
end
assert(target:IsA("ModuleScript"), "Conflicting MonetizationConfig instance")
target:SetAttribute("GridironMonetizationChunk", 0)
assert(target:GetAttribute("GridironMonetizationChunk") == 0, "Run MonetizationConfig chunks in order")
local source = [===[--!strict
-- ModuleScript in ReplicatedStorage. PlaceId 113912396823399.
-- Replace each 0 with its own Creator Dashboard ID. Do not reuse or rotate live IDs.
local PASS_IDS = table.freeze({
	season1_pass = 0,
	season1_pass_plus = 0,
	double_coins = 0,
	sig_pack_acrobat = 0,
	sig_pack_bruiser = 0,
	celebration_pack_1 = 0,
	position_priority = 0,
	extra_build_slot = 0,
	park_crews = 0,
	jersey_editor = 0,
})
local PRODUCT_IDS = table.freeze({
	coins_starter = 0,
	coins_baller = 0,
	coins_pro = 0,
	coins_legend = 0,
	skill_points_3 = 0,
	skill_points_10 = 0,
	tier_skip_1 = 0,
	tier_skip_5 = 0,
	gear_crate_1 = 0,
	gear_crate_5 = 0,
	streak_shield = 0,
	reset_record = 0,
	starter_bundle = 0,
	gift_season_pass = 0,
})

-- Exact percentages per cosmetic outcome, one table per draw type. Set only
-- once the matching server loot tables and UI disclosures are ready; nil closes sales.
export type CrateOdds = { [string]: number }
local CRATE_ODDS: { normal: CrateOdds?, epicPlus: CrateOdds? } = { normal = nil, epicPlus = nil }
table.freeze(CRATE_ODDS)

export type Reward = {
	read coins: number?, read skillPoints: number?, read tiers: number?, read crates: number?,
	read epicPlusCrates: number?, read streakShields: number?, read resetParkRecord: boolean?,
	read flags: {string}?, read cosmetics: {string}?, read buildSlots: number?, read coinMultiplier: number?,
}
export type PassCategory = "Pass" | "Moves" | "Boost" | "Social"
export type ProductCategory = "Coins" | "Progression" | "Season" | "Crates" | "Park" | "Bundle"
export type GamePassDef = {
	read kind: "pass", read key: string, read passId: number, read name: string, read priceRobux: number,
	read category: PassCategory, read description: string, read reward: Reward,
}
export type DevProductDef = {
	read kind: "product", read key: string, read productId: number, read name: string, read priceRobux: number,
	read category: ProductCategory, read description: string, read grantAmount: number, read reward: Reward,
	read oneTime: boolean?, read paidRandom: boolean?, read needsRecipient: boolean?, read badge: string?,
}
export type Offering = GamePassDef | DevProductDef
type Options = { oneTime: boolean?, paidRandom: boolean?, needsRecipient: boolean?, badge: string? }

local function flags(...: string): {string}
	return table.freeze({...})
end

local function pass(key: string, name: string, price: number, category: PassCategory, description: string, reward: Reward): GamePassDef
	table.freeze(reward)
	local item: GamePassDef = {
		kind = "pass", key = key, passId = (PASS_IDS :: {[string]: number})[key], name = name, priceRobux = price,
		category = category, description = description, reward = reward,
	}
	table.freeze(item)
	return item
end

local function product(key: string, name: string, price: number, category: ProductCategory, description: string, count: number, reward: Reward, options: Options?): DevProductDef
	local opts: Options = options or {}
	table.freeze(reward)
	local item: DevProductDef = {
		kind = "product", key = key, productId = (PRODUCT_IDS :: {[string]: number})[key], name = name, priceRobux = price,
		category = category, description = description, grantAmount = count, reward = reward,
		oneTime = opts.oneTime, paidRandom = opts.paidRandom, needsRecipient = opts.needsRecipient, badge = opts.badge,
	}
	table.freeze(item)
	return item
end

local passes = table.freeze({
	pass("season1_pass", "Season 1 Pro Pass", 499, "Pass", "Unlock the premium reward track for all 25 Season 1 tiers.", { flags = flags("season1_pass") }),
	pass("season1_pass_plus", "Season 1 Pass + 10 Tiers", 799, "Pass", "Unlock the premium track and skip 10 tiers, including Tier 10 Backflip Spike TD.", { flags = flags("season1_pass", "season1_pass_plus"), tiers = 10 }),
	pass("double_coins", "2x Coins Forever", 299, "Boost", "Double Coins from Park matches, Daily Rewards, and Streak-Buster bounties.", { flags = flags("double_coins"), coinMultiplier = 2 }),
	pass("sig_pack_acrobat", "Acrobat Move Pack", 299, "Moves", "Unlock Reverse Hurdle and Back-Arch One-Hand Catch.", { flags = flags("sig_pack_acrobat"), cosmetics = flags("reverse_hurdle", "back_arch_one_hand_catch") }),
	pass("sig_pack_bruiser", "Bruiser Move Pack", 249, "Moves", "Unlock Launching Stiff Arm and Power Truck.", { flags = flags("sig_pack_bruiser"), cosmetics = flags("launching_stiff_arm", "power_truck") }),
	pass("celebration_pack_1", "Viral Celebrations Vol. 1", 199, "Moves", "Unlock Griddy, End-Zone Backflip, and Breakaway Peace Sign.", { flags = flags("celebration_pack_1"), cosmetics = flags("griddy", "end_zone_backflip", "breakaway_peace_sign") }),
	pass("position_priority", "QB / Position Priority", 349, "Boost", "Get priority for your preferred Park 3v3 position.", { flags = flags("position_priority") }),
	pass("extra_build_slot", "Extra MyPLAYER Build Slot", 199, "Boost", "Add two MyPLAYER save slots.", { flags = flags("extra_build_slot"), buildSlots = 2 }),
	pass("park_crews", "Park Crew Founder", 159, "Social", "Create a custom Park Crew with a tag, logo colors, and crew leaderboard.", { flags = flags("park_crews") }),
	pass("jersey_editor", "Custom Jersey & Number", 99, "Social", "Customize your jersey number (0–99), nameplate, and accent colors.", { flags = flags("jersey_editor") }),
})

local products = table.freeze({
	product("coins_starter", "2,500 Coins", 49, "Coins", "Instant 2,500 Coins.", 2500, { coins = 2500 }),
	product("coins_baller", "8,500 Coins", 149, "Coins", "Instant 8,500 Coins.", 8500, { coins = 8500 }),
	product("coins_pro", "25,000 Coins", 399, "Coins", "Instant 25,000 Coins.", 25000, { coins = 25000 }, { badge = "Most Popular" }),
	product("coins_legend", "75,000 Coins", 999, "Coins", "Instant 75,000 Coins.", 75000, { coins = 75000 }, { badge = "Best Value" }),
	product("skill_points_3", "+3 Skill Points", 99, "Progression", "Add 3 MyPLAYER Skill Points.", 3, { skillPoints = 3 }),
	product("skill_points_10", "+10 Skill Points", 279, "Progression", "Add 10 MyPLAYER Skill Points.", 10, { skillPoints = 10 }),
	product("tier_skip_1", "+1 Season Tier", 49, "Season", "Advance 1 Season 1 tier.", 1, { tiers = 1 }),
]===]
target.Source = source
target:SetAttribute("GridironMonetizationChunk", 1)
