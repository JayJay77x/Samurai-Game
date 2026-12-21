-- Edit mode: install GridironUIModules.CreatorLayout.
local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local src = [=[
local UI = require(script.Parent:WaitForChild("CreatorUI"))
local TS = game:GetService("TweenService")
local U, V, C = UDim2.new, UDim2.fromOffset, UI.C
local M = {}
local pages = {
	{"PICK YOUR POSITION", "Choose where you make the biggest impact."},
	{"CHOOSE A PLAY STYLE", "Compare strengths before you set your frame."},
	{"BUILD YOUR FRAME", "Compare your limits against the standard frame."},
	{"MAKE IT YOURS", "Customize your player. Your look never changes your ratings."},
	{"SPEND YOUR POINTS", "Choose a rating or let Auto Spend prioritize your position."},
	{"REVIEW YOUR BUILD", "Check your choices before saving."},
}

function M.bind(cv)
	local root = cv.Parent.Parent
	local sb, body, ft = cv.StepBar, cv.Body, cv.CreatorFooter
	local host, ctr, dc = body.StepHost, body.CenterStage, body.DetailCard
	local auto, reset, back, nextB, hint = ft.AutoSpendBtn, ft.ResetBtn, ft.StepBackBtn, ft.StepNextBtn, ft.PointsHint
	host:FindFirstChildOfClass("UIPadding"):Destroy()
	dc.DetailBody:FindFirstChildOfClass("UIListLayout"):Destroy()
	local layout = sb:FindFirstChildOfClass("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0,6)
	local smallTitle = UI.text(cv,"",V(3,0),U(1,-6,0,36),23,nil,"Display")
	local function title()
		if not cv.Visible then return end
		local header = root:FindFirstChild("Header")
		if header then
			header.PageTitle.Text = smallTitle.Text
			header.PageSubtitle.Text = smallTitle:GetAttribute("Subtitle")
		end
	end
	cv:GetPropertyChangedSignal("Visible"):Connect(function() task.defer(title) end)
	local last
	return function(st,pts)
		local s = root.ResponsiveScale.Scale
		local w,h = cv.AbsoluteSize.X/s,cv.AbsoluteSize.Y/s
		local cam = workspace.CurrentCamera
		local mobile = w < 840 or (cam and cam.ViewportSize.Y > cam.ViewportSize.X)
		local ratings = st.step == 5 and not st.blocked
		st.mobile = mobile
		local top = mobile and 90 or 50
		local bottom = mobile and (ratings and 134 or 70) or 60
		local bh = math.max(h-top-bottom,110)
		local split = math.floor(math.min(bh*0.43,bh-(ratings and 242 or 160)))
		local compactLook = mobile and st.step==4 and not st.blocked
		if ratings and mobile then split = math.max(233,split)
		elseif compactLook then split = math.max(292,split)
		elseif mobile and not ratings and bh>=755 then split = math.max(320,split) end
		local page = pages[st.step]
		smallTitle.Visible, smallTitle.Text = mobile, UI.T.italic(page[1])
		smallTitle:SetAttribute("Subtitle",page[2])
		title()
		sb.Position, sb.Size = V(2,mobile and 36 or 0), U(1,mobile and -4 or -175,0,44)
		cv.SlotBadge.Visible = not mobile
		for i=1,6 do
			local p = sb["Step_"..i]
			local on, done = i == st.step, i < st.step
			p.BackgroundTransparency = 0
			p.BackgroundColor3 = on and C.textPrimary or done and C.greenInk or C.bgGraphite
			p.Badge.BackgroundColor3 = on and C.textDark or done and C.greenBright or C.borderStrong
			p.Badge.TextColor3 = done and C.greenInk or C.textPrimary
			p.Label.TextColor3 = on and C.textDark or done and C.greenBright or C.textMuted
			p:FindFirstChildOfClass("UIStroke").Color = on and C.textPrimary or C.borderStrong
			p.Size = mobile and V(on and 150 or 44,40) or V(i == 2 and 120 or 102,36)
			p.Label.Visible = not mobile or on
			p.Badge.Position = U(0,mobile and not on and 13 or 7,0.5,0)
		end
		body.Size = U(1,0,1,-top-bottom)
		if last ~= st.step then
			body.Position = V(last and (last < st.step and 14 or -14) or 0,top)
			TS:Create(body,UI.T.Motion.panel,{Position=V(0,top)}):Play()
			host.CanvasPosition = Vector2.zero
			last = st.step
		else
			body.Position = V(0,top)
		end
		host.Position = V(0,mobile and split+10 or 0)
		host.Size = mobile and U(1,0,1,-split-10) or U(0.41,0,1,0)
		st.listHeight = mobile and bh-split-10 or bh
		host.AutomaticCanvasSize = Enum.AutomaticSize.Y
		host.CanvasSize = V(0,0)
		ctr.Position, ctr.Size = mobile and V(0,0) or U(0.41,0,0,0), mobile and U(0.39,0,0,split) or U(0.24,0,1,0)
		ctr:FindFirstChildOfClass("Frame").Size = U(0.9,0,0,22)
		dc.Position, dc.Size = mobile and U(0.4,0,0,2) or U(0.65,0,0,2), mobile and U(0.6,-3,0,split-4) or U(0.35,-3,1,-4)
		dc.BackgroundColor3, dc.BackgroundTransparency = C.bgCharcoal, 0.04
		dc.DetailTitle.TextScaled = true
		if not dc.DetailTitle:FindFirstChildOfClass("UITextSizeConstraint") then
			local limit = Instance.new("UITextSizeConstraint")
			limit.MaxTextSize, limit.Parent = 24, dc.DetailTitle
		end
		dc.DetailDesc.TextSize = mobile and 15 or 14
		dc.DetailDesc.Visible = not compactLook
		local detailTop = compactLook and 52 or 100
		dc.DetailBody.Position = V(0,detailTop)
		dc.DetailBody.Size = U(1,0,1,-detailTop-4)
		st.detailHeight = (mobile and split or bh)-42-detailTop
		dc.DetailBody.CanvasPosition = Vector2.zero

		ft.Size,ft.Position = U(1,0,0,bottom-10), U(0,0,1,-bottom+10)
		local function button(b, x, y, size)
			b.AnchorPoint = Vector2.zero
			b.Position, b.Size = U(x[1],x[2],0,y), size
			b.TextSize = mobile and 18 or 14
			b:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0.5,0)
		end
		auto.Visible,reset.Visible,auto.Text = ratings,ratings,"Auto Spend"
		nextB.Text = st.step == 6 and (st.saving and "Saving..." or "Save Build") or "Next"
		hint.Visible = ratings
		nextB.Visible = not st.blocked
		hint.Text = st.err or (pts and pts.remaining.." points left" or "")
		hint.TextColor3 = st.err and C.redBorder or C.textSecondary
		hint.TextSize = mobile and 16 or 14
		hint.Size = V(165,44)
		hint.Position = mobile and U(1,-6,0,5) or U(1,-176,0,1)
		button(auto,{0,2},1,V(mobile and 166 or 138,mobile and 54 or 46))
		button(reset,{0,mobile and 180 or 152},1,V(mobile and 116 or 94,mobile and 54 or 46))
		local y = mobile and ratings and 64 or 1
		local size = mobile and U(0.5,-10,0,58) or V(156,46)
		button(back,mobile and {0,2} or {0.5,-78},y,size)
		button(nextB,mobile and {0.5,8} or {1,-158},y,size)
	end
end

return M
]=]

local m = mods:FindFirstChild("CreatorLayout") or Instance.new("ModuleScript")
m.Name = "CreatorLayout"
m.Source = src
m.Parent = mods
print("[Gridiron] Installed CreatorLayout")
