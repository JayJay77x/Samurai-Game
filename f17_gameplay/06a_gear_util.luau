-- f17_gameplay/06a_gear_util.luau
-- Edit-mode idempotent chunk (<8KB): installs ReplicatedStorage.GridironCosmetics.GearUtil
-- for equipping/unequipping fitted locker gear (helmets, facemasks, visors, banded arm
-- sleeves, receiver gloves, leg bands, crew socks, and contoured cleats).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local root = ReplicatedStorage:WaitForChild("GridironCosmetics")

local oldGU = root:FindFirstChild("GearUtil")
if oldGU then oldGU:Destroy() end

local guMod = Instance.new("ModuleScript")
guMod.Name = "GearUtil"
guMod.Source = [=[
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local root = ReplicatedStorage:WaitForChild("GridironCosmetics")
local G = require(root:WaitForChild("FittedGarmentBuilder"))

local GearUtil = {}

local function clearSlot(rig: Instance, slot: string)
	local folder = rig:FindFirstChild("GDGearFolder")
	if not folder then return end
	local old = folder:FindFirstChild("Slot_" .. slot)
	if old then old:Destroy() end
end

local function slotFolder(rig: Instance, slot: string): Folder
	local folder = rig:FindFirstChild("GDGearFolder")
	if not folder then
		folder = Instance.new("Folder"); folder.Name = "GDGearFolder"; folder.Parent = rig
	end
	local old = folder:FindFirstChild("Slot_" .. slot)
	if old then old:Destroy() end
	local sf = Instance.new("Folder"); sf.Name = "Slot_" .. slot; sf.Parent = folder
	return sf
end

local function buildHelmet(sf: Folder, head: BasePart, primary: Color3, accent: Color3)
	local sx, sy, sz = head.Size.X, head.Size.Y, head.Size.Z
	local shell = G.AddPart(sf, head, "HelmetShell", Vector3.new(sx * 1.24, sy * 1.18, sz * 1.28), CFrame.new(0, sy * 0.06, sz * 0.06), primary, Enum.Material.SmoothPlastic, Enum.MeshType.Sphere)
	shell.Reflectance = 0.14
	G.AddPart(sf, head, "HelmetStripe", Vector3.new(sx * 0.16, sy * 1.19, sz * 1.22), CFrame.new(0, sy * 0.08, sz * 0.06), accent, Enum.Material.SmoothPlastic, Enum.MeshType.Sphere)
	local fmCol = Color3.fromRGB(230, 234, 240)
	for i, yOff in ipairs({ -0.10, -0.24, -0.36 }) do
		G.AddPart(sf, head, "FacemaskH_" .. i, Vector3.new(sx * 0.96, 0.05, 0.05), CFrame.new(0, sy * yOff, -sz * 0.66), fmCol, Enum.Material.Metal)
	end
	for _, xOff in ipairs({ -0.28, 0, 0.28 }) do
		G.AddPart(sf, head, "FacemaskV", Vector3.new(0.05, sy * 0.34, 0.05), CFrame.new(sx * xOff, -sy * 0.22, -sz * 0.66), fmCol, Enum.Material.Metal)
	end
	G.AddPart(sf, head, "Chinstrap", Vector3.new(sx * 0.62, 0.14, 0.14), CFrame.new(0, -sy * 0.44, -sz * 0.44), Color3.fromRGB(245, 247, 250), Enum.Material.SmoothPlastic)
end

function GearUtil.ApplySlot(rig: Instance, slot: string, itemId: string): boolean
	clearSlot(rig, slot)
	if itemId == "" or string.lower(itemId) == "none" then return true end
	local gearRoot = root:FindFirstChild("Gear")
	local item = gearRoot and gearRoot:FindFirstChild(itemId)
	if not item then return false end

	local primary = item:GetAttribute("PrimaryColor") or Color3.fromRGB(20, 24, 32)
	local accent = item:GetAttribute("AccentColor") or Color3.fromRGB(34, 197, 94)
	local sf = slotFolder(rig, slot)

	if slot == "Helmet" then
		local head = rig:FindFirstChild("Head")
		if head and head:IsA("BasePart") then buildHelmet(sf, head, primary, accent) end
	elseif slot == "Visor" then
		local head = rig:FindFirstChild("Head")
		if head and head:IsA("BasePart") then
			local v = G.AddPart(sf, head, "Visor", Vector3.new(head.Size.X * 0.88, head.Size.Y * 0.28, 0.08), CFrame.new(0, head.Size.Y * 0.02, -head.Size.Z * 0.58), primary, Enum.Material.Glass)
			v.Transparency = 0.32
		end
	elseif slot == "LeftArm" or slot == "RightArm" then
		local arm = rig:FindFirstChild(slot == "LeftArm" and "LeftLowerArm" or "RightLowerArm")
		if arm and arm:IsA("BasePart") then
			G.CloneShell(sf, arm, "Sleeve_" .. slot, Vector3.new(1.10, 0.88, 1.10), CFrame.new(), primary, Enum.Material.Fabric)
			G.AddPart(sf, arm, "SleeveBand_" .. slot, Vector3.new(arm.Size.X * 1.13, 0.08, arm.Size.Z * 1.13), CFrame.new(), accent, Enum.Material.SmoothPlastic, Enum.MeshType.Cylinder)
		end
	elseif slot == "LeftGlove" or slot == "RightGlove" then
		local hand = rig:FindFirstChild(slot == "LeftGlove" and "LeftHand" or "RightHand")
		if hand and hand:IsA("BasePart") then
			G.CloneShell(sf, hand, "Glove_" .. slot, Vector3.new(1.09, 1.07, 1.09), CFrame.new(), primary, Enum.Material.SmoothPlastic)
			G.AddPart(sf, hand, "GloveStrap_" .. slot, Vector3.new(hand.Size.X * 1.12, 0.07, hand.Size.Z * 1.12), CFrame.new(0, hand.Size.Y * 0.42, 0), accent, Enum.Material.Fabric)
		end
	elseif slot == "LeftLeg" or slot == "RightLeg" then
		local leg = rig:FindFirstChild(slot == "LeftLeg" and "LeftLowerLeg" or "RightLowerLeg")
		if leg and leg:IsA("BasePart") then
			G.AddPart(sf, leg, "LegBand_" .. slot, Vector3.new(leg.Size.X * 1.14, 0.14, leg.Size.Z * 1.14), CFrame.new(0, leg.Size.Y * 0.24, 0), primary, Enum.Material.SmoothPlastic, Enum.MeshType.Cylinder)
		end
	elseif slot == "Socks" then
		G.BuildSocks(sf, rig, primary, accent)
	elseif slot == "Cleats" then
		G.BuildCleats(sf, rig, primary, accent)
	end
	return true
end

function GearUtil.ApplyGearTable(rig: Instance, gearTbl: { [string]: string })
	if type(gearTbl) ~= "table" then return end
	for slot, itemId in pairs(gearTbl) do
		if type(itemId) == "string" and #itemId > 0 then GearUtil.ApplySlot(rig, slot, itemId) end
	end
end

return GearUtil
]=]
guMod.Parent = root

print("[f17_gameplay 06a] Installed GearUtil.")
