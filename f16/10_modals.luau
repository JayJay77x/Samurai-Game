-- 10_modals.luau
-- Edit-mode idempotent chunk: builds CodesModal and DailyModal inside StarterGui.GridironUI.

local StarterGui = game:GetService("StarterGui")
local gui = StarterGui:WaitForChild("GridironUI")
local old = gui:FindFirstChild("Modals")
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

local modals = mk("Frame", gui, { Name = "Modals", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromHex("#04070D"), BackgroundTransparency = 0.35, Visible = false, ZIndex = 40 })

local cm = mk("Frame", modals, { Name = "CodesModal", Size = UDim2.fromOffset(410, 214), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromHex("#0B101B"), Visible = false })
corner(cm, 18); stroke(cm, "#FACC15", 1.5, 0.1)
mk("TextLabel", cm, { Size = UDim2.new(1, -36, 0, 26), Position = UDim2.fromOffset(18, 16), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 19, RichText = true, Text = "<i>REDEEM CODE</i>", TextColor3 = Color3.fromHex("#FFFFFF"), TextXAlignment = Enum.TextXAlignment.Left })
local ci = mk("TextBox", cm, { Name = "CodeInput", Size = UDim2.new(1, -36, 0, 42), Position = UDim2.fromOffset(18, 56), BackgroundColor3 = Color3.fromHex("#131B2B"), Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.fromHex("#FFFFFF"), PlaceholderText = "ENTER CODE...", Text = "", ClearTextOnFocus = false })
corner(ci, 12); stroke(ci, "#334155", 1, 0)
local cs = mk("TextButton", cm, { Name = "RedeemBtn", Size = UDim2.new(0.5, -24, 0, 38), Position = UDim2.new(0, 18, 1, -18), AnchorPoint = Vector2.new(0, 1), BackgroundColor3 = Color3.fromHex("#FACC15"), Font = Enum.Font.GothamBlack, TextSize = 13, TextColor3 = Color3.fromHex("#090D16"), Text = "REDEEM", AutoButtonColor = false })
corner(cs, 19)
local cc = mk("TextButton", cm, { Name = "CloseBtn", Size = UDim2.new(0.5, -24, 0, 38), Position = UDim2.new(1, -18, 1, -18), AnchorPoint = Vector2.new(1, 1), BackgroundColor3 = Color3.fromHex("#1E293B"), Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.fromHex("#E2E8F0"), Text = "CLOSE", AutoButtonColor = false })
corner(cc, 19)

local dm = mk("Frame", modals, { Name = "DailyModal", Size = UDim2.fromOffset(420, 218), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromHex("#0B101B"), Visible = false })
corner(dm, 18); stroke(dm, "#22C55E", 1.5, 0.1)
mk("TextLabel", dm, { Size = UDim2.new(1, -36, 0, 26), Position = UDim2.fromOffset(18, 16), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 19, RichText = true, Text = "<i>DAILY REWARDS</i>", TextColor3 = Color3.fromHex("#FFFFFF"), TextXAlignment = Enum.TextXAlignment.Left })
mk("TextLabel", dm, { Name = "DailyStatus", Size = UDim2.new(1, -36, 0, 58), Position = UDim2.fromOffset(18, 52), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 13, TextWrapped = true, TextColor3 = Color3.fromHex("#CBD5E1"), Text = "Claim your daily GD Coins & REP streak bonus!", TextXAlignment = Enum.TextXAlignment.Left })
local dc = mk("TextButton", dm, { Name = "ClaimBtn", Size = UDim2.new(0.56, -24, 0, 38), Position = UDim2.new(0, 18, 1, -18), AnchorPoint = Vector2.new(0, 1), BackgroundColor3 = Color3.fromHex("#22C55E"), Font = Enum.Font.GothamBlack, TextSize = 13, TextColor3 = Color3.fromHex("#052E16"), Text = "CLAIM REWARD", AutoButtonColor = false })
corner(dc, 19)
local dx = mk("TextButton", dm, { Name = "CloseBtn", Size = UDim2.new(0.44, -24, 0, 38), Position = UDim2.new(1, -18, 1, -18), AnchorPoint = Vector2.new(1, 1), BackgroundColor3 = Color3.fromHex("#1E293B"), Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = Color3.fromHex("#E2E8F0"), Text = "CLOSE", AutoButtonColor = false })
corner(dx, 19)

print("[GridironUI 10] Built CodesModal and DailyModal.")
