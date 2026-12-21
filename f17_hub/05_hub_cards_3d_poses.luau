-- f17_hub/05_hub_cards_3d_poses.luau
-- Non-destructive artwork layering guard: preserves all installed high-detail card imagery
-- (ImageLabel / CardViewport / CardArt) with zero primitive Part stand-ins, ensuring installed
-- artwork renders cleanly above CardBackdrop (ZIndex 1) and below TopSheen/BottomScrim/Title (4-8).

local grid = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("Root"):WaitForChild("Views"):WaitForChild("HubView"):WaitForChild("CardGrid")

local CHROME = {
	CardBackdrop = true, TopSheen = true, BottomScrim = true,
	StatusPill = true, Title = true, Sub = true, ActionBtn = true,
}

for _, cardName in ipairs({ "PlayNowCard", "MyPlayerCard", "StoreCard", "SeasonPassCard" }) do
	local card = grid:FindFirstChild(cardName)
	if card then
		for _, ch in ipairs(card:GetChildren()) do
			if ch:IsA("GuiObject") and not CHROME[ch.Name] then
				if ch.ZIndex < 2 or ch.ZIndex >= 4 then
					ch.ZIndex = ch:IsA("ViewportFrame") and 3 or 2
				end
			end
		end
	end
end

print("[f17_hub 05] Preserved installed card imagery & normalized artwork ZIndex (2-3).")
