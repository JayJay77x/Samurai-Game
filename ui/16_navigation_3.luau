local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local starter = game:GetService("StarterGui")
local root = starter:FindFirstChild("GridironUI")
assert(root and root:GetAttribute("InstallStep") == 15, "Run chunk 15 first, in order.")
local setup = assert(root:FindFirstChild("InstallHelpers"), "Missing InstallHelpers; restart at 01.")

setup:SetAttribute("Navigation3", [==[
local function activate(node)
	local action = node:GetAttribute("Action")
	local kind, value = string.match(action, "^([^:]+):?(.*)$")
	if activeDialog and not node:FindFirstAncestor(activeDialog) then return end
	if kind == "open" then
		show(value)
	elseif kind == "show" then
		activeDialog = value
		layoutDialogs()
		GuiService.SelectedObject = nil
	elseif kind == "close" then
		activeDialog = nil
		layoutDialogs()
	elseif kind == "choice" then
		setChoice(node:GetAttribute("ChoiceGroup"), node:GetAttribute("ChoiceValue"))
	elseif kind == "set" then
		local group, target = string.match(value, "^([^:]+):(.+)$")
		setChoice(group, target)
	elseif kind == "adjust" then
		local key, delta = string.match(value, "^([^:]+):(-?%d+)$")
		local limits = bounds[key]
		frameValues[key] = math.clamp(frameValues[key] + tonumber(delta) * limits[3], limits[1], limits[2])
	elseif kind == "rate" then
		local key, delta = string.match(value, "^(.-):(-?%d+)$")
		adjustRating(key, tonumber(delta))
	elseif kind == "look" then
		local group = choices.LookTab
		local options = optionLists[group]
		local index = table.find(options, choices[group])
		choices[group] = options[(index - 1 + tonumber(value)) % #options + 1]
	elseif kind == "randomize" then
		previousLook = {}
		for _, group in ipairs(looks) do
			previousLook[group] = choices[group]
			local options = optionLists[group]
			choices[group] = options[math.random(#options)]
		end
	elseif kind == "undo" and previousLook then
		for _, group in ipairs(looks) do choices[group] = previousLook[group] end
		previousLook = nil
	elseif kind == "rotate" then
		yaw = (yaw + math.pi / 4) % (2 * math.pi)
	elseif kind == "preview" then
		local wrapper = node.Parent
		local open = not wrapper.AthleteStage.Visible
		wrapper.AthleteStage.Visible = open
		wrapper.Size = UDim2.new(1, 0, 0, open and 350 or 48)
		node.Text = open and "Hide athlete preview  −" or "Show athlete preview  +"
	elseif kind == "reset" then
		for key in pairs(ratings) do ratings[key] = 60 end
		points, activeDialog = totalPoints, nil
		layoutDialogs()
	elseif kind == "auto" then
		local previous = currentRating
		for _, key in ipairs(ratingOrder) do
			while ratings[key] < caps[key] and points >= pointCost do adjustRating(key, 1) end
			if points < pointCost then break end
		end
		currentRating = previous
	elseif kind == "create" then
		activeStyle = string.upper(choices.Style)
		activeDetails = string.format("%s · %d′%d″ · %d LB", choices.Primary, math.floor(frameValues.Height / 12), frameValues.Height % 12, frameValues.Weight)
		show("MyPlayer")
	end
	refresh()
end

for _, node in ipairs(buttons) do
	node.Activated:Connect(function() activate(node) end)
end
Input.InputBegan:Connect(function(input, processed)
	if processed or (input.KeyCode ~= Enum.KeyCode.ButtonB and input.KeyCode ~= Enum.KeyCode.Backspace) then return end
	if activeDialog then
		activeDialog = nil
		layoutDialogs()
	elseif activeName == steps[1] then
		activeDialog = "LeaveCreator"
		layoutDialogs()
	elseif back[activeName] then
		show(back[activeName])
	end
end)
script.Parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(adapt)
show("MainHub")
adapt()
refresh()
refreshPrices(root:FindFirstChild("StoreSeasonPass"))
]==])

root:SetAttribute("InstallStep", 16)
print("Gridiron UI 16: navigation 3 complete.")
