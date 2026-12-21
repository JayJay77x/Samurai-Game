-- Edit mode: install GridironUIModules.CreatorStep4.
local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local src = [=[
local RS = game:GetService("ReplicatedStorage")
local D = require(script.Parent:WaitForChild("CreatorData"))
local UI = require(script.Parent:WaitForChild("CreatorUI"))
local Preview = require(script.Parent:WaitForChild("CreatorPreview"))
local U,V,C = UDim2.new, UDim2.fromOffset, UI.C
local M = {}

function M.getHairNames()
	local out, root = {}, RS:FindFirstChild("GridironCosmetics")
	local hf = root and root:FindFirstChild("Hairs")
	if hf then
		for _, ch in ipairs(hf:GetChildren()) do table.insert(out, ch.Name) end
	end
	table.sort(out)
	if not table.find(out,"NONE") then table.insert(out,"NONE") end
	return out
end

local function label(name)
	return string.upper((string.gsub(name,"(%l)(%u)","%1 %2")))
end

function M.renderStep4(host, st, det, hairs, sync, emit, render)
	local function change(key,index)
		st[key] = index
		sync()
		emit()
		render()
	end
	local th = st.mobile and 56 or 42
	for i,key in ipairs({"SKIN","HAIR","EYEBROWS"}) do
		UI.pill(host,key,U((i-1)/3,4,0,3),U(1/3,-11,0,th),st.lookTab==key,function()
			st.lookTab, st.zoom, st.lookPage = key, "FACE", nil
			host.CanvasPosition = Vector2.zero
			render()
		end,15)
	end
	local hair,skin = st.lookTab=="HAIR",st.lookTab=="SKIN"
	local y = th+18
	if hair then
		for i,col in ipairs(D.HAIR_COLORS) do
			local side = st.mobile and 54 or 42
			local b = UI.box(host,"Tint",U((i-1)/#D.HAIR_COLORS,8,0,y),V(side,side),col,99,function()
				change("hairColIdx",i)
			end)
			UI.T.stroke(b,i==st.hairColIdx and C.textPrimary or C.borderStrong,i==st.hairColIdx and 3 or 1)
		end
		y += th+16
	end
	local list = hair and hairs or skin and D.SKINS or D.BROWS
	local key = hair and "hairIdx" or skin and "skinIdx" or "browIdx"
	local cols = hair and not st.mobile and 4 or 3
	local available = st.listHeight-y-3
	local rows = math.ceil(#list/cols)
	local paging = rows*96 > available
	if paging then rows = math.max(1,math.floor((available-th-10)/96)) end
	local pitch = math.clamp(math.floor((available-(paging and th+10 or 0))/rows),92,146)
	local count = rows*cols
	local pages = math.ceil(#list/count)
	local page = math.clamp(st.lookPage or math.ceil(st[key]/count),1,pages)
	if pages>1 then
		UI.pager(host,y+pitch*rows,th,page,pages,function(value)
			st.lookPage = value
			render()
		end)
	end
	for i=(page-1)*count+1,math.min(page*count,#list) do
		local op = list[i]
		local on = st[key]==i
		local b = UI.card(host,tostring(i),U(((i-1)%cols)/cols,4,0,y+math.floor(((i-1)%count)/cols)*pitch),
			U(1/cols,-12,0,pitch-10),on,function() change(key,i) end)
		local name = hair and label(op) or skin and op.n or string.upper(op.name)
		if not hair then
			local swatch = UI.box(b,"Swatch",U(0.5,-22,0,skin and 8 or 24),V(44,skin and 40 or 11),skin and op.c or op.col,20)
			UI.T.stroke(swatch,C.borderStrong)
		end
		if hair and not on then UI.gradient(b,Color3.fromHex("#435168"),C.bgCharcoal,90) end
		local preview = hair and op~="NONE" and Preview.thumbnail(b,op,D.HAIR_COLORS[st.hairColIdx])
		local inset = hair and (preview and pitch-36 or 0) or 48
		UI.text(b,name,V(8,inset),U(1,-16,1,-inset),14,
			on and C.greenBright or C.textPrimary,"Label",Enum.TextXAlignment.Center)
	end
	local p = UI.detail(det,"PLAYER PREVIEW","YOUR LOOK","Drag to rotate. Face view hides headgear so you can see your look.")
	for i,mode in ipairs({"FULL","FACE"}) do
		UI.pill(p,mode=="FULL" and "FULL BODY" or mode,U((i-1)/2,2,0,3),U(0.5,-9,0,th),st.zoom==mode,function()
			st.zoom = mode
			render()
		end,14)
	end
	UI.pill(p,"RANDOMIZE LOOK",V(2,th+14),U(1,-9,0,th),false,function()
		st.skinIdx,st.hairIdx = math.random(#D.SKINS),math.random(#hairs)
		st.lookPage = nil
		st.browIdx = math.random(#D.BROWS)
		change("hairColIdx",math.random(#D.HAIR_COLORS))
	end,14)
	local colors = {"Black","Espresso","Brown","Blond","Auburn","Silver"}
	local summary = {
		{"HAIR",label(hairs[st.hairIdx]),D.HAIR_COLORS[st.hairColIdx]},
		{"HAIR COLOR",colors[st.hairColIdx],D.HAIR_COLORS[st.hairColIdx]},
		{"SKIN",D.SKINS[st.skinIdx].n,D.SKINS[st.skinIdx].c},
		{"EYEBROWS",D.BROWS[st.browIdx].name,D.BROWS[st.browIdx].col},
	}
	local summaryPitch = st.mobile and 61 or math.clamp(math.floor((st.detailHeight-120)/4),56,85)
	for i,row in ipairs(summary) do
		if st.mobile and row[1]~=st.lookTab then continue end
		local tab = i==2 and "HAIR" or row[1]
		local top = st.mobile and th*2+23 or th*2+32+(i-1)*summaryPitch
		local b = UI.card(p,row[1],V(3,top),U(1,-12,0,summaryPitch-9),st.lookTab==tab and i~=2,function()
			st.lookTab,st.zoom,st.lookPage = tab,"FACE",nil
			host.CanvasPosition = Vector2.zero
			render()
		end)
		local dot = UI.box(b,"Swatch",U(0,14,0.5,-15),V(30,30),row[3],15)
		UI.T.stroke(dot,C.borderStrong)
		UI.text(b,row[1],V(57,4),U(1,-70,0.4,0),12,C.textMuted)
		UI.text(b,string.upper(row[2]),U(0,57,0.4,0),U(1,-70,0.52,0),18,nil,"Display")
	end
end
local SKIN = { Head = 1, LeftUpperArm = 1, LeftLowerArm = 1, LeftHand = 1, RightUpperArm = 1, RightLowerArm = 1, RightHand = 1, LeftLowerLeg = 1, RightLowerLeg = 1 }
function M.applyLookToModel(rig: Instance?, sc: Color3, hn: string, hc: Color3, bc: Color3)
	if not rig then return end
	local cos = RS:FindFirstChild("GridironCosmetics")
	local sM, hM = cos and cos:FindFirstChild("SkinToneUtil"), cos and cos:FindFirstChild("HairEquipUtil")
	if sM and sM:IsA("ModuleScript") then local ok, u = pcall(require, sM); if ok and u and u.SetSkinTone then pcall(u.SetSkinTone, rig, sc, true) end
	else for _, c in ipairs(rig:GetChildren()) do if c:IsA("BodyColors") then c:Destroy() elseif c:IsA("BasePart") and SKIN[c.Name] and c:GetAttribute("GDGarmentCovered") ~= true then c.Color = sc; c.Material = Enum.Material.SmoothPlastic end end end
	for _, d in ipairs(rig:GetDescendants()) do if d:IsA("BasePart") and string.find(string.lower(d.Name), "brow", 1, true) then d.Color = bc; d.Material = Enum.Material.SmoothPlastic end end
	if hM and hM:IsA("ModuleScript") then
		local ok, h = pcall(require, hM)
		if ok and h and h.EquipHair then pcall(h.EquipHair, rig, hn, hc) end
	end
end

-- CosmeticsServer shares a 0.2s cooldown across categories. Send only the latest pair.
local pending
local interval = 0.3
function M.fireLookRemotes(sn: string, sc: Color3, hn: string, hc: Color3)
	local eq = RS:FindFirstChild("EquipCosmetic")
	if pending then task.cancel(pending); pending = nil end
	if not eq or not eq:IsA("RemoteEvent") then return end
	pending = task.delay(interval,function()
		pending = task.delay(interval,function()
			pending = nil
			if eq.Parent then eq:FireServer("SkinTone",sn,sc) end
		end)
		if eq.Parent then eq:FireServer("Hair",hn,hc) end
	end)
end

return M
]=]

local m = mods:FindFirstChild("CreatorStep4") or Instance.new("ModuleScript")
m.Name = "CreatorStep4"
m.Source = src
m.Parent = mods
print("[Gridiron] Installed CreatorStep4")
