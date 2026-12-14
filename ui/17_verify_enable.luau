local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local starter = game:GetService("StarterGui")
local root = starter:FindFirstChild("GridironUI")
assert(root and root:GetAttribute("InstallStep") == 16, "Run chunk 16 first, in order.")
local children = starter:GetChildren()
assert(#children == 1 and children[1] == root, "Unexpected StarterGui children; no changes made by verification.")
local setup = assert(root:FindFirstChild("InstallHelpers"), "Missing InstallHelpers; restart at 01.")
local names = {"MainHub", "Position", "PlayStyle", "Frame", "Look", "Ratings", "Finish",
	"MyPlayer", "StoreSeasonPass", "BroadcastMatchHUD"}
assert(#root:GetChildren() == #names + 1, "Unexpected number of UI children.")
for _, name in ipairs(names) do
	local gui = root:FindFirstChild(name)
	assert(gui and gui:IsA("ScreenGui") and gui:FindFirstChild("Landscape") and gui:FindFirstChild("Portrait"),
		"Missing ScreenGui or layout: " .. name)
end

local fragments = {}
for i = 1, 3 do
	fragments[i] = assert(setup:GetAttribute("Navigation" .. i), "Missing navigation part " .. i)
end
local hub = root.MainHub
local navigation = hub:FindFirstChild("Navigation") or Instance.new("LocalScript")
navigation.Name = "Navigation"
navigation.Source = table.concat(fragments)
navigation.Parent = hub
setup:Destroy()
hub.Enabled = true
root:SetAttribute("InstallStep", 17)
print("Gridiron UI screens: " .. table.concat(names, ", "))
print(("Gridiron UI OK: %d screens, %d descendants; StarterGui contains only GridironUI."):format(
	#names, #root:GetDescendants()))
