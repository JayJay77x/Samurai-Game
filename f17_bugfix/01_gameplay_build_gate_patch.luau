-- f17_bugfix/01_gameplay_build_gate_patch.luau
-- Edit-mode idempotent patch: prevents MatchHUDController (Tab / MenuBtn) from bypassing
-- the new-player HasGridironBuild gate to close GridironUI before saving a 99-POT build.
if game:GetService("RunService"):IsRunning() then return end

local StarterGui = game:GetService("StarterGui")
local hud = StarterGui:FindFirstChild("GridironMatchHUD")
local ctrl = hud and hud:FindFirstChild("MatchHUDController")
if not (ctrl and ctrl:IsA("LocalScript")) then
	warn("[f17_bugfix 01] GridironMatchHUD.MatchHUDController not found (install f17_gameplay first).")
	return
end

local src = ctrl.Source
if src:find("-- f17_bugfix:build_gate", 1, true) then
	print("[f17_bugfix 01] MatchHUDController already patched.")
	return
end

local target = [[local function toggleMenu()
	local g = playerGui:FindFirstChild("GridironUI")
	if not g then return end
	local r = g:FindFirstChild("Root")
	if r and r:IsA("GuiObject") then r.Visible = not r.Visible end
end]]

local replacement = [[local function toggleMenu()
	-- f17_bugfix:build_gate
	local g = playerGui:FindFirstChild("GridironUI")
	if not g then return end
	local r = g:FindFirstChild("Root")
	if r and r:IsA("GuiObject") then
		if r.Visible and LP:GetAttribute("HasGridironBuild") ~= true then return end
		r.Visible = not r.Visible
	end
end]]

local s, e = string.find(src, target, 1, true)
if not s or not e then
	warn("[f17_bugfix 01] toggleMenu signature not found in MatchHUDController.")
	return
end
ctrl.Source = string.sub(src, 1, s - 1) .. replacement .. string.sub(src, e + 1)
print("[f17_bugfix 01] Patched MatchHUDController.toggleMenu with HasGridironBuild gate.")
