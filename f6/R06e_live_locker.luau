local run=game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(),"Run in Studio edit mode.")
assert(game.PlaceId==113912396823399,"Open Gridiron (113912396823399).")
local ui=game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R06Step")==3,"Run R06d first.")
ui.MainHub.Wardrobe.Source=[==[
local hub=script.Parent
local API=require(hub.LiveR06)
local locker=hub.Parent.Locker
local panels={locker.Landscape.Wardrobe,locker.Portrait.Scroll.Wardrobe}
local groups={hair="Hair",hairs="Hair",tops="Tops",top="Tops",bottoms="Bottoms",bottom="Bottoms",
	shoes="Shoes",shoe="Shoes",accessory="Accessories",accessories="Accessories"}
local catalog,equipped={},{}
local tab,page="Hair",1
local loaded,loading,busy=false,false,false
local function status(copy)
	for _, p in ipairs(panels) do p.WardrobeInfo.Text=copy end
end
local function paint()
	local items=catalog[tab] or {}
	local pages=math.max(1,math.ceil(#items/10))
	page=math.clamp(page,1,pages)
	for _, p in ipairs(panels) do
		p.Selection.Text=pages>1 and ("%s %d/%d"):format(tab,page,pages) or tab
		for i=1,10 do
			local item=items[(page-1)*10+i]
			local b=p["Item"..i]
			b.Visible,b.Text=item~=nil,item and item.name or ""
			b.BackgroundColor3=Color3.fromHex(item and equipped[tab]==item.id and "32694F" or "26333B")
		end
		for _, b in ipairs(p:GetChildren()) do
			local key=b:GetAttribute("WardrobeTab")
			if key then b.BackgroundColor3=Color3.fromHex(key==tab and "32694F" or "26333B") end
			if b:GetAttribute("WardrobeColor") then b.Visible=false end
			if b:GetAttribute("WardrobeCycle") then b.Visible=pages>1 end
		end
	end
end
local function ingest(response)
	if type(response)~="table" or API.accepted(response)==false then return false end
	local rows=response.items or response.cosmetics or response.catalog or response.free or response
	if type(rows)~="table" then return false end
	local mapped={}
	local count=0
	local function add(row,fallback,key)
		if type(row)~="table" or row.free==false or row.isFree==false or row.Free==false then return end
		local tag=row.category or row.Category or row.kind or row.type or row.Type or fallback
		local group=type(tag)=="string" and groups[tag:lower()]
		local id=row.id or row.Id or row.ID or row.cosmeticId or (type(key)=="string" and key or nil)
		local name=row.name or row.Name or row.displayName or row.DisplayName or row.label
		if not group or (type(id)~="string" and type(id)~="number") or type(name)~="string" then return end
		mapped[group]=mapped[group] or {}
		table.insert(mapped[group],{id=id,name=name,category=tag})
		count+=1
	end
	for key, row in pairs(rows) do
		if type(key)=="string" and groups[key:lower()] and type(row)=="table" then
			for itemKey,item in pairs(row) do add(item,key,itemKey) end
		else
			add(row,nil,key)
		end
	end
	if count==0 then return false end
	for _, items in pairs(mapped) do
		table.sort(items,function(a,b) return a.name==b.name and tostring(a.id)<tostring(b.id) or a.name<b.name end)
	end
	catalog=mapped
	paint()
	return true
end
local function importStatic()
	local root=API.cosmetics()
	if not root then return false end
	if root:IsA("ModuleScript") then
		local ok, data=pcall(require,root)
		return ok and ingest(data)
	end
	local rows={}
	for _, n in ipairs(root:GetDescendants()) do
		local id=n:GetAttribute("CosmeticId") or n:GetAttribute("Id")
		if id and (n:GetAttribute("Free")==true or n:GetAttribute("IsFree")==true) then
			table.insert(rows,{id=id,name=n:GetAttribute("DisplayName") or n.Name,
				category=n:GetAttribute("Category") or n.Parent.Name})
		end
	end
	return ingest(rows)
end
local function ask(remote,reply,...)
	if not remote then reply(false); return end
	local connection
	if remote:IsA("RemoteEvent") then
		connection=remote.OnClientEvent:Connect(function(result)
			if not connection then return end
			connection:Disconnect()
			connection=nil
			reply(true,result)
		end)
	end
	local ok,result=API.call(remote,...)
	if remote:IsA("RemoteFunction") then reply(ok,result)
	elseif not ok and connection then connection:Disconnect(); connection=nil; reply(false)
	elseif connection then
		task.delay(10,function()
			if connection then connection:Disconnect(); connection=nil; reply(false) end
		end)
	end
end
local function load()
	if loaded or loading then return end
	loading=true
	status("Loading free cosmetics…")
	ask(API.endpoint("GetFreeCosmetics"),function(ok, data)
		loaded=(ok and ingest(data)) or importStatic()
		loading=false
		status(loaded and "FREE STARTER ITEMS" or "Catalog unavailable. Select a tab to retry.")
	end)
end
local function equip(item)
	if not item or busy then return end
	local remote=API.endpoint("EquipCosmetic")
	if not remote then status("Equip service unavailable."); return end
	busy=true
	status("Equipping…")
	local function reply(ok,result)
		busy=false
		local accepted=ok and API.accepted(result)
		if accepted==true then
			local group=groups[item.category:lower()]
			equipped[group]=item.id
			paint()
			status("Equipped: "..item.name)
		else
			status(ok and accepted==false and "Cosmetic could not be equipped." or "No equip confirmation received.")
		end
	end
	if hub.LiveR06:GetAttribute("EquipCategoryFirst")==true then ask(remote,reply,item.category,item.id)
	else ask(remote,reply,item.id) end
end
for _, p in ipairs(panels) do
	for _, b in ipairs(p:GetChildren()) do
		if b:IsA("TextButton") then
			b.Activated:Connect(function()
				local key,delta,i=b:GetAttribute("WardrobeTab"),b:GetAttribute("WardrobeCycle"),b:GetAttribute("WardrobeItem")
				if key then tab,page=key,1; paint(); load()
				elseif delta then page+=delta; paint()
				elseif i then equip((catalog[tab] or {})[(page-1)*10+i]) end
			end)
		end
	end
end
locker:GetPropertyChangedSignal("Enabled"):Connect(function()
	if locker.Enabled then task.defer(load) end
end)
paint()
if locker.Enabled then load() end
]==]
ui:SetAttribute("R06Step",4)
print("Gridiron R06e: live free cosmetics and equip wiring installed; authored preview is not repainted.")
