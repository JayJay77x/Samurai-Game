local run=game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(),"Run in Studio edit mode.")
assert(game.PlaceId==113912396823399,"Open Gridiron (113912396823399).")
local ui=game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R07Step")==1,"Run R07b first.")
local hub=ui.MainHub
local helper=hub.LiveR06
local src=helper.Source
local a=assert(src:find('\tif name=="MatchModeRouter" then',1,true))
local b=assert(src:find('\treturn unique(storage,{[name]=true},isRemote)',a,true))
helper.Source=src:sub(1,a-1)..src:sub(b)
helper:SetAttribute("RouterRequestName",nil)
hub.TransitionClient.Source=[==[
local players=game:GetService("Players")
local teleport=game:GetService("TeleportService")
local storage=game:GetService("ReplicatedStorage")
local view=require(game:GetService("ReplicatedFirst"):WaitForChild("GridironLoadingView"))
local player=players.LocalPlayer
local playerGui=player:WaitForChild("PlayerGui")
local picker=script.Parent.Parent.ModePicker
local themes={QuickMatch="quick_match",MainMatch="main_match",Park2v2="park",Park3v3="park"}
local titles={Park2v2="PARK 2V2",Park3v3="PARK 3V3"}
local active,handoff
local function status(text)
	picker.Landscape.Status.Text=text
	picker.Portrait.Status.Text=text
end
local function create(id,phase,ratio,cancel)
	local gui,label,fill,button=view.create(themes[id] or "join",phase,ratio,cancel)
	local panel=gui.Backdrop.Panel
	if titles[id] then panel.Destination.Text=titles[id] end
	if id=="Park3v3" then panel.Tip.Text="Tip: Spread out to give the ball carrier an outlet." end
	return gui,label,fill,button
end
local function setTeleportGui(id)
	local gui=create(id,"Arriving at destination…",.88,false)
	if pcall(function() teleport:SetTeleportGui(gui) end) then
		if handoff then handoff:Destroy() end
		handoff=gui
	else
		gui:Destroy()
	end
end
local function close(copy)
	if not active then return end
	active.gui:Destroy()
	active=nil
	setTeleportGui("join")
	status(copy)
end
local function call(name)
	local node=storage:FindFirstChild(name)
	if not node then return false end
	if node:IsA("RemoteFunction") then return pcall(function() return node:InvokeServer() end) end
	if node:IsA("RemoteEvent") then return pcall(function() node:FireServer() end) end
	return false
end
local function number(n)
	if type(n)=="number" and n>=0 and n<1e7 then return math.floor(n) end
	if type(n)=="table" then return #n end
end
local function elapsed(r)
	return math.max(0,math.floor(os.clock()-r.clock+r.elapsed))
end
local function draw(r)
	if r.departing then return end
	local t=elapsed(r)
	local clock=("%02d:%02d"):format(math.floor(t/60),t%60)
	local count=r.found and (r.total and ("%d/%d players found"):format(r.found,r.total) or
		("%d players found"):format(r.found)) or "Waiting for player count"
	r.label.Text=(r.note or r.phase).."  /  "..clock.."\n"..count
	local progress=r.found and r.total and r.total>0 and math.clamp(r.found/r.total,0,.95) or .15
	r.fill.Size=UDim2.fromScale(progress,1)
end
local function receive(r,value,extra)
	if active~=r or r.departing then return end
	local data=type(value)=="table" and value or type(extra)=="table" and extra or {}
	local payload=data.queue or data.queueStatus
	if type(payload)=="table" then data=payload end
	local id=data.modeId or data.mode or data.Mode
	if themes[id] and id~=r.id then return end
	local phase=data.state or data.status or (type(value)=="string" and value)
	phase=type(phase)=="string" and phase:lower():gsub("[%s_%-]","") or ""
	local queued=data.inQueue
	if queued==nil then queued=data.queued end
	if phase=="failed" or phase=="rejected" or phase=="error" then
		close("Could not join the match. Try again."); return
	end
	if phase=="cancelled" or phase=="canceled" or phase=="leftqueue"
		or ((r.queued or r.leaving) and (queued==false or phase=="idle" or phase=="notqueued")) then
		close(r.leaving and "Left the queue." or "Queue ended."); return
	end
	local found=number(data.playersFound or data.PlayersFound or data.queuedPlayers or data.playerCount)
	local total=number(data.playersRequired or data.requiredPlayers or data.maxPlayers or data.capacity)
	local time=number(data.timeInQueue or data.secondsInQueue or data.queueSeconds or data.elapsedSeconds)
	if found then r.found=found end
	if total and total>0 then r.total=total end
	if time and time>elapsed(r) then r.clock,r.elapsed=os.clock(),time end
	if phase=="matched" or phase=="matchfound" or phase=="ready" or phase=="teleporting" then
		r.queued,r.phase=true,"Match found"
	elseif queued==true or phase=="queued" or phase=="queue" or phase=="searching" or found then
		r.queued,r.phase=true,"Searching for players"
	end
	if not r.leaving and r.queued then r.note=nil end
	draw(r)
end
local function open(id,canCancel)
	local gui,label,fill,cancel=create(id,"Requesting a match…",.15,canCancel)
	local r={id=id,gui=gui,label=label,fill=fill,cancel=cancel,phase="Requesting a match…",
		clock=os.clock(),elapsed=0,revision=0}
	if id=="Park2v2" or id=="Park3v3" then r.total=id=="Park2v2" and 4 or 6 end
	active=r
	gui.Parent=playerGui
	cancel.Activated:Connect(function()
		if active~=r or r.departing or r.leaving then return end
		r.leaving,r.note=true,"Leaving queue…"
		draw(r)
		local ok,result=call("LeaveQueue")
		if active~=r or r.departing then return end
		local accepted=type(result)=="table" and (result.success==true or result.ok==true)
		local rejected=type(result)=="table" and (result.success==false or result.ok==false)
		if not ok or result==false or rejected then
			r.leaving,r.note=false,"Could not leave queue. Try Cancel again."
		elseif result==true or accepted then
			close("Left the queue."); return
		else
			task.delay(8,function()
				if active~=r or r.departing or not r.leaving then return end
				r.leaving,r.note=false,"No leave confirmation. Try Cancel again."
				draw(r)
			end)
		end
		draw(r)
	end)
	return r
end
local function poll(r)
	if active~=r or r.departing then return end
	local serial=r.revision
	local ok,data=call("GetQueueStatus")
	if ok and r.revision==serial then receive(r,data) end
	if active==r and not r.departing then task.delay(3,function() poll(r) end) end
end
local function tick(r)
	if active~=r or r.departing then return end
	if not r.queued and not r.leaving and not r.note and elapsed(r)>=25 then r.note="Awaiting queue confirmation" end
	draw(r)
	task.delay(1,function() tick(r) end)
end
local changes=storage:FindFirstChild("MatchmakingStateChanged")
if changes and changes:IsA("RemoteEvent") then
	changes.OnClientEvent:Connect(function(value,extra)
		if active then active.revision+=1; receive(active,value,extra) end
	end)
end
picker.GridironDestinationSelected.Event:Connect(function(id)
	if not themes[id] or active then return end
	local request=storage:FindFirstChild("PlayNowRequest")
	if not request or not request:IsA("RemoteEvent") then status("Play Now is unavailable."); return end
	status("")
	local r=open(id,true)
	setTeleportGui(id)
	if not pcall(function() request:FireServer(id) end) then close("Could not request a match. Try again."); return end
	tick(r)
	task.delay(2,function() poll(r) end)
end)
player.OnTeleport:Connect(function(state)
	if state==Enum.TeleportState.Failed then close("Could not travel. Choose a match to retry."); return end
	if state~=Enum.TeleportState.Started and state~=Enum.TeleportState.WaitingForServer
		and state~=Enum.TeleportState.InProgress then return end
	local r=active or open("join",false)
	r.departing,r.cancel.Visible=true,false
	local sending=state==Enum.TeleportState.InProgress
	r.label.Text=sending and "Travel in progress…" or "Connecting to server…"
	r.fill.Size=UDim2.fromScale(sending and .84 or .55,1)
end)
teleport.TeleportInitFailed:Connect(function(who)
	if who==player then close("Could not travel. Choose a match to retry.") end
end)
setTeleportGui("join")
picker.LoadingClientReady.Value=true
]==]
ui:SetAttribute("R07Step",2)
print("R07c: Play Now wired.")
