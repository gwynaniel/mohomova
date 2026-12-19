-- ШІ-вчитель на вбудованому TextGenerator Roblox. Розмови короткі (до 8 реплік), як вимагають правила Roblox.
local HttpService = game:GetService("HttpService")
local RS = game:GetService("ReplicatedStorage")
local Items = require(RS.Shared.Items)
local Courses = require(RS.Shared.Courses)
local Progress = require(script.Parent.Progress)

local Tutor = {}
Tutor.MAX_TURNS = 8
local sessions = {} :: { [Player]: any }

local function topicInfo(lang: string, key: string)
	if key:sub(1, 1) == "u" then
		local u = Courses[lang].units[tonumber(key:sub(2)) or 1]
		if u then
			return { title = u.title, desc = "тема юніта «" .. u.title .. " — " .. u.sub .. "»; використовуй його лексику й граматику", write = u.write, rp = false }
		end
	end
	for _, t in Items.TOPICS do
		if "s:" .. t.id == key then
			return { title = t.t, desc = t.p, rp = t.rp }
		end
	end
	return { title = "Вільна розмова", desc = "проста розмова на побутові теми", rp = false }
end
Tutor.topicInfo = topicInfo

local function decode(text: string): any
	local a = text:find("{", 1, true)
	local b
	for i = #text, 1, -1 do
		if text:sub(i, i) == "}" then
			b = i
			break
		end
	end
	if a and b and b > a then
		local ok, res = pcall(function()
			return HttpService:JSONDecode(text:sub(a, b))
		end)
		if ok and type(res) == "table" then
			return res
		end
	end
	return nil
end

local function gen(tg: TextGenerator, prompt: string, token: string?, maxTokens: number)
	local req: { [string]: any } = { UserPrompt = prompt, MaxTokens = maxTokens }
	if token then
		req.ContextToken = token
	end
	return tg:GenerateTextAsync(req)
end

local function system(lang: string, level: string, info)
	local L = Courses[lang]
	return ("Ти — доброзичливий і вимогливий викладач мови «%s» (%s) для україномовного учня рівня %s. Сценарій: %s. %s "):format(L.name, L.self, level, info.desc, L.ai)
		.. (info.rp and "Тримайся ролі, але як учитель виправляй помилки. " or "Веди розмову як на занятті. ")
		.. "Пиши коротко: 1–2 прості речення мовою, що вивчається, і завжди закінчуй запитанням. "
		.. (L.approx and "Мовлення учня розпізнає англійський розпізнавач, тож слова можуть прийти англійськими наближеннями за звучанням — вгадуй, що він хотів сказати. " or "")
		.. "Перевіряй кожну репліку учня: граматика, лексика, порядок слів" .. (L.loose and ", діакритика" or ", регістр і апострофи") .. ". "
		.. "Будь доброзичливим, теми — лише безпечні й навчальні. "
		.. 'Відповідай ЛИШЕ JSON: {"reply":"репліка мовою, що вивчається","reply_uk":"переклад українською","corrections":[{"said":"що сказав учень","better":"правильно","why":"пояснення українською"}],"tip":"коротка порада українською або порожньо"}'
end

function Tutor.start(plr: Player, lang: string, key: string, level: string)
	local old = sessions[plr]
	if old and old.tg then
		old.tg:Destroy()
	end
	local info = topicInfo(lang, key)
	local tg = Instance.new("TextGenerator")
	tg.SystemPrompt = system(lang, level, info)
	tg.Temperature = 0.6
	tg.Parent = game:GetService("ServerStorage")
	sessions[plr] = { tg = tg, lang = lang, key = key, level = level, turns = 0, token = nil, log = {}, info = info }
	return Tutor.say(plr, "(Учень щойно прийшов на заняття. Почни сценарій і постав перше питання.)", true)
end

function Tutor.say(plr: Player, text: string, opening: boolean?)
	local s = sessions[plr]
	if not s then
		return { err = "Почніть розмову ще раз." }
	end
	if not opening then
		if s.turns >= Tutor.MAX_TURNS then
			return { err = "Розмову завершено — натисніть «Підсумок»." }
		end
		s.turns += 1
		table.insert(s.log, "УЧЕНЬ: " .. text)
		local sess = Progress.sessions[plr]
		if sess then
			sess.p.st.ai += 1
			Progress.dayC(sess).ai += 1
			Progress.skillXP(sess, "spk", 8)
			Progress.gainXP(sess, 2)
			Progress.checkAch(sess)
		end
	end
	local ok, res = pcall(gen, s.tg, text:sub(1, 600), s.token, 350)
	if not ok or not res then
		return { err = "Учитель зараз мовчить (" .. tostring(res):sub(1, 80) .. "). ШІ працює лише в опублікованій грі — див. інструкцію." }
	end
	s.token = res.ContextToken
	local raw = tostring(res.GeneratedText or "")
	local j = decode(raw) or { reply = raw }
	local out = {
		reply = tostring(j.reply or ""), reply_uk = tostring(j.reply_uk or ""), tip = tostring(j.tip or ""),
		corrections = type(j.corrections) == "table" and j.corrections or {}, turns = s.turns, max = Tutor.MAX_TURNS,
	}
	table.insert(s.log, "ВЧИТЕЛЬ: " .. out.reply)
	return out
end

function Tutor.summary(plr: Player)
	local s = sessions[plr]
	if not s or s.turns < 2 then
		return { err = "Поговоріть хоча б 2 репліки." }
	end
	local prompt = "Заняття завершено. Підбий підсумок як учитель. Відповідай ЛИШЕ JSON: "
		.. '{"score":число від 0 до 10,"summary":"2–3 речення українською: що вийшло й над чим працювати","mistakes":[{"said":"...","better":"...","why":"..."}],"words":[{"t":"корисне слово мовою, що вивчається","uk":"переклад"}]}'
	local ok, res = pcall(gen, s.tg, prompt, s.token, 450)
	if not ok or not res then
		return { err = "Не вдалося отримати підсумок." }
	end
	local j = decode(tostring(res.GeneratedText or "")) or { summary = tostring(res.GeneratedText or ""), score = 5 }
	local score = math.clamp(tonumber(j.score) or 5, 0, 10)
	local sess = Progress.sessions[plr]
	if sess then
		sess.p.st.talks += 1
		Progress.dayC(sess).talks += 1
		Progress.skillXP(sess, "spk", 20 + score * 8)
		Progress.gainXP(sess, 5)
		sess.p.acorns += 10
		Progress.checkAch(sess)
	end
	s.tg:Destroy()
	sessions[plr] = nil
	return {
		score = score, summary = tostring(j.summary or ""),
		mistakes = type(j.mistakes) == "table" and j.mistakes or {}, words = type(j.words) == "table" and j.words or {},
	}
end

function Tutor.review(plr: Player, lang: string, unitIdx: number, level: string, text: string)
	local L = Courses[lang]
	local u = L.units[unitIdx] or L.units[1]
	local tg = Instance.new("TextGenerator")
	tg.SystemPrompt = ("Ти — викладач мови «%s» (%s). %s Перевір письмову роботу україномовного учня рівня %s. Завдання: «%s». Знайди всі помилки, дай виправлений текст і оцінку 0–10. Пояснення українською, коротко. "):format(L.name, L.self, L.ai, level, u.write)
		.. 'Відповідай ЛИШЕ JSON: {"score":число,"corrected":"виправлений текст","errors":[{"wrong":"...","right":"...","why":"..."}],"praise":"що вдалося","next":"що потренувати"}'
	tg.Temperature = 0.3
	tg.Parent = game:GetService("ServerStorage")
	local ok, res = pcall(gen, tg, text:sub(1, 1500), nil, 600)
	tg:Destroy()
	if not ok or not res then
		return { err = "Не вдалося перевірити (" .. tostring(res):sub(1, 80) .. "). ШІ працює лише в опублікованій грі." }
	end
	local j = decode(tostring(res.GeneratedText or "")) or { corrected = tostring(res.GeneratedText or ""), score = 5 }
	local score = math.clamp(tonumber(j.score) or 5, 0, 10)
	local sess = Progress.sessions[plr]
	if sess then
		sess.p.st.bestWrite = math.max(sess.p.st.bestWrite, score)
		Progress.skillXP(sess, "wri", score * 10)
		Progress.gainXP(sess, 5)
		Progress.checkAch(sess)
	end
	return {
		score = score, corrected = tostring(j.corrected or ""), praise = tostring(j.praise or ""), next = tostring(j.next or ""),
		errors = type(j.errors) == "table" and j.errors or {},
	}
end

function Tutor.stop(plr: Player)
	local s = sessions[plr]
	if s and s.tg then
		s.tg:Destroy()
	end
	sessions[plr] = nil
end

game:GetService("Players").PlayerRemoving:Connect(Tutor.stop)

return Tutor
