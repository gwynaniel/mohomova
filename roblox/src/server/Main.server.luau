-- Головний серверний скрипт Мохомови.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Items = require(RS.Shared.Items)
local Courses = require(RS.Shared.Courses)
local Progress = require(script.Parent.Progress)
local Lessons = require(script.Parent.Lessons)
local Avatar = require(script.Parent.Avatar)
local World = require(script.Parent.World)
local Raid = require(script.Parent.Raid)
local Tutor = require(script.Parent.Tutor)

local remotes = Instance.new("Folder")
remotes.Name = "MohoRemotes"
local Api = Instance.new("RemoteFunction")
Api.Name = "Api"
Api.Parent = remotes
local Push = Instance.new("RemoteEvent")
Push.Name = "Push"
Push.Parent = remotes
remotes.Parent = RS

local world = World.build()
Raid.init(world.arena, Push)

-- Підказки у світі відкривають потрібні вікна в інтерфейсі.
for _, pr in world.prompts do
	pr.Triggered:Connect(function(plr)
		Push:FireClient(plr, "open", pr:GetAttribute("MohoKey"))
	end)
end

local function applyGear(plr: Player)
	local sess = Progress.sessions[plr]
	if sess then
		Avatar.apply(plr, sess.p.eq)
		sess.gearChanged = false
	end
end

Players.PlayerAdded:Connect(function(plr)
	local sess = Progress.load(plr)
	sess.uid = tostring(plr.UserId)
	plr.CharacterAdded:Connect(function(char)
		char:WaitForChild("HumanoidRootPart", 10)
		char:WaitForChild("Head", 10)
		task.wait(0.5)
		applyGear(plr)
	end)
	if plr.Character then
		task.defer(applyGear, plr)
	end
end)

Players.PlayerRemoving:Connect(function(plr)
	Progress.save(plr)
	Progress.sessions[plr] = nil
end)

game:BindToClose(function()
	for plr in Progress.sessions do
		Progress.save(plr)
	end
end)

task.spawn(function()
	while true do
		task.wait(90)
		for plr, sess in Progress.sessions do
			if sess.dirty then
				Progress.save(plr)
			end
		end
	end
end)

-- ---------- уроки ----------
local function addMiss(sess, lang: string, e)
	local c = table.clone(e)
	c._again = nil
	local m = sess.p.miss[lang] or {}
	sess.p.miss[lang] = m
	for _, x in m do
		if x.t == c.t and x.a == c.a and x.q == c.q then
			return
		end
	end
	table.insert(m, c)
	while #m > 30 do
		table.remove(m, 1)
	end
end

local function dropMiss(sess, lang: string, e)
	local m = sess.p.miss[lang]
	if not m then return end
	for i = #m, 1, -1 do
		if m[i].t == e.t and m[i].a == e.a and m[i].q == e.q then
			table.remove(m, i)
		end
	end
end

local function finishLesson(sess)
	local ls = sess.lesson
	sess.lesson = nil
	local p = sess.p
	local total = ls.right + ls.wrong
	local acc = total > 0 and math.floor(ls.right / total * 100 + 0.5) or 100
	local gain = 10 + (ls.wrong == 0 and 5 or 0)
	Progress.gainXP(sess, gain)
	p.acorns += 10
	local d = Progress.dayC(sess)
	if ls.mode == "lesson" then
		local id = Courses[ls.lang].units[ls.unit].id
		p.done[id] = (p.done[id] or 0) + 1
		p.st.lessons += 1
		d.lessons += 1
		Progress.wk(sess).lessons += 1
		p.used[ls.lang] = true
		if ls.wrong == 0 then
			p.st.perfect += 1
			d.perfect += 1
		end
	end
	Progress.checkAch(sess)
	return { finished = true, gain = gain, acc = acc, streak = p.streak, mode = ls.mode, unit = ls.unit, lang = ls.lang }
end

-- ---------- API ----------
local busy = {} :: { [Player]: boolean }
local A = {}

function A.init(plr, sess, d)
	sess.tz = math.clamp(tonumber(d.tz) or 0, -720, 840)
	Progress.checkStreak(sess)
	Progress.genQuests(sess)
	return { courses = true }
end

function A.setLang(plr, sess, d)
	if Courses[d.lang] then
		sess.p.lang = d.lang
	end
end

function A.setGoal(plr, sess, d)
	local n = tonumber(d.n)
	if n and table.find({ 10, 20, 30, 50 }, n) then
		sess.p.goal = n
	end
end

function A.startLesson(plr, sess, d)
	local lang = Courses[d.lang] and d.lang or sess.p.lang
	if d.review then
		local m = sess.p.miss[lang] or {}
		if #m == 0 then return { err = "Помилок для повторення немає." } end
		local q = {}
		for i = math.max(1, #m - 11), #m do
			table.insert(q, table.clone(m[i]))
		end
		sess.lesson = { lang = lang, unit = 0, mode = "review", q = Lessons.shuf(q), k = 1, right = 0, wrong = 0, answered = false }
	else
		local unit = math.clamp(tonumber(d.unit) or 1, 1, #Courses[lang].units)
		sess.lesson = { lang = lang, unit = unit, mode = "lesson", q = Lessons.make(lang, unit), k = 1, right = 0, wrong = 0, answered = false }
	end
	local ls = sess.lesson
	return { ex = Lessons.public(ls.q[1]), k = 1, n = #ls.q, lang = lang }
end

function A.answer(plr, sess, d)
	local ls = sess.lesson
	if not ls or ls.answered then return { err = "Немає завдання" } end
	local e = ls.q[ls.k]
	local ok, note, msg = Lessons.check(e, tostring(d.ans or ""):sub(1, 400), ls.lang)
	ls.answered = true
	local p = sess.p
	if ok then
		ls.right += 1
		local sk = Items.TYPE_SK[e.t]
		p.st.correct += 1
		Progress.dayC(sess).correct[sk] += 1
		p.acorns += 1
		Progress.gainXP(sess, 1)
		Progress.skillXP(sess, sk, 10)
		if ls.mode == "review" then dropMiss(sess, ls.lang, e) end
	else
		ls.wrong += 1
		addMiss(sess, ls.lang, e)
		if not e._again then
			local c = table.clone(e)
			c._again = true
			table.insert(ls.q, c)
		end
	end
	local diff = Lessons.explainFor(e, tostring(d.ans or ""), ls.lang, ok, note)
	return { ok = ok, correct = e.a, note = note, msg = msg, diff = diff, why = (not ok and e.t == "fill") and e.why or nil, uk = e.t == "listen_type" and e.uk or nil }
end

function A.skip(plr, sess, d)
	local ls = sess.lesson
	if ls then ls.answered = true end
end

function A.next(plr, sess, d)
	local ls = sess.lesson
	if not ls then return { err = "Урок не розпочато" } end
	if not ls.answered then return { err = "Спершу дайте відповідь" } end
	ls.k += 1
	ls.answered = false
	if ls.k > #ls.q then
		return finishLesson(sess)
	end
	return { ex = Lessons.public(ls.q[ls.k]), k = ls.k, n = #ls.q, lang = ls.lang }
end

function A.quit(plr, sess, d)
	sess.lesson = nil
end

function A.claim(plr, sess, d)
	local q = sess.p.q and sess.p.q.list[tonumber(d.i) or 0]
	if not q or q.claimed or Progress.qprog(sess, q) < q.n then return { err = "Ще не виконано" } end
	q.claimed = true
	sess.p.st.quests = (sess.p.st.quests or 0) + 1
	sess.p.acorns += q.ac
	Progress.skillXP(sess, q.sk, q.sxp)
	Progress.reward(sess, "Контракт виконано", "+" .. q.ac .. " жолудів · +" .. q.sxp .. " XP " .. Items.SK[q.sk])
	local all = true
	for _, x in sess.p.q.list do
		if not x.claimed then all = false end
	end
	if all and not sess.p.q.bonus then
		sess.p.q.bonus = true
		Progress.rollChest(sess, 0)
	end
	Progress.checkAch(sess)
end

function A.reroll(plr, sess, d)
	if sess.p.q.rerolled or sess.p.acorns < 10 then return { err = "Не можна" } end
	sess.p.acorns -= 10
	Progress.genQuests(sess, true)
end

function A.claimWeek(plr, sess, d)
	local w = Progress.wk(sess)
	if w.lessons < 10 or w.claimed then return { err = "Ще не виконано" } end
	w.claimed = true
	sess.p.st.weeks = (sess.p.st.weeks or 0) + 1
	Progress.rollChest(sess, 1)
	Progress.checkAch(sess)
end

function A.buy(plr, sess, d)
	local id = tostring(d.id)
	local it = Items.IT[id]
	if not it or not it.price or not table.find(Items.SHOP, id) then return { err = "Немає такого товару" } end
	local p = sess.p
	if p.acorns < it.price then return { err = "Не вистачає жолудів" } end
	if it.s == "use" then
		if p.freezes >= 2 then return { err = "Вже є 2 заморозки" } end
		p.acorns -= it.price
		p.freezes += 1
		Progress.reward(sess, "Куплено", it.n .. " · " .. p.freezes .. "/2", id)
	else
		if table.find(p.inv, id) then return { err = "Вже є" } end
		p.acorns -= it.price
		Progress.giveItem(sess, id)
	end
end

function A.equip(plr, sess, d)
	local id = tostring(d.id)
	local it = Items.IT[id]
	if not it or not table.find(sess.p.inv, id) then return { err = "Немає предмета" } end
	if sess.p.eq[it.s] == id then
		sess.p.eq[it.s] = nil
	else
		sess.p.eq[it.s] = id
	end
	sess.gearChanged = true
end

function A.raidJoin(plr, sess, d)
	local lang = Courses[d.lang] and d.lang or sess.p.lang
	local err = Raid.join(plr, lang)
	if err then return { err = err } end
	return Raid.current(plr)
end

function A.raidCurrent(plr, sess, d)
	return Raid.current(plr) or { over = true }
end

function A.raidAnswer(plr, sess, d)
	return Raid.answer(plr, tostring(d.ans or ""):sub(1, 400))
end

function A.raidLeave(plr, sess, d)
	Raid.leave(plr)
end

function A.raidStatus(plr, sess, d)
	return Raid.status()
end

function A.tutorStart(plr, sess, d)
	local lang = Courses[d.lang] and d.lang or sess.p.lang
	return Tutor.start(plr, lang, tostring(d.key or "s:day"), tostring(d.level or "A1"))
end

function A.tutorSay(plr, sess, d)
	return Tutor.say(plr, tostring(d.text or ""))
end

function A.tutorSummary(plr, sess, d)
	return Tutor.summary(plr)
end

function A.writeReview(plr, sess, d)
	local lang = Courses[d.lang] and d.lang or sess.p.lang
	return Tutor.review(plr, lang, tonumber(d.unit) or 1, tostring(d.level or "A1"), tostring(d.text or ""))
end

function A.profile(plr, sess, d) end

local LV = { A1 = 1, A2 = 2, B1 = 3, B2 = 4, C1 = 5, C2 = 6 }
function A.setStart(plr, sess, d)
	if Courses[d.lang] and LV[d.lvl] then
		sess.p.start[d.lang] = d.lvl
	end
end

function A.setAv(plr, sess, d)
	local a = type(d.av) == "table" and d.av or {}
	local function n(v, max) v = tonumber(v) or 0; return math.clamp(math.floor(v), 0, max) end
	local name = tostring(a.name or ""):sub(1, 40)
	local ok, filtered = pcall(function()
		return game:GetService("TextService"):FilterStringAsync(name, plr.UserId):GetNonChatStringForBroadcastAsync()
	end)
	sess.p.av = {
		name = ok and filtered or "Мандрівник", sex = a.sex == "m" and "m" or "f",
		skin = n(a.skin, 4), hair = n(a.hair, 2), hairCol = n(a.hairCol, 5), eyes = n(a.eyes, 5), outfit = n(a.outfit, 2), top = n(a.top, 5),
	}
end

function A.setIdle(plr, sess, d)
	if table.find(sess.p.idles or {}, d.id) then
		sess.p.idle = d.id
	end
end

Api.OnServerInvoke = function(plr: Player, action: string, d: any)
	local sess = Progress.sessions[plr]
	if not sess then
		for _ = 1, 50 do
			task.wait(0.1)
			sess = Progress.sessions[plr]
			if sess then break end
		end
		if not sess then return { err = "Профіль ще завантажується" } end
	end
	local fn = A[action]
	if type(fn) ~= "function" then return { err = "Невідома дія" } end
	local isAI = action:sub(1, 5) == "tutor" or action == "writeReview"
	if isAI then
		if busy[plr] then
			return { err = "Зачекайте на відповідь учителя" }
		end
		busy[plr] = true
	end
	local ok, res = pcall(fn, plr, sess, type(d) == "table" and d or {})
	if isAI then
		busy[plr] = nil
	end
	if not ok then
		warn("Мохомова API", action, res)
		res = { err = "Помилка сервера" }
	end
	res = res or {}
	if sess.gearChanged then
		task.defer(applyGear, plr)
	end
	sess.dirty = true
	res.profile = Progress.snapshot(sess)
	res.rewards = sess.rewards
	sess.rewards = {}
	return res
end

-- Нагороди, що з'явились поза запитами (рейд завершився): надіслати окремо.
task.spawn(function()
	while true do
		task.wait(1)
		for plr, sess in Progress.sessions do
			if #sess.rewards > 0 and plr.Parent then
				Push:FireClient(plr, "profile", Progress.snapshot(sess), sess.rewards)
				sess.rewards = {}
				if sess.gearChanged then
					applyGear(plr)
				end
			end
		end
	end
end)
