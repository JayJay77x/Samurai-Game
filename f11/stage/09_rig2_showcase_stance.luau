local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local stage = workspace:FindFirstChild("GridironShowcaseStage")
local rig = stage and stage:FindFirstChild("ShowcaseRig")
assert(rig and rig:GetAttribute("Rig2Showcase"), "Run updated stage chunk 06 with football player rig 2 first.")

local scripts = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
local name = "GridironRig2Stance"
local stance = Instance.new("LocalScript")
stance.Name = name
stance.Source = [==[
local run = game:GetService("RunService")
local period = 5.6
local tau = 2 * math.pi
local rad = math.rad

local parents = {
	UpperTorso = "LowerTorso",
	Head = "UpperTorso",
	LeftUpperArm = "UpperTorso",
	RightUpperArm = "UpperTorso",
	LeftLowerArm = "LeftUpperArm",
	RightLowerArm = "RightUpperArm",
	LeftHand = "LeftLowerArm",
	RightHand = "RightLowerArm",
}
local order = { "UpperTorso", "Head", "LeftUpperArm", "RightUpperArm",
	"LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand" }
local planted = { "HumanoidRootPart", "LeftUpperLeg", "RightUpperLeg",
	"LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot" }

local function prepare(rig)
	local parts, frames, motors, links, body, joints = {}, {}, {}, {}, {}, {}
	for _, name in ipairs(order) do
		local part = rig:FindFirstChild(name)
		if not part or not part:IsA("BasePart") or not part.Anchored then return end
		body[name] = part
	end
	local base = rig:FindFirstChild("LowerTorso")
	if not base or not base:IsA("BasePart") or not base.Anchored then return end
	body.LowerTorso = base

	for _, node in ipairs(rig:GetDescendants()) do
		if node:IsA("Motor6D") then
			local child = node.Part1
			if child and node.Part0 and node.Part0 == body[parents[child.Name]] then
				motors[child] = node
			end
		elseif node:IsA("WeldConstraint") or node:IsA("JointInstance") then
			local a, b = node.Part0, node.Part1
			if a and b and a:IsDescendantOf(rig) and b:IsDescendantOf(rig) then
				links[a] = links[a] or {}
				links[b] = links[b] or {}
				table.insert(links[a], b)
				table.insert(links[b], a)
			end
		end
	end

	local index = { [base] = 0 }
	for _, name in ipairs(planted) do
		local part = rig:FindFirstChild(name)
		if not part or not part:IsA("BasePart") or not part.Anchored then return end
		index[part] = 0
	end
	for _, name in ipairs(order) do
		local part, parent = body[name], body[parents[name]]
		local motor = motors[part]
		if not motor then return end
		local pivot = CFrame.new(motor.C0.Position)
		table.insert(parts, part)
		index[part] = #parts
		joints[#parts] = { index[parent], pivot, (parent.CFrame * pivot):ToObjectSpace(part.CFrame) }
	end
	local i = 1
	while i <= #parts do
		local part = parts[i]
		for _, follower in ipairs(links[part] or {}) do
			if not index[follower] and follower.Anchored then
				table.insert(parts, follower)
				index[follower] = #parts
				joints[#parts] = { i, CFrame.identity, part.CFrame:ToObjectSpace(follower.CFrame) }
			end
		end
		i += 1
	end
	local shoulderDrop = body.UpperTorso.Size.Y * 0.10

	return function(t)
		local phase = (t % period) / period * tau
		local entry = math.min(t / 0.55, 1)
		local blend = entry * entry * (3 - 2 * entry)
		local turn, breath = math.sin(phase), math.sin(2 * phase + 0.5)
		local function angle(degrees) return rad(degrees * blend) end
		local rotations = {
			CFrame.fromOrientation(angle(-3 + breath), angle(17 * turn), angle(2.2 * turn)),
			CFrame.identity,
			CFrame.fromOrientation(angle(5 + 2 * turn), 0, angle(-27 + 1.5 * breath)),
			CFrame.fromOrientation(angle(9 - 2 * turn), 0, angle(28 + 1.5 * breath)),
			CFrame.Angles(angle(15 - 2 * turn), 0, 0),
			CFrame.Angles(angle(19 + 2 * turn), 0, 0),
		}
		for i, joint in ipairs(joints) do
			local parent = frames[joint[1]] or base.CFrame
			if i == 3 or i == 4 then parent *= CFrame.new(0, -shoulderDrop * blend, 0) end
			frames[i] = parent * joint[2] * (rotations[i] or CFrame.identity) * joint[3]
		end
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

local currentRig, update, elapsed
run:BindToRenderStep("GridironRig2Stance", Enum.RenderPriority.Camera.Value + 1, function(dt)
	local stage = workspace:FindFirstChild("GridironShowcaseStage")
	local rig = stage and stage:FindFirstChild("ShowcaseRig")
	if not rig or not rig:GetAttribute("Rig2Showcase") then
		currentRig, update = nil, nil
		return
	end
	if rig ~= currentRig then
		update = prepare(rig)
		if not update then return end
		currentRig, elapsed = rig, 0
	end
	update(elapsed)
	elapsed += dt
end)
]==]

local old = scripts:FindFirstChild(name)
if old then old:Destroy() end
stance.Parent = scripts
print("[GridironBackdrop][09] Installed the planted rig 2 showcase loop.")
