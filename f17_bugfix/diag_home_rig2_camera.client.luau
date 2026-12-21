-- Paste into the Studio client Command Bar during Play, then go Home → Park → Home.
local run = game:GetService("RunService")
local player = game:GetService("Players").LocalPlayer
if not (run:IsStudio() and run:IsRunning() and run:IsClient() and player) then
	warn("[Gridiron diag] Run on the Studio Play client, not Edit or Server.")
	return
end

local function child(parent, name)
	return parent and parent:FindFirstChild(name)
end

local function part(parent, name)
	local obj = child(parent, name)
	return obj and obj:IsA("BasePart") and obj or nil
end

local function number(value)
	return value ~= nil and ("%.4f"):format(value) or "n/a"
end

local function gap(p, params, sole)
	if not (p and params) then return nil end
	local up = Vector3.new(0, 4, 0)
	local hit = workspace:Raycast(p.Position + up, Vector3.new(0, -24, 0), params)
	if not hit then return nil end
	local half = 0
	if sole then
		local cf, size = p.CFrame, p.Size
		half = (math.abs(cf.RightVector.Y) * size.X + math.abs(cf.UpVector.Y) * size.Y
			+ math.abs(cf.LookVector.Y) * size.Z) / 2
	end
	return p.Position.Y - half - hit.Position.Y
end

local previousRig, previousPose
for sample = 1, 40 do
	local gui = child(child(player, "PlayerGui"), "GridironUI")
	local root = child(gui, "Root")
	local enabled = gui and gui:IsA("ScreenGui") and gui.Enabled
	local visible = root and root:IsA("GuiObject") and root.Visible
	local hubOwns = gui and gui:GetAttribute("GridironHubOwnsCamera")
	local orbit = gui and gui:GetAttribute("GridironRig2Orbit") ~= nil
	local playerRoot = part(player.Character, "HumanoidRootPart")
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	local cam = workspace.CurrentCamera
	local subject = cam and cam.CameraSubject
	local dist = cam and playerRoot and (cam.CFrame.Position - playerRoot.Position).Magnitude
	local hint = "unknown"
	if cam and cam.CameraType == Enum.CameraType.Custom and hum and subject == hum then
		hint = "gameplay"
	elseif cam and cam.CameraType == Enum.CameraType.Scriptable then
		if enabled and visible and hubOwns then
			hint = orbit and "hub+rig2-orbit" or "hub"
		elseif not (enabled and visible) then
			hint = "scriptable-with-home-hidden"
		else
			hint = "showcase-writer-unconfirmed"
		end
	end

	local stage = child(workspace, "GridironShowcaseStage")
	local rig = child(stage, "ShowcaseRig")
	local rigRoot = part(rig, "HumanoidRootPart")
	local lower, chest = part(rig, "LowerTorso"), part(rig, "UpperTorso")
	local pose = lower and chest and lower.CFrame:ToObjectSpace(chest.CFrame)
	local motion = "n/a"
	if rig == previousRig and pose and previousPose then
		local delta = previousPose:ToObjectSpace(pose)
		local _, angle = delta:ToAxisAngle()
		motion = (delta.Position.Magnitude > 0.0001 or math.abs(angle) > 0.0001) and "moving" or "still"
	end
	previousRig, previousPose = rig, pose
	local turf = child(stage, "TurfField") or child(stage, "Turf")
	local params
	if turf then
		params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { turf }
		params.RespectCanCollide = true
	end
	local stance = child(child(player, "PlayerScripts"), "GridironRig2Stance")
	local courts = child(child(child(workspace, "Map"), "Park"), "Courts")
	print(("[Gridiron diag %02d/40] Home Enabled=%s Root.Visible=%s | camera=%s subject=%s HRP_distance=%s ownerHint=%s hubFlag=%s orbitFlag=%s"
		.. " | rig=%s Rig2=%s turfGap(root/L/R)=%s/%s/%s stanceEnabled=%s chest=%s | parkCourtsDescendants=%s streaming=%s")
		:format(sample, tostring(enabled), tostring(visible), tostring(cam and cam.CameraType),
			subject and subject:GetFullName() or "nil", number(dist), hint, tostring(hubOwns), tostring(orbit),
			tostring(rig ~= nil), tostring(rig and rig:GetAttribute("Rig2Showcase")),
			number(gap(rigRoot, params, false)), number(gap(part(rig, "LeftFoot"), params, true)),
			number(gap(part(rig, "RightFoot"), params, true)), tostring(stance and stance:IsA("LocalScript") and stance.Enabled),
			motion, tostring(courts and #courts:GetDescendants()), tostring(workspace.StreamingEnabled)))
	if sample < 40 then task.wait(0.25) end
end
print("[Gridiron diag] Done (40 samples).")
