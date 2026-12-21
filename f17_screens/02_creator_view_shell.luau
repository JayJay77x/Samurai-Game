-- 02_creator_view_shell.luau
local SG, SP = game:GetService("StarterGui"), game:GetService("StarterPlayer")
local views = SG:WaitForChild("GridironUI"):WaitForChild("Root"):WaitForChild("Views")
local old = views:FindFirstChild("CreatorView"); if old then old:Destroy() end

local H, U, UO, US, V2 = Color3.fromHex, UDim2.new, UDim2.fromOffset, UDim2.fromScale, Vector2.new
local FB, FBL, FR, FM, XL, XR = Enum.Font.GothamBold, Enum.Font.GothamBlack, Enum.Font.Gotham, Enum.Font.GothamMedium, Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
local function mk(c:string,p:Instance,pr:{[string]:any}):any local i=Instance.new(c); for k,v in pairs(pr) do (i::any)[k]=v end; i.Parent=p; return i end
local function cr(p:Instance,n:number) mk("UICorner",p,{CornerRadius=UDim.new(0,n)}) end
local function st(p:Instance,h:string,t:number,tr:number?) mk("UIStroke",p,{Color=H(h),Thickness=t,Transparency=tr or 0,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end
local function lb(p:Instance,pr:{[string]:any}) pr.BackgroundTransparency=pr.BackgroundTransparency or 1; pr.TextColor3=pr.TextColor3 or Color3.new(1,1,1); return mk("TextLabel",p,pr) end

local function populateViewport(vp: ViewportFrame)
	local wm = mk("WorldModel", vp, { Name = "WorldModel" })
	local cam = mk("Camera", vp, { Name = "ViewportCamera", FieldOfView = 32 }); vp.CurrentCamera = cam
	local sc = workspace:FindFirstChild("Football Player Rig 2") or workspace:FindFirstChild("football player rig 2") or SP:FindFirstChild("StarterCharacter")
	if not sc then return end
	local prev = sc.Archivable; sc.Archivable = true; local cl = sc:Clone(); sc.Archivable = prev; if not cl then return end
	local hrp0 = (cl:FindFirstChild("HumanoidRootPart") or cl:FindFirstChild("UpperTorso")) :: BasePart?
	local ref = hrp0 and hrp0.Position or nil
	for _, c in ipairs(cl:GetChildren()) do if c:IsA("BodyColors") then c:Destroy() end end
	for _, d in ipairs(cl:GetDescendants()) do
		if d:IsA("BaseScript") or d:IsA("Sound") or d:IsA("BillboardGui") or d:IsA("PointLight") then d:Destroy()
		elseif d:IsA("BasePart") then
			if ref and (d.Position - ref).Magnitude > 12 then d:Destroy()
			else
				d.Anchored = true; d.CanCollide = false
				if string.find(string.lower(d.Name), "brow", 1, true) then d.Color = Color3.fromRGB(28, 22, 20); d.Material = Enum.Material.SmoothPlastic end
			end
		end
	end
	cl.Name = "PreviewRig"; cl.Parent = wm
	local hrp = (cl:FindFirstChild("HumanoidRootPart") or cl:FindFirstChild("UpperTorso") or cl.PrimaryPart) :: BasePart?
	local ctr = hrp and hrp.Position or cl:GetBoundingBox().Position
	local fwd = hrp and hrp.CFrame.LookVector or Vector3.new(0, 0, -1)
	cam.CFrame = CFrame.lookAt(ctr + (CFrame.Angles(0, math.rad(-14), 0):VectorToWorldSpace(fwd) * 8.2) + Vector3.new(0, 0.35, 0), ctr + Vector3.new(0, 0.15, 0))
end

local cv = mk("Frame", views, { Name = "CreatorView", Size = US(1, 1), BackgroundTransparency = 1, Visible = false })
local sb = mk("ScrollingFrame", cv, { Name = "StepBar", Size = U(1, -210, 0, 38), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.X, CanvasSize = UO(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.X, ClipsDescendants = true, ZIndex = 4 })
mk("UIListLayout", sb, { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Center })
for i, s in ipairs({ { "POSITION", 108 }, { "PLAY STYLE", 118 }, { "BODY", 86 }, { "LOOK", 86 }, { "RATINGS", 104 }, { "FINISH", 90 } }) do
	local p = mk("TextButton", sb, { Name = "Step_" .. i, Size = UO(s[2], 32), BackgroundColor3 = H(i == 1 and "#FFFFFF" or "#111722"), BackgroundTransparency = i == 1 and 0 or 0.14, Text = "", AutoButtonColor = false, LayoutOrder = i })
	cr(p, 16); st(p, i == 1 and "#FFFFFF" or "#29344A", 1.2, i == 1 and 0 or 0.2)
	cr(lb(p, { Name = "Badge", Size = UO(18, 18), Position = U(0, 7, 0.5, 0), AnchorPoint = V2(0, 0.5), BackgroundTransparency = 0, BackgroundColor3 = H(i == 1 and "#090D16" or "#1E293B"), Font = FBL, TextSize = 10, Text = tostring(i) }), 9)
	lb(p, { Name = "Label", Size = U(1, -30, 1, 0), Position = UO(28, 0), Font = FB, TextSize = 11, TextColor3 = H(i == 1 and "#090D16" or "#CBD5E1"), Text = s[1], TextXAlignment = XL })
end
lb(cv, { Name = "SlotBadge", Size = UO(204, 38), Position = U(1, 0, 0, 0), AnchorPoint = V2(1, 0), Font = FB, TextSize = 11, TextColor3 = H("#94A3B8"), Text = "BUILD CREATOR · SLOT 1", TextXAlignment = XR })

local body = mk("Frame", cv, { Name = "Body", Size = U(1, 0, 1, -92), Position = UO(0, 44), BackgroundTransparency = 1 })
local host = mk("ScrollingFrame", body, { Name = "StepHost", Size = U(0.395, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UO(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y })
mk("UIPadding", host, { PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 6) })

local ctr = mk("Frame", body, { Name = "CenterStage", Size = U(0.24, 0, 1, 0), Position = U(0.4, 0, 0, 0), BackgroundTransparency = 1, ZIndex = 2 })
local vp = mk("ViewportFrame", ctr, { Name = "ProfileViewport", Size = U(1, 0, 1, -28), BackgroundTransparency = 1, LightColor = Color3.fromRGB(255, 250, 242), Ambient = Color3.fromRGB(186, 196, 214), LightDirection = Vector3.new(-0.35, -0.75, -0.95) })
populateViewport(vp)
local hint = mk("Frame", ctr, { Size = UO(176, 22), Position = U(0.5, 0, 1, -2), AnchorPoint = V2(0.5, 1), BackgroundColor3 = H("#090D16"), BackgroundTransparency = 0.25 }); cr(hint, 11); st(hint, "#29344A", 1, 0.35)
lb(hint, { Size = US(1, 1), Font = FM, TextSize = 11, TextColor3 = H("#CBD5E1"), Text = "Drag to rotate" })

local det = mk("Frame",body,{Name="DetailCard",Size=U(0.35,0,1,0),Position=U(0.65,0,0,0),BackgroundColor3=H("#090E18"),BackgroundTransparency=0.1}); cr(det,16); st(det,"#2A354D",1.3,0.12)
mk("UIPadding",det,{PaddingTop=UDim.new(0,18),PaddingBottom=UDim.new(0,16),PaddingLeft=UDim.new(0,20),PaddingRight=UDim.new(0,20)})
lb(det,{Name="CategoryTag",Size=U(1,0,0,16),Font=FB,TextSize=11,TextColor3=H("#FACC15"),Text="YOUR POSITION",TextXAlignment=XL})
lb(det,{Name="DetailTitle",Size=U(1,0,0,30),Position=UO(0,18),Font=FBL,TextSize=23,RichText=true,Text="<i>Quarterback</i>",TextXAlignment=XL})
lb(det,{Name="DetailDesc",Size=U(1,0,0,44),Position=UO(0,52),Font=FR,TextSize=12,TextWrapped=true,TextColor3=H("#CBD5E1"),Text="Throws the ball.",TextXAlignment=XL,TextYAlignment=Enum.TextYAlignment.Top})
local db = mk("ScrollingFrame", det, { Name = "DetailBody", Size = U(1, 0, 1, -104), Position = UO(0, 100), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UO(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y })
mk("UIListLayout", db, { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder })

local ft = mk("Frame", cv, { Name = "CreatorFooter", Size = U(1, 0, 0, 40), Position = U(0, 0, 1, -40), BackgroundTransparency = 1 })
local function fBtn(n: string, t: string, bg: string, fg: string, pos: UDim2, anc: Vector2, w: number, vis: boolean, brd: string?)
	local b = mk("TextButton", ft, { Name = n, Size = UO(w, 36), Position = pos, AnchorPoint = anc, BackgroundColor3 = H(bg), Font = FB, TextSize = 13, TextColor3 = H(fg), Text = t, AutoButtonColor = false, Visible = vis })
	cr(b, 18); if brd then st(b, brd, 1.1, 0.2) end
end
fBtn("AutoSpendBtn","Auto Spend","#111722","#F8FAFC",UO(0,2),V2(0,0),116,false,"#334155")
fBtn("ResetBtn","Reset","#111722","#CBD5E1",UO(124,2),V2(0,0),86,false,"#334155")
fBtn("StepBackBtn","Back","#E11D48","#FFFFFF",U(0.5,0,0,2),V2(0.5,0),146,true,"#FB7185")
fBtn("StepNextBtn","Next","#22C55E","#052E16",U(1,0,0,2),V2(1,0),146,true,"#4ADE80")
lb(ft,{Name="PointsHint",Size=UO(160,36),Position=U(1,-156,0,2),AnchorPoint=V2(1,0),Font=FM,TextSize=12,TextColor3=H("#94A3B8"),Text="",TextXAlignment=XR})
print("[f17_screens 02] OK")
