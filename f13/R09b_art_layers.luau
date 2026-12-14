local run=game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(),"Run in Studio edit mode.")
assert(game.PlaceId==113912396823399,"Open Gridiron (113912396823399).")
local ui=game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R09Step")==1,"Run R09a first.")
local hub=ui.MainHub
local S=require(hub.StyleR08)
local U=S.U
local labels={"LIVE PLAY","ROSTER","CATALOG","REWARDS"}
local measure=Instance.new("GetTextBoundsParams")
measure.Font=Font.new("rbxasset://fonts/families/BuilderSans.json",Enum.FontWeight.Bold)
measure.Size=15
local textService=game:GetService("TextService")
local palettes={
	{"0B2842","234A60","99EBCF","133433"},
	{"1E1825","594232","FDC78A","241D20"},
	{"240E20","5F2B3D","F8A99D","311325"},
	{"101B39","34336F","A5B5FF","161A37"},
}
local function slab(p,n,x,y,w,h,color,rotation)
	local o=U.new("Frame",p,n,UDim2.fromScale(x,y),UDim2.fromScale(w,h),color)
	o.Rotation=rotation or 0
	return o
end
local function fade(node,angle,a,b)
	local gradient=Instance.new("UIGradient",node)
	gradient.Rotation=angle
	gradient.Transparency=NumberSequence.new(a,b)
end
local function wash(node,a,b,angle)
	local gradient=Instance.new("UIGradient",node)
	gradient.Rotation=angle or 90
	gradient.Color=ColorSequence.new(S.color(a),S.color(b))
end
for _, card in ipairs(hub:GetDescendants()) do
	local i=card:GetAttribute("R09Card")
	if not i then continue end
	local p=palettes[i]
	if card.Parent==hub.Landscape then
		measure.Text=labels[i]
		local width=math.ceil(textService:GetTextBoundsAsync(measure).X)+20
		local pill=U.new("Frame",card,"MetaPill",UDim2.new(1,-14-width,0,18),U.size(width,28),"0B121C")
		pill.BackgroundTransparency=.10
		pill.ZIndex=3
		S.corner(pill)
		local meta=S.text(pill,"CardMeta",labels[i],U.loc(8,0),U.size(width-16,28),15,15)
		meta.FontFace,meta.TextScaled=measure.Font,false
		meta.TextSize,meta.TextXAlignment,meta.ZIndex=15,Enum.TextXAlignment.Center,3
		meta.TextColor3=S.color("E0E8F8")
		meta:SetAttribute("R09Fit",true)
	end
	for _, name in ipairs({"PlayArt","Diagram","SeasonArt","ParkArt","Status","Accent"}) do
		local old=card:FindFirstChild(name)
		if old then old:Destroy() end
	end
	local art=slab(card,"ArtR09",0,0,1,1,"FFFFFF")
	S.corner(art,16)
	wash(art,p[2],p[1],105)
	local ambience=slab(art,"LightFalloff",.10,.06,.82,.47,p[3])
	ambience.BackgroundTransparency=.85
	S.corner(ambience)
	fade(ambience,90,.02,1)
	if i==1 then
		for tier=1,4 do
			local level=slab(art,"Stands",-.11,.23+tier*.07,1.22,.073,tier%2==0 and p[4] or p[1],-9)
			level.BackgroundTransparency=.18
			for lamp=1,10 do
				local light=slab(level,"BowlLight",lamp*.091,.34,.043,.065,p[3])
				light.BackgroundTransparency=.35+(lamp%3)*.14
			end
		end
		local deck=slab(art,"Turf",-.1,.60,1.21,.47,"FFFFFF",7)
		wash(deck,"426C4C","101D27")
		for j=1,4 do
			local mark=slab(deck,"YardMark",j*.26,.06,.006,.68,"9BAD9D",22)
			mark.BackgroundTransparency=.46
		end
		for _, x in ipairs({.16,.80}) do
			local halo=slab(art,"Floodlight",x-.09,.13,.25,.075,p[3],-9)
			S.corner(halo)
			halo.BackgroundTransparency=.78
			local beam=slab(halo,"Emitter",.13,.35,.73,.18,"DFFBF4")
			S.corner(beam)
		end
	else
		for j=0,3 do
			local bay=slab(art,"Architecture",.035+j*.244,.13,.22,.65,"FFFFFF")
			wash(bay,p[1],p[2],i==3 and 35 or 90)
			bay.BackgroundTransparency=.38
			S.corner(bay,5)
			local rail=slab(bay,"EdgeLight",.06,.016,.88,.010,p[3])
			rail.BackgroundTransparency=.27
			fade(rail,0,.85,.12)
			if i==4 then
				local confetti=slab(bay,"Foil",.57,(j%3)*.18+.13,.12,.054,p[3],j*38)
				confetti.BackgroundTransparency=.34
			end
		end
		local floor=slab(art,"Deck",0,.65,1,.35,p[4])
		fade(floor,90,.57,.01)
	end
	local detail=card.Details
	detail.ZIndex=4
	local portrait=slab(art,"FallbackSilhouette",i==3 and .39 or .44,i==3 and .22 or .27,i==3 and .51 or .41,.65,p[4])
	portrait.BackgroundTransparency=1
	local torso=slab(portrait,"Jersey",.20,.31,.60,.69,"FFFFFF",i==1 and 12 or -5)
	S.corner(torso,20)
	wash(torso,p[2],p[4],66)
	for _, x in ipairs({.05,.77}) do
		local sleeve=slab(portrait,"Sleeve",x,.32,.21,.47,"FFFFFF",x<.2 and 18 or -20)
		wash(sleeve,p[2],p[4],25)
		S.corner(sleeve,12)
		local band=slab(sleeve,"Cuff",0,.63,1,.07,p[3])
		band.BackgroundTransparency=.39
	end
	local helmet=slab(portrait,"Helmet",.29,.02,.42,.34,"FFFFFF",-7)
	S.corner(helmet)
	wash(helmet,p[3],p[4],145)
	local visor=slab(helmet,"Visor",.13,.48,.75,.22,p[4],-5)
	S.corner(visor,3)
	if i==3 then helmet.Visible=false end
	if card:FindFirstChild("Render") then
		local render=card.Render
		render.Position,render.Size,render.ZIndex=U.loc(0,0),UDim2.fromScale(1,1),2
		S.corner(render,16)
	end
	local scrim=slab(card,"TitleScrim",0,.42,1,.58,"090D16")
	scrim.ZIndex=2
	fade(scrim,90,1,.04)
end
ui:SetAttribute("R09Step",2)
