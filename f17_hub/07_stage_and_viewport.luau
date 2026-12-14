-- f17_hub/07_stage_and_viewport.luau
local sg = game:GetService("StarterGui")
local sm = workspace:FindFirstChild("GridironShowcaseStage")
if sm and sm:IsA("Model") then
	sm.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local sr = sm:FindFirstChild("ShowcaseRig", true)
	local h = sr and sr:IsA("Model") and (sr:FindFirstChild("HumanoidRootPart") or sr.PrimaryPart)
	if h and h:IsA("BasePart") and h.CFrame.LookVector.Z < 0 then sr:PivotTo(sr:GetPivot() * CFrame.Angles(0, math.pi, 0)) end
end
local mods = sg:WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local o = mods:FindFirstChild("StageAndViewport"); if o then o:Destroy() end

local stageSrc = [=[
local P, SP, UIS = game:GetService("Players"), game:GetService("StarterPlayer"), game:GetService("UserInputService")
local RS, GS = game:GetService("RunService"), game:GetService("GuiService")
local V3, U2, UO = Vector3.new, UDim2.new, UDim2.fromOffset
local M, camConn = {}, nil :: RBXScriptConnection?

local function rigFront(m: Model): Vector3
	local h = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
	local v = (h and h:IsA("BasePart")) and h.CFrame.LookVector or V3(0, 0, -1)
	v = V3(v.X, 0, v.Z)
	return (v.Magnitude > 0.01) and v.Unit or V3(0, 0, -1)
end

local function frameModel(cl: Model, cam: Camera, yaw: number, zoom: number, ys: number)
	local h, hd = cl:FindFirstChild("HumanoidRootPart") or cl.PrimaryPart, cl:FindFirstChild("Head")
	local ctr, bh = V3(0, 0, 0), 5.3
	if h and h:IsA("BasePart") then
		for _, d in ipairs(cl:GetDescendants()) do
			if d:IsA("BasePart") and (d.Position - h.Position).Magnitude > 6.5 then d:Destroy() end
		end
		ctr = h.Position
		if hd and hd:IsA("BasePart") then bh = math.clamp((hd.Position.Y - h.Position.Y) * 3.4, 4.8, 7.2) end
	else
		local cf, sz = cl:GetBoundingBox(); ctr = cf.Position; bh = math.clamp(sz.Y, 4.8, 7.2)
	end
	cam.FieldOfView = 36
	local dist = ((bh * 0.56) / math.tan(math.rad(18))) * zoom
	local dir = CFrame.Angles(0, math.rad(yaw), 0):VectorToWorldSpace(rigFront(cl))
	local look = ctr + V3(0, bh * (0.04 + ys), 0)
	cam.CFrame = CFrame.lookAt(look + dir * dist + V3(0, bh * 0.06, 0), look)
end

function M.refreshViewport(vp: ViewportFrame, yaw: number?): Model?
	if not vp then return nil end
	for _, ch in ipairs(vp:GetChildren()) do
		if ch:IsA("WorldModel") or ch:IsA("Model") or ch:IsA("Camera") then ch:Destroy() end
	end
	local wm = Instance.new("WorldModel"); wm.Name = "WorldModel"; wm.Parent = vp
	local cam = Instance.new("Camera"); cam.Name = "ViewportCamera"; cam.FieldOfView = 36; cam.Parent = vp
	vp.CurrentCamera = cam
	local src: Instance? = SP:FindFirstChild("StarterCharacter") or (P.LocalPlayer and P.LocalPlayer.Character)
	if not src then return nil end
	local prev = src.Archivable; src.Archivable = true
	local cl = src:Clone(); src.Archivable = prev
	if not (cl and cl:IsA("Model")) then return nil end
	for _, d in ipairs(cl:GetDescendants()) do
		if d:IsA("BaseScript") or d:IsA("Sound") then d:Destroy()
		elseif d:IsA("BasePart") then d.Anchored = true end
	end
	cl.Name = "PreviewRig"; cl.Parent = wm
	frameModel(cl, cam, yaw or 0, 1.18, 0.02)
	return cl
end

function M.refreshAll(pVp: ViewportFrame, sVp: ViewportFrame, pYaw: number, sYaw: number)
	M.refreshViewport(pVp, pYaw); M.refreshViewport(sVp, sYaw)
end

function M.bindDragOrbit(zone: GuiObject, onRot: (number) -> ())
	local drag, lx = false, 0
	local MB, TC, MM = Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch, Enum.UserInputType.MouseMovement
	zone.InputBegan:Connect(function(i) if i.UserInputType == MB or i.UserInputType == TC then drag = true; lx = i.Position.X end end)
	UIS.InputChanged:Connect(function(i)
		if drag and (i.UserInputType == MM or i.UserInputType == TC) then
			local dx = i.Position.X - lx; lx = i.Position.X; onRot(dx * 0.55)
		end
	end)
	UIS.InputEnded:Connect(function(i) if i.UserInputType == MB or i.UserInputType == TC then drag = false end end)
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
	local cam = workspace.CurrentCamera
	local mob = cam ~= nil and cam.ViewportSize.X < cam.ViewportSize.Y
	if not mob then
		local mk = stage:FindFirstChild("CameraMarkers")
		local cp: Instance? = mk and (mk:FindFirstChild("Cam_Home") or mk:FindFirstChild("CameraPart") or mk:FindFirstChildOfClass("BasePart"))
			or stage:FindFirstChild("Cam_Home", true) or stage:FindFirstChild("CameraPart", true)
		if cp and cp:IsA("BasePart") then return cp.CFrame end
	end
	local rig = findStageRig(stage)
	if rig then
		local h = rig:FindFirstChild("HumanoidRootPart") or rig.PrimaryPart
		local pos = (h and h:IsA("BasePart")) and h.Position or rig:GetPivot().Position
		local front = rigFront(rig)
		local cr = (-front):Cross(Vector3.yAxis)
		cr = (cr.Magnitude > 0.01) and cr.Unit or V3(-1, 0, 0)
		local xs, ly = mob and 0 or 2.5, mob and -1.1 or 0.15
		return CFrame.lookAt(pos + front * 10.5 - cr * (xs * 0.78) + V3(0, 0.8, 0), pos - cr * xs + V3(0, ly, 0))
	end
	return nil
end

function M.setShowcaseCamera(active: boolean)
	if camConn then camConn:Disconnect(); camConn = nil end
	local cam = workspace.CurrentCamera
	if not cam then return end
	if not active then
		cam.CameraType = Enum.CameraType.Custom
		local hum = P.LocalPlayer and P.LocalPlayer.Character and P.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then cam.CameraSubject = hum end
		return
	end
	local streamed = false
	local function apply()
		local c, tgt = workspace.CurrentCamera, computeStageCFrame()
		if c and tgt then
			if not streamed and workspace.StreamingEnabled and P.LocalPlayer then
				streamed = true
				task.spawn(pcall, P.LocalPlayer.RequestStreamAroundAsync, P.LocalPlayer, tgt.Position)
			end
			c.CameraType = Enum.CameraType.Scriptable; c.FieldOfView = 42; c.CFrame = tgt
		end
	end
	apply(); camConn = RS.RenderStepped:Connect(apply)
end

function M.fitViewport(root: Frame, sc: UIScale, hdr: Frame, hDiv: Frame?, nav: Frame, views: Frame, grid: Frame, ac: Frame)
	local cam = workspace.CurrentCamera
	if not cam then return end
	local vp = cam.ViewportSize
	local mob = vp.X < vp.Y
	local s = mob and math.clamp(vp.X / 540, 0.42, 0.92) or math.clamp(math.min(vp.X / 1280, vp.Y / 720), 0.56, 1.12)
	sc.Scale = s; root.Size = UDim2.fromScale(1 / s, 1 / s)
	local pad, sy = mob and 18 or 32, math.max(60, math.ceil((GS:GetGuiInset().Y + 10) / s))
	hdr.Position = UO(pad, sy)
	if hDiv then hDiv.Position = UO(pad, sy + 60) end
	nav.Position = UO(pad, sy + 64)
	views.Position = UO(pad, sy + 118); views.Size = U2(1, -pad * 2, 1, -(sy + 178)); views.ClipsDescendants = false
	grid.Position = mob and U2(0, 0, 0.46, 0) or UO(0, 0)
	grid.Size = mob and U2(1, 0, 0.41, 0) or U2(0.54, 0, 1, 0)
	ac.AnchorPoint = Vector2.new(mob and 0 or 1, 1)
	ac.Position = U2(mob and 0 or 1, 0, 1, 0)
	ac.Size = mob and U2(1, 0, 0, 74) or U2(0.41, 0, 0, 90)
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
print("[f17_hub 07] OK")
