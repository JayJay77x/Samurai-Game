-- f17_hub/00_design_tokens.luau
-- Installs GridironUIModules.DesignTokens: shared color, category, typography, radius, stroke,
-- and motion tokens for Home, Creator/Ratings, MyPlayer, Store, Robux Shop, Season Pass, and HUD.

local sg = game:GetService("StarterGui")
local gui = sg:WaitForChild("GridironUI")
local mods = gui:FindFirstChild("GridironUIModules")
if not mods then
	mods = Instance.new("Folder")
	mods.Name = "GridironUIModules"
	mods.Parent = gui
end
local old = mods:FindFirstChild("DesignTokens")
if old then old:Destroy() end

local src = [=[
local C3 = Color3.fromHex

local T = {}

T.Hex = {
	bgCanvas = "#070A10",
	bgCharcoal = "#0B0F17",
	bgGraphite = "#121824",
	bgElevated = "#182030",
	bgScrim = "#050811",

	green = "#22C55E",
	greenBright = "#4ADE80",
	greenDeep = "#16A34A",
	greenInk = "#052E16",

	gold = "#FACC15",
	goldBright = "#FEF08A",
	goldAmber = "#D97706",
	goldWash = "#2A220A",

	red = "#E11D48",
	redBorder = "#FDA4AF",

	textPrimary = "#FFFFFF",
	textSecondary = "#E2E8F0",
	textMuted = "#94A3B8",
	textSubtle = "#64748B",
	textDark = "#090D16",

	borderSubtle = "#263145",
	borderStrong = "#334155",
	borderActive = "#FFFFFF",

	catAthletics = "#A855F7",
	catPassing = "#3B82F6",
	catReceiving = "#22C55E",
	catBallCarrier = "#F97316",
	catDefense = "#EF4444",
}

T.Color = {}
for k, hex in pairs(T.Hex) do
	T.Color[k] = C3(hex)
end

T.Category = {
	ATHLETICS = T.Color.catAthletics,
	PASSING = T.Color.catPassing,
	RECEIVING = T.Color.catReceiving,
	BALL_CARRIER = T.Color.catBallCarrier,
	DEFENSE = T.Color.catDefense,
}

T.Font = {
	Display = Enum.Font.GothamBlack,
	Label = Enum.Font.GothamBold,
	Body = Enum.Font.GothamMedium,
}

T.Radius = {
	sm = 10,
	md = 14,
	lg = 18,
	pill = 999,
}

T.Space = {
	xs = 4,
	sm = 8,
	md = 12,
	lg = 16,
	grid = 18,
	xl = 24,
	page = 32,
}

T.Motion = {
	hover = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	panel = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	cardHoverScale = 1.018,
}

function T.corner(p: Instance, px: number): UICorner
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, px)
	c.Parent = p
	return c
end

function T.stroke(p: Instance, hexOrColor: string | Color3, thickness: number?, transparency: number?): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = (typeof(hexOrColor) == "Color3") and (hexOrColor :: Color3) or C3(hexOrColor :: string)
	s.Thickness = thickness or 1.15
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = p
	return s
end

function T.panel(parent: Instance, name: string, size: UDim2, pos: UDim2, radius: number?): Frame
	local f = Instance.new("Frame")
	f.Name = name
	f.Size = size
	f.Position = pos
	f.BackgroundColor3 = T.Color.bgCharcoal
	f.BackgroundTransparency = 0.08
	f.BorderSizePixel = 0
	f.Parent = parent
	T.corner(f, radius or T.Radius.lg)
	T.stroke(f, T.Color.borderStrong, 1.2, 0.15)
	return f
end

function T.italic(text: string): string
	return "<i>" .. text .. "</i>"
end

return T
]=]

local m = Instance.new("ModuleScript")
m.Name = "DesignTokens"
m.Source = src
m.Parent = mods
print("[f17_hub 00] Installed GridironUIModules.DesignTokens.")
