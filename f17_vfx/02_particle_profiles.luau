-- Gridiron VFX: install client-local burst profiles (Studio Edit mode).
if game:GetService("RunService"):IsRunning() then return end
local folder = assert(game:GetService("ReplicatedStorage"):FindFirstChild("GridironVFX"), "Run chunk 01 first")
local source = [==[
local Debris = game:GetService("Debris")
local Run = game:GetService("RunService")
local Tween = game:GetService("TweenService")
local random = Random.new()
local Fx, active = {}, {}
local up = Vector3.yAxis

local function localPart(size, cf, color)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color = "GridironVFXLocal", size, cf, color
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	return p
end

local function cloud(pos, props, count)
	local p = localPart(Vector3.one * 0.1, CFrame.new(pos), Color3.new())
	p.Transparency = 1
	local emitter = Instance.new("ParticleEmitter")
	emitter.Rate, emitter.Enabled = 0, false
	emitter.LightInfluence = 0.7
	for k, v in props do emitter[k] = v end
	emitter.Parent = p
	p.Parent = workspace
	emitter:Emit(count)
	Debris:AddItem(p, emitter.Lifetime.Max + 0.2)
end

local function dust(pos, style, a, b, count, size, speed)
	cloud(pos, {
		Texture = style.dustTexture, Color = ColorSequence.new(a, b),
		Size = NumberSequence.new(size * style.scale, size * 2.5 * style.scale),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(0.2, 0.63),
			NumberSequenceKeypoint.new(1, 1),
		}),
		EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(65, 65),
		Lifetime = NumberRange.new(0.18, 0.42), Speed = NumberRange.new(speed * 0.4, speed),
		Drag = 5, Rotation = NumberRange.new(0, 360),
	}, count)
end

local function chips(pos, style, count, speed, bias, confetti)
	for i = 1, math.min(count, 180 - #active) do
		local angle = random:NextNumber(0, math.pi * 2)
		local blade = i % 3 == 0
		local radial = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local life = if confetti then random:NextNumber(1.2, 2.3) else random:NextNumber(0.16, 0.31)
		local length = random:NextNumber(0.055, 0.12)
		local size = if confetti then Vector3.new(length * 1.8, 0.018, length)
			elseif blade then Vector3.new(0.016, length, 0.024) else Vector3.one * (length * 0.39)
		local color = if confetti then (if blade then style.confetti elseif i % 2 == 0 then style.flash else style.lightConfetti)
			elseif blade then style.blade:Lerp(style.lightBlade, random:NextNumber()) else style.pellet:Lerp(style.lightPellet, random:NextNumber())
		local start = pos + radial * random:NextNumber(0, 0.24)
		local p = localPart(size, CFrame.new(start), color)
		p.Material = if confetti then Enum.Material.SmoothPlastic elseif blade then Enum.Material.Grass else Enum.Material.Rubber
		p.Parent = workspace
		local velocity = bias + (radial * random:NextNumber(0.25, 0.85) + up * random:NextNumber(0.38, 0.88)) * speed
		table.insert(active, {part = p, pos = start, vel = velocity, duration = life, left = life, paper = confetti,
			spin = Vector3.new(random:NextNumber(5, 17), random:NextNumber(-18, 18), random:NextNumber(-15, 15))})
	end
end

Run.RenderStepped:Connect(function(dt)
	for i = #active, 1, -1 do
		local a = active[i]
		a.left -= dt
		if a.left <= 0 then
			a.part:Destroy()
			table.remove(active, i)
		else
			a.vel = a.vel * math.exp(-dt * (if a.paper then 1.1 else 2.5)) - up * dt * (if a.paper then 15 else 44)
			local age = a.duration - a.left
			a.pos += (a.vel + (if a.paper then Vector3.new(math.sin(age * 8), 0, math.cos(age * 6)) * 2 else Vector3.zero)) * dt
			a.part.CFrame = CFrame.new(a.pos) * CFrame.Angles(age * a.spin.X, age * a.spin.Y, age * a.spin.Z)
			a.part.Transparency = math.clamp(1 - a.left / (if a.paper then 0.35 else 0.075), 0, 1)
		end
	end
end)

local function sparks(pos, style, count)
	if count == 0 then return end
	cloud(pos, {
		Texture = style.sparkTexture, Color = ColorSequence.new(style.flash, style.ember),
		Size = NumberSequence.new(0.12 * style.scale, 0.035),
		Transparency = NumberSequence.new(0.12, 1), LightEmission = style.glow,
		Lifetime = NumberRange.new(0.12, 0.25), Speed = NumberRange.new(4, 10),
		Acceleration = Vector3.new(0, -22, 0), SpreadAngle = Vector2.new(55, 55), EmissionDirection = Enum.NormalId.Top,
	}, count)
end

function Fx.cleats(pos, velocity, hard, style)
	chips(pos, style, if hard then 13 else 6, if hard then 11 else 7, -velocity * 0.11, false)
	dust(pos, style, style.pellet, style.blade, if hard then 4 else 2, 0.24, 3)
	sparks(pos, style, if hard then style.sparks else math.floor(style.sparks / 2))
end

function Fx.catch(pos, style)
	dust(pos, style, style.grip, style.lightGrip, 7, 0.15, 5)
	cloud(pos, {
		Texture = style.sparkTexture, Color = ColorSequence.new(style.flash),
		Size = NumberSequence.new(0.64 * style.scale, 0.08), Transparency = NumberSequence.new(0.10, 1),
		Speed = NumberRange.new(0), Lifetime = NumberRange.new(0.085),
		LightEmission = style.glow, LightInfluence = 0.1, ZOffset = 0.12,
	}, 1)
	sparks(pos, style, style.sparks)
end

function Fx.impact(pos, normal, turf, style)
	if turf then chips(pos, style, 27, 14, Vector3.zero, false) end
	dust(pos, style, style.pellet, style.lightPellet, 11, 0.52, 9)
	sparks(pos, style, style.sparks * 2)
	local plane = CFrame.lookAt(pos + normal * 0.10, pos + normal * 0.10 + normal)
	for i = 1, 16 do
		local ray = plane * CFrame.Angles(0, 0, i * math.pi / 8)
		local p = localPart(Vector3.new(0.5, 0.045, 0.045), ray * CFrame.new(0, 1.2, 0), style.ring)
		p.Transparency = style.ringAlpha
		p.Parent = workspace
		Tween:Create(p, TweenInfo.new(0.23, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ CFrame = ray * CFrame.new(0, 4.1 * style.scale, 0), Size = Vector3.new(1.46, 0.045, 0.045), Transparency = 1 }):Play()
		Debris:AddItem(p, 0.25)
	end
end

function Fx.pyro(pos, style)
	local flash = localPart(Vector3.one * 0.1, CFrame.new(pos + up), style.flash)
	flash.Transparency = 1
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = style.flash, 15, 1.65 * style.scale
	light.Parent, flash.Parent = flash, workspace
	Tween:Create(light, TweenInfo.new(0.22), {Brightness = 0}):Play()
	Debris:AddItem(flash, 0.25)
	cloud(pos, {
		Texture = style.sparkTexture, Color = ColorSequence.new(style.flash, style.ember),
		Size = NumberSequence.new(0.19, 0.05), Transparency = NumberSequence.new(0.05, 1),
		Lifetime = NumberRange.new(0.27, 0.52), Speed = NumberRange.new(23, 44),
		SpreadAngle = Vector2.new(17, 17), EmissionDirection = Enum.NormalId.Top,
		Acceleration = Vector3.new(0, -44, 0), Drag = 2, LightEmission = math.max(0.65, style.glow),
		Orientation = Enum.ParticleOrientation.VelocityParallel, Squash = NumberSequence.new(-0.55),
	}, 29 + style.sparks)
	dust(pos, style, style.smoke, style.lightSmoke, 13, 0.78, 12)
	chips(pos + up * 3, style, 22, 19, up * 5, true)
end

return Fx
]==]

local old = folder:FindFirstChild("ParticleProfiles")
if old then
	assert(old:GetAttribute("GridironVFXOwned"), "ParticleProfiles path is already in use")
	old:Destroy()
end
local module = Instance.new("ModuleScript")
module.Name, module.Source = "ParticleProfiles", source
module:SetAttribute("GridironVFXOwned", true)
module.Parent = folder
print("[GridironVFX] Particle profiles installed.")
