local run=game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(),"Run in Studio edit mode.")
assert(game.PlaceId==113912396823399,"Open Gridiron (113912396823399).")
local ui=game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R09Step")==2,"Run R09b first.")
local hub=ui.MainHub
local S=require(hub.StyleR08)
local U=S.U
local source=game:GetService("StarterPlayer"):FindFirstChild("StarterCharacter")
local poses={
	{rightshoulder={-59,-14,-20},rightelbow={-48,0,0},leftshoulder={33,0,13},rightthigh={-23,0,0},leftthigh={20,0,0},leftknee={29,0,0},waist={8,-15,3}},
	{rightshoulder={-42,-32,-29},rightelbow={-94,0,0},leftshoulder={-38,32,27},leftelbow={-91,0,0},waist={0,-11,0}},
	{rightshoulder={-14,-8,-17},rightelbow={-55,0,0},leftshoulder={3,8,8},waist={0,22,-4},neck={-5,-11,2}},
	{rightshoulder={-117,-8,-19},rightelbow={-16,0,0},leftshoulder={-116,10,19},leftelbow={-21,0,0},waist={-4,9,-4},neck={-7,-9,0}},
}
local lights={"B8F8D0","FFE1A6","FFCBCA","B4CCFF"}
local function posedClone(id)
	if not source or not source:IsA("Model") or not source.Archivable then return end
	local clone=source:Clone()
	if not clone then return end
	local root=clone:FindFirstChild("HumanoidRootPart",true)
	if not root or not root:IsA("BasePart") then clone:Destroy(); return end
	local tree={}
	for _, node in ipairs(clone:GetDescendants()) do
		if node:IsA("LuaSourceContainer") or node:IsA("Sound") or node:IsA("Animator") or node:IsA("BillboardGui") then
			node:Destroy()
		elseif node:IsA("BasePart") then
			node.Anchored,node.CanCollide,node.CanTouch,node.CanQuery=true,false,false,false
		elseif (node:IsA("Motor6D") or node:IsA("Weld")) and node.Part0 and node.Part1 then
			tree[node.Part0]=tree[node.Part0] or {}
			table.insert(tree[node.Part0],node)
		end
	end
	local humanoid=clone:FindFirstChildWhichIsA("Humanoid")
	if humanoid then humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None end
	local visited={}
	local function position(part)
		if visited[part] then return end
		visited[part]=true
		for _, joint in ipairs(tree[part] or {}) do
			local key=joint.Name:lower():gsub("[^%a]","")
			local alias=key=="righthip" and "rightthigh" or key=="lefthip" and "leftthigh" or key
			local r=poses[id][alias]
			local offset=joint.C0
			if r then offset*=CFrame.Angles(math.rad(r[1]),math.rad(r[2]),math.rad(r[3])) end
			if not visited[joint.Part1] then
				joint.Part1.CFrame=part.CFrame*offset*joint.C1:Inverse()
				position(joint.Part1)
			end
		end
	end
	position(root)
	return clone
end
local function part(parent,name,hex,size,position)
	local p=Instance.new("Part")
	p.Name,p.Color,p.Size,p.CFrame=name,S.color(hex),size,position
	p.Anchored,p.CanCollide,p.CastShadow=true,false,false
	p.Parent=parent
	return p
end
local function portrait(card,id,clone)
	local cf,size=clone:GetBoundingBox()
	local h=math.max(size.Y,1)
	local view=U.new("ViewportFrame",card,"PortraitR09",UDim2.fromScale(.14,0),UDim2.fromScale(.86,.93))
	view.ZIndex=2
	view.Ambient,view.LightColor=S.color("818CA6"),S.color(lights[id])
	view.LightDirection=Vector3.new(-.68,-.75,-.63)
	local scene=Instance.new("WorldModel",view)
	scene.Name="CardSet"
	clone.Parent=scene
	local eye=cf.Position+Vector3.new(0,h*(id==3 and .23 or .05),0)
	local camera=Instance.new("Camera",view)
	camera.FieldOfView=35
	local distance=h*(id==3 and 1.23 or id==4 and 1.8 or 1.67)
	camera.CFrame=CFrame.lookAt(eye+Vector3.new(id==2 and .30 or .40,.10,-1)*distance,eye)
	view.CurrentCamera=camera
	if id==1 then
		local groundY=cf.Position.Y-size.Y*.5
		local ground=part(scene,"Turf","28483A",Vector3.new(h*1.4,.07,h*1.04),CFrame.new(cf.Position.X,groundY-.035,cf.Position.Z))
		ground.Material=Enum.Material.Grass
		for stripe=-2,2 do
			part(scene,"MowStripe",stripe%2==0 and "385A43" or "294B3B",
				Vector3.new(h*.22,.025,h),ground.CFrame*CFrame.new(stripe*h*.23,.045,0))
		end
		local hand=clone:FindFirstChild("RightHand") or clone:FindFirstChild("Right Arm")
		if hand and hand:IsA("BasePart") then
			local ball=part(scene,"Football","885333",Vector3.new(h*.165,h*.098,h*.098),
				hand.CFrame*CFrame.new(-h*.04,-h*.014,-h*.047)*CFrame.Angles(0,0,-.52))
			ball.Shape=Enum.PartType.Ball
		end
	end
	return view
end
local rendered=0
for _, card in ipairs(hub:GetDescendants()) do
	local i=card:GetAttribute("R09Card")
	if not i then continue end
	card.TitleScrim.ZIndex=3
	local ok, clone=pcall(posedClone,i)
	if ok and clone then
		local built=pcall(portrait,card,i,clone)
		if built then
			rendered+=1
			card.ArtR09.FallbackSilhouette.Visible=false
			local fallback=card:FindFirstChild("Render")
			if fallback then fallback.Visible=false end
		else
			local incomplete=card:FindFirstChild("PortraitR09")
			if incomplete then incomplete:Destroy() end
			clone:Destroy()
		end
	end
end
local client=Instance.new("LocalScript")
client.Name="HubMotionR09"
client:SetAttribute("GridironR05Managed",true)
client.Source=[==[
local tween=game:GetService("TweenService")
local info=TweenInfo.new(.19,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
for _, card in ipairs(script.Parent:GetDescendants()) do
	if not card:GetAttribute("R09Card") then continue end
	local hit
	for _, node in ipairs(card:GetChildren()) do
		if node:IsA("TextButton") and node:GetAttribute("Action") then hit=node; break end
	end
	if not hit then continue end
	local art=card:FindFirstChild("PortraitR09") or (card:FindFirstChild("Render") and card.Render.Visible and card.Render) or card.ArtR09
	local scale=Instance.new("UIScale",art)
	local current,mouse,selected
	local function update()
		if current then current:Cancel() end
		current=tween:Create(scale,info,{Scale=(mouse or selected) and 1.035 or 1})
		current:Play()
	end
	hit.MouseEnter:Connect(function() mouse=true; update() end)
	hit.MouseLeave:Connect(function() mouse=false; update() end)
	hit.SelectionGained:Connect(function() selected=true; update() end)
	hit.SelectionLost:Connect(function() selected=false; update() end)
end
]==]
client.Parent=hub
ui:SetAttribute("R09Step",3)
print(("R09: %d/8 cloned portraits; other cards use fallback art."):format(rendered))
