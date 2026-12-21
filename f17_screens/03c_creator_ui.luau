-- Edit mode: install GridironUIModules.CreatorUI.
local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local src = [=[
local P = script.Parent
local D = require(P:WaitForChild("CreatorData"))
local T = require(P:WaitForChild("DesignTokens"))
local U, V, H = UDim2.new, UDim2.fromOffset, Color3.fromHex
local C = T.Color
local UI = {C = C, T = T}
local accents = {C.catAthletics, C.catPassing, C.catReceiving, C.catBallCarrier, C.catDefense}
function UI.configure(positions,rules)
	if UI.categories then return end
	local categories = {}
	local function add(id,label,attrs)
		local items = {}
		for _,key in ipairs(attrs) do
			local meta = positions.AttributeMeta[key]
			table.insert(items,{k=key,lbl=meta.name,desc=meta.desc})
		end
		table.insert(categories,{
			id=label,bKey=id,items=items,accent=accents[#categories+1],
		})
	end
	add("Physicals","ATHLETICS",rules.PhysicalAttrs)
	for _,col in ipairs(rules.Columns) do add(col.id,col.label,col.attrs) end
	UI.maximum = assert(rules.MAX_ATTR)
	UI.categories = categories
end

function UI.text(p, str, pos, size, px, color, style, align)
	local display = style == "Display"
	local t = D.mk("TextLabel", p, {
		BackgroundTransparency = 1, Position = pos, Size = size, TextSize = px,
		TextColor3 = color or C.textPrimary, Font = T.Font[style or "Label"],
		TextXAlignment = align or Enum.TextXAlignment.Left,
		TextWrapped = style == "Body", RichText = display,
		Text = display and T.italic(tostring(str)) or tostring(str),
	})
	if style ~= "Body" then
		t.TextScaled = true
		D.mk("UITextSizeConstraint", t, {MinTextSize = 7, MaxTextSize = px})
	end
	return t
end

function UI.box(p, name, pos, size, color, radius, action)
	local b = D.mk(action and "TextButton" or "Frame", p, {
		Name = name, Position = pos, Size = size, BorderSizePixel = 0,
		BackgroundColor3 = color or C.bgCharcoal, BackgroundTransparency = color and 0 or 1,
	})
	if action then
		b.Text = ""
		b.Activated:Connect(action)
	end
	if radius then T.corner(b, radius) end
	return b
end

function UI.card(p, name, pos, size, selected, action, tint)
	local card = UI.box(p, name, pos, size, C.bgCharcoal, 14, action)
	card.BackgroundTransparency = 0.06
	T.stroke(card, selected and C.textPrimary or C.borderStrong, selected and 2 or 1)
	if selected then UI.gradient(card, tint or H("#12442D"), C.bgCharcoal) end
	return card
end

function UI.gradient(p, a, b, angle)
	p.BackgroundColor3 = C.textPrimary
	D.mk("UIGradient", p, {Color = ColorSequence.new(a, b), Rotation = angle or 0})
end

function UI.pill(p, str, pos, size, on, action, px, dot)
	local b = UI.box(p, str, pos, size, on and C.textPrimary or C.bgGraphite, 99, action)
	T.stroke(b, on and C.textPrimary or C.borderStrong)
	if dot then UI.box(b, "Accent", U(0,8,0.5,-4), V(8,8), dot, 4) end
	UI.text(b, str, V(dot and 19 or 4,0), U(1,dot and -25 or -8,1,0), px or 12,
		on and C.textDark or C.textPrimary, "Label", Enum.TextXAlignment.Center)
	return b
end

function UI.bar(p, pos, size, frac, color, cap)
	local track = UI.box(p, "Track", pos, size, H("#343B46"), 6)
	UI.box(track, "Fill", V(0,0), U(math.clamp(frac,0,1),0,1,0), color, 6)
	if cap then UI.box(track,"Cap",U(cap/UI.maximum,-1,0,-2),U(0,2,1,4),C.gold,1) end
	return track
end

function UI.detail(det, cat, title, desc, color)
	det.desc.TextColor3 = C.textSecondary
	det.cat.Text, det.cat.TextColor3 = cat, color or C.gold
	det.tit.Text, det.desc.Text = T.italic(title), desc
	D.clear(det.body)
	return det.body
end

function UI.ft(n)
	return string.format("%d'%d\"", math.floor(n / 12), n % 12)
end

function UI.pager(host,y,h,page,pages,change)
	local function turn(dir)
		change((page-1+dir)%pages+1)
	end
	UI.pill(host,"PREVIOUS",V(4,y),U(0.31,-8,0,h),false,function() turn(-1) end,14)
	UI.text(host,page.."  /  "..pages,U(0.31,0,0,y),U(0.38,0,0,h),17,C.gold,"Display",Enum.TextXAlignment.Center)
	UI.pill(host,"MORE",U(0.69,0,0,y),U(0.31,-9,0,h),false,function() turn(1) end,14)
end

function UI.averages(stats)
	local values = {}
	for i, cat in ipairs(UI.categories) do
		local sum = 0
		for _,it in ipairs(cat.items) do sum += stats[it.k] end
		values[i] = math.round(sum/#cat.items)
	end
	return values
end

function UI.bars(p, values, rowH)
	for i, cat in ipairs(UI.categories) do
		local y = (i-1)*rowH
		UI.text(p, cat.id, V(0,y), U(1,-48,0,24), 13, C.textSecondary)
		UI.text(p, values[i], U(1,-46,0,y), V(40,24), 20, nil, "Display", Enum.TextXAlignment.Right)
		UI.bar(p, V(0,y+math.min(27,rowH-8)), U(1,-6,0,rowH<40 and 5 or 7), values[i]/UI.maximum, cat.accent)
	end
end

return UI
]=]

local m = mods:FindFirstChild("CreatorUI") or Instance.new("ModuleScript")
m.Name = "CreatorUI"
m.Source = src
m.Parent = mods
print("[Gridiron] Installed CreatorUI")
