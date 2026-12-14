-- f17_hub/05_hub_cards_3d_poses.luau
-- Idempotent patch on top of f17_hub/04: installs live 3D StarterCharacter ViewportFrame poses
-- into all 4 Hub cards with distinct camera angles and rim lighting (no placeholder numbers).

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
	PlayNowCard = { yaw = -18, zoom = 1.05, y = 0.06, light = "#DCFCE7" },
	MyPlayerCard = { yaw = 22, zoom = 1.02, y = 0.08, light = "#FEF3C7" },
	StoreCard = { yaw = -32, zoom = 1.12, y = 0.02, light = "#FFE4E6" },
	SeasonPassCard = { yaw = 12, zoom = 1.15, y = 0.05, light = "#DBEAFE" },
}

local sc = StarterPlayer:FindFirstChild("StarterCharacter")

for cardName, p in pairs(poses) do
	local card = grid:FindFirstChild(cardName)
	if card then
		local old = card:FindFirstChild("CardViewport")
		if old then old:Destroy() end

		local vp = mk("ViewportFrame", card, {
			Name = "CardViewport", Size = UDim2.new(0.68, 0, 1.06, 0), Position = UDim2.new(1, 10, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5),
			BackgroundTransparency = 1, LightColor = Color3.fromHex(p.light), Ambient = Color3.fromRGB(165, 185, 220),
			LightDirection = Vector3.new(-0.6, -0.5, -0.8), ZIndex = 2,
		})
		vp:SetAttribute("PoseYaw", p.yaw)
		vp:SetAttribute("PoseZoom", p.zoom)
		vp:SetAttribute("PoseY", p.y)

		local wm = mk("WorldModel", vp, { Name = "WorldModel" })
		local cam = mk("Camera", vp, { Name = "ViewportCamera", FieldOfView = 30 })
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
				local cf, sz = clone:GetBoundingBox()
				local dist = math.max(sz.Y * p.zoom, 4.8)
				local off = CFrame.Angles(0, math.rad(p.yaw), 0):VectorToWorldSpace(Vector3.new(0, sz.Y * (0.14 + p.y), dist))
				cam.CFrame = CFrame.lookAt(cf.Position + off, cf.Position + Vector3.new(0, sz.Y * (0.12 + p.y), 0))
			end
		end
	end
end

print("[f17_hub 05] Installed live 3D StarterCharacter poses in all 4 Hub cards.")
