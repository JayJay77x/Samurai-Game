-- f17_gameplay/02_overhead_wl_record.luau
-- Edit-mode idempotent chunk (<8KB): creates editable BillboardGui template
-- ReplicatedStorage.GridironGameplay.GridironRecordBillboard and installs
-- ServerScriptService.OverheadRecordService to display every player's live W-L record
-- above their head in Park & Ranked (0-0 white/neutral, green if W>L, red if L>W).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local gpFolder = ReplicatedStorage:FindFirstChild("GridironGameplay")
if not (gpFolder and gpFolder:IsA("Folder")) then
	if gpFolder then gpFolder:Destroy() end
	gpFolder = Instance.new("Folder")
	gpFolder.Name = "GridironGameplay"
	gpFolder.Parent = ReplicatedStorage
end

local oldTpl = gpFolder:FindFirstChild("GridironRecordBillboard")
if oldTpl then oldTpl:Destroy() end

-- Editable BillboardGui template
local bb = Instance.new("BillboardGui")
bb.Name = "GridironRecordBillboard"
bb.Size = UDim2.fromOffset(146, 46)
bb.StudsOffsetWorldSpace = Vector3.new(0, 2.55, 0)
bb.MaxDistance = 95
bb.AlwaysOnTop = false
bb.LightInfluence = 0
bb.ResetOnSpawn = false
bb.Parent = gpFolder

local pill = Instance.new("Frame")
pill.Name = "Pill"
pill.Size = UDim2.fromScale(1, 1)
pill.BackgroundColor3 = Color3.fromHex("#090D16")
pill.BackgroundTransparency = 0.14
pill.BorderSizePixel = 0
pill.Parent = bb

local cr = Instance.new("UICorner")
cr.CornerRadius = UDim.new(0, 10)
cr.Parent = pill

local st = Instance.new("UIStroke")
st.Name = "BorderStroke"
st.Color = Color3.fromHex("#64748B")
st.Thickness = 1.6
st.Transparency = 0.15
st.Parent = pill

local nameLbl = Instance.new("TextLabel")
nameLbl.Name = "NameLabel"
nameLbl.Size = UDim2.new(1, -12, 0, 16)
nameLbl.Position = UDim2.fromOffset(6, 4)
nameLbl.BackgroundTransparency = 1
nameLbl.Font = Enum.Font.GothamBold
nameLbl.TextSize = 11
nameLbl.TextColor3 = Color3.fromHex("#CBD5E1")
nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
nameLbl.Text = "PLAYER"
nameLbl.Parent = pill

local row = Instance.new("Frame")
row.Name = "RecordRow"
row.Size = UDim2.new(1, -12, 0, 22)
row.Position = UDim2.fromOffset(6, 20)
row.BackgroundTransparency = 1
row.Parent = pill

local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Horizontal
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.VerticalAlignment = Enum.VerticalAlignment.Center
layout.Padding = UDim.new(0, 6)
layout.Parent = row

local dot = Instance.new("Frame")
dot.Name = "StatusDot"
dot.Size = UDim2.fromOffset(8, 8)
dot.BackgroundColor3 = Color3.fromHex("#FFFFFF")
dot.BorderSizePixel = 0
dot.LayoutOrder = 1
dot.Parent = row
local dotCr = Instance.new("UICorner")
dotCr.CornerRadius = UDim.new(1, 0)
dotCr.Parent = dot

local recLbl = Instance.new("TextLabel")
recLbl.Name = "RecordLabel"
recLbl.Size = UDim2.fromOffset(90, 22)
recLbl.AutomaticSize = Enum.AutomaticSize.X
recLbl.BackgroundTransparency = 1
recLbl.Font = Enum.Font.GothamBlack
recLbl.TextSize = 16
recLbl.TextColor3 = Color3.fromHex("#FFFFFF")
recLbl.Text = "0-0"
recLbl.LayoutOrder = 2
recLbl.Parent = row

local recStroke = Instance.new("UIStroke")
recStroke.Color = Color3.fromRGB(0, 0, 0)
recStroke.Thickness = 1.4
recStroke.Transparency = 0.25
recStroke.Parent = recLbl

-- Server script that attaches & live-updates every player's overhead W-L record
local oldSrv = ServerScriptService:FindFirstChild("OverheadRecordService")
if oldSrv then oldSrv:Destroy() end

local srv = Instance.new("Script")
srv.Name = "OverheadRecordService"
srv.Source = [=[
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local template = ReplicatedStorage:WaitForChild("GridironGameplay"):WaitForChild("GridironRecordBillboard") :: BillboardGui

local COL_NEUTRAL = Color3.fromHex("#FFFFFF")
local COL_GREEN = Color3.fromHex("#22C55E")
local COL_RED = Color3.fromHex("#EF4444")
local BORDER_NEUTRAL = Color3.fromHex("#64748B")

local function recordColors(wins: number, losses: number): (Color3, Color3)
	if wins > losses then
		return COL_GREEN, COL_GREEN
	elseif losses > wins then
		return COL_RED, COL_RED
	end
	return COL_NEUTRAL, BORDER_NEUTRAL
end

local function updateBillboard(player: Player, character: Model?)
	local char = character or player.Character
	if not char then return end
	local head = char:FindFirstChild("Head")
	if not (head and head:IsA("BasePart")) then return end

	local bb = head:FindFirstChild("GridironRecordBillboard") :: BillboardGui?
	if not bb then
		bb = template:Clone()
		bb.Adornee = head
		bb.Parent = head
	end

	local wins = math.max(0, math.floor(tonumber(player:GetAttribute("Wins")) or 0))
	local losses = math.max(0, math.floor(tonumber(player:GetAttribute("Losses")) or 0))
	local textCol, borderCol = recordColors(wins, losses)

	local pill = bb:FindFirstChild("Pill")
	if not pill then return end
	local nameLbl = pill:FindFirstChild("NameLabel") :: TextLabel?
	if nameLbl then nameLbl.Text = string.upper(player.DisplayName) end

	local border = pill:FindFirstChild("BorderStroke") :: UIStroke?
	if border then border.Color = borderCol end

	local row = pill:FindFirstChild("RecordRow")
	if row then
		local dot = row:FindFirstChild("StatusDot") :: Frame?
		if dot then dot.BackgroundColor3 = textCol end
		local recLbl = row:FindFirstChild("RecordLabel") :: TextLabel?
		if recLbl then
			recLbl.Text = string.format("%d-%d", wins, losses)
			recLbl.TextColor3 = textCol
		end
	end
end

local function bindPlayer(player: Player)
	player.CharacterAdded:Connect(function(char)
		char:WaitForChild("Head", 10)
		updateBillboard(player, char)
	end)
	player:GetAttributeChangedSignal("Wins"):Connect(function()
		updateBillboard(player)
	end)
	player:GetAttributeChangedSignal("Losses"):Connect(function()
		updateBillboard(player)
	end)
	if player.Character then
		updateBillboard(player, player.Character)
	end
end

Players.PlayerAdded:Connect(bindPlayer)
for _, p in ipairs(Players:GetPlayers()) do
	bindPlayer(p)
end
]=]
srv.Parent = ServerScriptService

print("[f17_gameplay 02] Installed GridironRecordBillboard template + OverheadRecordService.")
