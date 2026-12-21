-- Gridiron Park Upgrade — Chunk 03a: Reusable Named Court Builder Module
-- Installs ServerStorage.GridironParkCourtBuilder (tagged GridironPark).

local CollectionService = game:GetService("CollectionService")
local ServerStorage = game:GetService("ServerStorage")
local PARK_TAG = "GridironPark"

local oldMod = ServerStorage:FindFirstChild("GridironParkCourtBuilder")
if oldMod then
	oldMod:Destroy()
end

local mod = Instance.new("ModuleScript")
mod.Name = "GridironParkCourtBuilder"
CollectionService:AddTag(mod, PARK_TAG)
mod.Source = [=[
local CS = game:GetService("CollectionService")
local TAG = "GridironPark"
local V3, CF, RGB, EM = Vector3.new, CFrame.new, Color3.fromRGB, Enum.Material
local M = {}

local function tag(i) CS:AddTag(i, TAG) return i end

local function part(parent, name, size, cf, col, mat, opts)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Anchored = name, size, cf, true
	p.Color, p.Material = col, mat
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if opts then for k, v in pairs(opts) do p[k] = v end end
	p.Parent = parent
	return tag(p)
end

local function box(parent, name, x0, x1, y0, y1, z0, z1, col, mat, opts)
	return part(parent, name, V3(x1 - x0, y1 - y0, z1 - z0),
		CF((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), col, mat, opts)
end

local function topText(p, txt, col, rot, strokeCol)
	local sg = tag(Instance.new("SurfaceGui"))
	sg.Face = Enum.NormalId.Top
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud, sg.LightInfluence = 22, 0.25
	sg.Parent = p
	local l = tag(Instance.new("TextLabel"))
	l.Size, l.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	l.Font, l.TextScaled, l.TextColor3 = Enum.Font.GothamBlack, true, col
	l.TextStrokeTransparency = 0.15
	l.TextStrokeColor3 = strokeCol or RGB(10, 12, 16)
	l.Rotation, l.Text = rot or 0, txt
	l.Parent = sg
end

local function floodlight(parent, name, fx, fz, ax, az)
	local m = tag(Instance.new("Model"))
	m.Name, m.Parent = name, parent
	local st = RGB(38, 42, 48)
	part(m, "Pole", V3(28, 0.85, 0.85), CF(fx, 14, fz) * CFrame.Angles(0, 0, math.rad(90)), st, EM.Metal, { Shape = Enum.PartType.Cylinder })
	local cf = CFrame.lookAt(V3(fx, 28.2, fz), V3(ax, 8, az))
	part(m, "Bar", V3(7.2, 1.0, 0.8), cf, st, EM.Metal)
	local bk = part(m, "LED", V3(6.6, 2.2, 0.35), cf * CF(0, 0.6, -0.55), RGB(255, 248, 232), EM.Neon, { CastShadow = false })
	local sp = tag(Instance.new("SpotLight"))
	sp.Face, sp.Color, sp.Brightness, sp.Range, sp.Angle, sp.Shadows = Enum.NormalId.Front, RGB(255, 240, 214), 3.6, 130, 110, false
	sp.Parent = bk
end

local function fence(parent, name, x0, x1, z0, z1)
	box(parent, name .. "_M", x0, x1, 0.25, 7.2, z0, z1, RGB(28, 32, 38), EM.DiamondPlate, { Transparency = 0.72 })
	box(parent, name .. "_R", x0 - 0.12, x1 + 0.12, 7.1, 7.55, z0 - 0.12, z1 + 0.12, RGB(44, 48, 54), EM.Metal)
end

function M.BuildCourt(courtsFolder, spec)
	local cx, cz = spec.CenterX, spec.CenterZ
	local hw, hd, aw, ad = 146, 46, 158, 56
	local m = tag(Instance.new("Model"))
	m.Name, m.Parent = spec.Id, courtsFolder
	m:SetAttribute("ParkCourt", true)
	m:SetAttribute("CourtName", spec.Name)
	m:SetAttribute("CourtMode", spec.Mode)

	box(m, "Apron", cx - aw, cx + aw, 0, 0.16, cz - ad, cz + ad, RGB(36, 76, 40), EM.Grass)

	local ezW = 32
	local bandW = ((hw - ezW) * 2) / 10
	local ezL = box(m, "EZ_W", cx - hw, cx - hw + ezW, 0.16, 0.24, cz - hd, cz + hd, spec.EndzoneCol, EM.Grass)
	local ezR = box(m, "EZ_E", cx + hw - ezW, cx + hw, 0.16, 0.24, cz - hd, cz + hd, spec.EndzoneCol, EM.Grass)
	topText(ezL, spec.Name, spec.TextCol, 90, spec.StrokeCol)
	topText(ezR, spec.Name, spec.TextCol, -90, spec.StrokeCol)

	for b = 0, 9 do
		local bx0 = (cx - hw + ezW) + b * bandW
		box(m, "Band_" .. b, bx0, bx0 + bandW, 0.16, 0.24, cz - hd, cz + hd, (b % 2 == 0) and spec.TurfA or spec.TurfB, EM.Grass)
	end

	local lo = { CanCollide = false, CastShadow = false }
	if spec.Swirl then
		for i, r in ipairs({ 16, 30, 44 }) do
			part(m, "Swirl_" .. i, V3(0.03, r * 2, r * 2),
				CF(cx, 0.25 + i * 0.004, cz) * CFrame.Angles(0, 0, math.rad(90)),
				(i % 2 == 1) and spec.SwirlCol or spec.TurfA, EM.SmoothPlastic,
				{ Shape = Enum.PartType.Cylinder, Transparency = 0.35, CanCollide = false, CastShadow = false })
		end
	end
	local mid = part(m, "MidGD", V3(0.04, 18, 18), CF(cx, 0.265, cz) * CFrame.Angles(0, 0, math.rad(90)),
		spec.AccentCol, EM.SmoothPlastic, { Shape = Enum.PartType.Cylinder, Transparency = 0.2, CanCollide = false, CastShadow = false })
	topText(mid, "GD\n" .. spec.Mode, RGB(255, 255, 255), 0)

	local wc = RGB(240, 242, 246)
	local y0, y1 = 0.24, 0.285
	box(m, "SideN", cx - hw, cx + hw, y0, y1, cz + hd - 0.7, cz + hd, wc, EM.SmoothPlastic, lo)
	box(m, "SideS", cx - hw, cx + hw, y0, y1, cz - hd, cz - hd + 0.7, wc, EM.SmoothPlastic, lo)
	box(m, "EndW", cx - hw, cx - hw + 0.7, y0, y1, cz - hd, cz + hd, wc, EM.SmoothPlastic, lo)
	box(m, "EndE", cx + hw - 0.7, cx + hw, y0, y1, cz - hd, cz + hd, wc, EM.SmoothPlastic, lo)

	local nums = { "", "10", "20", "30", "40", "50", "40", "30", "20", "10", "" }
	local no = { Transparency = 1, CanCollide = false, CastShadow = false }
	for b = 0, 10 do
		local lx = (cx - hw + ezW) + b * bandW
		box(m, "YL_" .. b, lx - 0.32, lx + 0.32, y0, y1, cz - hd, cz + hd, wc, EM.SmoothPlastic, lo)
		if nums[b + 1] ~= "" then
			topText(box(m, "NS_" .. b, lx - 4, lx + 4, y0, y1, cz - hd + 7, cz - hd + 13, wc, EM.SmoothPlastic, no), nums[b + 1], wc, 0)
			topText(box(m, "NN_" .. b, lx - 4, lx + 4, y0, y1, cz + hd - 13, cz + hd - 7, wc, EM.SmoothPlastic, no), nums[b + 1], wc, 180)
		end
	end

	local gs = (cx < 0) and 1 or -1
	local gx, fx = cx + gs * aw, cx - gs * aw
	fence(m, "FN", cx - aw, cx + aw, cz + ad - 0.3, cz + ad + 0.3)
	fence(m, "FS", cx - aw, cx + aw, cz - ad - 0.3, cz - ad + 0.3)
	fence(m, "FF", fx - 0.3, fx + 0.3, cz - ad, cz + ad)
	fence(m, "FGN", gx - 0.3, gx + 0.3, cz + 12, cz + ad)
	fence(m, "FGS", gx - 0.3, gx + 0.3, cz - ad, cz - 12)

	floodlight(m, "FL_NW", cx - aw + 3, cz + ad - 3, cx, cz)
	floodlight(m, "FL_NE", cx + aw - 3, cz + ad - 3, cx, cz)
	floodlight(m, "FL_SW", cx - aw + 3, cz - ad + 3, cx, cz)
	floodlight(m, "FL_SE", cx + aw - 3, cz - ad + 3, cx, cz)

	local sbZ, st = cz + ad - 3, RGB(32, 36, 42)
	part(m, "SBP1", V3(12, 0.9, 0.9), CF(cx - 7, 6, sbZ) * CFrame.Angles(0, 0, math.rad(90)), st, EM.Metal, { Shape = Enum.PartType.Cylinder })
	part(m, "SBP2", V3(12, 0.9, 0.9), CF(cx + 7, 6, sbZ) * CFrame.Angles(0, 0, math.rad(90)), st, EM.Metal, { Shape = Enum.PartType.Cylinder })
	local sb = box(m, "Scoreboard", cx - 11, cx + 11, 10, 17, sbZ - 0.8, sbZ + 0.8, RGB(16, 18, 24), EM.SmoothPlastic)
	local sbg = tag(Instance.new("SurfaceGui"))
	sbg.Face, sbg.LightInfluence, sbg.Parent = Enum.NormalId.Front, 0, sb
	local sl = tag(Instance.new("TextLabel"))
	sl.Size, sl.BackgroundTransparency, sl.Font, sl.TextScaled, sl.TextColor3 = UDim2.fromScale(1, 1), 1, Enum.Font.GothamBlack, true, spec.AccentCol
	sl.Text = spec.Name .. " (" .. spec.Mode .. ")\nHOME 00  |  Q1  |  00 AWAY"
	sl.Parent = sbg

	local padX = gx - gs * 6
	for idx, pz in ipairs({ cz - 7, cz + 7 }) do
		local pad = box(m, "QueuePad_" .. idx, padX - 3.5, padX + 3.5, 0.16, 0.42, pz - 3.5, pz + 3.5, spec.AccentCol, EM.Neon, { CastShadow = false })
		pad:SetAttribute("ParkCourt", true)
		pad:SetAttribute("CourtName", spec.Name)
		pad:SetAttribute("CourtMode", spec.Mode)
		pad:SetAttribute("TeamSlot", idx)
		local pp = tag(Instance.new("ProximityPrompt"))
		pp.ActionText, pp.ObjectText, pp.MaxActivationDistance, pp.RequiresLineOfSight = "Join " .. spec.Mode, spec.Name, 18, false
		pp.Parent = pad
	end
	return m
end

return M
]=]
mod.Parent = ServerStorage
print("[GridironPark 03a] Installed ServerStorage.GridironParkCourtBuilder.")
