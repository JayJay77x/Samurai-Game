-- f17_hub/07_stage_and_viewport.luau
-- Replaces StageAndViewport (HRP+Head framing, CameraMarkers + streaming, full-screen fit).

local StarterGui = game:GetService("StarterGui")
local mods = StarterGui:WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local oldSv = mods:FindFirstChild("StageAndViewport")
if oldSv then oldSv:Destroy() end

local stageSrc = [=[
local Players, SP, UIS = game:GetService("Players"), game:GetService("StarterPlayer"), game:GetService("UserInputService")
local RunService, GuiService = game:GetService("RunService"), game:GetService("GuiService")
local M = {}
local camConn: RBXScriptConnection? = nil

local function rigFront(model: Model): Vector3
	local hrp = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
	local v = (hrp and hrp:IsA("BasePart")) and hrp.CFrame.LookVector or Vector3.new(0, 0, -1)
	v = Vector3.new(v.X, 0, v.Z)
	return (v.Magnitude > 0.01) and v.Unit or Vector3.new(0, 0, -1)
end

local function frameModel(clone: Model, cam: Camera, yawDeg: number, zoom: number, yShift: number)
	local hrp = clone:FindFirstChild("HumanoidRootPart") or clone.PrimaryPart
	local head = clone:FindFirstChild("Head")
	local center: Vector3
	local bodyH = 5.3
	if hrp and hrp:IsA("BasePart") then
		for _, d in ipairs(clone:GetDescendants()) do
			if d:IsA("BasePart") and (d.Position - hrp.Position).Magnitude > 6.5 then d:Destroy() end
		end
		center = hrp.Position
		if head and head:IsA("BasePart") then bodyH = math.clamp((head.Position.Y - hrp.Position.Y) * 3.4, 4.8, 7.2) end
	else
		local cf, sz = clone:GetBoundingBox(); center = cf.Position; bodyH = math.clamp(sz.Y, 4.8, 7.2)
	end
	cam.FieldOfView = 36
	local dist = ((bodyH * 0.56) / math.tan(math.rad(18))) * zoom
	local dir = CFrame.Angles(0, math.rad(yawDeg), 0):VectorToWorldSpace(rigFront(clone))
	local look = center + Vector3.new(0, bodyH * (0.04 + yShift), 0)
	cam.CFrame = CFrame.lookAt(look + dir * dist + Vector3.new(0, bodyH * 0.06, 0), look)
end

function M.refreshViewport(vp: ViewportFrame, yawDeg: number?): Model?
	if not vp then return nil end
	for _, ch in ipairs(vp:GetChildren()) do
		if ch:IsA("WorldModel") or ch:IsA("Model") or ch:IsA("Camera") then ch:Destroy() end
	end
	local wm = Instance.new("WorldModel"); wm.Name = "WorldModel"; wm.Parent = vp
	local cam = Instance.new("Camera"); cam.Name = "ViewportCamera"; cam.FieldOfView = 36; cam.Parent = vp
	vp.CurrentCamera = cam

	local src: Instance? = SP:FindFirstChild("StarterCharacter") or (Players.LocalPlayer and Players.LocalPlayer.Character)
	if not src then return nil end
	local prev = src.Archivable; src.Archivable = true
	local clone = src:Clone(); src.Archivable = prev
	if not (clone and clone:IsA("Model")) then return nil end
	for _, d in ipairs(clone:GetDescendants()) do
		if d:IsA("BaseScript") or d:IsA("Sound") then d:Destroy()
		elseif d:IsA("BasePart") then d.Anchored = true end
	end
	clone.Name = "PreviewRig"; clone.Parent = wm
	frameModel(clone, cam, yawDeg or 0, 1.18, 0.02)
	return clone
end

function M.refreshAll(pVp: ViewportFrame, sVp: ViewportFrame, pYaw: number, sYaw: number)
	M.refreshViewport(pVp, pYaw); M.refreshViewport(sVp, sYaw)
end

function M.bindDragOrbit(zone: GuiObject, onRotate: (number) -> ())
	local drag, lx = false, 0
	zone.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = true; lx = i.Position.X end
	end)
	UIS.InputChanged:Connect(function(i)
		if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local dx = i.Position.X - lx; lx = i.Position.X; onRotate(dx * 0.55)
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
	end)
end

local function findStageRig(stage: Instance): Model?
	for _, n in ipairs({ "ShowcaseRig", "football player rig 2", "StarterCharacter", "ShowcaseCharacter" }) do
		local m = stage:FindFirstChild(n, true)
		if m and m:IsA("Model") then return m end
	end
	for _, d in ipairs(stage:GetDescendants()) do
		if d:IsA("Model") and (d:FindFirstChildOfClass("Humanoid") or d:FindFirstChild("HumanoidRootPart")) then return d end
	end
	return nil
end

local function computeStageCFrame(): CFrame?
	local stage = workspace:FindFirstChild("GridironShowcaseStage")
	if not stage then return nil end
	local mk = stage:FindFirstChild("CameraMarkers")
	local cp: Instance? = mk and (mk:FindFirstChild("Cam_Home") or mk:FindFirstChild("CameraPart") or mk:FindFirstChild("Home") or mk:FindFirstChildOfClass("BasePart"))
		or stage:FindFirstChild("Cam_Home", true) or stage:FindFirstChild("CameraPart", true) or stage:FindFirstChild("ShowcaseCamera", true)
	if cp and cp:IsA("BasePart") then return cp.CFrame end
	local rig = findStageRig(stage)
	if not rig then return nil end
	local hrp = rig:FindFirstChild("HumanoidRootPart") or rig.PrimaryPart
	local pos = (hrp and hrp:IsA("BasePart")) and hrp.Position or rig:GetPivot().Position
	local f = rigFront(rig)
	local rt = f:Cross(Vector3.yAxis).Unit
	return CFrame.lookAt(pos + f * 11.5 - rt * 2.4 + Vector3.new(0, 1.2, 0), pos - rt * 2.2 + Vector3.new(0, 0.4, 0))
end

function M.setShowcaseCamera(active: boolean)
	if camConn then camConn:Disconnect(); camConn = nil end
	local cam = workspace.CurrentCamera
	if not cam then return end
	if not active then
		cam.CameraType = Enum.CameraType.Custom
		local lp = Players.LocalPlayer
		local hum = lp and lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
		if hum then cam.CameraSubject = hum end
		return
	end
	local streamed = false
	local function apply()
		local c = workspace.CurrentCamera
		local target = computeStageCFrame()
		if c and target then
			if not streamed and workspace.StreamingEnabled and Players.LocalPlayer then
				streamed = true
				task.spawn(pcall, Players.LocalPlayer.RequestStreamAroundAsync, Players.LocalPlayer, target.Position)
			end
			c.CameraType = Enum.CameraType.Scriptable; c.FieldOfView = 42; c.CFrame = target
		end
	end
	apply()
	camConn = RunService.RenderStepped:Connect(apply)
end

function M.fitViewport(root: Frame, sc: UIScale, hdr: Frame, hDiv: Frame?, nav: Frame, views: Frame, grid: Frame, acCard: Frame)
	local cam = workspace.CurrentCamera
	if not cam then return end
	local vp = cam.ViewportSize
	local mob = vp.X < vp.Y
	local s = mob and math.clamp(vp.X / 540, 0.42, 0.92) or math.clamp(math.min(vp.X / 1280, vp.Y / 720), 0.56, 1.12)
	sc.Scale = s; root.Size = UDim2.fromScale(1 / s, 1 / s)
	local pad = mob and 18 or 32
	local sy = math.max(60, math.ceil((GuiService:GetGuiInset().Y + 10) / s))
	hdr.Position = UDim2.fromOffset(pad, sy)
	if hDiv then hDiv.Position = UDim2.fromOffset(pad, sy + 60) end
	nav.Position = UDim2.fromOffset(pad, sy + 64)
	views.Position = UDim2.fromOffset(pad, sy + 118)
	views.Size = UDim2.new(1, -pad * 2, 1, -(sy + 178))
	views.ClipsDescendants = true
	grid.Position = mob and UDim2.new(0, 0, 0.46, 0) or UDim2.fromOffset(0, 0)
	grid.Size = mob and UDim2.new(1, 0, 0.41, 0) or UDim2.new(0.54, 0, 1, 0)
	acCard.AnchorPoint = Vector2.new(mob and 0 or 1, 1)
	acCard.Position = UDim2.new(mob and 0 or 1, 0, 1, 0)
	acCard.Size = mob and UDim2.new(1, 0, 0, 74) or UDim2.new(0.41, 0, 0, 90)
end

function M.bindCardHovers(grid: Frame)
	for _, c in ipairs(grid:GetChildren()) do
		if c:IsA("TextButton") then
			local st = c:FindFirstChildOfClass("UIStroke")
			if st then
				local bc, bt = st.Color, st.Thickness
				c.MouseEnter:Connect(function() st.Color = Color3.fromHex("#FFFFFF"); st.Thickness = 2.2 end)
				c.MouseLeave:Connect(function() st.Color = bc; st.Thickness = bt end)
			end
		end
	end
end

return M
]=]

local sv = Instance.new("ModuleScript"); sv.Name = "StageAndViewport"; sv.Source = stageSrc; sv.Parent = mods
print("[f17_hub 07] Installed StageAndViewport (exact rig bbox framing + Cam_Home/CameraPart lock).")
