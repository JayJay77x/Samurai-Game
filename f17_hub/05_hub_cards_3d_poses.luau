-- f17_hub/05_hub_cards_3d_poses.luau
-- Idempotent patch on top of f17_hub/04: installs live 3D StarterCharacter ViewportFrame poses
-- into all 4 Hub cards using HumanoidRootPart-centered trigonometric framing so the full athlete
-- (head to knees) sits cleanly inside every card instead of clipped slivers.

local StarterGui = game:GetService("StarterGui")
local StarterPlayer = game:GetService("StarterPlayer")
local grid = StarterGui:WaitForChild("GridironUI"):WaitForChild("Root"):WaitForChild("Views"):WaitForChild("HubView"):WaitForChild("CardGrid")

local function mk(cls: string, parent: Instance, props: { [string]: any }): any
	local inst = Instance.new(cls)
	for k, v in pairs(props) do (inst :: any)[k] = v end
	inst.Parent = parent
	return inst
end

local poses = {
	PlayNowCard = { yaw = -16, zoom = 1.08, y = 0.06, light = "#DCFCE7" },
	MyPlayerCard = { yaw = 18, zoom = 1.05, y = 0.08, light = "#FEF3C7" },
	StoreCard = { yaw = -24, zoom = 1.12, y = 0.05, light = "#FFE4E6" },
	SeasonPassCard = { yaw = 10, zoom = 1.12, y = 0.06, light = "#DBEAFE" },
}

local function frameRig(clone: Model, cam: Camera, yawDeg: number, zoom: number, yShift: number)
	local cf, sz = clone:GetBoundingBox()
	local hrp = clone:FindFirstChild("HumanoidRootPart") or clone.PrimaryPart
	local front = (hrp and hrp:IsA("BasePart")) and hrp.CFrame.LookVector or cf.LookVector
	front = Vector3.new(front.X, 0, front.Z)
	if front.Magnitude < 0.01 then front = Vector3.new(0, 0, -1) else front = front.Unit end

	cam.FieldOfView = 36
	local maxDim = math.max(sz.Y, sz.X * 1.15, sz.Z * 1.15, 5.2)
	local dist = ((maxDim * 0.5) / math.tan(math.rad(18))) * zoom
	local dir = CFrame.Angles(0, math.rad(yawDeg), 0):VectorToWorldSpace(front)
	local lookAt = cf.Position + Vector3.new(0, sz.Y * (0.04 + yShift), 0)
	local eye = lookAt + dir * dist + Vector3.new(0, sz.Y * 0.06, 0)
	cam.CFrame = CFrame.lookAt(eye, lookAt)
end

local sc = StarterPlayer:FindFirstChild("StarterCharacter")

for cardName, p in pairs(poses) do
	local card = grid:FindFirstChild(cardName)
	if card then
		local old = card:FindFirstChild("CardViewport")
		if old then old:Destroy() end

		local vp = mk("ViewportFrame", card, {
			Name = "CardViewport", Size = UDim2.new(0.86, 0, 0.94, 0), Position = UDim2.new(0.6, 0, 0.52, 0), AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1, LightColor = Color3.fromHex(p.light), Ambient = Color3.fromRGB(175, 195, 225),
			LightDirection = Vector3.new(-0.4, -0.5, -0.9), ZIndex = 2,
		})
		vp:SetAttribute("PoseYaw", p.yaw)
		vp:SetAttribute("PoseZoom", p.zoom)
		vp:SetAttribute("PoseY", p.y)

		local wm = mk("WorldModel", vp, { Name = "WorldModel" })
		local cam = mk("Camera", vp, { Name = "ViewportCamera", FieldOfView = 36 })
		vp.CurrentCamera = cam

		if sc then
			local prev = sc.Archivable; sc.Archivable = true
			local clone = sc:Clone(); sc.Archivable = prev
			if clone and clone:IsA("Model") then
				for _, d in ipairs(clone:GetDescendants()) do
					if d:IsA("BaseScript") or d:IsA("Sound") then d:Destroy()
					elseif d:IsA("BasePart") then d.Anchored = true end
				end
				clone.Name = "CardRig"; clone.Parent = wm
				frameRig(clone, cam, p.yaw, p.zoom, p.y)
			end
		end
	end
end

print("[f17_hub 05] Installed centered 3D StarterCharacter poses in all 4 Hub cards.")
