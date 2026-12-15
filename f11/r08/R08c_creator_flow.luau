local run=game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(),"Run in Studio edit mode.")
assert(game.PlaceId==113912396823399,"Open Gridiron (113912396823399).")
local ui=game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R08Step")==2,"Run R08b first.")
local hub=ui.MainHub
local S=require(hub.StyleR08)
local U=S.U
local steps={"Position","PlayStyle","Frame","Look","Ratings","Finish"}
local short={"POSITION","PLAY STYLE","BODY","LOOK","RATINGS","FINISH"}
local roleColors={QB="28588D",WR="226453",RB="874B2E",CB="823649",S="5B4786",DL="74622D"}
local function styleTitle(node)
	node.FontFace=S.head
end
local function placeLabels(node,color1)
	S.surface(node)
	local stroke=node.SelectedOutline
	stroke.Color,stroke.Thickness=S.color(S.white),2
	node.Selected.Visible=false
	local wash=node:FindFirstChildWhichIsA("UIGradient") or Instance.new("UIGradient",node)
	wash.Name,wash.Rotation="R08Selection",22
	wash.Color=ColorSequence.new(S.color(color1),S.color("172329"))
	wash.Enabled=stroke.Enabled
end
for i,name in ipairs(steps) do
	local gui=ui[name]
	for _, layout in ipairs({gui.Landscape,gui.Portrait}) do
		local phone=layout==gui.Portrait
		local content=phone and layout.ScrollArea.Content or layout
		local strip=content.Stepper
		for j,key in ipairs(steps) do
			local b=assert(strip:FindFirstChild(key))
			b.Text=""
			S.pill(b,j==i and S.white or "26353B",j==i and S.ink or S.white)
			local marker=U.text("TextLabel",b,"StepNumber",tostring(j),U.loc(7,11),U.size(22,22),14,12,
				j<i and S.green or j==i and S.ink or "43575D")
			marker.TextColor3=S.color(j<i and S.ink or S.white)
			S.corner(marker)
			local text=S.text(b,"StepLabel",short[j],U.loc(35,0),UDim2.new(1,-38,1,0),14,12)
			text.TextColor3=S.color(j==i and S.ink or S.white)
			text.FontFace=S.head
		end
		local footer=layout.Footer
		if footer:FindFirstChild("FooterCaption") then footer.FooterCaption.Visible=false end
		S.pill(footer.Back,S.red,"FFFFFF")
		S.pill(footer.Continue,S.green,S.ink)
		footer.Back.Text,footer.Continue.Text="Back",i==6 and "Create Build" or "Next"
		footer.Back.FontFace,footer.Continue.FontFace=S.head,S.head
		if not phone then
			footer.Back.Position,footer.Back.Size=UDim2.new(.5,-78,0,30),U.size(156,49)
			footer.Continue.Position,footer.Continue.Size=UDim2.new(1,-188,0,30),U.size(188,49)
		end
		local left,right=content.Inputs,content.Context
		S.surface(right.Inspector)
		styleTitle(right.Inspector.Heading)
		for _, node in ipairs(left:GetDescendants()) do
			if node:IsA("TextButton") then
				local tile=node.Parent
				if node:GetAttribute("ChoiceValue") and tile:FindFirstChild("SelectedOutline") then
					local color=name=="Position" and roleColors[node:GetAttribute("ChoiceValue")] or name=="Look" and "344C61"
					placeLabels(tile,color or "226453")
				elseif node:GetAttribute("ChoiceText") then
					S.pill(node)
				end
			elseif node:IsA("TextLabel") then
				if node.Name=="CapLabel" and name=="PlayStyle" then
					styleTitle(node)
					node.TextColor3=S.color(S.gold)
					S.corner(node.Parent)
				elseif node.Name=="Abbreviation" or node.Name=="StyleName" or node.Name=="Value"
					or node.Name=="OptionName" then styleTitle(node) end
			elseif node:IsA("Frame") and node.Name:match("Control$") then
				S.surface(node)
			end
		end
	end
end
local nav=hub.Navigation
local old="node.Parent.Selected.Visible = selected\n\t\t\t\tnode.Parent.SelectedOutline.Enabled = selected"
local a,b=assert(nav.Source:find(old,1,true))
nav.Source=nav.Source:sub(1,a-1)..[=[
local wash = node.Parent:FindFirstChild("R08Selection")
				node.Parent.Selected.Visible = selected and not wash
				node.Parent.SelectedOutline.Enabled = selected
				if wash then wash.Enabled = selected end
]=]..nav.Source:sub(b+1)
ui:SetAttribute("R08Step",3)
print("Gridiron R08c: six creator steps, selected treatments, and bottom actions.")
