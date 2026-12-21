-- Gridiron rig + animations install chunk 7/15: GridironAnimationBuilder part 6/6. Run chunks in order (edit mode).
local function at(path)
	local inst = game
	for name in string.gmatch(path, "[^%.]+") do
		inst = if inst == game then game:GetService(name) else inst:WaitForChild(name)
	end
	return inst
end
local parent = at("ReplicatedStorage")
local s = parent:FindFirstChild("GridironAnimationBuilder")
assert(s, "run the earlier chunks for GridironAnimationBuilder first")
assert(s:GetAttribute("InstallPart") == 5, "GridironAnimationBuilder: run part 5 before part 6")
s.Source = s.Source .. [==[
	ks:SetAttribute("Cooldown", d.cd or 1)
	ks:SetAttribute("Lock", d.lock or 0.75)
	ks:SetAttribute("Loops", d.loops or 1)
	ks:SetAttribute("Overlay", d.overlay == true)
	ks:SetAttribute("PriorityName", d.p or "Action")
	ks:SetAttribute("Locomotion", d.locomotion == true)
	return ks
end
Builder.BuildSequence = buildSequence

local registered = {}
function Builder.Register(ks: KeyframeSequence): string?
	if registered[ks] then
		return registered[ks]
	end
	local ok, id = pcall(function()
		return KeyframeSequenceProvider:RegisterKeyframeSequence(ks)
	end)
	if ok and type(id) == "string" and id ~= "" then
		registered[ks] = id
		return id
	end
	warn("[GridironAnimationBuilder] RegisterKeyframeSequence failed for", ks.Name, id)
	return nil
end

function Builder.GetAnimationId(ks: KeyframeSequence): string?
	local asset = ks:GetAttribute("AssetId")
	if asset ~= nil and asset ~= "" and asset ~= 0 then
		local n = tonumber(asset)
		return if n then "rbxassetid://" .. tostring(n) else tostring(asset)
	end
	return Builder.Register(ks)
end

function Builder.Build(parent: Instance?, rig: Instance?): Folder
	parent = parent or ReplicatedStorage
	local frames, report = Builder.RigFrames(rig)
	local signature = Builder.Signature(frames)
	local folder = (parent :: Instance):FindFirstChild(Builder.FOLDER_NAME)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = Builder.FOLDER_NAME
		folder.Parent = parent
	end
	for _, d in DEFS do
		local old = folder:FindFirstChild(d.name)
		local assetId = if old then old:GetAttribute("AssetId") else nil
		local ks = buildSequence(d, if signature == "identity" then nil else frames)
		ks:SetAttribute("AssetId", assetId or "")
		if old then
			old:Destroy()
		end
		ks.Parent = folder
		Builder.Register(ks)
	end
	folder:SetAttribute("GridironVersion", Builder.VERSION)
	folder:SetAttribute("RetargetSignature", signature)
	folder:SetAttribute("RetargetRig", if rig then rig:GetFullName() else "R15 reference")
	Builder.LastReport = report
	return folder
end

function Builder.Ensure(parent: Instance?, rig: Instance?): Folder
	local folder = (parent or ReplicatedStorage):FindFirstChild(Builder.FOLDER_NAME)
	if folder and folder:GetAttribute("GridironVersion") == Builder.VERSION
		and folder:GetAttribute("RetargetSignature") == Builder.Signature((Builder.RigFrames(rig))) then
		local complete = true
		for _, d in DEFS do
			if not folder:FindFirstChild(d.name) then
				complete = false
				break
			end
		end
		if complete then
			return folder :: Folder
		end
	end
	return Builder.Build(parent, rig)
end

if script == nil or not script:IsA("ModuleScript") then
	local folder = Builder.Build(nil, game:GetService("StarterPlayer"):FindFirstChild("StarterCharacter"))
	print(string.format("[GridironAnimationBuilder] Built %d R15 sequences in %s", #DEFS, folder:GetFullName()))
end

return Builder
]==]
s:SetAttribute("InstallPart", 6)
s:SetAttribute("InstallPart", nil)
print("[Gridiron] installed GridironAnimationBuilder (6 part(s))")
