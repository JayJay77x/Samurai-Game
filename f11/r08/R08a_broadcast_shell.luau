local run=game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(),"Run in Studio edit mode.")
assert(game.PlaceId==113912396823399,"Open Gridiron (113912396823399).")
local ui=game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R07Step")==2 and not ui:GetAttribute("R08Step"),"Run R07c, then R08a once.")
local hub=ui.MainHub
local style=Instance.new("ModuleScript")
style.Name="StyleR08"
style:SetAttribute("GridironR05Managed",true)
style.Source=[==[
local U=require(script.Parent.InterfaceR04)
local S={U=U,gold="F3C95D",white="F3F4E9",ink="111A20",line="46585D",green="51DB9E",red="C63D50"}
S.head=Font.new("rbxasset://fonts/families/BuilderSans.json",Enum.FontWeight.Heavy,Enum.FontStyle.Italic)
function S.color(hex) return Color3.fromHex(hex) end
function S.corner(node,radius)
	local c=node:FindFirstChildWhichIsA("UICorner") or Instance.new("UICorner",node)
	c.CornerRadius=radius and UDim.new(0,radius) or UDim.new(.5,0)
end
function S.outline(node,hex,width)
	local edge=node:FindFirstChild("Outline") or Instance.new("UIStroke",node)
	edge.Name,edge.Color,edge.Thickness="Outline",S.color(hex or S.line),width or 1
	edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
	return edge
end
function S.pill(button,bg,fg)
	S.corner(button)
	button.BackgroundColor3,button.TextColor3=S.color(bg or "23333A"),S.color(fg or S.white)
	button.BackgroundTransparency=0
end
function S.surface(node)
	node.BackgroundColor3,node.BackgroundTransparency=S.color("172329"),.25
	S.corner(node,12)
	S.outline(node)
end
function S.text(p,name,copy,pos,size,max,min,bg)
	local n=U.text("TextLabel",p,name,copy,pos,size,max,min,bg)
	n.TextXAlignment,n.TextTruncate=Enum.TextXAlignment.Left,Enum.TextTruncate.AtEnd
	return n
end
return S
]==]
style.Parent=hub
local S=require(style)
local U=S.U
for _, gui in ipairs(ui:GetChildren()) do
	if not gui:IsA("ScreenGui") then continue end
	local matte=gui:FindFirstChild("BroadcastMatte")
	if matte then matte.Visible=false end
	for _, layout in ipairs({gui.Landscape,gui.Portrait}) do
		local phone=layout==gui.Portrait
		layout.BackgroundTransparency=1
		if gui.Name=="MainHub" or gui.Name=="Position" or gui.Name=="PlayStyle" or gui.Name=="Frame"
			or gui.Name=="Look" or gui.Name=="Ratings" or gui.Name=="Finish" then
			local stage=layout:FindFirstChild("AthleteStage",true)
			if stage then
				stage.BackgroundTransparency=1
				for _, child in ipairs(stage:GetChildren()) do
					if child:IsA("GuiObject") and child.Name~="BuildPlate" and child.Name~="SwitchBuild" then child.Visible=false
					elseif child:IsA("UIStroke") then child.Enabled=false end
				end
				local section=stage.Parent
				if section.Name=="PreviewSection" then section.Visible=false end
			end
		end
		local bar=layout:FindFirstChild("TopBar")
		if not bar then continue end
		bar.BackgroundTransparency=1
		for _, name in ipairs({"GridironWordmark","SpeedMark","Section"}) do
			local old=bar:FindFirstChild(name)
			if old then old.Visible=false end
		end
		local mark=S.text(bar,"R08Wordmark","GRIDIRON",U.loc(0,phone and 6 or 11),U.size(phone and 110 or 172,30),phone and 22 or 32,17)
		mark.FontFace=S.head
		local tag=S.text(bar,"Edition","NIGHT SERIES",U.loc(1,phone and 33 or 42),U.size(112,18),13,11)
		tag.TextColor3=S.color(S.gold)
		U.new("Frame",bar,"BrandDivider",U.loc(phone and 113 or 186,12),U.size(1,35),"46585D")
		if not phone then
			local note=S.text(bar,"EarlyAccess","Early version of the game.",UDim2.new(.5,-120,0,4),U.size(240,19),13,12)
			note.TextXAlignment=Enum.TextXAlignment.Center
		end
		local ap=bar.Tokens
		ap.Currency.Text="AP"
		local token=ap:FindFirstChild("GridironIcon")
		if token then token.Visible=false end
		local gem=U.new("Frame",ap,"APGem",U.loc(9,12),U.size(11,11),"C4A8F4")
		gem.Rotation=45
		for _, code in ipairs({"Coins","Tokens"}) do
			local chip=bar[code]
			S.corner(chip)
			chip.Position=UDim2.new(1,phone and (code=="Coins" and -245 or -171) or (code=="Coins" and -478 or -325),.5,-18)
			chip.Balance:SetAttribute("R08Readout",code=="Tokens" and "AP" or code)
		end
		local profile=bar.ProfileShortcut
		profile.Text=""
		S.pill(profile)
		profile.Position,profile.Size=UDim2.new(1,phone and -96 or -170,.5,-22),U.size(phone and 96 or 170,44)
		local ring=U.new("Frame",profile,"AvatarRing",UDim2.new(1,-40,.5,-17),U.size(34,34),"4B3A20")
		S.corner(ring)
		S.outline(ring,S.gold,2)
		local pic=U.new("ImageLabel",ring,"Face",U.loc(2,2),U.size(30,30))
		S.corner(pic)
		pic:SetAttribute("R08Avatar",true)
		local name=S.text(profile,"Username","PLAYER",U.loc(6,4),UDim2.new(1,-49,0,20),16,11)
		name:SetAttribute("R08Readout","Username")
		local rep=S.text(profile,"Rep","REP —",U.loc(6,23),UDim2.new(1,-49,0,18),13,11)
		rep.TextColor3=S.color(S.gold)
		rep:SetAttribute("R08Readout",phone and "RepShort" or "Rep")
		local scroll=layout:FindFirstChild("ScrollArea")
		local intro=scroll and scroll.Content:FindFirstChild("Intro") or layout
		local title=intro and intro:FindFirstChild("PageTitle")
		if title then title.FontFace=S.head end
	end
end
local client=Instance.new("LocalScript")
client.Name="ProfileR08"
client:SetAttribute("GridironR05Managed",true)
client.Source=[==[
local players=game:GetService("Players")
local player=players.LocalPlayer
local ui=script.Parent.Parent
local readouts,avatars={},{}
for _, node in ipairs(ui:GetDescendants()) do
	local id=node:GetAttribute("R08Readout")
	if id then
		readouts[id]=readouts[id] or {}
		table.insert(readouts[id],node)
	elseif node:GetAttribute("R08Avatar") then table.insert(avatars,node) end
end
local function update(id,copy)
	for _, node in ipairs(readouts[id] or {}) do node.Text=copy end
end
local function amount(n)
	if type(n)~="number" or n<0 or n>=1e15 then return "—" end
	return ((tostring(math.floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")))
end
local function refresh()
	for _, id in ipairs({"Coins","AP"}) do update(id,amount(player:GetAttribute(id))) end
	local tier,rep=player:GetAttribute("RepTier"),player:GetAttribute("Rep")
	update("Rep",(type(tier)=="string" and tier:sub(1,14) or "REP").." / "..amount(rep))
	update("RepShort","REP "..amount(rep))
end
update("Username",player.Name)
for _, id in ipairs({"Coins","AP","RepTier","Rep"}) do player:GetAttributeChangedSignal(id):Connect(refresh) end
refresh()
local ok, image, ready=pcall(function()
	return players:GetUserThumbnailAsync(player.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size100x100)
end)
if ok and ready then for _, node in ipairs(avatars) do node.Image=image end end
]==]
client.Parent=hub
ui:SetAttribute("R08Step",1)
print("Gridiron R08a: branded header and player readouts installed.")
