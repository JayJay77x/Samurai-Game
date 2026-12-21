-- 13_settings_view_ui.luau
-- Edit-mode idempotent chunk: rebuilds full-viewport 2-column Root.Views.SettingsView
-- (Settings toggles + Controls keybind reference card + Reset Defaults).

local StarterGui = game:GetService("StarterGui")
local views = StarterGui:WaitForChild("GridironUI"):WaitForChild("Root"):WaitForChild("Views")
local old = views:FindFirstChild("SettingsView")
if old then old:Destroy() end

local function mk(cls: string, parent: Instance, props: { [string]: any }): any
	local inst = Instance.new(cls)
	for k, v in pairs(props) do (inst :: any)[k] = v end
	inst.Parent = parent
	return inst
end
local function corner(p: Instance, px: number) mk("UICorner", p, { CornerRadius = UDim.new(0, px) }) end
local function stroke(p: Instance, hex: string, t: number, tr: number?)
	mk("UIStroke", p, { Color = Color3.fromHex(hex), Thickness = t, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

local setv = mk("Frame", views, { Name = "SettingsView", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false })
local sc = mk("Frame", setv, { Name = "SettingsCard", Size = UDim2.new(0.55, 0, 1, 0), BackgroundColor3 = Color3.fromHex("#090E18"), BackgroundTransparency = 0.1 })
corner(sc, 16); stroke(sc, "#2A354D", 1.3, 0.12)
mk("UIListLayout", sc, { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder })
mk("UIPadding", sc, { PaddingTop = UDim.new(0, 18), PaddingBottom = UDim.new(0, 16), PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 18) })

for i, opt in ipairs({
	{ "ShowFieldsHUD", "Show Park Fields List", "Display live court availability in The Park HUD.", true },
	{ "StadiumAudio", "Stadium Ambience & SFX", "Enable crowd atmosphere and turf audio effects.", true },
	{ "AutoRotateStage", "Auto-Rotate Showcase Rig", "Slowly orbit the stadium showcase player on Home.", false },
	{ "LowLatencyUI", "Reduced Motion UI", "Minimize animations for faster mobile response.", false },
}) do
	local r = mk("Frame", sc, { Name = "Opt_" .. opt[1], Size = UDim2.new(1, 0, 0, 62), BackgroundColor3 = Color3.fromHex("#111726"), BackgroundTransparency = 0.2, LayoutOrder = i })
	corner(r, 12); stroke(r, "#243047", 1, 0.3)
	mk("TextLabel", r, { Size = UDim2.new(1, -100, 0, 20), Position = UDim2.fromOffset(14, 11), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.fromHex("#F8FAFC"), Text = opt[2], TextXAlignment = Enum.TextXAlignment.Left })
	mk("TextLabel", r, { Size = UDim2.new(1, -100, 0, 16), Position = UDim2.fromOffset(14, 33), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = Color3.fromHex("#94A3B8"), Text = opt[3], TextXAlignment = Enum.TextXAlignment.Left })
	local tb = mk("TextButton", r, { Name = "ToggleBtn", Size = UDim2.fromOffset(66, 30), Position = UDim2.new(1, -14, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), BackgroundColor3 = Color3.fromHex(opt[4] and "#22C55E" or "#334155"), Font = Enum.Font.GothamBlack, TextSize = 11, TextColor3 = Color3.fromHex(opt[4] and "#052E16" or "#CBD5E1"), Text = opt[4] and "ON" or "OFF", AutoButtonColor = false })
	corner(tb, 15)
end

local ctrlCard = mk("Frame", setv, { Name = "ControlsCard", Size = UDim2.new(0.43, 0, 1, 0), Position = UDim2.new(0.57, 0, 0, 0), BackgroundColor3 = Color3.fromHex("#090E18"), BackgroundTransparency = 0.1 })
corner(ctrlCard, 16); stroke(ctrlCard, "#2A354D", 1.3, 0.12)
mk("TextLabel", ctrlCard, { Size = UDim2.new(1, -32, 0, 18), Position = UDim2.fromOffset(18, 16), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = Color3.fromHex("#FACC15"), Text = "CONTROLS · KEYBOARD & CONTROLLER", TextXAlignment = Enum.TextXAlignment.Left })
for idx, kb in ipairs({ { "M", "Toggle Main Hub" }, { "SHIFT / LT", "Sprint / Burst" }, { "SPACE / A", "Jump / Hurdle" }, { "E / X", "Interact / Got Next" }, { "LMB / RT", "Throw / Tackle" } }) do
	local kr = mk("Frame", ctrlCard, { Size = UDim2.new(1, -36, 0, 38), Position = UDim2.fromOffset(18, 46 + (idx - 1) * 46), BackgroundColor3 = Color3.fromHex("#111726"), BackgroundTransparency = 0.25 })
	corner(kr, 10)
	local chip = mk("TextLabel", kr, { Size = UDim2.fromOffset(92, 24), Position = UDim2.new(0, 10, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = Color3.fromHex("#1E293B"), Font = Enum.Font.GothamBlack, TextSize = 10, TextColor3 = Color3.fromHex("#FACC15"), Text = kb[1] }); corner(chip, 8)
	mk("TextLabel", kr, { Size = UDim2.new(1, -118, 1, 0), Position = UDim2.fromOffset(112, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.fromHex("#E2E8F0"), Text = kb[2], TextXAlignment = Enum.TextXAlignment.Left })
end
local rst = mk("TextButton", ctrlCard, { Name = "ResetDefaultsBtn", Size = UDim2.new(1, -36, 0, 36), Position = UDim2.new(0, 18, 1, -18), AnchorPoint = Vector2.new(0, 1), BackgroundColor3 = Color3.fromHex("#1E293B"), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = Color3.fromHex("#F8FAFC"), Text = "RESET DEFAULTS", AutoButtonColor = false })
corner(rst, 18); stroke(rst, "#334155", 1, 0.2)

print("[f17_screens 13] Rebuilt SettingsView.")
