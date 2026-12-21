-- Studio Command Bar, Edit mode. Repair the playable template in place.
assert(not game:GetService("RunService"):IsRunning(), "Stop Play before repairing StarterCharacter")
local starter = game:GetService("StarterPlayer")
local rig = starter:FindFirstChild("StarterCharacter")
assert(rig and rig:IsA("Model"), "No StarterPlayer.StarterCharacter model")
local humanoid = rig:FindFirstChildOfClass("Humanoid")
assert(humanoid and humanoid.RigType == Enum.HumanoidRigType.R15, "Expected an R15 humanoid")

local joints = {
	{ "Root", "HumanoidRootPart", "LowerTorso" },
	{ "Waist", "LowerTorso", "UpperTorso" },
	{ "Neck", "UpperTorso", "Head" },
	{ "LeftShoulder", "UpperTorso", "LeftUpperArm" },
	{ "LeftElbow", "LeftUpperArm", "LeftLowerArm" },
	{ "LeftWrist", "LeftLowerArm", "LeftHand" },
	{ "RightShoulder", "UpperTorso", "RightUpperArm" },
	{ "RightElbow", "RightUpperArm", "RightLowerArm" },
	{ "RightWrist", "RightLowerArm", "RightHand" },
	{ "LeftHip", "LowerTorso", "LeftUpperLeg" },
	{ "LeftKnee", "LeftUpperLeg", "LeftLowerLeg" },
	{ "LeftAnkle", "LeftLowerLeg", "LeftFoot" },
	{ "RightHip", "LowerTorso", "RightUpperLeg" },
	{ "RightKnee", "RightUpperLeg", "RightLowerLeg" },
	{ "RightAnkle", "RightLowerLeg", "RightFoot" },
}
local body, named = {}, {}
for _, joint in joints do
	for _, name in { joint[2], joint[3] } do
		local part = rig:FindFirstChild(name)
		assert(part and part:IsA("BasePart"), "Missing R15 body part: " .. name)
		body[name] = part
	end
	named[joint[1]] = rig[joint[3]]
end

local descendants = rig:GetDescendants()
local keep, edits = {}, {}
for _, joint in joints do
	local name, a, b = joint[1], rig[joint[2]], rig[joint[3]]
	local found
	for _, item in descendants do
		if item:IsA("Motor6D") and item.Part0 == a and item.Part1 == b then
			if not found or (item.Enabled and not found.Enabled) then found = item end
		end
	end
	if found then
		table.insert(keep, found)
	end
	local pivot
	if not found then
		local attachmentName = name .. "RigAttachment"
		for _, part in { b, a } do
			local attachment = part:FindFirstChild(attachmentName)
			if attachment and attachment:IsA("Attachment") then
				pivot = part.CFrame * attachment.CFrame
				break
			end
		end
		if not pivot and name == "Neck" then
			pivot = b.CFrame * CFrame.new(0, -b.Size.Y / 2, 0)
		end
		assert(pivot, "Cannot restore " .. name .. ": no motor or " .. attachmentName)
	end
	table.insert(edits, { name = name, a = a, b = b, motor = found, pivot = pivot })
end

local remove = {}
local function isBody(part)
	return part and body[part.Name] == part
end
for _, item in descendants do
	if item:IsA("JointInstance") or item:IsA("WeldConstraint") then
		local a, b = item.Part0, item.Part1
		if isBody(a) and isBody(b) and not table.find(keep, item) then
			assert(item:IsA("Motor6D") or item.Name == "GridironWeld",
				"Unexpected rigid body joint: " .. item:GetFullName())
			table.insert(remove, item)
		elseif item:IsA("Motor6D") and named[item.Name] and (not a or not b) then
			table.insert(remove, item)
		end
	end
end

for _, item in remove do item:Destroy() end
local restored = 0
for _, edit in edits do
	local motor = edit.motor
	if not motor then
		motor = Instance.new("Motor6D")
		motor.C0 = edit.a.CFrame:ToObjectSpace(edit.pivot)
		motor.C1 = edit.b.CFrame:ToObjectSpace(edit.pivot)
		motor.Part0, motor.Part1 = edit.a, edit.b
		motor.Parent = edit.b
		restored += 1
	end
	motor.Name = edit.name
	motor.Transform = CFrame.identity
	motor.Enabled = true
end
for _, part in body do part.Anchored = false end
if not humanoid:FindFirstChildOfClass("Animator") then
	local animator = Instance.new("Animator")
	animator.Parent = humanoid
end
print(("[Player animation] 15 R15 motors ready (%d rebuilt, %d stale joints removed)"):format(restored, #remove))
