-- 17_matchmaking_logic.luau
-- Edit-mode idempotent chunk: installs GridironUIModules.MatchmakingLogic
-- (PlayNowRequest, GetMatchModes, MatchModeConfig, QueueForMatch, LeaveQueue, GetQueueStatus, MatchmakingStateChanged).

local StarterGui = game:GetService("StarterGui")
local mods = StarterGui:WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local old = mods:FindFirstChild("MatchmakingLogic")
if old then old:Destroy() end

local src = [=[
local M = {}

function M.mount(ctx: { playView: Frame, queueBanner: Frame, Remotes: any, toast: (string, string?) -> (), setMenuOpen: (boolean) -> () })
	local pv, qb, Remotes, toast = ctx.playView, ctx.queueBanner, ctx.Remotes, ctx.toast
	local qp = pv:WaitForChild("QueuePanel")
	local qState = qp:WaitForChild("QueueState") :: TextLabel
	local qInfo = qp:WaitForChild("QueueInfo") :: TextLabel
	local qLeave = qp:WaitForChild("LeaveBtn") :: TextButton

	local function setQueueUI(inQ: boolean, txt: string?)
		qb.Visible = inQ
		qLeave.Visible = inQ
		if inQ then
			local t = txt or "SEARCHING FOR MATCH..."
			;(qb:WaitForChild("StatusText") :: TextLabel).Text = t
			qState.Text = "<i>IN QUEUE</i>"
			qInfo.Text = t
		else
			qState.Text = "<i>READY TO PLAY</i>"
			qInfo.Text = "Select any mode to enter the Park or queue live matchmaking."
		end
	end

	for _, mId in ipairs({ "Park", "QuickMatch", "MainMatch", "Ranked" }) do
		local card = pv:WaitForChild("ModeGrid"):FindFirstChild("Mode_" .. mId)
		local btn = card and card:FindFirstChild("QueueBtn")
		if btn and btn:IsA("TextButton") then
			btn.MouseButton1Click:Connect(function()
				if mId == "Park" then
					Remotes.playNow("Park")
					ctx.setMenuOpen(false)
					toast("Entering The Park — press M for Hub.", "#22C55E")
				else
					Remotes.queueForMatch(mId)
					setQueueUI(true, "QUEUED · " .. string.upper(mId))
					toast("Queued for " .. mId .. "!", "#22C55E")
				end
			end)
		end
	end

	local function leaveQ()
		Remotes.leaveQueue()
		setQueueUI(false)
		toast("Left queue.", "#94A3B8")
	end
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
		if okQ and type(qs) == "table" and qs.inQueue then
			setQueueUI(true, tostring(qs.mode or "SEARCHING"))
		end
	end)
end

return M
]=]

local m = Instance.new("ModuleScript"); m.Name = "MatchmakingLogic"; m.Source = src; m.Parent = mods
print("[GridironUI 17] Installed MatchmakingLogic.")
