-- Studio Edit mode: build the five fitted hair templates without external assets.
local rs = game:GetService("ReplicatedStorage")
local function folder(parent, name)
	local item = parent:FindFirstChild(name) or Instance.new("Folder")
	item.Name, item.Parent = name, parent
	return item
end

local root = folder(rs, "GridironCosmetics")
local templates = folder(root, "AthleticHairTemplates")
local dark = Color3.fromRGB(28, 23, 21)
local V = Vector3.new
local scale = 1.22
local sectors = 18
-- Horizontal cross sections of the stock Head mesh, before SpecialMesh.Scale.
local profile = {
	{.3006,.5989}, {.4156,.5761}, {.5132,.5112}, {.5783,.4141}, {.6012,.2995},
}

local function radius(y)
	for i = 2, #profile do
		local a, b = profile[i-1], profile[i]
		if y <= b[1] then
			return a[2] + (b[2]-a[2]) * math.clamp((y-a[1])/(b[1]-a[1]),0,1)
		end
	end
	return profile[#profile][2]
end

local function crown(x, z)
	local r = math.sqrt(x*x+z*z)
	for i = #profile, 2, -1 do
		local a, b = profile[i-1], profile[i]
		if r <= a[2] then
			return b[1] + (a[1]-b[1]) * math.clamp((r-b[2])/(a[2]-b[2]),0,1)
		end
	end
	return profile[1][1]
end

local function part(class, name, size, cf, shade, parent)
	local p = Instance.new(class)
	p.Name, p.Size, p.CFrame = name, size, cf
	p.Color = if shade <= 1 then dark:Lerp(Color3.new(), 1-shade) else dark:Lerp(Color3.new(1,1,1), (shade-1)*.24)
	p.Material = Enum.Material.Fabric
	p.Massless, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
	p:SetAttribute("HairShade", shade)
	p.Parent = parent
	return p
end

local function piece(handle, class, name, size, cf, shade)
	local p = part(class, name, size, cf, shade, handle.Parent)
	local w = Instance.new("Weld")
	w.Name, w.C0, w.Part0, w.Part1 = "HairPieceWeld", cf, handle, p
	w.Parent = p
	return p
end

local function triangle(handle, a, b, c, shade)
	if (b-a).Magnitude > (c-b).Magnitude and (b-a).Magnitude > (c-a).Magnitude then
		a, c = c, a
	elseif (c-a).Magnitude > (c-b).Magnitude then
		a, b = b, a
	end
	local ab, ac, bc = b-a, c-a, c-b
	local cross = ac:Cross(ab)
	if cross.Magnitude < 1e-6 then return end
	local right, back = cross.Unit, bc.Unit
	local up = back:Cross(right)
	local height = math.abs(ab:Dot(up))
	local function half(mid, r, z, length)
		if length < .002 then return end
		local p = piece(handle, "WedgePart", "CrownPanel", V(.05,height,length),
			CFrame.fromMatrix(mid,r,up,z), shade)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType, mesh.Scale, mesh.Parent = Enum.MeshType.Wedge, V(.16,1,1), p
	end
	half((a+b)*.5, right, back, math.abs(ab:Dot(back)))
	half((a+c)*.5, -right, -back, math.abs(ac:Dot(back)))
end

local function shell(handle, front, back, temple, loft, fade)
	local rings = {}
	for level = 1, #profile do
		local ring = {}
		for i = 0, sectors-1 do
			local a = i*2*math.pi/sectors
			local facing = math.cos(a)
			local y = front + (back-front)*((1-facing)*.5) + temple*(1-facing*facing)
			if level > 1 then y = profile[level][1] end
			local r = radius(y) + (if level == 1 then -.007 else .019)
			local lift = if level == 1 then 0 else loft*(level-1)/#profile
			ring[i+1] = V(math.sin(a)*r, y+lift, -facing*r)*scale
		end
		rings[level] = ring
	end
	for level = 1, #rings do
		local ring, inner = rings[level], rings[level+1]
		for i = 1, sectors do
			local j = i%sectors+1
			local shade = (if level == 1 then fade else .91) + .04*math.sin(i*.73+level)
			if inner then
				triangle(handle, ring[i], ring[j], inner[i], shade)
				triangle(handle, inner[i], ring[j], inner[j], shade)
			else
				triangle(handle, ring[i], ring[j], V(0,ring[i].Y+.006,0), shade)
			end
		end
	end
end

local function bead(handle, name, x, z, rootLift, yaw, size, shade)
	local y = crown(x,z)
	local f = .004
	local normal = V(crown(x-f,z)-crown(x+f,z),2*f,crown(x,z-f)-crown(x,z+f)).Unit
	local along = V(math.sin(yaw),0,math.cos(yaw))
	local right = normal:Cross(along).Unit
	local cf = CFrame.fromMatrix((V(x,y,z)+normal*rootLift)*scale,right,normal)
	local p = piece(handle,"Part",name,size*scale,cf,shade)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType, mesh.Parent = Enum.MeshType.Sphere, p
end

local function build(name, front, back, temple, loft, shade, decorate)
	local old = templates:FindFirstChild(name)
	if old then old:Destroy() end
	local a = Instance.new("Accessory")
	a.Name, a.AccessoryType = name, Enum.AccessoryType.Hair
	for k,v in pairs({
		CosmeticId=name, DisplayName=name, Category="Hair", IsFree=true, Price=0,
		CreatorAssetId=0, HairColor=dark, Tags="athletic,fitted,R15", AthleticHair=true,
	}) do a:SetAttribute(k,v) end
	local h = part("Part","Handle",V(.1,.1,.1),CFrame.identity,1,a)
	h.Transparency = 1
	local attachment = Instance.new("Attachment")
	attachment.Name, attachment.Position = "HairAttachment", V(0,.6012*scale,0)
	attachment.Parent = h
	shell(h,front,back,temple,loft,shade)
	decorate(h)
	a.Parent = templates
end

build("Low Taper Fade",.295,.255,.035,.024,.71,function(h)
	for i = 0, 24 do
		local a = i*2.4
		local r = .47*math.sqrt(i/24)
		bead(h,"CloseCrop",math.sin(a)*r,math.cos(a)*r,.02,a,V(.125,.032,.16),.94+i%3*.025)
	end
end)

build("Short Waves",.312,.215,.016,.019,.81,function(h)
	for ring = 1, 5 do
		local count = 7+ring*3
		for i = 0, count-1 do
			local a = i*2*math.pi/count+.04*ring
			local r = ring*.088+.011*math.sin(a*3+.6*ring)
			bead(h,"WaveRidge",math.sin(a)*r,math.cos(a)*r,.018,a+math.pi/2,V(.037,.03,.142),.99)
		end
	end
end)

build("Cornrow Braids",.341,.303,.026,.016,.78,function(h)
	for lane = -2, 2 do
		local span = .52-.034*math.abs(lane)
		for i = 0, 17 do
			local t = i/17
			local x = lane*(.111+.041*math.sin(t*math.pi)) + .016*(-1)^i
			local z = (t*2-1)*span
			local width = .066+.034*math.sin(t*math.pi)
			bead(h,"OverUnderBraid",x,z,.026,.33*(-1)^i,V(width,.055,.105),.93+i%2*.12)
		end
	end
end)

build("Sculpted Short Locs",.325,.28,.05,.033,.79,function(h)
	for row = -2, 2 do
		for col = -2, 2 do
			local x, z = col*.172+row%2*.065, row*.171
			if x*x+z*z < .233 then
				local twist = (row*2+col)%5
				local a = .45+twist*.32
				local dx,dz = math.sin(a)*.073,math.cos(a)*.073
				bead(h,"LocRoot",x,z,.044,a,V(.118,.097,.191),.88+twist*.031)
				bead(h,"LocTip",x+dx,z+dz,.047,a+.26,V(.105,.089,.16),.95+twist*.025)
			end
		end
	end
end)

build("Curly Top",.342,.312,.053,.038,.76,function(h)
	for i = 0, 39 do
		local a, r = i*2.39996, .44*math.sqrt(i/39)
		local x,z = math.sin(a)*r,math.cos(a)*r
		local width = .11+(i%4)*.015
		bead(h,"CurlBody",x,z,.044,a,V(width,.111+(i%3)*.016,width*1.19),.88+i%5*.042)
		bead(h,"CurlTurn",x+.025*math.cos(a),z+.025*math.sin(a),.070,a+.6,V(width*.63,.087,width*.85),1.03+i%3*.04)
	end
end)

print("[F17 Hair 01] Built five athletic R15 hair templates.")
