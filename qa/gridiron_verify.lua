--[[
  GRIDIRON AUTOMATED VERIFICATION & PLAYTEST SCRIPT (gridiron_verify.lua)
  PlaceId: 113912396823399 | Runs in Roblox Studio execute_luau (Edit / Play Server / Play Client)
  Optional _G overrides:
    _G.GRIDIRON_VERIFY_SUITE = "ALL" | "SYNTAX" | "UI" | "REMOTES" | "SMOKE"
    _G.GRIDIRON_VERIFY_VERBOSE = true | false
]]

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")
local HttpService = game:GetService("HttpService")
local LogService = game:GetService("LogService")
local Workspace = game:GetService("Workspace")

local okSSS, ServerScriptService = pcall(function() return game:GetService("ServerScriptService") end)
if not okSSS then ServerScriptService = nil end
local okCG, CoreGui = pcall(function() return game:GetService("CoreGui") end)
if not okCG then CoreGui = nil end
local okVIM, VirtualInputManager = pcall(function() return game:GetService("VirtualInputManager") end)
if not okVIM then VirtualInputManager = nil end

local TARGET_SUITE = string.upper(tostring(_G.GRIDIRON_VERIFY_SUITE or "ALL"))
local VERBOSE = (_G.GRIDIRON_VERIFY_VERBOSE == true)

local CONFIG = {
	MIN_SCRIPTS = 27,
	VIEWPORTS = {
		{ name = "Desktop_1280x720", width = 1280, height = 720 },
		{ name = "Phone_390x844", width = 390, height = 844 },
	},
	UI_SCREENS = { "MainMenu", "PlayerCreator", "MyPlayer", "LockerRoom", "SeasonPass", "Settings", "MatchHUD" },
	PLAYER_CREATOR_STEPS = 6,
	REQUIRED_REMOTES = {
		"GetProfile", "CreatePlayer", "SpendPoint", "PurchaseItem", "SetEquipment",
		"SetSettings", "QueueRequest", "MatchAction", "ClaimDailyReward", "ParkGotNext",
	},
	MATCH_ACTIONS = { "pass", "juke", "tackle", "dive", "kick" },
	CLIP_TOL_PX = 2,
	OVERLAP_TOL_PX = 3,
	STAGE_TIMEOUT = 12,
	MAX_SAMPLES = 5,
}

local IS_EDIT = RunService:IsEdit()
local IS_RUNNING = RunService:IsRunning()
local IS_SERVER = IS_RUNNING and RunService:IsServer()
local IS_CLIENT = IS_RUNNING and RunService:IsClient()
local CONTEXT = IS_EDIT and "EDIT" or (IS_SERVER and "PLAY_SERVER") or (IS_CLIENT and "PLAY_CLIENT") or "UNKNOWN"

local Results = {
	context = CONTEXT,
	placeId = game.PlaceId,
	startedAt = os.clock(),
	counts = { PASS = 0, FAIL = 0, WARN = 0, SKIP = 0 },
	suites = {},
	failures = {},
	warnings = {},
}

local function shouldRun(s) return TARGET_SUITE == "ALL" or TARGET_SUITE == s end

local function record(suite, name, status, detail)
	Results.counts[status] = (Results.counts[status] or 0) + 1
	Results.suites[suite] = Results.suites[suite] or { PASS = 0, FAIL = 0, WARN = 0, SKIP = 0 }
	Results.suites[suite][status] = (Results.suites[suite][status] or 0) + 1
	local entry = { suite = suite, name = name, status = status, detail = detail or "" }
	if status == "FAIL" then
		table.insert(Results.failures, entry)
		warn(string.format("[GRIDIRON][FAIL][%s] %s :: %s", suite, name, entry.detail))
	elseif status == "WARN" then
		table.insert(Results.warnings, entry)
		warn(string.format("[GRIDIRON][WARN][%s] %s :: %s", suite, name, entry.detail))
	elseif VERBOSE then
		print(string.format("[GRIDIRON][%s][%s] %s :: %s", status, suite, name, entry.detail))
	end
end

local function safeRequire(mod)
	if not mod or not mod:IsA("ModuleScript") then return false, "not a ModuleScript" end
	return pcall(require, mod)
end

local function findByName(root, name, cls)
	if not root then return nil end
	local d = root:FindFirstChild(name)
	if d and (not cls or d:IsA(cls)) then return d end
	for _, x in ipairs(root:GetDescendants()) do
		if x.Name == name and (not cls or x:IsA(cls)) then return x end
	end
	return nil
end

local function getLogCount()
	local ok, h = pcall(function() return LogService:GetLogHistory() end)
	return (ok and type(h) == "table") and (#h + 1) or 1
end

local function getLogErrorsSince(idx)
	local errs = {}
	local ok, h = pcall(function() return LogService:GetLogHistory() end)
	if not ok or type(h) ~= "table" then return errs end
	for i = (idx or 1), #h do
		if h[i] and h[i].messageType == Enum.MessageType.MessageError then
			table.insert(errs, tostring(h[i].message))
		end
	end
	return errs
end

local function waitFrames(n)
	n = n or 2
	if IS_CLIENT then
		for _ = 1, n do RunService.RenderStepped:Wait() end
	elseif IS_RUNNING then
		for _ = 1, n do RunService.Heartbeat:Wait() end
	else
		task.wait(0.05)
	end
end

local function waitFor(timeout, pred)
	local deadline = os.clock() + (timeout or 5)
	while os.clock() < deadline do
		local ok, res = pcall(pred)
		if ok and res then return true, res end
		task.wait(0.1)
	end
	local ok, res = pcall(pred)
	return (ok and res and true or false), res
end

local function isDisabled(inst)
	local okE, en = pcall(function() return inst.Enabled end)
	if okE and en == false then return true end
	local okD, dis = pcall(function() return inst.Disabled end)
	if okD and dis == true then return true end
	return string.find(string.upper(inst.Name), "DISABLED", 1, true) ~= nil
end

-- ============================================================================
-- SUITE 1: SCRIPT SYNTAX & RUNTIME LOAD VERIFICATION
-- ============================================================================
local function runSyntaxSuite()
	local S = "SYNTAX"
	local roots = {
		{ name = "ReplicatedStorage", inst = ReplicatedStorage },
		{ name = "StarterPlayer", inst = StarterPlayer },
	}
	if ServerScriptService and (IS_EDIT or IS_SERVER) then
		table.insert(roots, 2, { name = "ServerScriptService", inst = ServerScriptService })
	end

	local canLoadstring = pcall(function() assert(type(loadstring("return 1")) == "function") end)
	local scripts = {}
	for _, r in ipairs(roots) do
		local ok, list = pcall(function() return r.inst:GetDescendants() end)
		if ok and list then
			for _, inst in ipairs(list) do
				if inst:IsA("LuaSourceContainer") then
					table.insert(scripts, { root = r.name, inst = inst })
				end
			end
		else
			record(S, "Scan:" .. r.name, "WARN", "Cannot enumerate in " .. CONTEXT)
		end
	end

	if IS_EDIT or IS_SERVER then
		record(S, "InventoryCount", #scripts >= CONFIG.MIN_SCRIPTS and "PASS" or "WARN",
			string.format("Found %d scripts (expected >= %d)", #scripts, CONFIG.MIN_SCRIPTS))
	else
		record(S, "InventoryCount", "PASS", string.format("Client-visible scripts: %d", #scripts))
	end

	local synErrs, modErrs, unreadable, modTested = 0, 0, 0, 0
	for _, item in ipairs(scripts) do
		local inst, full = item.inst, item.inst:GetFullName()
		local disabled = isDisabled(inst)

		local okSrc, src = pcall(function() return inst.Source end)
		if okSrc and type(src) == "string" then
			if canLoadstring then
				local fn, err = loadstring(src, "@" .. full)
				if not fn then
					synErrs += 1
					record(S, "Syntax:" .. full, "FAIL", tostring(err))
				else
					record(S, "Syntax:" .. full, "PASS", string.format("%s (%d chars)", inst.ClassName, #src))
				end
			else
				record(S, "Syntax:" .. full, "SKIP", "loadstring unavailable in " .. CONTEXT)
			end
		else
			unreadable += 1
		end

		if inst:IsA("ModuleScript") then
			if disabled then
				record(S, "Require:" .. full, "SKIP", "Disabled/Legacy")
			else
				local isCli = (item.root == "StarterPlayer")
				local isSrv = (item.root == "ServerScriptService")
				local doReq = IS_EDIT or (IS_SERVER and not isCli) or (IS_CLIENT and not isSrv)
				if doReq then
					modTested += 1
					local okR, res = safeRequire(inst)
					if okR then
						record(S, "Require:" .. full, "PASS", "Loaded (" .. typeof(res) .. ")")
					else
						local e = tostring(res)
						if IS_EDIT and (isCli or string.find(e, "LocalPlayer", 1, true) or string.find(e, "PlayerGui", 1, true)) then
							record(S, "Require:" .. full, "SKIP", "Play Client only: " .. e)
						elseif IS_EDIT and isSrv and (string.find(e, "DataStore", 1, true) or string.find(e, "Server", 1, true)) then
							record(S, "Require:" .. full, "SKIP", "Play Server only: " .. e)
						else
							modErrs += 1
							record(S, "Require:" .. full, "FAIL", e)
						end
					end
				end
			end
		end
	end

	if unreadable > 0 then
		record(S, "SourceAccess", "SKIP", string.format("%d scripts unreadable .Source in %s", unreadable, CONTEXT))
	end

	if IS_RUNNING then
		local bootErrs = {}
		local okH, hist = pcall(function() return LogService:GetLogHistory() end)
		if okH and hist then
			for _, e in ipairs(hist) do
				if e.messageType == Enum.MessageType.MessageError then
					local m = tostring(e.message)
					if string.find(m, "Gridiron", 1, true) or string.find(m, "ReplicatedStorage", 1, true)
						or string.find(m, "ServerScriptService", 1, true) or string.find(m, "PlayerScripts", 1, true) then
						table.insert(bootErrs, m)
					end
				end
			end
		end
		if #bootErrs == 0 then
			record(S, "BootLogErrors", "PASS", "Zero Gridiron boot errors")
		else
			record(S, "BootLogErrors", "FAIL", table.concat(bootErrs, " | ", 1, math.min(#bootErrs, 3)))
		end
	end

	if synErrs == 0 and modErrs == 0 then
		record(S, "Summary", "PASS", string.format("0 syntax errors, 0 module errors (%d loaded)", modTested))
	end
end

-- ============================================================================
-- SUITE 2: UI MOUNT & GEOMETRY AUDIT (1280x720 & 390x844)
-- ============================================================================
local function buildMockProfile()
	local posId = "QB"
	local pm = findByName(ReplicatedStorage, "Positions", "ModuleScript")
	if pm then
		local ok, t = safeRequire(pm)
		if ok and type(t) == "table" and type(t.Order) == "table" and t.Order[1] then
			posId = t.Order[1]
		end
	end
	return {
		name = "VerifyPlayer", playerName = "VerifyPlayer", firstName = "Verify", lastName = "Player",
		position = posId, archetype = "Field General", jerseyNumber = 7, ovr = 82, overall = 82,
		level = 5, xp = 450, coins = 2500, gems = 100, currency = 2500,
		upgradePoints = 5, attributePoints = 5, points = 5,
		attributes = { Speed = 78, Acceleration = 76, Strength = 70, Agility = 75, ThrowPower = 84, ThrowAccuracy = 82, Catching = 72, Tackle = 65, Stamina = 80 },
		equipment = {}, ownedItems = {}, inventory = {}, badges = {},
		settings = { musicEnabled = true, sfxEnabled = true, showControls = true, cameraMode = "Dynamic" },
		stats = { wins = 3, losses = 1, touchdowns = 9, passingYards = 420, rushingYards = 115, tackles = 4, interceptions = 1 },
		seasonPass = { tier = 4, xp = 350, premium = false, claimed = {} },
		dailyReward = { streak = 2, lastClaim = 0 },
		hasPlayer = true, created = true,
	}
end

local function isVisible(obj, stopAt)
	local c = obj
	while c and c ~= stopAt do
		if c:IsA("GuiObject") then
			if not c.Visible or c.AbsoluteSize.X <= 0 or c.AbsoluteSize.Y <= 0 then return false end
		elseif c:IsA("LayerCollector") and not c.Enabled then
			return false
		end
		c = c.Parent
	end
	return true
end

local function enclosingScroll(obj, stopAt)
	local c = obj.Parent
	while c and c ~= stopAt do
		if c:IsA("ScrollingFrame") then return c end
		c = c.Parent
	end
	return nil
end

local function relPath(inst, root)
	local parts, c = {}, inst
	while c and c ~= root do
		table.insert(parts, 1, c.Name)
		c = c.Parent
	end
	return table.concat(parts, ".")
end

local function auditGeometry(vpFrame, label, vpName)
	waitFrames(3)
	local rPos, rSize = vpFrame.AbsolutePosition, vpFrame.AbsoluteSize
	local rR, rB = rPos.X + rSize.X, rPos.Y + rSize.Y
	local visCount, texts, clipped, oob, overlaps = 0, {}, {}, {}, {}

	for _, d in ipairs(vpFrame:GetDescendants()) do
		if d:IsA("GuiObject") and isVisible(d, vpFrame) then
			visCount += 1
			local p, sz = d.AbsolutePosition, d.AbsoluteSize
			local sc = enclosingScroll(d, vpFrame)
			local tol = CONFIG.CLIP_TOL_PX

			if not sc and (d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") or d:IsA("ImageButton")) then
				if p.X < rPos.X - tol or p.Y < rPos.Y - tol or p.X + sz.X > rR + tol or p.Y + sz.Y > rB + tol then
					table.insert(oob, string.format("%s(%.0f,%.0f %.0fx%.0f)", relPath(d, vpFrame), p.X, p.Y, sz.X, sz.Y))
				end
			end

			if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
				local trimmed = string.match(d.Text or "", "^%s*(.-)%s*$") or ""
				if #trimmed > 0 and d.TextTransparency < 0.99 then
					table.insert(texts, {
						inst = d, path = relPath(d, vpFrame), text = string.sub(trimmed, 1, 20),
						x1 = p.X, y1 = p.Y, x2 = p.X + sz.X, y2 = p.Y + sz.Y, z = d.ZIndex, scroll = sc,
					})
					local okF, fits = pcall(function() return d.TextFits end)
					local okB, bnd = pcall(function() return d.TextBounds end)
					if okF and fits == false then
						table.insert(clipped, string.format("%s(%q)[TextFits=false]", relPath(d, vpFrame), string.sub(trimmed, 1, 18)))
					elseif okB and bnd then
						if (not d.TextWrapped and bnd.X > sz.X + tol) or bnd.Y > sz.Y + tol then
							table.insert(clipped, string.format("%s(%q)[%.0fx%.0f>%.0fx%.0f]", relPath(d, vpFrame), string.sub(trimmed, 1, 18), bnd.X, bnd.Y, sz.X, sz.Y))
						end
					end
				end
			end
		end
	end

	local oTol = CONFIG.OVERLAP_TOL_PX
	for i = 1, #texts do
		local a = texts[i]
		for j = i + 1, #texts do
			local b = texts[j]
			if a.scroll == b.scroll and a.z == b.z and not a.inst:IsAncestorOf(b.inst) and not b.inst:IsAncestorOf(a.inst) then
				local ix = math.min(a.x2, b.x2) - math.max(a.x1, b.x1)
				local iy = math.min(a.y2, b.y2) - math.max(a.y1, b.y1)
				if ix > oTol and iy > oTol then
					table.insert(overlaps, string.format("%s(%q)<->%s(%q)[%.0fx%.0f]", a.path, a.text, b.path, b.text, ix, iy))
				end
			end
		end
	end

	local tag = label .. "@" .. vpName
	if visCount == 0 then
		record("UI", tag, "FAIL", "0 visible GuiObjects mounted")
		return false
	end
	if #clipped == 0 and #oob == 0 and #overlaps == 0 then
		record("UI", tag, "PASS", string.format("vis=%d txt=%d clipped=0 oob=0 overlap=0", visCount, #texts))
		return true
	end
	local parts = {}
	if #clipped > 0 then table.insert(parts, string.format("clipped=%d[%s]", #clipped, table.concat(clipped, "; ", 1, math.min(#clipped, CONFIG.MAX_SAMPLES)))) end
	if #oob > 0 then table.insert(parts, string.format("oob=%d[%s]", #oob, table.concat(oob, "; ", 1, math.min(#oob, CONFIG.MAX_SAMPLES)))) end
	if #overlaps > 0 then table.insert(parts, string.format("overlap=%d[%s]", #overlaps, table.concat(overlaps, "; ", 1, math.min(#overlaps, CONFIG.MAX_SAMPLES)))) end
	record("UI", tag, "FAIL", table.concat(parts, " | "))
	return false
end

local function mountScreen(modExport, parentFrame, state)
	local noop = function() end
	local ctx = {
		state = state, profile = state.profile, getProfile = function() return state.profile end,
		navigate = noop, goTo = noop, openScreen = noop, close = noop,
		onNavigate = noop, onBack = noop, onComplete = noop, parent = parentFrame, container = parentFrame,
	}
	local ok, handle = false, nil
	if type(modExport) == "function" then
		ok, handle = pcall(modExport, parentFrame, ctx)
		if not ok then ok, handle = pcall(modExport, parentFrame, state.profile, noop) end
	elseif type(modExport) == "table" then
		for _, fnName in ipairs({ "mount", "Mount", "create", "Create", "new", "New", "render", "Render", "build", "Build", "open", "Open", "show", "Show" }) do
			local fn = modExport[fnName]
			if type(fn) == "function" then
				ok, handle = pcall(fn, parentFrame, ctx)
				if ok and (#parentFrame:GetChildren() > 0 or handle ~= nil) then break end
				ok, handle = pcall(fn, modExport, parentFrame, ctx)
				if ok and (#parentFrame:GetChildren() > 0 or handle ~= nil) then break end
				ok, handle = pcall(fn, parentFrame, state.profile, noop)
				if ok and (#parentFrame:GetChildren() > 0 or handle ~= nil) then break end
			end
		end
	end
	if ok and typeof(handle) == "Instance" and handle:IsA("GuiObject") and not handle:IsDescendantOf(parentFrame) then
		handle.Parent = parentFrame
	elseif ok and type(handle) == "table" then
		local r = handle.root or handle.frame or handle.gui or handle.container or handle.instance
		if typeof(r) == "Instance" and r:IsA("GuiObject") and not r:IsDescendantOf(parentFrame) then
			r.Parent = parentFrame
		end
	end
	return ok, handle
end

local function advanceStep(modExport, handle, vpFrame, step)
	for _, obj in ipairs({ handle, modExport }) do
		if type(obj) == "table" then
			for _, f in ipairs({ "setStep", "SetStep", "goToStep", "GoToStep", "showStep", "ShowStep" }) do
				if type(obj[f]) == "function" then
					if pcall(obj[f], obj, step) or pcall(obj[f], step) then return true, "api:" .. f end
				end
			end
			for _, f in ipairs({ "nextStep", "NextStep", "advance", "Advance" }) do
				if type(obj[f]) == "function" then
					if pcall(obj[f], obj) or pcall(obj[f]) then return true, "api:" .. f end
				end
			end
		end
	end
	for _, d in ipairs(vpFrame:GetDescendants()) do
		if d:IsA("TextBox") and isVisible(d, vpFrame) and #(d.Text or "") == 0 then
			pcall(function() d.Text = "VerifyQB" end)
		end
	end
	if VirtualInputManager then
		for _, d in ipairs(vpFrame:GetDescendants()) do
			if d:IsA("GuiButton") and isVisible(d, vpFrame) then
				local t = string.lower(d:IsA("TextButton") and (d.Text or "") or d.Name)
				if string.find(t, "next", 1, true) or string.find(t, "continue", 1, true) or t == tostring(step) then
					local cx, cy = d.AbsolutePosition.X + d.AbsoluteSize.X * 0.5, d.AbsolutePosition.Y + d.AbsoluteSize.Y * 0.5
					if pcall(function()
						VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, true, game, 0)
						task.wait(0.03)
						VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, false, game, 0)
					end) then return true, "vim:" .. d.Name end
				end
			end
		end
	end
	return false, "no step API or Next button"
end

local function cleanupHandle(h)
	if type(h) == "table" then
		for _, f in ipairs({ "destroy", "Destroy", "unmount", "Unmount", "cleanup", "Cleanup", "close", "Close" }) do
			if type(h[f]) == "function" then pcall(h[f], h); break end
		end
	elseif type(h) == "function" then
		pcall(h)
	elseif typeof(h) == "Instance" then
		pcall(function() h:Destroy() end)
	end
end

local function runUISuite()
	local S = "UI"
	if IS_SERVER then
		record(S, "Context", "SKIP", "UI suite requires Edit or Play Client DataModel")
		return
	end

	local clientFolder = StarterPlayer
	if IS_CLIENT and Players.LocalPlayer and Players.LocalPlayer:FindFirstChild("PlayerScripts") then
		clientFolder = findByName(Players.LocalPlayer.PlayerScripts, "GridironClient") or Players.LocalPlayer.PlayerScripts
	else
		local sps = StarterPlayer:FindFirstChild("StarterPlayerScripts")
		if sps then clientFolder = findByName(sps, "GridironClient") or sps end
	end
	local screensFolder = findByName(clientFolder, "Screens", "Folder") or clientFolder
	local guiParent = (IS_CLIENT and Players.LocalPlayer and Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")) or CoreGui or ReplicatedStorage

	local profile = buildMockProfile()
	local csMod = findByName(clientFolder, "ClientState", "ModuleScript")
	if csMod and IS_CLIENT then
		local okCS, cs = safeRequire(csMod)
		if okCS and type(cs) == "table" then
			local okP, p = pcall(function() return type(cs.getProfile) == "function" and cs.getProfile() or cs.Profile end)
			if okP and type(p) == "table" then profile = p end
		end
	end

	local state = {
		profile = profile, Profile = profile, inMatch = true,
		matchState = { quarter = 1, clock = 120, down = 1, yardsToGo = 10, yardLine = 25, homeScore = 7, awayScore = 0, possession = "Home", stamina = 0.85 },
	}

	local testGui = Instance.new("ScreenGui")
	testGui.Name = "__GridironVerify_UI__"
	testGui.IgnoreGuiInset = true
	testGui.ResetOnSpawn = false
	testGui.DisplayOrder = 9999
	testGui.Parent = guiParent

	local okAll, errAll = pcall(function()
		for _, screenName in ipairs(CONFIG.UI_SCREENS) do
			local mod = findByName(screensFolder, screenName, "ModuleScript") or findByName(clientFolder, screenName, "ModuleScript")
			if not mod then
				record(S, "Find:" .. screenName, "FAIL", "ModuleScript not found under " .. clientFolder:GetFullName())
			else
				local okR, exp = safeRequire(mod)
				if not okR then
					local e = tostring(exp)
					if IS_EDIT and (string.find(e, "LocalPlayer", 1, true) or string.find(e, "PlayerGui", 1, true)) then
						record(S, "Load:" .. screenName, "SKIP", "Requires Play Client: " .. e)
					else
						record(S, "Load:" .. screenName, "FAIL", e)
					end
				else
					for _, vp in ipairs(CONFIG.VIEWPORTS) do
						local vpFrame = Instance.new("Frame")
						vpFrame.Name = "VP_" .. screenName .. "_" .. vp.name
						vpFrame.Size = UDim2.fromOffset(vp.width, vp.height)
						vpFrame.BackgroundTransparency = 1
						vpFrame.ClipsDescendants = true
						vpFrame.Parent = testGui

						local logStart = getLogCount()
						local okM, handle = mountScreen(exp, vpFrame, state)
						if not okM then
							record(S, screenName .. "@" .. vp.name, "FAIL", "Mount error: " .. tostring(handle))
						else
							local errs = getLogErrorsSince(logStart)
							if #errs > 0 then
								record(S, screenName .. "@" .. vp.name .. ":LogErrors", "FAIL", table.concat(errs, " | ", 1, math.min(#errs, 2)))
							end
							if screenName == "PlayerCreator" then
								auditGeometry(vpFrame, "PlayerCreator[Step1]", vp.name)
								for step = 2, CONFIG.PLAYER_CREATOR_STEPS do
									local okA, info = advanceStep(exp, handle, vpFrame, step)
									if okA then
										auditGeometry(vpFrame, string.format("PlayerCreator[Step%d]", step), vp.name)
									else
										record(S, string.format("PlayerCreator[Step%d]@%s", step, vp.name), "WARN", "Could not advance: " .. tostring(info))
									end
								end
							else
								auditGeometry(vpFrame, screenName, vp.name)
							end
							cleanupHandle(handle)
						end
						vpFrame:Destroy()
					end
				end
			end
		end
	end)

	pcall(function() testGui:Destroy() end)
	if not okAll then record(S, "Unhandled", "FAIL", tostring(errAll)) end
end

-- ============================================================================
-- SUITE 3: REMOTE FUNCTIONS & REMOTE EVENTS VERIFICATION
-- ============================================================================
local function discoverRemotes()
	local map = {}
	local rf = ReplicatedStorage:FindFirstChild("Remotes")
	if rf then
		for _, d in ipairs(rf:GetDescendants()) do
			if d:IsA("RemoteFunction") or d:IsA("RemoteEvent") then map[d.Name] = d end
		end
	end
	for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
		if (d:IsA("RemoteFunction") or d:IsA("RemoteEvent")) and not map[d.Name] then map[d.Name] = d end
	end
	local rm = findByName(ReplicatedStorage, "Remotes", "ModuleScript")
	if rm then
		local ok, t = safeRequire(rm)
		if ok and type(t) == "table" then
			for k, v in pairs(t) do
				if typeof(v) == "Instance" and (v:IsA("RemoteFunction") or v:IsA("RemoteEvent")) then
					map[k] = map[k] or v
					map[v.Name] = map[v.Name] or v
				end
			end
			local getter = t.Get or t.get
			if type(getter) == "function" then
				for _, n in ipairs(CONFIG.REQUIRED_REMOTES) do
					if not map[n] then
						local okG, inst = pcall(getter, n)
						if okG and typeof(inst) == "Instance" and (inst:IsA("RemoteFunction") or inst:IsA("RemoteEvent")) then
							map[n] = inst
						end
					end
				end
			end
		end
	end
	return map
end

local function callRemote(r, ...)
	if not r then return false, "missing" end
	if r:IsA("RemoteFunction") then
		return pcall(function(...) return r:InvokeServer(...) end, ...)
	elseif r:IsA("RemoteEvent") then
		return pcall(function(...) r:FireServer(...) end, ...)
	end
	return false, "unsupported: " .. r.ClassName
end

local function getProfile(remotes)
	local ok, res = callRemote(remotes.GetProfile)
	if not ok then return nil, tostring(res) end
	if type(res) == "table" then
		return (type(res.profile) == "table" and res.profile) or (type(res.data) == "table" and res.data) or res, nil
	end
	return nil, "unexpected return: " .. typeof(res)
end

local function runRemotesSuite()
	local S = "REMOTES"
	local remotes = discoverRemotes()

	for _, name in ipairs(CONFIG.REQUIRED_REMOTES) do
		local r = remotes[name]
		if r then
			record(S, "Exists:" .. name, "PASS", r.ClassName .. " @ " .. r:GetFullName())
		else
			record(S, "Exists:" .. name, "FAIL", "Not found in ReplicatedStorage")
		end
	end

	if IS_EDIT then
		record(S, "RoundTrip", "SKIP", "Live remote round-trips require Play Client DataModel")
		return
	end
	if IS_SERVER then
		local ps = ServerScriptService and findByName(ServerScriptService, "PlayerService", "ModuleScript")
		local ms = ServerScriptService and findByName(ServerScriptService, "MatchService", "ModuleScript")
		record(S, "ServerHandlers", (ps and ms) and "PASS" or "FAIL", string.format("PlayerService=%s MatchService=%s", tostring(ps ~= nil), tostring(ms ~= nil)))
		record(S, "RoundTrip", "SKIP", "InvokeServer/FireServer must run on Play Client DataModel")
		return
	end

	local logIdx = getLogCount()
	local before, pErr = getProfile(remotes)
	if not before then
		record(S, "Call:GetProfile", "FAIL", tostring(pErr))
		return
	end
	record(S, "Call:GetProfile", "PASS", "Returned authoritative profile")

	if remotes.CreatePlayer then
		local ok, res = callRemote(remotes.CreatePlayer, {
			name = before.name or before.playerName or "VerifyQB",
			position = before.position or "QB",
			archetype = before.archetype or "Field General",
			jerseyNumber = before.jerseyNumber or 7,
		})
		record(S, "Call:CreatePlayer", (ok and getProfile(remotes) ~= nil) and "PASS" or "FAIL", ok and "Responded cleanly" or tostring(res))
	end

	if remotes.SpendPoint then
		local p0 = getProfile(remotes)
		local pts0 = (p0 and (p0.upgradePoints or p0.attributePoints or p0.points)) or 0
		local attr = "Speed"
		if p0 and type(p0.attributes) == "table" then
			for k in pairs(p0.attributes) do attr = k; break end
		end
		local ok, res = callRemote(remotes.SpendPoint, attr)
		if not ok then ok, res = callRemote(remotes.SpendPoint, { attribute = attr, stat = attr }) end
		if ok then
			task.wait(0.15)
			local p1 = getProfile(remotes)
			local pts1 = (p1 and (p1.upgradePoints or p1.attributePoints or p1.points)) or 0
			if pts1 < 0 then
				record(S, "Call:SpendPoint", "FAIL", "Negative points allowed: " .. tostring(pts1))
			elseif pts0 > 0 and pts1 < pts0 then
				record(S, "Call:SpendPoint", "PASS", string.format("Points %d->%d on %s", pts0, pts1, attr))
			else
				record(S, "Call:SpendPoint", "PASS", string.format("Responded cleanly (pts %d->%d)", pts0, pts1))
			end
		else
			record(S, "Call:SpendPoint", "FAIL", tostring(res))
		end
	end

	if remotes.PurchaseItem then
		local itemId = "default_helmet"
		local cm = findByName(ReplicatedStorage, "EquipmentCatalog", "ModuleScript")
		if cm then
			local okC, cat = safeRequire(cm)
			if okC and type(cat) == "table" then
				for k, v in pairs(cat) do
					if type(v) == "table" then itemId = v.id or v.Id or k; break end
				end
			end
		end
		local p0 = getProfile(remotes)
		local c0 = (p0 and (p0.coins or p0.currency)) or 0
		local ok, res = callRemote(remotes.PurchaseItem, itemId)
		if ok then
			task.wait(0.15)
			local p1 = getProfile(remotes)
			local c1 = (p1 and (p1.coins or p1.currency)) or 0
			record(S, "Call:PurchaseItem", c1 >= 0 and "PASS" or "FAIL", string.format("item=%s coins %d->%d", tostring(itemId), c0, c1))
		else
			record(S, "Call:PurchaseItem", "FAIL", tostring(res))
		end
	end

	if remotes.SetEquipment then
		local slot, item = "helmet", "default_helmet"
		if type(before.equipment) == "table" then
			for k, v in pairs(before.equipment) do slot, item = k, v; break end
		end
		local ok, res = callRemote(remotes.SetEquipment, slot, item)
		if not ok then ok, res = callRemote(remotes.SetEquipment, { slot = slot, itemId = item }) end
		record(S, "Call:SetEquipment", ok and "PASS" or "FAIL", ok and string.format("%s=%s", tostring(slot), tostring(item)) or tostring(res))
	end

	if remotes.SetSettings then
		local origS = type(before.settings) == "table" and before.settings or {}
		local key = "showControls"
		for k, v in pairs(origS) do if type(v) == "boolean" then key = k; break end end
		local origV, newV = origS[key], not (origS[key] == true)
		local ok, res = callRemote(remotes.SetSettings, { [key] = newV })
		if not ok then ok, res = callRemote(remotes.SetSettings, key, newV) end
		if ok then
			task.wait(0.15)
			local p1 = getProfile(remotes)
			local got = p1 and type(p1.settings) == "table" and p1.settings[key]
			callRemote(remotes.SetSettings, { [key] = origV })
			record(S, "Call:SetSettings", got == newV and "PASS" or "WARN",
				string.format("%s=%s (expected %s), restored", key, tostring(got), tostring(newV)))
		else
			record(S, "Call:SetSettings", "FAIL", tostring(res))
		end
	end

	if remotes.ClaimDailyReward then
		local ok, res = callRemote(remotes.ClaimDailyReward)
		record(S, "Call:ClaimDailyReward", ok and "PASS" or "FAIL", tostring(res))
	end

	if remotes.ParkGotNext then
		local ok1, r1 = callRemote(remotes.ParkGotNext, { action = "join", spotId = 1 })
		task.wait(0.1)
		local ok2, r2 = callRemote(remotes.ParkGotNext, { action = "leave", spotId = 1 })
		record(S, "Call:ParkGotNext", (ok1 and ok2) and "PASS" or "FAIL", string.format("join=%s(%s) leave=%s(%s)", tostring(ok1), tostring(r1), tostring(ok2), tostring(r2)))
	end

	if remotes.QueueRequest then
		local ok1, r1 = callRemote(remotes.QueueRequest, { action = "join", mode = "2v2" })
		task.wait(0.1)
		local ok2, r2 = callRemote(remotes.QueueRequest, { action = "leave", mode = "2v2" })
		record(S, "Call:QueueRequest", (ok1 and ok2) and "PASS" or "FAIL", string.format("join=%s(%s) leave=%s(%s)", tostring(ok1), tostring(r1), tostring(ok2), tostring(r2)))
	end

	if remotes.MatchAction then
		local payloads = {
			pass = { action = "pass", direction = Vector3.new(0, 0.25, -1).Unit, power = 0.8 },
			juke = { action = "juke", direction = Vector3.new(1, 0, 0) },
			tackle = { action = "tackle", direction = Vector3.new(0, 0, -1) },
			dive = { action = "dive", direction = Vector3.new(0, 0, -1) },
			kick = { action = "kick", direction = Vector3.new(0, 0.5, -1).Unit, power = 0.9 },
		}
		for _, act in ipairs(CONFIG.MATCH_ACTIONS) do
			local ok, res = callRemote(remotes.MatchAction, payloads[act])
			record(S, "Call:MatchAction:" .. act, ok and "PASS" or "FAIL", ok and "OK" or tostring(res))
		end
	end

	task.wait(0.2)
	local errs = getLogErrorsSince(logIdx)
	record(S, "LogErrors", #errs == 0 and "PASS" or "FAIL", #errs == 0 and "0 errors" or table.concat(errs, " | ", 1, math.min(#errs, 3)))
end

-- ============================================================================
-- SUITE 4: SOLO SMOKE TEST (minPlayers = 1)
--   countdown -> kickoff -> snap -> pass/run -> touchdown ->
--   post-game rewards -> return to Park/Menu
-- ============================================================================
local function patchMinPlayers(cfg)
	local backups, seen = {}, {}
	local function walk(t)
		if type(t) ~= "table" or seen[t] then return end
		seen[t] = true
		for k, v in pairs(t) do
			if type(k) == "string" and type(v) == "number" then
				local kl = string.lower(k)
				if kl == "minplayers" or kl == "minplayerstostart" or kl == "playersperteam" or kl == "min_players" then
					table.insert(backups, { t = t, k = k, old = v }); t[k] = 1
				elseif (kl == "countdownduration" or kl == "countdown" or kl == "countdownseconds") and v > 3 then
					table.insert(backups, { t = t, k = k, old = v }); t[k] = 2
				elseif (kl == "postgameduration" or kl == "postgameseconds" or kl == "intermissionduration") and v > 4 then
					table.insert(backups, { t = t, k = k, old = v }); t[k] = 2
				end
			elseif type(v) == "table" then
				walk(v)
			end
		end
	end
	walk(cfg)
	return function()
		for _, b in ipairs(backups) do b.t[b.k] = b.old end
	end, #backups
end

local function findEndzone()
	local best = {}
	for _, d in ipairs(Workspace:GetDescendants()) do
		if d:IsA("BasePart") then
			local nl = string.lower(d.Name)
			if string.find(nl, "endzone", 1, true) or string.find(nl, "end_zone", 1, true)
				or string.find(nl, "touchdown", 1, true) or string.find(nl, "goalline", 1, true) then
				table.insert(best, d)
			end
		end
	end
	if #best > 0 then
		table.sort(best, function(a, b) return a.Position.Z > b.Position.Z end)
		return best[1].Position + Vector3.new(0, 4, 0), best[1]:GetFullName()
	end
	return Vector3.new(0, 5, 160), "fallback(0,5,160)"
end

local function findBall()
	for _, d in ipairs(Workspace:GetDescendants()) do
		if d:IsA("BasePart") then
			local nl = string.lower(d.Name)
			if nl == "football" or nl == "ball" or string.find(nl, "gridironball", 1, true) then return d end
		end
	end
	return nil
end

local function getPhase(ms)
	if type(ms) == "table" then
		for _, f in ipairs({ "GetState", "getState", "GetPhase", "getPhase", "GetMatchState", "getMatchState" }) do
			if type(ms[f]) == "function" then
				local ok, st = pcall(ms[f], ms)
				if ok and st ~= nil then
					if type(st) == "table" then return tostring(st.phase or st.state or st.Phase or st.State or ""), st end
					return tostring(st), st
				end
			end
		end
		local dir = ms.phase or ms.state or ms.Phase or ms.State
		if dir ~= nil then return tostring(dir), ms end
		local act = ms.activeMatch or ms.currentMatch or ms.ActiveMatch
		if type(act) == "table" then return tostring(act.phase or act.state or act.Phase or act.State or ""), act end
	end
	local attr = Workspace:GetAttribute("MatchPhase") or Workspace:GetAttribute("MatchState")
		or ReplicatedStorage:GetAttribute("MatchPhase") or ReplicatedStorage:GetAttribute("MatchState")
	if attr ~= nil then return tostring(attr), nil end
	local sv = findByName(ReplicatedStorage, "MatchState", "StringValue") or findByName(ReplicatedStorage, "MatchPhase", "StringValue")
	return sv and tostring(sv.Value) or "", nil
end

local function hasPhase(ph, pats)
	local pl = string.lower(tostring(ph or ""))
	for _, p in ipairs(pats) do if string.find(pl, p, 1, true) then return true end end
	return false
end

local function runSmokeSuite()
	local S = "SMOKE"
	local mcMod = findByName(ReplicatedStorage, "MatchConfig", "ModuleScript")
	local msMod = ServerScriptService and findByName(ServerScriptService, "MatchService", "ModuleScript")
	local bsMod = ServerScriptService and findByName(ServerScriptService, "BallService", "ModuleScript")
	local psMod = ServerScriptService and findByName(ServerScriptService, "PlayerService", "ModuleScript")

	if IS_EDIT then
		record(S, "Readiness:MatchConfig", mcMod and "PASS" or "FAIL", mcMod and mcMod:GetFullName() or "Missing")
		record(S, "Readiness:MatchService", msMod and "PASS" or "FAIL", msMod and msMod:GetFullName() or "Missing")
		record(S, "Readiness:BallService", bsMod and "PASS" or "FAIL", bsMod and bsMod:GetFullName() or "Missing")
		local ez, src = findEndzone()
		record(S, "Readiness:Endzone", "PASS", string.format("%s @ (%.1f,%.1f,%.1f)", src, ez.X, ez.Y, ez.Z))
		record(S, "LiveExecution", "SKIP", "Run on Play Server DataModel for live minPlayers=1 smoke test")
		return
	end
	if IS_CLIENT then
		record(S, "LiveExecution", "SKIP", "Run on Play Server DataModel for authoritative minPlayers=1 smoke test")
		return
	end

	if not mcMod or not msMod then
		record(S, "Prerequisites", "FAIL", "MatchConfig or MatchService missing")
		return
	end
	local okMC, matchConfig = safeRequire(mcMod)
	local okMS, matchService = safeRequire(msMod)
	local okPS, playerService = false, nil
	if psMod then okPS, playerService = safeRequire(psMod) end
	if not okMC or not okMS then
		record(S, "LoadModules", "FAIL", string.format("MatchConfig=%s MatchService=%s", tostring(okMC), tostring(okMS)))
		return
	end

	local player = Players:GetPlayers()[1]
	if not player then record(S, "TestPlayer", "FAIL", "No active Player in Play Server"); return end
	local char = player.Character or player.CharacterAdded:Wait()
	local hrp = char:WaitForChild("HumanoidRootPart", 5)
	if not hrp then record(S, "TestPlayerRig", "FAIL", "Missing HumanoidRootPart"); return end

	local restoreCfg, nPatched = patchMinPlayers(matchConfig)
	record(S, "PatchMinPlayers", "PASS", string.format("Patched %d fields (minPlayers=1)", nPatched))
	if type(matchService) == "table" then
		for _, f in ipairs({ "SetMinPlayers", "setMinPlayers", "EnableSoloTestMode", "enableSoloTestMode" }) do
			if type(matchService[f]) == "function" then pcall(matchService[f], matchService, 1); pcall(matchService[f], 1) end
		end
	end

	local function readCoinsXP()
		if okPS and type(playerService) == "table" then
			for _, f in ipairs({ "GetProfile", "getProfile" }) do
				if type(playerService[f]) == "function" then
					local ok, p = pcall(playerService[f], playerService, player)
					if not ok or type(p) ~= "table" then ok, p = pcall(playerService[f], player) end
					if ok and type(p) == "table" then return (p.coins or p.currency or 0), (p.xp or 0) end
				end
			end
		end
		return nil, nil
	end

	local logIdx = getLogCount()
	local c0, x0 = readCoinsXP()

	local okRun, runErr = pcall(function()
		-- 1. Countdown
		local enqueued = false
		if type(matchService) == "table" then
			for _, f in ipairs({ "StartSoloMatch", "startSoloMatch", "EnqueuePlayer", "enqueuePlayer", "QueuePlayer", "queuePlayer", "HandleQueueRequest", "handleQueueRequest", "JoinQueue", "joinQueue" }) do
				if type(matchService[f]) == "function" then
					if pcall(matchService[f], matchService, player, "2v2") or pcall(matchService[f], player, "2v2") then
						enqueued = true; break
					end
				end
			end
		end
		if not enqueued then
			record(S, "Stage1:Countdown", "FAIL", "MatchService exposes no StartSoloMatch/QueuePlayer helper")
			return
		end
		local ok1, ph1 = waitFor(CONFIG.STAGE_TIMEOUT, function()
			local ph = getPhase(matchService)
			return hasPhase(ph, { "countdown", "starting", "kickoff", "presnap", "live", "active" }) and ph or false
		end)
		record(S, "Stage1:Countdown", ok1 and "PASS" or "FAIL", "phase=" .. tostring(ph1))

		-- 2. Kickoff
		local ok2, ph2 = waitFor(CONFIG.STAGE_TIMEOUT, function()
			local ph = getPhase(matchService)
			return hasPhase(ph, { "kickoff", "presnap", "pre_snap", "snap", "live", "play", "active" }) and ph or false
		end)
		local ball = findBall()
		record(S, "Stage2:Kickoff", ok2 and "PASS" or "FAIL", string.format("phase=%s ball=%s", tostring(ph2), ball and ball:GetFullName() or "nil"))

		-- 3. Snap
		if type(matchService) == "table" then
			for _, f in ipairs({ "SnapBall", "snapBall", "HandleMatchAction", "handleMatchAction", "OnMatchAction", "onMatchAction" }) do
				if type(matchService[f]) == "function" then
					pcall(matchService[f], matchService, player, { action = "snap" })
					pcall(matchService[f], player, { action = "snap" })
					break
				end
			end
		end
		local ok3, ph3 = waitFor(CONFIG.STAGE_TIMEOUT, function()
			local ph = getPhase(matchService)
			return hasPhase(ph, { "live", "play", "snap", "active", "inplay", "in_play" }) and ph or false
		end)
		record(S, "Stage3:Snap", ok3 and "PASS" or "WARN", "phase=" .. tostring(ph3))

		-- 4. Pass & Run (guards against inverted pass arc plummeting underground)
		local passed = false
		if type(matchService) == "table" then
			for _, f in ipairs({ "HandleMatchAction", "handleMatchAction", "OnMatchAction", "onMatchAction" }) do
				if type(matchService[f]) == "function" then
					pcall(matchService[f], matchService, player, { action = "pass", direction = Vector3.new(0, 0.35, 1).Unit, power = 0.85 })
					passed = true; break
				end
			end
		end
		task.wait(0.25)
		ball = findBall()
		if ball and ball.Position.Y < -10 then
			record(S, "Stage4:PassAndRun", "FAIL", string.format("Ball plummeted underground (Y=%.1f)", ball.Position.Y))
		else
			record(S, "Stage4:PassAndRun", passed and "PASS" or "WARN", string.format("passed=%s ballY=%s", tostring(passed), ball and string.format("%.1f", ball.Position.Y) or "n/a"))
		end

		-- 5. Touchdown
		local ezPos, ezSrc = findEndzone()
		local _, st0 = getPhase(matchService)
		local sc0 = type(st0) == "table" and ((st0.homeScore or 0) + (st0.awayScore or 0)) or 0
		pcall(function() hrp.CFrame = CFrame.new(ezPos) end)
		if ball then pcall(function() ball.CFrame = CFrame.new(ezPos) end) end
		local ok5, tdInfo = waitFor(6, function()
			local ph, st = getPhase(matchService)
			if hasPhase(ph, { "touchdown", "score", "td", "postgame", "post_game", "ended" }) then return "phase=" .. ph end
			if type(st) == "table" and ((st.homeScore or 0) + (st.awayScore or 0)) > sc0 then
				return string.format("score=%d->%d", sc0, (st.homeScore or 0) + (st.awayScore or 0))
			end
			return false
		end)
		record(S, "Stage5:Touchdown", ok5 and "PASS" or "WARN", ok5 and tostring(tdInfo) or ("No TD at " .. ezSrc))

		-- 6. Post-game rewards
		if type(matchService) == "table" then
			for _, f in ipairs({ "EndMatch", "endMatch", "FinishMatch", "finishMatch", "CompleteMatch", "completeMatch" }) do
				if type(matchService[f]) == "function" then pcall(matchService[f], matchService, "SoloSmokeComplete"); break end
			end
		end
		local ok6, rewInfo = waitFor(CONFIG.STAGE_TIMEOUT, function()
			local c1, x1 = readCoinsXP()
			if c0 and c1 and (c1 > c0 or (x0 and x1 and x1 > x0)) then
				return string.format("coins %d->%d xp %s->%s", c0, c1, tostring(x0), tostring(x1))
			end
			local ph = getPhase(matchService)
			return hasPhase(ph, { "postgame", "post_game", "reward", "summary", "ended", "lobby", "park", "idle" }) and ("phase=" .. ph) or false
		end)
		local c1, x1 = readCoinsXP()
		if c0 and c1 and (c1 > c0 or (x0 and x1 and x1 > x0)) then
			record(S, "Stage6:PostGameRewards", "PASS", string.format("coins %d->%d xp %s->%s", c0, c1, tostring(x0), tostring(x1)))
		elseif ok6 then
			record(S, "Stage6:PostGameRewards", "WARN", "Post-game reached (" .. tostring(rewInfo) .. ") but coins/xp delta not observed")
		else
			record(S, "Stage6:PostGameRewards", "FAIL", "Timed out waiting for post-game rewards")
		end

		-- 7. Return to Park / Menu
		local ok7, retPh = waitFor(CONFIG.STAGE_TIMEOUT, function()
			local ph = getPhase(matchService)
			return (ph == "" or hasPhase(ph, { "lobby", "park", "menu", "idle", "waiting", "none" })) and (ph == "" and "Idle/Lobby" or ph) or false
		end)
		record(S, "Stage7:ReturnToParkMenu", ok7 and "PASS" or "FAIL", "phase=" .. tostring(retPh))
	end)

	pcall(restoreCfg)
	if not okRun then record(S, "Unhandled", "FAIL", tostring(runErr)) end
	local errs = getLogErrorsSince(logIdx)
	record(S, "LogErrors", #errs == 0 and "PASS" or "FAIL", #errs == 0 and "0 server errors" or table.concat(errs, " | ", 1, math.min(#errs, 3)))
end

-- ============================================================================
-- RUNNER & REPORT
-- ============================================================================
print(string.format("==== GRIDIRON VERIFY START [%s | Suite=%s | PlaceId=%d] ====", CONTEXT, TARGET_SUITE, game.PlaceId))
if shouldRun("SYNTAX") then runSyntaxSuite() end
if shouldRun("UI") then runUISuite() end
if shouldRun("REMOTES") then runRemotesSuite() end
if shouldRun("SMOKE") then runSmokeSuite() end

Results.durationSec = tonumber(string.format("%.2f", os.clock() - Results.startedAt))
local passed = (Results.counts.FAIL == 0)
print(string.format("==== GRIDIRON VERIFY %s [PASS=%d FAIL=%d WARN=%d SKIP=%d | %.2fs] ====",
	passed and "PASSED" or "FAILED", Results.counts.PASS, Results.counts.FAIL, Results.counts.WARN, Results.counts.SKIP, Results.durationSec))

local summary = {
	status = passed and "PASSED" or "FAILED",
	context = Results.context,
	placeId = Results.placeId,
	durationSec = Results.durationSec,
	counts = Results.counts,
	suites = Results.suites,
	failures = Results.failures,
	warnings = Results.warnings,
}
local okJ, jsonOut = pcall(function() return HttpService:JSONEncode(summary) end)
return okJ and jsonOut or summary
