-- 01_backup_and_remove_legacy.lua | Gridiron Backup & Remove (Edit Mode, <8KB)
local ROOTS={"ServerScriptService","ServerStorage","ReplicatedStorage","Workspace"}
local CROOTS={"StarterPlayer","StarterPack","StarterGui"}
local BK,P,A="GridironBackups","[GridironCleanup] ","GridironBackup_"
local sg,sm,sf,sl,gm,ti,sb=string.gsub,string.match,string.find,string.lower,string.gmatch,table.insert,string.sub
local function toSet(s) local t={};for w in gm(s,"%S+") do t[w]=true end;return t end
local PROT_EX=toSet("parkbuilder citycenter gridironanimationbuilder matchactionanimator monetizationconfig monetizationserver matchmodeconfig matchmoderouter promocodeconfig promocodeserver gridironcosmetics cosmeticsserver matchservice movementservice")
local PROT_PF={"matchmaking","gridironrig","gridiron"}
local LEG_TK=toSet("old legacy deprecated unused backup bak archive archived obsolete temp tmp copy")
local function svc(n) local ok,s=pcall(function() return game:GetService(n) end);return if ok then s else nil end
local function isDis(x)
	if not x:IsA("BaseScript") then return false end
	local ok,d=pcall(function() return x.Disabled end);if ok and type(d)=="boolean" then return d end
	local ok2,e=pcall(function() return x.Enabled end);return ok2 and type(e)=="boolean" and not e
end
local function setDis(x,v) if x:IsA("BaseScript") and not pcall(function() x.Disabled=v end) then pcall(function() x.Enabled=not v end) end end
local function getSrc(x) local ok,s=pcall(function() return x.Source end);return if ok and type(s)=="string" then s else "" end
local function getPath(x) local p,c={},x;while c and c~=game do ti(p,1,c.Name);c=c.Parent end;return table.concat(p,"/") end
local function isLeg(nm)
	if sm(nm,"%s*%(%d+%)$") or sm(sl(nm),"%.bak$") then return true end
	for t in gm(sl((sg((sg((sg(nm,"([%l%d])(%u)","%1 %2")),"(%u+)(%u%l)","%1 %2")),"[^%w]+"," "))),"%S+") do if LEG_TK[t] then return true end end
	return false
end
local function isProt(nm)
	if isLeg(nm) then return false end
	local low=sl(nm);if PROT_EX[low] then return true end
	for _,p in PROT_PF do if sb(low,1,#p)==p then return true end end
	return false
end
local function stripCmt(s) return (sg((sg(s,"%-%-%[(=*)%[.-%]%1%]","")),"%-%-[^\n]*","")) end
local function isEmpty(src) local c=sl((sg(stripCmt(src),"%s+","")));return c=="" or c=='print("helloworld!")' or c=="print('helloworld!')" end
local function lastTgt(e)
	local l=nil
	for q in gm(e,'["\']([%w_%- ]+)["\']') do l=q end;if l then return l end
	for id in gm(e,"[%w_]+") do if id~="script" and id~="Parent" and id~="game" then l=id end end
	return l
end
local function parseReqs(src)
	local c,al,out,seen=stripCmt(src),{},{},{}
	for v,rhs in gm(c,"local%s+([%w_]+)%s*=%s*([^\n;]+)") do local t=lastTgt(rhs);if t then al[v]=t end end
	local i=1
	while true do
		local s,e=sf(c,"require%s*%(",i);if not s then break end
		local d,p=1,e+1
		while p<=#c and d>0 do local ch=sb(c,p,p);if ch=="(" then d+=1 elseif ch==")" then d-=1 end;p+=1 end
		local tr=sm(sb(c,e+1,p-2),"^%s*(.-)%s*$") or ""
		local t=al[tr] or lastTgt(tr)
		if t then local low=sl(t);if not seen[low] then seen[low]=true;ti(out,low) end end
		i=p
	end
	return out
end

local ss=assert(svc("ServerStorage"),P.."ServerStorage not found")
local bk=ss:FindFirstChild(BK)
local nodes,mods,legC={},{},{}
for _,rN in ROOTS do
	local root=svc(rN)
	if root then
		for _,inst in root:GetDescendants() do
			if not (bk and (inst==bk or inst:IsDescendantOf(bk))) then
				local c=inst.ClassName
				if c=="Script" or c=="ModuleScript" or c=="LocalScript" then
					local s,d,lg,k=getSrc(inst),isDis(inst),isLeg(inst.Name),inst:GetAttribute("GridironKeep")==true
					local id=#nodes+1
					local n={id=id,i=inst,n=inst.Name,l=sl(inst.Name),c=c,r=rN,p=getPath(inst),s=s,cl=(sg(stripCmt(s),"%s+","")),d=d,lg=lg,pr=k or (not d and isProt(inst.Name)),k=k,rq=parseReqs(s),rc=false,rs=nil}
					nodes[id]=n
					if c=="ModuleScript" then mods[n.l]=mods[n.l] or {};ti(mods[n.l],id) end
				elseif (c=="Folder" or c=="Model") and isLeg(inst.Name) and inst:GetAttribute("GridironKeep")~=true then
					ti(legC,{i=inst,r=rN})
				end
			end
		end
	end
end

local q,actSrc={},{}
local function enq(low) local ids=mods[low];if ids then for _,m in ids do if not nodes[m].rc then nodes[m].rc=true;ti(q,m) end end end end
for _,n in nodes do
	if n.pr or (n.c=="Script" and not n.d and not n.lg and (n.r=="ServerScriptService" or n.r=="Workspace")) or (n.c=="LocalScript" and not n.d and not n.lg) then
		n.rc=true;ti(q,n.id);ti(actSrc,stripCmt(n.s))
	end
end
for _,cN in CROOTS do
	local cr=svc(cN)
	if cr then for _,inst in cr:GetDescendants() do if inst:IsA("LuaSourceContainer") and not isDis(inst) then local s=getSrc(inst);ti(actSrc,stripCmt(s));for _,r in parseReqs(s) do enq(r) end end end end
end
local h=1;while h<=#q do for _,r in nodes[q[h]].rq do enq(r) end;h+=1 end
local actBlob=table.concat(actSrc,"\n")

local function rank(n)
	return (if n.pr then 1000 else 0)+(if n.rc then 500 else 0)+(if not n.d then 200 else 0)+(if not n.lg then 100 else 0)+(if n.r=="ServerScriptService" then 50 elseif n.r=="ReplicatedStorage" then 40 else 0)-#n.p*.01
end
local byN,byS={},{}
for _,n in nodes do
	if n.c=="Script" or n.c=="ModuleScript" then
		local nk=n.c..":"..n.l;byN[nk]=byN[nk] or {};ti(byN[nk],n.id)
		if #n.cl>=40 then local sk=n.c..":"..n.cl;byS[sk]=byS[sk] or {};ti(byS[sk],n.id) end
	end
end
for _,g in {byN,byS} do for _,ids in g do if #ids>1 then
	table.sort(ids,function(a,b) return rank(nodes[a])>rank(nodes[b]) end)
	for i=2,#ids do local d=nodes[ids[i]];if not d.k and not d.rs then d.rs="duplicate" end end
end end end

for _,n in nodes do
	if not n.rs and not n.k then
		if n.d then n.rs="disabled"
		elseif n.lg and not n.rc then n.rs="legacy_name"
		elseif not n.pr then
			if n.c=="ModuleScript" and not n.rc then n.rs=if isEmpty(n.s) then "empty_script" else "unused_module"
			elseif n.c=="Script" and isEmpty(n.s) then n.rs="empty_script"
			elseif n.c=="Script" and (n.r=="ServerStorage" or n.r=="ReplicatedStorage") and not sf(actBlob,n.n,1,true) then n.rs="dormant_server_script" end
		end
	end
end

local raw={}
for _,c in legC do
	local live=false;for _,n in nodes do if (n.pr or n.rc) and n.i:IsDescendantOf(c.i) then live=true;break end end
	if not live then ti(raw,{i=c.i,r=c.r,rs="legacy_container"}) end
end
for _,n in nodes do if n.rs then ti(raw,{i=n.i,r=n.r,rs=n.rs}) end end
local cands={}
for i,c in raw do
	local cov=false;for j,o in raw do if i~=j and c.i:IsDescendantOf(o.i) then cov=true;break end end
	if not cov then ti(cands,c) end
end
if #cands==0 then print(P.."Backup complete: 0 moved (already clean).");return end

if not bk then bk=Instance.new("Folder");bk.Name=BK;bk.Parent=ss end
local ts=os.date("!%Y-%m-%dT%H:%M:%SZ")
local function uName(p,b) if not p:FindFirstChild(b) then return b end;local k=2;while p:FindFirstChild(b.."__"..k) do k+=1 end;return b.."__"..k end
local function disTree(r)
	if r:IsA("BaseScript") then r:SetAttribute(A.."OriginalDisabled",isDis(r));setDis(r,true) end
	for _,d in r:GetDescendants() do if d:IsA("BaseScript") then d:SetAttribute(A.."OriginalDisabled",isDis(d));setDis(d,true) end end
end

local moved=0
for _,c in cands do
	local x,op=c.i,c.i.Parent
	if op then
		local bkt=bk:FindFirstChild(c.r)
		if not bkt then bkt=Instance.new("Folder");bkt.Name=c.r;bkt.Parent=bk end
		local opP,oN=getPath(op),x.Name
		disTree(x)
		for k,v in {IsEntry=true,OriginalParentPath=opP,OriginalName=oN,OriginalClass=x.ClassName,Reason=c.rs,Timestamp=ts} do x:SetAttribute(A..k,v) end
		x.Name=uName(bkt,oN);x.Parent=bkt;moved+=1
		print(P.."BACKED UP ["..c.rs.."] "..opP.."/"..oN.." -> ServerStorage."..BK.."."..c.r.."."..x.Name)
	end
end
pcall(function() game:GetService("ChangeHistoryService"):SetWaypoint("GridironCleanup_Backup") end)
print(string.format("%sBackup complete: %d item(s) moved to ServerStorage.%s.",P,moved,BK))
