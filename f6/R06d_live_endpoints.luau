local run=game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(),"Run in Studio edit mode.")
assert(game.PlaceId==113912396823399,"Open Gridiron (113912396823399).")
local ui=game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R06Step")==2,"Run R06c first.")
local hub=ui.MainHub
local api=Instance.new("ModuleScript")
api.Name="LiveR06"
api:SetAttribute("GridironR05Managed",true)
api.Source=[==[
local storage=game:GetService("ReplicatedStorage")
local M={}
local function isRemote(node)
	return node and (node:IsA("RemoteFunction") or node:IsA("RemoteEvent"))
end
local function unique(parent,names,predicate)
	local found
	for _, node in ipairs(parent:GetDescendants()) do
		if names[node.Name] and predicate(node) then
			if found then return nil end
			found=node
		end
	end
	return found
end
function M.cosmetics()
	return unique(storage,{GridironCosmetics=true},function(node)
		return node:IsA("Folder") or node:IsA("ModuleScript")
	end)
end
function M.endpoint(name)
	if name=="MatchModeRouter" then
		local router=unique(storage,{MatchModeRouter=true},function(node)
			return isRemote(node) or node:IsA("Folder")
		end)
		if isRemote(router) then return router end
		if router then
			local configured=script:GetAttribute("RouterRequestName")
			local names=type(configured)=="string" and {[configured]=true}
				or {RequestMode=true,Request=true,JoinMode=true,SelectMode=true,RequestMatch=true}
			return unique(router,names,isRemote)
		end
		return nil
	end
	return unique(storage,{[name]=true},isRemote)
end
function M.call(remote,...)
	if not isRemote(remote) then return false,nil end
	local args=table.pack(...)
	local ok,result,message=pcall(function()
		if remote:IsA("RemoteFunction") then return remote:InvokeServer(table.unpack(args,1,args.n)) end
		remote:FireServer(table.unpack(args,1,args.n))
	end)
	return ok,result,message
end
function M.accepted(result)
	if type(result)=="boolean" then return result end
	if type(result)=="table" then
		for _, key in ipairs({"success","ok","Success","Ok"}) do
			if type(result[key])=="boolean" then return result[key] end
		end
	end
end
return M
]==]
api.Parent=hub
local client=hub.StoreCodes
client.Source=[==[
local hub=script.Parent
local API=require(hub.LiveR06)
local store=hub.Parent.StoreSeasonPass
local tracked,pending={},false
local function status(text)
	for _, pane in ipairs(tracked) do pane.Status.Text=text end
end
local function result(value)
	local accepted=API.accepted(value)
	status(accepted==true and "Code redeemed." or accepted==false and "Code rejected or already used."
		or "The server did not confirm redemption.")
end
local eventConnection
for _, layout in ipairs({store.Landscape,store.Portrait}) do
	local pane=layout.Codes.RedeemPane
	table.insert(tracked,pane)
	pane.Redeem.Activated:Connect(function()
		if pending then return end
		local code=pane.CodeEntry.Text:match("^%s*(.-)%s*$"):upper()
		if #code<2 or #code>32 or not code:match("^[A-Z0-9_%-]+$") then
			status("Enter a valid code (2–32 characters).")
			return
		end
		local remote=API.endpoint("RedeemCode")
		if not remote then status("Code service unavailable."); return end
		pending=true
		status("Checking code…")
		if remote:IsA("RemoteEvent") then
			eventConnection=remote.OnClientEvent:Connect(function(value)
				if not pending or API.accepted(value)==nil then return end
				pending=false
				eventConnection:Disconnect()
				eventConnection=nil
				result(value)
			end)
		end
		local ok,value=API.call(remote,code)
		if not ok or remote:IsA("RemoteFunction") then
			pending=false
			if eventConnection then eventConnection:Disconnect(); eventConnection=nil end
			if ok then result(value) else status("Could not reach the code service.") end
		elseif pending then
			local connection=eventConnection
			task.delay(10,function()
				if eventConnection~=connection then return end
				pending=false
				eventConnection:Disconnect()
				eventConnection=nil
				status("No redemption confirmation received.")
			end)
		end
	end)
end
]==]
local transition=hub.TransitionClient
local source=transition.Source
local function replace(from,to)
	local a,b=source:find(from,1,true)
	assert(a,"R06 cannot patch TransitionClient: "..from)
	source=source:sub(1,a-1)..to..source:sub(b+1)
end
replace('local storage=game:GetService("ReplicatedStorage")','local API=require(script.Parent.LiveR06)')
replace('local remote=storage:WaitForChild("GridironModeRequest")','')
replace('local enabled=remote:GetAttribute("ServerReady")==true','local remote=API.endpoint("MatchModeRouter")\n\tlocal enabled=remote~=nil')
replace('Destination not connected yet.','Match routing is unavailable.')
replace('local ok=pcall(function() remote:FireServer(id) end)\n\tif not ok then fail(); return end', [==[
local ok,result=API.call(remote,id)
	if active~=request or request.departing then return end
	if not ok then fail(); return end
	if API.accepted(result)==false then
		close()
		pickerStatus("The match router declined this request.")
		return
	end
]==])
transition.Source=source
ui:SetAttribute("R06Step",3)
print("Gridiron R06d: live RedeemCode and MatchModeRouter client adapters installed.")
