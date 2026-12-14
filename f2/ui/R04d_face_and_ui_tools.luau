local run = game:GetService("RunService")
assert(run:IsStudio() and not run:IsRunning(), "Run in Studio edit mode.")
assert(game.PlaceId == 113912396823399, "Open Gridiron (113912396823399).")
local ui = game:GetService("StarterGui"):FindFirstChild("GridironUI")
assert(ui and ui:GetAttribute("R04Step") == 3, "Run R04c first.")
local hub = ui.MainHub
local stage, motion = hub.ShowcaseStage, hub.ShowcaseMotion
local src = stage.Source
local start = assert(src:find("local function uniform(p)", 1, true))
local finish = assert(src:find("local function extents(rig)", start, true))
stage.Source = src:sub(1, start-1) .. [==[
local function facePart(part, head)
	local n = part.Name:lower() .. " " .. part.Parent.Name:lower()
	if n:find("helmet") or n:find("visor") or n:find("facemask") or n:find("faceguard")
		or n:find("hair") or n:find("brow") or n:find("lowfade") then return false end
	if part == head or n:find("head") or n:find("ear") or n:find("nose")
		or n:find("face") or n:find("cheek") or n:find("jaw") or n:find("mouth") then return true end
	if not head then return false end
	local at, size = head.CFrame:PointToObjectSpace(part.Position), head.Size
	return math.abs(at.X) <= size.X*.85 and math.abs(at.Y) <= size.Y*.7 and math.abs(at.Z) <= size.Z
end

function M.tintFace(rig, hex)
	local head = rig:FindFirstChild("Head", true)
	if not head or not head:IsA("BasePart") then return end
	local tone = Color3.fromHex(hex)
	for _, part in ipairs(rig:GetDescendants()) do
		if part:IsA("BasePart") and facePart(part, head) then part.Color = tone end
	end
end

local function uniform(p, rig)
	local n = p.Name:lower()
	local group = n .. " " .. p.Parent.Name:lower()
	local hex, mat = "9D674C", Enum.Material.SmoothPlastic
	if group:find("helmet") or group:find("facemask") or group:find("faceguard") then
		hex = "15292B"
	elseif group:find("visor") then
		hex = "263641"
	elseif facePart(p, rig:FindFirstChild("Head", true)) then
		hex = "9D674C"
	elseif n:find("foot") or group:find("cleat") or group:find("glove") or n:find("hand") then
		hex = "D3D9CC"
	elseif n:find("leg") or group:find("pant") or n == "lowertorso" then
		hex, mat = "1F2835", Enum.Material.Fabric
	elseif n == "uppertorso" or n == "torso" or group:find("jersey") or group:find("shoulder")
		or n:find("upperarm") then
		hex, mat = "164540", Enum.Material.Fabric
	end
	if n ~= "humanoidrootpart" then p.Color, p.Material = Color3.fromHex(hex), mat end
end

]==] .. src:sub(finish):gsub('node:IsA%("MeshPart"%) then uniform%(node%)', 'node:IsA("BasePart") then uniform(node, rig)', 1)
local m = motion.Source
local a = assert(m:find("if skin then", 1, true))
local b = assert(m:find("if hairIndex", a, true))
motion.Source = m:sub(1,a-1) .. "if skin then Stage.tintFace(state.rig, skin) end\n\t" .. m:sub(b)
for _, v in ipairs(ui:GetDescendants()) do
	if v:IsA("ViewportFrame") and v.Name == "AthleteViewport" then
		local world = v:FindFirstChild("Stage")
		if world then
			for _, rig in ipairs(world:GetChildren()) do
				if rig:IsA("Model") and rig:FindFirstChildWhichIsA("Humanoid") then
					-- Runtime re-runs the full uniform pass; recolor the visible face in edit mode too.
					local head = rig:FindFirstChild("Head", true)
					if head and head:IsA("BasePart") then
						local tone = Color3.fromHex("9D674C")
						for _, part in ipairs(rig:GetDescendants()) do
							if part:IsA("BasePart") then
								local n = part.Name:lower().." "..part.Parent.Name:lower()
								local at, size = head.CFrame:PointToObjectSpace(part.Position), head.Size
								local gear = n:find("helmet") or n:find("visor") or n:find("faceguard") or n:find("facemask") or n:find("hair")
								if not gear and (part == head or n:find("ear") or n:find("nose") or n:find("face")
									or (math.abs(at.X)<size.X*.85 and math.abs(at.Y)<size.Y*.7 and math.abs(at.Z)<size.Z)) then
									part.Color = tone
								end
							end
						end
					end
				end
			end
		end
	end
end

local helpers = hub:FindFirstChild("InterfaceR04") or Instance.new("ModuleScript")
helpers.Name = "InterfaceR04"
helpers.Source = [==[
local U = {}
local mono = Font.fromEnum(Enum.Font.RobotoMono)
local title = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold)
function U.new(class,parent,name,pos,size,bg)
	local o = Instance.new(class)
	o.Name, o.Position, o.Size = name,pos,size
	o.BorderSizePixel,o.BackgroundTransparency = 0,bg and 0 or 1
	if bg then o.BackgroundColor3 = Color3.fromHex(bg) end
	o.Parent = parent
	return o
end
function U.text(class,parent,name,text,pos,size,max,min,bg,heading)
	local t = U.new(class,parent,name,pos,size,bg)
	t.Text,t.TextScaled,t.TextColor3 = text,true,Color3.fromHex("EEF2E6")
	t.FontFace = heading and title or mono
	local c = Instance.new("UITextSizeConstraint",t)
	c.MinTextSize,c.MaxTextSize = min or 14,max
	return t
end
function U.loc(x,y) return UDim2.fromOffset(x,y) end
function U.size(x,y) return UDim2.fromOffset(x,y) end
function U.screen(root,name)
	local gui = Instance.new("ScreenGui")
	gui.Name,gui.Enabled,gui.ResetOnSpawn = name,false,false
	gui.DisplayOrder,gui.ScreenInsets = 51,Enum.ScreenInsets.CoreUISafeInsets
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = root
	local a = U.new("Frame",gui,"Landscape",U.loc(0,0),UDim2.fromScale(1,1),"0C1419")
	local b = U.new("Frame",gui,"Portrait",U.loc(0,0),UDim2.fromScale(1,1),"0C1419")
	b.Visible = false
	return a,b
end
function U.back(p,name,destination)
	local b = U.text("TextButton",p,"Back",name,UDim2.new(0,12,1,-62),U.size(106,50),16,14,"29343B")
	b:SetAttribute("Action","open:"..destination)
	return b
end
return U
]==]
helpers.Parent = hub
ui:SetAttribute("R04Step", 4)
print("Gridiron R04d: face tint corrected; shared layout helpers staged.")
