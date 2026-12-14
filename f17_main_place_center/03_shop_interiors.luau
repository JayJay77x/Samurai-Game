-- Studio command bar, edit mode. Furnish all three shops and add navigation prompts.
local plaza = assert(workspace:FindFirstChild("Map"), "Run chunk 01"):FindFirstChild("MainPlaceCenter")
local shops = assert(plaza and plaza:FindFirstChild("Storefronts"), "Run chunk 02")
local B = require(assert(game:GetService("ServerStorage"):FindFirstChild("GridironPlazaBuilder"), "Run chunk 01"))
local rgb, mat = Color3.fromRGB, Enum.Material
local alloy, wood, ivory = rgb(67, 72, 73), rgb(107, 76, 51), rgb(234, 223, 200)
local function room(id, cx)
	local out = B.section(assert(shops:FindFirstChild(id), "Run chunk 02"), "Interior")
	local function part(name, x, y, z, sx, sy, sz, color, material, solid, angles)
		return B.part(out, name, Vector3.new(sx, sy, sz),
			CFrame.new(cx+x, B.floor+y, z) * (angles or CFrame.identity), color, material, solid == true)
	end
	return out, part
end

local function label(part, title)
	B.sign(part, Enum.NormalId.Back, title, ivory)
end

local function prompt(p, route, title)
	local pp = B.new(p, "ProximityPrompt", "PlazaShopPrompt")
	pp.ActionText, pp.ObjectText = "Open " .. (route == "MyPlayerLook" and "Look" or route), title
	pp.MaxActivationDistance = 8
	pp:SetAttribute("PlazaDestination", route)
end

do
	local _, p = room("GDProShop", -56)
	local red, blue = rgb(142, 50, 42), rgb(48, 77, 111)
	local ball = Enum.PartType.Ball
	for _, x in ipairs({-12, 0, 12}) do
		local heading = if x < 0 then "JERSEYS" elseif x == 0 then "HELMETS" else "CLEATS"
		label(p("RackTitle", x, 9.3, 145.4, 9.9, 1.35, 0.4, B.ink, mat.Metal), heading)
		p(heading .. "Rack", x, 0.55, 147.6, 10, 1.1, 5.2, wood, mat.Wood, true)
		p("RackBack", x, 4.9, 145.25, 9.95, 7.6, 0.44, alloy, mat.Metal, true)
		p("DisplayShelf", x, 4.1, 147.4, 9.9, 0.32, 4.9, wood, mat.Wood)
		for i = -1, 1 do
			local dx, tone = x+i*2.95, if i == -1 then red elseif i == 0 then ivory else blue
			if x < 0 then
				local chest = p("Jersey", dx, 6.05, 147.6, 1.65, 2.5, 0.42, tone, mat.Fabric)
				B.sign(chest, Enum.NormalId.Back, tostring(24+i*6), if i == 0 then B.ink else ivory)
				for _, s in ipairs({-1, 1}) do
					p("Sleeve", dx+s*0.98, 6.65, 147.6, 0.65, 0.92, 0.42, tone, mat.Fabric, false,
						CFrame.Angles(0, 0, s*0.4))
				end
			elseif x == 0 then
				p("HelmetShell", dx, 5.35, 147.4, 2.25, 2.14, 2.48, tone, mat.SmoothPlastic).Shape = ball
				p("HelmetMask", dx, 4.95, 148.25, 1.95, 0.63, 1.4, B.ink, mat.Metal)
				p("FaceguardBar", dx, 4.98, 149, 1.96, 0.12, 0.12, alloy, mat.Metal)
			else
				for _, s in ipairs({-1, 1}) do
					p("CleatUpper", dx+s*0.54, 4.65, 147.7, 0.91, 0.61, 2.15, tone, mat.SmoothPlastic).Shape = ball
					p("CleatSole", dx+s*0.54, 4.4, 147.7, 0.78, 0.18, 1.9, B.ink, mat.Rubber)
					for z = 147, 148.4, 0.68 do
						p("CleatStud", dx+s*0.54, 4.27, z, 0.4, 0.15, 0.21, alloy, mat.Metal)
					end
				end
			end
		end
	end
	label(p("ServiceCounter", 11, 1.8, 170, 9, 3.6, 3.7, wood, mat.Wood, true), "GD  /  OUTFIT DESK")
	prompt(p("ServiceMarker", 11, 3.85, 171.7, 3, 0.22, 0.34, B.warm, mat.Neon), "Store", "GD Pro Shop")
end

do
	local _, p = room("BarberAndLookStudio", 0)
	local leather, mirror = rgb(106, 45, 37), rgb(176, 183, 182)
	for _, x in ipairs({-12, 0, 12}) do
		p("Vanity", x, 1.45, 146.9, 9.5, 2.9, 4.1, wood, mat.Wood, true)
		p("MirrorFrame", x, 6.35, 144.15, 8.4, 6.25, 0.38, B.ink, mat.Metal)
		local glass = p("Mirror", x, 6.35, 144.36, 7.85, 5.65, 0.14, mirror, mat.Glass)
		glass.Reflectance = 0.5
		for _, s in ipairs({-1, 1}) do
			local light = p("MirrorLight", x+s*4.5, 6.4, 144.45, 0.26, 5.5, 0.26, B.warm, mat.Neon)
			B.light(light, "VanityLight", Enum.NormalId.Back, 11, 1.35, 100)
			p("ChairArm", x+s*1.45, 3.2, 153.5, 0.35, 0.25, 2.1, alloy, mat.Metal)
		end
		p("ChairPlinth", x, 0.22, 153.8, 0.44, 3.35, 3.35, alloy, mat.Metal, true,
			CFrame.Angles(0, 0, math.pi/2)).Shape = Enum.PartType.Cylinder
		p("ChairStem", x, 1.23, 153.8, 0.66, 1.6, 0.66, alloy, mat.Metal)
		p("ChairSeat", x, 2.3, 153.8, 2.95, 0.57, 2.5, leather, mat.Leather, true)
		p("ChairBack", x, 3.55, 155.01, 2.95, 2.48, 0.55, leather, mat.Leather, true)
		p("Footrest", x, 0.9, 152.05, 2.3, 0.24, 0.85, alloy, mat.Metal)
	end
	label(p("CheckIn", -11, 1.7, 170, 8.8, 3.4, 3.65, wood, mat.Wood, true), "STUDIO  /  CHECK IN")
	prompt(p("ServiceMarker", -11, 3.65, 171.7, 3, 0.22, 0.34, B.warm, mat.Neon),
		"MyPlayerLook", "Barber & Look Studio")
end

do
	local out, p = room("GearAndBallVault", 56)
	for idx, x in ipairs({-11, 0, 11}) do
		local color = ({rgb(202, 140, 70), rgb(239, 197, 124), rgb(170, 186, 138)})[idx]
		local title = ({"01  /  LEATHER", "02  /  GOLD SERIES", "03  /  COMBINE"})[idx]
		local y, z = 3.45, 153
		p("VaultPedestal", x, 1.55, z, 5.9, 3.1, 5.9, B.ink, mat.Slate, true)
		label(p("SpecPlate", x, 2.24, z+2.98, 5.2, 0.74, 0.12, alloy, mat.Metal), title)
		local lens = p("PedestalLens", x, 3.16, z, 5.5, 0.12, 5.5, B.warm, mat.Neon)
		B.light(lens, "ShowcaseUplight", Enum.NormalId.Top, 8, 1.1, 85)
		p("BallCradle", x, y, z, 1.9, 0.52, 1.05, alloy, mat.Metal)
		p("DisplayFootball", x, 4.46, z, 3.32, 1.62, 1.67, color, mat.Leather).Shape = Enum.PartType.Ball
		p("FootballSeam", x, 5.24, z, 1.19, 0.08, 0.13, ivory, mat.Fabric)
		for i = -2, 2 do
			p("FootballLace", x+i*0.19, 5.26-math.abs(i)*0.034, z, 0.075, 0.09, 0.36, ivory, mat.Fabric)
		end
		if idx > 1 then
			local effect = B.new(lens, "ParticleEmitter", "VFXShowcase")
			effect.Color, effect.LightEmission = ColorSequence.new(color), 0.55
			effect.Rate, effect.Lifetime, effect.Speed = 5, NumberRange.new(0.65, 1.05), NumberRange.new(0.8, 1.3)
			effect.Size, effect.Transparency = NumberSequence.new(0.12, 0), NumberSequence.new(0.3, 1)
		end
	end
	label(p("LockerCounter", 11, 1.7, 170, 8.9, 3.4, 3.7, alloy, mat.Metal, true), "VAULT  /  LOCKER")
	prompt(p("ServiceMarker", 11, 3.65, 171.7, 3, 0.22, 0.34, B.warm, mat.Neon), "Locker", "Gear & Ball Vault")
end
print("[Main Place Center] Furnished Pro Shop, Barber & Look Studio and Gear & Ball Vault")
