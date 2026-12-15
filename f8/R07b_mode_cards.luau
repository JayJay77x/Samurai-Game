local run=game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(),"Run in Studio edit mode.")
assert(game.PlaceId==113912396823399,"Open Gridiron (113912396823399).")
local ui=game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R06Step")==4 and not ui:GetAttribute("R07Step"),"Run R06e, then R07b once.")
local hub,picker=ui.MainHub,ui.ModePicker
local cards={
	{"quick_match","QuickMatch","Quick Match","STANDARD RULES / MATCHMAKING"},
	{"main_match","MainMatch","Main Match","FULL GAME / TEAM FOOTBALL"},
	{"park","Park2v2","Park 2v2","2V2 / 4 PLAYERS"},
	{"park3","Park3v3","Park 3v3","3V3 / 6 PLAYERS"},
	{"main_plaza","Plaza","Main Plaza","COMING SOON / FREE ROAM + SHOPS"},
}
for _, layout in ipairs({picker.Portrait,picker.Landscape}) do
	local phone=layout==picker.Portrait
	local rail=phone and layout.Destinations or layout
	local third=rail.park:Clone()
	third.Name,third.Parent="park3",rail
	local art=third.Illustration
	for _, p in ipairs(art:GetChildren()) do if p.Name=="Player" then p:Destroy() end end
	for _, x in ipairs({.31,.63}) do
		for _, y in ipairs({.29,.46,.63}) do
			local dot=Instance.new("Frame")
			dot.Name,dot.Position,dot.Size="Player",UDim2.fromScale(x,y),UDim2.fromScale(.061,.084)
			dot.BorderSizePixel,dot.BackgroundColor3,dot.Parent=0,Color3.fromHex("DBDFBA"),art
		end
	end
	local scroll=rail
	if not phone then
		scroll=Instance.new("ScrollingFrame")
		scroll.Name,scroll.Position,scroll.Size="Destinations",UDim2.fromOffset(0,78),UDim2.new(1,0,1,-185)
		scroll.CanvasSize,scroll.ScrollBarThickness=UDim2.fromOffset(0,236),3
		scroll.BackgroundTransparency,scroll.BorderSizePixel,scroll.ClipsDescendants=1,0,true
		scroll.ScrollingDirection,scroll.Parent=Enum.ScrollingDirection.Y,layout
	end
	for i,spec in ipairs(cards) do
		local card=rail[spec[1]]
		local col,row=(i-1)%3,math.floor((i-1)/3)
		card.Position=phone and UDim2.fromOffset(12,(i-1)*117)
			or UDim2.new(col/3,12,0,row*117)
		card.Size=phone and UDim2.new(1,-24,0,106) or UDim2.new(1/3,-24,0,106)
		card.Parent=scroll
		card.ModeName.Text,card.Rules.Text=spec[3],spec[4]
		card.ModeName.TextTruncate=Enum.TextTruncate.AtEnd
		if spec[2]=="Plaza" then card.Select:SetAttribute("Destination",nil)
		else card.Select:SetAttribute("Destination",spec[2]) end
		card.Select.Active,card.Select.Selectable=spec[2]~="Plaza",spec[2]~="Plaza"
		card.Select.Visible=spec[2]~="Plaza"
		card:SetAttribute("R07Fallback",spec[4])
	end
	if phone then rail.CanvasSize=UDim2.fromOffset(0,583) end
end
hub.ModeRouting.Source=[==[
local storage=game:GetService("ReplicatedStorage")
local gui=script.Parent.Parent.ModePicker
local ready=gui.LoadingClientReady
local selected=gui.GridironDestinationSelected
local allowed={QuickMatch=true,MainMatch=true,Park2v2=true,Park3v3=true}
local records,live={},{}
local buttons={}
local function positive(n)
	return type(n)=="number" and n==n and n>0 and n<10000 and math.floor(n) or nil
end
local function apply(data, target)
	if type(data)~="table" then return end
	local collection=data.modes or data.Modes or data
	if type(collection)~="table" then return end
	for key, row in pairs(collection) do
		if type(row)~="table" then continue end
		local id=row.id or row.Id or row.mode or row.Mode or row.ModeId or row.key or row.Key or key
		if not allowed[id] then continue end
		local info=target[id] or {}
		local label=row.label or row.Label or row.displayName or row.DisplayName or row.name or row.Name
		local count=positive(row.playerCount or row.PlayerCount or row.maxPlayers or row.MaxPlayers
			or row.playersRequired or row.PlayersRequired or row.capacity or row.Capacity)
		local enabled=row.enabled
		if enabled==nil then enabled=row.Enabled end
		if enabled==nil then enabled=row.available end
		if enabled==nil then enabled=row.Available end
		if type(label)=="string" and #label>0 and #label<=60 then info.label=label end
		if count then info.count=count end
		if type(enabled)=="boolean" then info.enabled=enabled end
		target[id]=info
	end
	for _, entry in ipairs(buttons) do
		local button,id=entry[1],entry[2]
		local fallback,override=records[id] or {},live[id] or {}
		local label,count=override.label or fallback.label,override.count or fallback.count
		local enabled=override.enabled
		if enabled==nil then enabled=fallback.enabled end
		local card=button.Parent
		if label then card.ModeName.Text=label end
		local copy=count and ("%d PLAYERS"):format(count) or card:GetAttribute("R07Fallback")
		card.Rules.Text=enabled==false and "UNAVAILABLE / "..copy or copy
		button.Active,button.Selectable,button.Visible=enabled~=false,enabled~=false,enabled~=false
		button:SetAttribute("R07Disabled",enabled==false)
	end
end
local function config(node)
	if not node then return end
	if node:IsA("ObjectValue") then node=node.Value end
	if not node then return end
	if node:IsA("ModuleScript") then
		local ok,data=pcall(require,node)
		if ok then return data end
	elseif node:IsA("StringValue") then
		local ok,data=pcall(function() return game:GetService("HttpService"):JSONDecode(node.Value) end)
		if ok then return data end
	elseif node:IsA("Folder") then
		local data={}
		for _, child in ipairs(node:GetChildren()) do
			if allowed[child.Name] then
				local row=child:GetAttributes()
				for _, field in ipairs(child:GetChildren()) do
					if field:IsA("StringValue") or field:IsA("IntValue") or field:IsA("NumberValue")
						or field:IsA("BoolValue") then row[field.Name]=field.Value end
				end
				data[child.Name]=row
			end
		end
		return data
	end
end
for _, node in ipairs(gui:GetDescendants()) do
	local id=node:GetAttribute("Destination")
	if node:IsA("TextButton") and allowed[id] then
		table.insert(buttons,{node,id})
		node.Activated:Connect(function()
			if ready.Value and not node:GetAttribute("R07Disabled") then selected:Fire(id) end
		end)
	end
end
task.spawn(function() apply(config(storage:FindFirstChild("MatchModeConfig")),records) end)
local querying=false
local function refresh()
	if querying then return end
	local remote=storage:FindFirstChild("GetMatchModes")
	if not remote or not remote:IsA("RemoteFunction") then return end
	querying=true
	task.spawn(function()
		local ok,data=pcall(function() return remote:InvokeServer() end)
		querying=false
		if ok then apply(data,live) end
	end)
end
gui:GetPropertyChangedSignal("Enabled"):Connect(function()
	if gui.Enabled then refresh() end
end)
if gui.Enabled then refresh() end
]==]
ui:SetAttribute("R07Step",1)
print("Gridiron R07b: four match modes and unavailable Main Plaza.")
