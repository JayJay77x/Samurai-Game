-- 07_showcase_camera_api.luau
-- Edit-mode chunk 7/8: Installs ReplicatedStorage.GridironShowcase BindableEvents
-- (SetMode, RefreshRig) and ReplicatedStorage.Shared.ShowcaseCameraAPI ModuleScript
-- so any UI script can switch between Home / Creator / Face / Off camera views.

local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

if (game.PlaceId ~= 113912396823399 and game.PlaceId ~= 0) or RunService:IsRunning() then
	warn("[GridironBackdrop][07] Run in Studio Edit mode on Gridiron (PlaceId 113912396823399) only.")
	return
end

local function ensureFolder(parent, name)
	local f = parent:FindFirstChild(name)
	if not f then
		f = Instance.new("Folder")
		f.Name = name
		f.Parent = parent
	end
	return f
end

local rsShared = ensureFolder(ReplicatedStorage, "Shared")
local rsShow = ensureFolder(ReplicatedStorage, "GridironShowcase")

local function ensureBindable(name)
	local ev = rsShow:FindFirstChild(name)
	if not ev then
		ev = Instance.new("BindableEvent")
		ev.Name = name
		ev.Parent = rsShow
	end
	return ev
end

ensureBindable("SetMode")
ensureBindable("RefreshRig")

local apiMod = rsShared:FindFirstChild("ShowcaseCameraAPI")
if apiMod then
	apiMod:Destroy()
end

apiMod = Instance.new("ModuleScript")
apiMod.Name = "ShowcaseCameraAPI"
apiMod.Source = [[
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local API = {}

local function getFolder()
	return ReplicatedStorage:WaitForChild("GridironShowcase", 5)
end

-- Switch live 3D stadium showcase camera: "Home" | "Creator" | "Face" | "Off"
function API.SetMode(mode: string)
	local f = getFolder()
	if f and f:FindFirstChild("SetMode") then
		f.SetMode:Fire(mode)
	end
end

-- Re-sync ShowcaseRig appearance from a character model (or LocalPlayer.Character)
function API.RefreshRig(sourceModel: Model?)
	local f = getFolder()
	if f and f:FindFirstChild("RefreshRig") then
		f.RefreshRig:Fire(sourceModel)
	end
end

function API.GetStage()
	return workspace:FindFirstChild("GridironShowcaseStage")
end

return API
]]
apiMod.Parent = rsShared

print("[GridironBackdrop][07] Installed ShowcaseCameraAPI and GridironShowcase BindableEvents.")
