-- Edit mode: install GridironUIModules.CreatorSpend.
local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local src = [=[
local R = require(script.Parent:WaitForChild("CreatorRules"))
local UI = require(script.Parent:WaitForChild("CreatorUI"))
local M = {}

-- Keep the user's requested ratings separate from a temporary, tighter cap.
function M.normalize(st,positions,rules,caps)
	st.minimum = rules.MIN_ATTR
	for key in pairs(positions.AttributeMeta) do
		st.stats[key] = math.clamp(st.ratings[key] or st.minimum,st.minimum,caps[key])
	end
end

function M.valid(pts)
	return pts.remaining >= 0 and pts.spent <= pts.total
end

function M.canAdd(st,caps,key)
	if st.stats[key]>=caps[key] then return false end
	local trial = table.clone(st)
	trial.stats = table.clone(st.stats)
	trial.stats[key] += 1
	local ok,pts = pcall(R.calcPoints,trial,caps)
	return ok and M.valid(pts),pts
end

function M.step(st, caps, key, delta)
	if delta ~= 1 and delta ~= -1 then return false end
	local old = st.stats[key]
	local new = math.clamp(old + delta, st.minimum, caps[key])
	if new == old then return false end
	local valid,pts
	if delta>0 then
		valid,pts = M.canAdd(st,caps,key)
		if not valid then return false end
	end
	st.stats[key],st.ratings[key] = new,new
	return true,pts
end

-- Use the positions' actual OVR weights, including specializations within Defense.
function M.auto(st, caps)
	local positions = R.positions().Definitions
	local primary = positions[st.pos.id].weights
	local secondary = st.secondary and positions[st.secondary].weights or {}
	local eligible = {}
	for _, cat in ipairs(UI.categories) do
		for _, it in ipairs(cat.items) do
			local weight = 1 + 10*(primary[it.k] or 0) + 5*(secondary[it.k] or 0)
			table.insert(eligible, {key = it.k, weight = weight})
		end
	end
	local pts = R.calcPoints(st, caps)
	if not M.valid(pts) then return end
	while #eligible > 0 and pts.remaining > 0 do
		local best, score = 1, -1
		for i, it in ipairs(eligible) do
			local cap = caps[it.key]
			local rank = (cap - st.stats[it.key]) * it.weight
			if rank > score then best, score = i, rank end
		end
		local key = eligible[best].key
		local added,nextPoints = M.step(st,caps,key,1)
		if not added then
			table.remove(eligible, best)
		else
			pts = nextPoints
		end
	end
end

return M
]=]

local m = mods:FindFirstChild("CreatorSpend") or Instance.new("ModuleScript")
m.Name = "CreatorSpend"
m.Source = src
m.Parent = mods
print("[Gridiron] Installed CreatorSpend")
