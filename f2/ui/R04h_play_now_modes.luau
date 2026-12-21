local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local ui = game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R04Step") == 7, "Run R04g first.")
local storage = game:GetService("ReplicatedStorage")
local remote = storage:FindFirstChild("GridironModeRequest") or Instance.new("RemoteEvent")
assert(remote:IsA("RemoteEvent"), "GridironModeRequest must be a RemoteEvent.")
remote.Name,remote.Parent = "GridironModeRequest",storage
local hub = ui.MainHub
local U = require(hub.InterfaceR04)
local desktop,phone = U.screen(ui,"ModePicker")
local chosen = Instance.new("BindableEvent")
chosen.Name,chosen.Parent = "GridironDestinationSelected",ui.ModePicker
local modes = {
	{"Quick Match","quick_match","STANDARD RULES / MATCHMAKING","783D27"},
	{"Main Match","main_match","FULL GAME / TEAM FOOTBALL","233D57"},
	{"The Park","park","2V2 / SMALL-SIDE FIELD","215447"},
	{"Main Plaza","main_plaza","FREE ROAM / SHOPS","534937"},
}
local function paint(parent,n,x,y,w,h,hex)
	return U.new("Frame",parent,n,UDim2.fromScale(x,y),UDim2.fromScale(w,h),hex)
end
local function draw(art,i)
	if i <= 2 then
		for j = 1,4 do paint(art,"Hash",j*.18,.63,.065,.018,"B4BDA2") end
		if i == 1 then
			for j = 1,3 do
				local leg = paint(art,"RouteBreak",.23+j*.137,.23,.19,.048,"E3CA8A")
				leg.Rotation = -36
				paint(art,"RouteStem",.29+j*.137,.34,.030,.29,"E3CA8A")
			end
		else
			paint(art,"Post",.48,.42,.036,.32,"F3D997")
			paint(art,"Crossbar",.26,.40,.48,.047,"F3D997")
			for _, x in ipairs({.26,.704}) do paint(art,"Upright",x,.19,.036,.22,"F3D997") end
			paint(art,"Field",.13,.77,.74,.031,"A8B9BA")
		end
	elseif i == 3 then
		paint(art,"Turf",.10,.21,.80,.60,"396959")
		paint(art,"GoalA",.10,.21,.15,.60,"214339")
		paint(art,"GoalB",.75,.21,.15,.60,"214339")
		paint(art,"Midfield",.49,.21,.020,.60,"D3DAA9")
		for _, p in ipairs({{.31,.37},{.31,.59},{.63,.37},{.63,.59}}) do
			paint(art,"Player",p[1],p[2],.061,.084,"DBDFBA")
		end
	else
		paint(art,"Paving",.04,.72,.92,.09,"887F62")
		for j = 0,2 do
			local x = .13+j*.26
			local y = j==1 and .20 or .33
			paint(art,"Shop",x,y,.23,.72-y,"342C27")
			paint(art,"Awning",x,y+.10,.23,.058,"E8C783")
			paint(art,"Glass",x+.04,y+.20,.15,.72-y-.20,"A28655")
		end
	end
end
for _, p in ipairs({desktop,phone}) do
	local mobile = p == phone
	local cap = U.text("TextLabel",p,"Title","PLAY NOW",U.loc(12,7),UDim2.new(1,-24,0,43),31,22,nil,true)
	cap.TextXAlignment = Enum.TextXAlignment.Left
	local sub = U.text("TextLabel",p,"Subhead","CHOOSE A DESTINATION",U.loc(12,51),UDim2.new(1,-24,0,24),16,14)
	sub.TextXAlignment = Enum.TextXAlignment.Left
	local rail = p
	if mobile then
		rail = U.new("ScrollingFrame",p,"Destinations",U.loc(0,78),UDim2.new(1,0,1,-185))
		rail.CanvasSize,rail.ScrollBarThickness = U.size(0,472),3
		rail.ScrollingDirection,rail.ClipsDescendants = Enum.ScrollingDirection.Y,true
	end
	for i,m in ipairs(modes) do
		local x,y = ((i-1)%2)*.5, math.floor((i-1)/2)
		local pos = mobile and U.loc(12,(i-1)*117) or UDim2.new(x,12,0,91+y*192)
		local size = mobile and UDim2.new(1,-24,0,106) or UDim2.new(.5,-24,0,176)
		local card = U.new("Frame",rail,m[2],pos,size,"17232A")
		local art = U.new("Frame",card,"Illustration",UDim2.new(.63,0,0,0),UDim2.new(.37,0,1,0),m[4])
		draw(art,i)
		local heading = U.text("TextLabel",card,"ModeName",m[1],U.loc(14,13),UDim2.new(.61,-18,0,36),25,18,nil,true)
		local copy = U.text("TextLabel",card,"Rules",m[3],U.loc(14,51),UDim2.new(.58,-16,0,43),15,13)
		heading.TextXAlignment,copy.TextXAlignment = Enum.TextXAlignment.Left,Enum.TextXAlignment.Left
		copy.TextWrapped = true
		local button = U.text("TextButton",card,"Select","",U.loc(0,0),UDim2.fromScale(1,1),16,14)
		button.ZIndex = 3
		button:SetAttribute("Destination",m[2])
	end
	U.back(p,"Hub","MainHub")
	local hud = U.text("TextButton",p,"HUDPreview","HUD Preview",UDim2.new(1,-151,1,-62),U.size(139,50),16,14,"29343B")
	hud:SetAttribute("Action","open:BroadcastMatchHUD")
	U.text("TextLabel",p,"Status","",UDim2.new(0,12,1,-103),UDim2.new(1,-24,0,31),15,14)
end
for _, layout in ipairs({hub.Landscape,hub.Portrait}) do
	local card = layout == hub.Portrait and layout.ScrollArea.Content.FieldSection.Field or layout.Field
	card.OpenField:SetAttribute("Action","open:ModePicker")
	card.Details.Description.Text = "Choose a destination."
	layout.Playlist:Destroy()
end
hub.Navigation.Source = (hub.Navigation.Source:gsub('local back = {','local back = {\n\tModePicker = "MainHub",',1))
local client = Instance.new("LocalScript")
client.Name = "ModeRouting"
client.Source = [==[
local gui = script.Parent.Parent.ModePicker
local selected = gui.GridironDestinationSelected
local remote = game:GetService("ReplicatedStorage"):WaitForChild("GridironModeRequest")
for _, node in ipairs(gui:GetDescendants()) do
	local id = node:GetAttribute("Destination")
	if node:IsA("TextButton") and id then
		node.Activated:Connect(function()
			selected:Fire(id)
			-- The server must validate access and route the player before enabling this stub.
			local ready = remote:GetAttribute("ServerReady") == true
			gui.Landscape.Status.Text = ready and "Request sent." or "Destination is not connected yet."
			gui.Portrait.Status.Text = gui.Landscape.Status.Text
			if ready then remote:FireServer(id) end
		end)
	end
end
]==]
client.Parent = hub
ui:SetAttribute("R04Step",8)
print("Gridiron R04h: Quick Match, Main Match, The Park and Main Plaza added.")
