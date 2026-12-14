-- 15_modals_ui.luau
-- Edit-mode idempotent chunk: rebuilds GridironUI.Modals with safe topbar inset
-- (CodesModal, DailyModal with 7-day streak strip, and UpdateLogsModal).

local StarterGui = game:GetService("StarterGui")
local gui = StarterGui:WaitForChild("GridironUI")
local oldModals = gui:FindFirstChild("Modals")
if oldModals then oldModals:Destroy() end

local H, U, UO, US, V2 = Color3.fromHex, UDim2.new, UDim2.fromOffset, UDim2.fromScale, Vector2.new
local FB, FBL, FR, XL = Enum.Font.GothamBold, Enum.Font.GothamBlack, Enum.Font.Gotham, Enum.TextXAlignment.Left
local function mk(cls: string, p: Instance, pr: { [string]: any }): any
	local i = Instance.new(cls)
	for k, v in pairs(pr) do (i :: any)[k] = v end
	i.Parent = p; return i
end
local function cr(p: Instance, n: number) mk("UICorner", p, { CornerRadius = UDim.new(0, n) }) end
local function st(p: Instance, h: string, t: number, tr: number?)
	mk("UIStroke", p, { Color = H(h), Thickness = t, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

local modals = mk("Frame", gui, { Name = "Modals", Size = US(1, 1), BackgroundColor3 = H("#04070D"), BackgroundTransparency = 0.28, Visible = false, ZIndex = 60 })
mk("UIPadding", modals, { PaddingTop = UDim.new(0, 62), PaddingBottom = UDim.new(0, 24), PaddingLeft = UDim.new(0, 24), PaddingRight = UDim.new(0, 24) })

local cm = mk("Frame", modals, { Name = "CodesModal", Size = UO(430, 234), Position = US(0.5, 0.5), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = H("#0B101C"), Visible = false }); cr(cm, 18); st(cm, "#FACC15", 1.6, 0.08)
mk("TextLabel", cm, { Size = U(1, -36, 0, 26), Position = UO(20, 18), BackgroundTransparency = 1, Font = FBL, TextSize = 20, RichText = true, Text = "<i>REDEEM CODE</i>", TextColor3 = Color3.new(1, 1, 1), TextXAlignment = XL })
mk("TextLabel", cm, { Size = U(1, -36, 0, 16), Position = UO(20, 46), BackgroundTransparency = 1, Font = FR, TextSize = 11, TextColor3 = H("#94A3B8"), Text = "Enter a Season 01 drop or creator code for GD Coins & REP.", TextXAlignment = XL })
local ci = mk("TextBox", cm, { Name = "CodeInput", Size = U(1, -40, 0, 44), Position = UO(20, 74), BackgroundColor3 = H("#131C2E"), Font = FB, TextSize = 14, TextColor3 = Color3.new(1, 1, 1), PlaceholderText = "ENTER CODE...", Text = "", ClearTextOnFocus = false }); cr(ci, 12); st(ci, "#334155", 1.2)
local cs = mk("TextButton", cm, { Name = "RedeemBtn", Size = U(0.52, -24, 0, 38), Position = U(0, 20, 1, -18), AnchorPoint = V2(0, 1), BackgroundColor3 = H("#FACC15"), Font = FBL, TextSize = 13, TextColor3 = H("#090D16"), Text = "REDEEM", AutoButtonColor = false }); cr(cs, 19)
local cc = mk("TextButton", cm, { Name = "CloseBtn", Size = U(0.48, -24, 0, 38), Position = U(1, -20, 1, -18), AnchorPoint = V2(1, 1), BackgroundColor3 = H("#1E293B"), Font = FB, TextSize = 13, TextColor3 = H("#E2E8F0"), Text = "CLOSE", AutoButtonColor = false }); cr(cc, 19)

local dm = mk("Frame", modals, { Name = "DailyModal", Size = UO(490, 268), Position = US(0.5, 0.5), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = H("#0B101C"), Visible = false }); cr(dm, 18); st(dm, "#22C55E", 1.6, 0.08)
mk("TextLabel", dm, { Size = U(1, -40, 0, 26), Position = UO(20, 18), BackgroundTransparency = 1, Font = FBL, TextSize = 20, RichText = true, Text = "<i>DAILY REWARDS</i>", TextColor3 = Color3.new(1, 1, 1), TextXAlignment = XL })
mk("TextLabel", dm, { Name = "DailyStatus", Size = U(1, -40, 0, 24), Position = UO(20, 46), BackgroundTransparency = 1, Font = FR, TextSize = 12, TextColor3 = H("#CBD5E1"), Text = "Claim your daily GD Coins & REP streak bonus!", TextXAlignment = XL })
local streak = mk("Frame", dm, { Name = "StreakRow", Size = U(1, -40, 0, 96), Position = UO(20, 82), BackgroundTransparency = 1 })
mk("UIListLayout", streak, { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) })
for d = 1, 7 do
	local dc = mk("Frame", streak, { Size = U(0.132, 0, 1, 0), BackgroundColor3 = H(d == 1 and "#0F2D1E" or "#131C2E") }); cr(dc, 10); st(dc, d == 1 and "#22C55E" or "#29344A", d == 1 and 1.5 or 1)
	mk("TextLabel", dc, { Size = U(1, 0, 0, 18), Position = UO(0, 8), BackgroundTransparency = 1, Font = FB, TextSize = 9, TextColor3 = H("#94A3B8"), Text = "DAY " .. d })
	mk("TextLabel", dc, { Size = U(1, 0, 0, 24), Position = UO(0, 34), BackgroundTransparency = 1, Font = FBL, TextSize = 12, TextColor3 = H("#FACC15"), Text = tostring(d * 100) })
	mk("TextLabel", dc, { Size = U(1, 0, 0, 14), Position = UO(0, 62), BackgroundTransparency = 1, Font = FB, TextSize = 9, TextColor3 = H("#CBD5E1"), Text = "GD" })
end
local dcb = mk("TextButton", dm, { Name = "ClaimBtn", Size = U(0.56, -24, 0, 38), Position = U(0, 20, 1, -18), AnchorPoint = V2(0, 1), BackgroundColor3 = H("#22C55E"), Font = FBL, TextSize = 13, TextColor3 = H("#052E16"), Text = "CLAIM REWARD", AutoButtonColor = false }); cr(dcb, 19)
local dxb = mk("TextButton", dm, { Name = "CloseBtn", Size = U(0.44, -24, 0, 38), Position = U(1, -20, 1, -18), AnchorPoint = V2(1, 1), BackgroundColor3 = H("#1E293B"), Font = FB, TextSize = 13, TextColor3 = H("#E2E8F0"), Text = "CLOSE", AutoButtonColor = false }); cr(dxb, 19)

local um = mk("Frame", modals, { Name = "UpdateLogsModal", Size = UO(470, 290), Position = US(0.5, 0.5), AnchorPoint = V2(0.5, 0.5), BackgroundColor3 = H("#0B101C"), Visible = false }); cr(um, 18); st(um, "#3B82F6", 1.6, 0.08)
mk("TextLabel", um, { Size = U(1, -40, 0, 26), Position = UO(20, 18), BackgroundTransparency = 1, Font = FBL, TextSize = 20, RichText = true, Text = "<i>UPDATE LOGS · SEASON 01</i>", TextColor3 = Color3.new(1, 1, 1), TextXAlignment = XL })
for idx, lg in ipairs({
	{ "UI", "#3B82F6", "Full-viewport secondary screens, custom icons & mobile scaling." },
	{ "CREATOR", "#22C55E", "6-step MyPlayer creator with 10 skin tones, sculpted hair & badges." },
	{ "PARK", "#FACC15", "Live overhead W-L record badge & server-verified build gate." },
	{ "STADIUM", "#A855F7", "Clean live night stadium turf showcase framing on Home Hub." },
}) do
	local lr = mk("Frame", um, { Size = U(1, -40, 0, 38), Position = UO(20, 56 + (idx - 1) * 44), BackgroundColor3 = H("#111726") }); cr(lr, 10)
	local tag = mk("TextLabel", lr, { Size = UO(66, 22), Position = U(0, 8, 0.5, 0), AnchorPoint = V2(0, 0.5), BackgroundColor3 = H(lg[2]), Font = FBL, TextSize = 9, TextColor3 = H("#090D16"), Text = lg[1] }); cr(tag, 8)
	mk("TextLabel", lr, { Size = U(1, -86, 1, 0), Position = UO(82, 0), BackgroundTransparency = 1, Font = FR, TextSize = 11, TextWrapped = true, TextColor3 = H("#E2E8F0"), Text = lg[3], TextXAlignment = XL })
end
local uxb = mk("TextButton", um, { Name = "CloseBtn", Size = U(1, -40, 0, 36), Position = U(0, 20, 1, -16), AnchorPoint = V2(0, 1), BackgroundColor3 = H("#1E293B"), Font = FB, TextSize = 13, TextColor3 = H("#E2E8F0"), Text = "CLOSE", AutoButtonColor = false }); cr(uxb, 18)

print("[f17_screens 15] Rebuilt Modals.")
