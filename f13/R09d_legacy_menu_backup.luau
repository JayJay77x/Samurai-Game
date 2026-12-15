local run=game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(),"Run in Studio edit mode.")
assert(game.PlaceId==113912396823399,"Open Gridiron (113912396823399).")
local ui=game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R09Step")==3,"Run R09c first.")
local auditOnly=true
local reviewedCalls={
	-- ["MainMenu"]={path="", line=""}, -- path relative to GridironClient; "" means the root
	-- ["PlayerCreator"]={path="", line=""},
	-- ["LockerRoom"]={path="", line=""},
}
local allowed={"MainMenu","PlayerCreator","LockerRoom"}
local scripts=game:GetService("StarterPlayer"):FindFirstChild("StarterPlayerScripts")
local root=scripts and scripts:FindFirstChild("GridironClient")
if not root then print("R09d: GridironClient absent; nothing changed."); return end
local screens=root:FindFirstChild("Screens")
local function code(node) return node and (node:IsA("LocalScript") or node:IsA("Script") or node:IsA("ModuleScript")) end
for _, name in ipairs(allowed) do
	local module=screens and screens:FindFirstChild(name)
	if not module or not module:IsA("ModuleScript") then
		warn("R09d: expected Screens."..name.." ModuleScript missing; nothing changed.")
		return
	end
	print("R09d legacy target:",module:GetFullName())
end
local function resolve(path)
	local node=root
	for name in path:gmatch("[^/]+") do
		node=node:FindFirstChild(name)
		if not node then return nil end
	end
	return node
end
local nodes=root:GetDescendants()
table.insert(nodes,1,root)
for _, node in ipairs(nodes) do
	if not code(node) then continue end
	for line in node.Source:gmatch("[^\r\n]+") do
		for _, name in ipairs(allowed) do
			if line:find(name,1,true) then
				print("R09d review callsite:",node:GetFullName(),line:match("^%s*(.-)%s*$"))
				break
			end
		end
	end
end
if auditOnly then print("R09d audit only: no scripts changed."); return end
local changes={}
for _, name in ipairs(allowed) do
	local review=reviewedCalls[name]
	if type(review)~="table" or type(review.path)~="string" or type(review.line)~="string" then
		warn("R09d: all three activation lines must be reviewed and configured; nothing changed.")
		return
	end
	local node=resolve(review.path)
	local line=review.line
	if not code(node) or node:IsDescendantOf(screens)
		or not line:match("^%s*[%a_][%w_%.:]*%b()%s*;?%s*$")
		or not line:find(name,1,true) then
		warn("R09d: refusing non-standalone or unscoped call for "..name.."; nothing changed.")
		return
	end
	local source=changes[node] or node.Source
	local first,last=source:find(line,1,true)
	if not first or (first>1 and source:sub(first-1,first-1)~="\n")
		or (last<#source and not source:sub(last+1,last+1):match("[\r\n]"))
		or source:find(line,last+1,true) then
		warn("R09d: activation line absent, not a whole line, or repeated for "..name.."; nothing changed.")
		return
	end
	changes[node]=source:sub(1,first-1).."-- R09 disabled legacy "..name..": "..line..source:sub(last+1)
end
local storage=game:GetService("ServerStorage")
local backups=storage:FindFirstChild("GridironBackups")
assert(not backups or backups:IsA("Folder"),"GridironBackups must be a Folder.")
local copy=root:Clone()
if not copy then warn("R09d: backup failed; nothing changed."); return end
for _, node in ipairs(root:GetDescendants()) do
	if not node.Archivable then copy:Destroy(); warn("R09d: non-archivable descendant; nothing changed."); return end
end
if not backups then
	backups=Instance.new("Folder")
	backups.Name,backups.Parent="GridironBackups",storage
end
local stamp="R09_GridironClient_"..os.date("!%Y%m%dT%H%M%SZ")
local name,suffix=stamp,1
while backups:FindFirstChild(name) do suffix+=1; name=stamp.."_"..suffix end
local snapshot=Instance.new("Folder")
snapshot.Name,snapshot.Parent=name,backups
copy.Parent=snapshot
print("R09d backup:",snapshot:GetFullName())
for node, source in pairs(changes) do
	node.Source=source
	print("R09d changed:",node:GetFullName())
end
for _, legacy in ipairs(allowed) do print("R09d suppressed activation:",legacy) end
