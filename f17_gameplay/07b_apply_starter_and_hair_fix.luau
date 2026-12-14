-- f17_gameplay/07b_apply_starter_and_hair_fix.luau (<8KB):
-- Removes broken DreadsFreeformLocs from StarterCharacter + ShowcaseRig (keeping clean sculpted hair),
-- applies fitted GDStarterWhite (with crisp front GD logo), ensures visible front face decal,
-- and faces ShowcaseRig toward Cam_Home (+Z) so the athlete clearly faces the Home camera.

local RS = game:GetService("ReplicatedStorage")
local SP = game:GetService("StarterPlayer")

local root = RS:WaitForChild("GridironCosmetics")
local outfitsF = root:WaitForChild("Outfits")

local function freshRequire(m: Instance?)
	if not (m and m:IsA("ModuleScript")) then return nil end
	local t = m:Clone(); local ok, r = pcall(require, t); t:Destroy()
	return if ok then r else nil
end

local function stripBrokenDreads(rig: Instance)
	local removed = 0
	for _, d in ipairs(rig:GetDescendants()) do
		if d.Name == "DreadsFreeformLocs" then
			d:Destroy()
			removed += 1
		end
	end
	if removed > 0 then
		print(string.format("[f17_gameplay 07b] Removed %d broken DreadsFreeformLocs from %s.", removed, rig.Name))
	end
end

local function ensureFrontFace(rig: Instance)
	local head = rig:FindFirstChild("Head")
	if not (head and head:IsA("BasePart")) then return end
	local face = head:FindFirstChild("face")
	if face and face:IsA("Decal") then
		face.Face = Enum.NormalId.Front
		face.Transparency = 0
	else
		local d = Instance.new("Decal")
		d.Name = "face"
		d.Face = Enum.NormalId.Front
		d.Texture = "rbxasset://textures/face.png"
		d.Parent = head
	end
end

local function faceShowcaseToCamera(rig: Instance, stage: Instance?)
	if not rig:IsA("Model") then return end
	local hrp = rig.PrimaryPart or rig:FindFirstChild("HumanoidRootPart")
	if not (hrp and hrp:IsA("BasePart")) then return end
	local pos = hrp.Position
	local camHome = (stage and stage:FindFirstChild("Cam_Home", true)) or workspace:FindFirstChild("Cam_Home", true)
	local target = if camHome and camHome:IsA("BasePart")
		then Vector3.new(camHome.Position.X, pos.Y, camHome.Position.Z)
		else pos + Vector3.new(0, 0, 10)
	if (target - pos).Magnitude > 0.1 then
		rig:PivotTo(CFrame.lookAt(pos, target))
		print(string.format("[f17_gameplay 07b] Oriented %s front (-Z) toward %s.", rig.Name, camHome and camHome.Name or "+Z"))
	end
	-- Patch GridironShowcaseCamera so RenderStepped keeps front (-Z) facing Cam_Home (+Z) instead of turning backward
	local sps = SP:FindFirstChild("StarterPlayerScripts")
	local camScr = sps and sps:FindFirstChild("GridironShowcaseCamera")
	if camScr and camScr:IsA("LocalScript") and not string.find(camScr.Source, "GD_FACE_FRONT", 1, true) then
		local patched, n = string.gsub(camScr.Source, "CFrame%.Angles%(0, yawOffset, 0%)", "CFrame.Angles(0, yawOffset + math.pi, 0)--[[GD_FACE_FRONT]]")
		if n > 0 then
			camScr.Source = patched
			print(string.format("[f17_gameplay 07b] Patched GridironShowcaseCamera yaw (+pi, %d sites) so ShowcaseRig faces Cam_Home.", n))
		end
	end
end

local OutfitUtil = freshRequire(root:FindFirstChild("OutfitUtil"))
local starter = outfitsF:FindFirstChild("GDStarterWhite")
assert(OutfitUtil and starter, "[f17_gameplay 07b] Run 05a-06b first.")

local stage = workspace:FindFirstChild("GridironShowcaseStage")
local showcaseRig = stage and stage:FindFirstChild("ShowcaseRig")

for _, e in ipairs({
	{ SP:FindFirstChild("StarterCharacter"), "StarterCharacter", false },
	{ showcaseRig, "ShowcaseRig", true },
	{ workspace:FindFirstChild("football player rig 2"), "football player rig 2", false },
}) do
	local rig = e[1]
	if rig then
		stripBrokenDreads(rig)
		ensureFrontFace(rig)
		OutfitUtil.ApplyOutfit(rig, starter)
		if e[3] then faceShowcaseToCamera(rig, stage) end
		local l = rig:FindFirstChild("GDLayeredOutfit")
		print(string.format("[f17_gameplay 07b] Applied GDStarterWhite to %s (%d parts).", e[2], l and #l:GetChildren() or 0))
	end
end
