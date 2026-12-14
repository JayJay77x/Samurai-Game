local run=game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(),"Run in Studio edit mode.")
assert(game.PlaceId==113912396823399,"Open Gridiron (113912396823399).")
local ui=game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R05Step")==2,"Run R05b first.")
local first=game:GetService("ReplicatedFirst")
assert(not first:FindFirstChild("GridironLoadingView"),"GridironLoadingView already exists.")
local module=Instance.new("ModuleScript")
module.Name="GridironLoadingView"
module:SetAttribute("GridironR05Managed",true)
module.Source=[==[
local M={}
local S,O=UDim2.fromScale,UDim2.fromOffset
local function node(kind,parent,name,pos,size,hex)
	local n=Instance.new(kind)
	n.Name,n.Position,n.Size=name,pos,size
	n.BorderSizePixel,n.BackgroundTransparency=0,hex and 0 or 1
	if hex then n.BackgroundColor3=Color3.fromHex(hex) end
	n.Parent=parent
	return n
end
local function text(kind,p,name,copy,pos,size,max,min,hex,bold)
	local n=node(kind,p,name,pos,size,hex)
	n.Text,n.TextScaled,n.TextWrapped=copy,true,true
	n.TextColor3=Color3.fromHex("F1F2E3")
	n.FontFace=bold and Font.new("rbxasset://fonts/families/Oswald.json",Enum.FontWeight.Bold)
		or Font.fromEnum(Enum.Font.RobotoMono)
	local limit=Instance.new("UITextSizeConstraint",n)
	limit.MinTextSize,limit.MaxTextSize=min,max
	return n
end
local settings={
	join={"GRIDIRON","NIGHT SERIES / STADIUM FEED","Tip: Open MyPlayer to preview free starter gear.","29453D"},
	park={"THE PARK","02 / SMALL-SIDE FIELD","Tip: In 2v2, quick checkdowns give your teammate room to run.","226051"},
	main_plaza={"MAIN PLAZA","03 / FREE ROAM + SHOPS","Tip: Check the locker before heading out to browse.","625037"},
	quick_match={"QUICK MATCH","01 / MATCH DAY","Tip: Read the deep safety before committing to a throw.","65412F"},
	main_match={"MAIN MATCH","04 / TEAM FOOTBALL","Tip: On third down, run your route past the line to gain.","315473"},
}
function M.create(id,phase,ratio,canCancel)
	local data=settings[id] or settings.join
	local gui=Instance.new("ScreenGui")
	gui.Name,gui.DisplayOrder,gui.ResetOnSpawn="GridironLoading",95,false
	gui:SetAttribute("GridironR05Loading",true)
	gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets
	gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
	local backdrop=node("Frame",gui,"Backdrop",S(0,0),S(1,1),"0C171E")
	backdrop.Active=true
	local panel=node("Frame",backdrop,"Panel",S(.5,.5),UDim2.new(1,-32,1,-24),"14242C")
	panel.AnchorPoint=Vector2.new(.5,.5)
	Instance.new("UISizeConstraint",panel).MaxSize=Vector2.new(620,588)
	local art=node("Frame",panel,"FieldArt",S(0,0),S(1,.31),data[4])
	art.ClipsDescendants=true
	local function paint(n,x,y,w,h,color,rotation)
		local line=node("Frame",art,n,S(x,y),S(w,h),color)
		line.Rotation=rotation or 0
	end
	if id=="main_plaza" then
		paint("Promenade",0,.77,1,.07,"B49C6F")
		for i=0,3 do
			local at,height=.06+i*.23,.34+i%2*.16
			paint("Storefront",at,.77-height,.19,height,"362C26")
			paint("Awning",at,.82-height,.19,.055,"E6C480")
			paint("Window",at+.046,.90-height,.10,height-.17,"B1985F")
		end
	else
		for i=0,6 do
			paint("TurfBand",i*.16,0,.08,1,"1D3736")
			paint("YardLine",i*.16,0,.003,1,"9FB29D")
			for _, y in ipairs({.27,.40,.58,.70}) do paint("Hash",i*.16+.075,y,.024,.011,"9FB29D") end
		end
		if id=="quick_match" then
			paint("RouteStem",.59,.36,.014,.42,"E9C687")
			paint("RouteBreak",.57,.38,.26,.031,"E9C687",-23)
		elseif id=="main_match" then
			paint("Post",.71,.42,.013,.40,"E9C687")
			paint("Crossbar",.61,.42,.21,.030,"E9C687")
			paint("Upright",.61,.14,.013,.30,"E9C687")
			paint("Upright",.81,.14,.013,.30,"E9C687")
		else
			paint("EndZone",.78,0,.22,1,"236051")
		end
	end
	local mast=text("TextLabel",art,"Brand","GRIDIRON  /  NIGHT SERIES",UDim2.new(0,12,0,12),UDim2.new(.77,0,0,32),16,12,"112226")
	mast.TextXAlignment=Enum.TextXAlignment.Center
	text("TextLabel",panel,"Edition",data[2],S(.045,.35),S(.91,.064),18,13)
	text("TextLabel",panel,"Destination",data[1],S(.045,.425),S(.91,.125),54,24,nil,true)
	text("TextLabel",panel,"Tip",data[3],S(.065,.575),S(.87,.124),17,14)
	local status=text("TextLabel",panel,"Status",phase,S(.045,.725),S(.91,.065),16,13)
	local meter=node("Frame",panel,"Progress",S(.08,.807),UDim2.new(.84,0,0,5),"354A50")
	local fill=node("Frame",meter,"Fill",S(0,0),S(ratio,1),"8FD3AA")
	local cancel=text("TextButton",panel,"Cancel","Cancel",UDim2.new(.5,-75,1,-49),O(150,44),16,14,"283D44")
	cancel.Visible=canCancel
	return gui,status,fill,cancel
end
return M
]==]
module.Parent=first
ui:SetAttribute("R05Step",3)
print("Gridiron R05c: frame-built join and four destination loading designs.")
