-- 06_creator_look_step4.luau
-- Idempotent chunk: installs GridironUIModules.CreatorStep4.

local mods = game:GetService("StarterGui"):WaitForChild("GridironUI"):WaitForChild("GridironUIModules")
local old = mods:FindFirstChild("CreatorStep4"); if old then old:Destroy() end

local src = [=[
local RS = game:GetService("ReplicatedStorage")
local D = require(script.Parent:WaitForChild("CreatorData"))
local H, U, UO, V2, FB = Color3.fromHex, UDim2.new, UDim2.fromOffset, Vector2.new, Enum.Font.GothamBold
local SKIN = { Head = 1, LeftUpperArm = 1, LeftLowerArm = 1, LeftHand = 1, RightUpperArm = 1, RightLowerArm = 1, RightHand = 1, LeftLowerLeg = 1, RightLowerLeg = 1 }
local M = {}

function M.getHairNames(): { string }
	local out, root = { "NONE" }, RS:FindFirstChild("GridironCosmetics")
	local hf = root and root:FindFirstChild("Hairs")
	if hf then for _, ch in ipairs(hf:GetChildren()) do table.insert(out, ch.Name) end end
	if #out == 1 then for _, n in ipairs({ "DreadsFreeformLocs", "TaperWaves", "HighTop", "CurlyTop", "TwistedLocs", "BuzzCut" }) do table.insert(out, n) end end
	return out
end

function M.zoomViewport(vp: ViewportFrame, yawDeg: number?, mode: string?)
	local cam, wm = vp and (vp.CurrentCamera or vp:FindFirstChild("ViewportCamera")), vp and vp:FindFirstChild("WorldModel")
	local rig = wm and wm:FindFirstChild("PreviewRig")
	if not (cam and cam:IsA("Camera") and rig and rig:IsA("Model")) then return end
	local hrp = (rig:FindFirstChild("HumanoidRootPart") or rig:FindFirstChild("UpperTorso") or rig.PrimaryPart) :: BasePart?
	local head = rig:FindFirstChild("Head") :: BasePart?
	local dir = CFrame.Angles(0, math.rad(yawDeg or -14), 0):VectorToWorldSpace(hrp and hrp.CFrame.LookVector or Vector3.new(0, 0, -1))
	if mode == "FACE" then
		local f = head and head.Position or ((hrp and hrp.Position or Vector3.zero) + Vector3.new(0, 1.8, 0))
		cam.FieldOfView = 30; cam.CFrame = CFrame.lookAt(f + dir * 3.1 + Vector3.new(0, 0.1, 0), f)
	else
		local c = hrp and hrp.Position or rig:GetBoundingBox().Position
		cam.FieldOfView = 32; cam.CFrame = CFrame.lookAt(c + dir * 8.2 + Vector3.new(0, 0.35, 0), c + Vector3.new(0, 0.15, 0))
	end
end

function M.applyLookToModel(rig: Instance?, sc: Color3, hn: string, hc: Color3, bc: Color3)
	if not rig then return end
	local cos = RS:FindFirstChild("GridironCosmetics")
	local sM, hM = cos and cos:FindFirstChild("SkinToneUtil"), cos and cos:FindFirstChild("HairEquipUtil")
	if sM and sM:IsA("ModuleScript") then local ok, u = pcall(require, sM); if ok and u and u.SetSkinTone then pcall(u.SetSkinTone, rig, sc, true) end
	else for _, c in ipairs(rig:GetChildren()) do if c:IsA("BodyColors") then c:Destroy() elseif c:IsA("BasePart") and SKIN[c.Name] and c:GetAttribute("GDGarmentCovered") ~= true then c.Color = sc; c.Material = Enum.Material.SmoothPlastic end end end
	for _, d in ipairs(rig:GetDescendants()) do if d:IsA("BasePart") and string.find(string.lower(d.Name), "brow", 1, true) then d.Color = bc; d.Material = Enum.Material.SmoothPlastic end end
	if hM and hM:IsA("ModuleScript") and hn ~= "NONE" then local ok, h = pcall(require, hM); if ok and h and h.EquipHair then pcall(h.EquipHair, rig, hn, hc) end end
end

function M.fireLookRemotes(sn: string, sc: Color3, hn: string, hc: Color3)
	local eq = RS:FindFirstChild("EquipCosmetic")
	if eq and eq:IsA("RemoteEvent") then pcall(eq.FireServer, eq, "SkinTone", sn, sc); pcall(eq.FireServer, eq, "Hair", hn, hc) end
end

local function pill(p: Instance, txt: string, w: number, on: boolean, cb: () -> ())
	local b = D.mk("TextButton", p, { Size = UO(w, 30), BackgroundColor3 = on and Color3.new(1, 1, 1) or H("#111722"), Font = FB, TextSize = 11, TextColor3 = on and H("#090D16") or H("#CBD5E1"), Text = txt, AutoButtonColor = false })
	D.corner(b, 15); D.stroke(b, on and "#FFFFFF" or "#293347", 1); b.MouseButton1Click:Connect(cb)
end
local function tile(g: Instance, o: number, on: boolean, bg: string?, cb: () -> ())
	local t = D.mk("TextButton", g, { BackgroundColor3 = H(bg or "#0D121C"), Text = "", AutoButtonColor = false, LayoutOrder = o })
	D.corner(t, 12); D.stroke(t, on and "#FFFFFF" or "#293347", on and 2 or 1); t.MouseButton1Click:Connect(cb); return t
end

function M.renderStep4(host: ScrollingFrame, st: any, det: any, hairList: { string }, syncAll: () -> (), emit: () -> (), rerender: () -> ())
	D.mk("UIListLayout", host, { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder })
	local tabs = D.mk("Frame", host, { Size = U(1, -4, 0, 32), BackgroundTransparency = 1, LayoutOrder = 1 })
	D.mk("UIListLayout", tabs, { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6) })
	for _, tn in ipairs({ "SKIN", "HAIR", "EYEBROWS" }) do pill(tabs, tn, 92, st.lookTab == tn, function() st.lookTab = tn; rerender() end) end
	local grid = D.mk("Frame", host, { Size = U(1, -4, 0, 224), BackgroundTransparency = 1, LayoutOrder = 2 })
	D.mk("UIGridLayout", grid, { CellSize = U(0.23, 0, 0, 68), CellPadding = U(0.025, 0, 0, 8), SortOrder = Enum.SortOrder.LayoutOrder })
	if st.lookTab == "SKIN" then
		for i, sk in ipairs(D.SKINS) do
			local t = tile(grid, i, st.skinIdx == i, nil, function() st.skinIdx = i; syncAll(); emit(); rerender() end)
			D.corner(D.mk("Frame",t,{Size=UO(30,30),Position=U(0.5,0,0,10),AnchorPoint=V2(0.5,0),BackgroundColor3=sk.c,BorderSizePixel=0}),15)
			D.mk("TextLabel",t,{Size=U(1,-6,0,16),Position=U(0,3,1,-18),BackgroundTransparency=1,Font=FB,TextSize=8,TextColor3=H("#CBD5E1"),Text=sk.n})
		end
	elseif st.lookTab == "HAIR" then
		for i = 1, math.min(8, #hairList) do
			local t = tile(grid, i, st.hairIdx == i, st.hairIdx == i and "#182234" or "#0D121C", function() st.hairIdx = i; syncAll(); emit(); rerender() end)
			D.mk("TextLabel",t,{Size=U(1,-8,1,-8),Position=UO(4,4),BackgroundTransparency=1,Font=FB,TextSize=10,TextWrapped=true,TextColor3=H("#F8FAFC"),Text=hairList[i]})
		end
		local crow = D.mk("Frame", host, { Size = U(1, -4, 0, 34), BackgroundTransparency = 1, LayoutOrder = 3 })
		D.mk("UIListLayout",crow,{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,8),VerticalAlignment=Enum.VerticalAlignment.Center})
		for ci, col in ipairs(D.HAIR_COLORS) do
			local cb = D.mk("TextButton",crow,{Size=UO(26,26),BackgroundColor3=col,Text="",AutoButtonColor=false}); D.corner(cb,13); D.stroke(cb,st.hairColIdx==ci and "#FFFFFF" or "#334155",st.hairColIdx==ci and 2 or 1)
			cb.MouseButton1Click:Connect(function() st.hairColIdx = ci; syncAll(); rerender() end)
		end
	else
		for i, br in ipairs(D.BROWS) do
			local t = tile(grid, i, st.browIdx == i, nil, function() st.browIdx = i; syncAll(); rerender() end)
			D.corner(D.mk("Frame",t,{Size=UO(32,10),Position=U(0.5,0,0,20),AnchorPoint=V2(0.5,0),BackgroundColor3=br.col,BorderSizePixel=0}),5)
			D.mk("TextLabel",t,{Size=U(1,-6,0,16),Position=U(0,3,1,-18),BackgroundTransparency=1,Font=FB,TextSize=8,TextColor3=H("#CBD5E1"),Text=string.upper(br.name)})
		end
	end
	det.cat.Text = "GOOD TO KNOW"; det.tit.Text = "<i>LOOK & CAMERA</i>"; det.desc.Text = "Skin, hair & brows save on your player."; D.clear(det.body)
	local zrow = D.mk("Frame", det.body, { Size = U(1, 0, 0, 34), BackgroundTransparency = 1 })
	D.mk("UIListLayout", zrow, { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8) })
	pill(zrow, "FULL BODY", 90, st.zoom == "FULL", function() st.zoom = "FULL"; rerender() end)
	pill(zrow, "FACE", 74, st.zoom == "FACE", function() st.zoom = "FACE"; rerender() end)
	local rnd = D.mk("TextButton", zrow, { Size = UO(82, 30), BackgroundColor3 = H("#1E293B"), Font = FB, TextSize = 11, TextColor3 = H("#FACC15"), Text = "RANDOM", AutoButtonColor = false }); D.corner(rnd, 15)
	rnd.MouseButton1Click:Connect(function() st.skinIdx = math.random(1, #D.SKINS); st.hairIdx = math.random(1, #hairList); syncAll(); emit(); rerender() end)
end

return M
]=]

local m = Instance.new("ModuleScript"); m.Name = "CreatorStep4"; m.Source = src; m.Parent = mods
print("[f17_screens 06] OK")
