-- f17_gameplay/01g_builder_rules.luau (<8KB): ReplicatedStorage.Config.BuilderRules.
local RS = game:GetService("ReplicatedStorage")
local cfg = RS:WaitForChild("Config")
local old = cfg:FindFirstChild("BuilderRules"); if old then old:Destroy() end
local mod = Instance.new("ModuleScript"); mod.Name = "BuilderRules"
mod.Source = [=[
local RS = game:GetService("ReplicatedStorage")
local Config = RS:WaitForChild("Config")
local Positions = require(Config:WaitForChild("Positions"))
local BadgeConfig = require(Config:WaitForChild("BadgeConfig"))
local C = require(Config:WaitForChild("BuilderConfig"))
local ProgMod = Config:FindFirstChild("ProgressionConfig")
local Progression = if ProgMod and ProgMod:IsA("ModuleScript") then require(ProgMod) else { StartOVR = 65, MaxOVR = 99 }

local B = {
	MIN_ATTR = C.MIN_ATTR, MAX_ATTR = C.MAX_ATTR,
	TARGET_POTENTIAL_OVR = C.TARGET_POTENTIAL_OVR, BUDGET_RATIO = C.BUDGET_RATIO,
	BODY_TYPES = C.BODY_TYPES, Columns = C.Columns, PhysicalAttrs = C.PhysicalAttrs,
}

local function ci(v, lo, hi) return math.clamp(math.floor((tonumber(v) or lo) + 0.5), lo, hi) end
function B.IsValidBodyType(bt) return type(bt) == "string" and C.BodyMods[bt] ~= nil end
function B.GetBodyModifier(bt) return C.BodyMods[bt] or C.BodyMods.Athletic end

function B.GetWingspanRange(pos, heightInches)
	local phys = Positions.GetPhysical(pos)
	local h = phys and ci(heightInches or phys.height[3], phys.height[1], phys.height[2]) or 72
	return { h - 3, h + 7, h + 2 }
end

function B.GetCaps(pos, heightInches, weightLbs, wingspanInches, bodyType)
	local def, phys = Positions.Definitions[pos], Positions.GetPhysical(pos)
	if not def or not phys then return {} end
	local h, w = ci(heightInches or phys.height[3], phys.height[1], phys.height[2]), ci(weightLbs or phys.weight[3], phys.weight[1], phys.weight[2])
	local wsR = B.GetWingspanRange(pos, h)
	local ws = ci(wingspanInches or wsR[3], wsR[1], wsR[2])
	local dh, dw, dws, bmod, caps = h - phys.height[3], math.floor((w - phys.weight[3]) / 10), ws - wsR[3], B.GetBodyModifier(bodyType), {}
	for attr in pairs(Positions.AttributeMeta) do
		local base, d = math.max(C.MIN_ATTR, Positions.GetCap(pos, attr)), (bmod[attr] or 0)
		if attr == "Speed" or attr == "Acceleration" then d += -dw - math.floor(dh * 0.5)
		elseif attr == "Agility" or attr == "ChangeOfDirection" then d += -dw - dh - math.floor(dws * 0.5)
		elseif attr == "Strength" or attr == "PassBlocking" or attr == "RunBlocking" or attr == "BlockShedding" or attr == "PowerMoves" then d += dw + math.floor(dh * 0.5)
		elseif attr == "BreakTackle" or attr == "HitPower" or attr == "Tackling" then d += dw + math.floor(dws * 0.5)
		elseif attr == "Catching" or attr == "CatchInTraffic" or attr == "Jumping" or attr == "Press" or attr == "ManCoverage" or attr == "ZoneCoverage" then d += math.floor(dws * 0.8) + math.floor(dh * 0.5)
		elseif attr == "ThrowPower" then d += math.floor(dws * 0.5) + math.floor(dw * 0.5) end
		caps[attr] = math.clamp(base + d, def.weights[attr] and 75 or C.MIN_ATTR, C.MAX_ATTR)
	end
	return caps
end

-- Nonlinear cost above 25: 1.0x (26-75), 1.5x (76-85), 2.5x (86-95), 4.0x (96-99); primary x1.5
function B.AttrCost(pos, attr, val)
	local v = ci(val, C.MIN_ATTR, C.MAX_ATTR)
	if v <= C.MIN_ATTR then return 0 end
	local t1 = math.min(v, 75) - 25
	local t2 = math.max(0, math.min(v, 85) - 75)
	local t3 = math.max(0, math.min(v, 95) - 85)
	local t4 = math.max(0, v - 95)
	local def = Positions.Definitions[pos]
	local mult = (def and def.weights[attr]) and 1.5 or 1.0
	return math.floor((t1 * 1.0 + t2 * 1.5 + t3 * 2.5 + t4 * 4.0) * mult + 0.5)
end

function B.GetBudget(pos, caps)
	local maxCost = 0
	for attr, cap in pairs(caps or {}) do maxCost += B.AttrCost(pos, attr, cap) end
	return math.max(100, math.floor(maxCost * C.BUDGET_RATIO + 0.5))
end

function B.CalculatePoints(pos, potAttrs, caps)
	local spent, budget = 0, B.GetBudget(pos, caps)
	if type(potAttrs) == "table" then
		for attr in pairs(Positions.AttributeMeta) do
			spent += B.AttrCost(pos, attr, math.min(tonumber(potAttrs[attr]) or C.MIN_ATTR, (caps and caps[attr]) or C.MAX_ATTR))
		end
	end
	local potOVR = math.clamp(25 + math.floor(74 * math.min(spent / budget, 1) + 0.5), 25, 99)
	return { spent = spent, remaining = budget - spent, total = budget, potentialOVR = potOVR }
end

function B.EvaluatePotentialBadges(pos, potAttrs, caps)
	local counts = { Passing = 0, Receiving = 0, ["Ball Carrier"] = 0, Defense = 0, Physicals = 0, Total = 0 }
	local list, attrs = {}, (type(potAttrs) == "table" and potAttrs or {})
	for id, bd in pairs(BadgeConfig.Definitions) do
		local okPos = not bd.positions
		if bd.positions then for _, p in ipairs(bd.positions) do if p == pos then okPos = true; break end end end
		if okPos then
			local gateOk = true
			if bd.gate then
				for a, m in pairs(bd.gate) do
					local eff = (caps and caps[a]) and math.min(m, caps[a]) or m
					if (tonumber(attrs[a]) or C.MIN_ATTR) < eff then gateOk = false; break end
				end
			end
			local cat = C.BadgeCategory[id] or "Physicals"
			if gateOk then counts[cat] = (counts[cat] or 0) + 1; counts.Total += 1 end
			table.insert(list, { id = id, label = bd.label, category = cat, eligible = gateOk })
		end
	end
	return { counts = counts, eligible = list }
end

function B.MakeStartingAttributes(pos, buildKey, potAttrs)
	local base = Positions.MakeAttributeSet(pos, Progression.StartOVR or 65, buildKey, C.MIN_ATTR, C.MAX_ATTR) or {}
	if type(potAttrs) == "table" then
		for a, v in pairs(base) do
			local c = tonumber(potAttrs[a])
			if c then base[a] = math.clamp(v, C.MIN_ATTR, math.max(C.MIN_ATTR, math.floor(c))) end
		end
	end
	return base
end

function B.ValidateBuild(payload)
	if type(payload) ~= "table" then return false, "InvalidPayload", nil end
	local pos = tostring(payload.Position or payload.position or "")
	if not Positions.IsValid(pos) then return false, "InvalidPosition", nil end
	local def, phys = Positions.Definitions[pos], Positions.GetPhysical(pos)
	local bld = tostring(payload.Build or payload.build or payload.Archetype or payload.archetype or "")
	if not def.builds[bld] then bld = (pos == "QB" and "PocketPasser") or next(def.builds) end
	local h, w = ci(payload.HeightInches or payload.heightInches or phys.height[3], phys.height[1], phys.height[2]), ci(payload.WeightLbs or payload.weightLbs or phys.weight[3], phys.weight[1], phys.weight[2])
	local wsR = B.GetWingspanRange(pos, h)
	local ws = ci(payload.WingspanInches or payload.wingspanInches or wsR[3], wsR[1], wsR[2])
	local bt = tostring(payload.BodyType or payload.bodyType or "Athletic")
	if not B.IsValidBodyType(bt) then return false, "InvalidBodyType", nil end

	local caps, rawPot = B.GetCaps(pos, h, w, ws, bt), (payload.PotentialAttributes or payload.potentialAttributes)
	if type(rawPot) ~= "table" then return false, "PotentialRequired", nil end
	local pot = {}
	for attr in pairs(Positions.AttributeMeta) do pot[attr] = C.MIN_ATTR end
	for k, v in pairs(rawPot) do
		local canon = Positions.AttributeMeta[k] and k or (C.Aliases and C.Aliases[k])
		if canon and Positions.AttributeMeta[canon] then
			local nv = ci(v, C.MIN_ATTR, caps[canon] or C.MAX_ATTR)
			if nv > pot[canon] then pot[canon] = nv end
		end
	end
	local pts = B.CalculatePoints(pos, pot, caps)
	if pts.spent > pts.total then return false, "PointsExceeded", nil end
	if pts.potentialOVR < C.TARGET_POTENTIAL_OVR then return false, "PotentialBelow99", nil end
	return true, nil, {
		Position = pos, Build = bld, HeightInches = h, WeightLbs = w, WingspanInches = ws, BodyType = bt,
		Caps = caps, PotentialAttributes = pot, PotentialOVR = pts.potentialOVR,
		Points = pts, Badges = B.EvaluatePotentialBadges(pos, pot, caps),
	}
end

return B
]=]
mod.Parent = cfg
print("[f17_gameplay 01g] Installed ReplicatedStorage.Config.BuilderRules.")
