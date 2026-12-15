-- Gridiron animations install chunk 5/12: GridironAnimationBuilder part 5/5. Run chunks in order (edit mode).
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
assert(s:GetAttribute("InstallPart") == 4, "GridironAnimationBuilder: run part 4 before part 5")
s.Source = s.Source .. [==[
			old:Destroy()
		end
		ks.Parent = folder
		Builder.Register(ks)
	end
	folder:SetAttribute("GridironVersion", Builder.VERSION)
	return folder
end

function Builder.Ensure(parent: Instance?): Folder
	local folder = (parent or ReplicatedStorage):FindFirstChild(Builder.FOLDER_NAME)
	if folder and folder:GetAttribute("GridironVersion") == Builder.VERSION then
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
	return Builder.Build(parent)
end

if script == nil or not script:IsA("ModuleScript") then
	local folder = Builder.Build()
	print(string.format("[GridironAnimationBuilder] Built %d R15 sequences in %s", #DEFS, folder:GetFullName()))
end

return Builder
]==]
s:SetAttribute("InstallPart", 5)
s:SetAttribute("InstallPart", nil)
print("[Gridiron] installed GridironAnimationBuilder (5 part(s))")
