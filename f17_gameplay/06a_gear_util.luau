-- f17_gameplay/06a_gear_util.luau (<8KB): GearUtil + PBR asset-loader hooks.
local RS = game:GetService("ReplicatedStorage")
local root = RS:WaitForChild("GridironCosmetics")
local oldGU = root:FindFirstChild("GearUtil"); if oldGU then oldGU:Destroy() end

local guMod = Instance.new("ModuleScript")
guMod.Name = "GearUtil"
guMod.Source = [=[
local RS = game:GetService("ReplicatedStorage")
local root = RS:WaitForChild("GridironCosmetics")
local G = require(root:WaitForChild("FittedGarmentBuilder"))
local V3, CF, C3, SMP, FAB, CYL, SPH = Vector3.new, CFrame.new, Color3.fromRGB, Enum.Material.SmoothPlastic, Enum.Material.Fabric, Enum.MeshType.Cylinder, Enum.MeshType.Sphere

local GearUtil = {}
local HOST = { Helmet = "Head", Visor = "Head", Hair = "Head", LeftArm = "LeftLowerArm", RightArm = "RightLowerArm", LeftGlove = "LeftHand", RightGlove = "RightHand", LeftLeg = "LeftLowerLeg", RightLeg = "RightLowerLeg", Socks = "LeftLowerLeg", Cleats = "LeftFoot" }
local DEF_PBR = { Helmet = "GD_FootballHelmet", Cleats = "GD_FootballCleats", Hair = "GD_HairLocs" }

local function clearSlot(rig: Instance, slot: string)
	local f = rig:FindFirstChild("GDGearFolder"); local o = f and f:FindFirstChild("Slot_" .. slot); if o then o:Destroy() end
	for _, c in ipairs(rig:GetChildren()) do if c:GetAttribute("GDGearSlot") == slot then c:Destroy() end end
end

local function slotFolder(rig: Instance, slot: string): Folder
	local f = rig:FindFirstChild("GDGearFolder"); if not f then f = Instance.new("Folder"); f.Name, f.Parent = "GDGearFolder", rig end
	local o = f:FindFirstChild("Slot_" .. slot); if o then o:Destroy() end
	local sf = Instance.new("Folder"); sf.Name, sf.Parent = "Slot_" .. slot, f; return sf
end

local function isM(x: Instance?): boolean return x ~= nil and (x:IsA("Accessory") or x:IsA("Model") or x:IsA("MeshPart")) end

local function findPbr(item: Instance?, slot: string, id: string): Instance?
	if item then for _, c in ipairs({ "Accessory", "Model", "MeshPart" }) do local h = item:FindFirstChildOfClass(c); if h then return h end end end
	local ns = {}
	local a = item and item:GetAttribute("AssetName"); if type(a) == "string" and a ~= "" then ns[#ns + 1] = a end
	if type(id) == "string" and id ~= "" then ns[#ns + 1] = id end
	if DEF_PBR[slot] then ns[#ns + 1] = DEF_PBR[slot] end
	for _, n in ipairs(ns) do
		for _, sub in ipairs({ "PBR", "Assets", "Gear", "Hairs" }) do local f = root:FindFirstChild(sub); local h = f and f:FindFirstChild(n); if isM(h) then return h end end
		local d = root:FindFirstChild(n); if isM(d) then return d end
	end
	return nil
end

local function weldOne(sf: Folder, host: BasePart, src: Instance): boolean
	local cl = src:Clone()
	local base = cl:IsA("BasePart") and cl or (cl:IsA("Model") and (cl.PrimaryPart or cl:FindFirstChildWhichIsA("BasePart", true)))
	if not base then cl:Destroy(); return false end
	if cl:IsA("Model") then cl:PivotTo(host.CFrame) else base.CFrame = host.CFrame end
	for _, d in ipairs(cl:IsA("BasePart") and { cl } or cl:GetDescendants()) do
		if d:IsA("BasePart") then d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery, d.Massless = false, false, false, false, true; local w = Instance.new("WeldConstraint"); w.Part0, w.Part1, w.Parent = host, d, d end
	end
	cl.Parent = sf; return true
end

local function attachPbr(rig: Instance, sf: Folder, slot: string, src: Instance): boolean
	if src:IsA("Accessory") then
		local hum = rig:FindFirstChildOfClass("Humanoid")
		local function m(c: Accessory) c:SetAttribute("GDGearSlot", slot); if hum then hum:AddAccessory(c) else c.Parent = rig end end
		m(src:Clone())
		if slot == "Cleats" then
			local hL, hR = false, false
			for _, d in ipairs(src:GetDescendants()) do if d:IsA("Attachment") then if d.Name:sub(1, 4) == "Left" then hL = true elseif d.Name:sub(1, 5) == "Right" then hR = true end end end
			if hL ~= hR then
				local c2 = src:Clone()
				for _, d in ipairs(c2:GetDescendants()) do if d:IsA("Attachment") then d.Name = hL and d.Name:gsub("^Left", "Right") or d.Name:gsub("^Right", "Left") end end
				m(c2)
			end
		end
		return true
	end
	if slot == "Cleats" then
		local ok = false
		for _, fn in ipairs({ "LeftFoot", "RightFoot" }) do local h = rig:FindFirstChild(fn); if h and h:IsA("BasePart") and weldOne(sf, h, src) then ok = true end end
		return ok
	end
	local host = rig:FindFirstChild(HOST[slot] or "Head")
	return (host and host:IsA("BasePart")) and weldOne(sf, host, src) or false
end

local function buildHelmet(sf: Folder, head: BasePart, pri: Color3, acc: Color3)
	local sx, sy, sz = head.Size.X, head.Size.Y, head.Size.Z
	G.AddPart(sf, head, "HelmetShell", V3(sx * 1.24, sy * 1.18, sz * 1.28), CF(0, sy * 0.06, sz * 0.06), pri, SMP, SPH).Reflectance = 0.14
	G.AddPart(sf, head, "HelmetStripe", V3(sx * 0.16, sy * 1.19, sz * 1.22), CF(0, sy * 0.08, sz * 0.06), acc, SMP, SPH)
	local fm = C3(230, 234, 240)
	for i, y in ipairs({ -0.10, -0.24, -0.36 }) do G.AddPart(sf, head, "FMH_" .. i, V3(sx * 0.96, 0.05, 0.05), CF(0, sy * y, -sz * 0.66), fm, Enum.Material.Metal) end
	for _, x in ipairs({ -0.28, 0, 0.28 }) do G.AddPart(sf, head, "FMV", V3(0.05, sy * 0.34, 0.05), CF(sx * x, -sy * 0.22, -sz * 0.66), fm, Enum.Material.Metal) end
	G.AddPart(sf, head, "Chinstrap", V3(sx * 0.62, 0.14, 0.14), CF(0, -sy * 0.44, -sz * 0.44), C3(245, 247, 250), SMP)
end

function GearUtil.ApplySlot(rig: Instance, slot: string, itemId: string): boolean
	clearSlot(rig, slot)
	if itemId == "" or string.lower(itemId) == "none" then return true end
	local gr = root:FindFirstChild("Gear"); local item = gr and gr:FindFirstChild(itemId)
	local pbr = findPbr(item, slot, itemId)
	if not item and not pbr then return false end

	local sf = slotFolder(rig, slot)
	if pbr and attachPbr(rig, sf, slot, pbr) then return true end
	if not item then return false end

	local pri, acc = item:GetAttribute("PrimaryColor") or C3(20, 24, 32), item:GetAttribute("AccentColor") or C3(34, 197, 94)
	local host = rig:FindFirstChild(HOST[slot] or "Head")
	local hp = (host and host:IsA("BasePart")) and host or nil
	if slot == "Helmet" and hp then buildHelmet(sf, hp, pri, acc)
	elseif slot == "Visor" and hp then G.AddPart(sf, hp, "Visor", V3(hp.Size.X * 0.88, hp.Size.Y * 0.28, 0.08), CF(0, hp.Size.Y * 0.02, -hp.Size.Z * 0.58), pri, Enum.Material.Glass).Transparency = 0.32
	elseif (slot == "LeftArm" or slot == "RightArm") and hp then
		G.CloneShell(sf, hp, "Slv_" .. slot, V3(1.1, 0.88, 1.1), CF(), pri, FAB); G.AddPart(sf, hp, "Band_" .. slot, V3(hp.Size.X * 1.13, 0.08, hp.Size.Z * 1.13), CF(), acc, SMP, CYL)
	elseif (slot == "LeftGlove" or slot == "RightGlove") and hp then
		G.CloneShell(sf, hp, "Glv_" .. slot, V3(1.09, 1.07, 1.09), CF(), pri, SMP); G.AddPart(sf, hp, "Stp_" .. slot, V3(hp.Size.X * 1.12, 0.07, hp.Size.Z * 1.12), CF(0, hp.Size.Y * 0.42, 0), acc, FAB)
	elseif (slot == "LeftLeg" or slot == "RightLeg") and hp then
		G.AddPart(sf, hp, "LegB_" .. slot, V3(hp.Size.X * 1.14, 0.14, hp.Size.Z * 1.14), CF(0, hp.Size.Y * 0.24, 0), pri, SMP, CYL)
	elseif slot == "Socks" then G.BuildSocks(sf, rig, pri, acc)
	elseif slot == "Cleats" then G.BuildCleats(sf, rig, pri, acc) end

	local sa = item:FindFirstChildOfClass("SurfaceAppearance")
	if sa then for _, d in ipairs(sf:GetDescendants()) do if d:IsA("MeshPart") and not d:FindFirstChildOfClass("SurfaceAppearance") then sa:Clone().Parent = d end end end
	return true
end

function GearUtil.ApplyGearTable(rig: Instance, gt: { [string]: string })
	if type(gt) ~= "table" then return end
	for s, id in pairs(gt) do if type(id) == "string" and #id > 0 then GearUtil.ApplySlot(rig, s, id) end end
end

return GearUtil
]=]
guMod.Parent = root
print("[f17_gameplay 06a] Installed GearUtil with PBR asset-loader hooks.")
