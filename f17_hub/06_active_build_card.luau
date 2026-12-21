-- f17_hub/06_active_build_card.luau
-- Idempotent patch on top of f16: rebuilds HubView.ActiveBuildCard with honest empty-build defaults
-- for new players (no fake 78 OVR placeholder) and installs GridironUIModules.BuildCardSync.

local StarterGui = game:GetService("StarterGui")
local gui = StarterGui:WaitForChild("GridironUI")
local hub = gui:WaitForChild("Root"):WaitForChild("Views"):WaitForChild("HubView")
local mods = gui:WaitForChild("GridironUIModules")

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

local oldAc = hub:FindFirstChild("ActiveBuildCard")
if oldAc then oldAc:Destroy() end

local ac = mk("Frame", hub, { Name = "ActiveBuildCard", Size = UDim2.new(0.41, 0, 0, 90), Position = UDim2.new(1, 0, 1, 0), AnchorPoint = Vector2.new(1, 1), BackgroundColor3 = Color3.fromHex("#0B0F17"), BackgroundTransparency = 0.08 })
corner(ac, 18); stroke(ac, "#334155", 1.25, 0.15)

local ring = mk("Frame", ac, { Name = "OVRCircle", Size = UDim2.fromOffset(58, 58), Position = UDim2.new(0, 16, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = Color3.fromHex("#182030") })
corner(ring, 29); stroke(ring, "#FACC15", 1.5, 0.15)
mk("TextLabel", ring, { Name = "OVRNum", Size = UDim2.new(1, 0, 0, 28), Position = UDim2.fromOffset(0, 9), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 22, TextColor3 = Color3.fromHex("#FACC15"), Text = "--" })
mk("TextLabel", ring, { Name = "OVRSub", Size = UDim2.new(1, 0, 0, 12), Position = UDim2.fromOffset(0, 38), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 9, TextColor3 = Color3.fromHex("#94A3B8"), Text = "OVR" })

mk("TextLabel", ac, { Name = "SlotTag", Size = UDim2.new(1, -182, 0, 14), Position = UDim2.fromOffset(88, 15), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = Color3.fromHex("#FACC15"), Text = "NEW PLAYER · NO BUILD", TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })
mk("TextLabel", ac, { Name = "BuildTitle", Size = UDim2.new(1, -182, 0, 24), Position = UDim2.fromOffset(88, 32), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, TextSize = 18, RichText = true, Text = "<i>CREATE YOUR BUILD</i>", TextColor3 = Color3.fromHex("#FFFFFF"), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })
mk("TextLabel", ac, { Name = "BuildMeta", Size = UDim2.new(1, -182, 0, 16), Position = UDim2.fromOffset(88, 58), BackgroundTransparency = 1, Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = Color3.fromHex("#94A3B8"), Text = "Open MYPLAYER to create & save your player.", TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })

local sw = mk("TextButton", ac, { Name = "SwitchBtn", Size = UDim2.fromOffset(84, 36), Position = UDim2.new(1, -16, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), BackgroundColor3 = Color3.fromHex("#22C55E"), Font = Enum.Font.GothamBlack, TextSize = 12, TextColor3 = Color3.fromHex("#052E16"), Text = "Create", AutoButtonColor = false })
corner(sw, 18); stroke(sw, "#4ADE80", 1.1, 0.25)

local oldSync = mods:FindFirstChild("BuildCardSync")
if oldSync then oldSync:Destroy() end

local syncSrc = [=[
local M = {}

function M.apply(ac: Frame, plr: Player, cur: any?)
	local ring = ac:WaitForChild("OVRCircle") :: Frame
	local oNum = ring:WaitForChild("OVRNum") :: TextLabel
	local oSub = ring:FindFirstChild("OVRSub") :: TextLabel?
	local sTag = ac:FindFirstChild("SlotTag") :: TextLabel?
	local bTit = ac:WaitForChild("BuildTitle") :: TextLabel
	local bMet = ac:WaitForChild("BuildMeta") :: TextLabel
	local sw = ac:WaitForChild("SwitchBtn") :: TextButton

	if plr:GetAttribute("HasGridironBuild") ~= true then
		ring.BackgroundColor3 = Color3.fromHex("#182030")
		oNum.TextColor3 = Color3.fromHex("#FACC15"); oNum.Text = "--"
		if oSub then oSub.TextColor3 = Color3.fromHex("#94A3B8") end
		if sTag then sTag.Text = (plr:GetAttribute("ProfileLoaded") == true) and "NEW PLAYER · NO BUILD" or "LOADING PROFILE..." end
		bTit.Text = "<i>CREATE YOUR BUILD</i>"
		bMet.Text = "Open MYPLAYER to create & save your player."
		sw.Text = "Create"; sw.BackgroundColor3 = Color3.fromHex("#22C55E"); sw.TextColor3 = Color3.fromHex("#052E16")
		return
	end

	local ovr = tostring((cur and cur.ovr) or plr:GetAttribute("BuildOVR") or 78)
	local sty = string.upper(tostring((cur and cur.style) or plr:GetAttribute("BuildStyle") or "ACTIVE BUILD"))
	local pos = tostring((cur and cur.pos) or plr:GetAttribute("BuildPos") or "QB")
	local ht = tonumber((cur and cur.height) or plr:GetAttribute("BuildHeight")) or 72
	local wt = tonumber((cur and cur.weight) or plr:GetAttribute("BuildWeight")) or 195
	ring.BackgroundColor3 = Color3.fromHex("#FACC15")
	oNum.TextColor3 = Color3.fromHex("#090D16"); oNum.Text = ovr
	if oSub then oSub.TextColor3 = Color3.fromHex("#1E293B") end
	if sTag then sTag.Text = "ACTIVE BUILD · SLOT 1" end
	bTit.Text = "<i>" .. sty .. "</i>"
	bMet.Text = string.format("%s · %d'%d\" · %d lbs", pos, math.floor(ht / 12), ht % 12, wt)
	sw.Text = "Switch"; sw.BackgroundColor3 = Color3.fromHex("#1E293B"); sw.TextColor3 = Color3.fromHex("#F8FAFC")
end

function M.toast(host: Frame, msg: string, hex: string?)
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromOffset(420, 34); t.BackgroundColor3 = Color3.fromHex("#0B101B"); t.BackgroundTransparency = 0.06
	t.Font = Enum.Font.GothamBold; t.TextSize = 12; t.TextColor3 = Color3.fromHex("#F8FAFC")
	t.TextStrokeTransparency = 1; t.Text = msg; t.ZIndex = 41; t.Parent = host
	Instance.new("UICorner", t).CornerRadius = UDim.new(0, 17)
	local st = Instance.new("UIStroke", t)
	st.Color = Color3.fromHex(hex or "#FACC15"); st.Thickness = 1.3; st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	task.delay(2.8, function() if t.Parent then t:Destroy() end end)
end

return M
]=]

local bm = Instance.new("ModuleScript"); bm.Name = "BuildCardSync"; bm.Source = syncSrc; bm.Parent = mods
print("[f17_hub 06] Installed honest empty-build ActiveBuildCard & BuildCardSync.")
