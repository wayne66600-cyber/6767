--[[ SHAGGY GOD EATER v2 (FNF) | The Strongest Battlegrounds | Mobil + PC
     Her zaman süzülme, UÇ ve KAÇ ability olarak hotbar yanında, zoinks sesi gömülü ]]

local HAIR_NORMAL = { 95776892188786, 122481110697786, 138432825587947, 128526445762266 }
local HAIR_GOD = { 15088448446, 17613494782, 15712665138, 139866350425276, 127324572798203 }
local FACE_IDS = { 80174580315277, 127815708467350 }
local CLOTH_IDS = { 139365090401513, 111668529804807 }
local FACE_ICON = "rbxthumb://type=Asset&id=97999342807525&w=150&h=150"
local FACE_TEX = "rbxthumb://type=Asset&id=80174580315277&w=420&h=420"
local RING_MESH = "rbxassetid://3270017"
local NAMES = { "Zoinks Yumruğu", "Scooby Yağmuru", "Like İtişi", "God Eater Aparkatı" }
local ULT_NAME = "ZOINKS!"
local BLOCK_ID = 10470389827
local FLOAT_H = 5

-- her hamlede sırayla dener: { animasyon ID, başlangıç, hız }. İlk yüklenen oynar
local SPAWN_ANIMS = { { 18717022527 }, { 17106858586, 0.05, 1 }, { 17292505729 } }
local MOVES = {
	[10468665991] = { fx = "punch", anims = { { 13376869471 }, { 13146710762, 0.2, 2.5 } } },
	[10466974800] = { fx = "barrage", stop = 2.5, anims = { { 12534735382 }, { 13560306510, 0.2, 2.5 } } },
	[10471336737] = { fx = "shove", stop = 1.8, anims = { { 13083332742, 0.2, 3 }, { 18717029694 } } },
	[12510170988] = { fx = "upper", seq = "upper", stop = 1.8, anims = { { 17838006839, 0, 1.75 }, { 14900168720, 1.3, 1.5 } } },
	[10469493270] = { fx = "m1", anims = { { 13294471966 }, { 17889458563 } } },
	[10469630950] = { fx = "m1", anims = { { 13491635433 }, { 17889461810 } } },
	[10469639222] = { fx = "m1", anims = { { 13296577783 }, { 17889471098 } } },
	[10469643643] = { fx = "m1", anims = { { 13295919399 }, { 17889290569 } } },
	[10503381238] = { fx = "upper", seq = "upper", anims = { { 14900168720, 1.3, 1.5 }, { 13377153603 } } },
	[10470104242] = { fx = "slam", seq = "slam", anims = { { 18464356233, 0, 4.75 }, { 12684185971 } } },
	[10479335397] = { fx = "dash", stop = 1.2, anims = { { 13294790250, 0, 1.5 }, { 13380255751 } } },
	[15955393872] = { fx = "slam", seq = "slam", stop = 2.5, anims = { { 15943915877, 0.05, 1 }, { 18717027887 } } },
	[12447707844] = { fx = "ult", seq = "ult", stop = 3, anims = { { 17292505729 }, { 17106858586, 0.05, 1 }, { 18717022527 } } },
}
local M1_IDS = { [10469493270] = true, [10469630950] = true, [10469639222] = true, [10469643643] = true,
	[13532562418] = true, [13532600125] = true, [13532604085] = true, [13294471966] = true,
	[13491635433] = true, [13296577783] = true, [13295919399] = true, [13370310513] = true }

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local ContentProvider = game:GetService("ContentProvider")

local lp = Players.LocalPlayer
local cam = workspace.CurrentCamera
local BASE_FOV = cam.FieldOfView
local env = (getgenv and getgenv()) or _G
if env.__RickPrimeCleanup then pcall(env.__RickPrimeCleanup) end
if env.__ShaggyCleanup then pcall(env.__ShaggyCleanup) end

local GOLD, WHITE = Color3.fromRGB(255, 215, 60), Color3.new(1, 1, 1)
local GREEN, PURPLE = Color3.fromRGB(90, 255, 110), Color3.fromRGB(150, 70, 255)
local TAU = math.pi * 2

local folder = Instance.new("Folder")
folder.Name = "ShaggyFX"
folder.Parent = workspace

local conns, charConns = {}, {}
local char, hum, hrp, animator
local ST = { alive = true, fly = false, god = true, dodge = false, ids = false, cine = false, firstRun = true,
	landUntil = 0, armsUntil = 0, lastDodge = 0, hip = 0, baseHip = 0, t = 0,
	nextZap = 0, nextRing = 0, nextBoom = 0, cleanUntil = 0 }

---------------------------------------------------------------- yardımcılar
local function rnd(a, b) return a + math.random() * (b - a) end

local function notify(t)
	pcall(function() StarterGui:SetCore("SendNotification", { Title = "Shaggy", Text = t, Duration = 5 }) end)
end

local function part(p)
	local x = Instance.new("Part")
	x.Anchored, x.CanCollide, x.CanQuery, x.CanTouch, x.CastShadow = true, false, false, false, false
	x.Material = Enum.Material.Neon
	for k, v in pairs(p) do x[k] = v end
	x.Parent = folder
	return x
end

local function tw(o, t, props, style)
	TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local function after(t, fn)
	task.delay(t, function() if ST.alive and hrp then fn() end end)
end

local function isAction(p)
	return p == Enum.AnimationPriority.Action or p == Enum.AnimationPriority.Action2
		or p == Enum.AnimationPriority.Action3 or p == Enum.AnimationPriority.Action4
end

local function flatUnit(v)
	local f = Vector3.new(v.X, 0, v.Z)
	return f.Magnitude > 0.05 and f.Unit or Vector3.new(0, 0, -1)
end

local function groundAt(pos)
	local rp = RaycastParams.new()
	rp.FilterType = Enum.RaycastFilterType.Exclude
	rp.FilterDescendantsInstances = { folder, char }
	rp.RespectCanCollide = true
	local res = workspace:Raycast(pos + Vector3.new(0, 1, 0), Vector3.new(0, -90, 0), rp)
	if res then
		local col = res.Instance:IsA("Terrain") and Color3.fromRGB(110, 100, 80) or res.Instance.Color
		return res.Position.Y, col, res.Material
	end
	return pos.Y - 3, Color3.fromRGB(110, 100, 90), Enum.Material.Slate
end

local function flat(pos) return CFrame.new(pos) * CFrame.Angles(math.rad(90), 0, 0) end
local function front(d) return hrp.Position + hrp.CFrame.LookVector * d end
local function feet() return Vector3.new(hrp.Position.X, groundAt(hrp.Position) + 0.2, hrp.Position.Z) end

local function handPos()
	local h = char and (char:FindFirstChild("Right Arm") or char:FindFirstChild("RightHand"))
	return h and h.Position or hrp.Position
end

local function snd(id, speed, vol)
	local s = Instance.new("Sound")
	s.SoundId, s.PlaybackSpeed, s.Volume = id, speed or 1, vol or 1.5
	s.Parent = folder
	s:Play()
	Debris:AddItem(s, 7)
end

---------------------------------------------------------------- arayüz temeli
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset = "ShaggyGui", false, true
local okHui, hui = pcall(function() return gethui() end)
gui.Parent = (okHui and hui) or lp:WaitForChild("PlayerGui")

local function corner(o, r)
	local c = Instance.new("UICorner")
	c.CornerRadius, c.Parent = UDim.new(0, r), o
end

local function stroke(o, color, t)
	local s = Instance.new("UIStroke")
	s.Color, s.Thickness, s.Parent = color, t, o
end

---------------------------------------------------------------- EFEKTLER
local FX = {}

function FX.ring(cf, color, from, to, dur)
	local p = part{ Size = Vector3.one, CFrame = cf, Color = color, Transparency = 0.1 }
	local m = Instance.new("SpecialMesh")
	m.MeshType, m.MeshId = Enum.MeshType.FileMesh, RING_MESH
	m.Scale = Vector3.new(from, from, from * 0.5)
	m.Parent = p
	tw(m, dur, { Scale = Vector3.new(to, to, to * 0.08) })
	tw(p, dur, { Transparency = 1 })
	Debris:AddItem(p, dur + 0.1)
end

function FX.sphere(pos, color, size, dur, mat)
	local p = part{ Shape = Enum.PartType.Ball, Size = Vector3.one, CFrame = CFrame.new(pos), Color = color,
		Transparency = 0.25, Material = mat or Enum.Material.Neon }
	tw(p, dur, { Size = Vector3.one * size, Transparency = 1 })
	Debris:AddItem(p, dur + 0.1)
end

function FX.pillar(pos, color, w, h, dur)
	local p = part{ Shape = Enum.PartType.Cylinder, Color = color, Transparency = 0.3, Size = Vector3.new(h, 1, 1),
		CFrame = CFrame.new(pos + Vector3.new(0, h / 2, 0)) * CFrame.Angles(0, 0, math.rad(90)) }
	tw(p, 0.12, { Size = Vector3.new(h, w, w) })
	task.delay(0.12, function() tw(p, dur, { Size = Vector3.new(h, 0.2, 0.2), Transparency = 1 }) end)
	Debris:AddItem(p, dur + 0.2)
end

function FX.bolt(a, b, color, w)
	local prev = a
	for i = 1, 9 do
		local nxt = a:Lerp(b, i / 9)
		local j = math.min((b - a).Magnitude * 0.12, 2.2)
		if i < 9 then nxt += Vector3.new(rnd(-j, j), rnd(-j, j), rnd(-j, j)) end
		local d = (nxt - prev).Magnitude
		if d > 0.05 then
			local p = part{ Color = color, Size = Vector3.new(w, w, d), CFrame = CFrame.lookAt(prev, nxt) * CFrame.new(0, 0, -d / 2) }
			tw(p, 0.28, { Transparency = 1, Size = Vector3.new(0.02, 0.02, d) })
			Debris:AddItem(p, 0.32)
		end
		prev = nxt
	end
end

function FX.rocks(center, n, radius, height)
	local gy, col, mat = groundAt(center)
	for _ = 1, n do
		local a, r, s = rnd(0, TAU), rnd(radius * 0.35, radius), rnd(0.5, 1.7)
		local start = Vector3.new(center.X + math.cos(a) * r, gy, center.Z + math.sin(a) * r)
		local p = part{ Material = mat, Color = col, Size = Vector3.new(s, s * 0.75, s),
			CFrame = CFrame.new(start) * CFrame.Angles(rnd(0, 3), rnd(0, 3), rnd(0, 3)) }
		tw(p, rnd(0.8, 1.4), { CFrame = CFrame.new(start + Vector3.new(0, rnd(2, height), 0))
			* CFrame.Angles(rnd(0, 3), rnd(0, 3), rnd(0, 3)) }, Enum.EasingStyle.Sine)
		task.delay(rnd(1.5, 2.2), function()
			if p.Parent then p.Anchored, p.CanCollide = false, true end
		end)
		Debris:AddItem(p, 3.5)
	end
end

function FX.cracks(center, len)
	local gy = groundAt(center)
	for i = 1, 12 do
		local a = i / 12 * TAU + rnd(-0.2, 0.2)
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local prev = Vector3.new(center.X, gy + 0.05, center.Z)
		for s = 1, 3 do
			local nxt = prev + dir * (len / 3) + Vector3.new(rnd(-0.8, 0.8), 0, rnd(-0.8, 0.8))
			local d = (nxt - prev).Magnitude
			local p = part{ Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(20, 15, 12),
				Size = Vector3.new(0.6 - s * 0.14, 0.06, d), CFrame = CFrame.lookAt(prev, nxt) * CFrame.new(0, 0, -d / 2) }
			local glowP = part{ Color = GOLD, Transparency = 0.2, Size = Vector3.new(0.12, 0.08, d), CFrame = p.CFrame }
			tw(glowP, 1.2, { Transparency = 1 })
			Debris:AddItem(glowP, 1.3)
			task.delay(2.6, function() tw(p, 0.6, { Transparency = 1 }) end)
			Debris:AddItem(p, 3.3)
			prev = nxt
		end
	end
end

function FX.text(pos, str, color, w, h, move, dur)
	local p = part{ Transparency = 1, Size = Vector3.one * 0.2, CFrame = CFrame.new(pos) }
	local bb = Instance.new("BillboardGui")
	bb.Size, bb.LightInfluence, bb.Adornee, bb.Parent = UDim2.fromScale(w, h), 0, p, p
	local l = Instance.new("TextLabel")
	l.Size, l.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	l.Text, l.TextScaled, l.Font, l.TextColor3 = str, true, Enum.Font.FredokaOne, color
	l.TextStrokeColor3, l.TextStrokeTransparency = WHITE, 0.2
	l.Parent = bb
	tw(p, dur, { Position = pos + move })
	task.delay(dur * 0.6, function() tw(l, dur * 0.4, { TextTransparency = 1, TextStrokeTransparency = 1 }) end)
	Debris:AddItem(p, dur + 0.1)
end

local ARROWS = { { "⬅", Color3.fromRGB(194, 75, 153) }, { "⬇", Color3.fromRGB(0, 255, 255) },
	{ "⬆", Color3.fromRGB(18, 250, 5) }, { "➡", Color3.fromRGB(249, 57, 63) } }

function FX.arrows(pos, n, reach)
	for i = 1, n do
		local ar = ARROWS[(i - 1) % 4 + 1]
		local a = rnd(0, TAU)
		FX.text(pos, ar[1], ar[2], 2.4, 2.4, Vector3.new(math.cos(a) * reach, rnd(1, reach), math.sin(a) * reach), rnd(0.5, 0.9))
	end
end

function FX.afterimage(color, rise, dur)
	if not char then return end
	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("BasePart") and d ~= hrp and d.Transparency < 0.9 then
			local was = d.Archivable
			d.Archivable = true
			local ok, c = pcall(function() return d:Clone() end)
			d.Archivable = was
			if ok and c then
				for _, x in ipairs(c:GetChildren()) do
					if x:IsA("SpecialMesh") then x.TextureId = "" else x:Destroy() end
				end
				c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.CastShadow = true, false, false, false, false
				c.Material, c.Color, c.Transparency = Enum.Material.Neon, color, 0.65
				if c:IsA("MeshPart") then c.TextureID = "" end
				c.CFrame = d.CFrame
				c.Parent = folder
				tw(c, dur, { Transparency = 1, CFrame = c.CFrame + Vector3.new(0, rise, 0) }, Enum.EasingStyle.Sine)
				Debris:AddItem(c, dur + 0.05)
			end
		end
	end
end

function FX.tint(color, dur)
	local cc = Instance.new("ColorCorrectionEffect")
	cc.TintColor, cc.Brightness = color, 0.08
	cc.Parent = Lighting
	tw(cc, dur, { TintColor = WHITE, Brightness = 0 })
	Debris:AddItem(cc, dur + 0.05)
end

function FX.impactFrame()
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Saturation, cc.Contrast, cc.Brightness = -1, 1, 0.2
	cc.Parent = Lighting
	task.delay(0.07, function()
		cc.Saturation, cc.Contrast, cc.Brightness, cc.TintColor = 0.15, 0.15, 0.08, Color3.fromRGB(255, 225, 130)
		tw(cc, 0.3, { Saturation = 0, Contrast = 0, Brightness = 0, TintColor = WHITE })
		Debris:AddItem(cc, 0.35)
	end)
end

function FX.speedLines(n)
	for i = 1, n do
		local a = i / n * TAU + rnd(-0.2, 0.2)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale(0.5 + math.cos(a) * 0.46, 0.5 + math.sin(a) * 0.46)
		f.Size = UDim2.fromOffset(rnd(90, 220), rnd(1, 4))
		f.Rotation = math.deg(a)
		f.BackgroundColor3, f.BorderSizePixel, f.BackgroundTransparency = WHITE, 0, 0.3
		f.Parent = gui
		tw(f, 0.25, { BackgroundTransparency = 1, Position = UDim2.fromScale(0.5 + math.cos(a) * 0.62, 0.5 + math.sin(a) * 0.62) })
		Debris:AddItem(f, 0.27)
	end
end

function FX.shake(mag, dur)
	task.spawn(function()
		local t0 = os.clock()
		while hum and hum.Parent and os.clock() - t0 < dur do
			local a = 1 - (os.clock() - t0) / dur
			hum.CameraOffset = Vector3.new(rnd(-.5, .5) * mag * a, rnd(-.5, .5) * mag * a, 0)
			RunService.RenderStepped:Wait()
		end
		if hum and hum.Parent then hum.CameraOffset = Vector3.zero end
	end)
end

function FX.fov(a)
	cam.FieldOfView = BASE_FOV + a
	tw(cam, 0.35, { FieldOfView = BASE_FOV })
end

function FX.impact(pos, big)
	local s = big and 1.7 or 1
	local look = hrp.CFrame.LookVector
	FX.sphere(pos, WHITE, 4 * s, 0.15)
	FX.sphere(pos, GOLD, 9 * s, 0.3, Enum.Material.ForceField)
	FX.ring(CFrame.lookAt(pos, pos + look), GOLD, 1, 9 * s, 0.35)
	FX.ring(CFrame.lookAt(pos - look, pos) * CFrame.Angles(0.5, 0.5, 0), GREEN, 1, 7 * s, 0.3)
	FX.ring(CFrame.lookAt(pos, pos + look) * CFrame.Angles(-0.6, -0.4, 0), WHITE, 1, 6 * s, 0.25)
	for i = 1, (big and 8 or 3) do
		FX.bolt(pos, pos + Vector3.new(rnd(-6, 6), rnd(-3, 6), rnd(-6, 6)) * s * 0.7, i % 2 == 0 and GOLD or WHITE, 0.18)
	end
	if big then
		FX.impactFrame(); FX.speedLines(22); FX.shake(1.3, 0.25); FX.fov(11)
		FX.pillar(pos - Vector3.new(0, 3, 0), GOLD, 3, 18, 0.35)
		FX.text(pos + Vector3.new(0, 3, 0), "SICK!!", Color3.fromRGB(80, 220, 255), 7, 2.4, Vector3.new(0, 3, 0), 0.8)
	end
end

---------------------------------------------------------------- ZOINKS (ses + yüz, sadece ulti ve ilk açılışta)
local zoinksSound

local function zoinks()
	if zoinksSound then snd(zoinksSound, 1, 3) end
	local old = gui:FindFirstChild("Zoinks")
	if old then old:Destroy() end
	local f = Instance.new("Frame")
	f.Name, f.BackgroundTransparency = "Zoinks", 1
	f.AnchorPoint, f.Position, f.Size = Vector2.new(0.5, 1), UDim2.new(0.5, 0, 0.72, 0), UDim2.fromOffset(320, 130)
	f.Parent = gui
	local face = Instance.new("ImageLabel")
	face.AnchorPoint, face.Position, face.Size = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0), UDim2.fromOffset(20, 20)
	face.BackgroundTransparency, face.Image = 1, FACE_ICON
	face.Parent = f
	tw(face, 0.25, { Size = UDim2.fromOffset(96, 96) }, Enum.EasingStyle.Back)
	local txt = Instance.new("TextLabel")
	txt.AnchorPoint, txt.Position, txt.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 94), UDim2.new(1, 0, 0, 36)
	txt.BackgroundTransparency, txt.Text = 1, "ZOINKS!"
	txt.Font, txt.TextSize, txt.TextColor3 = Enum.Font.FredokaOne, 36, GREEN
	txt.Parent = f
	stroke(txt, Color3.new(0, 0, 0), 2.5)
	task.spawn(function()
		local t0 = os.clock()
		while txt.Parent and os.clock() - t0 < 0.7 do
			txt.Rotation = rnd(-8, 8)
			task.wait(0.04)
		end
		if txt.Parent then txt.Rotation = 0 end
	end)
	Debris:AddItem(f, 2)
end

---------------------------------------------------------------- Shaggy görünümü
local added, removed, bodyCols, assets = {}, {}, {}, {}
local hairAcc, faceOld, glow, glowLight
local stripAcc, stripCloth = false, false

local function loadAsset(id, prop)
	if assets[id] == nil then
		local res = false
		local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
		if ok and objs and objs[1] then
			res = objs[1]
		elseif prop then
			local ok2, model = pcall(function()
				local d = Instance.new("HumanoidDescription")
				d[prop] = tostring(id)
				return Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R6)
			end)
			if ok2 and model then
				local a = model:FindFirstChildWhichIsA("Accessory")
				if a then a.Parent = nil; res = a end
				model:Destroy()
			end
		end
		assets[id] = res
	end
	return assets[id] and assets[id]:Clone() or nil
end

local function asClass(o, class)
	if not o then return nil end
	if o:IsA(class) then return o end
	return o:FindFirstChildWhichIsA(class, true)
end

local function wear(acc)
	local c = char
	local handle = acc:FindFirstChild("Handle")
	if not handle then return false end
	for _, w in ipairs(handle:GetChildren()) do
		if w:IsA("Weld") or w:IsA("WeldConstraint") then w:Destroy() end
	end
	handle.Anchored, handle.CanCollide, handle.CanTouch, handle.CanQuery, handle.Massless = false, false, false, false, true
	local att = handle:FindFirstChildOfClass("Attachment")
	local target, tAtt
	if att then
		for _, p in ipairs(c:GetChildren()) do
			local x = p:IsA("BasePart") and p:FindFirstChild(att.Name)
			if x and x:IsA("Attachment") then target, tAtt = p, x break end
		end
	end
	local weld = Instance.new("Weld")
	weld.Name = "AccessoryWeld"
	if target then
		weld.Part0, weld.Part1, weld.C0, weld.C1 = target, handle, tAtt.CFrame, att.CFrame
	else
		local head = c:FindFirstChild("Head")
		if not head then return false end
		weld.Part0, weld.Part1 = head, handle
		weld.C0, weld.C1 = CFrame.new(0, head.Size.Y / 2, 0), acc.AttachmentPoint
	end
	handle.CFrame = weld.Part0.CFrame * weld.C0 * weld.C1:Inverse()
	weld.Parent = handle
	table.insert(added, acc)
	acc.Parent = c
	return true
end

local function equip(ids, prop)
	for _, id in ipairs(ids) do
		local acc = asClass(loadAsset(id, prop), "Accessory")
		if acc then
			if char and wear(acc) then return acc end
			acc:Destroy()
		end
	end
	return nil
end

local function cleanLook() -- eski eşyalar iç içe girmesin diye karakterden çıkarılır
	if not char then return end
	for _, x in ipairs(char:GetChildren()) do
		local isAcc = stripAcc and x:IsA("Accessory")
		local isCloth = stripCloth and (x:IsA("Shirt") or x:IsA("Pants") or x:IsA("ShirtGraphic") or x:IsA("CharacterMesh"))
		if (isAcc or isCloth) and not table.find(added, x) then
			removed[x] = char
			x.Parent = nil
		end
	end
end

local function setGlow()
	if glow then glow:Destroy(); glow = nil end
	if glowLight then glowLight:Destroy(); glowLight = nil end
	if not (ST.god and char and hrp) then return end
	glow = Instance.new("Highlight")
	glow.FillColor, glow.FillTransparency, glow.OutlineColor, glow.OutlineTransparency = GOLD, 0.88, GOLD, 0.15
	glow.DepthMode = Enum.HighlightDepthMode.Occluded
	glow.Parent = char
	glowLight = Instance.new("PointLight")
	glowLight.Color, glowLight.Range, glowLight.Brightness = GOLD, 16, 2
	glowLight.Parent = hrp
end

local function setHair()
	local new = equip(ST.god and HAIR_GOD or HAIR_NORMAL, "HairAccessory")
	if new then
		if hairAcc then hairAcc:Destroy() end
		hairAcc = new
	end
	setGlow()
end

local function clearAvatar()
	stripAcc, stripCloth = false, false
	for _, a in ipairs(added) do pcall(function() a:Destroy() end) end
	added, hairAcc = {}, nil
	for inst, parent in pairs(removed) do pcall(function() inst.Parent = parent end) end
	removed = {}
	if faceOld then
		pcall(function() faceOld[1].Texture, faceOld[1].Transparency = faceOld[2], faceOld[3] end)
		faceOld = nil
	end
	for bc, vals in pairs(bodyCols) do
		if bc.Parent then for k, v in pairs(vals) do
