-- Apply in Studio Edit mode after f17_hub and the P0 grounding patch.
if game:GetService("RunService"):IsRunning() then return end

local sg = game:GetService("StarterGui")
local sp = game:GetService("StarterPlayer")
local gui = sg:FindFirstChild("GridironUI")
local mods = gui and gui:FindFirstChild("GridironUIModules")
local stage = mods and mods:FindFirstChild("StageAndViewport")
local sps = sp:FindFirstChild("StarterPlayerScripts")
local legacy = sps and sps:FindFirstChild("GridironShowcaseCamera")

if not (stage and stage:IsA("ModuleScript")) then
	warn("[f17_bugfix 03] StageAndViewport not found; install f17_hub first.")
	return
end

local function replace(src, anchor, replacement)
	local first, last = string.find(src, anchor, 1, true)
	if first then return string.sub(src, 1, first - 1) .. replacement .. string.sub(src, last + 1) end
	return nil
end

local oldRelease = [=[	local cam = workspace.CurrentCamera
	if not cam then return end
	if not active then
		cam.CameraType = Enum.CameraType.Custom
		local hum = P.LocalPlayer and P.LocalPlayer.Character and P.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then cam.CameraSubject = hum end
		return
	end]=]
local newRelease = [=[	if not active then
		-- f17_bugfix:park_camera_release
		local function release()
			local cam, player = workspace.CurrentCamera, P.LocalPlayer
			local char = player and player.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if not (cam and hum and root and root:IsA("BasePart")) then return false end
			if (cam.CFrame.Position - root.Position).Magnitude > math.max(128, player.CameraMaxZoomDistance + 8) then
				local focus = root.Position + V3(0, 2, 0)
				cam.Focus = CFrame.new(focus)
				cam.CFrame = CFrame.lookAt((root.CFrame * CFrame.new(0, 4, 12)).Position, focus)
			end
			cam.FieldOfView = 70
			cam.CameraSubject = hum
			cam.CameraType = Enum.CameraType.Custom
			return true
		end
		if not release() then
			camConn = RS.RenderStepped:Connect(function()
				if release() and camConn then camConn:Disconnect(); camConn = nil end
			end)
		end
		return
	end]=]

local function installHubOrbit(src)
	if string.find(src, "-- f17_bugfix:rig2_hub_orbit", 1, true) then return src end
	src = replace(src, "local rig = findStageRig(stage); if rig then rh().groundRig(stage, rig) end", [=[-- f17_bugfix:rig2_hub_orbit
	local rig = findStageRig(stage)
	local planted = rig and rig:GetAttribute("Rig2Showcase")
	if rig and not planted then rh().groundRig(stage, rig) end
	local orbit = planted and script.Parent.Parent:GetAttribute("GridironRig2Orbit")
	local function withOrbit(base: CFrame): CFrame
		if not orbit then return base end
		return orbit * CFrame.new(orbit.Position):ToObjectSpace(base)
	end]=])
	src = src and replace(src, "return cp.CFrame end", "return withOrbit(cp.CFrame) end")
	src = src and replace(src, "return CFrame.lookAt(pos + front", "return withOrbit(CFrame.lookAt(pos + front")
	src = src and replace(src, "pos - cr * xs + V3(0, ly, 0))", "pos - cr * xs + V3(0, ly, 0)))")
	return src and replace(src, "function M.setShowcaseCamera(active: boolean)", [=[function M.setShowcaseCamera(active: boolean)
	script.Parent.Parent:SetAttribute("GridironHubOwnsCamera", active)]=])
end

local function installLegacyOrbit(src)
	if string.find(src, "-- f17_bugfix:rig2_orbit_provider", 1, true) then return src end
	src = replace(src, "\n\tcam.CameraType = Enum.CameraType.Scriptable", "")
	return src and replace(src, [=[	local view = curCF
	if planted then
		orbitYaw += (homeYaw - yawOffset - orbitYaw) * alpha
		local pivot = CFrame.new(basePos)
		view = pivot * CFrame.Angles(0, orbitYaw, 0) * pivot:ToObjectSpace(curCF)
	end
	cam.CFrame = view
	cam.FieldOfView = curFOV]=], [=[	-- f17_bugfix:rig2_orbit_provider
	local view = curCF
	local hubOwnsCamera = planted and gui and gui:GetAttribute("GridironHubOwnsCamera")
	if planted then
		orbitYaw += (homeYaw - yawOffset - orbitYaw) * alpha
		local pivot = CFrame.new(basePos)
		local orbit = pivot * CFrame.Angles(0, orbitYaw, 0)
		if hubOwnsCamera then
			gui:SetAttribute("GridironRig2Orbit", orbit)
		else
			view = orbit * pivot:ToObjectSpace(curCF)
		end
	end
	if not hubOwnsCamera then
		cam.CameraType = Enum.CameraType.Scriptable
		cam.CFrame = view
		cam.FieldOfView = curFOV
	end]=])
end

local stageSrc = stage.Source
if not string.find(stageSrc, "-- f17_bugfix:park_camera_release", 1, true) then
	stageSrc = replace(stageSrc, oldRelease, newRelease)
	if not stageSrc then
		warn("[f17_bugfix 03] StageAndViewport camera release anchor not found; no scripts changed.")
		return
	end
end

local legacySrc
if legacy and legacy:IsA("LocalScript") then
	legacySrc = legacy.Source
	if not string.find(legacySrc, "-- f17_bugfix:park_camera_yield", 1, true) then
		legacySrc = replace(legacySrc, [=[	pollGridironUI()
	if not active then return end]=], [=[	pollGridironUI()
	if not active then return end
	-- f17_bugfix:park_camera_yield
	local gui = playerGui:FindFirstChild("GridironUI")
	local root = gui and gui:FindFirstChild("Root")
	if root and root:IsA("GuiObject") and not root.Visible then return end]=])
		if not legacySrc then
			warn("[f17_bugfix 03] GridironShowcaseCamera render anchor not found; no scripts changed.")
			return
		end
	end
end

if legacySrc and string.find(legacySrc, "local orbitYaw = 0", 1, true) then
	stageSrc, legacySrc = installHubOrbit(stageSrc), installLegacyOrbit(legacySrc)
	if not (stageSrc and legacySrc) then
		warn("[f17_bugfix 03] Rig 2 orbit anchors not found; no scripts changed.")
		return
	end
end

if stage.Source ~= stageSrc then stage.Source = stageSrc end
if legacySrc and legacy.Source ~= legacySrc then legacy.Source = legacySrc end
print("[f17_bugfix 03] Park camera handoff ready.")
