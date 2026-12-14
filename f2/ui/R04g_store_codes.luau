local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local ui = game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R04Step") == 6, "Run R04f first.")
local storage = game:GetService("ReplicatedStorage")
local remote = storage:FindFirstChild("GridironRedeemCode") or Instance.new("RemoteFunction")
assert(remote:IsA("RemoteFunction"), "GridironRedeemCode must be a RemoteFunction.")
remote.Name,remote.Parent = "GridironRedeemCode",storage
local U = require(ui.MainHub.InterfaceR04)
local store = ui.StoreSeasonPass
for _, layout in ipairs({store.Landscape,store.Portrait}) do
	local mobile = layout == store.Portrait
	local season = mobile and layout.ScrollArea.Content.SeasonPage or layout.SeasonPage
	if mobile then season.StoreTabs.Size = UDim2.new(1,-100,0,48) end
	local button = U.text("TextButton",season,"OpenCodes","Codes",UDim2.new(1,-92,0,0),U.size(92,48),16,14,"29463E")
	button:SetAttribute("Action","show:Codes")
	local modal = U.new("Frame",layout,"Codes",U.loc(0,0),UDim2.fromScale(1,1),"081016")
	modal.Active,modal.Visible,modal.BackgroundTransparency,modal.ZIndex = true,false,.12,20
	modal:SetAttribute("Dialog",true)
	local pane = U.new("Frame",modal,"RedeemPane",UDim2.fromScale(.5,.5),
		mobile and UDim2.new(1,-24,0,276) or U.size(428,276),"18262C")
	pane.AnchorPoint = Vector2.new(.5,.5)
	U.text("TextLabel",pane,"Heading","REDEEM A CODE",U.loc(14,16),UDim2.new(1,-78,0,40),30,20,nil,true)
	local close = U.text("TextButton",pane,"Close","×",UDim2.new(1,-55,0,10),U.size(44,44),22,16,"2B373D")
	close:SetAttribute("Action","close:Codes")
	local field = U.new("TextBox",pane,"CodeEntry",U.loc(14,72),UDim2.new(1,-28,0,50),"0D171C")
	field.Text,field.PlaceholderText,field.ClearTextOnFocus = "","Enter code",false
	field.TextSize,field.TextColor3,field.TextTruncate = 16,Color3.fromHex("EDF3EB"),Enum.TextTruncate.AtEnd
	local submit = U.text("TextButton",pane,"Redeem","Redeem",U.loc(14,133),UDim2.new(1,-28,0,48),17,14,"32674E")
	submit:SetAttribute("RedeemCode",true)
	local status = U.text("TextLabel",pane,"Status","Codes are checked by the server.",U.loc(14,194),UDim2.new(1,-28,0,60),15,14)
	status.TextWrapped = true
end
local client = Instance.new("LocalScript")
client.Name = "StoreCodes"
client.Source = [==[
local remote = game:GetService("ReplicatedStorage"):WaitForChild("GridironRedeemCode")
local store = script.Parent.Parent.StoreSeasonPass
local pending = false
for _, layout in ipairs({store.Landscape,store.Portrait}) do
	local pane = layout.Codes.RedeemPane
	pane.Redeem.Activated:Connect(function()
		if pending then return end
		local code = pane.CodeEntry.Text:match("^%s*(.-)%s*$"):upper()
		if #code < 2 or #code > 32 or not code:match("^[A-Z0-9_%-]+$") then
			pane.Status.Text = "Enter a valid code (2–32 characters)."
			return
		end
		-- OnServerInvoke must validate codes, eligibility and rate limits.
		if remote:GetAttribute("ServerReady") ~= true then
			pane.Status.Text = "Code redemption is not live yet."
			return
		end
		pending,pane.Status.Text = true,"Checking code..."
		local ok, redeemed = pcall(function() return remote:InvokeServer(code) end)
		pending = false
		pane.Status.Text = not ok and "Could not reach the code server." or
			(redeemed == true and "Code redeemed." or "Code rejected or already used.")
	end)
end
]==]
client.Parent = ui.MainHub
ui:SetAttribute("R04Step", 7)
print("Gridiron R04g: Store Codes entry, status and guarded validation stub.")
