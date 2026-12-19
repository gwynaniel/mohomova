--!strict
-- Спільні дані: навички, предмети, ачівки, теми розмов, боси, крива рівнів.
local Items = {}

Items.SK = { lex = "Лексика", aud = "Аудіювання", gram = "Граматика", wri = "Письмо", spk = "Мовлення" }
Items.SK_ORDER = { "lex", "aud", "gram", "wri", "spk" }
Items.TYPE_SK = {
	pick = "lex", match = "lex", listen_pick = "aud", listen_type = "aud",
	fill = "gram", build = "wri", build_uk = "wri", write = "wri", speak = "spk",
}

Items.RAR = { "Звичайний", "Рідкісний", "Епічний", "Легендарний" }
Items.RCOL = { "a6b68b", "6fb3b8", "c98be0", "ecd062" }
Items.SLOTN = {
	head = "Голова", face = "Обличчя", body = "Тіло", cape = "Плащ",
	held = "В руці", pet = "Компаньйон", aura = "Аура", use = "Витратне",
}
Items.SLOT_ORDER = { "head", "face", "body", "cape", "held", "pet", "aura" }

export type Item = { n: string, s: string, sh: string, c: { string }, r: number, price: number?, d: string? }

Items.IT = {
	i_acorncap = { n = "Шапка з жолудя", s = "head", sh = "acorn", c = { "8a5a2b", "5a3a1a" }, r = 0 },
	i_mossscarf = { n = "Шарф з моху", s = "body", sh = "scarf", c = { "5e8436", "c3d98a" }, r = 0 },
	i_firefly = { n = "Ліхтарик-світлячок", s = "held", sh = "lantern", c = { "5a3e22", "ecd062" }, r = 1 },
	i_shroomcrown = { n = "Корона з поганок", s = "head", sh = "crown", c = { "e9dfc4", "d4573b" }, r = 3 },
	i_ferncape = { n = "Плащ з папороті", s = "cape", sh = "fern", c = { "3d6624", "86ad52" }, r = 1 },
	i_dewglasses = { n = "Окуляри-росинки", s = "face", sh = "glasses", c = { "c3d98a", "6fb3b8" }, r = 1 },
	i_tristaff = { n = "Посох чотирьох мов", s = "held", sh = "staff", c = { "6b4f2e", "c98be0" }, r = 2 },
	i_tweed = { n = "Твідовий жакет", s = "body", sh = "vest", c = { "7a6a4a", "d9cfae" }, r = 2 },
	i_ie = { n = "Вишита сорочка-іє", s = "body", sh = "shirt", c = { "f0ead8", "c0392b" }, r = 2 },
	i_leafears = { n = "Вушка-листки", s = "face", sh = "leafears", c = { "86ad52", "3d6624" }, r = 2 },
	i_warplate = { n = "Обладунок воїна", s = "body", sh = "armor", c = { "5a5048", "b0473a" }, r = 2 },
	i_owl = { n = "Сова-співрозмовниця", s = "pet", sh = "owl", c = { "8a6a44", "ecd062" }, r = 2 },
	i_quill = { n = "Перо ворона", s = "held", sh = "quill", c = { "2a2a33", "e9dfc4" }, r = 1 },
	i_trollfang = { n = "Ікло троля", s = "held", sh = "fang", c = { "e9dfc4", "bfae8c" }, r = 1 },
	i_spores = { n = "Аура: Грибні спори", s = "aura", sh = "aura", c = { "c3d98a", "86ad52" }, r = 1 },
	i_chatterbox = { n = "Плащ балакуна", s = "cape", sh = "cape", c = { "8c3221", "ecd062" }, r = 2 },
	l_book = { n = "Книжка-гриб", s = "held", sh = "book", c = { "8c3221", "e9dfc4" }, r = 0 },
	l_libhood = { n = "Каптур бібліотекаря", s = "head", sh = "hood", c = { "3e5a2a", "c3d98a" }, r = 1 },
	l_shell = { n = "Мушля-слухавка", s = "held", sh = "horn", c = { "e9b9a0", "8a5a4a" }, r = 0 },
	l_moon = { n = "Плащ місячного сяйва", s = "cape", sh = "cape", c = { "2c3a5a", "c3d0e8" }, r = 1 },
	l_specs = { n = "Окуляри знавця", s = "face", sh = "glasses", c = { "ecd062", "e9f0d4" }, r = 0 },
	l_robe = { n = "Мантія правил", s = "body", sh = "robe", c = { "3a3f6b", "ecd062" }, r = 1 },
	l_inkquill = { n = "Чорнильне перо", s = "held", sh = "quill", c = { "e9dfc4", "2a2a33" }, r = 0 },
	l_scribe = { n = "Шапка писаря", s = "head", sh = "hood", c = { "6b4f2e", "d9a35a" }, r = 1 },
	l_horn = { n = "Жаб'ячий горн", s = "held", sh = "horn", c = { "86ad52", "3d6624" }, r = 0 },
	l_frog = { n = "Жаба-співачка", s = "pet", sh = "frog", c = { "86ad52", "ecd062" }, r = 1 },
	s_amanita = { n = "Капелюх-мухомор", s = "head", sh = "mush", c = { "d4573b", "f6eedc" }, r = 1, price = 120 },
	s_lichen = { n = "Плащ з лишайнику", s = "cape", sh = "cape", c = { "9aa86a", "5e6b3a" }, r = 0, price = 150 },
	s_barkvest = { n = "Жилет з кори", s = "body", sh = "vest", c = { "6b4f2e", "3d2a16" }, r = 0, price = 200 },
	s_fireflies = { n = "Аура: Болотяні світлячки", s = "aura", sh = "aura", c = { "ecd062", "f6eedc" }, r = 1, price = 250 },
	s_snail = { n = "Равлик-компаньйон", s = "pet", sh = "snail", c = { "b07a3a", "e9dfc4" }, r = 1, price = 300 },
	p_cat = { n = "Кіт-моховик", s = "pet", sh = "cat", c = { "7a7a7a", "86ad52" }, r = 1, price = 350 },
	p_shroom = { n = "Грибочок", s = "pet", sh = "shroom", c = { "d4573b", "f6eedc" }, r = 2 },
	s_beret = { n = "Берет з моху", s = "head", sh = "acorn", c = { "4a6b2a", "86ad52" }, r = 0, price = 90 },
	s_freeze = { n = "Мохова заморозка", s = "use", sh = "ice", c = { "6fb3b8", "e9f6f8" }, r = 1, price = 50, d = "Рятує стрік, якщо пропустити день. До 2 шт." },
	r_beetle = { n = "Шолом з панцира жука", s = "head", sh = "helm", c = { "2f5a4a", "86c0a0" }, r = 1 },
	r_amber = { n = "Бурштиновий ліхтар", s = "held", sh = "lantern", c = { "3d2a16", "e89a2a" }, r = 1 },
	r_moss = { n = "Мохові обладунки", s = "body", sh = "armor", c = { "4a6b2a", "c3d98a" }, r = 1 },
	r_cavedust = { n = "Аура: Печерний пил", s = "aura", sh = "aura", c = { "8a8aa0", "d0d0e8" }, r = 2 },
	r_toad = { n = "Жаба-фамільяр", s = "pet", sh = "frog", c = { "6b3a8a", "ecd062" }, r = 2 },
	r_goldcrown = { n = "Корона Боса", s = "head", sh = "crown", c = { "ecd062", "d4573b" }, r = 3 },
} :: { [string]: Item }

Items.LVLIT = {
	{ sk = "lex", l = 5, id = "l_book" }, { sk = "lex", l = 15, id = "l_libhood" },
	{ sk = "aud", l = 5, id = "l_shell" }, { sk = "aud", l = 15, id = "l_moon" },
	{ sk = "gram", l = 5, id = "l_specs" }, { sk = "gram", l = 15, id = "l_robe" },
	{ sk = "wri", l = 5, id = "l_inkquill" }, { sk = "wri", l = 15, id = "l_scribe" },
	{ sk = "spk", l = 5, id = "l_horn" }, { sk = "spk", l = 15, id = "l_frog" },
}
Items.SHOP = { "s_freeze", "s_beret", "s_amanita", "s_lichen", "s_barkvest", "s_fireflies", "s_snail", "p_cat" }
Items.RAID = { "r_beetle", "r_amber", "r_moss", "r_cavedust", "r_toad", "r_goldcrown" }

Items.ACH = {
	{ id = "first", n = "Перший паросток", d = "Пройдіть перший урок", it = "i_acorncap" },
	{ id = "s3", n = "Три дні в лісі", d = "Стрік 3 дні", it = "i_mossscarf" },
	{ id = "s7", n = "Тиждень світлячків", d = "Стрік 7 днів", it = "i_firefly" },
	{ id = "s30", n = "Король грибниці", d = "Стрік 30 днів", it = "i_shroomcrown" },
	{ id = "l10", n = "Протоптана стежка", d = "Пройдіть 10 уроків", it = "i_ferncape" },
	{ id = "perf", n = "Чиста роса", d = "Урок без жодної помилки", it = "i_dewglasses" },
	{ id = "poly", n = "Поліглот", d = "Уроки всіма чотирма мовами", it = "i_tristaff" },
	{ id = "en", n = "Знавець англійської", d = "Пройдіть усі юніти англійської", it = "i_tweed" },
	{ id = "ro", n = "Знавець румунської", d = "Пройдіть усі юніти румунської", it = "i_ie" },
	{ id = "sj", n = "Друг ельфів", d = "Пройдіть усі юніти синдарину", it = "i_leafears" },
	{ id = "tlh", n = "Воїн Імперії", d = "Пройдіть усі юніти клінгонської", it = "i_warplate" },
	{ id = "ai20", n = "Співрозмовник", d = "20 реплік з ШІ-вчителем", it = "i_owl" },
	{ id = "talk5", n = "Балакун", d = "Завершіть 5 розмов на теми", it = "i_chatterbox" },
	{ id = "writer", n = "Перо майстра", d = "Отримайте 9+ балів за письмо", it = "i_quill" },
	{ id = "raid", n = "Мисливець на тролів", d = "Переможіть першого боса", it = "i_trollfang" },
	{ id = "tl25", n = "Мохова слава", d = "Загальний рівень 25", it = "i_spores" },
	{ id = "c100", n = "Сотня влучань", d = "100 правильних відповідей · +100 жолудів", ac = 100 },
	{ id = "q10", n = "Збирач контрактів", d = "Виконайте 10 контрактів", it = "p_shroom" },
}

Items.TOPICS = {
	{ id = "day", rp = false, t = "Як минув мій день", d = "Розкажіть учителю, що робили сьогодні.", p = "Розпитай студента, як минув його день: що він робив, що їв, з ким бачився, що сподобалося." },
	{ id = "movies", rp = false, t = "Кіно і серіали", d = "Улюблені фільми, жанри, що дивились нещодавно.", p = "Поговори про кіно й серіали: жанри, улюблені фільми, що студент дивився нещодавно." },
	{ id = "books", rp = false, t = "Книги", d = "Що читаєте, улюблені автори й жанри.", p = "Поговори про книги: що студент читає, улюблені жанри й автори." },
	{ id = "hobby", rp = false, t = "Хобі та вільний час", d = "Чим ви займаєтесь на вихідних.", p = "Поговори про хобі, вихідні й вільний час студента." },
	{ id = "travel", rp = false, t = "Подорожі", d = "Де ви були і куди мрієте поїхати.", p = "Поговори про подорожі: де студент був і куди хоче поїхати." },
	{ id = "food", rp = false, t = "Їжа і готування", d = "Улюблені страви, що ви вмієте готувати.", p = "Поговори про їжу: улюблені страви, що студент готує." },
	{ id = "dirs", rp = true, t = "Як пройти до...", d = "Рольова гра: ви турист, учитель — перехожий.", p = "РОЛЬОВА ГРА. Ти — перехожий у місті, студент — турист, що шукає дорогу. Давай напрямки, перепитуй." },
	{ id = "cafe", rp = true, t = "У кафе", d = "Рольова гра: ви гість, учитель — офіціант.", p = "РОЛЬОВА ГРА. Ти — офіціант у кафе, студент — гість. Прийми замовлення, порекомендуй страву, принеси рахунок." },
	{ id = "shop", rp = true, t = "На ринку", d = "Рольова гра: ви покупець, учитель — продавець.", p = "РОЛЬОВА ГРА. Ти — продавець на ринку, студент — покупець. Пропонуй товари, називай ціни." },
	{ id = "hotel", rp = true, t = "У готелі", d = "Рольова гра: заселення в готель.", p = "РОЛЬОВА ГРА. Ти — адміністратор готелю, студент заселяється. Спитай ім'я, на скільки ночей, розкажи про сніданок." },
	{ id = "party", rp = true, t = "Знайомство", d = "Рольова гра: ви знайомитесь з новою людиною.", p = "РОЛЬОВА ГРА. Ти — новий знайомий студента. Представся, розпитай, звідки він і чим займається." },
	{ id = "train", rp = true, t = "Квитки на потяг", d = "Рольова гра: купівля квитка в касі.", p = "РОЛЬОВА ГРА. Ти — касир на вокзалі, студент купує квиток. Спитай куди, коли, назви ціну й платформу." },
}

Items.IDLES = {
	{ id = "breathe", n = "Спокій" }, { id = "wave", n = "Помах рукою" }, { id = "read", n = "Читання" }, { id = "hop", n = "Підстрибування" },
	{ id = "dance", n = "Танець" }, { id = "sleep", n = "Дрімота" }, { id = "magic", n = "Чари" }, { id = "float", n = "Левітація" },
}

Items.BOSS = {
	en = { n = "Дракон Неправильних Дієслів", c = { "6b3a8a", "3d1f52" } },
	ro = { n = "Стригой Діакритики", c = { "9aa08a", "5e6452" } },
	sj = { n = "Болотяний троль Мутацій", c = { "4d6b3a", "2c4419" } },
	tlh = { n = "Тарг-берсерк", c = { "8a4a2b", "5a2a16" } },
}

-- Крива досвіду в стилі RuneScape/GymScape: XPT[L] — досвід, потрібний для рівня L.
local XPT = { 0 }
do
	local p = 0
	for l = 1, 98 do
		p += math.floor(l + 300 * 2 ^ (l / 7))
		table.insert(XPT, math.floor(p / 4))
	end
end
Items.XPT = XPT

function Items.lvl(x: number): number
	local l = 1
	while l < 99 and x >= XPT[l + 1] do
		l += 1
	end
	return l
end

function Items.totalLvl(skills: { [string]: number }): number
	local t = 0
	for _, k in Items.SK_ORDER do
		t += Items.lvl(skills[k] or 0)
	end
	-- кожна навичка починається з 1, тож новачок має загальний рівень 1
	return t - (#Items.SK_ORDER - 1)
end

return Items
