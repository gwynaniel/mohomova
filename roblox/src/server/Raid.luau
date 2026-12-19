-- Спільний рейд у стилі GymScape: усі гравці на арені б'ють одного боса правильними відповідями.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")
local Items = require(RS.Shared.Items)
local Courses = require(RS.Shared.Courses)
local Lessons = require(script.Parent.Lessons)
local Progress = require(script.Parent.Progress)
local World = require(script.Parent.World)

local Raid = {}
local state = nil
local arena = Vector3.new(0, 0, 100)
local push: RemoteEvent

function Raid.init(arenaPos: Vector3, pushEvent: RemoteEvent)
	arena = arenaPos
	push = pushEvent
end

local function publicState()
	if not state then
		return { active = false }
	end
	local names = {}
	for plr, ps in state.players do
		table.insert(names, { name = plr.DisplayName, hits = ps.hits, hearts = ps.hearts })
	end
	return { active = true, lang = state.lang, boss = Items.BOSS[state.lang].n, hp = state.hp, max = state.max, fighters = names }
end

local function broadcast(extra: { [string]: any }?)
	if not state then return end
	local st = publicState()
	for plr in state.players do
		push:FireClient(plr, "raid", st, extra and extra[plr])
	end
	if state.bar then
		state.bar.Size = UDim2.fromScale(math.max(0, state.hp / state.max), 1)
	end
end

local function makeBar(model: Model, name: string)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(340, 70)
	bb.StudsOffset = Vector3.new(0, 16, 0)
	bb.AlwaysOnTop = true
	bb.Parent = model.PrimaryPart
	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, 0, 0.5, 0)
	t.BackgroundTransparency = 1
	t.TextColor3 = Color3.fromHex("ff9d84")
	t.FontFace = Font.new("rbxasset://fonts/families/PressStart2P.json")
	t.TextScaled = true
	t.Text = name
	t.Parent = bb
	local back = Instance.new("Frame")
	back.Position = UDim2.fromScale(0, 0.6)
	back.Size = UDim2.fromScale(1, 0.35)
	back.BackgroundColor3 = Color3.fromHex("0e1509")
	back.BorderSizePixel = 0
	back.Parent = bb
	local s = Instance.new("UIStroke")
	s.Color = Color3.fromHex("3e5a2a")
	s.Thickness = 3
	s.Parent = back
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = Color3.fromHex("d4573b")
	fill.BorderSizePixel = 0
	fill.Parent = back
	return fill
end

local function finish(win: boolean)
	if not state then return end
	local st = state
	state = nil
	for plr, ps in st.players do
		local sess = Progress.sessions[plr]
		if sess and plr.Parent then
			if win and ps.hits > 0 then
				sess.p.st.raids += 1
				Progress.dayC(sess).raids += 1
				Progress.gainXP(sess, 20)
				sess.p.acorns += 30
				Progress.rollChest(sess, 1)
				Progress.checkAch(sess)
			end
			push:FireClient(plr, "raidEnd", { win = win, hits = ps.hits, wrong = ps.wrong })
		end
	end
	if st.model then
		local m = st.model
		task.delay(win and 0.1 or 4, function()
			if win then
				for _, x in m:GetChildren() do
					if x:IsA("BasePart") then
						TweenService:Create(x, TweenInfo.new(1.2), { Transparency = 1, Size = x.Size * 0.2 }):Play()
					end
				end
				task.wait(1.3)
			end
			m:Destroy()
		end)
	end
end

-- Почати або приєднатися. Повертає помилку або nil.
function Raid.join(plr: Player, lang: string): string?
	local sess = Progress.sessions[plr]
	if not sess then return "Немає профілю" end
	if not state then
		local lessons = 0
		for _, u in Courses[lang].units do
			lessons += sess.p.done[u.id] or 0
		end
		if lessons < 3 then
			return "Щоб викликати боса, пройдіть 3 уроки цією мовою (" .. lessons .. "/3). Або приєднайтесь до чужого рейду."
		end
		local b = Items.BOSS[lang]
		local model = World.boss(lang, b.c[1], b.c[2], arena)
		local tw = TweenService:Create(model.PrimaryPart :: BasePart, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { CFrame = (model.PrimaryPart :: BasePart).CFrame * CFrame.new(0, 1.2, 0) })
		-- рух усієї моделі: приварити частини до тулуба
		for _, x in model:GetChildren() do
			if x:IsA("BasePart") and x ~= model.PrimaryPart then
				x.Anchored = false
				local w = Instance.new("WeldConstraint")
				w.Part0 = model.PrimaryPart
				w.Part1 = x
				w.Parent = x
			end
		end
		tw:Play()
		state = { lang = lang, hp = 200, max = 200, players = {}, model = model, started = os.clock() }
		state.bar = makeBar(model, b.n)
		task.delay(600, function()
			if state and state.model == model then
				finish(false)
			end
		end)
	end
	if state.players[plr] then
		return nil
	end
	state.players[plr] = { hearts = 3, combo = 0, hits = 0, wrong = 0, q = Lessons.makeRaid(state.lang, 12, sess.p), k = 1 }
	-- здоров'я росте з кількістю бійців
	local n = 0
	for _ in state.players do n += 1 end
	local newMax = 200 + (n - 1) * 120
	state.hp += newMax - state.max
	state.max = newMax
	local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		local a = math.random() * math.pi - math.pi
		root.CFrame = CFrame.lookAt(arena + Vector3.new(math.cos(a) * 18, 4, math.sin(a) * 18 - 6), arena + Vector3.new(0, 4, 6))
	end
	broadcast()
	return nil
end

function Raid.current(plr: Player)
	if not state then return nil end
	local ps = state.players[plr]
	if not ps then return nil end
	if ps.k > #ps.q then
		local sp = Progress.sessions[plr]
		ps.q = Lessons.makeRaid(state.lang, 12, sp and sp.p)
		ps.k = 1
	end
	return { ex = Lessons.public(ps.q[ps.k]), state = publicState(), hearts = ps.hearts, combo = ps.combo, lang = state.lang }
end

function Raid.answer(plr: Player, ans: string)
	if not state then return { over = true } end
	local ps = state.players[plr]
	if not ps or ps.hearts <= 0 then return { over = true } end
	local sess = Progress.sessions[plr]
	local e = ps.q[ps.k]
	local ok, note, msg = Lessons.check(e, ans, state.lang)
	ps.k += 1
	local res = { ok = ok, correct = e.a, note = note, msg = msg, why = e.why, diff = Lessons.explainFor(e, ans, state.lang, ok, note) }
	if ok then
		ps.combo += 1
		local dmg = 10 + math.min(ps.combo - 1, 5) * 2
		ps.hits += 1
		state.hp -= dmg
		res.dmg = dmg
		if sess then
			local sk = Items.TYPE_SK[e.t]
			sess.p.st.correct += 1
			Progress.dayC(sess).correct[sk] += 1
			Progress.skillXP(sess, sk, 15)
			Progress.gainXP(sess, 1)
			sess.p.acorns += 1
		end
		-- спалах на босі
		if state.model and state.model.PrimaryPart then
			local hl = Instance.new("Highlight")
			hl.FillColor = Color3.fromHex("ecd062")
			hl.FillTransparency = 0.4
			hl.Parent = state.model
			task.delay(0.25, function() hl:Destroy() end)
		end
	else
		ps.combo = 0
		ps.hearts -= 1
		ps.wrong += 1
		local char = plr.Character
		if char then
			local ff = Instance.new("Highlight")
			ff.FillColor = Color3.fromHex("d4573b")
			ff.Parent = char
			task.delay(0.4, function() ff:Destroy() end)
		end
	end
	res.hearts = ps.hearts
	res.combo = ps.combo
	if state.hp <= 0 then
		res.win = true
		broadcast()
		finish(true)
		return res
	end
	local alive = false
	for _, x in state.players do
		if x.hearts > 0 then alive = true end
	end
	broadcast()
	if not alive then
		res.lose = true
		finish(false)
	end
	return res
end

function Raid.leave(plr: Player)
	if state and state.players[plr] then
		state.players[plr] = nil
		if next(state.players) == nil then
			finish(false)
		else
			broadcast()
		end
	end
end

function Raid.status()
	return publicState()
end

Players.PlayerRemoving:Connect(Raid.leave)

return Raid
