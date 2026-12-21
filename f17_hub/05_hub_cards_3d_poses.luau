-- f17_hub/05_hub_cards_3d_poses.luau
-- Preserves the direct CardIllustration children on all 4 Home cards (with zero primitive stand-ins),
-- ensuring each sits at ZIndex = 2 above CardBackdrop (1) and below TopSheen/BottomScrim/Title (4-8),
-- and restores the verified rbxassetid if a CardIllustration is ever missing.

local grid = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("Root"):WaitForChild("Views"):WaitForChild("HubView"):WaitForChild("CardGrid")

local ART_IDS = {
	PlayNowCard = "rbxassetid://106009446723027",
	MyPlayerCard = "rbxassetid://132536379653428",
	StoreCard = "rbxassetid://88740507142166",
	SeasonPassCard = "rbxassetid://70781891877981",
}

for cardName, assetId in pairs(ART_IDS) do
	local card = grid:FindFirstChild(cardName)
	if card then
		for _, n in ipairs({ "CardViewport", "CardArt" }) do
			local old = card:FindFirstChild(n)
			if old then old:Destroy() end
		end
		local ill = card:FindFirstChild("CardIllustration")
		if not ill or not ill:IsA("ImageLabel") then
			if ill then ill:Destroy() end
			ill = Instance.new("ImageLabel")
			ill.Name = "CardIllustration"
			ill.Size = UDim2.fromScale(1, 1)
			ill.BackgroundTransparency = 1
			ill.ScaleType = Enum.ScaleType.Crop
			ill.Image = assetId
			ill.Parent = card
		else
			if ill.Image == "" then ill.Image = assetId end
		end
		ill.ZIndex = 2
		if not ill:FindFirstChildOfClass("UICorner") then
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0, 18)
			c.Parent = ill
		end
	end
end

print("[f17_hub 05] Preserved CardIllustration artwork on all 4 Home cards (ZIndex 2).")
