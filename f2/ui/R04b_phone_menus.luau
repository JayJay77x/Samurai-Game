local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local ui = game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R04Step") == 1, "Run R04a first.")

local phoneWidths = {Position=true, PlayStyle=true, Frame=true, Look=true, Ratings=true, Finish=true, MyPlayer=true}
local function place(node, x, y, width, height, base)
	node.Position = UDim2.new(x/(base or 366), 0, 0, y)
	node.Size = UDim2.new(width/(base or 366), 0, 0, height)
end
local function typeSize(node, floor, ceiling)
	local scale = node:FindFirstChild("TypeScale")
	if not scale then return end
	scale.MaxTextSize = math.max(ceiling or scale.MaxTextSize, floor)
	scale.MinTextSize = floor
end
local function shortTab(node, text)
	node.Text = text
	node:SetAttribute("ChoiceText", text)
end
local function numbers(plate, h)
	place(plate.Overall, 10, 8, 68, 38, 334)
	place(plate.OverallUnit, 10, 47, 68, 23, 334)
	place(plate.BuildStatus, 92, 6, 230, 18, 334)
	place(plate.Archetype, 92, 25, 230, 29, 334)
	place(plate.BuildDetails, 92, 56, 230, 23, 334)
	local badge = plate.OverallBadge
	place(badge, 10, 8, 68, h-16, 334)
end
local function sheet(modal)
	local pane = modal.Inspector
	local entries = 0
	for _, node in ipairs(pane:GetChildren()) do
		if node:IsA("TextButton") and node.Name:match("^Action%d+$") then entries += 1 end
	end
	pane.Size = UDim2.new(1, -24, 0, 174 + entries*56)
	place(pane.Close, 310, 8, 44, 44)
	place(pane.Context, 16, 12, 284, 24)
	place(pane.Heading, 16, 52, 334, 40)
	place(pane.Description, 16, 94, 334, 64)
	place(pane.Divider, 16, 160, 334, 1)
	for i = 1, entries do place(pane["Action"..i], 16, 172+(i-1)*56, 334, 46) end
end

for name in pairs(phoneWidths) do
	local gui = ui[name]
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	local phone = gui.Portrait
	local scroll, footer = phone.ScrollArea, phone.Footer
	scroll.Position, scroll.Size = UDim2.fromOffset(0, 60), UDim2.new(1, 0, 1, -134)
	scroll.ClipsDescendants = true
	local content = scroll.Content
	content.Position, content.Size = UDim2.fromOffset(12, 0), UDim2.new(1, -24, 0, 0)
	content.ReadingOrder.Padding = UDim.new(0, 12)
	local tail = content:FindFirstChild("BottomBreathingRoom") or Instance.new("Frame")
	tail.Name, tail.BackgroundTransparency, tail.LayoutOrder = "BottomBreathingRoom", 1, 99
	tail.Size, tail.Parent = UDim2.new(1, 0, 0, 4), content
	local intro = content.Intro
	intro.Size = UDim2.new(1, 0, 0, 101)
	place(intro.TitleKicker, 24, 0, 342, 20)
	place(intro.PageTitle, 0, 21, 366, 46)
	place(intro.PageDescription, 0, 68, 366, 27)
	footer.Position, footer.Size = UDim2.new(0, 12, 1, -70), UDim2.new(1, -24, 0, 70)
	place(footer.Back, 0, 9, 84, 50)
	footer.Back.Text = "Back"
	if footer:FindFirstChild("Continue") then place(footer.Continue, 220, 9, 146, 50) end
	local unspent = footer:FindFirstChild("Unspent")
	if unspent then place(unspent, 89, 9, 126, 50) end
	for _, node in ipairs(phone:GetDescendants()) do
		if node:IsA("TextButton") and node.Text ~= "" then
			node.TextWrapped = false
			typeSize(node, 14)
		elseif node:IsA("TextLabel") then
			local compact = node.Name == "TitleKicker" or node.Name == "Currency" or node.Name == "Index"
				or node.Name == "Minimum" or node.Name == "Maximum" or node.Name == "CapLabel"
				or node.Name == "BuildStatus"
			typeSize(node, compact and 12 or 14)
		end
	end
	for _, node in ipairs(phone:GetChildren()) do if node:GetAttribute("Dialog") then sheet(node) end end
	local input = content:FindFirstChild("Inputs")
	if name == "Position" then
		local copy = {
			QB="Run the passing game.", WR="Separate and finish.", RB="Find the crease.",
			CB="Challenge the catch.", S="Take away deep routes.", DL="Set the edge.",
		}
		for id, text in pairs(copy) do
			local card = input[id.."RoleCard"]
			card.Purpose.Text = text
			card:FindFirstChild("Position").Size = UDim2.new(1, -26, 0, 25)
		end
	elseif name == "Frame" then
		for _, id in ipairs({"Height", "Weight", "Body", "Arms", "Hand"}) do
			local card = input[id.."Control"]
			place(card.Value, 124, 3, 229, 34)
			place(card.Help, 13, 39, 340, 23)
		end
		content.Context.Inspector.CapColumn.Text = "ATTRIBUTE          DELTA    MAX"
	elseif name == "Look" then
		shortTab(input.AppearanceTabs["Facial Hair"], "Beard")
		for _, picker in ipairs({"SkinPicker", "HairPicker", "Facial HairPicker", "BrowsPicker"}) do
			for _, option in ipairs(input[picker]:GetChildren()) do
				if option:IsA("Frame") then
					option.PortraitArt.Position, option.PortraitArt.Size = UDim2.new(.5, -30, 0, 24), UDim2.fromOffset(60, 60)
					option.OptionName.Position, option.OptionName.Size = UDim2.new(0, 3, 0, 84), UDim2.new(1, -6, 0, 34)
				end
			end
		end
	elseif name == "Ratings" then
		for short, full in pairs({ATH="Athletics", PASS="Passing", REC="Receiving", ["BALL"]="Ball Carrier", DEF="Defense"}) do
			shortTab(input.RatingCategories[full], short)
		end
	elseif name == "Finish" then
		numbers(input.BuildPlate, 90)
	elseif name == "MyPlayer" then
		numbers(content.Builds.BuildSlot01.BuildPlate, 92)
		local roster, builds = content.Roster, content.Builds
		local slot, new = builds.BuildSlot01, builds.NewBuild
		place(slot.Description, 16, 113, 334, 29)
		place(slot.LockerRoom, 16, 146, 334, 48)
		slot.Size, new.Position = UDim2.new(1, 0, 0, 210), UDim2.fromOffset(0, 222)
		builds.Size, roster.Size = UDim2.new(1, 0, 0, 414), UDim2.new(1, 0, 0, 348)
	end
end
ui:SetAttribute("R04Step", 2)
print("Gridiron R04b: phone creator and MyPlayer spacing, safe scroll, sheets and thumb controls.")
