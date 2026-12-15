local function ensure(parent, class, name)
	local object = parent:FindFirstChild(name)
	if object then
		assert(object:IsA(class), name .. " has the wrong class")
	else
		object = Instance.new(class)
		object.Name = name
		object.Parent = parent
	end
	return object
end
local object = ensure(game:GetService("ReplicatedStorage"), "ModuleScript", "MatchmakingTypes")
object.Source = [=[
export type Mode = "Park" | "QuickMatch" | "MainMatch"
export type ParkVariant = "2v2" | "3v3"
export type PartyAction = "Create" | "Invite" | "Accept" | "Leave" | "Kick" | "Disband"
export type RosterMember = { userId: number, team: number, partyId: string? }
export type MatchData = {
	matchId: string,
	mode: Mode,
	variant: ParkVariant?,
	bucket: number,
	roster: { RosterMember },
}

return table.freeze({})
]=]
