-- 08_creator_logic_main.luau
-- Idempotent chunk: installs GridironUIModules.CreatorLogic.

local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local old = mods:FindFirstChild("CreatorLogic"); if old then old:Destroy() end

local src = [=[
local Players,RS = game:GetService("Players"),game:GetService("ReplicatedStorage")
local P = script.Parent
local D,R = require(P:WaitForChild("CreatorData")),require(P:WaitForChild("CreatorRules"))
local S12,S3,S6 = require(P:WaitForChild("CreatorSteps12")),require(P:WaitForChild("CreatorStep3")),require(P:WaitForChild("CreatorStep6"))
local S4,S5 = require(P:WaitForChild("CreatorStep4")),require(P:WaitForChild("CreatorStep5"))
local H,U = Color3.fromHex,UDim2.new
local M = {}

function M.mount(cv:Frame, onChange:(any)->(), onDone:(any)->())
	local hairList,statsInit = S4.getHairNames(),{}
	for _,c in ipairs(D.SKILL_CATS) do for _,it in ipairs(c.items) do statsInit[it.k] = 25 end end
	for _,it in ipairs(D.PHYSICALS) do statsInit[it.k] = 25 end
	local st = {step=1,pos=D.POS[1],style=D.STYLES[1],secPos="CB",h=72,ws=74,w=195,bodyType="Athletic",hand="RIGHT",lookTab="SKIN",skinIdx=4,hairIdx=math.min(2,#hairList),hairColIdx=1,browIdx=1,zoom="FULL",stats=statsInit,saving=false}

	local W = function(p:Instance,n:string) return p:WaitForChild(n) end
	local sb,body,ft = W(cv,"StepBar"),W(cv,"Body"),W(cv,"CreatorFooter")
	local host,ctr,dc = W(body,"StepHost")::ScrollingFrame,W(body,"CenterStage")::Frame,W(body,"DetailCard")::Frame
	local pVp = W(ctr,"ProfileViewport")::ViewportFrame
	local det = {cat=W(dc,"CategoryTag")::TextLabel,tit=W(dc,"DetailTitle")::TextLabel,desc=W(dc,"DetailDesc")::TextLabel,body=W(dc,"DetailBody")::ScrollingFrame}
	local autoBtn,resetBtn,backBtn,nextBtn,ptsHint = W(ft,"AutoSpendBtn")::TextButton,W(ft,"ResetBtn")::TextButton,W(ft,"StepBackBtn")::TextButton,W(ft,"StepNextBtn")::TextButton,W(ft,"PointsHint")::TextLabel

	local function isMob():boolean local cam=workspace.CurrentCamera; return cam~=nil and (cam.ViewportSize.X<900 or cam.ViewportSize.Y>cam.ViewportSize.X) end
	local function evalState()
		local caps = R.getCaps(st)
		for k,v in pairs(st.stats) do if caps[k] and v>caps[k] then st.stats[k]=caps[k] end end
		return caps,R.calcPoints(st,caps),R.calcBadges(st,caps).counts
	end
	local function buildPatch()
		local _,pts,counts = evalState()
		local sk,hn,hc = D.SKINS[st.skinIdx],hairList[st.hairIdx] or "NONE",D.HAIR_COLORS[st.hairColIdx]
		return {ActiveBuild={Position=st.pos.id,Build=st.style.key,HeightInches=st.h,WeightLbs=st.w,WingspanInches=st.ws,BodyType=st.bodyType,PotentialAttributes=st.stats},SkinTone=sk.n,Hair=hn,HairColor={hc.R,hc.G,hc.B},pos=st.pos.id,style=st.style.name,ovr=pts.potentialOVR,badgeTotal=counts.Total or 0}
	end
	local syncStage = R.bindStageVis(cv)
	local function syncRigs()
		local sk,hn,hc,bc = D.SKINS[st.skinIdx],hairList[st.hairIdx] or "NONE",D.HAIR_COLORS[st.hairColIdx],D.BROWS[st.browIdx].col
		local wm,stage = pVp:FindFirstChild("WorldModel"),workspace:FindFirstChild("GridironShowcaseStage")
		S4.applyLookToModel(wm and wm:FindFirstChild("PreviewRig"),sk.c,hn,hc,bc)
		S4.applyLookToModel(stage and stage:FindFirstChild("ShowcaseRig"),sk.c,hn,hc,bc)
		S4.applyLookToModel(Players.LocalPlayer and Players.LocalPlayer.Character,sk.c,hn,hc,bc)
		S4.fireLookRemotes(sk.n,sk.c,hn,hc)
		syncStage()
	end
	local function emit() onChange(buildPatch()) end

	local render:()->()
	render = function()
		for i=1,6 do
			local p = sb:FindFirstChild("Step_"..i)
			if p and p:IsA("TextButton") then
				local on=(i==st.step); p.BackgroundColor3=on and Color3.new(1,1,1) or H("#111722"); p.BackgroundTransparency=on and 0 or 0.14
				local b,l = p:FindFirstChild("Badge")::TextLabel?,p:FindFirstChild("Label")::TextLabel?
				if b then b.BackgroundColor3=H(on and "#090D16" or ((i<st.step) and "#22C55E" or "#1E293B")) end
				if l then l.TextColor3=H(on and "#090D16" or "#CBD5E1") end
			end
		end
		D.clear(host)
		for _,ch in ipairs(host:GetChildren()) do if ch:IsA("UIGridLayout") or ch:IsA("UIListLayout") then ch:Destroy() end end
		local caps,pts,counts = evalState(); local s5,mob = (st.step==5),isMob()
		host.Size,dc.Visible,ctr.Visible = s5 and UDim2.fromScale(1,1) or U(0.395,0,1,0),not s5,not (s5 and mob)
		ctr.Position,ctr.Size = s5 and U(0.585,0,0,0) or U(0.4,0,0,0),s5 and U(0.21,0,1,0) or U(0.24,0,1,0)
		autoBtn.Visible,resetBtn.Visible = s5,s5
		ptsHint.Text = s5 and (pts.potentialOVR.." / 99 POT") or ""
		nextBtn.Text = (st.step==6) and (st.saving and "Saving..." or "Save Build") or "Next"
		S4.zoomViewport(pVp,-14,st.step==4 and st.zoom or "FULL")
		if st.step==1 then S12.renderStep1(host,st,det,emit,render)
		elseif st.step==2 then S12.renderStep2(host,st,det,emit,render)
		elseif st.step==3 then S3.renderStep3(host,st,det,emit,render)
		elseif st.step==4 then S4.renderStep4(host,st,det,hairList,syncRigs,emit,render)
		elseif st.step==5 then S5.renderStep5(host,st,caps,pts,counts,mob,emit,render)
		else S6.renderStep6(host,st,det,pts.potentialOVR,hairList[st.hairIdx] or "NONE",counts.Total or 0) end
	end

	local function hydrate(prof:any)
		local b=type(prof)=="table" and (prof.ActiveBuild or prof.build or prof) or nil; if type(b)~="table" then return end
		local posId=b.Position or b.pos; for _,p in ipairs(D.POS) do if p.id==posId then st.pos=p break end end
		local h,ws,w,bt = tonumber(b.HeightInches or b.height),tonumber(b.WingspanInches or b.wingspan),tonumber(b.WeightLbs or b.weight),b.BodyType or b.bodyType
		if h then st.h=h end; if ws then st.ws=ws end; if w then st.w=w end; if type(bt)=="string" then st.bodyType=bt end
		local attrs=b.PotentialAttributes or b.Attributes or b.stats
		if type(attrs)=="table" then for k,v in pairs(attrs) do if st.stats[k]~=nil and tonumber(v) then st.stats[k]=tonumber(v)::number end end end
		emit(); render()
	end
	for _,n in ipairs({"PlayerProfileLoaded","PlayerProfileSaved"}) do local ev=RS:FindFirstChild(n); if ev and ev:IsA("RemoteEvent") then ev.OnClientEvent:Connect(hydrate) end end
	for i=1,6 do local p=sb:FindFirstChild("Step_"..i); if p and p:IsA("TextButton") then p.MouseButton1Click:Connect(function() st.step=i; render() end) end end
	autoBtn.MouseButton1Click:Connect(function()
		local caps,order = R.getCaps(st),{}
		for _,it in ipairs(D.PHYSICALS) do table.insert(order,it.k) end
		for _,c in ipairs(D.SKILL_CATS) do for _,it in ipairs(c.items) do table.insert(order,it.k) end end
		for _,k in ipairs(order) do for v=(st.stats[k] or 25)+1,caps[k] or 85 do st.stats[k]=v; if R.calcPoints(st,caps).remaining<0 then st.stats[k]=v-1; break end end end
		emit(); render()
	end)
	resetBtn.MouseButton1Click:Connect(function() for k in pairs(st.stats) do st.stats[k]=25 end; emit(); render() end)
	backBtn.MouseButton1Click:Connect(function() if st.step>1 then st.step-=1; render() else onDone(nil) end end)
	nextBtn.MouseButton1Click:Connect(function()
		if st.step<6 then st.step+=1; render(); return end
		if st.saving then return end
		local rf = RS:FindFirstChild("SavePlayerProfile"); if not (rf and rf:IsA("RemoteFunction")) then ptsHint.Text="Save unavailable"; return end
		st.saving=true; render()
		local p=buildPatch(); local ok,res=pcall(rf.InvokeServer,rf,p); st.saving=false
		if ok and type(res)=="table" and res.ok==true and (res.saved==true or res.hasBuild==true) then syncRigs(); onDone(p)
		else ptsHint.Text=(type(res)=="table" and res.error=="PotentialBelow99") and "Reach 99 POT in Step 5" or "Save failed"; render() end
	end)
	if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() if st.step==5 then render() end end) end
	pVp.ChildAdded:Connect(function() task.defer(function() S4.zoomViewport(pVp,-14,st.step==4 and st.zoom or "FULL") end) end)
	render(); emit()
end

return M
]=]

local m = Instance.new("ModuleScript"); m.Name = "CreatorLogic"; m.Source = src; m.Parent = mods
print("[f17_screens 08] OK")
