local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local starter = game:GetService("StarterGui")
local root = starter:FindFirstChild("GridironUI")
assert(root and root:GetAttribute("InstallStep") == 13, "Run chunk 13 first, in order.")
local setup = assert(root:FindFirstChild("InstallHelpers"), "Missing InstallHelpers; restart at 01.")

setup:SetAttribute("Navigation1", [==[
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

-- PRODUCT ID CONFIG: 0 disables checkout. Set IDs only after server fulfillment is live.
local products = {
	Coins500 = {kind = "Product", id = 0},
	Coins2500 = {kind = "Product", id = 0},
	LockerGamePass = {kind = "GamePass", id = 0},
	PremiumPass = {kind = "GamePass", id = 0},
}

local robux = "\u{E002} "

local function promptPurchase(key)
	local product = products[key]
	if not product or product.id == 0 then return end
	local ok, err = pcall(function()
		if product.kind == "Product" then
			MarketplaceService:PromptProductPurchase(Players.LocalPlayer, product.id)
		else
			MarketplaceService:PromptGamePassPurchase(Players.LocalPlayer, product.id)
		end
	end)
	if not ok then warn("Gridiron checkout: " .. tostring(err)) end
end

local function refreshPrices(store)
	local nodes = store:GetDescendants()
	for key, product in pairs(products) do
		if product.id > 0 then
			local priceNodes, buttons = {}, {}
			for _, node in ipairs(nodes) do
				if node:GetAttribute("ProductPrice") == key then
					node.Text = "Loading price"
					table.insert(priceNodes, node)
				elseif node:GetAttribute("ProductButton") == key then
					table.insert(buttons, node)
				end
			end
			task.spawn(function()
				local infoType = product.kind == "Product" and Enum.InfoType.Product or Enum.InfoType.GamePass
				local ok, info = pcall(function()
					return MarketplaceService:GetProductInfo(product.id, infoType)
				end)
				local available = ok and info.IsForSale and type(info.PriceInRobux) == "number"
				for _, node in ipairs(priceNodes) do
					node.Text = available and robux .. info.PriceInRobux or "Unavailable"
				end
				if not available then return end
				for _, node in ipairs(buttons) do
					node.Text = "Buy"
					node.Active, node.Selectable, node.AutoButtonColor = true, true, true
					node.Activated:Connect(function() promptPurchase(key) end)
				end
			end)
		end
	end
end

local GuiService = game:GetService("GuiService")
local Input = game:GetService("UserInputService")
local root = script.Parent.Parent
local steps = {"Position", "PlayStyle", "Frame", "Look", "Ratings", "Finish"}
local back = {
	MyPlayer = "MainHub", StoreSeasonPass = "MainHub", BroadcastMatchHUD = "MainHub",
	PlayStyle = "Position", Frame = "PlayStyle", Look = "Frame", Ratings = "Look", Finish = "Ratings",
}
local roleName = {QB = "Quarterback", WR = "Wide Receiver", RB = "Running Back", CB = "Cornerback", S = "Safety", DL = "Defensive Line"}
local rolePurpose = {
	QB = "Lead the passing attack.", WR = "Stretch coverage, find space and finish the catch. On defense, stay in phase and play the ball.",
	RB = "Find the crease and explode.", CB = "Challenge receivers at the break.", S = "Read the field and close deep.",
	DL = "Collapse the pocket. Set the edge.",
}
local styleHelp = {
	["Route Runner"] = "Win early with sharp cuts and reliable separation.",
	["Deep Threat"] = "Win vertically and track the ball over your shoulder.",
	["Possession Receiver"] = "Control the middle and hold on in traffic.",
	["Physical Receiver"] = "Win contested throws and run through contact.",
}
local choices = {
	Primary = "WR", Style = "Route Runner", Secondary = "RB", Body = "Athletic", Arms = "Normal", Hand = "Right",
	LookTab = "Hair", Skin = "Honey", Hair = "Low Fade", ["Facial Hair"] = "Clean", Brows = "Natural",
	Camera = "Full Body", RatingsTab = "Receiving", StoreTab = "Store",
}
local looks = {"Skin", "Hair", "Facial Hair", "Brows"}
local skinTones = {"624139", "885A48", "A36B4D", "AD7D66", "B98A65", "C69B78", "DCB18E", "EBC8AD"}
local bounds = {Height = {68, 77, 1}, Weight = {175, 215, 5}}
local frameValues = {Height = 72, Weight = 190}
local caps, ratings, ratingOrder = {}, {}, {}
local optionLists = {}
local buttons, boundTexts, boundMeters, tabs, dialogs, cameras, roleLabels = {}, {}, {}, {}, {}, {}, {}
local layouts = {}
local activeName, activeDialog, mobile = "MainHub", nil, false
local currentRating = "Catching"
local points, totalPoints, pointCost = 1100, 1100, 20
local activeStyle, activeDetails = "ROUTE RUNNER", "WR · 6′0″ · 190 LB"
local yaw, previousLook = .28, nil

for _, gui in ipairs(root:GetChildren()) do
	if gui:IsA("ScreenGui") then layouts[gui.Name] = {gui.Landscape, gui.Portrait} end
end

for _, node in ipairs(root:GetDescendants()) do
	if node:IsA("TextButton") and node:GetAttribute("Action") then
		table.insert(buttons, node)
		local group, value = node:GetAttribute("ChoiceGroup"), node:GetAttribute("ChoiceValue")
		if table.find(looks, group) then
			optionLists[group] = optionLists[group] or {}
			local index = tonumber(string.match(node.Parent.Name, "%d+$"))
			optionLists[group][index] = value
		end
	end
	if node:GetAttribute("BoundText") then table.insert(boundTexts, node) end
	if node:GetAttribute("BoundMeter") then table.insert(boundMeters, node) end
	if node:GetAttribute("TabGroup") then table.insert(tabs, node) end
	if node:GetAttribute("Dialog") then table.insert(dialogs, node) end
	if node:GetAttribute("RoleInspector") then table.insert(roleLabels, node) end
	if node:IsA("ViewportFrame") and node.CurrentCamera then table.insert(cameras, node) end
	local key = node:GetAttribute("RatingRow")
	if key and not caps[key] then
		caps[key], ratings[key] = node:GetAttribute("RatingCap"), 60
		table.insert(ratingOrder, key)
	end
end

]==])

root:SetAttribute("InstallStep", 14)
print("Gridiron UI 14: navigation 1 complete.")
