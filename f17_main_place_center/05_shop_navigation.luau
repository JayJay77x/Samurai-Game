-- Studio command bar, edit mode. Install the shop prompt navigation contract.
local rs = game:GetService("ReplicatedStorage")
local sss = game:GetService("ServerScriptService")
local scripts = assert(game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts"),
	"Missing StarterPlayerScripts")

local serverSource = [=[
local prompts = game:GetService("ProximityPromptService")
local package = game:GetService("ReplicatedStorage"):FindFirstChild("GridironPlazaNavigation")
local request = package and package:FindFirstChild("OpenShop")
if not (request and request:IsA("RemoteEvent")) then return end
local shopNames = {Store = "GDProShop", MyPlayerLook = "BarberAndLookStudio", Locker = "GearAndBallVault"}

prompts.PromptTriggered:Connect(function(prompt, player)
	if prompt.Name ~= "PlazaShopPrompt" then return end
	local route = prompt:GetAttribute("PlazaDestination")
	local shopName = type(route) == "string" and shopNames[route]
	if not shopName then return end
	local map = workspace:FindFirstChild("Map")
	local plaza = map and map:FindFirstChild("MainPlaceCenter")
	local shops = plaza and plaza:FindFirstChild("Storefronts")
	local shop = shops and shops:FindFirstChild(shopName)
	if shop and plaza:GetAttribute("GridironPlaza") == true and prompt:IsDescendantOf(shop) then
		request:FireClient(player, route)
	end
end)
]=]

local clientSource = [=[
local player = game:GetService("Players").LocalPlayer
local package = game:GetService("ReplicatedStorage"):WaitForChild("GridironPlazaNavigation", 10)
if not (player and package) then return end
local remote = package:WaitForChild("OpenShop", 10)
local navigation = package:WaitForChild("PlazaNavigate", 10)
if not (remote and remote:IsA("RemoteEvent") and navigation and navigation:IsA("BindableEvent")) then return end

local function guiChild(parent, name)
	local child = parent and parent:FindFirstChild(name)
	return if child and child:IsA("GuiObject") then child else nil
end

local function openExistingView(route)
	local playerGui = player:FindFirstChildOfClass("PlayerGui")
	local ui = playerGui and playerGui:FindFirstChild("GridironUI")
	if not (ui and ui:IsA("ScreenGui") and ui.Enabled) then return end
	local root = guiChild(ui, "Root")
	local views = guiChild(root, "Views")
	local view, panel
	if route == "Store" then
		view = guiChild(views, "StoreView")
		local locker = guiChild(view, "LockerView")
		if locker then locker.Visible = false end
	elseif route == "MyPlayerLook" then
		view = guiChild(views, "MyPlayerLookView") or guiChild(views, "LookView")
		if not view then
			view = guiChild(views, "CreatorView")
			panel = guiChild(view, "MyPlayerLookView") or guiChild(view, "LookView")
		end
	elseif route == "Locker" then
		view = guiChild(views, "LockerView")
		if not view then
			view = guiChild(views, "StoreView")
			panel = guiChild(view, "LockerView")
		end
	end
	if not view then return end
	for _, other in views:GetChildren() do
		if other:IsA("GuiObject") then other.Visible = other == view end
	end
	if panel then panel.Visible = true end
	views.Visible, root.Visible = true, true
end

local routes = {Store = true, MyPlayerLook = true, Locker = true}
navigation.Event:Connect(function(route)
	if type(route) == "string" and routes[route] and navigation:GetAttribute("HandledByGridironUI") ~= true then
		openExistingView(route)
	end
end)
remote.OnClientEvent:Connect(function(route)
	if type(route) == "string" and routes[route] then navigation:Fire(route) end
end)
]=]

local function owned(parent, name)
	local old = parent:FindFirstChild(name)
	assert(not old or old:GetAttribute("GridironPlaza") == true, name .. " already in use")
	return old
end
local function install(class, name, source, parent)
	local old = owned(parent, name)
	if old then old:Destroy() end
	local scriptObject = Instance.new(class)
	scriptObject.Name, scriptObject.Source = name, source
	scriptObject:SetAttribute("GridironPlaza", true)
	scriptObject.Parent = parent
end

local package = owned(rs, "GridironPlazaNavigation")
if not package then
	package = Instance.new("Folder")
	package.Name = "GridironPlazaNavigation"
	package:SetAttribute("GridironPlaza", true)
	for class, name in pairs({RemoteEvent = "OpenShop", BindableEvent = "PlazaNavigate"}) do
		local event = Instance.new(class)
		event.Name, event.Parent = name, package
	end
	package.Parent = rs
end
install("Script", "GridironPlazaPromptRouter", serverSource, sss)
install("LocalScript", "GridironPlazaNavigation", clientSource, scripts)
print("[Main Place Center] Shop navigation contract installed")
