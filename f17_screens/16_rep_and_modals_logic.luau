-- 16_rep_and_modals_logic.luau
local mods=game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local o=mods:FindFirstChild("RepAndModals"); if o then o:Destroy() end

local src = [=[
local PL,RS,SS = game:GetService("Players"),game:GetService("ReplicatedStorage"),game:GetService("SoundService")
local H,US,I,M = Color3.fromHex,UDim2.fromScale,Instance.new,{}
local function F(p,n) return p:FindFirstChild(n) end
local function W(p,n) return p:WaitForChild(n) end
local function commas(n)
	local s = tostring(math.floor(tonumber(n) or 0)):reverse():gsub("(%d%d%d)","%1,"):reverse()
	return (s:sub(1,1)==",") and s:sub(2) or s
end

local function updateRecord(w,l,menuOpen)
	local lp = PL.LocalPlayer
	local head = lp and lp.Character and F(lp.Character,"Head")
	if not (head and head:IsA("BasePart")) then return end
	local bb = F(head,"GridironRecordBillboard")
	if not bb then
		bb = I("BillboardGui"); bb.Name,bb.Size,bb.StudsOffset,bb.MaxDistance,bb.Parent = "GridironRecordBillboard",UDim2.fromOffset(96,26),Vector3.new(0,2.55,0),85,head
		local bg = I("Frame"); bg.Name,bg.Size,bg.BackgroundColor3,bg.BackgroundTransparency,bg.Parent = "Pill",US(1,1),H("#090D16"),0.25,bb
		I("UICorner",bg).CornerRadius = UDim.new(0,13)
		local st = I("UIStroke"); st.Name,st.Thickness,st.Parent = "Ring",1.4,bg
		local lb = I("TextLabel"); lb.Name,lb.Size,lb.BackgroundTransparency,lb.Font,lb.TextSize,lb.Parent = "RecText",US(1,1),1,Enum.Font.GothamBlack,13,bg
	end
	bb.Enabled = not menuOpen
	local pill = F(bb,"Pill")
	local lb,ring = pill and F(pill,"RecText"),pill and F(pill,"Ring")
	local col = (w>l) and H("#22C55E") or ((l>w) and H("#EF4444") or H("#F8FAFC"))
	if lb then lb.Text,lb.TextColor3=w.."-"..l,col end
	if ring then ring.Color=col end
end

function M.mount(ctx)
	local gui,Remotes,toast = ctx.gui,ctx.Remotes,ctx.toast
	local root = W(gui,"Root")
	local views,rc,bot = W(root,"Views"),W(W(root,"Header"),"RightCluster"),W(root,"BottomBar")
	local seasonV,setV,parkHud,modals = W(views,"SeasonView"),W(views,"SettingsView"),W(gui,"ParkHUD"),W(gui,"Modals")
	local cm,dm,um = W(modals,"CodesModal"),W(modals,"DailyModal"),F(modals,"UpdateLogsModal")

	local function closeAll() modals.Visible,cm.Visible,dm.Visible=false,false,false; if um then um.Visible=false end end
	local function openM(t) if not t then return end; closeAll(); modals.Visible,t.Visible=true,true end
	local function clk(p,n,f) local b=F(p,n); if b and b:IsA("TextButton") then b.MouseButton1Click:Connect(f) end end

	clk(bot,"CodesBtn",function() openM(cm) end); clk(bot,"DailyRewardsBtn",function() openM(dm) end)
	clk(bot,"UpdateLogsBtn",function() if um then openM(um) else toast("Gridiron Season 01 UI live!","#3B82F6") end end)
	clk(cm,"CloseBtn",closeAll); clk(dm,"CloseBtn",closeAll); if um then clk(um,"CloseBtn",closeAll) end

	clk(cm,"RedeemBtn",function()
		local box=W(cm,"CodeInput"); local code=box.Text:gsub("%s+","")
		if #code==0 then toast("Enter a code first.","#F59E0B"); return end
		local ok,res=Remotes.redeemCode(code)
		toast(tostring((type(res)=="table" and (res.message or res.Message)) or (type(res)=="string" and res) or (ok and "Code redeemed!" or "Invalid code")),ok and "#22C55E" or "#F43F5E")
		box.Text=""
	end)
	clk(dm,"ClaimBtn",function()
		local ok,res=Remotes.claimDailyReward()
		local msg=tostring((type(res)=="table" and (res.message or res.Message)) or (type(res)=="string" and res) or (ok and "Claimed!" or "Already claimed"))
		W(dm,"DailyStatus").Text=msg; toast(msg,ok and "#22C55E" or "#FACC15")
	end)

	local defs={Opt_ShowFieldsHUD=true,Opt_StadiumAudio=true,Opt_AutoRotateStage=false,Opt_LowLatencyUI=false}
	local function setT(r,on)
		local tb=F(r,"ToggleBtn"); if not tb then return end
		tb.Text,tb.BackgroundColor3,tb.TextColor3=on and "ON" or "OFF",H(on and "#22C55E" or "#334155"),H(on and "#052E16" or "#CBD5E1")
		if r.Name=="Opt_ShowFieldsHUD" then local fp=F(parkHud,"FieldsPanel"); if fp and fp:IsA("GuiObject") then fp.Visible=on end
		elseif r.Name=="Opt_StadiumAudio" then for _,s in ipairs(SS:GetDescendants()) do if s:IsA("Sound") then s.Volume=on and (tonumber(s:GetAttribute("OrigVol")) or 0.5) or 0 end end
		elseif r.Name=="Opt_AutoRotateStage" then gui:SetAttribute("AutoRotateStage",on)
		elseif r.Name=="Opt_LowLatencyUI" then gui:SetAttribute("LowLatencyUI",on) end
	end

	local sCard=W(setV,"SettingsCard")
	for _,r in ipairs(sCard:GetChildren()) do if r:IsA("Frame") then clk(r,"ToggleBtn",function() setT(r,F(r,"ToggleBtn").Text~="ON") end) end end
	local cCard=F(setV,"ControlsCard")
	if cCard then clk(cCard,"ResetDefaultsBtn",function() for _,r in ipairs(sCard:GetChildren()) do if r:IsA("Frame") and defs[r.Name]~=nil then setT(r,defs[r.Name]) end end; toast("Settings reset.","#3B82F6") end) end

	local curW,curL,curTier,claimed,profChip=0,0,1,{},W(rc,"ProfileChip")
	local function paintTier(tc)
		local p=F(tc,"UnlockPill"); if not (p and (p:IsA("TextButton") or p:IsA("TextLabel"))) then return end
		local u,cl=curTier>=(tonumber(tc:GetAttribute("MinTier")) or 99),claimed[tc.Name]==true
		p.Text,p.BackgroundColor3,p.TextColor3=cl and "CLAIMED" or (u and "CLAIM" or "LOCKED"),H(cl and "#0F2D1E" or (u and "#22C55E" or "#151D2E")),H(cl and "#22C55E" or (u and "#052E16" or "#94A3B8"))
	end
	for _,tc in ipairs(W(seasonV,"TierList"):GetChildren()) do
		if tc:IsA("Frame") then
			clk(tc,"UnlockPill",function()
				local mt=tonumber(tc:GetAttribute("MinTier")) or 99
				if curTier<mt then toast("Reach Tier "..mt.." to unlock.","#FACC15"); return end
				if claimed[tc.Name] then toast("Already claimed.","#94A3B8"); return end
				local rf=F(RS,"ClaimSeasonReward")
				if not (rf and rf:IsA("RemoteFunction")) then toast("Season claim unavailable.","#FACC15"); return end
				local okC,rC=pcall(rf.InvokeServer,rf,mt)
				if not (okC and (rC==true or (type(rC)=="table" and rC.ok==true))) then toast(tostring((type(rC)=="table" and (rC.message or rC.error)) or (type(rC)=="string" and rC) or "Claim failed"),"#F43F5E"); return end
				claimed[tc.Name]=true; paintTier(tc); toast("Claimed Tier "..mt.." reward!","#22C55E")
			end)
		end
	end
	local function applyRep(d)
		if type(d)~="table" then return end
		local rep,tier = tonumber(d.rep or d.Rep or d.REP or 0) or 0,tostring(d.tier or d.Tier or d.rank or "ROOKIE")
		local tNum,w,l = tonumber(d.tierNumber or d.level) or math.clamp(math.floor(rep/250)+1,1,50),tonumber(d.wins or d.Wins or 0) or 0,tonumber(d.losses or d.Losses or 0) or 0
		curW,curL,curTier=w,l,tNum
		local coins,ut,cr = tonumber(d.coins or d.Coins),string.upper(tier),commas(rep)
		if coins then W(W(rc,"CoinsPill"),"Value").Text=commas(coins) end
		W(W(rc,"RepPill"),"Value").Text=cr; W(profChip,"RepMeta").Text=ut.." · "..cr.." REP"
		local mp = W(parkHud,"MyProfileCard"); W(mp,"StatsLabel").Text=ut.." · "..cr.." REP"
		local rec = F(mp,"RecordLabel"); if rec then rec.Text=string.format("%d-%d · %d%%",w,l,(w+l>0) and math.floor((w/(w+l))*100) or 0) end
		local hero = W(seasonV,"RepHero")
		W(hero,"TierTitle").Text="<i>"..ut.." · TIER "..tNum.."</i>"
		W(hero,"RepCount").Text=cr.." REP · "..w.."W-"..l.."L"
		W(W(hero,"ProgressBg"),"ProgressFill").Size=UDim2.new(math.clamp((rep%250)/250,0.06,1),0,1,0)
		for _,tc in ipairs(W(seasonV,"TierList"):GetChildren()) do if tc:IsA("Frame") then paintTier(tc) end end
		updateRecord(w,l,root.Visible)
	end

	root:GetPropertyChangedSignal("Visible"):Connect(function() updateRecord(curW,curL,root.Visible) end)
	if PL.LocalPlayer then PL.LocalPlayer.CharacterAdded:Connect(function() task.delay(0.5,function() updateRecord(curW,curL,root.Visible) end) end) end
	Remotes.onRepUpdated(applyRep)
	task.spawn(function() local okR,rp=Remotes.getRepProfile(); if okR then applyRep(rp) else updateRecord(0,0,root.Visible) end; local _=Remotes.getRepConfig() end)
end
return M
]=]

local m=Instance.new("ModuleScript"); m.Name="RepAndModals"; m.Source=src; m.Parent=mods
print("[f17_screens 16] OK")
