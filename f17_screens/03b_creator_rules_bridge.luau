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
	if BR and BR.GetWingspanRange then local ok, r = pcall(BR.GetWingspanRange, posId, h); if ok and type(r) == "table" then return r end end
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

return M
]=]

local m = Instance.new("ModuleScript"); m.Name = "CreatorRules"; m.Source = src; m.Parent = mods
print("[f17_screens 03b] OK")
