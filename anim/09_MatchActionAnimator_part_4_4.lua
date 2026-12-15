-- Gridiron animations install chunk 9/12: MatchActionAnimator part 4/4. Run chunks in order (edit mode).
local function at(path)
	local inst = game
	for name in string.gmatch(path, "[^%.]+") do
		inst = if inst == game then game:GetService(name) else inst:WaitForChild(name)
	end
	return inst
end
local parent = at("ReplicatedStorage")
local s = parent:FindFirstChild("MatchActionAnimator")
assert(s, "run the earlier chunks for MatchActionAnimator first")
assert(s:GetAttribute("InstallPart") == 3, "MatchActionAnimator: run part 3 before part 4")
s.Source = s.Source .. [==[
			parentOf[m.Part1.Name] = m.Part0.Name
		end
	end
	local issues = {}
	local f = A.GetFolder()
	for _, ks in (if f then f:GetChildren() else {}) do
		if ks:IsA("KeyframeSequence") then
			for _, kf in ks:GetChildren() do
				for _, pose in kf:GetDescendants() do
					if pose:IsA("Pose") and pose.Parent and pose.Parent:IsA("Pose") then
						if parentOf[pose.Name] ~= pose.Parent.Name then
							table.insert(issues, ks.Name .. ": " .. pose.Parent.Name .. " > " .. pose.Name .. " has no matching Motor6D")
						end
					end
				end
			end
		end
	end
	return #issues == 0, issues
end

function A.PreviewAll(target: any?)
	task.spawn(function()
		local t = target or (if IS_SERVER then nil else Players.LocalPlayer.Character)
		for _, name in A.Order do
			local ok, res = A.Play(t, name, { force = true })
			print("[MatchActionAnimator] preview", name, ok and "" or res)
			local ks = seqByNorm[norm(name)]
			local length = if ks then (tonumber(ks:GetAttribute("Length")) or 1) * (tonumber(ks:GetAttribute("Loops")) or 1) else 1
			task.wait(length + 0.7)
		end
	end)
end

local HARNESS_KEYS = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five,
	Enum.KeyCode.Six, Enum.KeyCode.Seven, Enum.KeyCode.Eight, Enum.KeyCode.Nine, Enum.KeyCode.Zero, Enum.KeyCode.Minus, Enum.KeyCode.Equals }

local function startClientHarness()
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or not UserInputService:IsKeyDown(A.Config.HarnessModifier) then
			return
		end
		if input.KeyCode == Enum.KeyCode.P then
			A.PreviewAll()
			return
		end
		local i = table.find(HARNESS_KEYS, input.KeyCode)
		if i and A.Order[i] then
			print("[MatchActionAnimator]", A.Order[i], A.Play(Players.LocalPlayer.Character, A.Order[i], { force = true }))
		end
	end)
	print("[MatchActionAnimator] Studio harness: hold LeftAlt + 1-9,0,-,= for", table.concat(A.Order, ", "), "| LeftAlt+P previews all")
end

local function spawnPreviewDummy()
	local ok, rig = pcall(function()
		local desc = Instance.new("HumanoidDescription")
		local p = Players :: any
		if p.CreateHumanoidModelFromDescriptionAsync then
			return p:CreateHumanoidModelFromDescriptionAsync(desc, Enum.HumanoidRigType.R15)
		end
		return p:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	end)
	if not ok or not rig then
		warn("[MatchActionAnimator] preview dummy unavailable:", rig)
		return
	end
	local spawn = workspace:FindFirstChildWhichIsA("SpawnLocation", true)
	local base = if spawn then spawn.Position + Vector3.new(0, 0, -14) else Vector3.new(0, 0, -14)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { rig }
	local hit = workspace:Raycast(base + Vector3.new(0, 60, 0), Vector3.new(0, -200, 0), params)
	local groundY = if hit then hit.Position.Y else base.Y
	rig.Name = "GridironAnimationPreview"
	rig:PivotTo(CFrame.new(base.X, groundY + 3.1, base.Z))
	local root = rig:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root then
		root.Anchored = true
	end
	local head = rig:FindFirstChild("Head") :: BasePart?
	local label = Instance.new("TextLabel")
	if head then
		local board = Instance.new("BillboardGui")
		board.Size = UDim2.fromOffset(220, 40)
		board.StudsOffset = Vector3.new(0, 3, 0)
		board.AlwaysOnTop = true
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.TextColor3 = Color3.new(1, 1, 1)
		label.TextStrokeTransparency = 0.3
		label.Font = Enum.Font.GothamBold
		label.TextScaled = true
		label.Parent = board
		board.Parent = head
	end
	rig.Parent = workspace
	local valid, issues = A.Validate(rig)
	print("[MatchActionAnimator] R15 Motor6D validation:", valid and "OK" or table.concat(issues, "\n"))
	task.spawn(function()
		while rig.Parent do
			for _, name in A.Order do
				label.Text = name
				A.Play(rig, name, { force = true })
				local ks = seqByNorm[norm(name)]
				task.wait((if ks then (tonumber(ks:GetAttribute("Length")) or 1) * (tonumber(ks:GetAttribute("Loops")) or 1) else 1) + 1)
				if not rig.Parent then
					break
				end
			end
		end
	end)
end

-- ===================================================================== start
function A.Start()
	if A._started then
		return A
	end
	A._started = true
	A.GetFolder()
	if IS_SERVER then
		local r = ReplicatedStorage:FindFirstChild(A.Config.RelayEventName)
		if not r then
			r = Instance.new("RemoteEvent")
			r.Name = A.Config.RelayEventName
			r.Parent = ReplicatedStorage
		end
		relay = r :: RemoteEvent
		if IS_STUDIO and A.Config.StudioHarness and A.Config.SpawnPreviewDummy then
			task.spawn(spawnPreviewDummy)
		end
	else
		task.spawn(function()
			local r = ReplicatedStorage:WaitForChild(A.Config.RelayEventName, 30)
			if r and r:IsA("RemoteEvent") then
				r.OnClientEvent:Connect(function(move, direction)
					if type(move) == "string" then
						A.Play(Players.LocalPlayer.Character, move, { direction = direction })
					end
				end)
			end
		end)
		if IS_STUDIO and A.Config.StudioHarness then
			startClientHarness()
		end
	end
	discover()
	return A
end

return A
]==]
s:SetAttribute("InstallPart", 4)
s:SetAttribute("InstallPart", nil)
print("[Gridiron] installed MatchActionAnimator (4 part(s))")
