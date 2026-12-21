local fs = require("@lune/fs")
local luau = require("@lune/luau")
local rbx = require("@lune/roblox")

local dir = "f11/stage/"
local files = fs.readDir(dir)
table.sort(files)
local chunks = {}
for _, name in ipairs(files) do
	local index = tonumber(name:match("^(%d%d)_.*%.luau$"))
	if not index then continue end
	local source = fs.readFile(dir .. name)
	assert(not source:find("\r", 1, true), name .. " is not LF-only")
	assert(#source < 8000, name .. " is at or above 8,000 bytes")
	assert(not chunks[index], "Duplicate chunk number: " .. name)
	chunks[index] = luau.compile(source)
	local cursor, count = 1, 0
	while true do
		local _, openEnd, delimiter = source:find("%[(=*)%[", cursor)
		if not openEnd then break end
		local closeStart, closeEnd = source:find("]" .. delimiter .. "]", openEnd + 1, true)
		assert(closeStart, name .. " has an unclosed long string")
		local ok, problem = pcall(luau.compile, source:sub(openEnd + 1, closeStart - 1))
		assert(ok, name .. " embedded block: " .. tostring(problem))
		count += 1
		cursor = closeEnd + 1
	end
	print(("%s: %d LF bytes; outer + %d embedded compile OK"):format(name, #source, count))
end

local function make(class, name, parent)
	local item = rbx.Instance.new(class)
	item.Name, item.Parent = name, parent
	return item
end
local world = make("Workspace", "Workspace")
local gui = make("StarterGui", "StarterGui")
local ui = make("ScreenGui", "GridironUI", gui)
local server = make("ServerScriptService", "ServerScriptService")
local data = make("Folder", "DataSystems", server)
local manager = make("ModuleScript", "DataManager", data)
local active = false
local scope = {
	workspace = world,
	game = {
		PlaceId = 113912396823399,
		GetService = function(_, name)
			assert(name == "RunService", "Unexpected service access: " .. name)
			return { IsRunning = function() return active end }
		end,
	},
}
for _, key in { "Instance", "Enum", "Vector2", "Vector3", "Color3", "CFrame", "UDim2", "ColorSequence",
	"NumberSequence", "NumberSequenceKeypoint", "NumberRange" } do
	scope[key] = rbx[key]
end
local function run(index)
	luau.load(assert(chunks[index]), { debugName = "stage chunk " .. index, environment = scope })()
end
run(1)
run(2)
run(3)
run(4)
local stage = world.GridironShowcaseStage
local turf, goal, floodlights = stage.TurfField, stage.Goalpost, stage.Floodlights
local base, crossbar = goal.BasePad.CFrame, goal.Crossbar.CFrame
local mid = make("Decal", "MidfieldLogo", turf.TurfBand_05)
local endZone = make("Folder", "EndZoneArt", turf)
local unknown = make("Folder", "Unrelated", stage)
local home = make("Part", "Cam_Home", stage.CameraMarkers)

run(9)
run(10)
run(11)
local count = #stage:GetDescendants()
local config, paint = turf.TurfConfig, turf.TurfPaint
local banks, sleeve = stage.StadiumLightsUpgrade, goal.GoalpostPads.OchreSleeve
local paintColor = rbx.Color3.fromRGB(220, 200, 180)
config:SetAttribute("PaintColor", paintColor)
config:SetAttribute("SidelineWidth", 0.8)
config:SetAttribute("StripeCount", 1)
run(1)
run(9)
run(10)
run(11)

assert(#stage:GetDescendants() == count, "Rerunning duplicated or removed stage instances")
assert(world.GridironShowcaseStage == stage and stage.TurfField == turf)
assert(turf.TurfConfig == config and turf.TurfPaint == paint)
assert(turf.TurfBand_28:GetAttribute("MowStripe") == "Light")
assert(math.abs(paint.Sideline_L.Size.X - 0.8) < 0.001 and paint.Sideline_L.Color == paintColor)
assert(turf.YardLines.YardLine_Foreground.Material == rbx.Enum.Material.Fabric)
assert(turf.HashMarks:FindFirstChild("Hash").Color == paintColor)
assert(turf.YardLines.FieldNum_30.SurfaceGui.TextLabel.TextColor3 == paintColor)
assert(stage.StadiumLightsUpgrade == banks and #banks:GetChildren() == 6)
local bank = banks.RimBank_01
assert(bank.Housing.WashAim.StandWash:IsA("SpotLight"))
assert(bank.Lens_1_1.Material == rbx.Enum.Material.Neon)
assert(stage.Floodlights == floodlights and stage.Goalpost == goal)
assert(goal.BasePad.CFrame == base and goal.Crossbar.CFrame == crossbar)
assert(goal.GoalpostPads.OchreSleeve == sleeve and sleeve.CFrame == base and sleeve.Size.Y > goal.BasePad.Size.Y)
assert(mid.Parent == turf.TurfBand_05 and endZone.Parent == turf and unknown.Parent == stage)
assert(home.Parent == stage.CameraMarkers and ui.Parent == gui and manager.Parent == data)

active = true
config:SetAttribute("StripeCount", 28)
for _, index in { 1, 9, 10, 11 } do run(index) end
assert(turf.TurfBand_28:GetAttribute("MowStripe") == "Light", "Running-mode guard did not block turf changes")
assert(#stage:GetDescendants() == count)
print("Stage mock: reruns, config edits, ownership, protected instances and running-mode guards OK")
