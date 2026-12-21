-- 06_showcase_rig_and_camera_markers.luau
-- Edit-mode chunk 6/8: Places the live Studio-editable ShowcaseRig grounded flush on
-- the stadium turf at RigStandPoint (cloning football player rig 2 / StarterCharacter
-- without modifying them), creates editable CameraMarkers (Cam_Home, Cam_Creator,
-- Cam_Face), and points Studio's CurrentCamera at Cam_Home for immediate preview.

local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")
local ServerStorage = game:GetService("ServerStorage")

if (game.PlaceId ~= 113912396823399 and game.PlaceId ~= 0) or RunService:IsRunning() then
	warn("[GridironBackdrop][06] Run in Studio Edit mode on Gridiron (PlaceId 113912396823399) only.")
	return
end

local stage = workspace:FindFirstChild("GridironShowcaseStage")
if not stage then
	error("[GridironBackdrop][06] Run 01_turf_field_and_yardlines.luau first.")
end

local ORIGIN = Vector3.new(
	stage:GetAttribute("OriginX") or 0,
	stage:GetAttribute("OriginY") or 220,
	stage:GetAttribute("OriginZ") or 4000
)

local standPoint = stage:FindFirstChild("RigStandPoint")
local standCF = standPoint and standPoint.CFrame or (CFrame.new(ORIGIN) * CFrame.Angles(0, math.rad(-8), 0))

local oldRig = stage:FindFirstChild("ShowcaseRig")
local rigName = "football player rig 2"
local stash = ServerStorage:FindFirstChild("GridironRigSource")
local function findModel(parent, name)
	local model = parent and parent:FindFirstChild(name)
	return model and model:IsA("Model") and model or nil
end
local rig2 = findModel(workspace, rigName) or findModel(StarterPlayer, "StarterCharacter")
	or findModel(stash, rigName)
local sourceRig = rig2 or (stash and stash:IsA("Model") and stash)

local function stageTurfY()
	local turf = stage:FindFirstChild("TurfField") or stage:FindFirstChild("Turf")
	if not turf then return ORIGIN.Y end
	-- The legacy hub scans TurfField bounds for support. Keep nonphysical paint out of that scan.
	for _, name in ipairs({ "YardLines", "HashMarks" }) do
		local markings = turf:FindFirstChild(name)
		if markings and markings:IsA("Folder") then markings.Parent = stage end
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { turf }
	params.RespectCanCollide = true
	local hit = workspace:Raycast(standCF.Position + Vector3.new(0, 8, 0), Vector3.new(0, -24, 0), params)
	return hit and hit.Position.Y or ORIGIN.Y
end

if sourceRig then
	local isRig2 = sourceRig == rig2
	local archivable = sourceRig.Archivable
	sourceRig.Archivable = true
	local clone = sourceRig:Clone()
	sourceRig.Archivable = archivable
	clone.Name = "ShowcaseRig"
	clone:SetAttribute("Rig2Showcase", isRig2)

	for _, desc in ipairs(clone:GetDescendants()) do
		if desc:IsA("BaseScript") then
			desc:Destroy()
		elseif desc:IsA("BasePart") then
			desc.Anchored = true
			desc.CanCollide = false
			desc.CastShadow = true
		end
	end

	local hum = clone:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		if isRig2 then
			hum.EvaluateStateMachine = false
			hum.AutomaticScalingEnabled = false
		end
	end

	local hrp = clone:FindFirstChild("HumanoidRootPart") or clone.PrimaryPart
	if hrp then
		clone.PrimaryPart = hrp
	end

	local yaw = math.rad(-8)
	if isRig2 then
		local towardHome = Vector3.new(-3.2, 0, 10.8)
		yaw += math.atan2(-towardHome.X, -towardHome.Z)
	end
	local targetYaw = CFrame.new(standCF.Position) * CFrame.Angles(0, yaw, 0)
	clone:PivotTo(targetYaw + Vector3.new(0, 3.0, 0))

	local function halfHeight(part)
		local cf, half = part.CFrame, part.Size / 2
		return math.abs(cf.RightVector.Y) * half.X
			+ math.abs(cf.UpVector.Y) * half.Y + math.abs(cf.LookVector.Y) * half.Z
	end
	local function bodyPart(name)
		local part = clone:FindFirstChild(name)
		return part and part:IsA("BasePart") and part
	end
	local left, right, head = bodyPart("LeftFoot"), bodyPart("RightFoot"), bodyPart("Head")
	local bboxCF, bboxSize = clone:GetBoundingBox()
	local lowestY, height = bboxCF.Position.Y - bboxSize.Y * 0.5, bboxSize.Y
	if isRig2 and left and right and head then
		local function soleY(foot) return foot.Position.Y - halfHeight(foot) end
		local ly, ry = soleY(left), soleY(right)
		height = head.Position.Y + halfHeight(head) - math.min(ly, ry)
		if height > 0 and math.abs(5.3 / height - 1) > 0.02 then
			clone:ScaleTo(clone:GetScale() * 5.3 / height)
			ly, ry, height = soleY(left), soleY(right), 5.3
		end
		lowestY = math.min(ly, ry)
		if math.abs(ly - ry) > 0.01 then
			warn("[GridironBackdrop][06] Rig 2 bind soles are uneven; check both cleats on the turf.")
		end
	end
	local turfY = isRig2 and stageTurfY() or (ORIGIN.Y + 0.02)
	local deltaY = turfY - lowestY
	clone:PivotTo(clone:GetPivot() + Vector3.new(0, deltaY, 0))
	clone:SetAttribute("GroundedTurfY", turfY)
	clone:SetAttribute("BasePivotY", clone:GetPivot().Position.Y)
	if oldRig then oldRig:Destroy() end
	clone.Parent = stage

	print(string.format("[GridironBackdrop][06] Placed ShowcaseRig from %s (height=%.2f, grounded Y=%.2f).",
		sourceRig:GetFullName(), height, turfY))
else
	warn("[GridironBackdrop][06] No StarterCharacter or 'football player rig 2' found; will sync at runtime.")
end

local camFolder = stage:FindFirstChild("CameraMarkers")
if camFolder then
	camFolder:ClearAllChildren()
else
	camFolder = Instance.new("Folder")
	camFolder.Name = "CameraMarkers"
	camFolder.Parent = stage
end

local function makeCamMarker(name, posOffset, lookOffset, fov, note)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Transparency = 1
	p.Size = Vector3.new(1, 1, 1.5)
	p.CFrame = CFrame.lookAt(ORIGIN + posOffset, ORIGIN + lookOffset)
	p:SetAttribute("FOV", fov)
	p:SetAttribute("Description", note)
	p.Parent = camFolder
	return p
end

-- Main Hub framing: player on right third (~69% X), 2x2 cards float over live turf on left
local camHome = makeCamMarker(
	"Cam_Home",
	Vector3.new(-3.2, 3.30, 10.8),
	Vector3.new(-2.7, 3.05, 0.0),
	40,
	"Main Hub framing: player on right third over live night stadium turf"
)

-- Build Creator framing: player dead-center full body between left & right panels
makeCamMarker(
	"Cam_Creator",
	Vector3.new(0.0, 3.25, 11.4),
	Vector3.new(0.0, 2.95, 0.0),
	40,
	"Build Creator framing: player centered full-body with drag-to-rotate"
)

-- Look / Face close-up framing: head and upper shoulders with stadium bokeh behind
makeCamMarker(
	"Cam_Face",
	Vector3.new(0.0, 4.75, 4.2),
	Vector3.new(0.0, 4.65, 0.0),
	34,
	"Look/Face close-up framing: head and upper shoulders"
)

local cam = workspace.CurrentCamera
if cam then
	cam.CameraType = Enum.CameraType.Fixed
	cam.FieldOfView = camHome:GetAttribute("FOV") or 40
	cam.CFrame = camHome.CFrame
	cam.CameraType = Enum.CameraType.Custom
end

print("[GridironBackdrop][06] Created CameraMarkers (Cam_Home, Cam_Creator, Cam_Face) and framed Studio camera.")
