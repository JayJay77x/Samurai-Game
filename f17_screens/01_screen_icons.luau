-- 02_screen_icons.luau
-- Edit-mode idempotent chunk: installs GridironUIModules.ScreenIcons for crisp procedural
-- vector icons (Park, QuickMatch, MainMatch, Ranked, Season, Badge, JERSEYS, SHORTS, CLEATS, GLOVES, BALLS).

local StarterGui = game:GetService("StarterGui")
local mods = StarterGui:WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local old = mods:FindFirstChild("ScreenIcons")
if old then old:Destroy() end

local src = [=[
local M = {}

local function mk(cls: string, parent: Instance, props: { [string]: any }): any
	local inst = Instance.new(cls)
	for k, v in pairs(props) do (inst :: any)[k] = v end
	inst.Parent = parent
	return inst
end
local function corner(p: Instance, px: number) mk("UICorner", p, { CornerRadius = UDim.new(0, px) }) end
local function stroke(p: Instance, col: Color3, t: number, tr: number?)
	mk("UIStroke", p, { Color = col, Thickness = t, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

function M.build(parent: Instance, kind: string, accentHex: string, sizePx: number?): Frame
	local sz = sizePx or 34
	local col = Color3.fromHex(accentHex)
	local f = mk("Frame", parent, {
		Name = "Icon_" .. kind, Size = UDim2.fromOffset(sz, sz),
		BackgroundColor3 = Color3.fromHex("#090D16"), BackgroundTransparency = 0.18, BorderSizePixel = 0,
	})
	corner(f, math.floor(sz * 0.28)); stroke(f, col, 1.2, 0.25)

	if kind == "Park" then
		local ring = mk("Frame", f, { Size = UDim2.fromScale(0.58, 0.58), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1 })
		corner(ring, sz); stroke(ring, col, 2)
		mk("Frame", f, { Size = UDim2.fromScale(0.58, 0.08), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = col, BorderSizePixel = 0 })
		local dot = mk("Frame", f, { Size = UDim2.fromScale(0.18, 0.18), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 })
		corner(dot, 8)
	elseif kind == "QuickMatch" then
		mk("Frame", f, { Size = UDim2.fromScale(0.22, 0.42), Position = UDim2.fromScale(0.46, 0.34), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 22, BackgroundColor3 = col, BorderSizePixel = 0 })
		mk("Frame", f, { Size = UDim2.fromScale(0.22, 0.42), Position = UDim2.fromScale(0.55, 0.64), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 22, BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 })
	elseif kind == "MainMatch" then
		local fld = mk("Frame", f, { Size = UDim2.fromScale(0.64, 0.46), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1 })
		corner(fld, 4); stroke(fld, col, 1.8)
		for _, xp in ipairs({ 0.3, 0.5, 0.7 }) do
			mk("Frame", fld, { Size = UDim2.fromScale(0.08, 0.8), Position = UDim2.fromScale(xp, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = col, BorderSizePixel = 0 })
		end
	elseif kind == "Ranked" or kind == "Season" or kind == "Badge" then
		local sh = mk("Frame", f, { Size = UDim2.fromScale(0.46, 0.52), Position = UDim2.fromScale(0.5, 0.48), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = col, BackgroundTransparency = 0.25, BorderSizePixel = 0 })
		corner(sh, 5); stroke(sh, col, 1.6)
		local star = mk("Frame", sh, { Size = UDim2.fromScale(0.42, 0.42), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 45, BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 })
		corner(star, 2)
	elseif kind == "JERSEYS" then
		local torso = mk("Frame", f, { Size = UDim2.fromScale(0.44, 0.54), Position = UDim2.fromScale(0.5, 0.54), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = col, BorderSizePixel = 0 })
		corner(torso, 4)
		mk("Frame", f, { Size = UDim2.fromScale(0.72, 0.22), Position = UDim2.fromScale(0.5, 0.36), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = col, BorderSizePixel = 0 })
		local neck = mk("Frame", f, { Size = UDim2.fromScale(0.2, 0.14), Position = UDim2.fromScale(0.5, 0.28), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromHex("#090D16"), BorderSizePixel = 0 })
		corner(neck, 6)
	elseif kind == "SHORTS" then
		mk("Frame", f, { Size = UDim2.fromScale(0.56, 0.16), Position = UDim2.fromScale(0.5, 0.32), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = col, BorderSizePixel = 0 })
		local l1 = mk("Frame", f, { Size = UDim2.fromScale(0.24, 0.4), Position = UDim2.fromScale(0.36, 0.56), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = col, BorderSizePixel = 0 })
		local l2 = mk("Frame", f, { Size = UDim2.fromScale(0.24, 0.4), Position = UDim2.fromScale(0.64, 0.56), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = col, BorderSizePixel = 0 })
		corner(l1, 3); corner(l2, 3)
	elseif kind == "CLEATS" then
		local sole = mk("Frame", f, { Size = UDim2.fromScale(0.66, 0.16), Position = UDim2.fromScale(0.5, 0.68), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 })
		local body = mk("Frame", f, { Size = UDim2.fromScale(0.56, 0.3), Position = UDim2.fromScale(0.46, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = col, BorderSizePixel = 0 })
		corner(sole, 4); corner(body, 6)
	elseif kind == "GLOVES" then
		local palm = mk("Frame", f, { Size = UDim2.fromScale(0.44, 0.38), Position = UDim2.fromScale(0.5, 0.58), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = col, BorderSizePixel = 0 })
		corner(palm, 5)
		for _, xp in ipairs({ 0.35, 0.5, 0.65 }) do
			local fg = mk("Frame", f, { Size = UDim2.fromScale(0.11, 0.28), Position = UDim2.fromScale(xp, 0.32), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = col, BorderSizePixel = 0 })
			corner(fg, 4)
		end
	else
		local ball = mk("Frame", f, { Size = UDim2.fromScale(0.62, 0.38), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = -25, BackgroundColor3 = col, BorderSizePixel = 0 })
		corner(ball, sz)
		mk("Frame", ball, { Size = UDim2.fromScale(0.5, 0.14), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 })
	end
	return f
end

return M
]=]

local m = Instance.new("ModuleScript"); m.Name = "ScreenIcons"; m.Source = src; m.Parent = mods
print("[f17_screens 02] Installed ScreenIcons.")
