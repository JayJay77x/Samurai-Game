local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local starter = game:GetService("StarterGui")
local root = starter:FindFirstChild("GridironUI")
assert(root and root:GetAttribute("InstallStep") == 14, "Run chunk 14 first, in order.")
local setup = assert(root:FindFirstChild("InstallHelpers"), "Missing InstallHelpers; restart at 01.")

setup:SetAttribute("Navigation2", [==[
local function updateCamera(view)
	local look = view:FindFirstAncestor("Look") ~= nil
	local close = look and choices.Camera == "Face"
	local radius, height, target = 15.6, 4.1, 3.45
	if close then radius, height, target = 4.9, 6.66, 6.20 end
	view.CurrentCamera.CFrame = CFrame.lookAt(
		Vector3.new(math.sin(yaw) * radius, height, math.cos(yaw) * radius), Vector3.new(0, target, 0))
	local head = look and view.PreviewWorld.GridironAthlete12:FindFirstChild("Head")
	local hair = look and view.PreviewWorld.GridironAthlete12:FindFirstChild("LowFade")
	if head then
		local index = table.find(optionLists.Skin, choices.Skin)
		head.Color = Color3.fromHex(skinTones[index])
	end
	if hair then
		local index = table.find(optionLists.Hair, choices.Hair)
		hair.Transparency = index == 1 and 1 or 0
		hair.Size = Vector3.new(1.39, ({.70, .70, .91, .95, .80, .78, .59, .98})[index], 1.39)
	end
end

local function refresh()
	local height = string.format("%d′%d″", math.floor(frameValues.Height / 12), frameValues.Height % 12)
	local weight = tostring(frameValues.Weight) .. " LB"
	local budget = points >= 1000 and "1," .. string.format("%03d", points - 1000) or tostring(points)
	local lookName = choices.LookTab
	local lookIndex = table.find(optionLists[lookName], choices[lookName])
	local secondary = choices.Secondary == "None" and "" or " · Secondary " .. choices.Secondary
	local values = {
		Height = height, Weight = weight, Body = string.upper(choices.Body), Arms = string.upper(choices.Arms), Hand = string.upper(choices.Hand),
		StyleName = string.upper(choices.Style), StyleDescription = styleHelp[choices.Style], StyleContext = string.upper(roleName[choices.Primary] .. " / Play Style"),
		SecondaryHelp = choices.Secondary == "RB" and "RB boosts the example Carrying cap." or "Secondary role is optional.",
		RoleName = roleName[choices.Primary] .. " · " .. choices.Primary,
		RoleSummary = string.upper(choices.Primary .. secondary), StyleSummary = choices.Style .. secondary,
		FrameDetails = table.concat({height, weight, choices.Body, choices.Arms, choices.Hand}, " · "),
		LookLabel = string.upper(lookName .. " / Selected"), LookName = string.upper(choices[lookName]), LookIndex = lookIndex .. " OF " .. #optionLists[lookName],
		Hair = choices.Hair, Budget = budget .. " / 1,100", Unspent = budget .. " points unspent", UnspentShort = budget .. " PTS LEFT",
		RatingName = string.upper(currentRating), RatingContext = string.upper(choices.RatingsTab .. " / Attribute"),
		RatingHelp = currentRating == "Catching" and "Helps you secure the ball on well-timed receptions and finish the play through contact."
			or "Spend or refund local points to preview this attribute.",
		CapTitle = "WHY IS " .. caps[currentRating] .. " THE MAX?",
		CapHelp = "This is the example cap in the local preview. Live build rules are not connected.",
		BadgeProgress = string.format("Catching %d / 72 · Traffic Catch %d / 68", ratings.Catching, ratings["Traffic Catch"]),
		ActiveStyle = activeStyle, ActiveDetails = activeDetails,
	}
	for _, node in ipairs(boundTexts) do
		local key = node:GetAttribute("BoundText")
		local rating = string.match(key, "^rating:(.+)$")
		node.Text = rating and tostring(ratings[rating]) or values[key]
	end
	for _, node in ipairs(boundMeters) do
		local key = node:GetAttribute("BoundMeter")
		local minmax = bounds[key]
		local ratio = key == "Budget" and points / totalPoints
			or (minmax and (frameValues[key] - minmax[1]) / (minmax[2] - minmax[1]))
			or (ratings[key] / 99)
		node.Fill.Size = UDim2.fromScale(ratio, 1)
	end
	for _, node in ipairs(roleLabels) do
		local field = node:GetAttribute("RoleInspector")
		node.Text = field == "Heading" and string.upper(roleName[choices.Primary])
			or (field == "Context" and "SELECTED ROLE / " .. choices.Primary)
			or rolePurpose[choices.Primary]
	end
	for _, node in ipairs(tabs) do node.Visible = choices[node:GetAttribute("TabGroup")] == node:GetAttribute("TabValue") end
	for _, node in ipairs(buttons) do
		local group, value = node:GetAttribute("ChoiceGroup"), node:GetAttribute("ChoiceValue")
		if group then
			local selected = choices[group] == value
			local plain = node:GetAttribute("ChoiceText")
			if plain then
				node.Text = (selected and "✓ " or "") .. plain
				node.BackgroundColor3 = Color3.fromHex(selected and "D9FBEC" or "161E2A")
				node.TextColor3 = Color3.fromHex(selected and "07140E" or "F4F7FC")
			else
				node.Parent.Selected.Visible = selected
				node.Parent.SelectedOutline.Enabled = selected
			end
		end
		local rating, delta = string.match(node:GetAttribute("Action"), "^rate:(.-):(-?%d+)$")
		if rating then
			local available = delta == "1" and (ratings[rating] < caps[rating] and points >= pointCost)
				or (delta == "-1" and ratings[rating] > 60)
			node.TextColor3 = Color3.fromHex(available and "F4F7FC" or "8492AA")
			node.AutoButtonColor = available
		end
	end
	for _, view in ipairs(cameras) do updateCamera(view) end
end

local function layoutDialogs()
	local layout = layouts[activeName][mobile and 2 or 1]
	for _, modal in ipairs(dialogs) do
		modal.Visible = modal.Parent == layout and modal.Name == activeDialog
	end
end

local function show(name)
	if not layouts[name] then return end
	activeName, activeDialog = name, nil
	for key, layout in pairs(layouts) do layout[1].Parent.Enabled = key == name end
	layoutDialogs()
	GuiService.SelectedObject = nil
end

local function adapt()
	local size = script.Parent.AbsoluteSize
	if size.X <= 0 or size.Y <= 0 then return end
	mobile = size.X < 760 or size.X / size.Y < 1.25
	for _, layout in pairs(layouts) do
		layout[1].Visible = not mobile
		layout[2].Visible = mobile
	end
	layoutDialogs()
end

local function setChoice(group, value)
	if group == "Primary" and value == choices.Secondary then choices.Secondary = "None" end
	if group == "Secondary" and value == choices.Primary then return end
	choices[group] = value
	if group == "RatingsTab" then
		local first = {Athletics = "Speed", Passing = "Short Accuracy", Receiving = "Catching", ["Ball Carrier"] = "Carrying", Defense = "Coverage"}
		currentRating = first[value]
	end
end

local function adjustRating(name, delta)
	currentRating = name
	local nextValue = ratings[name] + delta
	if nextValue < 60 or nextValue > caps[name] or (delta == 1 and points < pointCost) then return end
	ratings[name], points = nextValue, points - delta * pointCost
end

]==])

root:SetAttribute("InstallStep", 15)
print("Gridiron UI 15: navigation 2 complete.")
