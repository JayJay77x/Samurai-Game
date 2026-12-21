-- 12_store_logic.luau
local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local old = mods:FindFirstChild("StoreLogic"); if old then old:Destroy() end

local src = [=[
local RS,Icons = game:GetService("ReplicatedStorage"),require(script.Parent:WaitForChild("ScreenIcons"))
local H,U,UO,V2 = Color3.fromHex,UDim2.new,UDim2.fromOffset,Vector2.new
local FB,FBL,XL,YT = Enum.Font.GothamBold,Enum.Font.GothamBlack,Enum.TextXAlignment.Left,Enum.TextYAlignment.Top
local ACC = {JERSEYS="#3B82F6",SHORTS="#22C55E",CLEATS="#F97316",GLOVES="#A855F7",BALLS="#FACC15",HAIR="#38BDF8"}
local SUI = {CLEATS="CLEATS",GLOVES="GLOVES",JERSEY="JERSEYS",HELMET="JERSEYS",BALL="BALLS"}
local M = {}

local function mk(c:string,p:Instance,pr:{[string]:any}):any local i=Instance.new(c); for k,v in pairs(pr) do (i::any)[k]=v end; i.Parent=p; return i end
local function cr(p:Instance,n:number) mk("UICorner",p,{CornerRadius=UDim.new(0,n)}) end
local function cm(n:number):string local o=tostring(math.floor(tonumber(n) or 0)):reverse():gsub("(%d%d%d)","%1,"):reverse(); return o:sub(1,1)=="," and o:sub(2) or o end

function M.mount(ctx:{storeView:Frame,Remotes:any,toast:(string,string?)->(),refreshViewports:()->()})
	local sv,Remotes,toast = ctx.storeView,ctx.Remotes,ctx.toast
	local grid = sv:WaitForChild("ItemGrid")::ScrollingFrame
	local eqLbl = sv:WaitForChild("PreviewCard"):WaitForChild("EquippedLabel")::TextLabel
	local eqS:{[string]:boolean} = {gd_starter_tee=true,gd_starter_shorts=true}
	local ownS:{[string]:boolean} = {gd_starter_tee=true,gd_starter_shorts=true,gd_night_cleats=true}
	local items:{any},seen:{[string]:boolean},selCat = {},{},"ALL"

	local function render()
		for _,ch in ipairs(grid:GetChildren()) do if not ch:IsA("UIGridLayout") and not ch:IsA("UIPadding") then ch:Destroy() end end
		local list = (#items>0) and items or {
			{id="gd_starter_tee",name="GD White Starter Tee",category="JERSEYS",equipCat="Outfit",price=0},
			{id="gd_starter_shorts",name="GD White Turf Shorts",category="SHORTS",equipCat="Outfit",price=0},
			{id="gd_night_cleats",name="Night Turf Cleats",category="CLEATS",equipCat="Gear",slot="Cleats",price=0},
			{id="gd_pro_gloves",name="Pro Grip Gloves",category="GLOVES",equipCat="Gear",slot="Gloves",price=250},
			{id="gd_gold_jersey",name="GD Gold Edition Jersey",category="JERSEYS",equipCat="Outfit",price=500},
			{id="gd_game_ball",name="Gridiron Pro Leather",category="BALLS",equipCat="Gear",slot="Ball",price=350},
		}
		for i,it in ipairs(list) do
			local id = tostring(it.id or it.Id or it.Name or ("item_"..i))
			local cat = string.upper(tostring(it.category or it.Category or it.Slot or "JERSEYS"))
			local pr = tonumber(it.price or it.Price or it.Cost or 0) or 0
			local own,isEq = (pr<=0) or (ownS[id]==true),eqS[id]==true
			if selCat=="ALL" or (selCat=="FREE" and pr==0) or cat==selCat then
				local acc = ACC[cat] or "#FACC15"
				local c = mk("Frame",grid,{BackgroundColor3=H("#0D1320"),BackgroundTransparency=0.08,LayoutOrder=i}); cr(c,14)
				mk("UIStroke",c,{Color=H(isEq and "#22C55E" or "#29344A"),Thickness=isEq and 2 or 1.1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
				Icons.build(c,cat,acc,40).Position=UO(12,12)
				cr(mk("TextLabel",c,{Size=UO(74,20),Position=U(1,-12,0,12),AnchorPoint=V2(1,0),BackgroundColor3=H(pr==0 and "#0F2D1E" or "#261F0B"),Font=FBL,TextSize=10,TextColor3=H(pr==0 and "#22C55E" or "#FACC15"),Text=pr==0 and "FREE" or (cm(pr).." GD")}),10)
				mk("TextLabel",c,{Size=U(1,-24,0,14),Position=UO(12,60),BackgroundTransparency=1,Font=FB,TextSize=10,TextColor3=H(acc),Text=cat,TextXAlignment=XL})
				mk("TextLabel",c,{Size=U(1,-24,0,38),Position=UO(12,76),BackgroundTransparency=1,Font=FBL,TextSize=14,TextWrapped=true,TextColor3=Color3.new(1,1,1),Text=tostring(it.name or it.Name or id),TextXAlignment=XL,TextYAlignment=YT})
				local b = mk("TextButton",c,{Size=U(1,-24,0,32),Position=U(0,12,1,-12),AnchorPoint=V2(0,1),BackgroundColor3=H(isEq and "#13261E" or (own and "#22C55E" or "#FACC15")),Font=FBL,TextSize=12,TextColor3=H(isEq and "#22C55E" or "#052E16"),Text=isEq and "EQUIPPED" or (own and "EQUIP" or ("BUY · "..cm(pr))),AutoButtonColor=false}); cr(b,16)
				b.MouseButton1Click:Connect(function()
					if not own then
						local rf = RS:FindFirstChild("PurchaseItem") or RS:FindFirstChild("BuyCosmetic")
						if rf and rf:IsA("RemoteFunction") then
							local okP,rP = pcall(rf.InvokeServer,rf,id,it.equipCat or "Outfit")
							if okP and (rP==true or (type(rP)=="table" and rP.ok~=false)) then ownS[id]=true; toast("Purchased "..tostring(it.name or id),"#22C55E"); render()
							else toast(tostring((type(rP)=="table" and (rP.message or rP.error)) or rP or "Not enough GD"),"#F43F5E") end
						else toast("Need "..cm(pr).." GD (shop remote missing)","#FACC15") end
						return
					end
					local ec = tostring(it.equipCat or (cat=="HAIR" and "Hair" or "Outfit"))
					local ok,res = ec=="Gear" and Remotes.equipCosmetic({category="Gear",id=id,slot=it.slot}) or Remotes.equipCosmetic(ec,id)
					local sOk = ok and not (type(res)=="table" and res.ok==false)
					if sOk then eqS[id]=true; eqLbl.Text="Equipped: "..tostring(it.name or id); render(); ctx.refreshViewports() end
					local msg = (type(res)=="table" and (res.message or res.error)) or (type(res)=="string" and res) or nil
					toast(sOk and ("Equipped "..tostring(it.name or id)) or tostring(msg or "Equip failed"),sOk and "#22C55E" or "#F43F5E")
				end)
			end
		end
	end

	for _,b in ipairs(sv:WaitForChild("CategoryBar"):GetChildren()) do
		if b:IsA("TextButton") then
			b.MouseButton1Click:Connect(function()
				selCat=b.Text
				for _,o in ipairs(sv.CategoryBar:GetChildren()) do
					if o:IsA("TextButton") then local on=(o==b); o.BackgroundColor3=on and Color3.new(1,1,1) or H("#111722"); o.BackgroundTransparency=on and 0 or 0.14; o.TextColor3=H(on and "#090D16" or "#CBD5E1") end
				end
				render()
			end)
		end
	end

	local function add(raw:any,defC:string,eqC:string,fh:boolean)
		if type(raw)~="table" then return end
		local id = tostring(raw.id or raw.Id or raw.Name or ""); if id=="" or seen[id] then return end
		seen[id]=true
		local sl,rc = string.upper(tostring(raw.slot or raw.Slot or "")),string.upper(tostring(raw.category or raw.Category or raw.slot or raw.Slot or ""))
		local uC = SUI[sl] or ((rc=="" or rc=="OUTFIT" or rc=="CLOTHES") and defC or rc)
		local sC = eqC=="Gear" and "Gear" or ((rc=="HAIR" or eqC=="Hair") and "Hair" or "Outfit")
		local pr = tonumber(raw.price or raw.Price or raw.Cost) or (fh and 0 or 0)
		if pr<=0 or raw.owned==true then ownS[id]=true end
		table.insert(items,{id=id,name=tostring(raw.name or raw.Name or raw.displayName or id),category=uC,equipCat=sC,slot=raw.slot or raw.Slot,price=pr})
	end

	task.spawn(function()
		local function lp(t:any,fh:boolean)
			if type(t)~="table" then return end
			if type(t.Hairs)=="table" or type(t.Outfits)=="table" or type(t.Gear)=="table" then
				for _,v in ipairs(t.Outfits or {}) do add(v,"JERSEYS","Outfit",fh) end
				for _,v in ipairs(t.Gear or {}) do add(v,"CLEATS","Gear",fh) end
				for _,v in ipairs(t.Hairs or {}) do add(v,"HAIR","Hair",fh) end
			else for k,v in pairs(t) do if k~="Equipped" and type(v)=="table" then v.id=v.id or tostring(k); add(v,"JERSEYS","Outfit",fh) end end end
		end
		lp(Remotes.getCosmeticsCatalog(),false)
		local okF,free = Remotes.getFreeCosmetics()
		if okF and type(free)=="table" then
			local e = free.Equipped
			if type(e)=="table" then
				if e.Outfit and e.Outfit~="" then eqS[tostring(e.Outfit)]=true end
				if e.Hair and e.Hair~="" then eqS[tostring(e.Hair)]=true end
				if type(e.Gear)=="table" then for _,g in pairs(e.Gear) do if g~="" then eqS[tostring(g)]=true end end end
			end
			lp(free,true)
		end
		render()
	end)
end
return M
]=]

local m = Instance.new("ModuleScript"); m.Name = "StoreLogic"; m.Source = src; m.Parent = mods
print("[f17_screens 12] OK")
