-- f17_bugfix/00_fix_floating_character_p0.luau
-- P0 Edit-mode idempotent chunk: eliminates floating ShowcaseRig and floating SpawnLocations.
-- 1. Computes exact turfTopY from Workspace.GridironShowcaseStage.TurfField (no hardcoded +3 lift)
--    and lowestFootY from LeftFoot/RightFoot (or GetBoundingBox fallback), grounding ShowcaseRig flush.
-- 2. Patches StarterPlayerScripts.GridironShowcaseCamera so runtime syncShowcaseRig / groundRig
--    dynamically compute turfTopY + footDelta with ZERO hardcoded +3/+2.8 offset.
-- 3. Raycast-grounds every SpawnLocation in Workspace onto the floor directly beneath it.
if game:GetService("RunService"):IsRunning() then return end

local SP = game:GetService("StarterPlayer")
local sps = SP:FindFirstChild("StarterPlayerScripts")

local function getTurfTopY(stage: Instance): number
	local turf = stage:FindFirstChild("TurfField", true) or stage:FindFirstChild("Turf", true) or stage:FindFirstChild("Field", true)
	if turf and turf:IsA("BasePart") then return turf.Position.Y + turf.Size.Y * 0.5 end
	local sp = stage:FindFirstChild("RigStandPoint", true)
	if sp and sp:IsA("BasePart") then return sp.Position.Y + sp.Size.Y * 0.5 end
	return tonumber(stage:GetAttribute("OriginY")) or 220
end

local function lowestFootY(rig: Model): number
	local minY = math.huge
	for _, n in ipairs({ "LeftFoot", "RightFoot" }) do
		local p = rig:FindFirstChild(n, true)
		if p and p:IsA("BasePart") then minY = math.min(minY, p.Position.Y - p.Size.Y * 0.5) end
	end
	if minY < math.huge then return minY end
	local bcf, bsz = rig:GetBoundingBox()
	return bcf.Position.Y - bsz.Y * 0.5
end

-- 1. Ground Workspace.GridironShowcaseStage.ShowcaseRig flush on TurfField top
local stage = workspace:FindFirstChild("GridironShowcaseStage")
if stage then
	local turfTopY = getTurfTopY(stage)
	local sp = stage:FindFirstChild("RigStandPoint", true)
	local rig = stage:FindFirstChild("ShowcaseRig", true)
	if rig and rig:IsA("Model") and not (rig:GetAttribute("Rig2Showcase") and typeof(rig:GetAttribute("GroundedTurfY")) == "number") then
		local piv = rig:GetPivot()
		local sx = (sp and sp:IsA("BasePart")) and sp.Position.X or piv.Position.X
		local sz = (sp and sp:IsA("BasePart")) and sp.Position.Z or piv.Position.Z
		local footDelta = piv.Position.Y - lowestFootY(rig)
		local targetY = turfTopY + footDelta
		local rot = piv - piv.Position
		rig:PivotTo(CFrame.new(sx, targetY, sz) * rot)
		rig:SetAttribute("BasePivotY", targetY)
		print(("[f17_bugfix 00] Grounded ShowcaseRig flush: turfTopY=%.3f footDelta=%.3f pivotY=%.3f"):format(turfTopY, footDelta, targetY))
	end
end

-- 2. Patch StarterPlayerScripts.GridironShowcaseCamera runtime groundRig & RenderStepped fallback
local camScr = sps and sps:FindFirstChild("GridironShowcaseCamera")
if camScr and camScr:IsA("LocalScript") then
	local src = camScr.Source
	if not src:find("-- f17_bugfix:p0_ground_rig", 1, true) then
		local oldGround = [[local function groundRig(rig)
	if not rig then return end
	local basePos = standPoint and standPoint.Position or ORIGIN
	rig:PivotTo(CFrame.new(basePos + Vector3.new(0, 3, 0)) * CFrame.Angles(0, yawOffset, 0))
	local bcf, bsize = rig:GetBoundingBox()
	local dy = (ORIGIN.Y + 0.02) - (bcf.Position.Y - bsize.Y * 0.5)
	rig:PivotTo(rig:GetPivot() + Vector3.new(0, dy, 0))
	rig:SetAttribute("BasePivotY", rig:GetPivot().Position.Y)
end]]
		local newGround = [[-- f17_bugfix:p0_ground_rig
local function getTurfTopY()
	local turf = stage:FindFirstChild("TurfField", true) or stage:FindFirstChild("Turf", true)
	if turf and turf:IsA("BasePart") then return turf.Position.Y + turf.Size.Y * 0.5 end
	if standPoint and standPoint:IsA("BasePart") then return standPoint.Position.Y + standPoint.Size.Y * 0.5 end
	return ORIGIN.Y
end
local function getLowestFootY(rig)
	local minY = math.huge
	for _, n in ipairs({ "LeftFoot", "RightFoot" }) do
		local p = rig:FindFirstChild(n, true)
		if p and p:IsA("BasePart") then minY = math.min(minY, p.Position.Y - p.Size.Y * 0.5) end
	end
	if minY < math.huge then return minY end
	local bcf, bsz = rig:GetBoundingBox()
	return bcf.Position.Y - bsz.Y * 0.5
end
local function groundRig(rig)
	if not rig then return end
	local basePos = standPoint and standPoint.Position or ORIGIN
	local turfTopY = getTurfTopY()
	local curPiv = rig:GetPivot()
	local footDelta = curPiv.Position.Y - getLowestFootY(rig)
	local targetY = turfTopY + footDelta
	rig:PivotTo(CFrame.new(basePos.X, targetY, basePos.Z) * CFrame.Angles(0, yawOffset, 0))
	rig:SetAttribute("BasePivotY", targetY)
end]]
		local s, e = string.find(src, oldGround, 1, true)
		if not (s and e) then
			s, e = string.find(src, "local function groundRig(rig).-rig:SetAttribute%(\"BasePivotY\", rig:GetPivot%(%).Position.Y%)\nend")
		end
		if s and e then
			src = string.sub(src, 1, s - 1) .. newGround .. string.sub(src, e + 1)
			local oldFall = 'local py = rig:GetAttribute("BasePivotY") or (ORIGIN.Y + 2.8)'
			local newFall = 'local py = rig:GetAttribute("BasePivotY") or (getTurfTopY() + (rig:GetPivot().Position.Y - getLowestFootY(rig)))'
			local s2, e2 = string.find(src, oldFall, 1, true)
			if s2 and e2 then
				src = string.sub(src, 1, s2 - 1) .. newFall .. string.sub(src, e2 + 1)
			end
			camScr.Source = src
			print("[f17_bugfix 00] Patched GridironShowcaseCamera (zero hardcoded +3/+2.8 lift).")
		else
			warn("[f17_bugfix 00] GridironShowcaseCamera groundRig anchor not found; skipped patch.")
		end
	end
end

-- 3. Ground all Workspace SpawnLocations flush onto the surface beneath them
local groundedSpawns = 0
for _, inst in ipairs(workspace:GetDescendants()) do
	if inst:IsA("SpawnLocation") then
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { inst }
		local hit = workspace:Raycast(inst.Position + Vector3.new(0, 6, 0), Vector3.new(0, -80, 0), params)
		if hit and hit.Instance and hit.Instance:IsA("BasePart") then
			local targetY = hit.Position.Y + inst.Size.Y * 0.5
			if math.abs(inst.Position.Y - targetY) > 0.05 then
				local rot = inst.CFrame - inst.Position
				inst.CFrame = CFrame.new(inst.Position.X, targetY, inst.Position.Z) * rot
				inst.Anchored = true
				groundedSpawns += 1
			end
		end
	end
end
print(("[f17_bugfix 00] Grounded %d floating SpawnLocation(s)."):format(groundedSpawns))
