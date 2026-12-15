local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local ui = game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R05Step") == 1, "Run R05a first.")
local function frame(parent,name,x,y,w,h,hex,rotation)
	local f = Instance.new("Frame")
	f.Name,f.Position,f.Size = name,UDim2.fromScale(x,y),UDim2.fromScale(w,h)
	f.BorderSizePixel,f.BackgroundTransparency = 0,hex and 0 or 1
	if hex then f.BackgroundColor3 = Color3.fromHex(hex) end
	f.Rotation,f.ZIndex,f.Parent = rotation or 0,parent.ZIndex+1,parent
	return f
end
local function round(node)
	Instance.new("UICorner",node).CornerRadius = UDim.new(1,0)
end
local function ring(node,hex)
	local stroke=Instance.new("UIStroke",node)
	stroke.Color,stroke.Thickness = Color3.fromHex(hex),1
end
local function icon(parent,kind,size,x)
	local p=frame(parent,"GridironIcon",0,.5,0,0)
	p.Position,p.Size,p.AnchorPoint = UDim2.new(x and 0 or .5,x or 0,.5,0),
		UDim2.fromOffset(size,size),Vector2.new(x and 0 or .5,.5)
	if kind=="Coin" then
		local rim=frame(p,"Rim",.08,.08,.84,.84,"D9AD55")
		round(rim)
		local face=frame(rim,"Face",.15,.15,.70,.70,"A17130")
		round(face); ring(face,"F2D18C")
		frame(face,"Stamp",.28,.43,.44,.14,"FFDE9D",-32)
		frame(face,"Stamp",.44,.24,.14,.52,"FFDE9D")
	elseif kind=="Token" then
		local body=frame(p,"CutToken",.18,.18,.64,.64,"79BCA4",45)
		ring(body,"A6DDC7")
		frame(body,"Inlay",.21,.21,.58,.58,"2C5850")
		frame(body,"NumberBar",.40,.32,.19,.36,"DCF0D9")
	elseif kind=="Premium" then
		local gem=frame(p,"Gem",.21,.21,.58,.58,"B0ADE5",45)
		frame(gem,"Facet",.04,.04,.43,.92,"E0DDFB")
		frame(gem,"Facet",.52,.52,.43,.43,"7775A9")
	elseif kind=="Gear" then
		for i=0,7 do
			local a=i*math.pi/4
			frame(p,"Tooth",.4+.34*math.cos(a),.4+.34*math.sin(a),.20,.20,"BDCCC6",45*i)
		end
		round(frame(p,"Wheel",.18,.18,.64,.64,"BDCCC6"))
		round(frame(p,"Hub",.37,.37,.26,.26,"26343B"))
	else
		local flip=kind=="Back" and -1 or 1
		frame(p,"Shaft",.14,.45,.70,.1,"9DD8B4")
		frame(p,"Arrowhead",flip==1 and .47 or .17,.33,.42,.1,"9DD8B4",36*flip)
		frame(p,"Arrowhead",flip==1 and .47 or .17,.57,.42,.1,"9DD8B4",-36*flip)
	end
	return p
end
local function inset(label,pad)
	local pos,size=label.Position,label.Size
	label.Position=UDim2.new(pos.X.Scale,pos.X.Offset+pad,pos.Y.Scale,pos.Y.Offset)
	label.Size=UDim2.new(size.X.Scale,size.X.Offset-pad,size.Y.Scale,size.Y.Offset)
	label.TextXAlignment=Enum.TextXAlignment.Left
end
for _, gui in ipairs(ui:GetChildren()) do
	if not gui:IsA("ScreenGui") then continue end
	for _, layout in ipairs({gui.Landscape,gui.Portrait}) do
		local bar=layout:FindFirstChild("TopBar")
		if bar then
			for _, kind in ipairs({"Coins","Tokens"}) do
				local chip=bar:FindFirstChild(kind)
				if chip then
					icon(chip,kind=="Coins" and "Coin" or "Token",16,4)
					inset(chip.Balance,17)
					inset(chip.Currency,17)
				end
			end
		end
		if gui.Name=="MainHub" then
			local btn=layout.Footer.Settings
			if layout==gui.Landscape then
				local pos,size=btn.Position,btn.Size
				btn.Position=UDim2.new(pos.X.Scale,pos.X.Offset-24,pos.Y.Scale,pos.Y.Offset)
				btn.Size=UDim2.new(size.X.Scale,size.X.Offset+24,size.Y.Scale,size.Y.Offset)
			end
			icon(btn,"Gear",18,8)
			local pad=Instance.new("UIPadding",btn)
			pad.PaddingLeft=UDim.new(0,30)
			btn.TextXAlignment=Enum.TextXAlignment.Left
			btn.TypeScale.MaxTextSize=15
			local content=layout:FindFirstChild("ScrollArea")
			content=content and content.Content or layout
			for _, name in ipairs({"Field","Park","Locker","Pass"}) do
				local section=content:FindFirstChild(name.."Section") or content
				local chip=section[name].Details.ArrowChip
				chip.Arrow.Visible=false
				icon(chip,"Forward",20)
			end
		elseif gui.Name=="ModePicker" or gui.Name=="Locker" then
			local btn=layout.Back
			icon(btn,"Back",16,7)
			local pad=Instance.new("UIPadding",btn)
			pad.PaddingLeft=UDim.new(0,29)
			btn.TextXAlignment=Enum.TextXAlignment.Left
		end
	end
end
for _, node in ipairs(ui.StoreSeasonPass:GetDescendants()) do
	if node:IsA("TextLabel") and node.Name=="Price" then
		-- Preserve the platform Robux symbol and numeric price, including live price updates.
		icon(node,node:GetAttribute("ProductPrice") and "Premium" or "Coin",17,0)
		local pad=Instance.new("UIPadding",node)
		pad.PaddingLeft=UDim.new(0,22)
	elseif node:IsA("TextLabel") and node.Name=="Edition" and node.Text:find("COIN PACK",1,true) then
		icon(node,"Coin",17,0)
		local pad=Instance.new("UIPadding",node)
		pad.PaddingLeft=UDim.new(0,22)
	end
end
ui:SetAttribute("R05Step",2)
print("Gridiron R05b: hand-built coin, token, premium, gear and navigation icons.")
