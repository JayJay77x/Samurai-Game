local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local starter = game:GetService("StarterGui")
local ui = starter:FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R04Step") == 8, "Run R04h first.")
local auditOnly = false
local storage = game:GetService("ServerStorage")
local backups = storage:FindFirstChild("GridironBackups")
assert(not backups or backups:IsA("Folder"), "GridironBackups must be a Folder.")
local scripts = game:GetService("StarterPlayer")
local snapshot, moved, candidates = nil, 0, 0
local function folder(parent, name)
	local node = Instance.new("Folder")
	node.Name, node.Parent = name,parent
	return node
end
local function save(node, why)
	if auditOnly then
		candidates += 1
		print("R05 VERIFY: pending backup",node:GetFullName(),why)
		return
	end
	if not snapshot then
		backups = backups or folder(storage,"GridironBackups")
		local prefix = "R05_"..os.date("!%Y%m%dT%H%M%SZ")
		local name,i = prefix,1
		while backups:FindFirstChild(name) do i+=1; name=prefix.."_"..i end
		snapshot = folder(backups,name)
	end
	moved += 1
	local oldPath = node:GetFullName()
	local entry = folder(snapshot,("%03d"):format(moved))
	entry:SetAttribute("OriginalPath",oldPath)
	local parent = Instance.new("ObjectValue")
	parent.Name,parent.Value,parent.Parent = "OriginalParent",node.Parent,entry
	if node:IsA("BaseScript") then
		entry:SetAttribute("WasDisabled",node.Disabled)
		node.Disabled = true
	end
	node.Parent = folder(entry,"Content")
	print("R05 BACKUP:",oldPath,why)
end
local function isGui(node)
	return node:IsA("ScreenGui") or node:IsA("BillboardGui") or node:IsA("SurfaceGui")
end
local legacyNames = {}
local function rememberGui(node)
	if isGui(node) then legacyNames[node.Name] = true end
end
if backups then for _, node in ipairs(backups:GetDescendants()) do rememberGui(node) end end
for _, node in ipairs(starter:GetDescendants()) do
	if not node:IsDescendantOf(ui) then rememberGui(node) end
end
local managedNames = {Navigation=true,ParkServerCount=true,Wardrobe=true,StoreCodes=true,
	ModeRouting=true,ShowcaseStage=true,ShowcaseMotion=true,InterfaceR04=true,TransitionClient=true}
local function relevant(node)
	local ok, source = pcall(function() return node.Source end)
	if not ok then return "Source unavailable" end
	if source:find("ScreenGui",1,true) or source:find("BillboardGui",1,true)
		or source:find("SurfaceGui",1,true) or source:find("GridironUI_Staged",1,true) then
		return "GUI class or staged UI reference"
	end
	for name in pairs(legacyNames) do
		if source:find('"'..name..'"',1,true) or source:find("'"..name.."'",1,true) then return "archived GUI name reference" end
	end
	if source:find("PlayerGui",1,true) and source:find("Clone",1,true) then return "clones near a PlayerGui reference" end
end
local function audit(parent, writable)
	for _, node in ipairs(parent:GetChildren()) do
		if node == backups then continue end
		local managed = node == ui or node:IsDescendantOf(ui)
		local stock = node.Parent == ui.MainHub and managedNames[node.Name]
		local approved = node:GetAttribute("GridironLegacyUI") == true
		local staged = node:IsA("Folder") and node.Name == "GridironUI_Staged"
			and node:GetAttribute("GridironInstallerRevision") == 1
		if writable and node ~= ui and not stock and (approved or (not managed and (staged or (parent == starter and isGui(node))))) then
			save(node,approved and "marked legacy by owner" or staged and "superseded Gridiron staging tree" or "duplicate StarterGui layer")
			continue
		end
		if isGui(node) and not managed then
			print("R05 REVIEW:",node:GetFullName(),"GUI not proven legacy; retained")
		elseif (node:IsA("BaseScript") or node:IsA("ModuleScript")) and not stock
			and node:GetAttribute("GridironR05Managed") ~= true then
			local reason = approved and "marked legacy outside writable scope" or relevant(node)
			if reason then print("R05 REVIEW:",node:GetFullName(),reason.."; retained") end
		end
		audit(node,writable)
	end
end
audit(starter,true)
audit(scripts:WaitForChild("StarterPlayerScripts"),true)
audit(game:GetService("ReplicatedFirst"),true)
for _, service in ipairs({scripts:WaitForChild("StarterCharacterScripts"),game:GetService("ReplicatedStorage"),
	storage,game:GetService("ServerScriptService")}) do audit(service,false) end

for _, gui in ipairs(ui:GetChildren()) do
	if gui:IsA("ScreenGui") and not auditOnly then gui.ResetOnSpawn = false end
end
if not auditOnly then starter.ScreenOrientation = Enum.ScreenOrientation.Sensor end
for _, node in ipairs(ui:GetDescendants()) do
	if node:IsA("ViewportFrame") and node.Name == "AthleteViewport" then
		local stage, old = node:FindFirstChild("Stage"),node:FindFirstChild("PreviewWorld")
		if stage and stage:IsA("WorldModel") and old then
			for _, rig in ipairs(stage:GetChildren()) do
				if rig:IsA("Model") and rig:FindFirstChildWhichIsA("Humanoid") and
					(rig:FindFirstChildWhichIsA("BasePart") or rig:FindFirstChild("HumanoidRootPart",true)) then
					save(old,"preview rig supersedes mannequin")
					break
				end
			end
		end
	elseif node:IsA("Frame") then
		local function archived(parent, name)
			local n = parent:FindFirstChild(name)
			if n and n.Visible == false then save(n,"superseded hidden presentation layer") end
		end
		if node.Name == "AthleteStage" then
			archived(node,"StageBrackets"); archived(node,"SpotlightRing")
		elseif (node.Name == "Field" and node:FindFirstChild("PlayArt"))
			or (node.Name == "Park" and node:FindFirstChild("ParkArt")) then
			archived(node,"Status"); archived(node,"Accent")
		elseif node.Name == "ScoreBug" and node.Parent == ui.BroadcastMatchHUD.Portrait then
			archived(node,"GridironWordmark"); archived(node,"SpeedMark")
		end
	end
end
if not auditOnly and not ui:GetAttribute("R05Step") then ui:SetAttribute("R05Step",1) end
print(("GRIDIRON R05 audit: %d backed up, %d pending%s. Review any R05 REVIEW lines."):format(
	moved,candidates,snapshot and ("; "..snapshot:GetFullName()) or ""))
