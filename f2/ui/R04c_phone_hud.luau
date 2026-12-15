local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local ui = game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R04Step") == 2, "Run R04b first.")
local gui = ui.BroadcastMatchHUD
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
local phone, mono = gui.Portrait, Font.fromEnum(Enum.Font.RobotoMono)
local bug, player, exit = phone.ScoreBug, phone.ControlledPlayer, phone.CloseHUD
local function place(node, x, y, w, h, base)
	node.Position = UDim2.new(x/base, 0, 0, y)
	node.Size = UDim2.new(w/base, 0, 0, h)
end
local function type(node, min, max)
	node.TextWrapped, node.TextScaled = false, true
	node.TypeScale.MinTextSize, node.TypeScale.MaxTextSize = min, max
end
bug.Position, bug.Size = UDim2.fromOffset(12, 8), UDim2.new(1, -24, 0, 154)
bug.GridironWordmark.Visible, bug.SpeedMark.Visible = false, false
place(bug.Venue, 12, 3, 158, 27, 366)
bug.Venue.Text, bug.Venue.TextXAlignment = "HARBOR FIELD", Enum.TextXAlignment.Left
place(bug.PreviewFlag, 221, 3, 133, 27, 366)
type(bug.Venue, 13, 15)
type(bug.PreviewFlag, 13, 15)
for i, team in ipairs({bug.Home, bug.Away}) do
	place(team, i == 1 and 0 or 244, 36, 122, 72, 366)
	place(team.TeamCode, 13, 9, 57, 27, 122)
	place(team.TeamName, 13, 41, 57, 18, 122)
	place(team.TeamScore, 72, 8, 41, 53, 122)
	place(team.TeamAccent, i == 1 and 0 or 118, 0, 4, 72, 122)
	team.TeamCode.TextXAlignment, team.TeamName.TextXAlignment = Enum.TextXAlignment.Left, Enum.TextXAlignment.Left
	type(team.TeamCode, 16, 22)
	type(team.TeamName, 13, 15)
	type(team.TeamScore, 20, 31)
end
place(bug.ClockLabel, 126, 41, 114, 22, 366)
place(bug.GameClock, 126, 65, 114, 39, 366)
type(bug.ClockLabel, 13, 13)
type(bug.GameClock, 21, 29)
place(bug.MetaRule, 0, 108, 366, 1, 366)
for i, node in ipairs({bug.Possession, bug.DownAndDistance, bug.PlayClock}) do
	place(node, 4 + (i-1)*122, 109, 114, 42, 366)
	type(node, 13, 13)
end
bug.Possession.Text, bug.PlayClock.Text = "HBR BALL", "PLAY :18"
player.Position, player.Size = UDim2.new(0, 12, 1, -178), UDim2.new(.60, -12, 0, 86)
place(player.JerseyNumber, 8, 8, 40, 37, 222)
place(player.PlayerName, 57, 4, 149, 23, 222)
place(player.PlayerRole, 57, 27, 149, 21, 222)
place(player.StaminaLabel, 8, 49, 101, 21, 222)
place(player.StaminaValue, 118, 49, 96, 21, 222)
place(player.Stamina, 8, 73, 206, 6, 222)
player.PlayerRole.Text = "WR / ON FIELD"
type(player.PlayerName, 16, 18)
type(player.PlayerRole, 13, 14)
type(player.StaminaLabel, 13, 14)
type(player.StaminaValue, 13, 14)
exit.Position, exit.Size = UDim2.new(1, -142, 1, -156), UDim2.fromOffset(130, 48)
exit.Text, exit.FontFace = "Exit HUD", mono
type(exit, 14, 17)
ui:SetAttribute("R04Step", 3)
print("Gridiron R04c: phone score bug and separate thumb-reach HUD exit.")
