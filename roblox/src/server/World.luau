-- Процедурний гоблінкор-ліс: ґрунт, дерева, гриби-хатинки шкіл, NPC, арена рейду.
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")
local Courses = require(RS.Shared.Courses)

local World = {}
local rng = Random.new(42)
local C = function(h: string) return Color3.fromHex(h) end

local root = Instance.new("Folder")
root.Name = "MohoWorld"

local function p(size: Vector3, cf: CFrame, color: Color3, mat: Enum.Material?, shape: Enum.PartType?, parent: Instance?): Part
	local x = Instance.new("Part")
	x.Anchored = true
	x.Size = size
	x.CFrame = cf
	x.Color = color
	x.Material = mat or Enum.Material.SmoothPlastic
	if shape then x.Shape = shape end
	x.TopSurface = Enum.SurfaceType.Smooth
	x.BottomSurface = Enum.SurfaceType.Smooth
	x.Parent = parent or root
	return x
end

local function label(parent: BasePart, text: string, color: string, size: UDim2?, offset: Vector3?)
	local bb = Instance.new("BillboardGui")
	bb.Size = size or UDim2.fromOffset(260, 60)
	bb.StudsOffset = offset or Vector3.new(0, 4, 0)
	bb.AlwaysOnTop = false
	bb.MaxDistance = 120
	bb.Parent = parent
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundColor3 = C("1e2c14")
	t.BackgroundTransparency = 0.15
	t.TextColor3 = C(color)
	t.FontFace = Font.new("rbxasset://fonts/families/PressStart2P.json")
	t.TextScaled = true
	t.Text = text
	t.Parent = bb
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.PaddingTop = UDim.new(0, 6)
	pad.PaddingBottom = UDim.new(0, 6)
	pad.Parent = t
	local s = Instance.new("UIStroke")
	s.Color = C("3e5a2a")
	s.Thickness = 3
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = t
	return bb
end

local function prompt(parent: Instance, action: string, object: string, key: string): ProximityPrompt
	local pr = Instance.new("ProximityPrompt")
	pr.ActionText = action
	pr.ObjectText = object
	pr.HoldDuration = 0
	pr.MaxActivationDistance = 12
	pr.RequiresLineOfSight = false
	pr:SetAttribute("MohoKey", key)
	pr.Parent = parent
	return pr
end

-- Гоблін-NPC з блоків
local function goblin(cf: CFrame, hat: string?, robe: string?): Model
	local m = Instance.new("Model")
	m.Name = "Goblin"
	local skin, dark = C("7fa650"), C("5e8436")
	local body = p(Vector3.new(2, 2, 1), cf * CFrame.new(0, 2, 0), C(robe or "6b4f2e"), nil, nil, m)
	p(Vector3.new(0.8, 1.6, 0.8), cf * CFrame.new(-0.5, 0.2, 0), dark, nil, nil, m)
	p(Vector3.new(0.8, 1.6, 0.8), cf * CFrame.new(0.5, 0.2, 0), dark, nil, nil, m)
	local head = p(Vector3.new(2, 1.6, 1.6), cf * CFrame.new(0, 3.8, 0), skin, nil, nil, m)
	p(Vector3.new(0.9, 0.5, 0.3), cf * CFrame.new(-1.3, 4, 0), skin, nil, nil, m)
	p(Vector3.new(0.9, 0.5, 0.3), cf * CFrame.new(1.3, 4, 0), skin, nil, nil, m)
	p(Vector3.new(0.4, 0.3, 0.1), cf * CFrame.new(-0.45, 4, -0.82), C("ecd062"), Enum.Material.Neon, nil, m)
	p(Vector3.new(0.4, 0.3, 0.1), cf * CFrame.new(0.45, 4, -0.82), C("ecd062"), Enum.Material.Neon, nil, m)
	p(Vector3.new(0.8, 0.15, 0.1), cf * CFrame.new(0, 3.4, -0.82), C("3d2a16"), nil, nil, m)
	if hat == "mush" then
		p(Vector3.new(3.2, 0.5, 3.2), cf * CFrame.new(0, 4.85, 0), C("d4573b"), nil, nil, m)
		p(Vector3.new(2.2, 0.5, 2.2), cf * CFrame.new(0, 5.3, 0), C("d4573b"), nil, nil, m)
		for _, v in { Vector3.new(-0.9, 5.12, -0.9), Vector3.new(0.6, 5.57, 0.2), Vector3.new(1.1, 5.12, 0.8) } do
			p(Vector3.new(0.4, 0.1, 0.4), cf * CFrame.new(v), C("f6eedc"), nil, nil, m)
		end
	elseif hat then
		p(Vector3.new(2.2, 0.4, 1.8), cf * CFrame.new(0, 4.75, 0), C(hat), nil, nil, m)
	end
	m.PrimaryPart = head
	body.Name = "Body"
	m.Parent = root
	return m
end

local function tree(pos: Vector3, h: number)
	p(Vector3.new(2.4, h, 2.4), CFrame.new(pos + Vector3.new(0, h / 2, 0)), C("5a3e22"), Enum.Material.Wood)
	for i = 0, 3 do
		local w = 14 - i * 3
		p(Vector3.new(w, 3, w), CFrame.new(pos + Vector3.new(0, h + i * 2.6, 0)) * CFrame.Angles(0, math.rad(i * 20), 0), i % 2 == 0 and C("3d6624") or C("4d7c2c"), Enum.Material.Grass)
	end
end

local function mushroom(pos: Vector3, s: number, cap: string?)
	p(Vector3.new(1.2 * s, 2.5 * s, 1.2 * s), CFrame.new(pos + Vector3.new(0, 1.25 * s, 0)), C("e9dfc4"))
	p(Vector3.new(4 * s, 1 * s, 4 * s), CFrame.new(pos + Vector3.new(0, 2.8 * s, 0)), C(cap or "d4573b"))
	p(Vector3.new(2.6 * s, 0.8 * s, 2.6 * s), CFrame.new(pos + Vector3.new(0, 3.6 * s, 0)), C(cap or "d4573b"))
	p(Vector3.new(0.6 * s, 0.2 * s, 0.6 * s), CFrame.new(pos + Vector3.new(0.8 * s, 3.35 * s, 0.6 * s)), C("f6eedc"))
	p(Vector3.new(0.5 * s, 0.2 * s, 0.5 * s), CFrame.new(pos + Vector3.new(-0.7 * s, 4.05 * s, -0.3 * s)), C("f6eedc"))
end

local HUT_COLORS = { en = "4a7fb0", ro = "d4573b", sj = "c9b25a", tlh = "8c3221" }

function World.build()
	-- світло й атмосфера
	Lighting.ClockTime = 18.6
	Lighting.Ambient = C("3a4a2a")
	Lighting.OutdoorAmbient = C("5a6e40")
	Lighting.Brightness = 2
	local atm = Instance.new("Atmosphere")
	atm.Density = 0.32
	atm.Color = C("a8c080")
	atm.Decay = C("3d5a2a")
	atm.Glare = 0.2
	atm.Haze = 1.6
	atm.Parent = Lighting
	local cc = Instance.new("ColorCorrectionEffect")
	cc.TintColor = C("f2ffe6")
	cc.Saturation = 0.08
	cc.Parent = Lighting

	-- ґрунт
	local terrain = workspace.Terrain
	terrain:FillBlock(CFrame.new(0, -6, 0), Vector3.new(640, 12, 640), Enum.Material.Grass)
	for _ = 1, 40 do
		local x, z = rng:NextNumber(-280, 280), rng:NextNumber(-280, 280)
		terrain:FillBall(Vector3.new(x, -1.5, z), rng:NextNumber(6, 14), rng:NextNumber() < 0.5 and Enum.Material.LeafyGrass or Enum.Material.Mud)
	end
	terrain:FillCylinder(CFrame.new(-70, -2, 55), 4, 22, Enum.Material.Water)
	for _ = 1, 26 do
		local a = rng:NextNumber(0, math.pi * 2)
		terrain:FillBall(Vector3.new(-70 + math.cos(a) * 23, -0.5, 55 + math.sin(a) * 23), rng:NextNumber(1.5, 3), Enum.Material.Rock)
	end

	local spawn = Instance.new("SpawnLocation")
	spawn.Size = Vector3.new(14, 1, 14)
	spawn.CFrame = CFrame.new(0, 0.5, 0)
	spawn.Anchored = true
	spawn.Color = C("4a6b2a")
	spawn.Material = Enum.Material.Grass
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Parent = root
	local decal = spawn:FindFirstChildOfClass("Decal")
	if decal then decal:Destroy() end

	-- стежки
	for _, a in { 45, 135, 225, 315, 90, 0 } do
		local r = math.rad(a)
		for i = 1, 9 do
			local d = 8 + i * 5
			p(Vector3.new(4, 0.3, 4), CFrame.new(math.cos(r) * d, 0.15, math.sin(r) * d) * CFrame.Angles(0, rng:NextNumber(0, 1), 0), C("8a7a5a"), Enum.Material.Cobblestone)
		end
	end

	-- дерева й гриби навколо
	for _ = 1, 70 do
		local a, d = rng:NextNumber(0, math.pi * 2), rng:NextNumber(80, 290)
		tree(Vector3.new(math.cos(a) * d, 0, math.sin(a) * d), rng:NextNumber(8, 16))
	end
	for _ = 1, 50 do
		local a, d = rng:NextNumber(0, math.pi * 2), rng:NextNumber(22, 260)
		local pos = Vector3.new(math.cos(a) * d, 0, math.sin(a) * d)
		if (pos - Vector3.new(0, 0, 95)).Magnitude > 40 then
			mushroom(pos, rng:NextNumber(0.6, 1.8), rng:NextNumber() < 0.75 and "d4573b" or "c9a44a")
		end
	end
	-- світлячки
	for _ = 1, 70 do
		local pos = Vector3.new(rng:NextNumber(-200, 200), rng:NextNumber(3, 14), rng:NextNumber(-200, 200))
		local f = p(Vector3.new(0.4, 0.4, 0.4), CFrame.new(pos), C("ecd062"), Enum.Material.Neon, Enum.PartType.Ball)
		f.CanCollide = false
		f.CastShadow = false
		local l = Instance.new("PointLight")
		l.Color = C("ecd062")
		l.Range = 6
		l.Brightness = 0.8
		l.Parent = f
		TweenService:Create(f, TweenInfo.new(rng:NextNumber(2, 4), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Position = pos + Vector3.new(rng:NextNumber(-3, 3), rng:NextNumber(1, 3), rng:NextNumber(-3, 3)) }):Play()
	end

	local out = { huts = {}, prompts = {} }

	-- школи мов: хатинки-гриби
	for i, k in Courses.ORDER do
		local a = math.rad(45 + (i - 1) * 90)
		local pos = Vector3.new(math.cos(a) * 58, 0, math.sin(a) * 58)
		local face = CFrame.lookAt(pos, Vector3.new(0, 0, 0))
		p(Vector3.new(14, 12, 14), face * CFrame.new(0, 6, 0), C("e9dfc4"), Enum.Material.Plaster, Enum.PartType.Cylinder).CFrame = face * CFrame.new(0, 6, 0) * CFrame.Angles(0, 0, math.rad(90))
		p(Vector3.new(30, 3, 30), face * CFrame.new(0, 13.5, 0), C(HUT_COLORS[k]))
		p(Vector3.new(24, 3, 24), face * CFrame.new(0, 16.5, 0), C(HUT_COLORS[k]))
		p(Vector3.new(14, 3, 14), face * CFrame.new(0, 19.5, 0), C(HUT_COLORS[k]))
		for _, v in { Vector3.new(-8, 15.2, -6), Vector3.new(6, 18.2, 3), Vector3.new(9, 15.2, 8), Vector3.new(-3, 21.2, -2) } do
			p(Vector3.new(2.4, 0.4, 2.4), face * CFrame.new(v), C("f6eedc"))
		end
		p(Vector3.new(4, 7, 0.6), face * CFrame.new(0, 3.5, -7.1), C("3d2a16"), Enum.Material.Wood)
		p(Vector3.new(2, 2, 0.4), face * CFrame.new(-4, 7, -6.6), C("ecd062"), Enum.Material.Neon)
		p(Vector3.new(2, 2, 0.4), face * CFrame.new(4, 7, -6.6), C("ecd062"), Enum.Material.Neon)
		local sign = p(Vector3.new(1, 1, 1), face * CFrame.new(0, 24, 0), C("ffffff"))
		sign.Transparency = 1
		sign.CanCollide = false
		label(sign, Courses[k].code .. " · " .. Courses[k].self, "c3d98a", UDim2.fromOffset(360, 60), Vector3.zero)
		local npc = goblin(face * CFrame.new(5, 0, -11) * CFrame.Angles(0, math.rad(180), 0), HUT_COLORS[k], "5a3e22")
		local body = npc:FindFirstChild("Body") :: BasePart
		label(body, "Вчитель · " .. Courses[k].name, "eef3dc", UDim2.fromOffset(300, 44), Vector3.new(0, 5.5, 0))
		out.prompts["lang:" .. k] = prompt(body, "Уроки", Courses[k].name, "lang:" .. k)
	end

	-- Мудрий Мухомор: контракти
	local sage = goblin(CFrame.new(0, 0, -22), "mush", "3e5a2a")
	p(Vector3.new(8, 6, 0.6), CFrame.new(0, 4, -26), C("6b4f2e"), Enum.Material.Wood)
	p(Vector3.new(0.6, 8, 0.6), CFrame.new(-4, 4, -26), C("3d2a16"), Enum.Material.Wood)
	p(Vector3.new(0.6, 8, 0.6), CFrame.new(4, 4, -26), C("3d2a16"), Enum.Material.Wood)
	for i = 0, 2 do
		p(Vector3.new(2, 2.4, 0.1), CFrame.new(-2.6 + i * 2.6, 4.2, -25.65), C("e9dfc4"))
	end
	local sb = sage:FindFirstChild("Body") :: BasePart
	label(sb, "Мудрий Мухомор", "ecd062", UDim2.fromOffset(280, 44), Vector3.new(0, 6.5, 0))
	out.prompts.quests = prompt(sb, "Контракти", "Мудрий Мухомор", "quests")

	-- крамниця
	local shopBase = CFrame.new(26, 0, -18) * CFrame.Angles(0, math.rad(-35), 0)
	p(Vector3.new(10, 3, 4), shopBase * CFrame.new(0, 1.5, 0), C("6b4f2e"), Enum.Material.Wood)
	for _, x in { -4.6, 4.6 } do
		p(Vector3.new(0.5, 8, 0.5), shopBase * CFrame.new(x, 4, 1.6), C("3d2a16"), Enum.Material.Wood)
	end
	for i = 0, 4 do
		p(Vector3.new(2.2, 0.4, 5), shopBase * CFrame.new(-4.4 + i * 2.2, 8.2, 0) * CFrame.Angles(math.rad(-12), 0, 0), i % 2 == 0 and C("d4573b") or C("f6eedc"), Enum.Material.Fabric)
	end
	local trader = goblin(shopBase * CFrame.new(0, 0, 4), "c9a44a", "8c3221")
	local tb = trader:FindFirstChild("Body") :: BasePart
	label(tb, "Крамниця", "ecd062", UDim2.fromOffset(220, 44), Vector3.new(0, 6.5, 0))
	out.prompts.shop = prompt(tb, "Крамниця", "Торговець жолудями", "shop")

	-- коло розмов
	local talk = Vector3.new(-28, 0, -18)
	for i = 0, 7 do
		local a = i / 8 * math.pi * 2
		p(Vector3.new(2, rng:NextNumber(3, 5), 2), CFrame.new(talk + Vector3.new(math.cos(a) * 8, 2, math.sin(a) * 8)), C("8a8a7a"), Enum.Material.Slate)
	end
	local perch = p(Vector3.new(2, 4, 2), CFrame.new(talk + Vector3.new(0, 2, 0)), C("5a3e22"), Enum.Material.Wood)
	p(Vector3.new(2.4, 2.4, 2.4), CFrame.new(talk + Vector3.new(0, 5.2, 0)), C("8a6a44"))
	p(Vector3.new(0.7, 0.7, 0.2), CFrame.new(talk + Vector3.new(-0.5, 5.6, -1.25)), C("ecd062"), Enum.Material.Neon)
	p(Vector3.new(0.7, 0.7, 0.2), CFrame.new(talk + Vector3.new(0.5, 5.6, -1.25)), C("ecd062"), Enum.Material.Neon)
	label(perch, "Сова-вчителька · Спікінг", "c3d98a", UDim2.fromOffset(330, 44), Vector3.new(0, 7, 0))
	out.prompts.speak = prompt(perch, "Поговорити", "Сова-вчителька", "speak")

	-- арена рейду
	local arena = Vector3.new(0, 0, 100)
	p(Vector3.new(1, 60, 60), CFrame.new(arena + Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, 0, math.rad(90)), C("5a5a4a"), Enum.Material.Slate, Enum.PartType.Cylinder)
	for i = 0, 11 do
		local a = i / 12 * math.pi * 2
		local pos = arena + Vector3.new(math.cos(a) * 30, 4, math.sin(a) * 30)
		p(Vector3.new(3, 8, 3), CFrame.new(pos), C("6e6e5e"), Enum.Material.Slate)
		local fire = p(Vector3.new(1.2, 1.2, 1.2), CFrame.new(pos + Vector3.new(0, 4.6, 0)), C("e89a2a"), Enum.Material.Neon)
		local fx = Instance.new("Fire")
		fx.Size = 3
		fx.Heat = 6
		fx.Color = C("86ad52")
		fx.SecondaryColor = C("ecd062")
		fx.Parent = fire
	end
	local altar = p(Vector3.new(5, 3, 5), CFrame.new(arena + Vector3.new(0, 1.5, -24)), C("3e5a2a"), Enum.Material.Slate)
	label(altar, "Арена рейду", "ff9d84", UDim2.fromOffset(260, 44), Vector3.new(0, 4, 0))
	out.prompts.raid = prompt(altar, "Рейд", "Вівтар виклику", "raid")
	out.arena = arena

	root.Parent = workspace
	return out
end

-- Бос із блоків
function World.boss(lang: string, c1: string, c2: string, center: Vector3): Model
	local m = Instance.new("Model")
	m.Name = "MohoBoss"
	local a, b = C(c1), C(c2)
	local cf = CFrame.new(center + Vector3.new(0, 0, 6))
	local body = p(Vector3.new(12, 14, 8), cf * CFrame.new(0, 9, 0), a, nil, nil, m)
	p(Vector3.new(14, 4, 9), cf * CFrame.new(0, 3, 0), b, nil, nil, m)
	p(Vector3.new(3.5, 10, 3.5), cf * CFrame.new(-8, 8, 0), a, nil, nil, m)
	p(Vector3.new(3.5, 10, 3.5), cf * CFrame.new(8, 8, 0), a, nil, nil, m)
	p(Vector3.new(10, 8, 8), cf * CFrame.new(0, 20, -0.5), a, nil, nil, m)
	p(Vector3.new(2.4, 1.6, 0.4), cf * CFrame.new(-2.4, 21, -4.6), C("ecd062"), Enum.Material.Neon, nil, m)
	p(Vector3.new(2.4, 1.6, 0.4), cf * CFrame.new(2.4, 21, -4.6), C("ecd062"), Enum.Material.Neon, nil, m)
	p(Vector3.new(6, 1.6, 0.4), cf * CFrame.new(0, 18, -4.6), C("1a1208"), nil, nil, m)
	for _, x in { -2, 0, 2 } do
		p(Vector3.new(0.8, 1, 0.4), cf * CFrame.new(x, 17.6, -4.8), C("f6eedc"), nil, nil, m)
	end
	if lang == "en" then
		p(Vector3.new(1, 12, 9), cf * CFrame.new(-9, 15, 4) * CFrame.Angles(0, 0, math.rad(30)), b, nil, nil, m)
		p(Vector3.new(1, 12, 9), cf * CFrame.new(9, 15, 4) * CFrame.Angles(0, 0, math.rad(-30)), b, nil, nil, m)
	elseif lang == "tlh" then
		for x = -4, 4, 2 do
			p(Vector3.new(1, 2, 1), cf * CFrame.new(x, 25, 0), b, nil, nil, m)
		end
	elseif lang == "ro" then
		p(Vector3.new(12, 1, 10), cf * CFrame.new(0, 24.5, 0), C("1a1208"), nil, nil, m)
	else
		p(Vector3.new(11, 1.5, 9), cf * CFrame.new(0, 24.6, 0), C("86ad52"), Enum.Material.Grass, nil, m)
	end
	for _, x in m:GetChildren() do
		if x:IsA("BasePart") then
			x.CanCollide = false
		end
	end
	m.PrimaryPart = body
	m.Parent = workspace
	return m
end

return World
