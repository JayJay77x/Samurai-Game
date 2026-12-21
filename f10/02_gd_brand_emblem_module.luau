-- Chunk 02: Install Clean GD Brand Emblem Module (Zero Blocky Parts, ViewportFrame-Safe)
-- Run in Roblox Studio Edit mode via run_code (self-contained, idempotent, < 8 KB)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local root = ReplicatedStorage:FindFirstChild("GridironCosmetics")
if not root then
	root = Instance.new("Folder")
	root.Name = "GridironCosmetics"
	root.Parent = ReplicatedStorage
end

local detailsSource = [[
local OutfitDetails = {}

function OutfitDetails.ClearTextures(part: BasePart)
	for _, c in ipairs(part:GetChildren()) do
		if c:IsA("Texture") and c.Name == "GridironFabricTex" then
			c:Destroy()
		elseif c:IsA("SurfaceGui") and (c.Name == "GDChestWordmark" or string.find(c.Name, "Gridiron", 1, true)) then
			c:Destroy()
		end
	end
end

-- No-op kept for API compatibility; MeshParts use clean PBR Fabric/SmoothPlastic without tiled stud overlays
function OutfitDetails.ApplyFabricTex(_part: BasePart, _tint: Color3, _texId: string, _tile: number, _trans: number)
end

local function flushStroke(parent: Instance, host: BasePart, name: string, w: number, h: number, depth: number, offset: CFrame, color: Color3): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Size = Vector3.new(w, h, depth)
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Massless = true
	p.Anchored = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CFrame = host.CFrame * offset
	p.Parent = parent

	local wc = Instance.new("WeldConstraint")
	wc.Part0 = host
	wc.Part1 = p
	wc.Parent = p
	return p
end

-- Builds a crisp, ultra-thin (0.014 stud) flush "GD" monogram on the upper-left chest
-- (viewer's right when facing the character: -X in UpperTorso local space; front face = -Z).
-- Renders razor-sharp in BOTH ViewportFrames and live Workspace gameplay with zero bulky blocks.
local function buildGDMonogram(folder: Instance, ut: BasePart, logoColor: Color3, accentColor: Color3, centerX: number, centerY: number, scale: number)
	local sz = ut.Size.Z
	-- Embed back half into curved R15 chest so front sits only ~0.008 studs proud (zero air gap, zero bulky block)
	local d = 0.024
	local zFront = -(sz * 0.5 - 0.004)
	local t = 0.026 * scale
	local lh = 0.165 * scale
	local lw = 0.115 * scale
	local halfH = lh * 0.5
	local halfW = lw * 0.5

	-- Viewer's left is +X, viewer's right is -X when viewing front (-Z) face
	local gX = centerX + lw * 0.62
	local dX = centerX - lw * 0.62

	-- Letter "G" (left of pair, at gX)
	flushStroke(folder, ut, "GD_G_Top", lw, t, d, CFrame.new(gX, centerY + halfH - t * 0.5, zFront), logoColor)
	flushStroke(folder, ut, "GD_G_Bot", lw, t, d, CFrame.new(gX, centerY - halfH + t * 0.5, zFront), logoColor)
	flushStroke(folder, ut, "GD_G_Spine", t, lh, d, CFrame.new(gX + halfW - t * 0.5, centerY, zFront), logoColor)
	flushStroke(folder, ut, "GD_G_RightLow", t, lh * 0.48, d, CFrame.new(gX - halfW + t * 0.5, centerY - halfH * 0.52, zFront), logoColor)
	flushStroke(folder, ut, "GD_G_Hook", lw * 0.52, t, d, CFrame.new(gX - lw * 0.24, centerY - t * 0.15, zFront), logoColor)

	-- Letter "D" (right of pair, at dX)
	flushStroke(folder, ut, "GD_D_Spine", t, lh, d, CFrame.new(dX + halfW - t * 0.5, centerY, zFront), logoColor)
	flushStroke(folder, ut, "GD_D_Top", lw * 0.78, t, d, CFrame.new(dX + lw * 0.11, centerY + halfH - t * 0.5, zFront), logoColor)
	flushStroke(folder, ut, "GD_D_Bot", lw * 0.78, t, d, CFrame.new(dX + lw * 0.11, centerY - halfH + t * 0.5, zFront), logoColor)
	flushStroke(folder, ut, "GD_D_Outer", t, lh * 0.68, d, CFrame.new(dX - halfW + t * 0.5, centerY, zFront), logoColor)
	flushStroke(folder, ut, "GD_D_TopCorner", t * 1.15, t * 1.15, d, CFrame.new(dX - halfW + t * 0.9, centerY + halfH - t * 1.15, zFront), logoColor)
	flushStroke(folder, ut, "GD_D_BotCorner", t * 1.15, t * 1.15, d, CFrame.new(dX - halfW + t * 0.9, centerY - halfH + t * 1.15, zFront), logoColor)

	-- Signature thin Gridiron accent underline directly below GD
	flushStroke(folder, ut, "GD_AccentBar", lw * 2.24, t * 0.65, d, CFrame.new(centerX, centerY - halfH - t * 0.95, zFront), accentColor)
end

-- Subtle flush hem tag on the left shorts leg (viewer's right, lower outer thigh)
local function buildShortsHemMark(folder: Instance, leg: BasePart, logoColor: Color3, accentColor: Color3)
	local lx, ly, lz = leg.Size.X, leg.Size.Y, leg.Size.Z
	local zFront = -(lz * 0.5 + 0.005)
	local d = 0.012
	local yPos = -ly * 0.34
	flushStroke(folder, leg, "GD_ShortsBar1", lx * 0.28, 0.024, d, CFrame.new(-lx * 0.18, yPos, zFront), logoColor)
	flushStroke(folder, leg, "GD_ShortsBar2", lx * 0.28, 0.016, d, CFrame.new(-lx * 0.18, yPos - 0.032, zFront), accentColor)
end

function OutfitDetails.BuildGDBranding(rig: Instance, logoColor: Color3, accentColor: Color3, topStyle: string, bottomStyle: string)
	local old = rig:FindFirstChild("GDOutfitBranding")
	if old then
		old:Destroy()
	end
	local legacy = rig:FindFirstChild("GridironOutfitDetails")
	if legacy then
		legacy:Destroy()
	end

	local folder = Instance.new("Folder")
	folder.Name = "GDOutfitBranding"
	folder.Parent = rig

	local ut = rig:FindFirstChild("UpperTorso")
	if ut and ut:IsA("BasePart") then
		local sx, sy = ut.Size.X, ut.Size.Y
		local scale = math.clamp(sx / 1.9, 0.72, 1.15)
		-- Upper-left chest placement (like Driven Football's "DF" / athletic brand crest)
		local chestX = -sx * 0.20
		local chestY = sy * 0.20
		buildGDMonogram(folder, ut, logoColor, accentColor, chestX, chestY, scale)

		-- Subtle back-collar micro brand bar (clean, flush)
		local zBack = ut.Size.Z * 0.5 + 0.005
		flushStroke(folder, ut, "GD_BackCollarTag", sx * 0.16, 0.022, 0.012, CFrame.new(0, sy * 0.36, zBack), accentColor)
	end

	if bottomStyle == "Shorts" then
		local leftLeg = rig:FindFirstChild("LeftUpperLeg")
		if leftLeg and leftLeg:IsA("BasePart") then
			buildShortsHemMark(folder, leftLeg, logoColor, accentColor)
		end
	end
end

-- Legacy signature wrapper so any older callers still work without creating blocks
function OutfitDetails.Build3DDetails(rig: Instance, _primary: Color3, secondary: Color3, accent: Color3, _jerseyNum: string, topStyle: string, _texId: string)
	OutfitDetails.BuildGDBranding(rig, secondary, accent, topStyle, "Shorts")
end

return OutfitDetails
]]

local existing = root:FindFirstChild("OutfitDetails")
if existing then
	existing:Destroy()
end
local mod = Instance.new("ModuleScript")
mod.Name = "OutfitDetails"
mod.Source = detailsSource
mod.Parent = root

print("[Chunk 02] Done: Clean GD Brand Emblem OutfitDetails installed (zero blocky parts).")
