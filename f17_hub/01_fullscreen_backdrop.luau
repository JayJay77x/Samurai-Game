-- f17_hub/01_fullscreen_backdrop.luau
-- Idempotent patch on top of f16: moves full-screen dark stadium vignette & edge shades directly
-- onto GridironUI (outside Root/UIScale) so the backdrop always covers 100% edge-to-edge.

local StarterGui = game:GetService("StarterGui")
local gui = StarterGui:WaitForChild("GridironUI") :: ScreenGui
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local root = gui:WaitForChild("Root") :: Frame
root.Size = UDim2.fromScale(1, 1)
root.Position = UDim2.fromScale(0, 0)
root.AnchorPoint = Vector2.new(0, 0)
root.BackgroundTransparency = 1
root.ZIndex = 5

local function mk(cls: string, parent: Instance, props: { [string]: any }): any
	local inst = Instance.new(cls)
	for k, v in pairs(props) do (inst :: any)[k] = v end
	inst.Parent = parent
	return inst
end

for _, holder in ipairs({ root, gui }) do
	for _, n in ipairs({ "StageVignette", "TopShade", "BottomShade" }) do
		local old = holder:FindFirstChild(n)
		if old then old:Destroy() end
	end
end

local vig = mk("Frame", gui, { Name = "StageVignette", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromHex("#050811"), BorderSizePixel = 0, ZIndex = 0 })
mk("UIGradient", vig, {
	Rotation = 0,
	Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.22),
		NumberSequenceKeypoint.new(0.42, 0.56),
		NumberSequenceKeypoint.new(0.72, 0.88),
		NumberSequenceKeypoint.new(1, 0.94),
	}),
})

local topShade = mk("Frame", gui, { Name = "TopShade", Size = UDim2.new(1, 0, 0, 170), BackgroundColor3 = Color3.fromHex("#04070E"), BorderSizePixel = 0, ZIndex = 1 })
mk("UIGradient", topShade, {
	Rotation = 90,
	Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(0.65, 0.52), NumberSequenceKeypoint.new(1, 1) }),
})

local botShade = mk("Frame", gui, { Name = "BottomShade", Size = UDim2.new(1, 0, 0, 100), Position = UDim2.new(0, 0, 1, 0), AnchorPoint = Vector2.new(0, 1), BackgroundColor3 = Color3.fromHex("#04070E"), BorderSizePixel = 0, ZIndex = 1 })
mk("UIGradient", botShade, {
	Rotation = 90,
	Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.22) }),
})

print("[f17_hub 01] Installed 100% edge-to-edge full-screen backdrop.")
