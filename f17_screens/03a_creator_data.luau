-- Edit mode: install GridironUIModules.CreatorData.
local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local src = [=[
local RGB, H = Color3.fromRGB, Color3.fromHex
local M = {}

M.POS = {
	{ id = "QB", name = "Quarterback", role = "Throws the ball", desc = "Throws the ball to teammates. On defense, you still tackle and guard.", top = "#2563EB", bot = "#172554" },
	{ id = "WR", name = "Wide Receiver", role = "Gets open and catches", desc = "Wins with route running and hands, creating separation at the break.", top = "#15803D", bot = "#052E16" },
	{ id = "RB", name = "Running Back", role = "Runs with the ball", desc = "Explodes through lanes with burst, jukes, and ball security.", top = "#B45309", bot = "#431407" },
	{ id = "CB", name = "Cornerback", role = "Guards receivers", desc = "Locks down receivers in man coverage and jumps throwing lanes.", top = "#991B1B", bot = "#450A0A" },
	{ id = "S", name = "Safety", role = "Stops long passes", desc = "Patrols deep zones, delivers big hits, and stops big plays.", top = "#6D28D9", bot = "#2E1065" },
	{ id = "DL", name = "D-Lineman", role = "Tackles QB & runner", desc = "Collapses the pocket, sheds blockers, and blows up run plays.", top = "#854D0E", bot = "#3B1D06" },
}
M.SKINS = {
	{ n = "WHITE", c = RGB(246, 214, 192) }, { n = "FAIR", c = RGB(234, 192, 162) }, { n = "WARM LIGHT", c = RGB(218, 168, 132) },
	{ n = "TAN", c = RGB(198, 146, 110) }, { n = "BRONZE", c = RGB(174, 118, 80) }, { n = "CARAMEL", c = RGB(148, 94, 58) },
	{ n = "CHESTNUT", c = RGB(120, 72, 44) }, { n = "BROWN", c = RGB(92, 54, 34) }, { n = "DARK BROWN", c = RGB(68, 40, 26) }, { n = "BLACK", c = RGB(46, 28, 20) },
}
M.HAIR_COLORS = { RGB(20, 18, 18), RGB(54, 36, 24), RGB(94, 62, 36), RGB(196, 162, 92), RGB(158, 74, 38), RGB(220, 222, 228) }
M.BROWS = { { name = "Jet Black", col = RGB(22, 18, 18) }, { name = "Dark Espresso", col = RGB(34, 24, 20) }, { name = "Charcoal", col = RGB(44, 42, 46) }, { name = "Deep Brown", col = RGB(62, 40, 28) } }

function M.resolveStyle(st,positions)
	if st.stylePosition~=st.pos.id then
		local options = {}
		for key,build in pairs(positions.Definitions[st.pos.id].builds) do
			local strengths = {}
			for attr,delta in pairs(build.focus) do
				if delta>0 then table.insert(strengths,attr) end
			end
			table.sort(strengths,function(a,b)
				if build.focus[a]==build.focus[b] then return a<b end
				return build.focus[a]>build.focus[b]
			end)
			local labels = {}
			for i=1,math.min(3,#strengths) do table.insert(labels,positions.AttributeMeta[strengths[i]].name) end
			table.insert(options,{key=key,name=string.upper(build.label),desc=table.concat(labels,"  /  ")})
		end
		table.sort(options,function(a,b) return a.key<b.key end)
		st.styles,st.stylePosition = options,st.pos.id
	end
	local selected = st.styleKeys[st.pos.id] or (st.pos.id=="QB" and "PocketPasser" or "RouteRunner")
	st.style = st.styles[1]
	for _,style in ipairs(st.styles) do
		if style.key==selected or style.name==string.upper(selected) then st.style=style; break end
	end
	assert(st.style,"No play styles for position")
end

function M.mk(cls: string, p: Instance, pr: { [string]: any }): any local i = Instance.new(cls); for k, v in pairs(pr) do (i :: any)[k] = v end; i.Parent = p; return i end
function M.corner(p: Instance, px: number) M.mk("UICorner", p, { CornerRadius = UDim.new(0, px) }) end
function M.stroke(p: Instance, hex: string, t: number, tr: number?) M.mk("UIStroke", p, { Color = H(hex), Thickness = t, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) end
function M.clear(c: Instance) for _, ch in ipairs(c:GetChildren()) do if not ch:IsA("UIListLayout") and not ch:IsA("UIGridLayout") and not ch:IsA("UIPadding") then ch:Destroy() end end end

return M
]=]

local m = mods:FindFirstChild("CreatorData") or Instance.new("ModuleScript")
m.Name = "CreatorData"
m.Source = src
m.Parent = mods
print("[Gridiron] Installed CreatorData")
