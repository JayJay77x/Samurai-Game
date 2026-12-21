local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local ui = game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R04Step") == 5, "Run R04e first.")
local storage = game:GetService("ReplicatedStorage")
local remote = storage:FindFirstChild("GridironWardrobeRequest") or Instance.new("RemoteEvent")
assert(remote:IsA("RemoteEvent"), "GridironWardrobeRequest must be a RemoteEvent.")
remote.Name,remote.Parent = "GridironWardrobeRequest",storage
local scriptNode = Instance.new("LocalScript")
scriptNode.Name = "Wardrobe"
scriptNode.Source = [==[
local ui = script.Parent.Parent
local remote = game:GetService("ReplicatedStorage"):WaitForChild("GridironWardrobeRequest")
local catalog = {
	Hair={"Buzz Cut","Waves","Low Fade","Afro","Dreads","Cornrows","Mini Twists","Flat Top","Curly Top","Man Bun"},
	Tops={"Practice Tee","League Hoodie","Compression Top"},
	Bottoms={"Slate Shorts","Harbor Shorts","Night Pants"},
	Shoes={"Chalk Cleats","Black Cleats","Harbor Cleats"},
	Accessories={"None","White Wrist Tape","Black Wrist Tape"},
}
local colors = {"29201C","634538","A97449","7A3928"}
local picks = {Hair=1,Tops=1,Bottoms=1,Shoes=1,Accessories=1}
local tab, swatch = "Hair",1
local function color(s) return Color3.fromHex(s) end
local function detail(group, anchor, shape, size, offset, tone, angle)
	local p = Instance.new("Part")
	p.Name = "Detail"
	p.Shape,p.Size,p.Color,p.Material = shape,size,tone,Enum.Material.SmoothPlastic
	p.CanCollide,p.CanQuery,p.CanTouch,p.Massless = false,false,false,true
	p.CFrame = anchor.CFrame*CFrame.new(offset)*(angle or CFrame.new())
	p.Parent = group
	local weld = Instance.new("WeldConstraint",p)
	weld.Part0,weld.Part1 = anchor,p
end
local function hair(group,head,style)
	local x,y,z = head.Size.X,head.Size.Y,head.Size.Z
	local ball,block,cylinder = Enum.PartType.Ball,Enum.PartType.Block,Enum.PartType.Cylinder
	local tone = color(colors[swatch])
	local function make(shape,sx,sy,sz,ox,oy,oz,angle)
		detail(group,head,shape,Vector3.new(x*sx,y*sy,z*sz),Vector3.new(x*ox,y*oy,z*oz),tone,angle)
	end
	local cap = ({.23,.30,.39,.64,.37,.23,.39,.52,.53,.31})[style]
	make(style == 8 and block or ball,.89,cap,.86,0,.43,0)
	if style == 2 or style == 6 then
		for i=-2,2 do
			make(ball,.14,style==2 and .10 or .17,.74,i*.15,.49,0)
		end
	elseif style == 5 or style == 7 then
		for i=1,12 do
			local a = i*math.pi/6
			local length = style==5 and (.49+(i%3)*.11) or (.21+(i%3)*.05)
			make(cylinder,length,.13,.13,math.cos(a)*.42,.43-length*.40,math.sin(a)*.43,CFrame.Angles(0,0,math.pi/2))
		end
	elseif style == 4 or style == 9 then
		for i=1,9 do
			local a = i*math.pi*2/9
			local s = style==4 and .36 or .26
			make(ball,s,s,s,math.cos(a)*.30,.56+(i%2)*.07,math.sin(a)*.31)
		end
	elseif style == 10 then
		make(ball,.30,.34,.31,0,.65,.30)
	end
end

local function outfit(view)
	local stage = view:FindFirstChild("Stage")
	if not stage then return end
	local rig
	for _, node in ipairs(stage:GetChildren()) do
		if node:IsA("Model") and node:FindFirstChildWhichIsA("Humanoid") then rig=node; break end
	end
	if not rig then return end
	local old = rig:FindFirstChild("LockerDetails")
	if old then old:Destroy() end
	local group = Instance.new("Folder",rig)
	group.Name = "LockerDetails"
	local head = rig:FindFirstChild("Head",true)
	if head and head:IsA("BasePart") then hair(group,head,picks.Hair) end
	local tee = color(({"6E8781","28463C","374355"})[picks.Tops])
	local pants = color(({"4C535C","29514A","151C26"})[picks.Bottoms])
	local shoe = color(({"D8DCD0","24272A","4B897A"})[picks.Shoes])
	for _, p in ipairs(rig:GetDescendants()) do
		local n = p.Name:lower()
		if p:IsA("BasePart") and not p:IsDescendantOf(group) then
			if n:find("helmet") or (p:IsA("MeshPart") and p.Parent.Name:lower():find("helmet")) then
				p.Transparency = 1
			elseif n == "uppertorso" or n == "torso" or n:find("upperarm") then
				p.Color,p.Material = tee,Enum.Material.Fabric
				if (n == "uppertorso" or n == "torso") and picks.Tops == 2 then
					detail(group,p,Enum.PartType.Ball,Vector3.new(p.Size.X*.50,p.Size.Y*.29,p.Size.Z*.63),
						Vector3.new(0,p.Size.Y*.37,p.Size.Z*.29),tee)
				end
			elseif n:find("lowerarm") then
				p.Color = picks.Tops==3 and tee or color("9D674C")
				if picks.Accessories>1 then
					local wrap = picks.Accessories==2 and "DBDFD5" or "24272A"
					detail(group,p,Enum.PartType.Ball,Vector3.new(p.Size.X*1.05,p.Size.Y*.16,p.Size.Z*1.05),
						Vector3.new(0,-p.Size.Y*.34,0),color(wrap))
				end
			elseif n:find("leg") or n == "lowertorso" then
				p.Color,p.Material = n:find("lowerleg") and picks.Bottoms~=3 and color("9D674C") or pants,Enum.Material.Fabric
			elseif n:find("foot") then
				p.Color = shoe
			end
		end
	end
end
local function preview()
	local current = ui.Locker.Enabled and ui.Locker or ui.MyPlayer
	for _, node in ipairs(current:GetDescendants()) do
		if node:IsA("ViewportFrame") and node.Name=="AthleteViewport" then outfit(node) end
	end
end

local panels = {ui.Locker.Landscape.Wardrobe,ui.Locker.Portrait.Scroll.Wardrobe}
local function update()
	for _, p in ipairs(panels) do
		p.Selection.Text = catalog[tab][picks[tab]]
		for i=1,10 do
			local item,label = p["Item"..i],catalog[tab][i]
			item.Visible,item.Text = label~=nil,label or ""
			item.BackgroundColor3 = color(i==picks[tab] and "32694F" or "26333B")
		end
		for _, b in ipairs(p:GetChildren()) do
			local name,i = b:GetAttribute("WardrobeTab"),b:GetAttribute("WardrobeColor")
			if name then b.BackgroundColor3 = color(name==tab and "32694F" or "26333B") end
			if i then b.Visible = tab=="Hair"; b.Text = i==swatch and "✓" or "∙" end
		end
	end
end
local function changed()
	update()
	preview()
	-- Server must validate free-item IDs and persistence before enabling this stub.
	if remote:GetAttribute("ServerReady") == true then
		remote:FireServer(table.clone(picks),swatch)
	end
end
for _, p in ipairs(panels) do
	for _, b in ipairs(p:GetChildren()) do
		if b:IsA("TextButton") then
			b.Activated:Connect(function()
				local key = b:GetAttribute("WardrobeTab")
				local item = b:GetAttribute("WardrobeItem")
				local step = b:GetAttribute("WardrobeCycle")
				local tone = b:GetAttribute("WardrobeColor")
				if key then tab=key; update()
				elseif item and catalog[tab][item] then picks[tab]=item; changed()
				elseif step then picks[tab]=(picks[tab]-1+step)%#catalog[tab]+1; changed()
				elseif tone then swatch=tone; changed() end
			end)
		end
	end
end
for _, screen in ipairs({ui.Locker,ui.MyPlayer}) do
	screen:GetPropertyChangedSignal("Enabled"):Connect(function()
		if screen.Enabled then task.defer(preview) end
	end)
end
update()
]==]
scriptNode.Parent = ui.MainHub
ui:SetAttribute("R04Step", 6)
print("Gridiron R04f: starter wardrobe, ten free hair options, swatches and server stub.")
