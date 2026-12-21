-- 16_rep_and_modals.luau
-- Edit-mode idempotent chunk: installs GridironUIModules.RepAndModals (RedeemCode, ClaimDailyReward,
-- RepConfig, RepUpdated, GetRepProfile, and Settings toggles).

local StarterGui = game:GetService("StarterGui")
local mods = StarterGui:WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local old = mods:FindFirstChild("RepAndModals")
if old then old:Destroy() end

local src = [=[
local M = {}

local function commas(n: number): string
	local s = tostring(math.floor(tonumber(n) or 0))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	return (out:sub(1, 1) == ",") and out:sub(2) or out
end

function M.mount(ctx: { gui: ScreenGui, Remotes: any, toast: (string, string?) -> () })
	local gui, Remotes, toast = ctx.gui, ctx.Remotes, ctx.toast
	local root = gui:WaitForChild("Root")
	local views = root:WaitForChild("Views")
	local rc = root:WaitForChild("Header"):WaitForChild("RightCluster")
	local bottom = root:WaitForChild("BottomBar")
	local seasonView = views:WaitForChild("SeasonView")
	local settingsView = views:WaitForChild("SettingsView")
	local parkHud = gui:WaitForChild("ParkHUD")
	local modals = gui:WaitForChild("Modals")

	local cm, dm = modals:WaitForChild("CodesModal"), modals:WaitForChild("DailyModal")
	local function closeModals() modals.Visible = false; cm.Visible = false; dm.Visible = false end

	;(bottom:WaitForChild("CodesBtn") :: TextButton).MouseButton1Click:Connect(function() modals.Visible = true; cm.Visible = true; dm.Visible = false end)
	;(bottom:WaitForChild("DailyRewardsBtn") :: TextButton).MouseButton1Click:Connect(function() modals.Visible = true; dm.Visible = true; cm.Visible = false end)
	;(bottom:WaitForChild("UpdateLogsBtn") :: TextButton).MouseButton1Click:Connect(function() toast("Gridiron UI Rebuild: Live stadium turf, 6-step Creator & live remotes!", "#3B82F6") end)
	;(cm:WaitForChild("CloseBtn") :: TextButton).MouseButton1Click:Connect(closeModals)
	;(dm:WaitForChild("CloseBtn") :: TextButton).MouseButton1Click:Connect(closeModals)

	;(cm:WaitForChild("RedeemBtn") :: TextButton).MouseButton1Click:Connect(function()
		local box = cm:WaitForChild("CodeInput") :: TextBox
		local code = string.gsub(box.Text, "%s+", "")
		if #code == 0 then toast("Enter a code first.", "#F59E0B"); return end
		local ok, res = Remotes.redeemCode(code)
		local msg = (type(res) == "table" and (res.message or res.Message)) or (type(res) == "string" and res) or (ok and "Code redeemed!" or "Invalid code")
		toast(tostring(msg), ok and "#22C55E" or "#F43F5E")
		box.Text = ""
	end)

	;(dm:WaitForChild("ClaimBtn") :: TextButton).MouseButton1Click:Connect(function()
		local ok, res = Remotes.claimDailyReward()
		local msg = (type(res) == "table" and (res.message or res.Message)) or (type(res) == "string" and res) or (ok and "Daily reward claimed!" or "Already claimed today")
		;(dm:WaitForChild("DailyStatus") :: TextLabel).Text = tostring(msg)
		toast(tostring(msg), ok and "#22C55E" or "#FACC15")
	end)

	for _, r in ipairs(settingsView:WaitForChild("SettingsCard"):GetChildren()) do
		if r:IsA("Frame") then
			local tb = r:FindFirstChild("ToggleBtn")
			if tb and tb:IsA("TextButton") then
				tb.MouseButton1Click:Connect(function()
					local on = (tb.Text ~= "ON")
					tb.Text = on and "ON" or "OFF"
					tb.BackgroundColor3 = on and Color3.fromHex("#22C55E") or Color3.fromHex("#334155")
					tb.TextColor3 = on and Color3.fromHex("#052E16") or Color3.fromHex("#CBD5E1")
					if r.Name == "Opt_ShowFieldsHUD" then parkHud:WaitForChild("FieldsPanel").Visible = on end
				end)
			end
		end
	end

	local profChip = rc:WaitForChild("ProfileChip")
	local function applyRep(d: any)
		if type(d) ~= "table" then return end
		local rep = tonumber(d.rep or d.Rep or d.REP or 0) or 0
		local tier = tostring(d.tier or d.Tier or d.rank or "ROOKIE")
		local wins = tonumber(d.wins or d.Wins or 0) or 0
		local coins = tonumber(d.coins or d.Coins)
		if coins then (rc:WaitForChild("CoinsPill"):WaitForChild("Value") :: TextLabel).Text = commas(coins) end
		;(rc:WaitForChild("RepPill"):WaitForChild("Value") :: TextLabel).Text = commas(rep)
		;(profChip:WaitForChild("RepMeta") :: TextLabel).Text = string.upper(tier) .. " · " .. commas(rep) .. " REP"
		;(parkHud:WaitForChild("MyProfileCard"):WaitForChild("StatsLabel") :: TextLabel).Text = string.upper(tier) .. " · " .. commas(rep) .. " REP"
		;(seasonView:WaitForChild("RepHero"):WaitForChild("TierTitle") :: TextLabel).Text = "<i>" .. string.upper(tier) .. "</i>"
		;(seasonView:WaitForChild("RepHero"):WaitForChild("RepCount") :: TextLabel).Text = commas(rep) .. " REP · " .. tostring(wins) .. " WINS"
	end

	Remotes.onRepUpdated(applyRep)
	task.spawn(function()
		local okR, rp = Remotes.getRepProfile()
		if okR then applyRep(rp) end
		local _ = Remotes.getRepConfig()
	end)
end

return M
]=]

local m = Instance.new("ModuleScript"); m.Name = "RepAndModals"; m.Source = src; m.Parent = mods
print("[GridironUI 16] Installed RepAndModals.")
