local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local ui = game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R04Step") == 4, "Run R04d first.")
local U = require(ui.MainHub.InterfaceR04)
local desktop, phone = U.screen(ui, "Locker")
local tabs = {"Hair","Tops","Bottoms","Shoes","Accessories"}
local function button(p,name,text,pos,size)
	return U.text("TextButton",p,name,text,pos,size,16,14,"26333B")
end
for _, layout in ipairs({desktop,phone}) do
	local mobile = layout == phone
	U.text("TextLabel",layout,"Title","MYPLAYER  /  LOCKER",U.loc(12,4),UDim2.new(1,-24,0,44),30,22,nil,true)
	U.back(layout,"MyPlayer","MyPlayer")
	local content = layout
	if mobile then
		content = U.new("ScrollingFrame",layout,"Scroll",U.loc(0,52),UDim2.new(1,0,1,-118))
		content.CanvasSize,content.ScrollBarThickness = UDim2.fromOffset(0,788),3
		content.ScrollingDirection,content.ClipsDescendants = Enum.ScrollingDirection.Y,true
	end
	local stage = U.new("Frame",content,"AthleteStage",UDim2.new(0,12,0,mobile and 0 or 56),
		mobile and UDim2.new(1,-24,0,252) or UDim2.new(.45,-16,1,-126),"132222")
	local base = mobile and ui.MyPlayer.Portrait.ScrollArea.Content.Roster.AthleteStage or ui.MyPlayer.Landscape.AthleteStage
	local view = base.AthleteViewport:Clone()
	view.Position,view.Size = U.loc(0,0),UDim2.fromScale(1,1)
	view.CurrentCamera = view:FindFirstChildWhichIsA("Camera")
	view.Parent = stage
	local panel = U.new("Frame",content,"Wardrobe",mobile and U.loc(12,262) or UDim2.new(.45,8,0,56),
		mobile and UDim2.new(1,-24,0,514) or UDim2.new(.55,-20,1,-126),"131E24")
	local header = U.text("TextLabel",panel,"Selection","",U.loc(64,7),UDim2.new(1,-128,0,44),18,14,nil,true)
	header.TextTruncate = Enum.TextTruncate.AtEnd
	for i, step in ipairs({-1,1}) do
		local b = button(panel,"Cycle"..i,step < 0 and "<" or ">",UDim2.new(i-1,i==1 and 8 or -52,0,7),U.size(44,44))
		b:SetAttribute("WardrobeCycle",step)
	end
	for i, tab in ipairs(tabs) do
		local cols = mobile and 3 or 5
		local row, col = math.floor((i-1)/cols),(i-1)%cols
		local b = button(panel,"Tab"..tab,tab,UDim2.new(col/cols,5,0,60+row*47),UDim2.new(1/cols,-10,0,44))
		b:SetAttribute("WardrobeTab",tab)
	end
	local y = mobile and 160 or 113
	for i = 1,10 do
		local b = button(panel,"Item"..i,"",UDim2.new(((i-1)%2)/2,8,0,y+math.floor((i-1)/2)*52),
			UDim2.new(.5,-16,0,46))
		b:SetAttribute("WardrobeItem",i)
	end
	local statusY = y+263
	local swatches = {{"Dark","29201C"},{"Brown","634538"},{"Honey","A97449"},{"Copper","7A3928"}}
	for i, entry in ipairs(swatches) do
		local b = button(panel,"Color"..i,entry[1],UDim2.new((i-1)/4,8,0,statusY),UDim2.new(.25,-16,0,44))
		b.BackgroundColor3 = Color3.fromHex(entry[2])
		b:SetAttribute("WardrobeColor",i)
	end
	U.text("TextLabel",panel,"WardrobeInfo","FREE STARTER ITEMS",U.loc(8,statusY+46),UDim2.new(1,-16,0,30),14,13)
	local link = mobile and ui.MyPlayer.Portrait.ScrollArea.Content.Builds.BuildSlot01.LockerRoom
		or ui.MyPlayer.Landscape.Builds.BuildSlot01.LockerRoom
	link.Text = "Open Locker"
	link:SetAttribute("Action","open:Locker")
	ui.MyPlayer[layout.Name].Locker:Destroy()
end
local nav = ui.MainHub.Navigation
nav.Source = (nav.Source:gsub('local back = {', 'local back = {\n\tLocker = "MyPlayer",',1))
ui:SetAttribute("R04Step", 5)
print("Gridiron R04e: MyPlayer locker, 10 item slots and orbit preview.")
