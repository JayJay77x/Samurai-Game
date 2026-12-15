-- 17_disable_harness_and_tune_backdrop.luau
-- Edit-mode idempotent chunk:
-- 1. Disables MatchActionAnimator's floating "ReverseHurdle" studio harness debug label.
-- 2. Tones down Park/Night BloomEffect so white GD clothing & faces stay crisp without cyan wash.
-- 3. Ensures Workspace.GridironShowcaseStage is ModelStreamingMode.Persistent (available to all clients
--    at z=4000 with StreamingEnabled=true), prunes stray >12-stud DreadsFreeformLocs parts on ShowcaseRig,
--    and orients ShowcaseRig facing Cam_Home / CameraPart on the right half of Home Hub.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

-- 1. Disable MatchActionAnimator floating "ReverseHurdle" studio harness debug label
local animMod = ReplicatedStorage:FindFirstChild("MatchActionAnimator")
if animMod and animMod:IsA("ModuleScript") then
	local src = animMod.Source
	src = string.gsub(src, "SpawnPreviewDummy%s*=%s*true", "SpawnPreviewDummy = false")
	src = string.gsub(src, "StudioHarness%s*=%s*true", "StudioHarness = false")
	animMod.Source = src
end

local stray = workspace:FindFirstChild("GridironAnimationPreview")
if stray then stray:Destroy() end
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("BillboardGui") then
		for _, ch in ipairs(d:GetDescendants()) do
			if ch:IsA("TextLabel") and (ch.Text == "ReverseHurdle" or ch.Text == "PowerHurdle") then
				d:Destroy(); break
			end
		end
	end
end

-- 2. Tone down Park & Night BloomEffects
for _, eff in ipairs(Lighting:GetChildren()) do
	if eff:IsA("BloomEffect") then
		if eff.Name == "GridironParkBloom" or eff.Name == "GridironPark_Bloom" then
			eff.Intensity = 0.22; eff.Size = 14; eff.Threshold = 1.45
		elseif eff.Name == "GridironNightBloom" then
			eff.Intensity = 0.28; eff.Size = 18; eff.Threshold = 1.35
		end
	end
end

-- 3. Make GridironShowcaseStage Persistent & orient ShowcaseRig facing Cam_Home / CameraPart
local stage = workspace:FindFirstChild("GridironShowcaseStage")
if stage then
	if stage:IsA("Model") then
		stage.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	else
		local m = Instance.new("Model")
		m.Name = stage.Name
		m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
		for k, v in pairs(stage:GetAttributes()) do m:SetAttribute(k, v) end
		for _, ch in ipairs(stage:GetChildren()) do ch.Parent = m end
		m.Parent = workspace
		stage:Destroy()
		stage = m
	end
	for _, d in ipairs(stage:GetDescendants()) do
		if d:IsA("Model") then d.ModelStreamingMode = Enum.ModelStreamingMode.Persistent end
	end

	local origin = Vector3.new(stage:GetAttribute("OriginX") or 0, stage:GetAttribute("OriginY") or 220, stage:GetAttribute("OriginZ") or 4000)
	local sp = stage:FindFirstChild("RigStandPoint")
	local standPos = (sp and sp:IsA("BasePart")) and sp.Position or origin
	local camPos = origin + Vector3.new(-3.2, 3.55, 10.6)
	local targetCenter = origin + Vector3.new(0, 3.0, 0)

	local srcRig = StarterPlayer:FindFirstChild("StarterCharacter") or workspace:FindFirstChild("football player rig 2")
	if srcRig then
		local oldRig = stage:FindFirstChild("ShowcaseRig")
		if oldRig then oldRig:Destroy() end
		local prev = srcRig.Archivable; srcRig.Archivable = true
		local clone = srcRig:Clone(); srcRig.Archivable = prev
		if clone and clone:IsA("Model") then
			clone.Name = "ShowcaseRig"
			clone.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
			local hrp0 = (clone:FindFirstChild("HumanoidRootPart") or clone:FindFirstChild("UpperTorso")) :: BasePart?
			local refPos = hrp0 and hrp0.Position or nil
			for _, c in ipairs(clone:GetChildren()) do if c:IsA("BodyColors") then c:Destroy() end end
			for _, d in ipairs(clone:GetDescendants()) do
				if d:IsA("BaseScript") or d:IsA("BillboardGui") or d:IsA("PointLight") then
					d:Destroy()
				elseif d:IsA("BasePart") then
					if refPos and (d.Position - refPos).Magnitude > 12 then
						d:Destroy()
					else
						d.Anchored = true; d.CanCollide = false; d.CastShadow = true
						if string.find(string.lower(d.Name), "brow", 1, true) then
							d.Color = Color3.fromRGB(28, 22, 20); d.Material = Enum.Material.SmoothPlastic
						end
					end
				end
			end
			clone.Parent = stage
			local turf = stage:FindFirstChild("TurfField", true) or stage:FindFirstChild("Turf", true)
			local turfTopY = (turf and turf:IsA("BasePart")) and (turf.Position.Y + turf.Size.Y * 0.5)
				or ((sp and sp:IsA("BasePart")) and (sp.Position.Y + sp.Size.Y * 0.5) or origin.Y)
			local lf, rf = clone:FindFirstChild("LeftFoot", true), clone:FindFirstChild("RightFoot", true)
			local footY = math.huge
			if lf and lf:IsA("BasePart") then footY = math.min(footY, lf.Position.Y - lf.Size.Y * 0.5) end
			if rf and rf:IsA("BasePart") then footY = math.min(footY, rf.Position.Y - rf.Size.Y * 0.5) end
			if footY == math.huge then local bcf, bsz = clone:GetBoundingBox(); footY = bcf.Position.Y - bsz.Y * 0.5 end
			local footDelta = clone:GetPivot().Position.Y - footY
			local rigPos = Vector3.new(standPos.X, turfTopY + footDelta, standPos.Z)
			local lookTarget = Vector3.new(camPos.X, rigPos.Y, camPos.Z)
			clone:PivotTo(CFrame.lookAt(rigPos, lookTarget) * CFrame.Angles(0, math.rad(-10), 0))
			clone:SetAttribute("BasePivotY", rigPos.Y)
			local hrp = (clone:FindFirstChild("HumanoidRootPart") or clone:FindFirstChild("UpperTorso")) :: BasePart?
			if hrp then targetCenter = hrp.Position end
		end
	end

	-- Frame full athlete on right half of Home Hub facing camera over realistic stadium turf
	local homeCamCF = CFrame.lookAt(
		targetCenter + Vector3.new(-3.2, 0.55, 10.6),
		targetCenter + Vector3.new(-2.6, -0.1, 0)
	)
	local markers = stage:FindFirstChild("CameraMarkers")
	if not markers then
		markers = Instance.new("Folder"); markers.Name = "CameraMarkers"; markers.Parent = stage
	end
	for _, nm in ipairs({ "CameraPart", "Cam_Home" }) do
		local p = markers:FindFirstChild(nm) or stage:FindFirstChild(nm)
		if not (p and p:IsA("BasePart")) then
			p = Instance.new("Part"); p.Name = nm; p.Size = Vector3.new(0.5, 0.5, 0.5)
			p.Anchored = true; p.CanCollide = false; p.Transparency = 1; p.CastShadow = false
			p.Parent = markers
		end
		(p :: BasePart).CFrame = homeCamCF
		p:SetAttribute("FOV", 40)
	end
end

print("[f17_screens 17] Disabled harness, tuned Bloom, set ShowcaseStage Persistent & oriented ShowcaseRig toward Cam_Home.")
