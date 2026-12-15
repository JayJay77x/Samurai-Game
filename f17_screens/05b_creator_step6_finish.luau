-- 05b_creator_step6_finish.luau
-- Idempotent chunk: installs GridironUIModules.CreatorStep6 (Step 6 Finish & Save Build summary card).

local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local old = mods:FindFirstChild("CreatorStep6"); if old then old:Destroy() end

local src = [=[
local D = require(script.Parent:WaitForChild("CreatorData"))
local H, U, UO = Color3.fromHex, UDim2.new, UDim2.fromOffset
local FB, FBL, FR, XL = Enum.Font.GothamBold, Enum.Font.GothamBlack, Enum.Font.Gotham, Enum.TextXAlignment.Left
local M = {}

local function ftIn(inches: number): string return string.format("%d'%d\"", math.floor(inches / 12), inches % 12) end

function M.renderStep6(host: ScrollingFrame, st: any, det: any, ovrVal: number, hairName: string, badgeTot: number)
	D.mk("UIListLayout", host, { Padding = UDim.new(0, 10) })
	local c = D.mk("Frame", host, { Size = U(1, -4, 0, 154), BackgroundColor3 = H("#0D121C") }); D.corner(c, 16); D.stroke(c, ovrVal >= 99 and "#22C55E" or "#FACC15", 1.8)
	local cr = D.mk("Frame", c, { Size = UO(66, 66), Position = UO(16, 16), BackgroundColor3 = H("#FACC15") }); D.corner(cr, 33)
	D.mk("TextLabel", cr, { Size = U(1, 0, 0, 32), Position = UO(0, 10), BackgroundTransparency = 1, Font = FBL, TextSize = 26, TextColor3 = H("#090D16"), Text = tostring(ovrVal) })
	D.mk("TextLabel", cr, { Size = U(1, 0, 0, 12), Position = UO(0, 44), BackgroundTransparency = 1, Font = FB, TextSize = 9, TextColor3 = H("#1E293B"), Text = "POT OVR" })
	D.mk("TextLabel", c, { Size = U(1, -100, 0, 24), Position = UO(96, 18), BackgroundTransparency = 1, Font = FBL, TextSize = 20, RichText = true, Text = "<i>" .. st.style.name .. "</i>", TextColor3 = Color3.new(1, 1, 1), TextXAlignment = XL })
	D.mk("TextLabel", c, { Size = U(1, -100, 0, 60), Position = UO(96, 46), BackgroundTransparency = 1, Font = FR, TextSize = 12, TextWrapped = true, TextColor3 = H("#CBD5E1"), Text = string.format("%s · %s · %s WS · %d LBS · %s\nSkin: %s · Hair: %s · %d Badges", st.pos.id, ftIn(st.h), ftIn(st.ws), st.w, st.bodyType, D.SKINS[st.skinIdx].n, hairName, badgeTot), TextXAlignment = XL })
	det.cat.Text = ovrVal >= 99 and "BUILD COMPLETE" or "ALMOST READY"; det.tit.Text = "<i>" .. st.style.name .. "</i>"
	det.desc.Text = ovrVal >= 99 and "Click Save Build to save on the server and unlock all modes." or "Spend points in Step 5 to reach 99 Potential OVR before saving."; D.showBars(det.body, st.style.bars)
end

return M
]=]

local m = Instance.new("ModuleScript"); m.Name = "CreatorStep6"; m.Source = src; m.Parent = mods
print("[f17_screens 05b] OK")
