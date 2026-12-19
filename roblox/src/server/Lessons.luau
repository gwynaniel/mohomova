-- Рушій уроків: генерує вправи й перевіряє відповіді на сервері.
local RS = game:GetService("ReplicatedStorage")
local Courses = require(RS.Shared.Courses)

local Lessons = {}
local rng = Random.new()

local function shuf<T>(a: { T }): { T }
	local b = table.clone(a)
	for i = #b, 2, -1 do
		local j = rng:NextInteger(1, i)
		b[i], b[j] = b[j], b[i]
	end
	return b
end

local function pick<T>(a: { T }, n: number): { T }
	local s = shuf(a)
	local out = {}
	for i = 1, math.min(n, #s) do
		out[i] = s[i]
	end
	return out
end

local function without<T>(a: { T }, x: T): { T }
	local out = {}
	for _, v in a do
		if v ~= x then
			table.insert(out, v)
		end
	end
	return out
end

local function col(list: { any }, i: number): { string }
	local out = {}
	for _, v in list do
		table.insert(out, v[i])
	end
	return out
end

Lessons.shuf = shuf
Lessons.pick = pick

-- ---------- нормалізація й порівняння ----------
local PUNCT = "[%.,!%?;:\"]"

-- Уніфікує апострофи й прибирає багатобайтову пунктуацію (шаблони Lua працюють з байтами).
local function apo(s: string): string
	for _, pair in { { "’", "'" }, { "‘", "'" }, { "`", "'" }, { "´", "'" }, { "«", " " }, { "»", " " }, { "“", " " }, { "”", " " }, { "—", " " } } do
		s = s:gsub(pair[1], pair[2])
	end
	return s
end

function Lessons.toks(s: string): { string }
	local out = {}
	for w in apo(s):gsub(PUNCT, " "):gmatch("%S+") do
		table.insert(out, w)
	end
	return out
end

local function lower(s: string): string
	if s == "" then
		return ""
	end
	return utf8.char(table.unpack((function()
		local cps = {}
		for _, c in utf8.codes(s) do
			-- латиниця і кирилиця
			if c >= 65 and c <= 90 then
				c += 32
			elseif c >= 0x410 and c <= 0x42F then
				c += 32
			elseif c >= 0x400 and c <= 0x40F then
				c += 80
			elseif c >= 0xC0 and c <= 0xDE and c ~= 0xD7 then
				c += 32
			end
			table.insert(cps, c)
		end
		return cps
	end)()))
end

-- Прибирає діакритику (румунська, синдарин) для м'якого порівняння.
local FOLD = {
	["ă"] = "a", ["â"] = "a", ["á"] = "a", ["à"] = "a", ["î"] = "i", ["í"] = "i", ["ș"] = "s", ["ş"] = "s",
	["ț"] = "t", ["ţ"] = "t", ["ê"] = "e", ["é"] = "e", ["ô"] = "o", ["ó"] = "o", ["û"] = "u", ["ú"] = "u",
	["Ă"] = "a", ["Â"] = "a", ["Î"] = "i", ["Ș"] = "s", ["Ş"] = "s", ["Ț"] = "t", ["Ţ"] = "t",
}
local function fold(s: string): string
	local out = {}
	for _, c in utf8.codes(s) do
		local ch = utf8.char(c)
		table.insert(out, FOLD[ch] or ch)
	end
	return lower(table.concat(out))
end

local function norm(s: string, loose: boolean): string
	s = apo(s):gsub(PUNCT, " "):gsub("%s+", " ")
	s = s:match("^%s*(.-)%s*$") or s
	return loose and lower(s) or s
end

local EN_EXP = {
	{ "i'm", "i am" }, { "you're", "you are" }, { "we're", "we are" }, { "they're", "they are" },
	{ "he's", "he is" }, { "she's", "she is" }, { "it's", "it is" }, { "what's", "what is" }, { "where's", "where is" },
	{ "don't", "do not" }, { "doesn't", "does not" }, { "i'd", "i would" }, { "we'd", "we would" },
	{ "can't", "cannot" }, { "isn't", "is not" }, { "aren't", "are not" },
}
local function expandEn(s: string): string
	s = " " .. s .. " "
	for _, p in EN_EXP do
		s = s:gsub(" " .. p[1]:gsub("'", "%%'") .. " ", " " .. p[2] .. " ")
	end
	return s
end

function Lessons.compare(given: string, want: string, lang: string): (boolean, string?)
	local L = Courses[lang]
	local g, w = norm(given, L.loose), norm(want, L.loose)
	if g == w then
		return true
	end
	if lang == "en" and expandEn(g) == expandEn(w) then
		return true
	end
	if not L.loose and lower(g) == lower(w) then
		return true, "Увага: у клінгонській регістр літер — частина слова. Правильно: " .. want
	end
	if L.loose and fold(g) == fold(w) then
		return true, "Правильно, але перевірте діакритику: " .. want
	end
	return false
end

function Lessons.sim(a: string, b: string): number
	a = fold(apo(a):gsub(PUNCT, ""):gsub("%s+", ""))
	b = fold(apo(b):gsub(PUNCT, ""):gsub("%s+", ""))
	local A, B = {}, {}
	for _, c in utf8.codes(a) do
		table.insert(A, c)
	end
	for _, c in utf8.codes(b) do
		table.insert(B, c)
	end
	if #A == 0 or #B == 0 then
		return 0
	end
	local prev = {}
	for j = 0, #B do
		prev[j] = j
	end
	for i = 1, #A do
		local cur = { [0] = i }
		for j = 1, #B do
			cur[j] = math.min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + (A[i] == B[j] and 0 or 1))
		end
		prev = cur
	end
	return 1 - prev[#B] / math.max(#A, #B)
end

-- ---------- генерація ----------
function Lessons.make(lang: string, unitIdx: number, opts: { noMatch: boolean? }?): { any }
	local L = Courses[lang]
	local u = L.units[unitIdx]
	local V, T, G = u.vocab, u.sents, u.gram
	local allT = {}
	for _, x in L.units do
		for _, s in x.sents do
			table.insert(allT, s)
		end
	end
	local ex = {}
	for _, v in pick(V, 2) do
		table.insert(ex, { t = "pick", q = v[1], say = true, a = v[2], opts = shuf({ v[2], table.unpack(col(pick(without(V, v), 3), 2)) }) })
	end
	for _, v in pick(V, 1) do
		table.insert(ex, { t = "pick", q = v[2], a = v[1], opts = shuf({ v[1], table.unpack(col(pick(without(V, v), 3), 1)) }) })
	end
	if not (opts and opts.noMatch) then
		table.insert(ex, { t = "match", pairs = pick(V, 5) })
	end
	if L.voice then
		for _, s in pick(T, 1) do
			table.insert(ex, { t = "listen_pick", audio = s[1], a = s[1], opts = shuf({ s[1], table.unpack(col(pick(without(allT, s), 3), 1)) }) })
		end
		for _, v in pick(V, 1) do
			table.insert(ex, { t = "listen_pick", audio = v[1], a = v[1], opts = shuf({ v[1], table.unpack(col(pick(without(V, v), 3), 1)) }) })
		end
		for _, s in pick(T, 1) do
			table.insert(ex, { t = "listen_type", audio = s[1], a = s[1], uk = s[2] })
		end
	end
	local function extraTiles(want: { string }, idx: number, exclude: any): { string }
		local seen, pool = {}, {}
		for _, w in want do
			seen[lower(w)] = true
		end
		for _, x in allT do
			if x ~= exclude then
				for _, w in Lessons.toks(x[idx]) do
					if not seen[lower(w)] then
						seen[lower(w)] = true
						table.insert(pool, w)
					end
				end
			end
		end
		return pick(pool, 3)
	end
	for _, s in pick(T, 2) do
		local want = Lessons.toks(s[1])
		local tiles = table.clone(want)
		for _, w in extraTiles(want, 1, s) do
			table.insert(tiles, w)
		end
		table.insert(ex, { t = "build", q = s[2], a = s[1], tiles = shuf(tiles) })
	end
	for _, s in pick(T, 1) do
		local want = Lessons.toks(s[2])
		local tiles = table.clone(want)
		for _, w in extraTiles(want, 2, s) do
			table.insert(tiles, w)
		end
		table.insert(ex, { t = "build_uk", q = s[1], a = s[2], tiles = shuf(tiles), say = true })
	end
	for _, g in pick(G, 3) do
		table.insert(ex, { t = "fill", q = g.q, a = g.a, opts = shuf(g.o), uk = g.uk, why = u.why })
	end
	for _, s in pick(T, 1) do
		table.insert(ex, { t = "write", q = s[2], a = s[1] })
	end
	if L.voice then
		for _, s in pick(T, 1) do
			table.insert(ex, { t = "speak", a = s[1], uk = s[2] })
		end
	end
	-- пари йдуть третіми, решта — впереміш
	local match
	local rest = {}
	for _, e in ex do
		if e.t == "match" then
			match = e
		else
			table.insert(rest, e)
		end
	end
	rest = shuf(rest)
	if match then
		table.insert(rest, math.min(3, #rest + 1), match)
	end
	return rest
end

local LV = { A1 = 1, A2 = 2, B1 = 3, B2 = 4, C1 = 5, C2 = 6 }
function Lessons.makeRaid(lang: string, n: number, p: any?): { any }
	local all = {}
	local maxLv = p and p.start and LV[p.start[lang] or "A1"] or 1
	for i = 1, #Courses[lang].units do
		local u = Courses[lang].units[i]
		if (LV[u.lvl] or 1) > maxLv and not (p and p.done and (p.done[u.id] or 0) > 0) then
			continue
		end
		for _, e in Lessons.make(lang, i, { noMatch = true }) do
			if e.t ~= "speak" then
				table.insert(all, e)
			end
		end
	end
	return pick(all, n)
end

-- Те, що бачить клієнт: без правильної відповіді (крім вправ, де вона вже серед варіантів).
function Lessons.public(e: any): any
	local p = table.clone(e)
	if e.t == "write" or e.t == "listen_type" or e.t == "build" or e.t == "build_uk" then
		p.a = nil
	end
	if e.t == "fill" then
		p.why = nil
	end
	return p
end

-- Повертає ok, примітку, повідомлення.
function Lessons.check(e: any, ans: string, lang: string): (boolean, string?, string?)
	ans = tostring(ans or "")
	local L = Courses[lang]
	if e.t == "match" then
		return ans == "done"
	elseif e.t == "pick" or e.t == "listen_pick" or e.t == "fill" then
		return ans == e.a
	elseif e.t == "build_uk" then
		return lower(ans) == lower(table.concat(Lessons.toks(e.a), " "))
	elseif e.t == "build" then
		return Lessons.compare(ans, table.concat(Lessons.toks(e.a), " "), lang)
	elseif e.t == "speak" then
		local s = Lessons.sim(ans, e.a)
		local th = L.approx and 0.5 or 0.72
		if s >= th then
			return true, s < 0.95 and ("Розпізнано: «" .. ans .. "»") or nil
		end
		return false, nil, "Розпізнано: «" .. ans .. "». Послухайте зразок і спробуйте ще."
	end
	return Lessons.compare(ans, e.a, lang)
end

-- ---------- де саме помилка (RichText) ----------
local function rt(s: string): string
	return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end
local function chars(s: string): { string }
	local t = {}
	for _, c in utf8.codes(s) do
		table.insert(t, utf8.char(c))
	end
	return t
end
local function lcs(a: { any }, b: { any }, eq: (any, any) -> boolean): { any }
	local n, m = #a, #b
	local d = {}
	for i = 1, n + 1 do
		d[i] = {}
		for j = 1, m + 1 do
			d[i][j] = 0
		end
	end
	for i = n, 1, -1 do
		for j = m, 1, -1 do
			d[i][j] = eq(a[i], b[j]) and d[i + 1][j + 1] + 1 or math.max(d[i + 1][j], d[i][j + 1])
		end
	end
	local ops, i, j = {}, 1, 1
	while i <= n and j <= m do
		if eq(a[i], b[j]) then
			table.insert(ops, { t = "eq", g = a[i], w = b[j] }); i += 1; j += 1
		elseif d[i + 1][j] >= d[i][j + 1] then
			table.insert(ops, { t = "del", g = a[i] }); i += 1
		else
			table.insert(ops, { t = "ins", w = b[j] }); j += 1
		end
	end
	while i <= n do table.insert(ops, { t = "del", g = a[i] }); i += 1 end
	while j <= m do table.insert(ops, { t = "ins", w = b[j] }); j += 1 end
	return ops
end
local RED, GREEN, MUTE, GOLD = "#ff9d84", "#c3d98a", "#a6b68b", "#ecd062"
local function charMarks(g: string, w: string): (string, string)
	local ops = lcs(chars(g), chars(w), function(x, y) return x == y end)
	local gh, wh = "", ""
	for _, o in ops do
		if o.t == "eq" then
			gh ..= rt(o.g); wh ..= rt(o.w)
		elseif o.t == "del" then
			gh ..= '<font color="' .. RED .. '"><u>' .. rt(o.g) .. "</u></font>"
		else
			wh ..= '<font color="' .. GREEN .. '"><u>' .. rt(o.w) .. "</u></font>"
		end
	end
	return gh, wh
end

function Lessons.explain(given: string, want: string, lang: string): string
	local L = Courses[lang]
	local loose = (L == nil) or L.loose
	local function key(w: string): string
		w = apo(w)
		return loose and fold(w) or lower(w)
	end
	local a, b = Lessons.toks(given), Lessons.toks(want)
	if #a == 0 then return "" end
	local ops = lcs(a, b, function(x, y) return key(x) == key(y) end)
	local out = {}
	local i = 1
	while i <= #ops do
		local o, n = ops[i], ops[i + 1]
		if n and ((o.t == "del" and n.t == "ins") or (o.t == "ins" and n.t == "del")) then
			table.insert(out, { t = "sub", g = o.t == "del" and o.g or n.g, w = o.t == "ins" and o.w or n.w })
			i += 2
		else
			table.insert(out, o)
			i += 1
		end
	end
	local tips, tipSet, html = {}, {}, {}
	local function tip(t) if not tipSet[t] then tipSet[t] = true; table.insert(tips, t) end end
	for _, o in out do
		if o.t == "eq" then
			local same = loose and lower(o.g) == lower(o.w) or o.g == o.w
			if same then
				table.insert(html, rt(o.g))
			else
				local gh, wh = charMarks(o.g, o.w)
				table.insert(html, '<font color="' .. GOLD .. '">' .. gh .. '</font> → <font color="' .. GREEN .. '"><b>' .. wh .. "</b></font>")
				tip(fold(o.g) == fold(o.w) and lower(o.g) ~= lower(o.w) and "діакритика" or "регістр літер")
			end
		elseif o.t == "sub" then
			if Lessons.sim(o.g, o.w) >= 0.5 then
				local gh, wh = charMarks(o.g, o.w)
				table.insert(html, '<font color="' .. RED .. '">' .. gh .. '</font> → <font color="' .. GREEN .. '"><b>' .. wh .. "</b></font>")
				tip("написання")
			else
				table.insert(html, '<font color="' .. RED .. '"><s>' .. rt(o.g) .. '</s></font> → <font color="' .. GREEN .. '"><b>' .. rt(o.w) .. "</b></font>")
				tip("слово")
			end
		elseif o.t == "del" then
			table.insert(html, '<font color="' .. RED .. '"><s>' .. rt(o.g) .. "</s></font>")
			tip("зайве слово")
		else
			table.insert(html, '<font color="' .. GREEN .. '"><b><u>' .. rt(o.w) .. "</u></b></font>")
			tip("пропущене слово")
		end
	end
	local function sorted(list)
		local t = {}
		for _, x in list do table.insert(t, key(x)) end
		local joined = table.concat(t, " ")
		table.sort(t)
		return table.concat(t, " "), joined
	end
	local sa, ja = sorted(a)
	local sb, jb = sorted(b)
	if sa == sb and ja ~= jb then tip("порядок слів") end
	local res = '<font color="' .. MUTE .. '">Ваша відповідь:</font> ' .. table.concat(html, " ")
		.. '\n<font color="' .. MUTE .. '">Правильно:</font> <font color="' .. GREEN .. '"><b>' .. rt(want) .. "</b></font>"
	if #tips > 0 then
		res ..= '\n<font color="' .. MUTE .. '">Помилка: ' .. table.concat(tips, ", ") .. "</font>"
	end
	return res
end

-- Пояснення для будь-якого типу вправи.
function Lessons.explainFor(e: any, ans: string, lang: string, ok: boolean, note: string?): string?
	local t = e.t
	if ok then
		if note and (t == "write" or t == "listen_type" or t == "build") then
			return Lessons.explain(ans, e.a, lang)
		end
		return nil
	end
	if t == "write" or t == "listen_type" or t == "build" or t == "speak" then
		return Lessons.explain(ans, e.a, lang)
	elseif t == "build_uk" then
		return Lessons.explain(ans, e.a, "uk")
	elseif t == "fill" then
		local parts = string.split(e.q, "___")
		return '<font color="' .. MUTE .. '">Ви вставили:</font> ' .. rt(parts[1]) .. '<font color="' .. RED .. '"><s>' .. rt(ans) .. "</s></font>" .. rt(parts[2] or "")
			.. '\n<font color="' .. MUTE .. '">Правильно:</font> ' .. rt(parts[1]) .. '<font color="' .. GREEN .. '"><b>' .. rt(e.a) .. "</b></font>" .. rt(parts[2] or "")
	elseif t ~= "match" then
		return '<font color="' .. MUTE .. '">Ви обрали:</font> <font color="' .. RED .. '"><s>' .. rt(ans) .. '</s></font>\n<font color="' .. MUTE .. '">Правильно:</font> <font color="' .. GREEN .. '"><b>' .. rt(e.a) .. "</b></font>"
	end
	return nil
end

return Lessons
