-- 03b_creator_rules_bridge.luau
-- Idempotent chunk: installs GridironUIModules.CreatorRules (client adapter to ReplicatedStorage.Config.BuilderRules).

local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local old = mods:FindFirstChild("CreatorRules"); if old then old:Destroy() end

local src = [=[
local RS = game:GetService("ReplicatedStorage")
local D = require(script.Parent:WaitForChild("CreatorData"))
local M = {}

local function cfgMod(name: string): any
	local cfg = RS:FindFirstChild("Config")
	local m = cfg and cfg:FindFirstChild(name)
	if m and m:IsA("ModuleScript") then local ok, r = pcall(require, m); if ok then return r end end
	return nil
end

function M.rules() return cfgMod("BuilderRules") end
function M.positions() return cfgMod("Positions") end

function M.wingspanRange(posId: string, h: number): { min: number, max: number, default: number }
	local BR = M.rules()
	if BR and BR.GetWingspanRange then
		local ok, r = pcall(BR.GetWingspanRange, posId, h)
		if ok and type(r) == "table" then
			return { min = tonumber(r.min or r[1]) or (h - 3), max = tonumber(r.max or r[2]) or (h + 7), default = tonumber(r.default or r[3]) or (h + 2) }
		end
	end
	return { min = h - 3, max = h + 7, default = h + 2 }
end

function M.getCaps(st: any): { [string]: number }
	local BR = M.rules()
	if BR and BR.GetCaps then
		local ok, c = pcall(BR.GetCaps, st.pos.id, st.h, st.w, st.ws, st.bodyType)
		if ok and type(c) == "table" then return c end
	end
	local Pos, out = M.positions(), {}
	for _, cat in ipairs(D.SKILL_CATS) do for _, it in ipairs(cat.items) do out[it.k] = (Pos and Pos.GetCap and Pos.GetCap(st.pos.id, it.k)) or 85 end end
	for _, it in ipairs(D.PHYSICALS) do out[it.k] = (Pos and Pos.GetCap and Pos.GetCap(st.pos.id, it.k)) or 85 end
	return out
end

function M.calcPoints(st: any, caps: { [string]: number }): { spent: number, remaining: number, total: number, potentialOVR: number }
	local BR = M.rules()
	if BR and BR.CalculatePoints then
		local ok, res = pcall(BR.CalculatePoints, st.pos.id, st.stats, caps)
		if ok and type(res) == "table" then return res end
	end
	local spent, total = 0, 1200
	for _, v in pairs(st.stats) do spent += math.max(0, (tonumber(v) or 25) - 25) end
	local rem = math.max(0, total - spent)
	return { spent = spent, remaining = rem, total = total, potentialOVR = math.clamp(25 + math.floor((spent / total) * 74 + 0.5), 25, 99) }
end

function M.calcBadges(st: any, caps: { [string]: number }): { counts: { [string]: number } }
	local BR = M.rules()
	if BR and BR.EvaluatePotentialBadges then
		local ok, res = pcall(BR.EvaluatePotentialBadges, st.pos.id, st.stats, caps)
		if ok and type(res) == "table" and type(res.counts) == "table" then return res end
	end
	return { counts = { Passing = 0, Receiving = 0, ["Ball Carrier"] = 0, Defense = 0, Physicals = 0, Total = 0 } }
end

function M.bindStageVis(cv: Frame)
	local function apply()
		local hide = cv.Visible
		local stg = workspace:FindFirstChild("GridironShowcaseStage")
		local rig = stg and stg:FindFirstChild("ShowcaseRig")
		if rig then
			for _, d in ipairs(rig:GetDescendants()) do
				if d:IsA("BasePart") then d.LocalTransparencyModifier = hide and 1 or 0
				elseif d:IsA("BillboardGui") or d:IsA("SurfaceGui") or d:IsA("Light") then d.Enabled = not hide end
			end
		end
		if hide then
			local views = cv.Parent
			local root = views and views.Parent
			local nav = root and root:FindFirstChild("NavBar")
			if nav then
				for _, b in ipairs(nav:GetChildren()) do
					if b:IsA("TextButton") and string.sub(b.Name, 1, 4) == "Tab_" then
						local on = (b.Name == "Tab_MYPLAYER")
						b.BackgroundColor3 = Color3.fromHex(on and "#FFFFFF" or "#0E1420")
						b.BackgroundTransparency = on and 0 or 0.14
						b.TextColor3 = Color3.fromHex(on and "#090D16" or "#CBD5E1")
					end
				end
			end
		end
	end
	cv:GetPropertyChangedSignal("Visible"):Connect(apply)
	local stg = workspace:FindFirstChild("GridironShowcaseStage")
	if stg then stg.DescendantAdded:Connect(function() if cv.Visible then task.defer(apply) end end) end
	workspace.ChildAdded:Connect(function(ch) if ch.Name == "GridironShowcaseStage" then task.defer(apply) end end)
	apply()
	return apply
end

return M
]=]

local m = Instance.new("ModuleScript"); m.Name = "CreatorRules"; m.Source = src; m.Parent = mods
print("[f17_screens 03b] OK")
