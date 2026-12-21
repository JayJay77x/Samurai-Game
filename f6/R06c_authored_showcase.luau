local run=game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(),"Run in Studio edit mode.")
assert(game.PlaceId==113912396823399,"Open Gridiron (113912396823399).")
local ui=game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R06Step")==1,"Run R06b first.")
local mod=ui.MainHub.ShowcaseStage
local function replace(src,from,to)
	local a,b=src:find(from,1,true)
	assert(a,"R06 cannot patch ShowcaseStage: "..from)
	return src:sub(1,a-1)..to..src:sub(b+1)
end
local source=mod.Source
local a=assert(source:find("function M.findRig(world)",1,true))
local b=assert(source:find("local function part(",a,true))
source=source:sub(1,a-1)..[==[
local starter=game:GetService("StarterPlayer")
local function authoredSource()
	local rig=starter:FindFirstChild("StarterCharacter")
	return rig and isRig(rig) and rig or nil
end

function M.findRig(world)
	local rig=authoredSource()
	if rig and rig.Archivable then return rig end
	if not world then return end
	for _, node in ipairs(world:GetDescendants()) do
		if string.lower(node.Name)==assetName and isRig(node) then return node end
	end
end

local function authored(rig)
	if rig:GetAttribute("GridironAuthoredShowcase")==true then return true end
	for _, node in ipairs(rig:GetDescendants()) do
		if node:IsA("SurfaceAppearance") or node:IsA("Shirt") or node:IsA("Pants")
			or node:IsA("ShirtGraphic") or node:IsA("Decal") or node:IsA("Texture")
			or (node:IsA("MeshPart") and node.TextureID and node.TextureID~="")
			or (node:IsA("SpecialMesh") and node.TextureId and node.TextureId~="") then return true end
	end
	return false
end

]==]..source:sub(b)
source=replace(source,"function M.tintFace(rig, hex)","function M.tintFace(rig, hex)\n\tif authored(rig) then return end")
a=assert(source:find("function M.prepare(view, world)",1,true))
b=assert(source:find('\tlocal old = view:FindFirstChild("PreviewWorld")',a,true))
source=source:sub(1,a-1)..[==[
local function selectPreview(view, world)
	local stage=view:FindFirstChild("Stage")
	local rig,existing,status
	if stage and stage:IsA("WorldModel") then
		for _, node in ipairs(stage:GetChildren()) do
			if isRig(node) then
				existing=existing or node
				if node:GetAttribute("GridironAuthoredShowcase")==true then rig=node; break end
			end
		end
	end
	status=rig and "authored" or "reused"
	if not rig then
		local source=M.findRig(world)
		local preferred=source and source==authoredSource()
		if source and source.Archivable and (preferred or not existing) then
			rig=source:Clone()
			if rig and not isRig(rig) then rig:Destroy(); rig=nil end
			if rig then
				if not stage then
					stage=Instance.new("WorldModel")
					stage.Name,stage.Parent="Stage",view
				end
				if preferred then rig:SetAttribute("GridironAuthoredShowcase",true) end
				for _, node in ipairs(stage:GetChildren()) do
					if isRig(node) then node:Destroy() end
				end
				rig.Parent,status=stage,preferred and "authored" or "cloned"
			end
		end
		rig=rig or existing
	end
	return rig,stage,status
end
]==].."\nfunction M.prepare(view, world)\n\tlocal rig,stage,status=selectPreview(view,world)\n"..source:sub(b)
source=replace(source,"local rootPart = rig:FindFirstChild","local preserve = authored(rig)\n\tlocal rootPart = rig:FindFirstChild")
source=replace(source,'if not fallback and node:IsA("BasePart") then uniform(node, rig) end',
	'if not fallback and not preserve then uniform(node, rig) end')
mod.Source=source
local runner=mod:Clone()
local stage=require(runner)
runner:Destroy()
local counts={authored=0,reused=0,cloned=0,fallback=0}
for _, view in ipairs(ui:GetDescendants()) do
	if view:IsA("ViewportFrame") and view.Name=="AthleteViewport" then
		local _,status=stage.prepare(view,workspace)
		counts[status]+=1
	end
end
if counts.authored==0 then warn("R06: StarterCharacter unavailable or not cloneable; kept fallback previews.") end
ui:SetAttribute("R06Step",2)
print(("Gridiron R06c: %d StarterCharacter, %d reused, %d football-rig fallback, %d mannequin."):format(
	counts.authored,counts.reused,counts.cloned,counts.fallback))
