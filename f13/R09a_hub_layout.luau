local run=game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(),"Run in Studio edit mode.")
assert(game.PlaceId==113912396823399,"Open Gridiron (113912396823399).")
local ui=game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R08Step")==5 and not ui:GetAttribute("R09Step"),"Run after R08e.")
local hub=ui.MainHub
local S=require(hub.StyleR08)
local U=S.U
local slate="0B121C"
local bold=Font.new("rbxasset://fonts/families/BuilderSans.json",Enum.FontWeight.Bold)
local cards={
	{"Field","LiveServerCount","IN SERVER","6EF1C3","Find your next matchup."},
	{"Locker","R08Status","BUILD LAB","F3C95D","Create and equip your athlete."},
	{"Pass","R08Status","LOCKER DROP","FFA0A3","Gear, passes and coin packs."},
	{"Park","R08Status","NIGHT SERIES 01","A6BEFF","Play games. Unlock rewards."},
}
local function text(node,pos,size,px,color,font,align,floor)
	node.Position,node.Size=pos,size
	node.BackgroundTransparency=1
	node.FontFace,node.TextColor3=font or bold,S.color(color or S.white)
	node.TextScaled,node.TextWrapped,node.TextTruncate=floor~=nil,false,Enum.TextTruncate.AtEnd
	node.TextSize,node.TextXAlignment=px,align or Enum.TextXAlignment.Left
	if floor then
		local c=node:FindFirstChildWhichIsA("UITextSizeConstraint") or Instance.new("UITextSizeConstraint",node)
		c.MinTextSize,c.MaxTextSize=floor,px
	end
	node:SetAttribute("R09Fit",true)
end
for _, layout in ipairs({hub.Landscape,hub.Portrait}) do
	local phone=layout==hub.Portrait
	local content=phone and layout.ScrollArea.Content or layout
	layout.BackgroundTransparency=1
	local matte=hub:FindFirstChild("BroadcastMatte")
	if matte then matte.BackgroundTransparency,matte.Visible=1,false end
	local bar=layout.TopBar
	local intro=phone and content.Intro or layout
	local title,desc=intro.PageTitle,intro.PageDescription
	title.Parent,desc.Parent=bar,bar
	intro.TitleKicker.Visible,intro.EyebrowRule.Visible=false,false
	if phone then
		intro.Visible=false
		bar.Size=UDim2.new(1,-24,0,106)
		layout.ScrollArea.Position,layout.ScrollArea.Size=U.loc(0,108),UDim2.new(1,0,1,-182)
	else
		bar.Size=UDim2.new(1792/1920,0,0,110)
	end
	desc.Text="NIGHT FOOTBALL / HARBOR FIELD"
	text(title,phone and U.loc(113,8) or UDim2.new(.119,0,0,15),
		phone and U.size(251,36) or UDim2.new(.43,0,0,64),phone and 31 or 62,nil,S.head,nil,phone and 21 or 26)
	text(desc,phone and U.loc(116,44) or UDim2.new(.12,0,0,79),U.size(245,22),14,"B8C8D9")
	text(bar.R08Wordmark,U.loc(0,phone and 13 or 25),
		phone and U.size(100,27) or UDim2.new(.105,0,0,38),phone and 21 or 36,nil,S.head,nil,17)
	text(bar.Edition,U.loc(1,phone and 40 or 65),U.size(100,21),14,S.gold,nil,nil,12)
	bar.BrandDivider.Position,bar.BrandDivider.Size=phone and U.loc(104,15) or UDim2.new(.112,0,0,26),U.size(1,phone and 48 or 59)
	bar.Rule.Position,bar.Rule.Size=UDim2.new(0,0,1,-1),UDim2.new(1,0,0,1)
	if not phone then bar.EarlyAccess.Visible=false end
	for i,key in ipairs({"Coins","Tokens"}) do
		local chip=bar[key]
		chip.Position=phone and U.loc((i-1)*105,69) or UDim2.new(1,i==1 and -378 or -245,0,33)
		chip.Size=U.size(phone and 104 or (i==1 and 123 or 76),36)
		chip.BackgroundTransparency=1
		for _, node in ipairs(chip:GetChildren()) do
			if node:IsA("UIStroke") then node.Enabled=false
			elseif node.Name=="GridironIcon" or node.Name=="APGem" or node.Name=="Currency" then node.Visible=false end
		end
		local glow=U.new("Frame",chip,"Halo",U.loc(0,6),U.size(24,24),i==1 and "E7AC34" or "9574F3")
		S.corner(glow)
		glow.BackgroundTransparency=.68
		local disc=U.text("TextLabel",glow,"Disc",i==1 and "C" or "A",U.loc(3,3),U.size(18,18),14,14,i==1 and "F7D46C" or "B39BFA")
		S.corner(disc)
		disc.TextColor3,disc.FontFace=S.color(slate),bold
		text(chip.Balance,U.loc(30,0),UDim2.new(1,-31,1,0),phone and 15 or 20,nil,nil,nil,14)
	end
	local profile=bar.ProfileShortcut
	profile.Position=UDim2.new(1,phone and -144 or -145,0,phone and 64 or 29)
	profile.Size=U.size(phone and 144 or 145,44)
	profile.BackgroundTransparency=1
	local ring=profile.AvatarRing
	ring.Position,ring.Size=UDim2.new(1,phone and -38 or -36,.5,-18),U.size(36,36)
	ring.Face.Position,ring.Face.Size=U.loc(2,2),U.size(32,32)
	text(profile.Username,U.loc(0,3),UDim2.new(1,-45,0,20),phone and 14 or 17)
	text(profile.Rep,U.loc(0,23),UDim2.new(1,-45,0,19),14,S.gold)
	if not phone then
		content.HubTabs.Position,content.HubTabs.Size=UDim2.new(64/1920,0,0,117),UDim2.new(.60,0,0,44)
	end
	for i,row in ipairs(cards) do
		local band=math.floor((i-1)/2)
		local holder=phone and content["HubRow"..(band+1)] or content
		local card=holder[row[1]]
		card:SetAttribute("R09Card",i)
		card.ClipsDescendants=true
		if phone then
			holder.Size=UDim2.new(1,0,0,196)
		else
			card.Position=UDim2.new((64+(i-1)%2*579)/1920,0,band*.5,172-band*142)
			card.Size=UDim2.new(555/1920,0,.5,-164)
		end
		local edge=S.outline(card,i==1 and "F5F5FF" or "B6C9F2",i==1 and 2 or 1)
		edge.Transparency=i==1 and .07 or .45
		S.corner(card,phone and 12 or 16)
		local details=card.Details
		details.Position,details.Size=UDim2.new(0,0,1,phone and -67 or -98),UDim2.new(1,0,0,phone and 67 or 98)
		details.BackgroundTransparency=1
		local pad=phone and 10 or 22
		local play=details:FindFirstChild("PlayPill")
		if play then
			play.Position,play.Size=UDim2.new(1,-pad-60,1,-42),U.size(60,30)
			play.TextScaled,play.TextSize=false,15
			play:SetAttribute("R09Fit",true)
		end
		local endPad=play and pad+70 or pad
		text(details.Destination,U.loc(pad,phone and 4 or 9),UDim2.new(1,-pad-endPad,0,phone and 29 or 49),phone and 21 or 41,nil,S.head,nil,18)
		details.Description.Text=phone and ({"Find a matchup.","Build your athlete.","Gear and coin packs.","Unlock rewards."})[i] or row[5]
		text(details.Description,U.loc(pad,phone and 35 or 62),UDim2.new(1,-pad-endPad,0,22),phone and 14 or 18,"D9E5F1",nil,nil,14)
		local stat=card[row[2]]
		stat.Parent=U.new("Frame",card,"StatusPill",U.loc(pad,phone and 10 or 18),U.size(phone and 152 or 155,phone and 24 or 28),"0C1520")
		stat.Parent.ZIndex=3
		stat.Parent.BackgroundTransparency=.18
		S.corner(stat.Parent)
		stat.Text=row[3]
		text(stat,U.loc(25,0),UDim2.new(1,-33,1,0),phone and 13 or 14)
		local marker=U.new("Frame",stat.Parent,"Signal",UDim2.new(0,10,.5,-3),U.size(7,7),row[4])
		S.corner(marker)
	end
	local stage=phone and content.Roster.AthleteStage or layout.AthleteStage
	if phone then
		content.Roster.Size=UDim2.new(1,0,0,132)
		stage.Position,stage.Size=U.loc(0,28),UDim2.new(1,0,0,82)
	else
		stage.Position,stage.Size=UDim2.new(.66,0,1,-201),UDim2.new(.305,0,0,86)
	end
	local plate=stage.BuildPlate
	plate.Position,plate.Size=U.loc(0,0),UDim2.fromScale(1,1)
	local chip=plate.OverallBadge
	chip.Position,chip.Size=UDim2.new(0,10,.5,-30),U.size(60,60)
	text(plate.Overall,U.loc(10,15),U.size(60,35),30,"14161B",S.head,Enum.TextXAlignment.Center)
	text(plate.OverallUnit,U.loc(10,49),U.size(60,20),14,"14161B",bold,Enum.TextXAlignment.Center)
	plate.Overall.Size=U.size(60,33)
	plate.BuildStatus.Text="ACTIVE BUILD"
	text(plate.BuildStatus,U.loc(82,8),UDim2.new(1,-169,0,19),14,S.gold)
	text(plate.Archetype,U.loc(82,28),UDim2.new(1,-169,0,26),phone and 19 or 24,nil,S.head,nil,17)
	text(plate.BuildDetails,U.loc(82,56),UDim2.new(1,-169,0,20),14,"C4D6E3")
	stage.SwitchBuild.Position,stage.SwitchBuild.Size=UDim2.new(1,-79,.5,-22),U.size(68,44)
end
ui:SetAttribute("R09Step",1)
