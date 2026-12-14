local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local starter = game:GetService("StarterGui")
local root = starter:FindFirstChild("GridironUI")
assert(root and root:GetAttribute("InstallStep") == 1, "Run chunk 01 first, in order.")
local setup = assert(root:FindFirstChild("InstallHelpers"), "Missing InstallHelpers; restart at 01.")

local module = Instance.new("ModuleScript")
module.Name = "Primitives"
module.Source = [==[
return function(H)

local function color(hex)
	return Color3.fromHex(hex)
end

local C = {
	base = "0A0D14", card = "121722", line = "2B3543", white = "F4F7FC",
	sub = "A8B4C8", muted = "8492AA", mint = "99F0CE", selected = "D9FBEC",
	green = "22C55E", red = "E11D48", gold = "F5C518", alert = "FF9FB0", dark = "07140E",
}
local regular = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium)
local bold = Font.new(regular.Family, Enum.FontWeight.Bold)
local display = Font.new(bold.Family, Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
local mono = Font.fromEnum(Enum.Font.RobotoMono)
local desktopW, desktopH = 1920, 1080
local phoneW = 390
local creators = {"Position", "PlayStyle", "Frame", "Look", "Ratings", "Finish"}
local stepNames = {"Position", "Play Style", "Frame", "Look", "Ratings", "Finish"}

local function make(class, parent, name, properties)
	local node = Instance.new(class)
	node.Name = name
	for key, value in pairs(properties or {}) do
		node[key] = value
	end
	node.Parent = parent
	return node
end

local dimensions = {}
local function place(node, parent, x, y, w, h)
	local spec = dimensions[parent]
	if spec then
		node.Position = UDim2.new(x / spec.w, 0, spec.h and y / spec.h or 0, spec.h and 0 or y)
		node.Size = UDim2.new(w / spec.w, 0, spec.h and h / spec.h or 0, spec.h and 0 or h)
	else
		node.Position = UDim2.fromOffset(x, y)
		node.Size = UDim2.fromOffset(w, h)
	end
	dimensions[node] = {w = w, h = h}
	return node
end

local function corner(node, radius)
	return make("UICorner", node, "Corner", {CornerRadius = UDim.new(0, radius)})
end

local function stroke(node, hex, width, name)
	return make("UIStroke", node, name or "Outline", {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = color(hex or C.line), Thickness = width or 1,
	})
end

local function gradient(node, a, b, rotation, transparency)
	return make("UIGradient", node, "SurfaceGradient", {
		Color = ColorSequence.new(color(a), color(b)), Rotation = rotation or 135,
		Transparency = transparency or NumberSequence.new(0),
	})
end

local function frame(parent, name, x, y, w, h, fill, radius)
	local node = place(make("Frame", parent, name, {
		BorderSizePixel = 0, BackgroundTransparency = fill and 0 or 1,
		BackgroundColor3 = color(fill or "FFFFFF"),
	}), parent, x, y, w, h)
	if radius then corner(node, radius) end
	return node
end

local function box(parent, name, x, y, w, h, a, b, radius)
	local node = frame(parent, name, x, y, w, h, a or C.card, radius or 12)
	if b and name:match("RoleCard$") then
		node.BackgroundColor3 = color("FFFFFF")
		gradient(node, a, b)
	end
	stroke(node)
	return node
end

local function label(parent, name, value, x, y, w, h, fontSize, hex, face, align, wrap)
	local node = place(make("TextLabel", parent, name, {
		BackgroundTransparency = 1, BorderSizePixel = 0, Text = value,
		TextColor3 = color(hex or C.white), FontFace = face or regular,
		TextScaled = true, TextWrapped = wrap == true,
		TextXAlignment = align or Enum.TextXAlignment.Left,
	}), parent, x, y, w, h)
	make("UITextSizeConstraint", node, "TypeScale", {MinTextSize = 1, MaxTextSize = fontSize})
	return node
end

local center = Enum.TextXAlignment.Center
local rightAlign = Enum.TextXAlignment.Right
local function meta(parent, name, value, x, y, w, h, hex, align)
	return label(parent, name, string.upper(value), x, y, w, h, 15, hex or C.mint, mono, align)
end

local function button(parent, name, value, x, y, w, h, action, fill, ink, radius)
	local node = place(make("TextButton", parent, name, {
		BackgroundTransparency = fill == false and 1 or 0, BorderSizePixel = 0,
		BackgroundColor3 = color(fill or "161E2A"), TextColor3 = color(ink or C.white),
		Text = value, FontFace = bold, TextScaled = true, AutoButtonColor = action ~= nil,
		Selectable = action ~= nil, Active = action ~= nil,
	}), parent, x, y, w, h)
	make("UITextSizeConstraint", node, "TypeScale", {MinTextSize = 1, MaxTextSize = 17})
	if fill ~= false then
		corner(node, radius or 8)
		if not fill or fill == "161E2A" then stroke(node) end
	end
	if action then node:SetAttribute("Action", action) end
	return node
end

local function choice(node, group, value, selected, tile, plainText)
	node:SetAttribute("ChoiceGroup", group)
	node:SetAttribute("ChoiceValue", value)
	if plainText then
		node:SetAttribute("ChoiceText", plainText)
	end
	if tile then
		local mark = meta(tile, "Selected", "✓", dimensions[tile].w - 39, 10, 28, 25, C.mint, center)
		mark.Visible = selected
		stroke(tile, C.selected, 2, "SelectedOutline").Enabled = selected
	elseif selected then
		node.Text = "✓ " .. plainText
		node.BackgroundColor3 = color(C.selected)
		node.TextColor3 = color(C.dark)
	end
	return node
end

local function tabs(parent, name, values, selected, x, y, w, h, group)
	local row = frame(parent, name, x, y, w, h)
	make("UIListLayout", row, "Tabs", {
		FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 5),
	})
	for i, value in ipairs(values) do
		local b = button(row, value, value, 0, 0, w / #values, h, "choice", nil, nil, 30)
		b.Size = UDim2.new(1 / #values, -5, 1, 0)
		b.LayoutOrder = i
		choice(b, group, value, value == selected, nil, value)
	end
	return row
end

local function meter(parent, name, x, y, w, h, ratio, hex)
	local track = frame(parent, name, x, y, w, h, "303748", 5)
	frame(track, "Fill", 0, 0, w * ratio, h, hex or C.mint, 5)
	return track
end

local function line(parent, name, x1, y1, x2, y2, thickness, hex)
	local dx, dy = x2 - x1, y2 - y1
	local w = math.sqrt(dx * dx + dy * dy)
	local item = frame(parent, name, (x1 + x2 - w) / 2, (y1 + y2 - thickness) / 2, w, thickness, hex)
	item.Rotation = math.deg(math.atan2(dy, dx))
	return item
end

H.C = C
H.regular = regular
H.bold = bold
H.display = display
H.mono = mono
H.dimensions = dimensions
H.desktopW = desktopW
H.desktopH = desktopH
H.phoneW = phoneW
H.creators = creators
H.stepNames = stepNames
H.color = color
H.make = make
H.place = place
H.corner = corner
H.stroke = stroke
H.gradient = gradient
H.frame = frame
H.box = box
H.label = label
H.center = center
H.rightAlign = rightAlign
H.meta = meta
H.button = button
H.choice = choice
H.tabs = tabs
H.meter = meter
H.line = line
end
]==]
module.Parent = setup

root:SetAttribute("InstallStep", 2)
print("Gridiron UI 02: design tokens complete.")
