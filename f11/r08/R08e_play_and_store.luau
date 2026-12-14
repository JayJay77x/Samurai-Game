local run=game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(),"Run in Studio edit mode.")
assert(game.PlaceId==113912396823399,"Open Gridiron (113912396823399).")
local ui=game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R08Step")==4,"Run R08d first.")
local hub,picker=ui.MainHub,ui.ModePicker
local S=require(hub.StyleR08)
local U=S.U
for _, layout in ipairs({picker.Landscape,picker.Portrait}) do
	local phone=layout==picker.Portrait
	local rail=layout.Destinations
	local ranked=rail.main_plaza:Clone()
	ranked.Name,ranked.Parent="ranked",rail
	ranked.Position=phone and U.loc(12,585) or UDim2.new(2/3,12,0,117)
	ranked.ModeName.Text,ranked.Rules.Text="Ranked","COMING SOON / COMPETITIVE FOOTBALL"
	ranked:SetAttribute("R07Fallback","COMPETITIVE FOOTBALL")
	ranked.Select:SetAttribute("Destination","Ranked")
	ranked.Select:SetAttribute("R07Disabled",true)
	ranked.Select.Active,ranked.Select.Selectable,ranked.Select.Visible=false,false,false
	if phone then rail.CanvasSize=U.size(0,706) end
	for _, card in ipairs(rail:GetChildren()) do
		if card:FindFirstChild("ModeName") then
			S.surface(card)
			card.ModeName.FontFace=S.head
		end
	end
	local back=layout.Back
	S.pill(back,S.red)
end
for _, layout in ipairs({ui.StoreSeasonPass.Landscape,ui.StoreSeasonPass.Portrait}) do
	local phone=layout==ui.StoreSeasonPass.Portrait
	local content=phone and layout.ScrollArea.Content or layout
	local season=content.SeasonPage
	for _, node in ipairs(season:GetDescendants()) do
		if node:IsA("Frame") and (node:FindFirstChild("Price") or node.Name=="Progression" or node.Name:match("^Tier%d+$")) then
			S.surface(node)
		elseif node:IsA("TextButton") and (node:GetAttribute("ChoiceText") or node:GetAttribute("ProductButton") or node.Name=="Codes") then
			S.pill(node)
		elseif node:IsA("TextLabel") and (node.Name=="Heading" or node.Name=="Item" or node.Name=="Tier") then
			node.FontFace=S.head
		end
	end
	S.pill(layout.Footer.Back,S.red)
end
local function replace(node,old,new)
	local source=node.Source
	local a,b=assert(source:find(old,1,true))
	node.Source=source:sub(1,a-1)..new..source:sub(b+1)
end
local mode,transition=hub.ModeRouting,hub.TransitionClient
replace(mode,"Park3v3=true}","Park3v3=true,Ranked=true}")
replace(mode,"local function apply(data, target)","local function apply(data, target)\n\tif target==live then live.Ranked=nil end")
replace(mode,"if type(data)~=\"table\" then return end","if type(data)~=\"table\" then data={} end")
replace(mode,"if type(collection)~=\"table\" then return end","if type(collection)~=\"table\" then collection={} end")
replace(mode,"if type(row)~=\"table\" then continue end",[=[
if row=="Ranked" or (key=="Ranked" and row==true) then row={id="Ranked"} end
		if type(row)~="table" then continue end
]=])
replace(mode,"local card=button.Parent",[=[
if id=="Ranked" then enabled=live.Ranked~=nil and live.Ranked.enabled~=false end
		local card=button.Parent
]=])
replace(mode,'card.Rules.Text=enabled==false and "UNAVAILABLE / "..copy or copy',
	'card.Rules.Text=enabled==false and (id=="Ranked" and "COMING SOON / "..copy or "UNAVAILABLE / "..copy) or copy')
replace(mode,"if ok then apply(data,live) end","apply(ok and data or {},live)")
replace(transition,'Park3v3="park"}','Park3v3="park",Ranked="main_match"}')
replace(transition,"if not themes[id] or active then return end",[=[
if not themes[id] or active then return end
	if id=="Ranked" then
		local card=picker.Portrait.Destinations.ranked
		if card.Select:GetAttribute("R07Disabled")~=false then return end
	end
]=])
ui:SetAttribute("R08Step",5)
print("Gridiron R08e: Store surfaces and server-gated Ranked.")
