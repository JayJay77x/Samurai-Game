-- 09_matchmaking_logic.luau
-- Edit-mode idempotent chunk: upgrades GridironUIModules.MatchmakingLogic
-- (mounts ScreenIcons on PlayView mode cards, wires existing matchmaking remotes,
-- checks server HasGridironBuild attribute & listens to BuildGateRejected).

local StarterGui = game:GetService("StarterGui")
local mods = StarterGui:WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local old = mods:FindFirstChild("MatchmakingLogic")
if old then old:Destroy() end

local src = [=[
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Icons = require(script.Parent:WaitForChild("ScreenIcons"))
local M = {}

function M.mount(ctx: { playView: Frame, queueBanner: Frame, Remotes: any, toast: (string, string?) -> (), setMenuOpen: (boolean) -> () })
	local pv, qb, Remotes, toast = ctx.playView, ctx.queueBanner, ctx.Remotes, ctx.toast
	local gui = pv:FindFirstAncestorOfClass("ScreenGui")
	local lp = Players.LocalPlayer
	local qp = pv:WaitForChild("RightCol"):WaitForChild("QueuePanel")
	local qState = qp:WaitForChild("QueueState") :: TextLabel
	local qInfo = qp:WaitForChild("QueueInfo") :: TextLabel
	local qTimer = qp:WaitForChild("QueueTimer") :: TextLabel
	local qLeave = qp:WaitForChild("LeaveBtn") :: TextButton

	local inQueue, qSec = false, 0
	local function setQueueUI(active: boolean, txt: string?)
		inQueue = active
		qb.Visible = active; qLeave.Visible = active
		if active then
			qSec = 0
			local t = txt or "SEARCHING FOR MATCH..."
			;(qb:WaitForChild("StatusText") :: TextLabel).Text = t
			qState.Text = "<i>IN QUEUE</i>"; qInfo.Text = t; qTimer.Text = "00:00"
		else
			qState.Text = "<i>READY TO PLAY</i>"; qTimer.Text = ""
			qInfo.Text = "Select any mode on the left to enter The Park or queue live server matchmaking."
		end
	end

	task.spawn(function()
		while pv.Parent do
			task.wait(1)
			if inQueue then
				qSec += 1
				qTimer.Text = string.format("%02d:%02d", math.floor(qSec / 60), qSec % 60)
			end
		end
	end)

	local function routeToCreator(reason: string?)
		toast(reason or "Create your MyPlayer build first before entering a mode!", "#FACC15")
		local root = gui and gui:FindFirstChild("Root")
		local views = root and root:FindFirstChild("Views")
		if views then
			for _, v in ipairs(views:GetChildren()) do
				if v:IsA("Frame") then v.Visible = (v.Name == "CreatorView") end
			end
		end
		local hdr = root and root:FindFirstChild("Header")
		if hdr then
			local pt, ps = hdr:FindFirstChild("PageTitle"), hdr:FindFirstChild("PageSubtitle")
			if pt and pt:IsA("TextLabel") then pt.Text = "<i>MYPLAYER BUILDER</i>" end
			if ps and ps:IsA("TextLabel") then ps.Text = "6 quick steps. Build your 99-potential athlete before hitting the turf." end
		end
		local bot = root and root:FindFirstChild("BottomBar")
		local bb = bot and bot:FindFirstChild("BackBtn")
		if bb and bb:IsA("GuiObject") then bb.Visible = true end
	end

	local function checkBuildGate(): boolean
		if lp and lp:GetAttribute("HasGridironBuild") ~= true then
			routeToCreator("Create a build in MYPLAYER first to play!")
			return true
		end
		return false
	end

	local gateEv = ReplicatedStorage:FindFirstChild("BuildGateRejected")
	if gateEv and gateEv:IsA("RemoteEvent") then
		gateEv.OnClientEvent:Connect(function(msg)
			setQueueUI(false)
			ctx.setMenuOpen(true)
			local txt = (type(msg) == "table" and type(msg.message) == "string" and msg.message) or (type(msg) == "string" and msg) or "Create your MyPlayer build first!"
			routeToCreator(txt)
		end)
	end

	for _, mId in ipairs({ "Park", "QuickMatch", "MainMatch", "Ranked" }) do
		local card = pv:WaitForChild("ModeGrid"):FindFirstChild("Mode_" .. mId)
		local slot = card and card:FindFirstChild("IconSlot")
		if slot then
			Icons.build(slot, tostring(slot:GetAttribute("IconKind") or mId), tostring(slot:GetAttribute("AccentHex") or "#22C55E"), 36)
		end
		local btn = card and card:FindFirstChild("QueueBtn")
		if btn and btn:IsA("TextButton") then
			btn.MouseButton1Click:Connect(function()
				if checkBuildGate() then return end
				if mId == "Park" then
					Remotes.playNow("Park"); ctx.setMenuOpen(false); toast("Entering The Park — press M for Hub.", "#22C55E")
				else
					Remotes.queueForMatch(mId); setQueueUI(true, "QUEUED · " .. string.upper(mId)); toast("Queued for " .. mId .. "!", "#22C55E")
				end
			end)
		end
	end

	local function leaveQ() Remotes.leaveQueue(); setQueueUI(false); toast("Left queue.", "#94A3B8") end
	qLeave.MouseButton1Click:Connect(leaveQ)
	;(qb:WaitForChild("LeaveQueueBtn") :: TextButton).MouseButton1Click:Connect(leaveQ)

	Remotes.onMatchmakingStateChanged(function(p)
		if type(p) == "table" then
			local active = (p.inQueue == true) or (p.state == "Queued") or (p.state == "Searching")
			setQueueUI(active, tostring(p.message or p.mode or p.state or "MATCHMAKING"))
			if p.state == "Matched" or p.state == "Teleporting" then ctx.setMenuOpen(false) end
		elseif type(p) == "string" then
			setQueueUI(p ~= "Idle" and p ~= "None", p)
		end
	end)

	task.spawn(function()
		local _ = Remotes.getMatchModes()
		local okQ, qs = Remotes.getQueueStatus()
		if okQ and type(qs) == "table" and qs.inQueue then setQueueUI(true, tostring(qs.mode or "SEARCHING")) end
	end)
end

return M
]=]

local m = Instance.new("ModuleScript"); m.Name = "MatchmakingLogic"; m.Source = src; m.Parent = mods
print("[f17_screens 09] Installed MatchmakingLogic (HasGridironBuild + BuildGateRejected).")
