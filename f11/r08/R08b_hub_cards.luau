local run=game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(),"Run in Studio edit mode.")
assert(game.PlaceId==113912396823399,"Open Gridiron (113912396823399).")
local ui=game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R08Step")==1,"Run R08a first.")
local hub=ui.MainHub
local S=require(hub.StyleR08)
local U=S.U
local artAssetIds={Play=0,MyPlayer=0,Store=0,SeasonPass=0}
local tiles={
	{"Field","Play","PLAY NOW","Find your next matchup.","","open:ModePicker"},
	{"Locker","MyPlayer","MYPLAYER","Build and equip your athlete.","BUILD LAB","open:MyPlayer"},
	{"Pass","Store","STORE","Browse gear and coin packs.","LOCKER DROP","store:Store"},
	{"Park","SeasonPass","SEASON PASS","Track the Night Series rewards.","NIGHT SERIES 01","store:Season Pass"},
}
local tabs={{"HOME","open:MainHub"},{"MYPLAYER","open:MyPlayer"},{"PLAY","open:ModePicker"},
	{"STORE","store:Store"},{"SEASON PASS","store:Season Pass"},{"SETTINGS","show:Settings"}}
local function pill(p,name,label,pos,size,bg,fg)
	local b=U.text("TextButton",p,name,label,pos,size,16,13,bg)
	S.pill(b,bg,fg)
	return b
end
for _, layout in ipairs({hub.Landscape,hub.Portrait}) do
	local phone=layout==hub.Portrait
	local content=phone and layout.ScrollArea.Content or layout
	if not phone then
		layout.PageTitle.Position,layout.PageTitle.Size=UDim2.fromScale(64/1920,118/1080),UDim2.fromScale(.65,56/1080)
		layout.PageDescription.Position=UDim2.fromScale(64/1920,178/1080)
		layout.TitleKicker.Visible,layout.EyebrowRule.Visible=false,false
	end
	local nav=U.new("Frame",content,"HubTabs",phone and U.loc(0,0) or UDim2.fromScale(64/1920,221/1080),
		phone and UDim2.new(1,0,0,96) or UDim2.new(.65,0,0,48))
	nav.LayoutOrder=2
	for i,row in ipairs(tabs) do
		local columns=phone and 3 or 6
		local btn=pill(nav,"Tab"..i,row[1],UDim2.new((i-1)%columns/columns,0,0,math.floor((i-1)/columns)*49),
			UDim2.new(1/columns,-6,0,44),i==1 and S.white or nil,i==1 and S.ink or nil)
		btn:SetAttribute("Action",row[2])
	end
	local rows={}
	if phone then
		for i=1,2 do
			rows[i]=U.new("Frame",content,"HubRow"..i,U.loc(0,0),UDim2.new(1,0,0,181))
			rows[i].LayoutOrder=2+i
		end
		content.Roster.LayoutOrder=5
	end
	for i,t in ipairs(tiles) do
		local key,artKey=t[1],t[2]
		local col,row=(i-1)%2,math.floor((i-1)/2)
		local old=phone and content[key.."Section"] or content
		local card=old[key]
		if phone then
			card.Position,card.Size=UDim2.new(col*.5,col*5,0,0),UDim2.new(.5,-5,1,0)
			card.Parent=rows[row+1]
			old:Destroy()
		else
			card.Position=UDim2.fromScale((64+col*548)/1920,(286+row*340)/1080)
			card.Size=UDim2.fromScale(532/1920,324/1080)
		end
		S.surface(card)
		if i==1 then S.outline(card,S.white,2) end
		local art=card:FindFirstChild("PlayArt") or card:FindFirstChild("Diagram")
		if key=="Locker" or key=="Pass" then
			art.EditionNumber.Text=key=="Locker" and "12" or "GD"
			art.EditionNumber.TextColor3=S.color(key=="Locker" and "B9975F" or "D48D8B")
			art.EditionNumber.FontFace=S.head
			art.BackgroundColor3=S.color(key=="Locker" and "473521" or "59363B")
		end
		if key=="Park" then
			card.ParkArt.Visible=false
			art=U.new("Frame",card,"SeasonArt",U.loc(0,0),UDim2.fromScale(1,1),"243449")
			for j=1,7 do
				local stripe=U.new("Frame",art,"Livery",UDim2.fromScale(j*.16,-.08),UDim2.fromScale(.014,1),"6D715D")
				stripe.Rotation=24
			end
			local edition=S.text(art,"EditionNumber","01",UDim2.fromScale(.13,.02),UDim2.fromScale(.74,.65),128,42)
			edition.TextColor3,edition.FontFace=S.color("E6C36F"),S.head
		end
		if art then art.Position,art.Size=U.loc(0,0),UDim2.fromScale(1,.78) end
		local asset=artAssetIds[artKey]
		if asset>0 then
			local picture=U.new("ImageLabel",card,"Render",U.loc(0,0),UDim2.fromScale(1,.78))
			picture.Image,picture.ScaleType="rbxassetid://"..asset,Enum.ScaleType.Crop
			S.corner(picture,12)
		end
		local detail=card.Details
		for _, name in ipairs({"Status","Accent","LiveServerCount"}) do
			local oldNode=card:FindFirstChild(name,true)
			if oldNode then oldNode.Visible=false end
		end
		detail.ZIndex=2
		detail.Position,detail.Size=UDim2.new(0,0,1,-(phone and 63 or 80)),UDim2.new(1,0,0,phone and 63 or 80)
		detail.BackgroundColor3,detail.BackgroundTransparency=S.color("10191F"),.13
		S.corner(detail,12)
		local heading,copy=detail.Destination,detail.Description
		heading.Text,heading.FontFace=t[3],S.head
		heading.Position,heading.Size=U.loc(10,5),UDim2.new(1,-20,0,phone and 25 or 35)
		copy.Text,copy.TextWrapped=t[4],true
		copy.Position,copy.Size=U.loc(10,phone and 32 or 41),UDim2.new(1,-20,0,phone and 29 or 30)
		if detail:FindFirstChild("ArrowChip") then detail.ArrowChip.Visible=false end
		if i==1 and not phone then
			local play=U.text("TextLabel",detail,"PlayPill","PLAY",UDim2.new(1,-92,0,19),U.size(78,40),19,14,S.green)
			S.corner(play)
			play.TextColor3=S.color(S.ink)
			heading.Size,copy.Size=UDim2.new(1,-110,0,35),UDim2.new(1,-110,0,30)
		end
		local stat=U.text("TextLabel",card,i==1 and "LiveServerCount" or "R08Status",i==1 and "• LIVE" or "• "..t[5],
			i==1 and UDim2.new(1,-114,0,29) or U.loc(8,8),U.size(106,23),14,11,"152328")
		stat.ZIndex=3
		S.corner(stat)
		local overlay=card["Open"..key]
		overlay.ZIndex=4
		overlay:SetAttribute("Action",t[6])
	end
	local roster=phone and content.Roster or layout
	local panel=roster.AthleteStage
	local plate=panel.BuildPlate
	S.surface(plate)
	plate.BackgroundTransparency=.10
	S.corner(plate.OverallBadge)
	plate.OverallBadge.BackgroundColor3=S.color(S.gold)
	plate.Overall.FontFace=S.head
	plate.Archetype.FontFace=S.head
	plate.Archetype:SetAttribute("BoundText","ActiveStyle")
	plate.BuildDetails:SetAttribute("BoundText","ActiveDetails")
	plate.BuildStatus.Text="ACTIVE BUILD · SLOT 1"
	for _, label in ipairs({plate.BuildStatus,plate.Archetype,plate.BuildDetails}) do
		label.TextTruncate=Enum.TextTruncate.AtEnd
		label.Size=UDim2.new(1,phone and -147 or -240,label.Size.Y.Scale,label.Size.Y.Offset)
	end
	panel.SwitchBuild.Text="Switch"
	S.pill(panel.SwitchBuild)
	local footer=layout.Footer
	if footer:FindFirstChild("FooterCaption") then footer.FooterCaption.Visible=false end
	footer.Settings.Visible=false
	for i,row in ipairs({{"Updates","Update Logs"},{"Daily","Daily Rewards"}}) do
		local button=footer[row[1]]
		button.Text=row[2]
		button.Position=phone and UDim2.new((i-1)/3,2,0,8) or U.loc((i-1)*145,30)
		button.Size=phone and UDim2.new(1/3,-4,0,48) or U.size(136,48)
		S.pill(button,i==2 and S.gold or nil,i==2 and S.ink or nil)
		if button:FindFirstChild("TypeScale") then button.TypeScale.MaxTextSize=15 end
	end
	local back=pill(footer,"ExitHome","Back",phone and UDim2.new(2/3,2,0,8) or UDim2.new(.5,-65,0,30),
		phone and UDim2.new(1/3,-4,0,48) or U.size(130,48),S.red)
	back:SetAttribute("R08ExitHome",true)
end
local route=hub.Navigation.Source
local marker='if kind == "open" then'
local a,b=assert(route:find(marker,1,true))
hub.Navigation.Source=route:sub(1,a-1)..'if kind == "store" then\n\t\tchoices.StoreTab = value\n\t\tshow("StoreSeasonPass")\n\telseif kind == "open" then'..route:sub(b+1)
local client=Instance.new("LocalScript")
client.Name="HomeBackR08"
client:SetAttribute("GridironR05Managed",true)
client.Source=[==[
local hub=script.Parent
local U=require(hub.InterfaceR04)
local gui=Instance.new("ScreenGui")
gui.Name,gui.Enabled,gui.ResetOnSpawn,gui.DisplayOrder="GridironMenuShortcut",false,false,51
gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets
local open=U.text("TextButton",gui,"Open","GRIDIRON MENU",UDim2.new(0,14,1,-62),U.size(146,48),16,14,"25373D")
gui.Parent=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
open.Activated:Connect(function() gui.Enabled=false; hub.Enabled=true end)
for _, node in ipairs(hub:GetDescendants()) do
	if node:GetAttribute("R08ExitHome") then
		node.Activated:Connect(function() hub.Enabled=false; gui.Enabled=true end)
	end
end
]==]
client.Parent=hub
ui:SetAttribute("R08Step",2)
