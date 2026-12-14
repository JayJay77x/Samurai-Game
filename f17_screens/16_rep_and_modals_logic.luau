-- 16_rep_and_modals_logic.luau
-- Idempotent chunk: installs GridironUIModules.RepAndModals.

local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local old = mods:FindFirstChild("RepAndModals"); if old then old:Destroy() end

local src = [=[
local Players, SS = game:GetService("Players"), game:GetService("SoundService")
local H, US = Color3.fromHex, UDim2.fromScale
local M = {}

local function commas(n: number): string
	local out = tostring(math.floor(tonumber(n) or 0)):reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (out:sub(1, 1) == ",") and out:sub(2) or out
end

local function updateRecord(w: number, l: number, menuOpen: boolean)
	local lp = Players.LocalPlayer
	local head = lp and lp.Character and lp.Character:FindFirstChild("Head")
	if not (head and head:IsA("BasePart")) then return end
	local bb = head:FindFirstChild("GridironRecordBillboard") :: BillboardGui?
	if not bb then
		bb = Instance.new("BillboardGui"); bb.Name = "GridironRecordBillboard"; bb.Size = UDim2.fromOffset(96, 26); bb.StudsOffset = Vector3.new(0, 2.55, 0); bb.MaxDistance = 85; bb.Parent = head
		local bg = Instance.new("Frame"); bg.Name = "Pill"; bg.Size = US(1, 1); bg.BackgroundColor3 = H("#090D16"); bg.BackgroundTransparency = 0.25; bg.Parent = bb
		Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 13)
		local st = Instance.new("UIStroke"); st.Name = "Ring"; st.Thickness = 1.4; st.Parent = bg
		local lb = Instance.new("TextLabel"); lb.Name = "RecText"; lb.Size = US(1, 1); lb.BackgroundTransparency = 1; lb.Font = Enum.Font.GothamBlack; lb.TextSize = 13; lb.Parent = bg
	end
	bb.Enabled = not menuOpen
	local pill = bb:FindFirstChild("Pill")
	local lb, ring = pill and pill:FindFirstChild("RecText") :: TextLabel?, pill and pill:FindFirstChild("Ring") :: UIStroke?
	local col = (w > l) and H("#22C55E") or ((l > w) and H("#EF4444") or H("#F8FAFC"))
	if lb then lb.Text = w .. "-" .. l; lb.TextColor3 = col end
	if ring then ring.Color = col end
end

function M.mount(ctx: { gui: ScreenGui, Remotes: any, toast: (string, string?) -> () })
	local gui, Remotes, toast = ctx.gui, ctx.Remotes, ctx.toast
	local W = function(p: Instance, n: string) return p:WaitForChild(n) end
	local root = W(gui, "Root") :: Frame
	local views, rc, bot = W(root, "Views"), W(W(root, "Header"), "RightCluster"), W(root, "BottomBar")
	local seasonV, setV, parkHud, modals = W(views, "SeasonView"), W(views, "SettingsView"), W(gui, "ParkHUD"), W(gui, "Modals")
	local cm, dm, um = W(modals, "CodesModal"), W(modals, "DailyModal"), modals:FindFirstChild("UpdateLogsModal")

	local function closeAll() modals.Visible = false; cm.Visible = false; dm.Visible = false; if um then um.Visible = false end end
	local function openM(t: Instance?) if not t then return end; closeAll(); modals.Visible = true; (t :: GuiObject).Visible = true end
	local function clk(p: Instance, n: string, f: () -> ()) local b = p:FindFirstChild(n); if b and b:IsA("TextButton") then b.MouseButton1Click:Connect(f) end end

	clk(bot, "CodesBtn", function() openM(cm) end); clk(bot, "DailyRewardsBtn", function() openM(dm) end)
	clk(bot, "UpdateLogsBtn", function() if um then openM(um) else toast("Gridiron Season 01 UI live!", "#3B82F6") end end)
	clk(cm, "CloseBtn", closeAll); clk(dm, "CloseBtn", closeAll); if um then clk(um, "CloseBtn", closeAll) end

	clk(cm, "RedeemBtn", function()
		local box = W(cm, "CodeInput") :: TextBox
		local code = string.gsub(box.Text, "%s+", ""); if #code == 0 then toast("Enter a code first.", "#F59E0B"); return end
		local ok, res = Remotes.redeemCode(code)
		toast(tostring((type(res) == "table" and (res.message or res.Message)) or (type(res) == "string" and res) or (ok and "Code redeemed!" or "Invalid code")), ok and "#22C55E" or "#F43F5E")
		box.Text = ""
	end)
	clk(dm, "ClaimBtn", function()
		local ok, res = Remotes.claimDailyReward()
		local msg = tostring((type(res) == "table" and (res.message or res.Message)) or (type(res) == "string" and res) or (ok and "Claimed!" or "Already claimed"))
		;(W(dm, "DailyStatus") :: TextLabel).Text = msg; toast(msg, ok and "#22C55E" or "#FACC15")
	end)

	local defs = { Opt_ShowFieldsHUD = true, Opt_StadiumAudio = true, Opt_AutoRotateStage = false, Opt_LowLatencyUI = false }
	local function setT(r: Frame, on: boolean)
		local tb = r:FindFirstChild("ToggleBtn") :: TextButton?; if not tb then return end
		tb.Text = on and "ON" or "OFF"; tb.BackgroundColor3 = H(on and "#22C55E" or "#334155"); tb.TextColor3 = H(on and "#052E16" or "#CBD5E1")
		if r.Name == "Opt_ShowFieldsHUD" then local fp = parkHud:FindFirstChild("FieldsPanel"); if fp and fp:IsA("GuiObject") then fp.Visible = on end
		elseif r.Name == "Opt_StadiumAudio" then for _, s in ipairs(SS:GetDescendants()) do if s:IsA("Sound") then s.Volume = on and (tonumber(s:GetAttribute("OrigVol")) or 0.5) or 0 end end
		elseif r.Name == "Opt_AutoRotateStage" then gui:SetAttribute("AutoRotateStage", on)
		elseif r.Name == "Opt_LowLatencyUI" then gui:SetAttribute("LowLatencyUI", on) end
	end

	local sCard = W(setV, "SettingsCard")
	for _, r in ipairs(sCard:GetChildren()) do if r:IsA("Frame") then clk(r, "ToggleBtn", function() setT(r, (r:FindFirstChild("ToggleBtn") :: TextButton).Text ~= "ON") end) end end
	local cCard = setV:FindFirstChild("ControlsCard")
	if cCard then clk(cCard, "ResetDefaultsBtn", function() for _, r in ipairs(sCard:GetChildren()) do if r:IsA("Frame") and defs[r.Name] ~= nil then setT(r, defs[r.Name]) end end; toast("Settings reset.", "#3B82F6") end) end

	local curW, curL, profChip = 0, 0, W(rc, "ProfileChip")
	local function applyRep(d: any)
		if type(d) ~= "table" then return end
		local rep, tier = tonumber(d.rep or d.Rep or d.REP or 0) or 0, tostring(d.tier or d.Tier or d.rank or "ROOKIE")
		local tNum = tonumber(d.tierNumber or d.level) or math.clamp(math.floor(rep / 250) + 1, 1, 50)
		local w, l = tonumber(d.wins or d.Wins or 0) or 0, tonumber(d.losses or d.Losses or 0) or 0; curW, curL = w, l
		local coins = tonumber(d.coins or d.Coins); if coins then (W(W(rc,"CoinsPill"),"Value")::TextLabel).Text = commas(coins) end
		;(W(W(rc,"RepPill"),"Value")::TextLabel).Text = commas(rep)
		;(W(profChip,"RepMeta")::TextLabel).Text = string.upper(tier).." · "..commas(rep).." REP"
		local mp = W(parkHud,"MyProfileCard"); (W(mp,"StatsLabel")::TextLabel).Text = string.upper(tier).." · "..commas(rep).." REP"
		local rec = mp:FindFirstChild("RecordLabel") :: TextLabel?; if rec then rec.Text = string.format("%d-%d · %d%%",w,l,(w+l>0) and math.floor((w/(w+l))*100) or 0) end
		local hero = W(seasonV,"RepHero")
		;(W(hero,"TierTitle")::TextLabel).Text = "<i>"..string.upper(tier).." · TIER "..tNum.."</i>"
		;(W(hero,"RepCount")::TextLabel).Text = commas(rep).." REP · "..w.."W-"..l.."L"
		;(W(W(hero,"ProgressBg"),"ProgressFill")::Frame).Size = UDim2.new(math.clamp((rep%250)/250,0.06,1),0,1,0)
		for _, tc in ipairs(W(seasonV,"TierList"):GetChildren()) do
			local pill = tc:IsA("Frame") and tc:FindFirstChild("UnlockPill") :: TextLabel? or nil
			if pill then local u = tNum >= (tonumber(tc:GetAttribute("MinTier")) or 99); pill.Text = u and "UNLOCKED" or "LOCKED"; pill.BackgroundColor3 = H(u and "#0F2D1E" or "#151D2E"); pill.TextColor3 = H(u and "#22C55E" or "#94A3B8") end
		end
		updateRecord(w, l, root.Visible)
	end

	root:GetPropertyChangedSignal("Visible"):Connect(function() updateRecord(curW, curL, root.Visible) end)
	if Players.LocalPlayer then Players.LocalPlayer.CharacterAdded:Connect(function() task.delay(0.5, function() updateRecord(curW, curL, root.Visible) end) end) end
	Remotes.onRepUpdated(applyRep)
	task.spawn(function() local okR, rp = Remotes.getRepProfile(); if okR then applyRep(rp) else updateRecord(0, 0, root.Visible) end; local _ = Remotes.getRepConfig() end)
end

return M
]=]

local m = Instance.new("ModuleScript"); m.Name = "RepAndModals"; m.Source = src; m.Parent = mods
print("[f17_screens 16] OK")
