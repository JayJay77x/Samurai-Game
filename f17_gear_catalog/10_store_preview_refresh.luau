assert(game:GetService("RunService"):IsEdit(), "Run in Studio Edit mode")
local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local stage = mods:WaitForChild("StageAndViewport")
local source = stage.Source
if source:find("-- f17 gear stage", 1, true) then return end
local anchor = "frameModel(cl, cam, yaw or 0, 1.18, 0.02)"
local first, last = source:find(anchor, 1, true)
assert(first and not source:find(anchor, last + 1, true), "Unexpected PR #4 StageAndViewport source")
stage.Source = source:sub(1, last) .. [=[

	-- f17 gear stage
	if vp.Name == "StoreViewport" then require(script.Parent:WaitForChild("GearView")).Refresh(vp, true) end
]=] .. source:sub(last + 1)
print("[f17 gear] Kept Store & Locker gear visible on viewport refresh")
