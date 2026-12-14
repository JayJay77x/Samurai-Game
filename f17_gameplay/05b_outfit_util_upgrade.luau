-- f17_gameplay/05b_outfit_util_upgrade.luau (<8KB): OutfitUtil + PBR asset-loader hooks.
local RS = game:GetService("ReplicatedStorage")
local root = RS:WaitForChild("GridironCosmetics")
local oldUtil = root:FindFirstChild("OutfitUtil"); if oldUtil then oldUtil:Destroy() end

local uMod = Instance.new("ModuleScript")
uMod.Name = "OutfitUtil"
uMod.Source = [=[
local RS = game:GetService("ReplicatedStorage")
local root = RS:WaitForChild("GridironCosmetics")
local Skin = require(root:WaitForChild("SkinToneUtil"))
local Garments = require(root:WaitForChild("FittedGarmentBuilder"))

local OutfitUtil = {}
local BODY = { Head = 1, UpperTorso = 1, LowerTorso = 1, LeftUpperArm = 1, LeftLowerArm = 1, LeftHand = 1, RightUpperArm = 1, RightLowerArm = 1, RightHand = 1, LeftUpperLeg = 1, LeftLowerLeg = 1, LeftFoot = 1, RightUpperLeg = 1, RightLowerLeg = 1, RightFoot = 1 }

local function isAsset(x: Instance): boolean
	return x:IsA("Accessory") or x:IsA("Model") or x:IsA("MeshPart") or x:IsA("Decal") or x:IsA("SurfaceAppearance") or x:IsA("Shirt") or x:IsA("Pants")
end

local function findAsset(name: any): Instance?
	if type(name) ~= "string" or name == "" then return nil end
	for _, sub in ipairs({ "PBR", "Assets", "Outfits", "Gear", "Hairs" }) do
		local f = root:FindFirstChild(sub)
		local h = f and f:FindFirstChild(name)
		if h and isAsset(h) then return h end
	end
	local d = root:FindFirstChild(name)
	return (d and isAsset(d)) and d or nil
end

local function addAcc(rig: Instance, src: Accessory, tag: string, pair: boolean)
	local hum = rig:FindFirstChildOfClass("Humanoid")
	local function m(c: Accessory) c:SetAttribute("GDPbrTag", tag); if hum then hum:AddAccessory(c) else c.Parent = rig end end
	m(src:Clone()); if not pair then return end
	local hL, hR = false, false
	for _, d in ipairs(src:GetDescendants()) do if d:IsA("Attachment") then if d.Name:sub(1, 4) == "Left" then hL = true elseif d.Name:sub(1, 5) == "Right" then hR = true end end end
	if hL ~= hR then
		local c2 = src:Clone()
		for _, d in ipairs(c2:GetDescendants()) do if d:IsA("Attachment") then d.Name = hL and d.Name:gsub("^Left", "Right") or d.Name:gsub("^Right", "Left") end end
		m(c2)
	end
end

local function weldAsset(par: Instance, host: BasePart, src: Instance, tag: string, pair: boolean?): boolean
	if src:IsA("Accessory") then addAcc(par, src, tag, pair == true); return true end
	local cl = src:Clone(); cl:SetAttribute("GDPbrTag", tag)
	local base = cl:IsA("BasePart") and cl or (cl:IsA("Model") and (cl.PrimaryPart or cl:FindFirstChildWhichIsA("BasePart", true)))
	if not base then cl:Destroy(); return false end
	if cl:IsA("Model") then cl:PivotTo(host.CFrame) else base.CFrame = host.CFrame end
	for _, d in ipairs(cl:IsA("BasePart") and { cl } or cl:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery, d.Massless = false, false, false, false, true
			local w = Instance.new("WeldConstraint"); w.Part0, w.Part1, w.Parent = host, d, d
		end
	end
	cl.Parent = par; return true
end

function OutfitUtil.ApplyPbrAsset(rig: Instance, name: string, hostName: string, pair: boolean?): boolean
	local src, host = findAsset(name), rig:FindFirstChild(hostName)
	if not (src and host and host:IsA("BasePart")) then return false end
	local f = rig:FindFirstChild("GDLayeredOutfit")
	if not f then f = Instance.new("Folder"); f.Name, f.Parent = "GDLayeredOutfit", rig end
	return weldAsset(src:IsA("Accessory") and rig or f, host, src, "Outfit_" .. name, pair)
end

function OutfitUtil.ClearOutfit(rig: Instance)
	for _, n in ipairs({ "GDLayeredOutfit", "GDOutfitBranding", "GridironOutfitDetails" }) do local c = rig:FindFirstChild(n); if c then c:Destroy() end end
	for _, c in ipairs(rig:GetChildren()) do if c:GetAttribute("GDPbrTag") then c:Destroy() end end
end

local function strip(f: Instance, pre: { string }, exact: { [string]: boolean }?)
	for _, c in ipairs(f:GetChildren()) do
		if exact and exact[c.Name] then c:Destroy()
		else for _, p in ipairs(pre) do if string.sub(c.Name, 1, #p) == p then c:Destroy(); break end end end
	end
end

function OutfitUtil.ApplyOutfit(rig: Instance, of: Instance): boolean
	if not rig or not of then return false end
	OutfitUtil.ClearOutfit(rig)
	local sk = Skin.GetSkinTone(rig); Skin.EnsureBodyColors(rig, sk)
	for _, c in ipairs(rig:GetChildren()) do
		if c:IsA("Shirt") or c:IsA("Pants") then c:Destroy()
		elseif c:IsA("BasePart") and BODY[c.Name] then Skin.StripStaleBodyTexture(c, c.Name == "Head"); c.Color, c.Material = sk, Enum.Material.SmoothPlastic; c:SetAttribute("GDGarmentCovered", false) end
	end

	local hasTop, hasBot, hasCleats = false, false, false
	local st, sc = of:GetAttribute("ShirtTemplate"), of:FindFirstChildOfClass("Shirt")
	if (type(st) == "string" and st ~= "") or sc then
		local s = sc and sc:Clone() or Instance.new("Shirt"); if type(st) == "string" and st ~= "" then s.ShirtTemplate = st end
		s.Parent = rig; hasTop = true
	end
	local pt, pc = of:GetAttribute("PantsTemplate"), of:FindFirstChildOfClass("Pants")
	if (type(pt) == "string" and pt ~= "") or pc then
		local p = pc and pc:Clone() or Instance.new("Pants"); if type(pt) == "string" and pt ~= "" then p.PantsTemplate = pt end
		p.Parent = rig; hasBot = true
	end

	local head, ft, fa = rig:FindFirstChild("Head"), of:GetAttribute("FaceTemplate"), (of:FindFirstChild("GD_Face") or findAsset("GD_Face"))
	if head and head:IsA("BasePart") and ((type(ft) == "string" and ft ~= "") or (fa and fa:IsA("Decal"))) then
		local d = head:FindFirstChild("face"); if not (d and d:IsA("Decal")) then d = Instance.new("Decal"); d.Name, d.Parent = "face", head end
		d.Face = Enum.NormalId.Front; d.Texture = (type(ft) == "string" and ft ~= "") and ft or (fa :: Decal).Texture
	end

	Garments.BuildOutfit(rig, {
		topColor = of:GetAttribute("PrimaryColor") or Color3.fromRGB(246, 248, 250), bottomColor = of:GetAttribute("SecondaryColor") or Color3.fromRGB(242, 245, 248),
		logoColor = of:GetAttribute("LogoColor") or Color3.fromRGB(16, 22, 34), accentColor = of:GetAttribute("AccentColor") or Color3.fromRGB(34, 197, 94),
		shoeColor = of:GetAttribute("ShoeColor") or Color3.fromRGB(242, 244, 248), sockColor = of:GetAttribute("SockColor") or Color3.fromRGB(244, 246, 249),
		topStyle = tostring(of:GetAttribute("TopStyle") or "Tee"), bottomStyle = tostring(of:GetAttribute("BottomStyle") or "Shorts"), jerseyNumber = tostring(of:GetAttribute("JerseyNumber") or "1"),
	})

	local f = rig:FindFirstChild("GDLayeredOutfit")
	local tn = of:GetAttribute("TopAsset") or (of.Name == "GDStarterWhite" and "GD_WhiteTee" or nil)
	local bn = of:GetAttribute("BottomAsset") or (of.Name == "GDStarterWhite" and "GD_WhiteShorts" or nil)
	local cn = of:GetAttribute("CleatAsset") or "GD_FootballCleats"
	if tn and OutfitUtil.ApplyPbrAsset(rig, tostring(tn), "UpperTorso") then hasTop = true end
	if bn and OutfitUtil.ApplyPbrAsset(rig, tostring(bn), "LowerTorso") then hasBot = true end
	local cs = cn and findAsset(tostring(cn))
	if cs and OutfitUtil.ApplyPbrAsset(rig, tostring(cn), "LeftFoot", true) then
		if not cs:IsA("Accessory") then OutfitUtil.ApplyPbrAsset(rig, tostring(cn), "RightFoot") end
		hasCleats = true
	end
	if f then
		if hasTop then strip(f, { "Shirt_", "Collar", "Slv_", "LSlv_", "GDFront", "GDBack" }) end
		if hasBot then strip(f, { "Shorts_", "Bot_", "Str_", "Pnt_", "Draw" }) end
		if hasCleats then strip(f, { "Cleat_", "Toe_", "Sole_", "Trim_", "L0", "L1", "L2" }, { S = true }) end
		local sa = of:FindFirstChildOfClass("SurfaceAppearance") or findAsset("GD_OutfitPBR")
		if sa and sa:IsA("SurfaceAppearance") then
			for _, d in ipairs(f:GetDescendants()) do if d:IsA("MeshPart") and not d:FindFirstChildOfClass("SurfaceAppearance") then sa:Clone().Parent = d end end
		end
	end

	Skin.SyncFaceParts(rig, sk); rig:SetAttribute("EquippedOutfit", of.Name); return true
end

return OutfitUtil
]=]
uMod.Parent = root
print("[f17_gameplay 05b] Upgraded OutfitUtil with PBR asset-loader hooks.")
