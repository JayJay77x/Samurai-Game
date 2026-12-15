-- f17_bugfix/02_vfx_bridge_and_picker_patch.luau
-- Edit-mode idempotent patch for f17_vfx:
-- 1) GridironVFXClient: forward all canonical actions (cleat/pass/catch/impact/td) from GridironAnimationRelay
--    and add aliases for tdcelebration, tackle/divetackle/bigtackle, catch/catchball/divecatch.
-- 2) TouchdownFX: recognize Park court endzones (endw/ende) for TD pyro.
-- 3) MotionFX & ParticleProfiles: guard hub.Parent and a.part.Parent against destroyed parts.
-- 4) GridironVFXStylePicker: move picker button below Hub Header (y=128) so it never overlaps ProfileChip.
if game:GetService("RunService"):IsRunning() then return end

local RS = game:GetService("ReplicatedStorage")
local SP = game:GetService("StarterPlayer")
local sps = SP:FindFirstChild("StarterPlayerScripts")
local vfxFolder = RS:FindFirstChild("GridironVFX")

local function patchScript(inst: Instance?, marker: string, edits: { { string } }, label: string)
	if not (inst and (inst:IsA("ModuleScript") or inst:IsA("LocalScript") or inst:IsA("Script"))) then
		warn("[f17_bugfix 02] Missing " .. label .. " (install f17_vfx first).")
		return
	end
	local s = (inst :: any).Source
	if s:find(marker, 1, true) then
		print("[f17_bugfix 02] " .. label .. " already patched.")
		return
	end
	local applied = 0
	for _, e in ipairs(edits) do
		local nextS, n = string.gsub(s, e[1], function() return e[2] end, 1)
		if n > 0 then s = nextS; applied += 1 end
	end
	if applied > 0 then
		(inst :: any).Source = marker .. "\n" .. s
		print(("[f17_bugfix 02] Patched %s (%d edit(s))."):format(label, applied))
	else
		warn("[f17_bugfix 02] No matching anchors in " .. label)
	end
end

patchScript(sps and sps:FindFirstChild("GridironVFXClient"), "-- f17_bugfix:vfx_client", {
	{
		'onehandcatch = "catch", dive = "cleat", hitstick = "impact", hitsticktackle = "impact",',
		'onehandcatch = "catch", catch = "catch", catchball = "catch", divecatch = "catch", dive = "cleat", hitstick = "impact", hitsticktackle = "impact", tackle = "impact", tackled = "impact", divetackle = "impact", bigtackle = "impact", tdcelebration = "td",',
	},
	{
		'elseif name == "GridironAnimationRelay" then\n\t\titem.OnClientEvent:Connect%(function%(action%)\n\t\t\tif canonical%(action%) == "cleat" then dispatch%({kind = "cleat"}%) end\n\t\tend%)',
		'elseif name == "GridironAnimationRelay" then\n\t\titem.OnClientEvent:Connect(function(action, actor)\n\t\t\tlocal k = canonical(action)\n\t\t\tif k then dispatch({kind = k, actor = actor}) end\n\t\tend)',
	},
}, "GridironVFXClient")

patchScript(vfxFolder and vfxFolder:FindFirstChild("TouchdownFX"), "-- f17_bugfix:td_endzones", {
	{
		'if key == "endzonehome" or key == "endzoneaway" or key == "ezw" or key == "eze"',
		'if key == "endzonehome" or key == "endzoneaway" or key == "ezw" or key == "eze" or key == "endw" or key == "ende"',
	},
}, "TouchdownFX")

patchScript(vfxFolder and vfxFolder:FindFirstChild("MotionFX"), "-- f17_bugfix:motion_guard", {
	{
		'if hub then return end',
		'if hub and hub.Parent then return end',
	},
}, "MotionFX")

patchScript(vfxFolder and vfxFolder:FindFirstChild("ParticleProfiles"), "-- f17_bugfix:particle_guard", {
	{
		'if a.left <= 0 then\n\t\t\ta.part:Destroy%(%)',
		'if a.left <= 0 or not a.part.Parent then\n\t\t\tif a.part.Parent then a.part:Destroy() end',
	},
}, "ParticleProfiles")

patchScript(sps and sps:FindFirstChild("GridironVFXStylePicker"), "-- f17_bugfix:picker_pos", {
	{
		'UDim2.new%(1, %-12, 0, 70%)',
		'UDim2.new(1, -12, 0, 128)',
	},
	{
		'UDim2.new%(1, %-12, 0, 114%)',
		'UDim2.new(1, -12, 0, 172)',
	},
}, "GridironVFXStylePicker")
