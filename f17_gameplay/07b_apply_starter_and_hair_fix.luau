-- f17_gameplay/07b_apply_starter_and_hair_fix.luau
-- Edit-mode idempotent chunk (<8KB): applies fitted GDStarterWhite to StarterCharacter and
-- Workspace["football player rig 2"] and realigns any origin-offset hair parts (such as
-- StarterCharacter.DreadsFreeformLocs strands near origin) onto Head so previews stay framed.

local RS = game:GetService("ReplicatedStorage")
local SP = game:GetService("StarterPlayer")

local root = RS:WaitForChild("GridironCosmetics")
local outfitsF = root:WaitForChild("Outfits")
local hairsF = root:FindFirstChild("Hairs")

local function freshRequire(m: Instance?)
	if not (m and m:IsA("ModuleScript")) then return nil end
	local t = m:Clone(); local ok, r = pcall(require, t); t:Destroy()
	return if ok then r else nil
end

local function fixHairAlignment(rig: Instance)
	local head = rig:FindFirstChild("Head")
	if not (head and head:IsA("BasePart")) then return end
	for _, c in ipairs(rig:GetChildren()) do
		if c.Name == "DreadsFreeformLocs" or c:IsA("Accessory") then
			local parts, bad, sum = {}, false, Vector3.zero
			for _, d in ipairs(c:GetDescendants()) do
				if d:IsA("BasePart") then
					table.insert(parts, d); sum += d.Position
					if (d.Position - head.Position).Magnitude > 5 then bad = true end
				end
			end
			if bad and #parts > 0 then
				local center = sum / #parts
				local delta = (head.Position + Vector3.new(0, head.Size.Y * 0.35, 0)) - center
				for _, p in ipairs(parts) do
					p.CFrame = CFrame.new(delta) * p.CFrame
					p.Anchored = false; p.CanCollide = false; p.Massless = true
				end
				print(string.format("[f17_gameplay 07b] Realigned %d offset parts in %s.%s onto Head.", #parts, rig.Name, c.Name))
			end
		end
	end
end

local OutfitUtil = freshRequire(root:FindFirstChild("OutfitUtil"))
local HairUtil = freshRequire(root:FindFirstChild("HairEquipUtil"))
local starter = outfitsF:FindFirstChild("GDStarterWhite")
assert(OutfitUtil and starter, "[f17_gameplay 07b] Run 05a-06b first.")

for _, e in ipairs({
	{ SP:FindFirstChild("StarterCharacter"), "StarterCharacter" },
	{ workspace:FindFirstChild("football player rig 2"), "football player rig 2" },
}) do
	if e[1] then
		OutfitUtil.ApplyOutfit(e[1], starter)
		if HairUtil and hairsF and hairsF:FindFirstChild("DreadsFreeformLocs") then
			HairUtil.EquipHair(e[1], "DreadsFreeformLocs", Color3.fromRGB(24, 20, 18))
		end
		fixHairAlignment(e[1])
		local l = e[1]:FindFirstChild("GDLayeredOutfit")
		print(string.format("[f17_gameplay 07b] Applied GDStarterWhite to %s (%d parts).", e[2], l and #l:GetChildren() or 0))
	end
end
