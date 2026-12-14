local run=game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(),"Run in Studio edit mode.")
assert(game.PlaceId==113912396823399,"Open Gridiron (113912396823399).")
local ui=game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R05Step")==3,"Run R05c first.")
local first=game:GetService("ReplicatedFirst")
assert(first:FindFirstChild("GridironLoadingView"),"Missing GridironLoadingView.")
local hub,picker=ui.MainHub,ui.ModePicker
local join,client=Instance.new("LocalScript"),Instance.new("LocalScript")
local cancelEvent=Instance.new("BindableEvent")
cancelEvent.Name,cancelEvent.Parent="GridironDestinationCancelled",picker
local ready=Instance.new("BoolValue")
ready.Name,ready.Parent="LoadingClientReady",picker
join.Name,client.Name="GridironJoinLoading","TransitionClient"
join:SetAttribute("GridironR05Managed",true)
client:SetAttribute("GridironR05Managed",true)
join.Source=[==[
local first=game:GetService("ReplicatedFirst")
local players=game:GetService("Players")
local teleport=game:GetService("TeleportService")
local view=require(first:WaitForChild("GridironLoadingView"))
while not players.LocalPlayer do players:GetPropertyChangedSignal("LocalPlayer"):Wait() end
local player=players.LocalPlayer
local playerGui=player:WaitForChild("PlayerGui")
if game:IsLoaded() then return end
local incoming=teleport:GetArrivingTeleportGui()
local gui
if incoming and incoming:IsA("ScreenGui") and incoming:GetAttribute("GridironR05Loading")==true then
	gui=incoming
else
	gui=view.create("join","Connecting to Gridiron…",.28,false)
end
gui.Parent=playerGui
first:RemoveDefaultLoadingScreen()
if not game:IsLoaded() then game.Loaded:Wait() end
gui:Destroy()
]==]
client.Source=[==[
local players=game:GetService("Players")
local first=game:GetService("ReplicatedFirst")
local teleport=game:GetService("TeleportService")
local storage=game:GetService("ReplicatedStorage")
local view=require(first:WaitForChild("GridironLoadingView"))
local player=players.LocalPlayer
local playerGui=player:WaitForChild("PlayerGui")
local picker=script.Parent.Parent.ModePicker
local remote=storage:WaitForChild("GridironModeRequest")
local cancelEvent=picker.GridironDestinationCancelled
local modes={park=true,main_plaza=true,quick_match=true,main_match=true}
local active
local teleportGui
local function pickerStatus(text)
	picker.Landscape.Status.Text=text
	picker.Portrait.Status.Text=text
end
local function setTeleportGui(id)
	local nextGui=view.create(id,"Arriving at destination…",.88,false)
	local ok=pcall(function() teleport:SetTeleportGui(nextGui) end)
	if ok then
		if teleportGui then teleportGui:Destroy() end
		teleportGui=nextGui
	else
		nextGui:Destroy()
	end
end
local function close()
	if not active then return end
	active.gui:Destroy()
	active=nil
	setTeleportGui("join")
end
local function open(id,phase,ratio,canCancel)
	local gui,status,fill,cancel=view.create(id,phase,ratio,canCancel)
	local request={id=id,gui=gui,status=status,fill=fill,cancel=cancel}
	active=request
	cancel.Activated:Connect(function()
		if active~=request or request.departing then return end
		close()
		pickerStatus(request.sent and "Loading closed; travel may still start." or "")
		cancelEvent:Fire(id)
	end)
	gui.Parent=playerGui
	return request
end
local function fail()
	if not active then return end
	close()
	pickerStatus("Could not travel. Choose a destination to retry.")
end
picker.GridironDestinationSelected.Event:Connect(function(id)
	if not modes[id] or active then return end
	local enabled=remote:GetAttribute("ServerReady")==true
	local request=open(id,enabled and "Requesting a destination…" or "Destination not connected yet.",enabled and .27 or 0,true)
	if not enabled then return end
	setTeleportGui(id)
	request.sent=true
	local ok=pcall(function() remote:FireServer(id) end)
	if not ok then fail(); return end
	task.delay(25,function()
		if active~=request or request.departing then return end
		close()
		cancelEvent:Fire(id)
		pickerStatus("No travel update received. The request may still be pending.")
	end)
end)
player.OnTeleport:Connect(function(state)
	if state==Enum.TeleportState.Failed then fail(); return end
	if state~=Enum.TeleportState.Started and state~=Enum.TeleportState.WaitingForServer
		and state~=Enum.TeleportState.InProgress then return end
	local request=active or open("join","Connecting to server…",.52,false)
	request.departing=true
	request.cancel.Visible=false
	local sending=state==Enum.TeleportState.InProgress
	request.status.Text=sending and "Travel in progress…" or "Connecting to server…"
	request.fill.Size=UDim2.fromScale(sending and .84 or .55,1)
end)
teleport.TeleportInitFailed:Connect(function(who)
	if who==player then fail() end
end)
setTeleportGui("join")
picker.LoadingClientReady.Value=true
]==]
hub.ModeRouting.Source=[==[
local gui=script.Parent.Parent.ModePicker
local selected=gui.GridironDestinationSelected
local ready=gui.LoadingClientReady
for _, node in ipairs(gui:GetDescendants()) do
	local id=node:GetAttribute("Destination")
	if node:IsA("TextButton") and id then
		node.Activated:Connect(function()
			if ready.Value then selected:Fire(id) end
		end)
	end
end
]==]
join.Parent,client.Parent=first,hub
ui:SetAttribute("R05Step",4)
print("Gridiron R05d: join presentation, destination requests and teleport progress UI.")
