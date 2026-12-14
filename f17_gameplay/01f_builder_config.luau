-- f17_gameplay/01f_builder_config.luau (<8KB): installs ReplicatedStorage.Config.BuilderConfig
-- and patches Positions (<25 caps -> 25) + BadgeConfig (4 impossible gates + TE) idempotently.

local RS = game:GetService("ReplicatedStorage")
local cfg = RS:FindFirstChild("Config")
if not (cfg and cfg:IsA("Folder")) then if cfg then cfg:Destroy() end; cfg = Instance.new("Folder"); cfg.Name, cfg.Parent = "Config", RS end

-- Fix Positions.Caps <25 (OL/DL ST=20, K/P Press=20) -> 25
local posMod = cfg:FindFirstChild("Positions")
if posMod and posMod:IsA("ModuleScript") and not string.find(posMod.Source, "[GD_CAP_FLOOR]", 1, true) then
	local s = posMod.Source
	s = string.gsub(s, "KickPower = 20, KickAccuracy = 20, PuntPower = 20, PuntAccuracy = 20", "KickPower = 25, KickAccuracy = 25, PuntPower = 25, PuntAccuracy = 25")
	s = string.gsub(s, "Press = 20", "Press = 25")
	posMod.Source = "-- [GD_CAP_FLOOR]\n" .. s
end

-- Fix 4 impossible BadgeConfig gates + nonexistent TE position
local bdgMod = cfg:FindFirstChild("BadgeConfig")
if bdgMod and bdgMod:IsA("ModuleScript") and not string.find(bdgMod.Source, "[GD_BADGE_GATES]", 1, true) then
	local s = bdgMod.Source
	s = string.gsub(s, 'positions = { "WR", "RB", "TE" }', 'positions = { "WR", "RB" }', 1)
	s = string.gsub(s, "gate = { Catching = 78 }", "gate = { Catching = 70 }", 1)
	s = string.gsub(s, "gate = { Catching = 75 }", "gate = { Catching = 60 }", 1)
	s = string.gsub(s, "gate = { PowerMoves = 80 }", "gate = { PowerMoves = 70 }", 1)
	s = string.gsub(s, "gate = { HitPower = 82 }", "gate = { HitPower = 60 }", 1)
	bdgMod.Source = "-- [GD_BADGE_GATES]\n" .. s
end

local old = cfg:FindFirstChild("BuilderConfig"); if old then old:Destroy() end
local mod = Instance.new("ModuleScript")
mod.Name = "BuilderConfig"
mod.Source = [=[
local C = {
	MIN_ATTR = 25, MAX_ATTR = 99, TARGET_POTENTIAL_OVR = 99, BUDGET_RATIO = 0.60,
	BODY_TYPES = { "Slim", "Athletic", "Muscular", "Heavy" },
}

-- Canonical 4-column + Physicals layout mapped to Positions.AttributeMeta keys
C.Columns = {
	{ id = "Passing", label = "PASSING", attrs = { "ShortAccuracy", "MediumAccuracy", "DeepAccuracy", "ThrowPower", "ThrowOnRun" } },
	{ id = "Receiving", label = "RECEIVING", attrs = { "Catching", "CatchInTraffic", "RouteRunning", "Release" } },
	{ id = "Ball Carrier", label = "BALL CARRIER", attrs = { "Carrying", "ChangeOfDirection", "BreakTackle" } },
	{ id = "Defense", label = "DEFENSE", attrs = { "ManCoverage", "ZoneCoverage", "Press", "Tackling", "BlockShedding", "PowerMoves", "FinesseMoves", "HitPower", "PassBlocking", "RunBlocking" } },
}
C.PhysicalAttrs = { "Speed", "Acceleration", "Agility", "Strength", "Jumping", "Stamina", "Awareness" }

-- Aliases from the 24-attribute creator sheet labels to canonical Positions.AttributeMeta keys
C.Aliases = {
	Accuracy = "ShortAccuracy", ContestedCatch = "CatchInTraffic",
	JukeMove = "ChangeOfDirection", SpinMove = "ChangeOfDirection",
	StiffArm = "BreakTackle", BallSecurity = "Carrying",
	Coverage = "ManCoverage", Swat = "ZoneCoverage", Interception = "ZoneCoverage",
	Balance = "Agility", Vertical = "Jumping",
}

C.BodyMods = {
	Slim = { Speed = 3, Acceleration = 3, Agility = 3, ChangeOfDirection = 2, Strength = -5, BreakTackle = -4, HitPower = -4, PassBlocking = -4, RunBlocking = -4 },
	Athletic = {},
	Muscular = { Strength = 4, BreakTackle = 3, HitPower = 3, Tackling = 2, Press = 2, Speed = -2, Agility = -3, ChangeOfDirection = -2 },
	Heavy = { Strength = 6, PassBlocking = 5, RunBlocking = 5, BlockShedding = 4, PowerMoves = 4, BreakTackle = 3, Speed = -5, Acceleration = -5, Agility = -5, Jumping = -4 },
}

C.BadgeCategory = {
	FieldGeneral = "Passing", PocketPasser = "Passing",
	DeepThreat = "Receiving", RouteTechnician = "Receiving", SureHands = "Receiving", Playmaker = "Receiving",
	EscapeArtist = "Ball Carrier", Bruiser = "Ball Carrier", ElusiveRunner = "Ball Carrier",
	ShutdownDefender = "Defense", BallHawk = "Defense", Lockdown = "Defense", PassRusher = "Defense", RunStopper = "Defense", HitStickSpecialist = "Defense",
}

return C
]=]
mod.Parent = cfg
print("[f17_gameplay 01f] Installed BuilderConfig + patched Positions/BadgeConfig.")
