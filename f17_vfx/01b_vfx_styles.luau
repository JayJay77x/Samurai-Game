-- Gridiron VFX: install the shared style registry after chunk 01 (Studio Edit mode).
if game:GetService("RunService"):IsRunning() then return end
local folder = assert(game:GetService("ReplicatedStorage"):FindFirstChild("GridironVFX"), "Run chunk 01 first")
local source = [==[
local Players = game:GetService("Players")
local Styles = {
	Default = "RealisticTurf",
	Order = {"RealisticTurf", "NightParkGold", "EmeraldVolt"},
	Attribute = "EquippedVFX",
}
local c = Color3.fromRGB
local default = {
	label = "Realistic Turf", accent = c(225, 211, 180),
	pellet = c(24, 25, 21), lightPellet = c(55, 53, 43), blade = c(29, 45, 25), lightBlade = c(61, 77, 41),
	grip = c(112, 98, 78), lightGrip = c(161, 143, 120), ring = c(173, 157, 129), ringAlpha = 0.48,
	flash = c(255, 228, 172), ember = c(218, 135, 57), glow = 0.45,
	smoke = c(183, 170, 147), lightSmoke = c(119, 115, 110),
	confetti = c(155, 38, 30), lightConfetti = c(221, 222, 214),
	trailHead = c(219, 213, 197), trailTail = c(166, 177, 174), trailAlpha = 0.76, trailLife = 0.17,
	dustTexture = "rbxasset://textures/particles/smoke_main.dds",
	sparkTexture = "rbxasset://textures/particles/sparkles_main.dds",
	sparks = 0, scale = 1,
}
local function variant(changes)
	local profile = table.clone(default)
	for k, v in changes do profile[k] = v end
	return profile
end
local profiles = {
	RealisticTurf = default,
	NightParkGold = variant({
		label = "Night Park Gold", accent = c(255, 192, 88),
		pellet = c(52, 36, 23), lightPellet = c(120, 83, 42), blade = c(117, 66, 23), lightBlade = c(207, 147, 54),
		grip = c(148, 87, 40), lightGrip = c(243, 166, 78), ring = c(247, 167, 64), ringAlpha = 0.32,
		flash = c(255, 215, 122), ember = c(222, 116, 38), glow = 0.73,
		smoke = c(190, 139, 78), lightSmoke = c(98, 62, 37),
		confetti = c(183, 92, 34), lightConfetti = c(255, 233, 167),
		trailHead = c(255, 210, 106), trailTail = c(187, 93, 33), trailAlpha = 0.52, trailLife = 0.21,
		sparks = 5, scale = 1.15,
	}),
	EmeraldVolt = variant({
		label = "Emerald Volt", accent = c(104, 248, 167),
		pellet = c(17, 45, 34), lightPellet = c(37, 111, 64), blade = c(44, 154, 93), lightBlade = c(127, 239, 167),
		grip = c(38, 126, 86), lightGrip = c(107, 237, 168), ring = c(91, 251, 156), ringAlpha = 0.24,
		flash = c(178, 255, 207), ember = c(38, 214, 123), glow = 0.85,
		smoke = c(86, 179, 123), lightSmoke = c(31, 85, 66),
		confetti = c(12, 144, 86), lightConfetti = c(194, 255, 218),
		trailHead = c(137, 255, 191), trailTail = c(26, 173, 105), trailAlpha = 0.40, trailLife = 0.25,
		sparks = 8, scale = 1.3,
	}),
}
function Styles.valid(value)
	return type(value) == "string" and profiles[value] ~= nil
end
function Styles.resolve(value)
	return if Styles.valid(value) then profiles[value] else default
end
function Styles.forPlayer(player)
	return Styles.resolve(player and player:GetAttribute(Styles.Attribute))
end
function Styles.forCharacter(character)
	local player = character and Players:GetPlayerFromCharacter(character)
	return Styles.forPlayer(player or Styles.solo())
end
function Styles.solo()
	local players = Players:GetPlayers()
	return if #players == 1 then players[1] else nil
end
function Styles.carrier()
	local name = workspace:GetAttribute("BallCarrier")
	if type(name) == "string" then
		local player = Players:FindFirstChild(name)
		if player and player:IsA("Player") then return player end
	end
	return Styles.solo()
end
function Styles.trail(trail, profile)
	trail.Lifetime = profile.trailLife
	trail.Color = ColorSequence.new(profile.trailHead, profile.trailTail)
	trail.LightEmission = if profile == default then 0 else profile.glow
	trail.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, profile.trailAlpha),
		NumberSequenceKeypoint.new(0.35, (profile.trailAlpha + 1.02) / 2), NumberSequenceKeypoint.new(1, 1)})
end
return Styles
]==]

local old = folder:FindFirstChild("StyleProfiles")
if old then
	assert(old:GetAttribute("GridironVFXOwned"), "StyleProfiles path is already in use")
	old:Destroy()
end
local module = Instance.new("ModuleScript")
module.Name, module.Source = "StyleProfiles", source
module:SetAttribute("GridironVFXOwned", true)
module.Parent = folder
print("[GridironVFX] Style profiles installed.")
