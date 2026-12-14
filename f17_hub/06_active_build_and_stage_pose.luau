-- f17_hub/06_active_build_and_stage_pose.luau
-- Idempotent patch on top of f16: rebuilds HubView.ActiveBuildCard (pinned bottom-right, unclipped)
-- and adds refreshPoseViewport + fitViewport (inverse UIScale + CoreGui topbar safe inset + mobile)
-- to GridironUIModules.StageAndViewport.

local StarterGui = game:GetService("StarterGui")
local gui = StarterGui:WaitForChild("GridironUI")
local hub = gui:WaitForChild("Root"):WaitForChild("Views"):WaitForChild("HubView")
local mods = gui:WaitForChild("GridironUIModules")

local function mk(cls: string, parent: Instance, props: { [string]: any }): any
	local inst = Instance.new(cls)
	for k, v in pairs(props) do (inst :: any)[k] = v end
	inst.Parent = parent
	return inst
end
local function corner(p: Instance, px: number) mk("UICorner", p, { CornerRadius = UDim.new(0, px) }) end
local function stroke(p: Instance, hex: string, t: number, tr: number?)
	mk("UIStroke", p, { Color = Color3.fromHex(hex), Thickness = t, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

local oldAc = hub:FindFirstChild("ActiveBuildCard")
if oldAc then oldAc:Destroy() end

local ac = mk("Frame", hub, { Name = "ActiveBuildCard", Size = UDim2.new(0.41, 0, 0, 90), Position = UDim2.new(1, 0, 1, 0), AnchorPoint = Vector2.new(1, 1), BackgroundColor3 = Color3.fromHex("#090E18"), BackgroundTransparency = 0.08 })
corner(ac, 18); stroke(ac, "#334155", 1.3, 0.1)

local ring = mk("Frame", ac, { Name = "OVRCircle", Size = UDim2.fromOffset(58, 58), Position = UDim2.new(0, 16, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = Color3.fromHex("#FACC15") })
corner(ring, 29); stroke(ring, "#FEF08A", 1.5, 0.15)
mk("TextLabel", ring, { Name = "OVRNum", Size = UDim2.new(1, 0, 0, 28), Position = UDim2.fromOffset(0, 9), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 23, TextColor3 = Color3.fromHex("#090D16"), Text = "79" })
mk("TextLabel", ring, { Size = UDim2.new(1, 0, 0, 12), Position = UDim2.fromOffset(0, 38), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 9, TextColor3 = Color3.fromHex("#1E293B"), Text = "OVR" })

mk("TextLabel", ac, { Size = UDim2.new(1, -182, 0, 14), Position = UDim2.fromOffset(88, 15), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Color3.fromHex("#FACC15"), Text = "ACTIVE BUILD · SLOT 1", TextXAlignment = Enum.TextXAlignment.Left })
mk("TextLabel", ac, { Name = "BuildTitle", Size = UDim2.new(1, -182, 0, 24), Position = UDim2.fromOffset(88, 32), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 18, RichText = true, Text = "<i>ROUTE RUNNER</i>", TextColor3 = Color3.fromHex("#FFFFFF"), TextXAlignment = Enum.TextXAlignment.Left })
mk("TextLabel", ac, { Name = "BuildMeta", Size = UDim2.new(1, -182, 0, 16), Position = UDim2.fromOffset(88, 58), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = Color3.fromHex("#94A3B8"), Text = "QB · 6'0\" · 195 lbs", TextXAlignment = Enum.TextXAlignment.Left })

local sw = mk("TextButton", ac, { Name = "SwitchBtn", Size = UDim2.fromOffset(80, 36), Position = UDim2.new(1, -16, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), BackgroundColor3 = Color3.fromHex("#1E293B"), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.fromHex("#F8FAFC"), Text = "Switch", AutoButtonColor = false })
corner(sw, 18); stroke(sw, "#475569", 1.1, 0.15)

local svMod = mods:WaitForChild("StageAndViewport") :: ModuleScript
if not string.find(svMod.Source, "fitViewport", 1, true) then
	svMod.Source = string.gsub(svMod.Source, "\nreturn M", [=[

function M.refreshPoseViewport(vp: ViewportFrame, yawDeg: number?, zoom: number?, yShift: number?): Model?
	if not vp then return nil end
	local clone = M.refreshViewport(vp, yawDeg)
	if clone and vp.CurrentCamera then
		local cf, sz = clone:GetBoundingBox()
		local z = zoom or tonumber(vp:GetAttribute("PoseZoom")) or 1.1
		local ys = yShift or tonumber(vp:GetAttribute("PoseY")) or 0.06
		local yaw = yawDeg or tonumber(vp:GetAttribute("PoseYaw")) or 0
		local dist = math.max(sz.Y * z, 4.8)
		local off = CFrame.Angles(0, math.rad(yaw), 0):VectorToWorldSpace(Vector3.new(0, sz.Y * (0.14 + ys), dist))
		vp.CurrentCamera.FieldOfView = 30
		vp.CurrentCamera.CFrame = CFrame.lookAt(cf.Position + off, cf.Position + Vector3.new(0, sz.Y * (0.12 + ys), 0))
	end
	return clone
end

function M.fitViewport(root: Frame, sc: UIScale, hdr: Frame, hDiv: Frame?, nav: Frame, views: Frame, grid: Frame, acCard: Frame)
	local cam = workspace.CurrentCamera
	if not cam then return end
	local vp = cam.ViewportSize
	local s = math.clamp(math.min(vp.X / 1280, vp.Y / 720), 0.56, 1.12)
	sc.Scale = s
	root.Size = UDim2.fromScale(1 / s, 1 / s)
	local inset = game:GetService("GuiService"):GetGuiInset()
	local sy = math.max(64, math.ceil((inset.Y + 12) / s))
	hdr.Position = UDim2.fromOffset(32, sy)
	if hDiv then hDiv.Position = UDim2.fromOffset(32, sy + 60) end
	nav.Position = UDim2.fromOffset(32, sy + 70)
	views.Position = UDim2.fromOffset(32, sy + 118)
	views.Size = UDim2.new(1, -64, 1, -(sy + 182))
	local mob = vp.X < vp.Y
	grid.Size = mob and UDim2.new(1, 0, 0.78, 0) or UDim2.new(0.54, 0, 1, 0)
	acCard.Size = mob and UDim2.new(1, 0, 0, 86) or UDim2.new(0.41, 0, 0, 90)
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

function M.refreshAll(pVp: ViewportFrame, sVp: ViewportFrame, pYaw: number, sYaw: number, grid: Frame)
	M.refreshViewport(pVp, pYaw); M.refreshViewport(sVp, sYaw)
	for _, c in ipairs(grid:GetChildren()) do
		local cvp = c:FindFirstChild("CardViewport")
		if cvp and cvp:IsA("ViewportFrame") then M.refreshPoseViewport(cvp) end
	end
end

return M]=])
end

print("[f17_hub 06] Patched ActiveBuildCard & StageAndViewport (refreshPoseViewport + fitViewport).")
