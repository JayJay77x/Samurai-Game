local run=game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(),"Run in Studio edit mode.")
assert(game.PlaceId==113912396823399,"Open Gridiron (113912396823399).")
local ui=game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R08Step")==3,"Run R08c first.")
local hub=ui.MainHub
local S=require(hub.StyleR08)
local U=S.U
local palette={Athletics="C388FF",Passing="71A8FF",Receiving="49E2A1",["Ball Carrier"]="FFA063",Defense="FF7797"}
for _, key in ipairs({"Landscape","Portrait"}) do
	local phone=key=="Portrait"
	local layout=ui.Ratings[key]
	local content=phone and layout.ScrollArea.Content or layout
	local budget=content.Inputs.PointsBudget
	S.corner(budget,12)
	S.outline(budget,"A58137")
	budget.Budget.FontFace=S.head
	S.corner(budget.BudgetMeter)
	S.corner(budget.BudgetMeter.Fill)
	for _, button in ipairs(content.Inputs.RatingCategories:GetChildren()) do
		local color=palette[button:GetAttribute("ChoiceValue")]
		if color then
			local dot=U.new("Frame",button,"CategoryDot",UDim2.new(.5,-3,1,-8),U.size(6,6),color)
			S.corner(dot)
			local cap=button:FindFirstChild("TypeScale")
			if cap and phone then cap.MinTextSize=11 end
		end
	end
	for _, row in ipairs(content.Inputs:GetDescendants()) do
		if not row:GetAttribute("RatingRow") then continue end
		S.surface(row)
		row.Current.FontFace,row.CapValue.FontFace=S.head,S.head
		S.corner(row.Progress)
		S.corner(row.Progress.Fill)
		S.pill(row.Decrease)
		S.pill(row.Increase)
		local outline=row:FindFirstChild("FeaturedOutline")
		if outline then outline:Destroy() end
		local wash=Instance.new("UIGradient",row)
		local color=palette[row.Parent:GetAttribute("TabValue")]
		wash.Color=ColorSequence.new(S.color(color),S.color("52636B"))
		wash.Enabled=row.Name=="Catching"
		wash.Name="R08RatingWash"
		row.Outline.Color=S.color(wash.Enabled and S.white or S.line)
		row.Outline.Thickness=wash.Enabled and 2 or 1
	end
	local panel=content.Context.Inspector
	panel.Callout.BackgroundColor3=S.color("655324")
	panel.Callout.BackgroundTransparency=.19
	S.corner(panel.Callout,12)
	S.surface(panel.SureHands)
	S.pill(panel.SeeBadges)
	local actions=phone and panel or layout.Footer
	S.pill(actions.AutoSpend)
	S.pill(phone and actions.ResetRatings or actions.Reset)
	local look=ui.Look[key]
	local inputs=(phone and look.ScrollArea.Content or look).Inputs
	for _, grid in ipairs(inputs:GetChildren()) do
		if not grid:GetAttribute("TabValue") then continue end
		for _, tile in ipairs(grid:GetChildren()) do
			local index=tile:FindFirstChild("Index")
			if not index then continue end
			index.BackgroundColor3,index.BackgroundTransparency=S.color("26353B"),0
			index.TextColor3,index.TextXAlignment=S.color(S.white),Enum.TextXAlignment.Center
			index.ZIndex=2
			S.corner(index)
			if grid.Name=="HairPicker" then tile:SetAttribute("R08HairTile",tile.Choose:GetAttribute("ChoiceValue")) end
		end
	end
	S.surface(inputs.LookSelection)
	S.pill(inputs.LookSelection.PreviousOption)
	S.pill(inputs.LookSelection.NextOption)
end
local nav=hub.Navigation
local marker="for _, view in ipairs(cameras) do updateCamera(view) end"
local at=assert(nav.Source:find(marker,1,true))
nav.Source=nav.Source:sub(1,at-1)..[=[
for _, row in ipairs(r08RatingRows) do
		local active = row.Name == currentRating
		row.R08RatingWash.Enabled = active
		row.Outline.Thickness = active and 2 or 1
		row.Outline.Color = Color3.fromHex(active and "F3F4E9" or "46585D")
	end
]=].."\t"..nav.Source:sub(at)
at=assert(nav.Source:find("local function refresh()",1,true))
nav.Source=nav.Source:sub(1,at-1)..[=[
local r08RatingRows = {}
for _, row in ipairs(root.Ratings:GetDescendants()) do
	if row:GetAttribute("RatingRow") then table.insert(r08RatingRows, row) end
end
]=]..nav.Source:sub(at)
local scriptNode=Instance.new("LocalScript")
scriptNode.Name="HairThumbsR08"
scriptNode:SetAttribute("GridironR05Managed",true)
scriptNode.Source=[==[
local hub=script.Parent
local U=require(hub.InterfaceR04)
local cosmetic=game:GetService("ReplicatedStorage"):FindFirstChild("GridironCosmetics")
if not cosmetic then return end
local assets={}
local function key(name) return type(name)=="string" and name:lower():gsub("[^%w]","") end
local function add(name,model)
	if typeof(model)=="Instance" and (model:IsA("Model") or model:IsA("Accessory") or model:IsA("BasePart")) and key(name) then
		assets[key(name)]=model
	end
end
local function unpackRows(rows)
	if type(rows)~="table" then return end
	for k,row in pairs(rows) do
		if type(row)=="table" then
			add(row.name or row.Name or row.DisplayName or row.displayName or k,row.model or row.Model or row.instance or row.Instance)
		else add(k,row) end
	end
end
if cosmetic:IsA("ModuleScript") then
	local ok,data=pcall(require,cosmetic)
	if ok and type(data)=="table" then
		local rows=data.items or data.cosmetics or data.catalog or data
		if type(rows)=="table" then unpackRows(rows.Hair or rows.hair or rows.Hairs or rows) end
	end
end
for _, model in ipairs(cosmetic:GetDescendants()) do
	local category=model:GetAttribute("Category") or model.Parent.Name
	if key(category)=="hair" or key(category)=="hairs" then
		add(model:GetAttribute("DisplayName") or model.Name,model)
	end
end
local function display(tile,asset)
	local ok,model=pcall(function() return asset:Clone() end)
	if not ok or not model then return end
	for _, node in ipairs(model:GetDescendants()) do
		if node:IsA("LuaSourceContainer") then node:Destroy()
		elseif node:IsA("BasePart") then node.Anchored,node.CanCollide=true,false end
	end
	local holder=Instance.new("Model")
	model.Parent=holder
	if not holder:FindFirstChildWhichIsA("BasePart",true) then holder:Destroy(); return end
	local cf,size=holder:GetBoundingBox()
	local view=U.new("ViewportFrame",tile,"CatalogThumbnail",UDim2.fromScale(.06,.12),UDim2.fromScale(.88,.61),"273741")
	view.ZIndex=1
	holder.Parent=view
	local camera=Instance.new("Camera",view)
	camera.FieldOfView=36
	camera.CFrame=CFrame.lookAt(cf.Position+Vector3.new(.40,.22,1)*math.max(size.X,size.Y,size.Z)*2.5,cf.Position)
	view.CurrentCamera=camera
	tile.Choose.ZIndex=3
end
for _, tile in ipairs(hub.Parent.Look:GetDescendants()) do
	local asset=assets[key(tile:GetAttribute("R08HairTile"))]
	if asset then pcall(display,tile,asset) end
end
]==]
scriptNode.Parent=hub
ui:SetAttribute("R08Step",4)
print("Gridiron R08d: category, rating, badge and look details.")
