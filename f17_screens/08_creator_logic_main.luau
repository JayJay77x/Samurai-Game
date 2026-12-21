-- Edit mode: install GridironUIModules.CreatorLogic.
local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local src = [=[
local RS = game:GetService("ReplicatedStorage")
local function load(name) return require(script.Parent:WaitForChild(name)) end
local D, R, UI = load("CreatorData"), load("CreatorRules"), load("CreatorUI")
local S12, S3, S4 = load("CreatorSteps12"), load("CreatorStep3"), load("CreatorStep4")
local S5, S6 = load("CreatorStep5"), load("CreatorStep6")
local Layout, Spend = load("CreatorLayout"), load("CreatorSpend")
local M = {}

function M.mount(cv, onChange, onDone)
	local hairs = S4.getHairNames()
	local st = {
		step=1, pos=D.POS[1], styleKeys={},
		requested={}, h=nil, w=nil, ws=nil,
		bodyType="Athletic", hand="RIGHT", lookTab="HAIR", skinIdx=4,
		hairIdx=table.find(hairs,"DreadsFreeformLocs") or 1,
		hairColIdx=1, browIdx=1, zoom="FACE", stats={}, ratings={}, saving=false,
	}
	local original = {}
	local body, ft = cv.Body, cv.CreatorFooter
	local host, dc, vp = body.StepHost, body.DetailCard, body.CenterStage.ProfileViewport
	local det = {cat=dc.CategoryTag, tit=dc.DetailTitle, desc=dc.DetailDesc, body=dc.DetailBody}
	local layout, syncStage = Layout.bind(cv), R.bindStageVis(cv)

	local function evaluate()
		local positions,rules = R.positions(),R.rules()
		UI.configure(positions,rules)
		D.resolveStyle(st,positions)
		st.target = rules.TARGET_POTENTIAL_OVR
		S3.normalize(st)
		local caps = R.getCaps(st)
		Spend.normalize(st,positions,rules,caps)
		return caps, R.calcPoints(st,caps), R.calcBadges(st,caps)
	end

	local function rgb(c) return {math.round(c.R*255), math.round(c.G*255), math.round(c.B*255)} end
	local function patch()
		local _, pts, badges = evaluate()
		local skin = D.SKINS[st.skinIdx]
		return {
			ActiveBuild = {
				Position=st.pos.id, Build=st.style.key, HeightInches=st.h, WeightLbs=st.w,
				WingspanInches=st.ws, BodyType=st.bodyType, PotentialAttributes=table.clone(st.stats),
			},
			SkinTone=rgb(skin.c), SkinToneName=skin.n, Hair=hairs[st.hairIdx],
			HairColor=rgb(D.HAIR_COLORS[st.hairColIdx]), pos=st.pos.id, style=st.style.name,
			height=st.h, weight=st.w, ovr=pts.potentialOVR, badgeTotal=badges.counts.Total,
		}
	end
	local function emit()
		local ok,build = pcall(patch)
		if ok then onChange(build) end
	end

	local function look(rig)
		S4.applyLookToModel(rig,D.SKINS[st.skinIdx].c,hairs[st.hairIdx],D.HAIR_COLORS[st.hairColIdx],D.BROWS[st.browIdx].col)
	end
	local frame,rig = load("CreatorPreview").bindPreview(vp,st)
	look(rig)
	local function syncRigs()
		local stage = workspace:FindFirstChild("GridironShowcaseStage")
		look(rig)
		look(stage and stage:FindFirstChild("ShowcaseRig"))
		local skin = D.SKINS[st.skinIdx]
		S4.fireLookRemotes(skin.n,skin.c,hairs[st.hairIdx],D.HAIR_COLORS[st.hairColIdx])
		syncStage()
	end

	local function render()
		local ok,caps,pts,badges = pcall(evaluate)
		D.clear(host)
		st.blocked = not ok
		layout(st,pts)
		frame()
		if not ok then
			warn("[Gridiron] Builder unavailable:",caps)
			UI.detail(det,"BUILD CREATOR","RULES UNAVAILABLE","Retry to load your live build. Changes cannot be saved yet.")
			UI.pill(host,"RETRY",UDim2.fromOffset(4,4),UDim2.new(1,-10,0,58),true,render,18)
			return
		end
		if st.step==1 then S12.renderStep1(host,st,det,emit,render)
		elseif st.step==2 then S12.renderStep2(host,st,det,emit,render)
		elseif st.step==3 then S3.renderStep3(host,st,det,emit,render)
		elseif st.step==4 then S4.renderStep4(host,st,det,hairs,syncRigs,emit,render)
		elseif st.step==5 then S5.renderStep5(host,st,det,caps,pts,badges,emit,render)
		else S6.renderStep6(host,st,det,pts,hairs[st.hairIdx],badges,render) end
	end

	local function hydrate(prof)
		if type(prof)~="table" then return end
		local profile = type(prof.profile)=="table" and prof.profile or prof
		local b = profile.ActiveBuild or profile.build or profile
		if type(b)~="table" then return end
		for _,p in ipairs(D.POS) do if p.id==(b.Position or b.pos) then st.pos=p end end
		if type(b.Build or b.style)=="string" then st.styleKeys[st.pos.id]=b.Build or b.style end
		local requested = st.requested
		requested.h = tonumber(b.HeightInches or b.height) or requested.h
		requested.ws = tonumber(b.WingspanInches or b.wingspan) or requested.ws
		requested.w = tonumber(b.WeightLbs or b.weight) or requested.w
		st.bodyType = b.BodyType or b.bodyType or st.bodyType
		local at = b.PotentialAttributes or b.Attributes or b.stats
		st.hairIdx = table.find(hairs,profile.Hair=="" and "NONE" or profile.Hair) or st.hairIdx
		st.lookPage = nil
		for i,sk in ipairs(D.SKINS) do
			if sk.n==profile.SkinToneName then st.skinIdx=i end
		end
		if type(profile.HairColor)=="table" then
			for i,c in ipairs(D.HAIR_COLORS) do
				local triplet = rgb(c)
				local hc = profile.HairColor
				if hc[1]==triplet[1] and hc[2]==triplet[2] and hc[3]==triplet[3] then st.hairColIdx=i end
			end
		end
		look(rig)
		if type(at)=="table" then
			original = {}
			for k,v in pairs(at) do
				local value = tonumber(v)
				if value then original[k]=math.floor(value) end
			end
			st.ratings = table.clone(original)
		end
		render()
		emit()
	end
	for _,name in ipairs({"PlayerProfileLoaded","PlayerProfileSaved"}) do
		local ev = RS:FindFirstChild(name)
		if ev and ev:IsA("RemoteEvent") then ev.OnClientEvent:Connect(hydrate) end
	end

	local function go(step)
		if st.saving then return end
		if st.blocked then render(); return end
		st.err = nil
		if step == 6 then
			local _,pts = evaluate()
			if not Spend.valid(pts) or pts.potentialOVR < st.target then
				step, st.err = 5, Spend.valid(pts) and "Reach "..st.target.." POT" or "Over budget"
			end
		end
		st.step,st.allBadges = step,false
		render()
	end
	for i=1,6 do cv.StepBar["Step_"..i].Activated:Connect(function() go(i) end) end
	ft.AutoSpendBtn.Activated:Connect(function()
		st.err = nil
		Spend.auto(st,R.getCaps(st))
		emit()
		render()
	end)
	ft.ResetBtn.Activated:Connect(function()
		st.ratings, st.err = table.clone(original), nil
		emit()
		render()
	end)
	ft.StepBackBtn.Activated:Connect(function()
		if st.step>1 and not st.blocked then go(st.step-1) else onDone(nil) end
	end)
	ft.StepNextBtn.Activated:Connect(function()
		if st.saving or st.blocked then return end
		if st.step<6 then go(st.step+1); return end
		local _,pts = evaluate()
		if not Spend.valid(pts) or pts.potentialOVR < st.target then go(5); return end
		local rf = RS:FindFirstChild("SavePlayerProfile")
		if not (rf and rf:IsA("RemoteFunction")) then st.err="Save unavailable"; render(); return end
		st.saving, st.err = true, nil
		render()
		local p = patch()
		local checked,valid,reason = pcall(R.rules().ValidateBuild,p.ActiveBuild)
		if not checked or not valid then
			st.saving,st.err = false,reason or "Could not validate build"
			render()
			return
		end
		local ok,res = pcall(rf.InvokeServer,rf,p)
		st.saving = false
		if ok and type(res)=="table" and res.ok and (res.saved or res.hasBuild) then
			original = table.clone(st.stats)
			syncRigs()
			render()
			onDone(p)
		else
			st.err = type(res)=="table" and res.message or "Save failed. Try again."
			render()
		end
	end)
	cv:GetPropertyChangedSignal("AbsoluteSize"):Connect(render)
	render()
	emit()
end

return M
]=]

local m = mods:FindFirstChild("CreatorLogic") or Instance.new("ModuleScript")
m.Name = "CreatorLogic"
m.Source = src
m.Parent = mods
print("[Gridiron] Installed CreatorLogic")
