local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local starter = game:GetService("StarterGui")
local storage = game:GetService("ServerStorage")
local backups = storage:FindFirstChild("GridironBackups")
assert(not backups or backups:IsA("Folder"), "ServerStorage.GridironBackups is not a Folder.")
local children = starter:GetChildren()
local current = children[1]
if #children == 1 and current.Name == "GridironUI" and current:IsA("Folder")
	and current:GetAttribute("InstallStep") == 1 and current:FindFirstChild("InstallHelpers")
	and #current:GetChildren() == 1 and #current.InstallHelpers:GetChildren() == 0 then
	print("Gridiron UI 01: already prepared; run chunk 02.")
	return
end

if not backups then
	backups = Instance.new("Folder")
	backups.Name = "GridironBackups"
	backups.Parent = storage
end
local timestamp = os.date("!%Y%m%dT%H%M%SZ")
local name, serial = timestamp, 1
while backups:FindFirstChild(name) do
	serial += 1
	name = timestamp .. "_" .. serial
end
local snapshot = Instance.new("Folder")
snapshot.Name = name
snapshot.Parent = backups
for _, child in ipairs(children) do
	child.Parent = snapshot
end

local root = Instance.new("Folder")
root.Name = "GridironUI"
root:SetAttribute("InstallStep", 1)
root:SetAttribute("BackupFolder", name)
local setup = Instance.new("Folder")
setup.Name = "InstallHelpers"
setup.Parent = root
root.Parent = starter
print(("Gridiron UI 01: moved %d StarterGui children to ServerStorage.GridironBackups.%s."):format(#children, name))
