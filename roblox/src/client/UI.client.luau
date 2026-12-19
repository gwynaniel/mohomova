-- Інтерфейс Мохомови: стежка уроків, вправи, спікінг, квести, герой, крамниця, рейд.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")

local Shared = RS:WaitForChild("Shared")
local Courses = require(Shared:WaitForChild("Courses"))
local Items = require(Shared:WaitForChild("Items"))
local remotes = RS:WaitForChild("MohoRemotes")
local Api = remotes:WaitForChild("Api") :: RemoteFunction
local Push = remotes:WaitForChild("Push") :: RemoteEvent
local Voice = require(script.Parent:WaitForChild("Voice"))
local plr = Players.LocalPlayer

-- ---------- стиль ----------
local function H(h: string) return Color3.fromHex(h) end
local COL = {
	bg = H("16210e"), bg2 = H("1e2c14"), card = H("283a1d"), line = H("3e5a2a"), ink = H("eef3dc"), mute = H("a6b68b"),
	moss = H("86ad52"), mossd = H("4a6b2a"), lichen = H("c3d98a"), cap = H("d4573b"), capd = H("8c3221"), gold = H("ecd062"),
	ice = H("6fb3b8"), dark = H("0e1509"), good = H("2e4a1a"), bad = H("4a2016"), red = H("ff9d84"),
}
local PX = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.ExtraBold)
local TX = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Medium)
local TXB = Font.new("rbxasset://fonts/families/Nunito.json", Enum.FontWeight.Bold)
local PixelAvatar = require(script.Parent:WaitForChild("PixelAvatar"))

local function new(class: string, props: { [string]: any }?, children: { Instance }?): any
	local o = Instance.new(class)
	for k, v in props or {} do
		if k ~= "Parent" then
			(o :: any)[k] = v
		end
	end
	for _, c in children or {} do
		c.Parent = o
	end
	if props and props.Parent then
		o.Parent = props.Parent
	end
	return o
end
local function stroke(o: Instance, c: Color3?, t: number?)
	return new("UIStroke", { Parent = o, Color = c or COL.line, Thickness = t or 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end
local function pad(o: Instance, n: number)
	return new("UIPadding", { Parent = o, PaddingLeft = UDim.new(0, n), PaddingRight = UDim.new(0, n), PaddingTop = UDim.new(0, n), PaddingBottom = UDim.new(0, n) })
end
local function vlist(o: Instance, gap: number?)
	return new("UIListLayout", { Parent = o, Padding = UDim.new(0, gap or 10), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Left })
end
local function hlist(o: Instance, gap: number?, wrap: boolean?)
	local l = new("UIListLayout", { Parent = o, Padding = UDim.new(0, gap or 8), SortOrder = Enum.SortOrder.LayoutOrder, FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center })
	if wrap then pcall(function() l.Wraps = true end) end
	return l
end

local order = 0
local function nextOrder() order += 1 return order end

local function text(parent: Instance, s: string, size: number?, color: Color3?, font: Font?, opts: { [string]: any }?): TextLabel
	local t = new("TextLabel", {
		Parent = parent, BackgroundTransparency = 1, Text = s, TextColor3 = color or COL.ink,
		FontFace = font or TX, TextWrapped = true, RichText = true, TextSize = (font == PX) and math.floor((size or 18) * 1.35) or (size or 18), TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder(),
	})
	for k, v in opts or {} do (t :: any)[k] = v end
	return t
end

local function button(parent: Instance, s: string, style: string?, onClick: (() -> ())?, opts: { [string]: any }?): TextButton
	local bgc, fg = COL.moss, H("132009")
	if style == "alt" then bgc, fg = COL.card, COL.ink
	elseif style == "red" then bgc, fg = COL.cap, H("fff3ea")
	elseif style == "gold" then bgc, fg = COL.gold, H("2a2106")
	elseif style == "off" then bgc, fg = H("3b4a30"), H("76866a") end
	local b = new("TextButton", {
		Parent = parent, Text = s, TextSize = 17, FontFace = PX, TextColor3 = fg, BackgroundColor3 = bgc, AutoButtonColor = style ~= "off",
		Size = UDim2.new(1, 0, 0, 50), TextWrapped = true, LayoutOrder = nextOrder(), BorderSizePixel = 0,
	})
	stroke(b, style == "alt" and COL.line or H("0c1308"), 3)
	pad(b, 8)
	if onClick and style ~= "off" then
		b.Activated:Connect(onClick)
	end
	for k, v in opts or {} do (b :: any)[k] = v end
	return b
end

local function frame(parent: Instance, opts: { [string]: any }?): Frame
	local f = new("Frame", { Parent = parent, BackgroundColor3 = COL.bg2, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder(), BorderSizePixel = 0 })
	for k, v in opts or {} do (f :: any)[k] = v end
	return f
end
local function card(parent: Instance, title: string?): Frame
	local f = frame(parent)
	stroke(f)
	pad(f, 14)
	vlist(f, 10)
	if title then text(f, title, 13, COL.gold, PX) end
	return f
end
local function bar(parent: Instance, pct: number, color: Color3?, h: number?): Frame
	local b = new("Frame", { Parent = parent, BackgroundColor3 = COL.dark, Size = UDim2.new(1, 0, 0, h or 14), LayoutOrder = nextOrder(), BorderSizePixel = 0 })
	stroke(b, COL.line, 2)
	new("Frame", { Parent = b, BackgroundColor3 = color or COL.moss, Size = UDim2.fromScale(math.clamp(pct, 0, 1), 1), BorderSizePixel = 0 })
	return b
end
local function swatch(parent: Instance, id: string, size: number)
	local it = Items.IT[id]
	local f = new("Frame", { Parent = parent, Size = UDim2.fromOffset(size, size), BackgroundColor3 = H(it.c[1]), BorderSizePixel = 0, LayoutOrder = nextOrder() })
	stroke(f, H(Items.RCOL[it.r + 1]), 3)
	new("Frame", { Parent = f, Size = UDim2.fromScale(0.36, 0.36), Position = UDim2.fromScale(0.32, 0.32), BackgroundColor3 = H(it.c[2]), BorderSizePixel = 0 })
	return f
end
local function esc(s: string): string
	return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

-- ---------- каркас ----------
local gui = new("ScreenGui", { Name = "Mohomova", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = plr:WaitForChild("PlayerGui") })

local hud = new("Frame", { Parent = gui, BackgroundColor3 = COL.bg2, Position = UDim2.new(1, -12, 0, 12), AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(0, 44), AutomaticSize = Enum.AutomaticSize.X, BorderSizePixel = 0 })
stroke(hud)
pad(hud, 8)
hlist(hud, 14)
local hudStreak = text(hud, "0", 14, COL.cap, PX, { Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, TextWrapped = false })
local hudAcorn = text(hud, "0", 14, H("d9a35a"), PX, { Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, TextWrapped = false })
local hudLvl = text(hud, "Рів. 5", 14, COL.gold, PX, { Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, TextWrapped = false })

local nav = new("Frame", { Parent = gui, BackgroundColor3 = COL.bg2, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.fromOffset(0, 54), AutomaticSize = Enum.AutomaticSize.X, BorderSizePixel = 0 })
stroke(nav)
pad(nav, 6)
hlist(nav, 6)

local panel = new("Frame", { Parent = gui, BackgroundColor3 = COL.bg, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.48, 0), Size = UDim2.fromScale(0.94, 0.78), Visible = false, BorderSizePixel = 0 })
new("UISizeConstraint", { Parent = panel, MaxSize = Vector2.new(820, 860) })
stroke(panel, COL.line, 4)
local head = new("Frame", { Parent = panel, BackgroundColor3 = COL.bg2, Size = UDim2.new(1, 0, 0, 52), BorderSizePixel = 0 })
local headTitle = new("TextLabel", { Parent = head, BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -80, 1, 0), FontFace = PX, TextSize = 19, TextColor3 = COL.lichen, TextXAlignment = Enum.TextXAlignment.Left, Text = "" })
local closeBtn = new("TextButton", { Parent = head, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(40, 40), Text = "X", FontFace = PX, TextSize = 14, TextColor3 = COL.mute, BackgroundColor3 = COL.bg })
stroke(closeBtn)
local body = new("ScrollingFrame", { Parent = panel, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 52), Size = UDim2.new(1, 0, 1, -52), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 8, ScrollBarImageColor3 = COL.line, BorderSizePixel = 0 })
local foot = new("Frame", { Parent = panel, BackgroundColor3 = COL.bg2, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 88), Visible = false, BorderSizePixel = 0 })
stroke(foot, COL.line, 3)
pad(foot, 12)
local footMsg = new("TextLabel", { Parent = foot, BackgroundTransparency = 1, Size = UDim2.new(1, -190, 1, 0), FontFace = TX, TextSize = 17, TextColor3 = COL.ink, TextWrapped = true, RichText = true, TextXAlignment = Enum.TextXAlignment.Left, Text = "" })
local footBtn = new("TextButton", { Parent = foot, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(170, 52), FontFace = PX, TextSize = 13, TextColor3 = H("132009"), BackgroundColor3 = COL.moss, Text = "Перевірити" })
stroke(footBtn, H("0c1308"), 3)

local modal = new("Frame", { Parent = gui, BackgroundColor3 = H("050903"), BackgroundTransparency = 0.35, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 20 })
local modalBox = new("Frame", { Parent = modal, BackgroundColor3 = COL.bg2, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(420, 0), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 21, BorderSizePixel = 0 })
new("UISizeConstraint", { Parent = modalBox, MaxSize = Vector2.new(440, 600) })
stroke(modalBox, COL.gold, 4)
pad(modalBox, 18)
vlist(modalBox, 12).HorizontalAlignment = Enum.HorizontalAlignment.Center

local function clear(o: Instance)
	for _, c in o:GetChildren() do
		if not c:IsA("UIListLayout") and not c:IsA("UIPadding") then
			c:Destroy()
		end
	end
end

-- ---------- стан ----------
local P: any = nil
local view = ""
local RQ = {} :: { any }
local LS: any = nil
local T: any = nil
local inLesson = false

local function L() return Courses[P and P.lang or "en"] end
local function langKey() return P and P.lang or "en" end

local showReward
local function updateHud()
	if not P then return end
	hudStreak.Text = "Стрік " .. P.streak
	hudAcorn.Text = "Жолуді " .. P.acorns
	hudLvl.Text = "Рів. " .. Items.totalLvl(P.skills)
end

local function call(action: string, data: { [string]: any }?): any
	local ok, res = pcall(function()
		return Api:InvokeServer(action, data or {})
	end)
	if not ok or type(res) ~= "table" then
		return { err = "Немає зв'язку із сервером" }
	end
	if res.profile then
		P = res.profile
		updateHud()
	end
	for _, r in res.rewards or {} do
		table.insert(RQ, r)
	end
	if not inLesson then
		task.defer(showReward)
	end
	return res
end

function showReward()
	if modal.Visible or #RQ == 0 then return end
	local r = table.remove(RQ, 1)
	clear(modalBox)
	text(modalBox, esc(r.title), 15, COL.gold, PX, { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 22 })
	if r.item and Items.IT[r.item] then
		local s = swatch(modalBox, r.item, 96)
		s.ZIndex = 22
	end
	text(modalBox, esc(r.text), 19, COL.ink, TX, { TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 22 })
	local b = button(modalBox, "Чудово", "gold", function()
		modal.Visible = false
		task.defer(showReward)
	end)
	b.ZIndex = 22
	b.Size = UDim2.fromOffset(220, 50)
	modal.Visible = true
end

local function open(title: string)
	panel.Visible = true
	foot.Visible = false
	body.Size = UDim2.new(1, 0, 1, -52)
	headTitle.Text = title
	for _, c in body:GetChildren() do
		c:Destroy()
	end
	pad(body, 16)
	vlist(body, 12)
	body.CanvasPosition = Vector2.zero
end
closeBtn.Activated:Connect(function()
	if inLesson and LS and LS.raid then
		call("raidLeave")
	elseif inLesson then
		call("quit")
	end
	inLesson = false
	panel.Visible = false
	view = ""
	task.defer(showReward)
end)

-- ---------- екрани ----------
local langLvls, curLvl
local creator
local home, unitMenu, theory, speakView, tutorView, questView, heroView, shopView, startLesson, startRaid, renderEx

local function langTabs(parent: Instance, after: () -> ())
	local row = frame(parent, { BackgroundTransparency = 1 })
	hlist(row, 8, true)
	for _, k in Courses.ORDER do
		local c = Courses[k]
		local b = button(row, c.code .. " · " .. c.name, k == langKey() and "gold" or "alt", function()
			call("setLang", { lang = k })
			after()
		end)
		b.Size = UDim2.fromOffset(0, 44)
		b.AutomaticSize = Enum.AutomaticSize.X
		b.TextSize = 15
	end
end

local WD = { [0] = "Нд", "Пн", "Вт", "Ср", "Чт", "Пт", "Сб" }
local function streakCard(parent: Instance)
	local c = card(parent)
	text(c, ("<font color=\"#d4573b\"><b>%d</b></font>  %s"):format(P.streak, P.doneToday and "Ціль на сьогодні виконано" or "Виконайте денну ціль, щоб продовжити стрік"), 20, COL.ink, TXB)
	text(c, ("Найкращий: %d · Заморозки: %d/2"):format(P.best, P.freezes), 16, COL.mute)
	local wk = frame(c, { BackgroundTransparency = 1 })
	hlist(wk, 8)
	for _, d in P.week do
		local cell = new("TextLabel", {
			Parent = wk, Size = UDim2.fromOffset(46, 46), Text = WD[d.wd], FontFace = TXB, TextSize = 14, LayoutOrder = nextOrder(), BorderSizePixel = 0,
			BackgroundColor3 = d.met and COL.cap or d.frz and COL.ice or COL.dark, TextColor3 = (d.met or d.frz) and H("132009") or COL.mute,
		})
		stroke(cell, d.today and COL.gold or COL.line, 3)
	end
	text(c, ("Денна ціль: %d / %d XP"):format(P.todayXp, P.goal), 16, COL.mute)
	bar(c, P.todayXp / P.goal, COL.moss)
	local g = frame(c, { BackgroundTransparency = 1 })
	hlist(g, 8)
	text(g, "Ціль:", 15, COL.mute, TX, { Size = UDim2.fromOffset(50, 40), AutomaticSize = Enum.AutomaticSize.None })
	for _, n in { 10, 20, 30, 50 } do
		local b = button(g, tostring(n), n == P.goal and "gold" or "alt", function()
			call("setGoal", { n = n })
			home()
		end)
		b.Size = UDim2.fromOffset(64, 40)
	end
end

local LVLNOTE = { sj = "Записи синдарину обмежені, тому курс сягає B1.", tlh = "Словник клінгонської обмежений, тому курс сягає B2." }
function langLvls()
	local out = {}
	for _, l in Courses.LVLS do
		for _, u in L().units do
			if u.lvl == l then table.insert(out, l) break end
		end
	end
	return out
end
function curLvl()
	local l = P and P.start and P.start[langKey()]
	return (l and table.find(langLvls(), l)) and l or "A1"
end
function home()
	view = "home"
	open("Стежка")
	langTabs(body, home)
	local lang = L()
	text(body, lang.self, 22, COL.ink, PX)
	text(body, lang.blurb, 16, COL.mute)
	streakCard(body)
	local cur = curLvl()
	local lc = card(body, (P.start and P.start[langKey()]) and "Мій рівень" or "Оберіть свій рівень")
	local lr = frame(lc, { BackgroundTransparency = 1 })
	hlist(lr, 8, true)
	for _, l in langLvls() do
		local b = button(lr, l, l == cur and "gold" or "alt", function()
			call("setStart", { lang = langKey(), lvl = l })
			home()
		end)
		b.Size = UDim2.fromOffset(70, 44)
	end
	text(lc, (Courses.LVLNAME[cur] or "") .. ". Стежка почнеться з цього рівня, нижчі лишаються відкритими. " .. (LVLNOTE[langKey()] or ""), 15, COL.mute)
	local ci = table.find(Courses.LVLS, cur) or 1
	for _, l in langLvls() do
		local li = table.find(Courses.LVLS, l) or 1
		text(body, l .. " · " .. (Courses.LVLNAME[l] or ""), 15, li < ci and COL.mute or COL.gold, PX)
		for i, u in lang.units do
			if u.lvl == l then
				local done = P.done[u.id] or 0
				local b = button(body, ("%d. %s — %s   (%d)"):format(i, u.title, u.sub, done), done >= 3 and "gold" or (li < ci and "alt" or ""), function()
					unitMenu(i)
				end, { TextXAlignment = Enum.TextXAlignment.Left, TextSize = 16, Size = UDim2.new(1, 0, 0, 60) })
				local pb = new("Frame", { Parent = b, BackgroundColor3 = COL.dark, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 2), Size = UDim2.new(1, 0, 0, 6), BorderSizePixel = 0 })
				new("Frame", { Parent = pb, BackgroundColor3 = COL.gold, Size = UDim2.fromScale(math.min(1, done / 3), 1), BorderSizePixel = 0 })
			end
		end
	end
	local ll = 0
	for _, u in lang.units do ll += P.done[u.id] or 0 end
	button(body, "Рейд: " .. Items.BOSS[langKey()].n .. (ll >= 3 and "" or ("  (" .. ll .. "/3 уроків, або приєднайтесь до чужого)")), "red", function() startRaid() end)
	local m = P.miss[langKey()] or 0
	button(body, m > 0 and ("Повторення помилок (" .. m .. ")") or "Помилок поки немає", m > 0 and "alt" or "off", function()
		startLesson(0, true)
	end)
end

function unitMenu(i: number)
	local u = L().units[i]
	view = "unit"
	open(i .. ". " .. u.title)
	text(body, u.sub, 17, COL.mute)
	button(body, "Урок", "", function() startLesson(i) end)
	button(body, "Теорія і словник", "alt", function() theory(i) end)
	button(body, "Письмо з перевіркою ШІ", "alt", function() tutorView("write", "u" .. i) end)
	button(body, "Розмова на тему юніта", "red", function() tutorView("chat", "u" .. i) end)
	button(body, "Назад", "alt", home)
end

function theory(i: number)
	local lang = L()
	local u = lang.units[i]
	open(u.title)
	local c = card(body)
	text(c, u.theory, 17)
	local v = card(body, "Словник")
	for _, w in u.vocab do
		local b = button(v, w[1] .. "  —  " .. w[2], "alt", function()
			if lang.voice then Voice.say(w[1]) end
		end, { TextXAlignment = Enum.TextXAlignment.Left, FontFace = TXB, TextSize = 17, Size = UDim2.new(1, 0, 0, 44) })
		b.RichText = false
	end
	local s = card(body, "Фрази")
	for _, w in u.sents do
		button(s, w[1] .. "  —  " .. w[2], "alt", function()
			if lang.voice then Voice.say(w[1]) end
		end, { TextXAlignment = Enum.TextXAlignment.Left, FontFace = TX, TextSize = 16, Size = UDim2.new(1, 0, 0, 48) })
	end
	button(body, "Почати урок", "", function() startLesson(i) end)
	button(body, "Назад", "alt", function() unitMenu(i) end)
end

-- ---------- урок ----------
local TITLES = {
	pick = "Оберіть правильний переклад", match = "Знайдіть пари", listen_pick = "Що ви почули?", listen_type = "Запишіть, що чуєте",
	build = "Перекладіть, склавши речення", build_uk = "Перекладіть українською", fill = "Заповніть пропуск", write = "Напишіть переклад", speak = "Скажіть уголос",
}

local function setFoot(kind: string, msg: string?, btnText: string?, onClick: (() -> ())?)
	foot.Visible = true
	local tall = msg and (#msg > 140) or false
	foot.Size = UDim2.new(1, 0, 0, tall and 190 or 88)
	body.Size = UDim2.new(1, 0, 1, -52 - (tall and 190 or 88))
	foot.BackgroundColor3 = kind == "ok" and COL.good or kind == "no" and COL.bad or COL.bg2
	footMsg.Text = msg or ""
	footBtn.Text = btnText or "Перевірити"
	footBtn.BackgroundColor3 = kind == "no" and COL.cap or COL.moss
	footBtn.TextColor3 = kind == "no" and H("fff3ea") or H("132009")
	if LS then LS.footAction = onClick end
end
footBtn.Activated:Connect(function()
	if LS and LS.footAction then LS.footAction() end
end)

local function lessonHeader()
	if LS.raid then
		local st = LS.raidState
		local c = card(body)
		text(c, st and st.boss or "Бос", 13, COL.red, PX)
		bar(c, st and st.hp / st.max or 1, COL.cap, 18)
		local fighters = st and #st.fighters or 1
		text(c, ("Життя: %s%s   ·   Серія ×%d   ·   Бійців: %d"):format(string.rep("■ ", LS.hearts or 3), string.rep("□ ", 3 - (LS.hearts or 3)), LS.combo or 0, fighters), 16, COL.red, TXB)
	else
		bar(body, (LS.k - 1) / math.max(1, LS.n), COL.moss, 18)
	end
end

local function canSpeak(): boolean
	return Voice.micAvailable()
end

local function doCheck()
	if not LS or LS.state ~= "ask" or not LS.ans or LS.ans == "" then return end
	LS.state = "busy"
	local res = call(LS.raid and "raidAnswer" or "answer", { ans = LS.ans })
	if res.err or res.over then
		LS.state = "ask"
		setFoot("", res.err or "Рейд завершено", "На стежку", function() inLesson = false home() end)
		return
	end
	LS.state = "done"
	LS.hearts = res.hearts or LS.hearts
	LS.combo = res.combo or LS.combo
	for _, b in LS.optButtons or {} do
		b.btn.AutoButtonColor = false
		if b.val == res.correct then
			b.btn.BackgroundColor3 = COL.good
			b.stroke.Color = COL.moss
		elseif b.val == LS.ans and not res.ok then
			b.btn.BackgroundColor3 = COL.bad
			b.stroke.Color = COL.cap
		end
	end
	local nextFn = function()
		if LS.raid then
			if res.win or res.lose then return end
			local r = call("raidCurrent")
			if r.over or not r.ex then
				inLesson = false
				home()
				return
			end
			LS.ex = r.ex
			LS.raidState = r.state
			renderEx()
		else
			local r = call("next")
			if r.err then
				setFoot("no", r.err, "На стежку", function() inLesson = false home() end)
				return
			end
			if r.finished then
				inLesson = false
				local gui2 = nil
				open(r.mode == "review" and "Повторення завершено!" or "Урок пройдено!")
				local c = card(body)
				text(c, ("<font color=\"#ecd062\"><b>+%d XP</b></font>   ·   Точність %d%%   ·   Стрік %d"):format(r.gain, r.acc, r.streak), 22, COL.ink, TXB)
				if r.mode == "lesson" then
					button(body, "Розкажіть учителю про свій день", "red", function() tutorView("chat", "s:day") end)
					button(body, "Ще раз", "alt", function() startLesson(r.unit) end)
				end
				button(body, "На стежку", "", home)
				task.defer(showReward)
				return gui2
			end
			LS.ex = r.ex
			LS.k = r.k
			LS.n = r.n
			renderEx()
		end
	end
	local head2
	if res.ok then
		head2 = LS.raid and ("<b>Удар! −" .. tostring(res.dmg or 10) .. "</b>") or "<b>Чудово!</b>"
		local extra = res.diff and ("<br/>" .. res.diff) or (res.note and ("<br/>" .. esc(res.note)) or (res.uk and ("<br/>" .. esc(res.uk)) or ""))
		setFoot("ok", head2 .. extra, "Далі", nextFn)
	else
		head2 = LS.raid and "<b>Бос б'є у відповідь!</b>" or "<b>Майже!</b>"
		local msg = res.diff or (res.msg and esc(res.msg) or ("Правильно: " .. esc(tostring(res.correct or ""))))
		if res.diff and res.msg then msg = msg .. "<br/>" .. esc(res.msg) end
		setFoot("no", head2 .. "<br/>" .. msg .. (res.why and ("<br/><font color=\"#a6b68b\">" .. esc(res.why) .. "</font>") or ""), "Далі", nextFn)
	end
	if res.win then
		setFoot("ok", "<b>Бос переможений!</b> Скриня з нагородою вже ваша.", "На стежку", function() inLesson = false home() end)
	elseif res.lose then
		setFoot("no", "<b>Бос вистояв…</b> Спробуйте ще раз з друзями!", "На стежку", function() inLesson = false home() end)
	end
	if LS.raid and LS.raidState and res.dmg then
		LS.raidState.hp = math.max(0, LS.raidState.hp - res.dmg)
	end
end

local function setAns(v: string?)
	LS.ans = v
end

function renderEx()
	local e = LS.ex
	LS.ans = nil
	LS.state = "ask"
	LS.optButtons = {}
	open(LS.raid and "Рейд" or "Урок")
	lessonHeader()
	text(body, TITLES[e.t] or "", 13, COL.lichen, PX)
	setFoot("", "", "Перевірити", doCheck)
	local lang = Courses[LS.lang]
	local function listenRow(audio: string)
		local r = frame(body, { BackgroundTransparency = 1 })
		hlist(r, 10)
		local b1 = button(r, "Слухати", "red", function() Voice.say(audio) end)
		b1.Size = UDim2.fromOffset(150, 54)
		local b2 = button(r, "Повільно", "alt", function() Voice.say(audio, true) end)
		b2.Size = UDim2.fromOffset(150, 54)
	end
	local function options(list: { string })
		for _, o in list do
			local b = button(body, o, "alt", nil, { FontFace = TXB, TextSize = 19, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 54) })
			local st = b:FindFirstChildOfClass("UIStroke")
			table.insert(LS.optButtons, { btn = b, val = o, stroke = st })
			b.Activated:Connect(function()
				if LS.state ~= "ask" then return end
				for _, x in LS.optButtons do
					x.stroke.Color = COL.line
					x.btn.BackgroundColor3 = COL.card
				end
				st.Color = COL.lichen
				b.BackgroundColor3 = H("33491f")
				setAns(o)
				if LS.gap then LS.gap.Text = o end
				if e.t == "pick" and not e.say and lang.voice then Voice.say(o) end
			end)
		end
	end
	local function input(placeholder: string)
		local box = new("TextBox", {
			Parent = body, Size = UDim2.new(1, 0, 0, 90), Text = "", PlaceholderText = placeholder, ClearTextOnFocus = false, MultiLine = true,
			TextWrapped = true, FontFace = TXB, TextSize = 20, TextColor3 = COL.ink, PlaceholderColor3 = COL.mute, BackgroundColor3 = COL.dark,
			TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = nextOrder(),
		})
		stroke(box)
		pad(box, 10)
		box:GetPropertyChangedSignal("Text"):Connect(function() setAns(box.Text) end)
		return box
	end
	if e.t == "pick" then
		local r = frame(body, { BackgroundTransparency = 1 })
		hlist(r, 12)
		text(r, e.q, 26, COL.gold, TXB, { Size = UDim2.fromOffset(0, 40), AutomaticSize = Enum.AutomaticSize.X, TextWrapped = false })
		if e.say and lang.voice then
			local sb = button(r, "Слухати", "red", function() Voice.say(e.q) end)
			sb.Size = UDim2.fromOffset(130, 44)
			task.delay(0.3, function() Voice.say(e.q) end)
		end
		options(e.opts)
	elseif e.t == "listen_pick" then
		listenRow(e.audio)
		task.delay(0.3, function() Voice.say(e.audio) end)
		options(e.opts)
	elseif e.t == "listen_type" then
		listenRow(e.audio)
		task.delay(0.3, function() Voice.say(e.audio) end)
		input("Напишіть, що почули")
	elseif e.t == "fill" then
		local parts = string.split(e.q, "___")
		local q = text(body, esc(parts[1]) .. "<font color=\"#ecd062\"><u>  ?  </u></font>" .. esc(parts[2] or ""), 24, COL.ink, TXB)
		LS.gap = nil
		if e.uk and e.uk ~= "" then text(body, e.uk, 16, COL.mute) end
		options(e.opts)
		-- показ вибору у пропуску
		for _, x in LS.optButtons do
			x.btn.Activated:Connect(function()
				q.Text = esc(parts[1]) .. "<font color=\"#ecd062\"><u> " .. esc(x.val) .. " </u></font>" .. esc(parts[2] or "")
			end)
		end
	elseif e.t == "build" or e.t == "build_uk" then
		local r = frame(body, { BackgroundTransparency = 1 })
		hlist(r, 12)
		text(r, e.q, 22, e.t == "build_uk" and COL.gold or COL.ink, TXB, { Size = UDim2.new(1, -150, 0, 0) })
		if e.t == "build_uk" and lang.voice then
			local sb = button(r, "Слухати", "red", function() Voice.say(e.q) end)
			sb.Size = UDim2.fromOffset(130, 44)
		end
		local ansRow = frame(body, { BackgroundColor3 = COL.dark, Size = UDim2.new(1, 0, 0, 64), AutomaticSize = Enum.AutomaticSize.Y })
		stroke(ansRow, COL.line, 2)
		pad(ansRow, 8)
		hlist(ansRow, 8, true)
		local bank = frame(body, { BackgroundTransparency = 1 })
		hlist(bank, 8, true)
		local sel = {}
		local function upd()
			local words = {}
			for _, t in sel do table.insert(words, t.w) end
			setAns(table.concat(words, " "))
		end
		for _, w in e.tiles do
			local tb = button(bank, w, "alt", nil, { FontFace = TXB, TextSize = 19, Size = UDim2.fromOffset(0, 46), AutomaticSize = Enum.AutomaticSize.X })
			tb.Activated:Connect(function()
				if LS.state ~= "ask" or not tb.Visible then return end
				tb.Visible = false
				local item = { w = w }
				local cb = button(ansRow, w, "alt", nil, { FontFace = TXB, TextSize = 19, Size = UDim2.fromOffset(0, 46), AutomaticSize = Enum.AutomaticSize.X })
				item.btn = cb
				table.insert(sel, item)
				cb.Activated:Connect(function()
					if LS.state ~= "ask" then return end
					cb:Destroy()
					tb.Visible = true
					local i = table.find(sel, item)
					if i then table.remove(sel, i) end
					upd()
				end)
				upd()
			end)
		end
	elseif e.t == "write" then
		text(body, e.q, 22, COL.ink, TXB)
		input("Напишіть " .. string.lower(lang.name) .. "...")
	elseif e.t == "speak" then
		local r = frame(body, { BackgroundTransparency = 1 })
		hlist(r, 12)
		text(r, e.a, 24, COL.gold, TXB, { Size = UDim2.new(1, -150, 0, 0) })
		local sb = button(r, "Слухати", "red", function() Voice.say(e.a) end)
		sb.Size = UDim2.fromOffset(130, 44)
		text(body, e.uk, 16, COL.mute)
		local heard = text(body, "", 20, COL.lichen, TXB)
		if canSpeak() then
			local stopFn = nil
			local mic
			mic = button(body, "Говорити (до 10 с)", "", function()
				if stopFn then stopFn() stopFn = nil return end
				stopFn = Voice.listen(function(t)
					heard.Text = esc(t)
					setAns(t)
				end, function(st)
					if not mic.Parent then return end
					mic.Text = st == "listening" and "Слухаю… натисніть, щоб зупинити" or st == "error" and "Мікрофон недоступний" or "Говорити (до 10 с)"
					mic.BackgroundColor3 = st == "listening" and COL.cap or COL.moss
					if st ~= "listening" then stopFn = nil end
				end)
			end)
			if lang.approx then
				text(body, "Розпізнавання англійське — вимовляйте за правилами англійської.", 15, COL.mute)
			end
		else
			text(body, "Голосовий чат вимкнено для вашого акаунта (потрібно 13+ і верифікація). Можна пропустити це завдання.", 16, COL.mute)
		end
		button(body, "Не можу говорити зараз", "alt", function()
			if LS.raid then return end
			call("skip")
			local r = call("next")
			if r.finished then
				inLesson = false
				home()
				return
			end
			if r.ex then
				LS.ex = r.ex
				LS.k = r.k
				LS.n = r.n
				renderEx()
			end
		end)
	elseif e.t == "match" then
		local grid = frame(body, { BackgroundTransparency = 1 })
		new("UIGridLayout", { Parent = grid, CellSize = UDim2.new(0.5, -6, 0, 52), CellPadding = UDim2.fromOffset(12, 10), SortOrder = Enum.SortOrder.LayoutOrder })
		local right = {}
		for _, p in e.pairs do table.insert(right, p[2]) end
		for i = #right, 2, -1 do
			local j = math.random(1, i)
			right[i], right[j] = right[j], right[i]
		end
		local L1, R1 = nil, nil
		local left = #e.pairs
		local function try()
			if not L1 or not R1 then return end
			local a, b = L1, R1
			L1, R1 = nil, nil
			if a.pair[2] == b.val then
				for _, x in { a, b } do
					x.btn.BackgroundColor3 = COL.good
					x.btn.AutoButtonColor = false
					x.done = true
				end
				left -= 1
				if left == 0 then
					setAns("done")
					LS.state = "ask"
					doCheck()
				end
			else
				for _, x in { a, b } do x.btn.BackgroundColor3 = COL.bad end
				task.delay(0.45, function()
					for _, x in { a, b } do
						if not x.done then x.btn.BackgroundColor3 = COL.card end
					end
				end)
			end
		end
		for i, p in e.pairs do
			local lb = button(grid, p[1], "alt", nil, { FontFace = TXB, TextSize = 18 })
			lb.LayoutOrder = i * 2
			local lo = { btn = lb, pair = p }
			lb.Activated:Connect(function()
				if lo.done then return end
				L1 = lo
				lb.BackgroundColor3 = H("33491f")
				if lang.voice then Voice.say(p[1]) end
				try()
			end)
			local rb = button(grid, right[i], "alt", nil, { FontFace = TXB, TextSize = 18 })
			rb.LayoutOrder = i * 2 + 1
			local ro = { btn = rb, val = right[i] }
			rb.Activated:Connect(function()
				if ro.done then return end
				R1 = ro
				rb.BackgroundColor3 = H("33491f")
				try()
			end)
		end
		foot.Visible = false
		body.Size = UDim2.new(1, 0, 1, -52)
	end
end

function startLesson(unit: number, review: boolean?)
	local res = call("startLesson", { lang = langKey(), unit = unit, review = review })
	if res.err then
		open("Урок")
		text(body, res.err, 18)
		button(body, "На стежку", "", home)
		return
	end
	inLesson = true
	LS = { ex = res.ex, k = res.k, n = res.n, lang = res.lang, raid = false }
	view = "lesson"
	renderEx()
end

function startRaid()
	local res = call("raidJoin", { lang = langKey() })
	if res.err then
		open("Рейд")
		text(body, res.err, 18)
		button(body, "На стежку", "", home)
		return
	end
	inLesson = true
	LS = { ex = res.ex, k = 1, n = 1, lang = res.lang, raid = true, raidState = res.state, hearts = res.hearts, combo = res.combo }
	view = "lesson"
	renderEx()
end

-- ---------- спікінг і ШІ-вчитель ----------
function speakView()
	view = "speak"
	open("Спікінг")
	langTabs(body, speakView)
	text(body, "Розмова з ШІ-вчителем: до " .. 8 .. " реплік, потім підсумок з оцінкою й новими словами. Мовлення розпізнається англійською (13+ з увімкненим голосом); можна й друкувати.", 16, COL.mute)
	local c1 = card(body, "Теми для розмови")
	for _, t in Items.TOPICS do
		if not t.rp then
			button(c1, t.t .. " — " .. t.d, "alt", function() tutorView("chat", "s:" .. t.id) end, { FontFace = TXB, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 56) })
		end
	end
	local c2 = card(body, "Рольові ситуації")
	for _, t in Items.TOPICS do
		if t.rp then
			button(c2, t.t .. " — " .. t.d, "alt", function() tutorView("chat", "s:" .. t.id) end, { FontFace = TXB, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 56) })
		end
	end
	local c3 = card(body, "За темами юнітів")
	for i, u in L().units do
		button(c3, u.title .. " — " .. u.sub, "alt", function() tutorView("chat", "u" .. i) end, { FontFace = TXB, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, Size = UDim2.new(1, 0, 0, 56) })
	end
end

local function fixesText(list: { any }?): string
	local out = {}
	for _, f in list or {} do
		if type(f) == "table" and (f.better or f.right) then
			table.insert(out, ("<font color=\"#ff9d84\"><s>%s</s></font> → <font color=\"#c3d98a\">%s</font>\n<font color=\"#a6b68b\">%s</font>"):format(esc(f.said or f.wrong or ""), esc(f.better or f.right or ""), esc(f.why or "")))
		end
	end
	return table.concat(out, "\n")
end

function tutorView(mode: string, key: string)
	view = "tutor"
	inLesson = false
	T = { mode = mode, key = key, level = curLvl(), log = {}, turns = 0, max = 8, busy = false }
	local lang = L()
	local title = "Розмова"
	if key:sub(1, 1) == "u" then
		local u = lang.units[tonumber(key:sub(2)) or 1]
		title = u.title
	else
		for _, t in Items.TOPICS do
			if "s:" .. t.id == key then title = t.t end
		end
	end
	open((mode == "write" and "Письмо · " or "Спікінг · ") .. title)
	local cfg = frame(body, { BackgroundTransparency = 1 })
	hlist(cfg, 8)
	text(cfg, "Рівень:", 15, COL.mute, TX, { Size = UDim2.fromOffset(64, 40), AutomaticSize = Enum.AutomaticSize.None })
	local lvBtns = {}
	for _, lv in Courses.LVLS do
		local b = button(cfg, lv, lv == T.level and "gold" or "alt", nil)
		b.Size = UDim2.fromOffset(58, 40)
		lvBtns[lv] = b
		b.Activated:Connect(function()
			T.level = lv
			for k, x in lvBtns do x.BackgroundColor3 = k == lv and COL.gold or COL.card end
		end)
	end
	if mode == "write" then
		local u = lang.units[tonumber(key:sub(2)) or 1]
		local c = card(body, "Завдання")
		text(c, u.write, 17)
	end
	local chat = frame(body, { BackgroundTransparency = 1 })
	vlist(chat, 10)
	local function bubble(s: string, me: boolean, color: Color3?)
		local f = frame(chat, { BackgroundColor3 = me and H("2f4520") or COL.bg2 })
		stroke(f, color or (me and COL.mossd or COL.line), 3)
		pad(f, 12)
		vlist(f, 6)
		text(f, s, 18, COL.ink, me and TX or TXB)
		return f
	end
	local inputBox = new("TextBox", {
		Parent = body, Size = UDim2.new(1, 0, 0, mode == "write" and 140 or 70), Text = "", PlaceholderText = mode == "write" and "Ваш текст..." or "Ваша відповідь...",
		ClearTextOnFocus = false, MultiLine = true, TextWrapped = true, FontFace = TX, TextSize = 19, TextColor3 = COL.ink, PlaceholderColor3 = COL.mute,
		BackgroundColor3 = COL.dark, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 9000,
	})
	stroke(inputBox)
	pad(inputBox, 10)
	local row = frame(body, { BackgroundTransparency = 1, LayoutOrder = 9001 })
	hlist(row, 10)
	local sendBtn, micBtn, finBtn
	local function aiBubble(r: any)
		local f = bubble("", false)
		f:FindFirstChildOfClass("TextLabel"):Destroy()
		local fx = fixesText(r.corrections)
		if fx ~= "" then text(f, fx, 16) end
		text(f, esc(r.reply or ""), 20, COL.ink, TXB)
		local tr = text(f, esc(r.reply_uk or ""), 15, COL.mute)
		tr.Visible = false
		if r.tip and r.tip ~= "" then text(f, esc(r.tip), 15, COL.gold) end
		local br = frame(f, { BackgroundTransparency = 1 })
		hlist(br, 8)
		local function mini(s: string, fn: () -> ())
			local b = button(br, s, "alt", fn)
			b.Size = UDim2.fromOffset(130, 36)
			b.TextSize = 14
		end
		if lang.voice then
			mini("Слухати", function() Voice.say(r.reply or "") end)
			mini("Повільно", function() Voice.say(r.reply or "", true) end)
		end
		mini("Переклад", function() tr.Visible = not tr.Visible end)
		if lang.voice and r.reply and r.reply ~= "" then Voice.say(r.reply) end
	end
	local function setBusy(b: boolean)
		T.busy = b
		sendBtn.Text = b and "..." or (mode == "write" and "Перевірити" or "Надіслати")
		if finBtn then finBtn.Visible = mode == "chat" and T.turns >= 2 and not b end
	end
	local function send()
		local s = inputBox.Text:match("^%s*(.-)%s*$")
		if T.busy or s == "" then return end
		bubble(esc(s), true)
		inputBox.Text = ""
		setBusy(true)
		if mode == "write" then
			local r = call("writeReview", { lang = langKey(), unit = tonumber(key:sub(2)) or 1, level = T.level, text = s })
			if r.err then
				bubble(esc(r.err), false, COL.cap)
			else
				local f = bubble(("<font color=\"#ecd062\"><b>%s/10</b></font>\n%s"):format(tostring(r.score), esc(r.corrected or "")), false)
				local fx = fixesText(r.errors)
				if fx ~= "" then text(f, fx, 16) end
				if r.praise ~= "" then text(f, esc(r.praise), 15, COL.gold) end
				if r.next ~= "" then text(f, esc(r.next), 15, COL.mute) end
			end
		else
			local r = call("tutorSay", { text = s })
			if r.err then
				bubble(esc(r.err), false, COL.cap)
			else
				T.turns = r.turns or T.turns + 1
				aiBubble(r)
			end
		end
		setBusy(false)
		task.wait()
		body.CanvasPosition = Vector2.new(0, body.AbsoluteCanvasSize.Y)
	end
	sendBtn = button(row, mode == "write" and "Перевірити" or "Надіслати", "", send)
	sendBtn.Size = UDim2.fromOffset(190, 50)
	if canSpeak() then
		local stopFn = nil
		micBtn = button(row, "Говорити", "red", function()
			if stopFn then stopFn() stopFn = nil return end
			local base = inputBox.Text
			stopFn = Voice.listen(function(t)
				inputBox.Text = (base .. " " .. t):match("^%s*(.-)%s*$")
			end, function(st)
				if not micBtn.Parent then return end
				micBtn.Text = st == "listening" and "Стоп" or "Говорити"
				if st ~= "listening" then
					stopFn = nil
					if st == "idle" and mode == "chat" and inputBox.Text ~= "" then send() end
				end
			end)
		end)
		micBtn.Size = UDim2.fromOffset(160, 50)
	end
	if mode == "chat" then
		finBtn = button(body, "Завершити й отримати підсумок", "gold", function()
			if T.busy then return end
			setBusy(true)
			local r = call("tutorSummary")
			setBusy(false)
			if r.err then
				bubble(esc(r.err), false, COL.cap)
				return
			end
			local words = {}
			for _, w in r.words or {} do
				if type(w) == "table" then table.insert(words, esc(tostring(w.t or "")) .. " — " .. esc(tostring(w.uk or ""))) end
			end
			local f = bubble(("<font color=\"#ecd062\"><b>Підсумок: %s/10</b></font>\n%s"):format(tostring(r.score), esc(r.summary or "")), false, COL.gold)
			local fx = fixesText(r.mistakes)
			if fx ~= "" then text(f, fx, 16) end
			if #words > 0 then text(f, "Нові слова: " .. table.concat(words, "; "), 16, COL.gold) end
			inputBox.Visible = false
			row.Visible = false
			finBtn.Visible = false
			button(body, "На стежку", "", home, { LayoutOrder = 9003 })
			task.defer(showReward)
		end)
		finBtn.LayoutOrder = 9002
		finBtn.Visible = false
		-- перша репліка вчителя
		task.spawn(function()
			setBusy(true)
			local r = call("tutorStart", { lang = langKey(), key = key, level = T.level })
			setBusy(false)
			if r.err then
				bubble(esc(r.err), false, COL.cap)
			else
				aiBubble(r)
			end
		end)
	end
	button(body, "Назад", "alt", home, { LayoutOrder = 9004 })
end

-- ---------- квести, герой, крамниця ----------
function questView()
	view = "quests"
	open("Квести")
	local npc = card(body, "Мудрий Мухомор")
	text(npc, "Ось твої контракти на сьогодні, мандрівнику. Виконай усі три — і отримаєш скриню мудреця.", 17)
	local c = card(body, "Денні контракти")
	for i, q in P.quests do
		text(c, esc(q.tx), 18, COL.ink, TXB)
		bar(c, q.prog / q.n, COL.moss, 12)
		text(c, ("%d/%d · +%d жолудів · +%d XP %s"):format(q.prog, q.n, q.ac, q.sxp, Items.SK[q.sk]), 15, COL.mute)
		button(c, q.claimed and "Отримано" or "Забрати", q.claimed and "off" or (q.prog >= q.n and "gold" or "off"), function()
			call("claim", { i = i })
			questView()
		end)
	end
	local allClaimed = true
	for _, q in P.quests do if not q.claimed then allClaimed = false end end
	button(c, "Інші контракти · 10 жолудів", (P.rerolled or P.acorns < 10 or allClaimed) and "off" or "alt", function()
		call("reroll")
		questView()
	end)
	text(c, P.bonus and "Скриню мудреця отримано" or "Усі три → скриня мудреця", 15, COL.mute)
	local w = card(body, "Тижневий похід")
	text(w, "Пройдіть 10 уроків за тиждень", 18, COL.ink, TXB)
	bar(w, math.min(1, P.wk.lessons / 10), COL.moss, 12)
	text(w, math.min(10, P.wk.lessons) .. "/10 · Велика скриня", 15, COL.mute)
	button(w, P.wk.claimed and "Отримано" or "Забрати", (P.wk.lessons >= 10 and not P.wk.claimed) and "gold" or "off", function()
		call("claimWeek")
		questView()
	end)
	local r = card(body, "Рейд")
	text(r, Items.BOSS[langKey()].n .. ": мішані завдання з усіх юнітів. Усі гравці на арені б'ють одного боса, у кожного 3 життя. Серія влучань б'є сильніше. Перемога — велика скриня.", 16)
	button(r, "В бій", "red", function() startRaid() end)
end

local function eqItems()
	local o = {}
	for slot, id in P.eq or {} do
		if Items.IT[id] then o[slot] = Items.IT[id] end
	end
	return o
end

function creator(first: boolean)
	view = "create"
	local d = table.clone(P.av or { name = "", sex = "f", skin = 0, hair = 0, hairCol = 0, eyes = 0, outfit = 0, top = 0 })
	local function draw()
		open(first and "Створіть персонажа" or "Вигляд персонажа")
		local top = frame(body, { BackgroundTransparency = 1 })
		hlist(top, 14)
		local holder = frame(top, { BackgroundTransparency = 1, Size = UDim2.fromOffset(176, 176), AutomaticSize = Enum.AutomaticSize.None })
		PixelAvatar.mount(holder, 176, function() return { av = d, items = first and {} or eqItems(), idle = "breathe" } end)
		local right = frame(top, { BackgroundTransparency = 1, Size = UDim2.new(1, -200, 0, 0) })
		vlist(right, 8)
		text(right, "Ім'я", 15, COL.mute)
		local nameBox = new("TextBox", { Parent = right, Size = UDim2.new(1, 0, 0, 46), Text = d.name or "", PlaceholderText = "Як вас звати?", ClearTextOnFocus = false,
			FontFace = TXB, TextSize = 19, TextColor3 = COL.ink, PlaceholderColor3 = COL.mute, BackgroundColor3 = COL.dark, LayoutOrder = nextOrder() })
		stroke(nameBox)
		pad(nameBox, 8)
		nameBox:GetPropertyChangedSignal("Text"):Connect(function() d.name = nameBox.Text:sub(1, 18) end)
		text(right, "Стать", 15, COL.mute)
		local sx = frame(right, { BackgroundTransparency = 1 })
		hlist(sx, 8, true)
		for _, o in { { "f", "Жіноча" }, { "m", "Чоловіча" } } do
			local b = button(sx, o[2], d.sex == o[1] and "gold" or "alt", function() d.sex = o[1]; draw() end)
			b.Size = UDim2.fromOffset(130, 44)
		end
		local function opts(title: string, names: { string }, key: string)
			text(body, title, 15, COL.mute)
			local r = frame(body, { BackgroundTransparency = 1 })
			hlist(r, 8, true)
			for i, n in names do
				local b = button(r, n, d[key] == i - 1 and "gold" or "alt", function() d[key] = i - 1; draw() end)
				b.Size = UDim2.fromOffset(0, 44)
				b.AutomaticSize = Enum.AutomaticSize.X
			end
		end
		local function swatches(title: string, cols: { string }, key: string)
			text(body, title, 15, COL.mute)
			local r = frame(body, { BackgroundTransparency = 1 })
			hlist(r, 8, true)
			for i, c in cols do
				local b = new("TextButton", { Parent = r, Size = UDim2.fromOffset(44, 44), Text = "", BackgroundColor3 = Color3.fromHex(c), LayoutOrder = nextOrder() })
				stroke(b, d[key] == i - 1 and COL.gold or COL.line, d[key] == i - 1 and 4 or 3)
				b.Activated:Connect(function() d[key] = i - 1; draw() end)
			end
		end
		opts("Зачіска", PixelAvatar.HAIR[d.sex], "hair")
		swatches("Колір волосся", PixelAvatar.HAIRCOL, "hairCol")
		swatches("Колір шкіри", PixelAvatar.SKIN, "skin")
		swatches("Колір очей", PixelAvatar.EYECOL, "eyes")
		opts("Базовий одяг", PixelAvatar.OUTFITS, "outfit")
		swatches("Колір одягу", PixelAvatar.TOPCOL, "top")
		button(body, first and "Почати навчання" or "Зберегти", "gold", function()
			if d.name == "" then d.name = "Мандрівник" end
			call("setAv", { av = d })
			if first then home() else heroView() end
		end)
		if not first then button(body, "Скасувати", "alt", function() heroView() end) end
	end
	draw()
end

function heroView()
	view = "hero"
	open("Мій профіль")
	local top = card(body)
	local row = frame(top, { BackgroundTransparency = 1 })
	hlist(row, 14)
	local holder = frame(row, { BackgroundTransparency = 1, Size = UDim2.fromOffset(176, 176), AutomaticSize = Enum.AutomaticSize.None })
	PixelAvatar.mount(holder, 176, function() return { av = P.av or {}, items = eqItems(), idle = P.idle or "breathe" } end)
	local info = frame(row, { BackgroundTransparency = 1, Size = UDim2.new(1, -200, 0, 0) })
	vlist(info, 6)
	text(info, esc((P.av and P.av.name) or "Мандрівник"), 24, COL.ink, PX)
	text(info, "Загальний рівень " .. Items.totalLvl(P.skills), 16, COL.lichen, PX)
	button(info, "Змінити вигляд", "alt", function() creator(false) end)
	text(top, "Idle-анімація", 14, COL.gold, PX)
	local ir = frame(top, { BackgroundTransparency = 1 })
	hlist(ir, 8, true)
	local IDESC = { breathe = "", wave = "рівень 10", read = "5 контрактів", hop = "рівень 20", dance = "15 контрактів", sleep = "тижневий похід", magic = "перемога над босом", float = "рівень 30" }
	for _, i in Items.IDLES do
		local has = table.find(P.idles or { "breathe" }, i.id) ~= nil
		local b = button(ir, has and i.n or (i.n .. " · " .. IDESC[i.id]), (P.idle or "breathe") == i.id and "gold" or (has and "alt" or "off"), function()
			call("setIdle", { id = i.id })
			heroView()
		end)
		b.Size = UDim2.fromOffset(0, 42)
		b.AutomaticSize = Enum.AutomaticSize.X
		b.TextSize = 15
	end
	local s = card(body, "Загальний рівень " .. Items.totalLvl(P.skills))
	text(s, ("Жолуді: %d · XP: %d · Найкращий стрік: %d"):format(P.acorns, P.xp, P.best), 16, COL.mute)
	local grid = frame(s, { BackgroundTransparency = 1 })
	new("UIGridLayout", { Parent = grid, CellSize = UDim2.new(0.5, -6, 0, 84), CellPadding = UDim2.fromOffset(12, 10), SortOrder = Enum.SortOrder.LayoutOrder })
	for _, k in Items.SK_ORDER do
		local x = P.skills[k] or 0
		local l = Items.lvl(x)
		local a, b = Items.XPT[l], Items.XPT[l + 1] or (Items.XPT[l] + 1)
		local f = new("Frame", { Parent = grid, BackgroundColor3 = COL.bg, LayoutOrder = nextOrder(), BorderSizePixel = 0 })
		stroke(f, COL.line, 2)
		pad(f, 8)
		vlist(f, 4)
		text(f, ("%s  <font color=\"#ecd062\"><b>%d</b></font>"):format(Items.SK[k], l), 17, COL.ink, TXB)
		bar(f, l >= 99 and 1 or (x - a) / (b - a), COL.moss, 10)
		text(f, x .. " / " .. b .. " XP", 13, COL.mute)
	end
	local inv = card(body, "Спорядження · торкніться, щоб вдягти або зняти")
	if #P.inv == 0 then
		text(inv, "Предметів ще немає — пройдіть урок, щоб отримати перший.", 16, COL.mute)
	end
	for _, id in P.inv do
		local it = Items.IT[id]
		if it then
			local on = P.eq[it.s] == id
			local rowf = frame(inv, { BackgroundColor3 = on and H("33491f") or COL.bg })
			stroke(rowf, on and COL.gold or COL.line, 3)
			pad(rowf, 8)
			hlist(rowf, 12)
			swatch(rowf, id, 44)
			text(rowf, ("<b>%s</b>\n<font color=\"#%s\">%s</font> · %s"):format(esc(it.n), Items.RCOL[it.r + 1], Items.RAR[it.r + 1], Items.SLOTN[it.s]), 16, COL.ink, TX, { Size = UDim2.new(1, -200, 0, 0) })
			local b = button(rowf, on and "Зняти" or "Вдягти", on and "alt" or "", function()
				call("equip", { id = id })
				heroView()
			end)
			b.Size = UDim2.fromOffset(110, 44)
		end
	end
	local a = card(body, "Ачівки")
	for _, x in Items.ACH do
		local got = P.ach[x.id] ~= nil
		text(a, ("%s <b>%s</b>\n<font color=\"#a6b68b\">%s%s</font>"):format(got and "<font color=\"#ecd062\">■</font>" or "<font color=\"#3e5a2a\">■</font>", esc(x.n), esc(x.d), x.it and (" · " .. esc(Items.IT[x.it].n)) or ""), 16)
	end
	local lv = card(body, "Предмети за рівні навичок")
	for _, u in Items.LVLIT do
		local got = table.find(P.inv, u.id) ~= nil
		text(lv, ("%s %s — %s %d"):format(got and "<font color=\"#ecd062\">■</font>" or "<font color=\"#3e5a2a\">■</font>", esc(Items.IT[u.id].n), Items.SK[u.sk], u.l), 16)
	end
	text(body, "Аватар-заготовка: предмети з'являються прямо на вашому персонажі в грі й закріплені за слотами — їх легко перенести на власного персонажа.", 15, COL.mute)
end

function shopView()
	view = "shop"
	open("Крамниця")
	text(body, ("Жолуді: <font color=\"#d9a35a\"><b>%d</b></font>. Заробляйте їх уроками, контрактами, рейдами й ачівками."):format(P.acorns), 17)
	for _, id in Items.SHOP do
		local it = Items.IT[id]
		local own = it.s == "use" and P.freezes >= 2 or table.find(P.inv, id) ~= nil
		local rowf = frame(body, { BackgroundColor3 = COL.bg2 })
		stroke(rowf)
		pad(rowf, 10)
		hlist(rowf, 12)
		swatch(rowf, id, 48)
		text(rowf, ("<b>%s</b>\n<font color=\"#%s\">%s</font>%s"):format(esc(it.n), Items.RCOL[it.r + 1], it.s == "use" and ("Є: " .. P.freezes .. "/2") or Items.SLOTN[it.s], it.d and ("\n<font color=\"#a6b68b\">" .. esc(it.d) .. "</font>") or ""), 16, COL.ink, TX, { Size = UDim2.new(1, -200, 0, 0) })
		local b = button(rowf, own and "Є" or tostring(it.price), (own or P.acorns < (it.price or 0)) and "off" or "gold", function()
			local r = call("buy", { id = id })
			if r.err then
				table.insert(RQ, { title = "Крамниця", text = r.err })
				task.defer(showReward)
			end
			shopView()
		end)
		b.Size = UDim2.fromOffset(110, 48)
	end
	local tr = card(body, "Трофеї рейдів")
	for _, id in Items.RAID do
		local got = table.find(P.inv, id) ~= nil
		text(tr, ("%s %s · <font color=\"#%s\">%s</font>"):format(got and "<font color=\"#ecd062\">■</font>" or "<font color=\"#3e5a2a\">■</font>", esc(Items.IT[id].n), Items.RCOL[Items.IT[id].r + 1], Items.RAR[Items.IT[id].r + 1]), 16)
	end
end

-- ---------- навігація ----------
local NAV = {
	{ "Стежка", function() home() end },
	{ "Спікінг", function() speakView() end },
	{ "Квести", function() questView() end },
	{ "Профіль", function() heroView() end },
	{ "Крамниця", function() shopView() end },
}
for _, n in NAV do
	local b = button(nav, n[1], "alt", function()
		if not P then return end
		if inLesson then
			if LS and LS.raid then call("raidLeave") else call("quit") end
			inLesson = false
		end
		n[2]()
	end)
	b.Size = UDim2.fromOffset(0, 42)
	b.AutomaticSize = Enum.AutomaticSize.X
	b.TextSize = 15
end

Push.OnClientEvent:Connect(function(kind: string, a: any, b: any)
	if kind == "open" and P then
		if inLesson then return end
		if type(a) == "string" and a:sub(1, 5) == "lang:" then
			call("setLang", { lang = a:sub(6) })
			home()
		elseif a == "quests" then questView()
		elseif a == "shop" then shopView()
		elseif a == "speak" then speakView()
		elseif a == "raid" then startRaid() end
	elseif kind == "profile" then
		P = a
		updateHud()
		for _, r in b or {} do table.insert(RQ, r) end
		if not inLesson then showReward() end
	elseif kind == "raid" then
		if LS and LS.raid and a then
			LS.raidState = a
			if view == "lesson" and LS.state == "ask" then
				-- оновити лише смугу здоров'я, не скидаючи відповідь
				local first = nil
				for _, c in body:GetChildren() do
					if c:IsA("Frame") and (not first or c.LayoutOrder < first.LayoutOrder) then first = c end
				end
				if first then
					local bars = {}
					for _, d in first:GetChildren() do
						if d:IsA("Frame") then table.insert(bars, d) end
					end
					local fill = bars[1] and bars[1]:FindFirstChildOfClass("Frame")
					if fill then fill.Size = UDim2.fromScale(math.clamp(a.hp / a.max, 0, 1), 1) end
				end
			end
		end
	elseif kind == "raidEnd" then
		if LS and LS.raid and inLesson then
			if a.win then
				setFoot("ok", "<b>Бос переможений!</b> Ваших влучань: " .. a.hits .. ". Скриня вже ваша.", "На стежку", function() inLesson = false home() end)
			else
				setFoot("no", "<b>Бос вистояв…</b> Влучань: " .. a.hits .. ". Спробуйте ще раз разом з друзями!", "На стежку", function() inLesson = false home() end)
			end
			LS.state = "end"
		end
	end
end)

UIS.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.Return and inLesson and LS and LS.footAction and foot.Visible then
		LS.footAction()
	end
end)

-- ---------- старт ----------
task.spawn(function()
	local offset = os.difftime(os.time(), os.time(os.date("!*t") :: any)) / 60
	local res = call("init", { tz = offset })
	if res.profile then
		updateHud()
		if not P.av then
			creator(true)
			return
		end
		home()
		local intro = card(body)
		text(intro, "Ласкаво просимо до Мохомови! Ходіть лісом: гриби-хатинки — школи мов, Мудрий Мухомор дає контракти, Сова-вчителька чекає на розмову, а на арені позаду — спільний рейд на боса. Або просто користуйтесь меню внизу.", 16, COL.mute)
		intro.LayoutOrder = -1
	end
end)
