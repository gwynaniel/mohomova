-- Предмети на персонажі: будуються з блоків і кріпляться до частин тіла.
local RS = game:GetService("ReplicatedStorage")
local Items = require(RS.Shared.Items)

local Avatar = {}

local function hex(h: string): Color3
	return Color3.fromHex(h)
end

local function part(parent: Instance, size: Vector3, color: Color3, neon: boolean?, shape: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Size = size
	p.Color = color
	p.Material = neon and Enum.Material.Neon or Enum.Material.SmoothPlastic
	if shape then
		p.Shape = shape
	end
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Massless = true
	p.Anchored = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- Розміщує блок відносно опорної точки й приварює до частини тіла.
local function put(folder: Instance, base: BasePart, origin: CFrame, offset: Vector3, size: Vector3, color: Color3, neon: boolean?, shape: Enum.PartType?)
	local p = part(folder, size, color, neon, shape)
	p.CFrame = origin * CFrame.new(offset)
	local w = Instance.new("WeldConstraint")
	w.Part0 = base
	w.Part1 = p
	w.Parent = p
	return p
end

local function att(char: Model, partNames: { string }, attName: string): (BasePart?, CFrame?)
	for _, n in partNames do
		local bp = char:FindFirstChild(n)
		if bp and bp:IsA("BasePart") then
			local a = bp:FindFirstChild(attName)
			if a and a:IsA("Attachment") then
				return bp, a.WorldCFrame
			end
			return bp, bp.CFrame
		end
	end
	return nil, nil
end

local BUILD = {}

-- ГОЛОВА (від HatAttachment — верх голови)
BUILD.acorn = function(f, char, a, b)
	local base, o = att(char, { "Head" }, "HatAttachment")
	if not base then return end
	put(f, base, o, Vector3.new(0, 0.15, 0), Vector3.new(1.35, 0.35, 1.35), a)
	put(f, base, o, Vector3.new(0, 0.45, 0), Vector3.new(0.2, 0.3, 0.2), b)
	for _, x in { -0.45, 0, 0.45 } do
		put(f, base, o, Vector3.new(x, 0.18, -0.68), Vector3.new(0.15, 0.15, 0.05), b)
	end
end
BUILD.mush = function(f, char, a, b)
	local base, o = att(char, { "Head" }, "HatAttachment")
	if not base then return end
	put(f, base, o, Vector3.new(0, 0.1, 0), Vector3.new(2.4, 0.3, 2.4), a)
	put(f, base, o, Vector3.new(0, 0.4, 0), Vector3.new(1.8, 0.3, 1.8), a)
	put(f, base, o, Vector3.new(0, 0.68, 0), Vector3.new(1.0, 0.26, 1.0), a)
	for _, v in { Vector3.new(-0.6, 0.57, -0.4), Vector3.new(0.5, 0.57, 0.3), Vector3.new(0.1, 0.83, -0.1), Vector3.new(-0.9, 0.27, 0.6), Vector3.new(0.9, 0.27, -0.7) } do
		put(f, base, o, v, Vector3.new(0.25, 0.06, 0.25), b)
	end
end
BUILD.crown = function(f, char, a, b)
	local base, o = att(char, { "Head" }, "HatAttachment")
	if not base then return end
	put(f, base, o, Vector3.new(0, 0.15, -0.65), Vector3.new(1.4, 0.35, 0.12), a)
	put(f, base, o, Vector3.new(0, 0.15, 0.65), Vector3.new(1.4, 0.35, 0.12), a)
	put(f, base, o, Vector3.new(-0.65, 0.15, 0), Vector3.new(0.12, 0.35, 1.4), a)
	put(f, base, o, Vector3.new(0.65, 0.15, 0), Vector3.new(0.12, 0.35, 1.4), a)
	for _, x in { -0.6, -0.2, 0.2, 0.6 } do
		put(f, base, o, Vector3.new(x, 0.45, -0.65), Vector3.new(0.14, 0.3, 0.12), a)
	end
	put(f, base, o, Vector3.new(0, 0.15, -0.72), Vector3.new(0.22, 0.22, 0.05), b, true)
end
BUILD.helm = function(f, char, a, b)
	local base, o = att(char, { "Head" }, "HatAttachment")
	if not base then return end
	put(f, base, o, Vector3.new(0, -0.05, 0), Vector3.new(1.45, 0.5, 1.45), a)
	put(f, base, o, Vector3.new(0, -0.45, 0.35), Vector3.new(1.45, 0.5, 0.8), a)
	put(f, base, o, Vector3.new(0, 0.22, 0), Vector3.new(0.2, 0.12, 1.5), b)
end
BUILD.hood = function(f, char, a, b)
	local base, o = att(char, { "Head" }, "HatAttachment")
	if not base then return end
	put(f, base, o, Vector3.new(0, 0, 0.05), Vector3.new(1.55, 0.35, 1.5), a)
	put(f, base, o, Vector3.new(-0.72, -0.55, 0.05), Vector3.new(0.14, 1.0, 1.5), a)
	put(f, base, o, Vector3.new(0.72, -0.55, 0.05), Vector3.new(0.14, 1.0, 1.5), a)
	put(f, base, o, Vector3.new(0, -0.55, 0.72), Vector3.new(1.55, 1.0, 0.14), a)
	put(f, base, o, Vector3.new(0, -0.12, -0.72), Vector3.new(1.55, 0.12, 0.1), b)
end
-- ОБЛИЧЧЯ
BUILD.glasses = function(f, char, a, b)
	local base, o = att(char, { "Head" }, "FaceFrontAttachment")
	if not base then return end
	for _, x in { -0.25, 0.25 } do
		put(f, base, o, Vector3.new(x, 0.12, -0.04), Vector3.new(0.38, 0.3, 0.06), a)
		put(f, base, o, Vector3.new(x, 0.12, -0.08), Vector3.new(0.26, 0.18, 0.04), b, true)
	end
end
BUILD.leafears = function(f, char, a, b)
	local base, o = att(char, { "Head" }, "")
	if not base then return end
	for _, x in { -1, 1 } do
		put(f, base, o :: CFrame, Vector3.new(x * 0.85, 0.15, 0), Vector3.new(0.6, 0.3, 0.12), a)
		put(f, base, o :: CFrame, Vector3.new(x * 1.12, 0.32, 0), Vector3.new(0.3, 0.2, 0.1), a)
		put(f, base, o :: CFrame, Vector3.new(x * 0.85, 0.15, -0.07), Vector3.new(0.4, 0.06, 0.02), b)
	end
end
-- ТІЛО (від центру тулуба)
local function torso(char: Model): (BasePart?, CFrame?, Vector3)
	local t = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	if t and t:IsA("BasePart") then
		return t, t.CFrame, t.Size
	end
	return nil, nil, Vector3.zero
end
BUILD.scarf = function(f, char, a, b)
	local base, o, s = torso(char)
	if not base then return end
	put(f, base, o :: CFrame, Vector3.new(0, s.Y / 2 - 0.15, 0), Vector3.new(s.X * 0.8, 0.35, s.Z + 0.2), a)
	put(f, base, o :: CFrame, Vector3.new(0.4, s.Y / 2 - 0.7, -s.Z / 2 - 0.08), Vector3.new(0.35, 0.8, 0.1), a)
	put(f, base, o :: CFrame, Vector3.new(0.4, s.Y / 2 - 1.12, -s.Z / 2 - 0.08), Vector3.new(0.35, 0.08, 0.1), b)
end
BUILD.shirt = function(f, char, a, b)
	local base, o, s = torso(char)
	if not base then return end
	put(f, base, o :: CFrame, Vector3.zero, s + Vector3.new(0.08, 0.04, 0.08), a)
	for i = -2, 2 do
		put(f, base, o :: CFrame, Vector3.new(i * s.X / 5.5, s.Y / 2 - 0.3, -s.Z / 2 - 0.05), Vector3.new(0.16, 0.16, 0.03), b)
		put(f, base, o :: CFrame, Vector3.new(i * s.X / 5.5, -s.Y / 2 + 0.3, -s.Z / 2 - 0.05), Vector3.new(0.16, 0.16, 0.03), b)
	end
	put(f, base, o :: CFrame, Vector3.new(0, 0, -s.Z / 2 - 0.05), Vector3.new(0.12, s.Y * 0.6, 0.03), b)
end
BUILD.vest = function(f, char, a, b)
	local base, o, s = torso(char)
	if not base then return end
	put(f, base, o :: CFrame, Vector3.new(-s.X * 0.28, 0, 0), Vector3.new(s.X * 0.46, s.Y + 0.04, s.Z + 0.1), a)
	put(f, base, o :: CFrame, Vector3.new(s.X * 0.28, 0, 0), Vector3.new(s.X * 0.46, s.Y + 0.04, s.Z + 0.1), a)
	put(f, base, o :: CFrame, Vector3.new(-0.3, 0, -s.Z / 2 - 0.08), Vector3.new(0.12, 0.12, 0.04), b)
	put(f, base, o :: CFrame, Vector3.new(0.3, -0.35, -s.Z / 2 - 0.08), Vector3.new(0.12, 0.12, 0.04), b)
end
BUILD.armor = function(f, char, a, b)
	local base, o, s = torso(char)
	if not base then return end
	put(f, base, o :: CFrame, Vector3.zero, s + Vector3.new(0.15, 0.05, 0.15), a)
	put(f, base, o :: CFrame, Vector3.new(0, 0.25, -s.Z / 2 - 0.1), Vector3.new(s.X, 0.12, 0.05), b)
	put(f, base, o :: CFrame, Vector3.new(0, -0.25, -s.Z / 2 - 0.1), Vector3.new(s.X, 0.12, 0.05), b)
	put(f, base, o :: CFrame, Vector3.new(-s.X / 2 - 0.25, s.Y / 2 - 0.15, 0), Vector3.new(0.7, 0.35, s.Z + 0.3), a)
	put(f, base, o :: CFrame, Vector3.new(s.X / 2 + 0.25, s.Y / 2 - 0.15, 0), Vector3.new(0.7, 0.35, s.Z + 0.3), a)
end
BUILD.robe = function(f, char, a, b)
	local base, o, s = torso(char)
	if not base then return end
	put(f, base, o :: CFrame, Vector3.new(0, -s.Y * 0.55, 0), Vector3.new(s.X + 0.2, s.Y * 2.1, s.Z + 0.2), a)
	put(f, base, o :: CFrame, Vector3.new(0, -s.Y * 0.55, -s.Z / 2 - 0.12), Vector3.new(0.25, s.Y * 2.1, 0.04), b)
end
-- ПЛАЩ (від BodyBackAttachment)
local function cape(f, char, a, b, fern)
	local base, o = att(char, { "UpperTorso", "Torso" }, "BodyBackAttachment")
	if not base then return end
	put(f, base, o :: CFrame, Vector3.new(0, -1.0, 0.12), Vector3.new(2.0, 3.0, 0.12), a)
	put(f, base, o :: CFrame, Vector3.new(0, -2.45, 0.12), Vector3.new(2.0, 0.12, 0.14), b)
	if fern then
		for i = 0, 4 do
			put(f, base, o :: CFrame, Vector3.new(-0.5 + i * 0.05, 0.1 - i * 0.5, 0.2), Vector3.new(0.5, 0.08, 0.02), b)
			put(f, base, o :: CFrame, Vector3.new(0.5 - i * 0.05, 0.1 - i * 0.5, 0.2), Vector3.new(0.5, 0.08, 0.02), b)
		end
	end
end
BUILD.cape = function(f, char, a, b) cape(f, char, a, b, false) end
BUILD.fern = function(f, char, a, b) cape(f, char, a, b, true) end
-- В РУЦІ (від RightGripAttachment)
local function grip(char)
	return att(char, { "RightHand", "Right Arm" }, "RightGripAttachment")
end
BUILD.staff = function(f, char, a, b)
	local base, o = grip(char)
	if not base then return end
	put(f, base, o :: CFrame, Vector3.new(0, 0, -0.6), Vector3.new(0.25, 0.25, 5.2), a)
	local orb = put(f, base, o :: CFrame, Vector3.new(0, 0, -3.4), Vector3.new(0.7, 0.7, 0.7), b, true, Enum.PartType.Ball)
	local l = Instance.new("PointLight")
	l.Color = b
	l.Range = 10
	l.Brightness = 1.5
	l.Parent = orb
end
BUILD.lantern = function(f, char, a, b)
	local base, o = grip(char)
	if not base then return end
	put(f, base, o :: CFrame, Vector3.new(0, -0.4, 0), Vector3.new(0.12, 0.6, 0.12), a)
	put(f, base, o :: CFrame, Vector3.new(0, -0.95, 0), Vector3.new(0.6, 0.12, 0.6), a)
	local glow = put(f, base, o :: CFrame, Vector3.new(0, -1.3, 0), Vector3.new(0.45, 0.55, 0.45), b, true)
	put(f, base, o :: CFrame, Vector3.new(0, -1.65, 0), Vector3.new(0.6, 0.12, 0.6), a)
	local l = Instance.new("PointLight")
	l.Color = b
	l.Range = 14
	l.Brightness = 2
	l.Parent = glow
end
BUILD.quill = function(f, char, a, b)
	local base, o = grip(char)
	if not base then return end
	put(f, base, o :: CFrame, Vector3.new(0, 0, -0.3), Vector3.new(0.08, 0.08, 1.4), b)
	put(f, base, o :: CFrame, Vector3.new(0, 0.12, -1.3), Vector3.new(0.06, 0.45, 1.4), a)
end
BUILD.book = function(f, char, a, b)
	local base, o = grip(char)
	if not base then return end
	put(f, base, o :: CFrame, Vector3.new(0, -0.3, 0), Vector3.new(0.35, 1.2, 0.9), a)
	put(f, base, o :: CFrame, Vector3.new(0.02, -0.3, 0), Vector3.new(0.3, 1.1, 0.8), b)
end
BUILD.horn = function(f, char, a, b)
	local base, o = grip(char)
	if not base then return end
	put(f, base, o :: CFrame, Vector3.new(0, 0, -0.2), Vector3.new(0.25, 0.25, 0.7), a)
	put(f, base, o :: CFrame, Vector3.new(0, 0.15, -0.65), Vector3.new(0.4, 0.4, 0.4), a)
	put(f, base, o :: CFrame, Vector3.new(0, 0.4, -0.95), Vector3.new(0.6, 0.6, 0.3), a)
	put(f, base, o :: CFrame, Vector3.new(0, 0.4, -1.12), Vector3.new(0.4, 0.4, 0.04), b)
end
BUILD.fang = function(f, char, a, b)
	local base, o = grip(char)
	if not base then return end
	put(f, base, o :: CFrame, Vector3.new(0, 0, -0.3), Vector3.new(0.3, 0.3, 0.5), b)
	put(f, base, o :: CFrame, Vector3.new(0, 0, -0.9), Vector3.new(0.35, 0.35, 0.8), a)
	put(f, base, o :: CFrame, Vector3.new(0, 0, -1.45), Vector3.new(0.22, 0.22, 0.4), a)
end

-- КОМПАНЬЙОНИ: летять поруч із гравцем
local function pet(f, char, sh: string, a: Color3, b: Color3)
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then return end
	local body = part(f, Vector3.new(1.2, 1.2, 1.2), a)
	body.Name = "PetBody"
	body.CFrame = root.CFrame * CFrame.new(2.5, 1, 2)
	local function add(off: Vector3, size: Vector3, c: Color3, neon: boolean?)
		local p = part(f, size, c, neon)
		p.CFrame = body.CFrame * CFrame.new(off)
		local w = Instance.new("WeldConstraint")
		w.Part0 = body
		w.Part1 = p
		w.Parent = p
	end
	if sh == "owl" then
		add(Vector3.new(-0.25, 0.2, -0.62), Vector3.new(0.35, 0.35, 0.05), b, true)
		add(Vector3.new(0.25, 0.2, -0.62), Vector3.new(0.35, 0.35, 0.05), b, true)
		add(Vector3.new(0, -0.05, -0.65), Vector3.new(0.15, 0.2, 0.1), Color3.fromHex("d4573b"))
		add(Vector3.new(-0.45, 0.7, 0), Vector3.new(0.2, 0.3, 0.2), a)
		add(Vector3.new(0.45, 0.7, 0), Vector3.new(0.2, 0.3, 0.2), a)
	elseif sh == "snail" then
		body.Size = Vector3.new(1.1, 1.1, 1.1)
		add(Vector3.new(0, -0.55, -0.4), Vector3.new(0.6, 0.35, 1.6), b)
		add(Vector3.new(0, 0, 0.56), Vector3.new(0.5, 0.5, 0.05), b)
		add(Vector3.new(-0.15, 0.1, -1.15), Vector3.new(0.08, 0.5, 0.08), b)
		add(Vector3.new(0.15, 0.1, -1.15), Vector3.new(0.08, 0.5, 0.08), b)
	elseif sh == "cat" then
		body.Size = Vector3.new(1.4, 1.0, 1.0)
		add(Vector3.new(0, 0.55, -0.55), Vector3.new(0.9, 0.8, 0.8), a)
		add(Vector3.new(-0.3, 1.05, -0.55), Vector3.new(0.2, 0.25, 0.2), a)
		add(Vector3.new(0.3, 1.05, -0.55), Vector3.new(0.2, 0.25, 0.2), a)
		add(Vector3.new(-0.2, 0.6, -0.97), Vector3.new(0.15, 0.15, 0.05), b, true)
		add(Vector3.new(0.2, 0.6, -0.97), Vector3.new(0.15, 0.15, 0.05), b, true)
		add(Vector3.new(0, 0.4, 0.75), Vector3.new(0.15, 0.15, 0.9), a)
	elseif sh == "shroom" then
		body.Size = Vector3.new(0.7, 0.9, 0.7)
		body.Color = Color3.fromHex("e9dfc4")
		add(Vector3.new(0, 0.6, 0), Vector3.new(1.5, 0.5, 1.5), a)
		add(Vector3.new(-0.35, 0.88, -0.3), Vector3.new(0.25, 0.06, 0.25), b)
		add(Vector3.new(0.4, 0.88, 0.2), Vector3.new(0.2, 0.06, 0.2), b)
		add(Vector3.new(-0.15, 0.05, -0.36), Vector3.new(0.1, 0.12, 0.05), Color3.fromHex("1a1208"))
		add(Vector3.new(0.15, 0.05, -0.36), Vector3.new(0.1, 0.12, 0.05), Color3.fromHex("1a1208"))
	else -- жаба
		body.Size = Vector3.new(1.4, 0.9, 1.2)
		add(Vector3.new(-0.4, 0.55, -0.35), Vector3.new(0.35, 0.3, 0.35), b, true)
		add(Vector3.new(0.4, 0.55, -0.35), Vector3.new(0.35, 0.3, 0.35), b, true)
		add(Vector3.new(0, -0.1, -0.62), Vector3.new(0.8, 0.08, 0.05), Color3.fromHex("1a1208"))
	end
	local slot = root:FindFirstChild("MohoPetSlot") or Instance.new("Attachment")
	slot.Name = "MohoPetSlot"
	slot.Position = Vector3.new(2.6, 1.2, 1.8)
	slot.Parent = root
	local a0 = Instance.new("Attachment")
	a0.Parent = body
	local ap = Instance.new("AlignPosition")
	ap.Attachment0 = a0
	ap.Attachment1 = slot :: Attachment
	ap.Responsiveness = 18
	ap.MaxForce = 1e5
	ap.Parent = body
	local ao = Instance.new("AlignOrientation")
	ao.Attachment0 = a0
	ao.Attachment1 = slot :: Attachment
	ao.Responsiveness = 18
	ao.Parent = body
	body.Massless = false
	pcall(function()
		local plr = game:GetService("Players"):GetPlayerFromCharacter(char)
		if plr then body:SetNetworkOwner(plr) end
	end)
end

local function aura(f, char, a: Color3, b: Color3)
	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local e = Instance.new("ParticleEmitter")
	e.Name = "MohoAura"
	e.Color = ColorSequence.new(a, b)
	e.LightEmission = 0.8
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) })
	e.Lifetime = NumberRange.new(1.2, 2.2)
	e.Rate = 14
	e.Speed = NumberRange.new(0.6, 1.4)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Parent = root
	local tag = Instance.new("ObjectValue")
	tag.Name = "AuraRef"
	tag.Value = e
	tag.Parent = f
end

function Avatar.apply(player: Player, eq: { [string]: string })
	local char = player.Character
	if not char then return end
	local old = char:FindFirstChild("MohoGear")
	if old then
		local ref = old:FindFirstChild("AuraRef")
		if ref and ref:IsA("ObjectValue") and ref.Value then
			ref.Value:Destroy()
		end
		old:Destroy()
	end
	local f = Instance.new("Folder")
	f.Name = "MohoGear"
	f.Parent = char
	for _, slot in Items.SLOT_ORDER do
		local id = eq[slot]
		local it = id and Items.IT[id]
		if it then
			local a, b = hex(it.c[1]), hex(it.c[2])
			local ok, err = pcall(function()
				if it.s == "pet" then
					pet(f, char, it.sh, a, b)
				elseif it.s == "aura" then
					aura(f, char, a, b)
				elseif BUILD[it.sh] then
					BUILD[it.sh](f, char, a, b)
				end
			end)
			if not ok then
				warn("Мохомова: предмет", id, err)
			end
		end
	end
end

return Avatar
