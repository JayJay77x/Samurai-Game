local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local starter = game:GetService("StarterGui")
local ui = starter:FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("ShowcaseRevision") == 2, "Run R01 and R02 first.")
assert(#starter:GetChildren() == 1, "Unexpected StarterGui children; revision stopped.")

local editorial = {
	MainHub = {"01 / NIGHT SERIES", "GAME DAY", "HARBOR FIELD  /  GRIDIRON PARK"},
	Position = {"BUILD  /  01 OF 06", "POSITION", "PRIMARY ROLE  /  SCOUTING REPORT"},
	PlayStyle = {"BUILD  /  02 OF 06", "PLAY STYLE", "ARCHETYPE  /  SECONDARY ROLE"},
	Frame = {"BUILD  /  03 OF 06", "PHYSICAL PROFILE", "MEASUREMENTS  /  ATTRIBUTE CAPS"},
	Look = {"BUILD  /  04 OF 06", "APPEARANCE", "PLAYER DETAILS  /  CAMERA"},
	Ratings = {"BUILD  /  05 OF 06", "ATTRIBUTES", "POINT BUDGET  /  RATING CAPS"},
	Finish = {"BUILD  /  06 OF 06", "BUILD REVIEW", "DRAFT REPORT  /  SLOT 01"},
	MyPlayer = {"LOCKER ROOM  /  ACTIVE ROSTER", "MYPLAYER", "BUILD SLOTS  /  ROSTER PREVIEW"},
	StoreSeasonPass = {"CATALOG  /  SEASON 01", "STORE & SEASON PASS", "COIN PACKS  /  LOCKER ITEMS  /  REWARDS"},
}
local hubCards = {
	Field = {"01 / PLAY NOW", "Select playlist"},
	Park = {"02 / SOCIAL", "Park preview"},
	Locker = {"03 / LOCKER", "View roster"},
	Pass = {"04 / SEASON", "Open catalog"},
}
local title = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold)
local details = Font.fromEnum(Enum.Font.RobotoMono)
local ink = Color3.fromHex("EAF0EA")
local mint = Color3.fromHex("90D8AB")
local muted = Color3.fromHex("A6B2AF")
local matte = Color3.fromHex("101A1C")
local edge = Color3.fromHex("324244")
local left = Enum.TextXAlignment.Left
local function paint(p, hex) p.BackgroundColor3 = Color3.fromHex(hex) end

local function typeLayout(layout, screen, mobile)
	local scroll = layout:FindFirstChild("ScrollArea")
	local content = scroll and scroll:FindFirstChild("Content") or layout
	local intro = content:FindFirstChild("Intro") or content
	local labels = editorial[screen]
	if labels and intro:FindFirstChild("PageTitle") then
		intro.TitleKicker.Text = labels[1]
		intro.TitleKicker.TextColor3 = mint
		intro.PageTitle.Text = labels[2]
		intro.PageTitle.FontFace = title
		intro.PageTitle.TextColor3 = ink
		intro.PageDescription.Text = labels[3]
		intro.PageDescription.FontFace = details
		intro.PageDescription.TextColor3 = muted
		local cap = intro.PageDescription:FindFirstChild("TypeScale")
		if cap then cap.MaxTextSize = mobile and 11 or 14 end
	end

	if screen == "MainHub" then
		for name, copy in pairs(hubCards) do
			local wrapper = content:FindFirstChild(name .. "Section") or content
			local tile = wrapper:FindFirstChild(name)
			if tile then
				tile.Status.Text = copy[1]
				tile.Details.Description.Text = copy[2]
				tile.Details.Destination.FontFace = title
				tile.Details.ArrowChip.BackgroundTransparency = 1
				tile.Details.ArrowChip.Arrow.TextColor3 = mint
				if tile.Diagram then paint(tile.Diagram, name == "Field" and "15282A" or "111D22") end
				if not mobile then
					local x, y, w, h
					if name == "Field" then x, y, w, h = 64, 286, 708, 382
					elseif name == "Park" then x, y, w, h = 788, 286, 356, 382
					elseif name == "Locker" then x, y, w, h = 64, 684, 528, 268
					else x, y, w, h = 608, 684, 536, 268 end
					tile.Position, tile.Size = UDim2.fromScale(x / 1920, y / 1080), UDim2.fromScale(w / 1920, h / 1080)
				end
			end
		end
	elseif screen == "BroadcastMatchHUD" then
		local bug = layout:FindFirstChild("ScoreBug")
		if bug then
			paint(bug, "0F171B")
			paint(bug.Home, "143833")
			paint(bug.Away, "263548")
			paint(bug.Away.TeamAccent, "98A9BF")
			bug.PreviewFlag.Text = "EXHIBITION"
			bug.Home.TeamCode.TextXAlignment = left
			bug.Home.TeamName.TextXAlignment = left
		end
	end

	for _, node in ipairs(layout:GetDescendants()) do
		if node:IsA("UICorner") then
			node.CornerRadius = UDim.new(0, node.Parent:IsA("TextButton") and 3 or 5)
		elseif node:IsA("UIStroke") and node.Name == "Outline" then
			node.Color = edge
		elseif node:IsA("UIGradient") and node.Name == "SurfaceGradient" then
			node.Enabled = false
			paint(node.Parent, "19292D")
		elseif node:IsA("TextLabel") then
			if node.Name == "StageKicker" then
				node.Text = screen == "MainHub" and "ROSTER SHOWCASE" or "PLAYER PREVIEW"
				node.TextXAlignment, node.TextColor3 = left, mint
				node.Position, node.Size = UDim2.fromOffset(14, 6), UDim2.new(1, -28, 0, 24)
			elseif node.Name == "BadgeName" then
				node.Text = "Sure Hands"
			elseif node.Name == "Context" then
				node.TextColor3 = muted
			elseif node.Name == "Heading" or node.Name == "Archetype" then
				node.FontFace = title
			end
		elseif node:IsA("Frame") and node.Name == "AthleteStage" then
			node.BackgroundColor3 = matte
			for _, cue in ipairs({"StageBrackets", "SpotlightRing"}) do
				local layer = node:FindFirstChild(cue)
				if layer then layer.Visible = false end
			end
			local viewport = node:FindFirstChild("AthleteViewport")
			if viewport then
				viewport.Position = UDim2.fromOffset(1, 34)
				viewport.Size = UDim2.new(1, -2, 1, screen == "MainHub" and -126 or -86)
			end
			local rotate = node:FindFirstChild("RotatePreview")
			if rotate then rotate.Text = "Rotate view" end
		end
	end
end

for _, gui in ipairs(ui:GetChildren()) do
	if gui:IsA("ScreenGui") then
		typeLayout(gui.Landscape, gui.Name, false)
		typeLayout(gui.Portrait, gui.Name, true)
	end
end
ui:SetAttribute("ShowcaseRevision", 3)
print("Gridiron R03: broadcast typography, asymmetric hub and simplified cards applied.")
