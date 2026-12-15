-- 00_audit_unused_scripts.lua | Gridiron Static Audit (Read-Only, Edit Mode, <8KB)
-- Scans ServerScriptService, ServerStorage, ReplicatedStorage, Workspace. Never touches StarterGui.
local ROOTS = { "ServerScriptService", "ServerStorage", "ReplicatedStorage", "Workspace" }
local CROOTS = { "StarterPlayer", "StarterPack", "StarterGui" }
local BK, P = "GridironBackups", "[GridironCleanup] "
local sg, sm, sf, sl, gm, ti, sb = string.gsub, string.match, string.find, string.lower, string.gmatch, table.insert, string.sub
local function toSet(s) local t = {}; for w in gm(s, "%S+") do t[w] = true end; return t end
local PROT_EX = toSet("parkbuilder citycenter gridironanimationbuilder matchactionanimator monetizationconfig monetizationserver matchmodeconfig matchmoderouter promocodeconfig promocodeserver gridironcosmetics cosmeticsserver matchservice movementservice")
local PROT_PF = { "matchmaking", "gridironrig", "gridiron" }
local LEG_TK = toSet("old legacy deprecated unused backup bak archive archived obsolete temp tmp copy")
local function svc(n) local ok, s = pcall(function() return game:GetService(n) end); return if ok then s else nil end
local function isDis(x)
	if not x:IsA("BaseScript") then return false end
	local okD, d = pcall(function() return x.Disabled end); if okD and type(d) == "boolean" then return d end
	local okE, e = pcall(function() return x.Enabled end); return okE and type(e) == "boolean" and not e
end
local function getSrc(x) local ok, s = pcall(function() return x.Source end); return if ok and type(s) == "string" then s else "" end
local function getPath(x) local p, c = {}, x; while c and c ~= game do ti(p, 1, c.Name); c = c.Parent end; return table.concat(p, "/") end
local function isLeg(nm)
	if sm(nm, "%s*%(%d+%)$") or sm(sl(nm), "%.bak$") then return true end
	local s = (sg((sg(nm, "([%l%d])(%u)", "%1 %2")), "(%u+)(%u%l)", "%1 %2"))
	for t in gm(sl((sg(s, "[^%w]+", " "))), "%S+") do if LEG_TK[t] then return true end end
	return false
end
local function isProt(nm)
	if isLeg(nm) then return false end
	local low = sl(nm); if PROT_EX[low] then return true end
	for _, p in PROT_PF do if sb(low, 1, #p) == p then return true end end
	return false
end
local function stripCmt(s) return (sg((sg(s, "%-%-%[(=*)%[.-%]%1%]", "")), "%-%-[^\n]*", "")) end
local function isEmpty(src) local c = sl((sg(stripCmt(src), "%s+", ""))); return c == "" or c == 'print("helloworld!")' or c == "print('helloworld!')" end
local function lastTgt(e)
	local l = nil
	for q in gm(e, '["\']([%w_%- ]+)["\']') do l = q end; if l then return l end
	for id in gm(e, "[%w_]+") do if id ~= "script" and id ~= "Parent" and id ~= "game" then l = id end end
	return l
end
local function parseReqs(src)
	local c, al, out, seen = stripCmt(src), {}, {}, {}
	for v, rhs in gm(c, "local%s+([%w_]+)%s*=%s*([^\n;]+)") do local t = lastTgt(rhs); if t then al[v] = t end end
	local i = 1
	while true do
		local s, e = sf(c, "require%s*%(", i); if not s then break end
		local d, p = 1, e + 1
		while p <= #c and d > 0 do local ch = sb(c, p, p); if ch == "(" then d += 1 elseif ch == ")" then d -= 1 end; p += 1 end
		local tr = sm(sb(c, e + 1, p - 2), "^%s*(.-)%s*$") or ""
		local t = al[tr] or lastTgt(tr)
		if t then local low = sl(t); if not seen[low] then seen[low] = true; ti(out, low) end end
		i = p
	end
	return out
end

local ss = svc("ServerStorage")
local bk = if ss then ss:FindFirstChild(BK) else nil
local nodes, mods, legC = {}, {}, {}
for _, rN in ROOTS do
	local root = svc(rN)
	if root then
		for _, inst in root:GetDescendants() do
			if not (bk and (inst == bk or inst:IsDescendantOf(bk))) then
				local c = inst.ClassName
				if c == "Script" or c == "ModuleScript" or c == "LocalScript" then
					local s, d, lg, k = getSrc(inst), isDis(inst), isLeg(inst.Name), inst:GetAttribute("GridironKeep") == true
					local id = #nodes + 1
					local n = { id = id, i = inst, n = inst.Name, l = sl(inst.Name), c = c, r = rN, p = getPath(inst), s = s, cl = (sg(stripCmt(s), "%s+", "")), d = d, lg = lg, pr = k or (not d and isProt(inst.Name)), k = k, rq = parseReqs(s), rc = false, rs = nil, dt = nil }
					nodes[id] = n
					if c == "ModuleScript" then mods[n.l] = mods[n.l] or {}; ti(mods[n.l], id) end
				elseif (c == "Folder" or c == "Model") and isLeg(inst.Name) and inst:GetAttribute("GridironKeep") ~= true then
					ti(legC, { i = inst, r = rN, p = getPath(inst) })
				end
			end
		end
	end
end

local q, actSrc = {}, {}
local function enq(low) local ids = mods[low]; if ids then for _, mid in ids do if not nodes[mid].rc then nodes[mid].rc = true; ti(q, mid) end end end end
for _, n in nodes do
	if n.pr or (n.c == "Script" and not n.d and not n.lg and (n.r == "ServerScriptService" or n.r == "Workspace")) or (n.c == "LocalScript" and not n.d and not n.lg) then
		n.rc = true; ti(q, n.id); ti(actSrc, stripCmt(n.s))
	end
end
for _, cN in CROOTS do
	local cr = svc(cN)
	if cr then for _, inst in cr:GetDescendants() do if inst:IsA("LuaSourceContainer") and not isDis(inst) then local s = getSrc(inst); ti(actSrc, stripCmt(s)); for _, r in parseReqs(s) do enq(r) end end end end
end
local h = 1; while h <= #q do for _, r in nodes[q[h]].rq do enq(r) end; h += 1 end
local actBlob = table.concat(actSrc, "\n")

local function rank(n)
	return (if n.pr then 1000 else 0) + (if n.rc then 500 else 0) + (if not n.d then 200 else 0) + (if not n.lg then 100 else 0) + (if n.r == "ServerScriptService" then 50 elseif n.r == "ReplicatedStorage" then 40 else 0) - #n.p * 0.01
end
local byN, byS = {}, {}
for _, n in nodes do
	if n.c == "Script" or n.c == "ModuleScript" then
		local nk = n.c .. ":" .. n.l; byN[nk] = byN[nk] or {}; ti(byN[nk], n.id)
		if #n.cl >= 40 then local sk = n.c .. ":" .. n.cl; byS[sk] = byS[sk] or {}; ti(byS[sk], n.id) end
	end
end
local function markDupes(g)
	for _, ids in g do if #ids > 1 then
		table.sort(ids, function(a, b) return rank(nodes[a]) > rank(nodes[b]) end)
		for i = 2, #ids do local d = nodes[ids[i]]; if not d.k and not d.rs then d.rs = "duplicate"; d.dt = "dup of " .. nodes[ids[1]].p end end
	end end
end
markDupes(byN); markDupes(byS)

for _, n in nodes do
	if not n.rs and not n.k then
		if n.d then n.rs = "disabled"
		elseif n.lg and not n.rc then n.rs = "legacy_name"
		elseif not n.pr then
			if n.c == "ModuleScript" and not n.rc then n.rs = if isEmpty(n.s) then "empty_script" else "unused_module"
			elseif n.c == "Script" and isEmpty(n.s) then n.rs = "empty_script"
			elseif n.c == "Script" and (n.r == "ServerStorage" or n.r == "ReplicatedStorage") and not sf(actBlob, n.n, 1, true) then n.rs = "dormant_server_script" end
		end
	end
end

local flagC = {}
for _, c in legC do
	local live = false
	for _, n in nodes do if (n.pr or n.rc) and n.i:IsDescendantOf(c.i) then live = true; break end end
	if not live then ti(flagC, c) end
end

local cts, pCt, rCt, cCt = {}, 0, 0, #flagC
if #flagC > 0 then cts.legacy_container = #flagC end
for _, n in nodes do if n.pr then pCt += 1 end; if n.rc then rCt += 1 end; if n.rs then cCt += 1; cts[n.rs] = (cts[n.rs] or 0) + 1 end end
print(P .. "=== STATIC DEPENDENCY AUDIT (READ-ONLY) ===")
print(string.format("%sScanned: %d | Protected: %d | Active/Required: %d | Candidates: %d", P, #nodes, pCt, rCt, cCt))
print(P .. "StarterGui was NOT modified (read-only require scan only).")
for k, v in cts do print(string.format("%s  %s: %d", P, k, v)) end
for _, n in nodes do if n.rs then print(string.format("%sCANDIDATE [%s] %s %s%s", P, n.rs, n.c, n.p, if n.dt then " (" .. n.dt .. ")" else "")) end end
for _, c in flagC do print(string.format("%sCANDIDATE [legacy_container] %s %s", P, c.i.ClassName, c.p)) end
if cCt == 0 then print(P .. "No unused scripts or legacy leftovers found.") end
print(P .. "=== END AUDIT ===")
