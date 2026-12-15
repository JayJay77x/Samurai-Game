-- 11_remotes_and_stage.luau
-- Edit-mode idempotent chunk: installs GridironUIModules (RemotesBridge for all 16 ReplicatedStorage
-- remotes + StageAndViewport for StarterCharacter ViewportFrames and GridironShowcaseStage camera).

local StarterGui = game:GetService("StarterGui")
local gui = StarterGui:WaitForChild("GridironUI")

local mods = gui:FindFirstChild("GridironUIModules")
if not mods then
	mods = Instance.new("Folder")
	mods.Name = "GridironUIModules"
	mods.Parent = gui
end

for _, n in ipairs({ "RemotesBridge", "StageAndViewport" }) do
	local old = mods:FindFirstChild(n)
	if old then old:Destroy() end
end

local remotesSrc = [=[
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local M = {}
local cache: { [string]: Instance? } = {}

local function findNode(name: string): Instance?
	if cache[name] ~= nil then return cache[name] end
	local node = ReplicatedStorage:FindFirstChild(name) or ReplicatedStorage:FindFirstChild(name, true)
	cache[name] = node
	return node
end

local function callRemote(name: string, ...): (boolean, any)
	local node = findNode(name)
	if not node then return false, "Missing: " .. name end
	if node:IsA("RemoteFunction") then return pcall(node.InvokeServer, node, ...)
	elseif node:IsA("RemoteEvent") then return pcall(node.FireServer, node, ...) end
	return false, "Invalid class"
end

local function readModule(name: string): any
	local node = findNode(name)
	if node and node:IsA("ModuleScript") then
		local ok, data = pcall(require, node)
		if ok then return data end
	end
	return nil
end

local function connectEvent(name: string, cb: (...any) -> ()): RBXScriptConnection?
	local node = findNode(name)
	if node and node:IsA("RemoteEvent") then return node.OnClientEvent:Connect(cb) end
	return nil
end

function M.playNow(modeId: string?) return callRemote("PlayNowRequest", modeId or "Park") end
function M.getMatchModes()
	local ok, res = callRemote("GetMatchModes")
	return (ok and type(res) == "table") and res or readModule("MatchModeConfig")
end
function M.getMatchModeConfig() return readModule("MatchModeConfig") end
function M.queueForMatch(modeId: string) return callRemote("QueueForMatch", modeId) end
function M.leaveQueue() return callRemote("LeaveQueue") end
function M.getQueueStatus() return callRemote("GetQueueStatus") end
function M.onMatchmakingStateChanged(cb: (...any) -> ()) return connectEvent("MatchmakingStateChanged", cb) end
function M.getCosmeticsCatalog() return readModule("GridironCosmetics") end
function M.getFreeCosmetics() return callRemote("GetFreeCosmetics") end
function M.equipCosmetic(itemId: string, cat: string?) return callRemote("EquipCosmetic", itemId, cat) end
function M.redeemCode(code: string) return callRemote("RedeemCode", code) end
function M.claimDailyReward() return callRemote("ClaimDailyReward") end
function M.getRepConfig() return readModule("RepConfig") end
function M.getRepProfile() return callRemote("GetRepProfile") end
function M.onRepUpdated(cb: (...any) -> ()) return connectEvent("RepUpdated", cb) end

return M
]=]

local stageSrc = [=[
local Players = game:GetService("Players")
local StarterPlayer = game:GetService("StarterPlayer")
local UserInputService = game:GetService("UserInputService")
local M = {}

function M.refreshViewport(vp: ViewportFrame, yawDeg: number?): Model?
	if not vp then return nil end
	for _, ch in ipairs(vp:GetChildren()) do
		if ch:IsA("WorldModel") or ch:IsA("Model") or ch:IsA("Camera") then ch:Destroy() end
	end
	local wm = Instance.new("WorldModel"); wm.Name = "WorldModel"; wm.Parent = vp
	local cam = Instance.new("Camera"); cam.Name = "ViewportCamera"; cam.FieldOfView = 34; cam.Parent = vp
	vp.CurrentCamera = cam

	local source: Instance? = StarterPlayer:FindFirstChild("StarterCharacter")
	if not source then
		local lp = Players.LocalPlayer
		source = lp and lp.Character
	end
	if not source then return nil end

	local prev = source.Archivable; source.Archivable = true
	local clone = source:Clone(); source.Archivable = prev
	if not clone or not clone:IsA("Model") then return nil end

	for _, d in ipairs(clone:GetDescendants()) do
		if d:IsA("BaseScript") or d:IsA("Sound") then d:Destroy()
		elseif d:IsA("BasePart") then d.Anchored = true end
	end
	clone.Name = "PreviewRig"; clone.Parent = wm

	local cf, sz = clone:GetBoundingBox()
	local dist = math.max(sz.Y * 1.48, 7.2)
	local off = CFrame.Angles(0, math.rad(yawDeg or 0), 0):VectorToWorldSpace(Vector3.new(0, sz.Y * 0.08, dist))
	cam.CFrame = CFrame.lookAt(cf.Position + off, cf.Position + Vector3.new(0, sz.Y * 0.02, 0))
	return clone
end

function M.bindDragOrbit(zone: GuiObject, onRotate: (number) -> ())
	local dragging, lastX = false, 0
	zone.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true; lastX = inp.Position.X
		end
	end)
	UserInputService.InputChanged:Connect(function(inp)
		if not dragging then return end
		if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
			local dx = inp.Position.X - lastX; lastX = inp.Position.X; onRotate(dx * 0.55)
		end
	end)
	UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dragging = false end
	end)
end

function M.setShowcaseCamera(active: boolean)
	local cam = workspace.CurrentCamera
	if not cam then return end
	if not active then
		cam.CameraType = Enum.CameraType.Custom
		local lp = Players.LocalPlayer
		local hum = lp and lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
		if hum then cam.CameraSubject = hum end
		return
	end
	local stage = workspace:FindFirstChild("GridironShowcaseStage")
	if not stage then return end
	local camPart = stage:FindFirstChild("CameraPart", true) or stage:FindFirstChild("ShowcaseCamera", true) or stage:FindFirstChild("CamAnchor", true)
	local rig = stage:FindFirstChild("ShowcaseRig", true) or stage:FindFirstChild("football player rig 2", true) or stage:FindFirstChildOfClass("Model")
	if camPart and camPart:IsA("BasePart") then
		cam.CameraType = Enum.CameraType.Scriptable; cam.FieldOfView = 42; cam.CFrame = camPart.CFrame
	elseif rig and rig:IsA("Model") then
		local cf, sz = rig:GetBoundingBox()
		local look = cf.Position + Vector3.new(-2.4, sz.Y * 0.08, 0)
		local eye = cf.Position + cf.LookVector * math.max(sz.Y * 1.9, 10.5) + Vector3.new(-2.6, sz.Y * 0.25, 0)
		cam.CameraType = Enum.CameraType.Scriptable; cam.FieldOfView = 42; cam.CFrame = CFrame.lookAt(eye, look)
	end
end

return M
]=]

local rb = Instance.new("ModuleScript"); rb.Name = "RemotesBridge"; rb.Source = remotesSrc; rb.Parent = mods
local sv = Instance.new("ModuleScript"); sv.Name = "StageAndViewport"; sv.Source = stageSrc; sv.Parent = mods

print("[GridironUI 11] Installed RemotesBridge & StageAndViewport.")
