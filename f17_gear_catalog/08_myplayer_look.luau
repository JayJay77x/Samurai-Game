assert(game:GetService("RunService"):IsEdit(), "Run in Studio Edit mode")
local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")

local function replace(source, anchor, replacement)
	local first, last = source:find(anchor, 1, true)
	assert(first and not source:find(anchor, last + 1, true), "Unexpected creator source near: " .. anchor)
	return source:sub(1, first - 1) .. replacement .. source:sub(last + 1)
end

local logic = mods:WaitForChild("CreatorLogic")
local source = logic.Source
if not source:find("-- f17 gear look", 1, true) then
	local dependencies = 'local S4,S5 = require(P:WaitForChild("CreatorStep4")),require(P:WaitForChild("CreatorStep5"))'
	source = replace(source, dependencies, dependencies .. '\n-- f17 gear look\nlocal GearView = require(P:WaitForChild("GearView"))')
	local render = 'local render:()->()'
	source = replace(source, render, [=[
local function zoomLook()
		GearView.Reset(pVp)
		S4.zoomViewport(pVp,-14,st.step==4 and st.zoom or "FULL")
		GearView.Refresh(pVp,st.step==4 and st.gearLook)
	end
	]=] .. render)
	source = replace(source, '\n\t\tS4.zoomViewport(pVp,-14,st.step==4 and st.zoom or "FULL")\n\t\tif st.step==1 then', '\n\t\tzoomLook()\n\t\tif st.step==1 then')
	local look = 'elseif st.step==4 then S4.renderStep4(host,st,det,hairList,syncRigs,emit,render)'
	source = replace(source, look, [=[
elseif st.step==4 then
			if st.gearLook then GearView.RenderLook(host,pVp,det,st,render,D)
			else
				S4.renderStep4(host,st,det,hairList,syncRigs,emit,render)
				GearView.LookToggle(host,st,render)
			end]=])
	source = replace(source, 'task.defer(function() S4.zoomViewport(pVp,-14,st.step==4 and st.zoom or "FULL") end)', 'task.defer(zoomLook)')
end

local step = mods:WaitForChild("CreatorStep4")
local stepSource = step.Source
if not stepSource:find("-- f17 catalog hair order", 1, true) then
	local original = 'if hf then for _, ch in ipairs(hf:GetChildren()) do table.insert(out, ch.Name) end end'
	stepSource = replace(stepSource, original, [=[
-- f17 catalog hair order
	if hf then
		local seen = {}
		local meta = root:FindFirstChild("CatalogMeta")
		if meta and meta:IsA("ModuleScript") then
			local ok, catalog = pcall(require, meta)
			if ok and type(catalog) == "table" then
				for _, id in catalog.HairOrder or {} do
					if hf:FindFirstChild(id) and not seen[id] then
						seen[id] = true
						table.insert(out, id)
					end
				end
			end
		end
		for _, ch in hf:GetChildren() do
			if not seen[ch.Name] then table.insert(out, ch.Name) end
		end
	end
]=])
end

if not stepSource:find("-- f17 full hair grid", 1, true) then
	stepSource = replace(stepSource, "for i = 1, math.min(8, #hairList) do", [=[
-- f17 full hair grid
		grid.Size = U(1, -4, 0, math.max(224, math.ceil(#hairList / 4) * 76 - 8))
		for i = 1, #hairList do]=])
end

logic.Source, step.Source = source, stepSource
print("[f17 gear] Patched PR #4 MyPlayer Look")
