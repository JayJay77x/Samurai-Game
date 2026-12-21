-- Gridiron rig + animations install chunk 1/15: rig install (StarterCharacter). Run chunks in order (edit mode).
--[[
	GridironRigInstall (edit-mode run_code / Command Bar; safe to rerun)
	Makes Workspace["football player rig 2"] the game's StarterCharacter at normal R15 height.
	  * First run: the Workspace rig is moved to ServerStorage.GridironRigSource (kept as the
	    original) and a clone becomes StarterPlayer.StarterCharacter.
	  * Reruns with no rig in Workspace keep the existing StarterCharacter (and any textures on it)
	    and only re-check scale/physics. Putting a new rig in Workspace replaces it.
	Scaling uses Model:ScaleTo (parts, Motor6D C0/C1, attachments) and HipHeight is recomputed
	from the feet. Prints a report.
]]
local CONFIG = {
	SourceName = "football player rig 2",
	TargetHeight = 5.3, -- studs, feet to head top (default R15 is ~5.2-5.4)
	LoadCharacterAppearance = false, -- false: players spawn as this rig, without their avatar accessories
}
local StarterPlayer = game:GetService("StarterPlayer")
local ServerStorage = game:GetService("ServerStorage")
local R15 = { "LowerTorso", "UpperTorso", "Head", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm",
	"RightHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot" }
local BODY = { HumanoidRootPart = true }
for _, n in R15 do
	BODY[n] = true
end
local log = {}
local function note(...)
	local t = table.pack(...)
	for i = 1, t.n do
		t[i] = tostring(t[i])
	end
	table.insert(log, table.concat(t, " "))
end

local function yRange(parts: { BasePart }): (number, number)
	local lo, hi = math.huge, -math.huge
	for _, p in parts do
		local h = p.Size / 2
		for _, sx in { -1, 1 } do
			for _, sy in { -1, 1 } do
				for _, sz in { -1, 1 } do
					local y = (p.CFrame * CFrame.new(h.X * sx, h.Y * sy, h.Z * sz)).Position.Y
					lo, hi = math.min(lo, y), math.max(hi, y)
				end
			end
		end
	end
	return lo, hi
end
local function bodyParts(m: Model): { BasePart }
	local t = {}
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and BODY[d.Name] and d.Name ~= "HumanoidRootPart" then
			table.insert(t, d)
		end
	end
	return t
end

local function manualScale(m: Model, f: number)
	local pivot = m:GetPivot()
	local function sp(cf: CFrame): CFrame
		return cf - cf.Position + cf.Position * f
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			local rel = pivot:ToObjectSpace(d.CFrame)
			d.Size *= f
			d.CFrame = pivot * sp(rel)
		elseif d:IsA("JointInstance") then
			d.C0, d.C1 = sp(d.C0), sp(d.C1)
		elseif d:IsA("Attachment") then
			d.CFrame = sp(d.CFrame)
		elseif d:IsA("SpecialMesh") then
			d.Scale *= f
			d.Offset *= f
		end
	end
end

-- 1. find the rig
local ws = workspace:FindFirstChild(CONFIG.SourceName)
local stash = ServerStorage:FindFirstChild("GridironRigSource")
local current = StarterPlayer:FindFirstChild("StarterCharacter")
local rig: Model
if ws and ws:IsA("Model") then
	if not stash then
		stash = Instance.new("Folder")
		stash.Name = "GridironRigSource"
		stash.Parent = ServerStorage
	end
	local old = stash:FindFirstChild(CONFIG.SourceName)
	if old then
		old:Destroy()
	end
	ws.Parent = stash
	for _, d in ws:GetDescendants() do
		d.Archivable = true
	end
	ws.Archivable = true
	if current then
		current:Destroy()
	end
	rig = ws:Clone()
	note("Moved Workspace rig to ServerStorage.GridironRigSource; new StarterCharacter cloned from it")
elseif current and current:IsA("Model") then
	rig = current
	note("Using existing StarterPlayer.StarterCharacter (no rig in Workspace)")
elseif stash and stash:FindFirstChild(CONFIG.SourceName) then
	rig = stash[CONFIG.SourceName]:Clone()
	note("Rebuilt StarterCharacter from ServerStorage.GridironRigSource")
else
	error("[GridironRig] Workspace['" .. CONFIG.SourceName .. "'] not found (and no StarterCharacter or stash)")
end
rig.Name = "StarterCharacter"
rig.Parent = StarterPlayer

local hum = rig:FindFirstChildOfClass("Humanoid")
local hrp = rig:FindFirstChild("HumanoidRootPart")
assert(hum, "[GridironRig] rig has no Humanoid")
assert(hrp and hrp:IsA("BasePart"), "[GridironRig] rig has no HumanoidRootPart")
if hum.RigType ~= Enum.HumanoidRigType.R15 then
	note("WARNING: Humanoid.RigType was", hum.RigType.Name, "- set to R15")
	hum.RigType = Enum.HumanoidRigType.R15
end
rig.PrimaryPart = hrp

-- 2. scale to player height
local lo, hi = yRange(bodyParts(rig))
local height = hi - lo
local factor = CONFIG.TargetHeight / height
if math.abs(factor - 1) > 0.02 then
	local ok, err = pcall(function()
		local m = rig :: any
		m:ScaleTo(m:GetScale() * factor)
	end)
	if not ok then
		note("Model:ScaleTo unavailable (" .. string.match(tostring(err), "[^\n]*") .. ") - manual scaling")
		manualScale(rig, factor)
	end
	lo, hi = yRange(bodyParts(rig))
	note(string.format("Scaled x%.4f: %.2f -> %.2f studs tall", factor, height, hi - lo))
else
	note(string.format("Height already %.2f studs - no rescale", height))
end

-- 3. humanoid + physics
local feet = {}
for _, n in { "LeftFoot", "RightFoot" } do
	local f = rig:FindFirstChild(n)
	if f and f:IsA("BasePart") then
		table.insert(feet, f)
	end
end
local footLo = if #feet > 0 then (yRange(feet)) else lo
local hrpCF = (hrp :: BasePart).CFrame
hum.HipHeight = math.round(((hrpCF.Position.Y - (hrp :: BasePart).Size.Y / 2) - footLo) * 1000) / 1000
hum.AutomaticScalingEnabled = false
local unanchored, extras = 0, 0
for _, d in rig:GetDescendants() do
	if d:IsA("BasePart") then
		if d.Anchored then
			d.Anchored = false
			unanchored += 1
		end
		if BODY[d.Name] then
			d.Massless = false
		else
			d.Massless, d.CanCollide = true, false
			extras += 1
		end
	end
end
local root = hrp :: BasePart
root.Transparency = 1
root.CanCollide = true

-- 4. joint check: every R15 part driven by its Motor6D, extra parts attached to the body
local motors = {}
for _, m in rig:GetDescendants() do
	if m:IsA("Motor6D") and m.Part1 then
		motors[m.Part1.Name] = m
	end
end
local missing = {}
for _, n in R15 do
	if not rig:FindFirstChild(n) then
		table.insert(missing, n .. " (part)")
	elseif not motors[n] then
		table.insert(missing, n .. " (Motor6D)")
	end
end
local connected = { root }
local function isConnected(p)
	for _, c in connected do
		if c == p then
			return true
		end
	end
	return false
end
local changed = true
while changed do
	changed = false
	for _, d in rig:GetDescendants() do
		if d:IsA("JointInstance") or d:IsA("WeldConstraint") then
			local a, b = (d :: any).Part0, (d :: any).Part1
			if a and b and isConnected(a) ~= isConnected(b) then
				table.insert(connected, if isConnected(a) then b else a)
				changed = true
			end
		end
	end
end
local welded = 0
for _, d in rig:GetDescendants() do
	if d:IsA("BasePart") and not isConnected(d) then
		local best, dist = nil, math.huge
		for _, n in R15 do
			local p = rig:FindFirstChild(n)
			if p and p:IsA("BasePart") then
				local dd = (p.CFrame.Position - d.CFrame.Position).Magnitude
				if dd < dist then
					best, dist = p, dd
				end
			end
		end
		if best then
			local w = Instance.new("WeldConstraint")
			w.Name = "GridironWeld"
			w.Part0, w.Part1 = best, d
			w.Parent = d
			welded += 1
		end
	end
end
StarterPlayer.LoadCharacterAppearance = CONFIG.LoadCharacterAppearance

rig:SetAttribute("GridironRig", true)
rig:SetAttribute("SourceHeight", math.round(height * 1000) / 1000)
note(string.format("HipHeight %.3f | %d parts unanchored | %d non-body parts made massless/non-colliding | %d welded to body",
	hum.HipHeight, unanchored, extras, welded))
note(#missing == 0 and "All 15 R15 parts have Motor6Ds" or ("MISSING: " .. table.concat(missing, ", ")))
note("StarterPlayer.LoadCharacterAppearance =", StarterPlayer.LoadCharacterAppearance)
print("[GridironRig]\n  " .. table.concat(log, "\n  "))
