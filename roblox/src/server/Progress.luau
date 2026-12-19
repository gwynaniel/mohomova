-- Прогрес гравця: збереження, стрік, навички, квести, ачівки, предмети.
local DataStoreService = game:GetService("DataStoreService")
local RS = game:GetService("ReplicatedStorage")
local Items = require(RS.Shared.Items)
local Courses = require(RS.Shared.Courses)

local Progress = {}
Progress.sessions = {} :: { [Player]: any }

local store
pcall(function()
	store = DataStoreService:GetDataStore("Mohomova_v1")
end)

local function default()
	return {
		lang = "en", xp = 0, skills = { lex = 0, aud = 0, gram = 0, wri = 0, spk = 0 }, acorns = 0, goal = 20,
		days = {}, met = {}, frozen = {}, streak = 0, best = 0, freezes = 0, lastGoal = "",
		done = {}, miss = {}, used = {},
		st = { lessons = 0, correct = 0, ai = 0, perfect = 0, raids = 0, bestWrite = 0, talks = 0, quests = 0, weeks = 0 },
		ach = {}, inv = {}, eq = {}, q = nil, wk = nil, day = nil,
		start = {}, av = nil, idle = "breathe", idles = { "breathe" },
	}
end

local function merge(base, saved)
	for k, v in saved do
		if type(v) == "table" and type(base[k]) == "table" and next(base[k]) ~= nil and #base[k] == 0 then
			merge(base[k], v)
		else
			base[k] = v
		end
	end
	return base
end

-- ---------- дати (за часовим поясом гравця) ----------
local function dateKey(sess, offsetDays: number?): string
	local t = os.time() + (sess.tz or 0) * 60 + (offsetDays or 0) * 86400
	return os.date("!%Y-%m-%d", t) :: string
end
Progress.today = function(sess)
	return dateKey(sess)
end
local function keyToTime(k: string): number
	local y, m, d = k:match("(%d+)-(%d+)-(%d+)")
	return os.time({ year = tonumber(y) :: number, month = tonumber(m) :: number, day = tonumber(d) :: number, hour = 12 })
end
local function dayDiff(a: string, b: string): number
	return math.floor((keyToTime(b) - keyToTime(a)) / 86400 + 0.5)
end
local function addDays(k: string, n: number): string
	return os.date("%Y-%m-%d", keyToTime(k) + n * 86400) :: string
end
Progress.addDays = addDays

-- ---------- сесії ----------
function Progress.load(player: Player)
	local data
	if store then
		local ok, res = pcall(function()
			return store:GetAsync("u_" .. player.UserId)
		end)
		if ok and type(res) == "table" then
			data = res
		end
	end
	local sess = { p = merge(default(), data or {}), rewards = {}, dirty = false, tz = 0, lesson = nil }
	Progress.sessions[player] = sess
	return sess
end

function Progress.save(player: Player)
	local sess = Progress.sessions[player]
	if not sess or not store then
		return
	end
	pcall(function()
		store:SetAsync("u_" .. player.UserId, sess.p)
	end)
	sess.dirty = false
end

function Progress.reward(sess, title: string, text: string, item: string?, kind: string?)
	table.insert(sess.rewards, { title = title, text = text, item = item, kind = kind })
end

function Progress.dayC(sess)
	local p = sess.p
	local t = dateKey(sess)
	if not p.day or p.day.date ~= t then
		p.day = { date = t, correct = { lex = 0, aud = 0, gram = 0, wri = 0, spk = 0 }, lessons = 0, perfect = 0, ai = 0, raids = 0, xp = 0, talks = 0 }
	end
	return p.day
end

function Progress.checkStreak(sess)
	local p = sess.p
	if p.lastGoal == "" then
		return
	end
	local t = dateKey(sess)
	local gap = dayDiff(p.lastGoal, t)
	if gap <= 1 then
		return
	end
	local miss = gap - 1
	if p.freezes >= miss then
		p.freezes -= miss
		for i = 1, miss do
			p.frozen[addDays(p.lastGoal, i)] = true
		end
		p.lastGoal = addDays(t, -1)
		Progress.reward(sess, "Стрік врятовано", "Мохова заморозка вберегла ваш стрік: " .. p.streak .. " дн.")
	else
		if p.streak >= 3 then
			Progress.reward(sess, "Стрік згас", "Серія з " .. p.streak .. " днів закінчилась. Почніть нову сьогодні!")
		end
		p.streak = 0
		p.lastGoal = ""
	end
end

function Progress.gainXP(sess, n: number)
	local p = sess.p
	local t = dateKey(sess)
	p.xp += n
	p.days[t] = (p.days[t] or 0) + n
	Progress.dayC(sess).xp += n
	if p.days[t] >= p.goal and p.lastGoal ~= t then
		p.streak = (p.lastGoal == addDays(t, -1)) and p.streak + 1 or 1
		p.lastGoal = t
		p.met[t] = true
		p.best = math.max(p.best, p.streak)
		p.acorns += 5
		Progress.reward(sess, "Денну ціль виконано!", "Стрік: " .. p.streak .. " дн. +5 жолудів", nil, "flame")
	end
	-- прибрати старі дні
	local old = addDays(t, -60)
	for k in p.days do
		if k < old then
			p.days[k] = nil
			p.met[k] = nil
			p.frozen[k] = nil
		end
	end
	sess.dirty = true
end

function Progress.giveItem(sess, id: string)
	local p = sess.p
	if table.find(p.inv, id) then
		return
	end
	table.insert(p.inv, id)
	local it = Items.IT[id]
	if not p.eq[it.s] then
		p.eq[it.s] = id
		sess.gearChanged = true
	end
	Progress.reward(sess, "Новий предмет!", it.n .. " · " .. Items.RAR[it.r + 1], id)
end

function Progress.skillXP(sess, sk: string, n: number)
	local p = sess.p
	local b = Items.lvl(p.skills[sk])
	p.skills[sk] += n
	local a = Items.lvl(p.skills[sk])
	if a > b then
		p.acorns += 10 * a
		Progress.reward(sess, "Новий рівень!", Items.SK[sk] .. ": рівень " .. a .. ". +" .. (10 * a) .. " жолудів")
		for _, u in Items.LVLIT do
			if u.sk == sk and u.l <= a then
				Progress.giveItem(sess, u.id)
			end
		end
	end
	sess.dirty = true
end

function Progress.rollChest(sess, tier: number)
	local p = sess.p
	local ac = math.random(20, 50) + tier * 30
	p.acorns += ac
	local pool = {}
	for _, id in Items.RAID do
		if not table.find(p.inv, id) and Items.IT[id].r <= 1 + tier then
			table.insert(pool, id)
		end
	end
	Progress.reward(sess, tier > 0 and "Велика скриня!" or "Скриня", "+" .. ac .. " жолудів", nil, "chest")
	if #pool > 0 and math.random() < 0.35 + tier * 0.3 then
		Progress.giveItem(sess, pool[math.random(1, #pool)])
	end
end

local function langDone(p, k: string): boolean
	for _, u in Courses[k].units do
		if (p.done[u.id] or 0) <= 0 then
			return false
		end
	end
	return true
end

local TESTS = {
	first = function(p) return p.st.lessons >= 1 end,
	s3 = function(p) return p.best >= 3 end,
	s7 = function(p) return p.best >= 7 end,
	s30 = function(p) return p.best >= 30 end,
	l10 = function(p) return p.st.lessons >= 10 end,
	perf = function(p) return p.st.perfect >= 1 end,
	poly = function(p)
		for _, k in Courses.ORDER do
			if not p.used[k] then return false end
		end
		return true
	end,
	en = function(p) return langDone(p, "en") end,
	ro = function(p) return langDone(p, "ro") end,
	sj = function(p) return langDone(p, "sj") end,
	tlh = function(p) return langDone(p, "tlh") end,
	ai20 = function(p) return p.st.ai >= 20 end,
	talk5 = function(p) return p.st.talks >= 5 end,
	writer = function(p) return p.st.bestWrite >= 9 end,
	raid = function(p) return p.st.raids >= 1 end,
	tl25 = function(p) return Items.totalLvl(p.skills) >= 25 end,
	c100 = function(p) return p.st.correct >= 100 end,
	q10 = function(p) return (p.st.quests or 0) >= 10 end,
}

local IDLE_T = {
	breathe = function() return true end,
	wave = function(p) return Items.totalLvl(p.skills) >= 10 end,
	read = function(p) return (p.st.quests or 0) >= 5 end,
	hop = function(p) return Items.totalLvl(p.skills) >= 20 end,
	dance = function(p) return (p.st.quests or 0) >= 15 end,
	sleep = function(p) return (p.st.weeks or 0) >= 1 end,
	magic = function(p) return (p.st.raids or 0) >= 1 end,
	float = function(p) return Items.totalLvl(p.skills) >= 30 end,
}
function Progress.checkIdles(sess)
	local p = sess.p
	p.idles = p.idles or { "breathe" }
	for _, i in Items.IDLES do
		if not table.find(p.idles, i.id) and IDLE_T[i.id](p) then
			table.insert(p.idles, i.id)
			Progress.reward(sess, "Нова idle-анімація!", i.n .. " — оберіть її в профілі", nil, "idle")
		end
	end
end

function Progress.checkAch(sess)
	local p = sess.p
	Progress.checkIdles(sess)
	for _, a in Items.ACH do
		if not p.ach[a.id] and TESTS[a.id](p) then
			p.ach[a.id] = dateKey(sess)
			local bonus = 25 + (a.ac or 0)
			p.acorns += bonus
			Progress.reward(sess, "Ачівка: " .. a.n, a.d .. " · +" .. bonus .. " жолудів", nil, "ach")
			if a.it then
				Progress.giveItem(sess, a.it)
			end
		end
	end
end

-- ---------- квести в стилі GymScape ----------
local function hash(s: string): number
	local h = 7
	for i = 1, #s do
		h = (h * 31 + s:byte(i)) % 2147483647
	end
	return h
end

function Progress.genQuests(sess, force: boolean?)
	local p = sess.p
	local t = dateKey(sess)
	if p.q and p.q.date == t and not force then
		return
	end
	local r = Random.new(hash(t .. (force and tostring(os.clock()) or "") .. sess.uid))
	local sks = Items.SK_ORDER
	local pool = {
		function()
			local sk = sks[r:NextInteger(1, #sks)]
			local n = r:NextInteger(8, 15)
			return { t = "skill", sk = sk, n = n, tx = "Правильно виконайте " .. n .. " вправ · " .. Items.SK[sk] }
		end,
		function() return { t = "lessons", n = 2, tx = "Пройдіть 2 уроки" } end,
		function() return { t = "perfect", n = 1, tx = "Пройдіть урок без жодної помилки" } end,
		function() return { t = "xp", n = 40, tx = "Здобудьте 40 XP за день" } end,
		function() return { t = "raids", n = 1, tx = "Переможіть боса в рейді" } end,
		function() return { t = "talks", n = 1, tx = "Завершіть розмову з ШІ-вчителем", sk = "spk" } end,
		function() return { t = "ai", n = 6, tx = "Обміняйтеся 6 репліками з ШІ-вчителем", sk = "spk" } end,
	}
	local list, used = {}, {}
	local guard = 0
	while #list < 3 and guard < 60 do
		guard += 1
		local q = pool[r:NextInteger(1, #pool)]()
		if not used[q.t] then
			used[q.t] = true
			q.sk = q.sk or sks[r:NextInteger(1, #sks)]
			q.ac = r:NextInteger(15, 40)
			q.sxp = r:NextInteger(60, 120)
			q.claimed = false
			table.insert(list, q)
		end
	end
	if force and p.q then
		local i = 1
		for k, old in p.q.list do
			if not old.claimed then
				p.q.list[k] = list[i]
				i += 1
			end
		end
		p.q.rerolled = true
	else
		p.q = { date = t, list = list, rerolled = false, bonus = false }
	end
	sess.dirty = true
end

function Progress.qprog(sess, q): number
	local d = Progress.dayC(sess)
	local v = q.t == "skill" and d.correct[q.sk] or d[q.t] or 0
	return math.min(q.n, v)
end

function Progress.weekKey(sess): string
	local t = dateKey(sess)
	local wd = tonumber(os.date("!%w", keyToTime(t))) :: number -- 0 = неділя
	return addDays(t, -((wd + 6) % 7))
end

function Progress.wk(sess)
	local p = sess.p
	local k = Progress.weekKey(sess)
	if not p.wk or p.wk.key ~= k then
		p.wk = { key = k, lessons = 0, claimed = false }
	end
	return p.wk
end

-- Знімок для клієнта: профіль + обчислені поля.
function Progress.snapshot(sess)
	local p = sess.p
	Progress.genQuests(sess)
	local qs = {}
	for i, q in p.q.list do
		qs[i] = { tx = q.tx, n = q.n, prog = Progress.qprog(sess, q), ac = q.ac, sxp = q.sxp, sk = q.sk, claimed = q.claimed }
	end
	local week = {}
	local t = dateKey(sess)
	for i = -6, 0 do
		local k = addDays(t, i)
		local wd = tonumber(os.date("!%w", keyToTime(k))) :: number
		table.insert(week, { k = k, wd = wd, met = p.met[k] == true, frz = p.frozen[k] == true, today = i == 0 })
	end
	local missCount = {}
	for k, list in p.miss do
		missCount[k] = #list
	end
	return {
		lang = p.lang, xp = p.xp, skills = p.skills, acorns = p.acorns, goal = p.goal, todayXp = p.days[t] or 0,
		streak = p.streak, best = p.best, freezes = p.freezes, doneToday = p.lastGoal == t, week = week,
		done = p.done, used = p.used, st = p.st, ach = p.ach, inv = p.inv, eq = p.eq,
		quests = qs, rerolled = p.q.rerolled, bonus = p.q.bonus, wk = Progress.wk(sess), miss = missCount,
		start = p.start, av = p.av, idle = p.idle, idles = p.idles,
	}
end

return Progress
