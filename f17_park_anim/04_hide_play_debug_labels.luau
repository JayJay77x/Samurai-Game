-- Studio command bar, edit mode. Suppress only animation debug displays, not park signs.
local rs = game:GetService("ReplicatedStorage")
local starterScripts = game:GetService("StarterPlayer"):WaitForChild("StarterPlayerScripts")
local source = [==[
local Debug = {}
local collection = game:GetService("CollectionService")

local moveLabels = {
	reversehurdle = true, powerhurdle = true, onehandcatch = true, highpointsnag = true,
	spinmove = true, stiffarm = true, beastquake = true, jukeleft = true, jukeright = true,
	qbthrow = true, tdcelebration = true, griddy = true, backflip = true, peacesign = true,
}
local function normalize(text)
	return text:lower():gsub("[^%w]", "")
end

local function isDebug(gui)
	if collection:HasTag(gui, "GridironAnimationDebug") or gui:GetAttribute("AnimationDebug") == true then
		return true
	end
	local name = normalize(gui.Name)
	if name:find("debug", 1, true) or name:find("animationpreview", 1, true) or moveLabels[name] then
		return true
	end
	if gui:FindFirstAncestor("GridironAnimationPreview") then
		return true
	end
	for _, child in ipairs(gui:GetDescendants()) do
		if child:IsA("TextLabel") then
			local text = normalize(child.Text)
			if moveLabels[text] or text == "animationpreview" or text == "gridironanimationpreview" then
				return true
			end
		end
	end
	return false
end

function Debug.Hide(instance)
	local gui = instance
	if instance:IsA("TextLabel") then
		gui = instance:FindFirstAncestorWhichIsA("BillboardGui") or instance:FindFirstAncestorWhichIsA("SurfaceGui")
	end
	if gui and (gui:IsA("BillboardGui") or gui:IsA("SurfaceGui"))
		and not gui:FindFirstAncestor("GridironUI") and isDebug(gui) then
		gui.Enabled = false
	end
end

function Debug.HideAll(root)
	for _, instance in ipairs(root:GetDescendants()) do
		Debug.Hide(instance)
	end
end

return Debug
]==]

local client = [==[
local replicated = game:GetService("ReplicatedStorage")
local Debug = require(replicated:WaitForChild("GridironAnimationDebug"))
local playerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local function watch(root)
	root.DescendantAdded:Connect(function(instance)
		Debug.Hide(instance)
		if instance:IsA("TextLabel") then
			instance:GetPropertyChangedSignal("Text"):Connect(function()
				Debug.Hide(instance)
			end)
		end
	end)
	Debug.HideAll(root)
end
watch(workspace)
watch(playerGui)
]==]

local function install(parent, class, name, code)
	local scriptObject = parent:FindFirstChild(name) or Instance.new(class)
	assert(scriptObject:IsA(class), name .. " has the wrong class")
	scriptObject.Name, scriptObject.Source, scriptObject.Parent = name, code, parent
	return scriptObject
end

local debugModule = install(rs, "ModuleScript", "GridironAnimationDebug", source)
local snapshot = debugModule:Clone()
require(snapshot).HideAll(workspace)
snapshot:Destroy()
install(starterScripts, "LocalScript", "GridironHidePlayDebugLabels", client)
print("[Gridiron f17] Animation debug displays disabled in normal Play")
