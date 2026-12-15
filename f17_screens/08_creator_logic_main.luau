-- 08_creator_logic_main.luau
local mods=game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local o=mods:FindFirstChild("CreatorLogic"); if o then o:Destroy() end

local src = [=[
local PL,RS,P = game:GetService("Players"),game:GetService("ReplicatedStorage"),script.Parent
local function Q(n) return require(P:WaitForChild(n)) end
local D,R,S12,S3,S6,S4,S5 = Q("CreatorData"),Q("CreatorRules"),Q("CreatorSteps12"),Q("CreatorStep3"),Q("CreatorStep6"),Q("CreatorStep4"),Q("CreatorStep5")
local H,U,UO,M = Color3.fromHex,UDim2.new,UDim2.fromOffset,{}
local function F(p,n) return p:FindFirstChild(n) end
local function W(p,n) return p:WaitForChild(n) end

function M.mount(cv,onChange,onDone)
	local hl,s0 = S4.getHairNames(),{}
	for _,c in ipairs(D.SKILL_CATS) do for _,it in ipairs(c.items) do s0[it.k]=25 end end
	for _,it in ipairs(D.PHYSICALS) do s0[it.k]=25 end
	local st = {step=1,pos=D.POS[1],style=D.STYLES[1],secPos="CB",h=72,ws=74,w=195,bodyType="Athletic",hand="RIGHT",lookTab="SKIN",skinIdx=4,hairIdx=math.min(2,#hl),hairColIdx=1,browIdx=1,zoom="FULL",stats=s0,saving=false,err=nil}
	local sb,body,ft=W(cv,"StepBar"),W(cv,"Body"),W(cv,"CreatorFooter")
	local host,ctr,dc=W(body,"StepHost"),W(body,"CenterStage"),W(body,"DetailCard")
	local pVp=W(ctr,"ProfileViewport")
	local det={cat=W(dc,"CategoryTag"),tit=W(dc,"DetailTitle"),desc=W(dc,"DetailDesc"),body=W(dc,"DetailBody")}
	local autoB,rstB,backB,nextB,hint=W(ft,"AutoSpendBtn"),W(ft,"ResetBtn"),W(ft,"StepBackBtn"),W(ft,"StepNextBtn"),W(ft,"PointsHint")

	local function isMob() local c=workspace.CurrentCamera; return c~=nil and (c.ViewportSize.X<900 or c.ViewportSize.Y>c.ViewportSize.X) end
	local function eval()
		local caps=R.getCaps(st)
		for k,v in pairs(st.stats) do if caps[k] and v>caps[k] then st.stats[k]=caps[k] end end
		return caps,R.calcPoints(st,caps),R.calcBadges(st,caps).counts
	end
	local function rgb(c) return {math.round(c.R*255),math.round(c.G*255),math.round(c.B*255)} end
	local function patch()
		local _,pts,cnt=eval(); local sk,hn,hc=D.SKINS[st.skinIdx],hl[st.hairIdx] or "NONE",D.HAIR_COLORS[st.hairColIdx]
		return {ActiveBuild={Position=st.pos.id,Build=st.style.key,HeightInches=st.h,WeightLbs=st.w,WingspanInches=st.ws,BodyType=st.bodyType,PotentialAttributes=st.stats},SkinTone=rgb(sk.c),SkinToneName=sk.n,Hair=hn,HairColor=rgb(hc),pos=st.pos.id,style=st.style.name,height=st.h,weight=st.w,ovr=pts.potentialOVR,badgeTotal=cnt.Total or 0}
	end
	local syncStage=R.bindStageVis(cv)
	local function syncRigs()
		local sk,hn,hc,bc=D.SKINS[st.skinIdx],hl[st.hairIdx] or "NONE",D.HAIR_COLORS[st.hairColIdx],D.BROWS[st.browIdx].col
		local wm,stg=F(pVp,"WorldModel"),F(workspace,"GridironShowcaseStage")
		local function ap(m) S4.applyLookToModel(m,sk.c,hn,hc,bc) end
		ap(wm and F(wm,"PreviewRig")); ap(stg and F(stg,"ShowcaseRig")); ap(PL.LocalPlayer and PL.LocalPlayer.Character)
		S4.fireLookRemotes(sk.n,sk.c,hn,hc); syncStage()
	end
	local function emit() onChange(patch()) end

	local function render()
		for i=1,6 do
			local p=F(sb,"Step_"..i)
			if p and p:IsA("TextButton") then
				local on,b,l = i==st.step,F(p,"Badge"),F(p,"Label")
				p.BackgroundColor3,p.BackgroundTransparency = on and Color3.new(1,1,1) or H("#111722"),on and 0 or 0.14
				if b then b.BackgroundColor3=H(on and "#090D16" or ((i<st.step) and "#22C55E" or "#1E293B")) end
				if l then l.TextColor3=H(on and "#090D16" or "#CBD5E1") end
			end
		end
		D.clear(host)
		for _,ch in ipairs(host:GetChildren()) do if ch:IsA("UIGridLayout") or ch:IsA("UIListLayout") then ch:Destroy() end end
		local caps,pts,cnt = eval(); local s5,mob,sl = st.step==5,isMob(),F(cv,"SlotBadge")
		if sl then sl.Visible=not mob end
		sb.Size = U(1,mob and 0 or -210,0,38)
		host.Size,dc.Visible,ctr.Visible = s5 and UDim2.fromScale(1,1) or (mob and U(0.58,0,1,0) or U(0.395,0,1,0)),(not s5) and (not mob),not (s5 and mob)
		ctr.Position,ctr.Size = s5 and U(0.585,0,0,0) or (mob and U(0.6,0,0,0) or U(0.4,0,0,0)),s5 and U(0.21,0,1,0) or (mob and U(0.4,0,1,0) or U(0.24,0,1,0))
		autoB.Visible,rstB.Visible,autoB.Size,autoB.Text = s5,s5,UO(mob and 96 or 146,36),mob and "Auto 99" or "Auto-Spend to 99"
		rstB.Size,rstB.Position,backB.Size,backB.Position = UO(mob and 64 or 82,36),UO(mob and 102 or 154,10),UO(mob and 64 or 102,36),U(1,mob and -182 or -264,0.5,0)
		nextB.Size,hint.Visible,hint.Text = UO(mob and 112 or 154,36),not (mob and s5),s5 and (pts.potentialOVR.." / 99 POT") or ((st.step==6 and st.err) or "")
		nextB.Text = (st.step==6) and (st.saving and "Saving..." or "Save Build") or "Next"
		S4.zoomViewport(pVp,-14,st.step==4 and st.zoom or "FULL")
		if st.step==1 then S12.renderStep1(host,st,det,emit,render) elseif st.step==2 then S12.renderStep2(host,st,det,emit,render)
		elseif st.step==3 then S3.renderStep3(host,st,det,emit,render) elseif st.step==4 then S4.renderStep4(host,st,det,hl,syncRigs,emit,render)
		elseif st.step==5 then S5.renderStep5(host,st,caps,pts,cnt,mob,emit,render) else S6.renderStep6(host,st,det,pts.potentialOVR,hl[st.hairIdx] or "NONE",cnt.Total or 0) end
	end

	local function hydrate(prof)
		if type(prof)=="table" and type(prof.profile)=="table" then prof=prof.profile end
		local b=type(prof)=="table" and (prof.ActiveBuild or prof.build or prof) or nil; if type(b)~="table" then return end
		local pid=b.Position or b.pos; for _,p in ipairs(D.POS) do if p.id==pid then st.pos=p break end end
		st.h,st.ws,st.w=tonumber(b.HeightInches or b.height) or st.h,tonumber(b.WingspanInches or b.wingspan) or st.ws,tonumber(b.WeightLbs or b.weight) or st.w
		local bt=b.BodyType or b.bodyType; if type(bt)=="string" then st.bodyType=bt end
		local at=b.PotentialAttributes or b.Attributes or b.stats
		if type(at)=="table" then for k,v in pairs(at) do if st.stats[k]~=nil and tonumber(v) then st.stats[k]=tonumber(v) end end end
		emit(); render()
	end
	for _,n in ipairs({"PlayerProfileLoaded","PlayerProfileSaved"}) do local ev=F(RS,n); if ev and ev:IsA("RemoteEvent") then ev.OnClientEvent:Connect(hydrate) end end
	for i=1,6 do local p=F(sb,"Step_"..i); if p and p:IsA("TextButton") then p.MouseButton1Click:Connect(function() st.step=i; render() end) end end
	autoB.MouseButton1Click:Connect(function()
		local caps,ord = R.getCaps(st),{}
		for _,it in ipairs(D.PHYSICALS) do ord[#ord+1]=it.k end
		for _,c in ipairs(D.SKILL_CATS) do for _,it in ipairs(c.items) do ord[#ord+1]=it.k end end
		for _,k in ipairs(ord) do for v=(st.stats[k] or 25)+1,caps[k] or 85 do st.stats[k]=v; if R.calcPoints(st,caps).remaining<0 then st.stats[k]=v-1; break end end end
		emit(); render()
	end)
	rstB.MouseButton1Click:Connect(function() for k in pairs(st.stats) do st.stats[k]=25 end; emit(); render() end)
	backB.MouseButton1Click:Connect(function() if st.step>1 then st.step-=1; render() else onDone(nil) end end)
	nextB.MouseButton1Click:Connect(function()
		if st.step<6 then st.err=nil; st.step+=1; render(); return end
		if st.saving then return end
		local rf = F(RS,"SavePlayerProfile"); if not (rf and rf:IsA("RemoteFunction")) then st.err="Save unavailable"; render(); return end
		st.saving,st.err=true,nil; render()
		local p=patch(); local ok,res=pcall(rf.InvokeServer,rf,p); st.saving=false
		if ok and type(res)=="table" and res.ok and (res.saved or res.hasBuild) then st.err=nil; syncRigs(); onDone(p)
		else st.err=(type(res)=="table" and res.error=="PotentialBelow99") and "Reach 99 POT in Step 5" or (type(res)=="table" and type(res.message)=="string" and res.message) or "Save failed"; render() end
	end)
	local cam = workspace.CurrentCamera
	if cam then cam:GetPropertyChangedSignal("ViewportSize"):Connect(function() if st.step==5 then render() end end) end
	pVp.ChildAdded:Connect(function() task.defer(function() S4.zoomViewport(pVp,-14,st.step==4 and st.zoom or "FULL") end) end)
	render(); emit()
end
return M
]=]

local m = Instance.new("ModuleScript"); m.Name = "CreatorLogic"; m.Source = src; m.Parent = mods
print("[f17_screens 08] OK")
