local run = game:GetService("RunService")
if not run:IsEdit() or game.PlaceId ~= 113912396823399 then return end

local ui = game:GetService("StarterGui"):FindFirstChild("GridironUI")
local hud = ui and ui:FindFirstChild("BroadcastMatchHUD")
if not hud or not hud:IsA("ScreenGui") then return end

local source = [=[
local player = game:GetService("Players").LocalPlayer
local hud = script.Parent

local function update()
	local stamina = math.clamp(tonumber(player:GetAttribute("Stamina")) or 100, 0, 100)
	for _, name in ipairs({ "Landscape", "Portrait" }) do
		local layout = hud:FindFirstChild(name)
		local card = layout and layout:FindFirstChild("ControlledPlayer")
		local label = card and card:FindFirstChild("StaminaValue")
		local track = card and card:FindFirstChild("Stamina")
		local fill = track and track:FindFirstChild("Fill")
		if label and label:IsA("TextLabel") then label.Text = ("%d%%"):format(math.round(stamina)) end
		if fill and fill:IsA("GuiObject") then fill.Size = UDim2.fromScale(stamina / 100, 1) end
	end
end

player:GetAttributeChangedSignal("Stamina"):Connect(update)
update()
]=]

local binder = hud:FindFirstChild("GridironStaminaDisplay")
if binder and not binder:IsA("LocalScript") then return end
if not binder then
	binder = Instance.new("LocalScript")
	binder.Name = "GridironStaminaDisplay"
end
if binder.Source ~= source then binder.Source = source end
binder.Parent = hud
