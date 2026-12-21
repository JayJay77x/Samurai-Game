-- Edit mode: install GridironUIModules.CreatorRules.
local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local src = [=[
local RS = game:GetService("ReplicatedStorage")
local M = {}

local function cfgMod(name: string): any
	local cfg = RS:FindFirstChild("Config")
	local m = cfg and cfg:FindFirstChild(name)
	if m and m:IsA("ModuleScript") then local ok, r = pcall(require, m); if ok then return r end end
	return nil
end

function M.rules()
	local cfg = RS:FindFirstChild("Config")
	for _,name in ipairs({"Positions","BadgeConfig","BuilderConfig"}) do
		assert(cfg and cfg:FindFirstChild(name),"Missing "..name)
	end
	return assert(cfgMod("BuilderRules"),"Missing builder rules")
end
function M.badges() return cfgMod("BadgeConfig") end
function M.positions() return cfgMod("Positions") end

function M.readRatings(raw)
	local aliases = cfgMod("BuilderConfig").Aliases or {}
	local meta = M.positions().AttributeMeta
	local ratings = {}
	for key,v in pairs(raw) do
		local canonical = meta[key] and key or aliases[key]
		local value = tonumber(v)
		if canonical and value then
			ratings[canonical] = math.max(ratings[canonical] or 0,math.round(value))
		end
	end
	return ratings
end

function M.wingspanRange(posId,h)
	local r = M.rules().GetWingspanRange(posId,h)
	return {min=r.min or r[1],max=r.max or r[2],default=r.default or r[3]}
end

function M.getCaps(st)
	return M.rules().GetCaps(st.pos.id,st.h,st.w,st.ws,st.bodyType)
end

function M.calcPoints(st,caps)
	local pts = M.rules().CalculatePoints(st.pos.id,st.stats,caps)
	assert(type(pts.spent)=="number" and type(pts.remaining)=="number" and type(pts.total)=="number"
		and type(pts.potentialOVR)=="number","Incomplete point budget")
	return pts
end

function M.calcBadges(st: any, caps: { [string]: number })
	local BR = M.rules()
	if BR and BR.EvaluatePotentialBadges then
		local ok, res = pcall(BR.EvaluatePotentialBadges, st.pos.id, st.stats, caps)
		if ok and type(res) == "table" and type(res.counts) == "table" then return res end
	end
	return { counts = {}, unavailable = true }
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

local m = mods:FindFirstChild("CreatorRules") or Instance.new("ModuleScript")
m.Name = "CreatorRules"
m.Source = src
m.Parent = mods
print("[Gridiron] Installed CreatorRules")
