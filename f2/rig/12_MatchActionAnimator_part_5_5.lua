-- Gridiron rig + animations install chunk 12/15: MatchActionAnimator part 5/5. Run chunks in order (edit mode).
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
assert(s:GetAttribute("InstallPart") == 4, "MatchActionAnimator: run part 4 before part 5")
s.Source = s.Source .. [==[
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
		local loco = ({ [Enum.KeyCode.I] = "Idle", [Enum.KeyCode.R] = "Run", [Enum.KeyCode.S] = "Sprint" })[input.KeyCode]
		if loco then
			print("[MatchActionAnimator]", loco, A.Play(Players.LocalPlayer.Character, loco, { force = true }))
			return
		end
		local i = table.find(HARNESS_KEYS, input.KeyCode)
		if i and A.Order[i] then
			print("[MatchActionAnimator]", A.Order[i], A.Play(Players.LocalPlayer.Character, A.Order[i], { force = true }))
		end
	end)
	print("[MatchActionAnimator] Studio harness: hold LeftAlt + 1-9,0,-,= for", table.concat(A.Order, ", "), "| I/R/S Idle/Run/Sprint | P previews all")
end

local function spawnPreviewDummy()
	local ok, rig = pcall(function()
		local starter = game:GetService("StarterPlayer"):FindFirstChild("StarterCharacter")
		if starter and starter:IsA("Model") and starter:FindFirstChildOfClass("Humanoid") then
			local copy = starter:Clone()
			for _, d in copy:GetDescendants() do
				if d:IsA("BaseScript") then
					d:Destroy()
				end
			end
			return copy
		end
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
	local hum = rig:FindFirstChildOfClass("Humanoid")
	local hrp = rig:FindFirstChild("HumanoidRootPart") :: BasePart?
	local lift = if hum and hrp then hum.HipHeight + hrp.Size.Y / 2 else 3.1
	rig:PivotTo(CFrame.new(base.X, groundY + lift, base.Z))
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
		local all = table.clone(A.Locomotion)
		table.move(A.Order, 1, #A.Order, #all + 1, all)
		while rig.Parent do
			for _, name in all do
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
		if A.Config.Locomotion then
			local me = Players.LocalPlayer
			me.CharacterAdded:Connect(function(c)
				A.StartLocomotion(c)
			end)
			if me.Character then
				task.spawn(A.StartLocomotion, me.Character)
			end
		end
	end
	if IS_SERVER and A.Config.Locomotion and A.Config.LocomotionForNpcs then
		local function tryNpc(d: Instance)
			if d:IsA("Humanoid") and d.Parent and d.Parent:IsA("Model") and not Players:GetPlayerFromCharacter(d.Parent)
				and d.Parent.Name ~= "GridironAnimationPreview" then
				task.spawn(A.StartLocomotion, d.Parent)
			end
		end
		for _, d in workspace:GetDescendants() do
			tryNpc(d)
		end
		workspace.DescendantAdded:Connect(tryNpc)
	end
	discover()
	return A
end

return A
]==]
s:SetAttribute("InstallPart", 5)
s:SetAttribute("InstallPart", nil)
print("[Gridiron] installed MatchActionAnimator (5 part(s))")
