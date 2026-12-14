local run=game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(),"Run in Studio edit mode.")
assert(game.PlaceId==113912396823399,"Open Gridiron (113912396823399).")
local ui=game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R05Step")==4,"Run R05d first.")
local hub=ui.MainHub
local ink, mint, gold = "ECEBD9", "96DCB2", "E9C982"
local mono = Font.fromEnum(Enum.Font.RobotoMono)

local function rect(p, n, x, y, w, h, c)
	local f = Instance.new("Frame")
	f.Name, f.Position, f.Size = n, UDim2.fromScale(x, y), UDim2.fromScale(w, h)
	f.BorderSizePixel = 0
	f.BackgroundTransparency = c and 0 or 1
	f.BackgroundColor3 = Color3.fromHex(c or "000000")
	f.Parent = p
	return f
end

local function label(p, n, text, x, y, w, h, size, c, centered)
	local t = Instance.new("TextLabel")
	t.Name, t.Text, t.FontFace = n, text, mono
	t.BackgroundTransparency, t.TextScaled, t.TextWrapped = 1, true, false
	t.TextColor3 = Color3.fromHex(c or ink)
	t.TextXAlignment = centered and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
	t.Position, t.Size = UDim2.fromScale(x, y), UDim2.fromScale(w, h)
	local cap = Instance.new("UITextSizeConstraint", t)
	cap.MinTextSize, cap.MaxTextSize = 9, size
	t.Parent = p
	return t
end

local function pen(f, ratio, x, y, u, v, c, thickness)
	local dx, dy = (u-x)*ratio, v-y
	local length = math.sqrt(dx*dx + dy*dy)
	local line = rect(f, "Ink", (x+u)/2, (y+v)/2, length/ratio, thickness or .012, c)
	line.AnchorPoint = Vector2.new(.5, .5)
	line.Rotation = math.deg(math.atan2(dy, dx))
end

local function play(f, ratio, mobile)
	rect(f, "CoachesBoard", 0, 0, 1, 1, "112521")
	rect(f, "CallStrip", 0, 0, 1, .23, "172F2A")
	label(f, "PlayName", "GUN DOUBLES / DRIVE", .045, .022, .58, .18, mobile and 12 or 20, ink)
	label(f, "Situation", "2ND & 7", .73, .022, .23, .18, mobile and 13 or 20, gold, true)
	for _, y in ipairs({.35, .5, .65, .8, .95}) do
		rect(f, "YardLine", .04, y, .92, .004, "37574B")
		for _, x in ipairs({.38, .62}) do rect(f, "Hash", x, y, .022, .008, "628775") end
	end
	rect(f, "LineOfScrimmage", .04, .73, .92, .009, "759B8B")
	local routes = {
		{mint, {{.15,.70},{.15,.48},{.20,.38},{.48,.38}}},
		{gold, {{.29,.75},{.29,.61},{.33,.57},{.78,.57}}},
		{mint, {{.72,.72},{.72,.49},{.79,.42},{.85,.42}}},
		{"739C8D", {{.87,.69},{.87,.38},{.83,.28}}},
	}
	for _, route in ipairs(routes) do
		local c, points = table.unpack(route)
		for j = 2, #points do pen(f, ratio, points[j-1][1], points[j-1][2], points[j][1], points[j][2], c) end
		local a, b = points[#points-1], points[#points]
		local dx, dy = (b[1]-a[1])*ratio, b[2]-a[2]
		local l = math.sqrt(dx*dx + dy*dy)
		dx, dy = dx/l, dy/l
		for _, sign in ipairs({-1,1}) do
			pen(f, ratio, b[1], b[2], b[1]-(dx*.044+sign*dy*.028)/ratio, b[2]-dy*.044+sign*dx*.028, c)
		end
	end
	for i, p in ipairs({{.15,.72},{.29,.77},{.40,.77},{.45,.77},{.50,.77},{.55,.77},{.60,.77},{.72,.74},{.87,.71},{.50,.91},{.58,.91}}) do
		label(f, "Offense" .. i, "O", p[1]-.018, p[2]-.045, .036, .09, mobile and 12 or 16, ink, true)
	end
	for i, p in ipairs({{.36,.64},{.43,.65},{.50,.65},{.57,.65},{.64,.64},{.49,.46},{.68,.34}}) do
		label(f, "Defense" .. i, "X", p[1]-.018, p[2]-.045, .036, .09, mobile and 10 or 14, "9CA8A1", true)
	end
end

local function park(f, ratio, mobile)
	rect(f, "NightSky", 0, 0, 1, .37, "101D2A")
	rect(f, "LowerBowl", 0, .24, 1, .18, "26333F")
	for i = 1, 6 do
		rect(f, "SeatingRow", .03, .18+i*.028, .94, .008, i%2 == 0 and "52606A" or "374857")
	end
	for _, x in ipairs({.17,.82}) do
		rect(f, "Tower", x, .22, .009, .18, "91A0A7")
		rect(f, "LightBank", x-.044, .204, .092, .019, "FFF3CE")
		local falloff = rect(f, "LightFalloff", x-.10, .223, .21, .31, "E1E6CA")
		local g = Instance.new("UIGradient", falloff)
		g.Rotation = 90
		g.Transparency = NumberSequence.new(.79, 1)
	end
	for i = 0, 31 do
		local at = i/32
		local width = .425 + .625*at
		local y = .37+at*.63
		local c = i < 6 and "174A49" or (math.floor((i-6)/4)%2 == 0 and "426D50" or "355D46")
		rect(f, "FieldBand", .5-width/2, y, width, .021, c)
	end
	pen(f, ratio, .288,.37,.005,1,ink,.009)
	pen(f, ratio, .712,.37,.995,1,ink,.009)
	for i, y in ipairs({.49,.56,.65,.77,.92}) do
		local half = .205 + .29*(y-.37)/.63
		rect(f, "YardLine", .5-half, y, half*2, .008, "BDCEAE")
		for j = 1, 3 do
			for _, x in ipairs({.41,.59}) do rect(f, "Hash", x, y+j*.016, .024, .006, ink) end
		end
		if i > 1 then
			local t = tostring((i-1)*10)
			label(f, "LeftYard", t, .5-half+.027, y-.012, .10, .086, mobile and 13 or 17, ink, true)
			label(f, "RightYard", t, .5+half-.127, y-.012, .10, .086, mobile and 13 or 17, ink, true)
		end
	end
	label(f, "EndZone", "H A R B O R", .31, .383, .38, .092, mobile and 13 or 16, ink, true)
	label(f, "Venue", "HARBOR FIELD", .048, .028, .48, .14, mobile and 12 or 15, ink)
	rect(f, "StatusPlate", .57, .025, .39, .145, "0D2021")
	label(f, "LiveServerCount", "SERVER COUNT —", .59, .025, .35, .145, mobile and 11 or 13, mint, true)
end

for _, layout in ipairs({hub.Landscape, hub.Portrait}) do
	local mobile = layout == hub.Portrait
	for _, name in ipairs({"Field", "Park"}) do
		local card
		if mobile then
			local section = layout.ScrollArea.Content[name .. "Section"]
			section.Size = UDim2.new(1, 0, 0, 236)
			card = section[name]
		else
			card = layout[name]
		end
		local artName = name == "Field" and "PlayArt" or "ParkArt"
		if card:FindFirstChild(artName) then continue end
		for _, old in ipairs({"Diagram"}) do
			local item = card:FindFirstChild(old)
			if item then item:Destroy() end
		end
		for _, key in ipairs({"Status","Accent"}) do
			local old=card:FindFirstChild(key)
			if old then old.Visible=false end
		end
		card["Open"..name].ZIndex = 4
		local cutoff = mobile and 69/236 or 96/382
		local art = rect(card, artName, 0, 0, 1, 1-cutoff)
		art.ClipsDescendants = true
		local ratio = mobile and 366/167 or (name == "Field" and 708/286 or 356/286)
		if name == "Field" then play(art, ratio, mobile) else park(art, ratio, mobile) end
		card.Details.Position, card.Details.Size = UDim2.fromScale(0, 1-cutoff), UDim2.fromScale(1, cutoff)
	end
	for i, item in ipairs({{"Updates","Notes"},{"Daily","Rewards"}}) do
		local b=layout.Footer[item[1]]
		b.Text,b.TextWrapped,b.TextScaled=item[2],false,true
		b.TypeScale.MinTextSize,b.TypeScale.MaxTextSize=14,17
		if mobile then
			b.Position,b.Size=UDim2.new((i-1)/3,2,0,8),UDim2.new(1/3,-4,0,48)
		end
	end
end
local U=require(hub.InterfaceR04)
local function split(button)
	local icon=button:FindFirstChild("GridironIcon")
	if not icon then return end
	local padding=button:FindFirstChildWhichIsA("UIPadding")
	if padding then padding:Destroy() end
	local label=button:FindFirstChild("IconLabel")
	if not label then
		local cap=button:FindFirstChildWhichIsA("UITextSizeConstraint")
		label=U.text("TextLabel",button,"IconLabel",button.Text,U.loc(30,0),UDim2.new(1,-36,1,0),
			cap and cap.MaxTextSize or 16,cap and cap.MinTextSize or 14)
		label.FontFace,label.TextColor3=button.FontFace,button.TextColor3
		label.TextXAlignment,label.TextTruncate=Enum.TextXAlignment.Left,Enum.TextTruncate.AtEnd
		label.Active,label.ZIndex=false,button.ZIndex+1
	end
	button.Text=""
	icon.Position,icon.AnchorPoint=UDim2.new(0,7,.5,0),Vector2.new(0,.5)
end
for _, key in ipairs({"Landscape","Portrait"}) do
	split(hub[key].Footer.Settings)
	split(ui.ModePicker[key].Back)
	split(ui.Locker[key].Back)
end
if not ui:GetAttribute("R06Step") then ui:SetAttribute("R06Step",1) end
print("Gridiron R06b: Hub art checked and icon/label bounds separated.")
