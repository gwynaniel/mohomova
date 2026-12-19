-- Піксельний аватар — той самий малюнок і анімації, що в застосунку (www/avatar.js), для Roblox GUI.
local A = {}
local W, H = 44, 44

A.SKIN = { "#f2d3b1", "#e0b088", "#b97f55", "#7a4f32", "#9cc07a" }
A.HAIRCOL = { "#5a3a1e", "#1f1810", "#e0b65a", "#b0473a", "#5e8436", "#d6d6e6" }
A.EYECOL = { "#6a4426", "#3a6ab0", "#4a8a3a", "#7a8494", "#c9952e", "#8a4ab0" }
A.TOPCOL = { "#86ad52", "#d4573b", "#4a7fb0", "#c9a44a", "#8a6a44", "#7a4a9a" }
A.HAIR = { f = { "Довге пряме", "Хвостик", "Кучеряве каре" }, m = { "Коротка стрижка", "Скуйовджене", "Пучок" } }
A.OUTFITS = { "Туніка мандрівника", "Комбінезон фермера", "Сукня травниці" }
A.IDLES = {
	{ id = "breathe", n = "Спокій", d = "Є з самого початку" },
	{ id = "wave", n = "Помах рукою", d = "Загальний рівень 10" },
	{ id = "read", n = "Читання", d = "5 виконаних контрактів" },
	{ id = "hop", n = "Підстрибування", d = "Загальний рівень 20" },
	{ id = "dance", n = "Танець", d = "15 виконаних контрактів" },
	{ id = "sleep", n = "Дрімота", d = "Тижневий похід" },
	{ id = "magic", n = "Чари", d = "Перемога над босом" },
	{ id = "float", n = "Левітація", d = "Загальний рівень 30" },
}

local cache = {}
local function col(h: string): Color3
	local c = cache[h]
	if not c then
		c = Color3.fromHex(h)
		cache[h] = c
	end
	return c
end
local function shade(h: string, k: number): string
	local c = col(h)
	local function f(v) return math.clamp(math.round(v * 255 * k), 0, 255) end
	return string.format("#%02x%02x%02x", f(c.R), f(c.G), f(c.B))
end
A.shade = shade

-- буфер пікселів
local buf: { [number]: string | false } = {}
local alphaBuf: { [number]: number } = {}
local OX, OY, ALPHA = 0, 0, 0
local SHADOW = "SHADOW"

local function P(c: string, x: number, y: number, w: number?, h: number?)
	x = math.floor(x + OX)
	y = math.floor(y + OY)
	for yy = y, y + (h or 1) - 1 do
		if yy >= 0 and yy < H then
			for xx = x, x + (w or 1) - 1 do
				if xx >= 0 and xx < W then
					local i = yy * W + xx + 1
					buf[i] = c
					alphaBuf[i] = ALPHA
				end
			end
		end
	end
end
local function box(c: string, x, y, w, h)
	local o = shade(c, 0.55)
	P(o, x - 1, y, w + 2, h)
	P(o, x, y - 1, w, h + 2)
	P(c, x, y, w, h)
end
local function inset(i, h, r)
	if i < r then return r - i end
	if i > h - 1 - r then return i - (h - 1 - r) end
	return 0
end
local function blob(c: string, x, y, w, h, r, topOnly: boolean?)
	local o = shade(c, 0.55)
	for k = 0, h - 1 do
		local n = (topOnly and k > h / 2) and 0 or inset(k, h, r)
		P(o, x + n - 1, y + k, w - 2 * n + 2, 1)
	end
	local n0 = inset(0, h, r)
	P(o, x + n0, y - 1, w - 2 * n0, 1)
	local n1 = topOnly and 0 or inset(h - 1, h, r)
	P(o, x + n1, y + h, w - 2 * n1, 1)
	for k = 0, h - 1 do
		local n = (topOnly and k > h / 2) and 0 or inset(k, h, r)
		P(c, x + n, y + k, w - 2 * n, 1)
	end
end

-- волосся
local function hairBack(av, by)
	local c = A.HAIRCOL[(av.hairCol or 0) + 1]
	if av.sex == "f" and av.hair == 0 then blob(c, 12, 10 + by, 14, 14, 2) end
	if av.sex == "f" and av.hair == 2 then blob(c, 12, 10 + by, 14, 8, 2) end
end
local function hairFront(av, by)
	local c = A.HAIRCOL[(av.hairCol or 0) + 1]
	local d, l = shade(c, 0.75), shade(c, 1.25)
	local h = av.hair or 0
	if av.sex == "f" then
		if h == 0 then blob(c, 13, 6 + by, 12, 4, 2, true); P(c, 13, 10 + by, 2, 5); P(c, 23, 10 + by, 2, 5); P(l, 15, 7 + by, 4, 1); P(d, 19, 9 + by, 4, 1) end
		if h == 1 then blob(c, 13, 6 + by, 12, 4, 2, true); P(c, 13, 10 + by, 1, 3); P(c, 24, 10 + by, 1, 2); blob(c, 26, 9 + by, 3, 7, 1); P("#d4573b", 25, 9 + by, 1, 2); P(l, 15, 7 + by, 5, 1) end
		if h == 2 then blob(c, 12, 5 + by, 14, 5, 2, true); P(c, 12, 10 + by, 2, 6); P(c, 24, 10 + by, 2, 6); P(d, 14, 5 + by, 1, 1); P(d, 17, 5 + by, 1, 1); P(d, 21, 5 + by, 1, 1); P(l, 15, 7 + by, 2, 1); P(l, 19, 6 + by, 2, 1) end
	else
		if h == 0 then blob(c, 13, 6 + by, 12, 3, 2, true); P(c, 13, 9 + by, 1, 3); P(c, 24, 9 + by, 1, 3); P(l, 15, 7 + by, 6, 1) end
		if h == 1 then blob(c, 13, 6 + by, 12, 3, 2, true); P(c, 13, 5 + by, 2, 1); P(c, 16, 4 + by, 2, 2); P(c, 20, 5 + by, 2, 1); P(c, 23, 4 + by, 1, 2); P(c, 14, 9 + by, 2, 2); P(c, 22, 9 + by, 2, 1); P(l, 17, 7 + by, 3, 1) end
		if h == 2 then blob(c, 13, 6 + by, 12, 3, 2, true); blob(c, 17, 2 + by, 4, 3, 1); P(c, 13, 9 + by, 1, 2); P(c, 24, 9 + by, 1, 2); P(l, 18, 3 + by, 2, 1); P(d, 16, 5 + by, 6, 1) end
	end
end

-- тіло
local function body(av, pose)
	local skin = A.SKIN[(av.skin or 0) + 1]
	local top = A.TOPCOL[(av.top or 0) + 1]
	local topD = shade(top, 0.75)
	local by = pose.by
	local outfit = av.outfit or 0
	if outfit == 2 then
		blob(top, 13, 25 + by, 12, 5, 1); P(topD, 13, 29 + by, 12, 1)
		P(skin, 15, 31, 2, 2); P(skin, 21, 31, 2, 2)
	else
		local legC = outfit == 1 and "#3a5a8a" or "#4a3a2a"
		blob(legC, 14, 25 + by, 4, 7 - by, 1); blob(legC, 20, 25 + by, 4, 7 - by, 1)
	end
	blob("#2a1e14", 13, 32, 5, 2, 1); blob("#2a1e14", 20, 32, 5, 2, 1)
	blob(top, 13, 17 + by, 12, 8, 2, true)
	P(topD, 13, 24 + by, 12, 1)
	if outfit == 0 then P("#5a3e22", 13, 23 + by, 12, 1); P("#c9a44a", 18, 23 + by, 2, 1) end
	if outfit == 1 then box("#3a5a8a", 15, 20 + by, 8, 5); P("#3a5a8a", 15, 17 + by, 1, 3); P("#3a5a8a", 22, 17 + by, 1, 3); P("#e0b65a", 15, 20 + by, 1, 1); P("#e0b65a", 22, 20 + by, 1, 1) end
	if outfit == 2 then P(shade(top, 1.2), 17, 18 + by, 4, 1); P("#f6eedc", 18, 17 + by, 2, 1) end
	P(shade(skin, 0.82), 18, 16 + by, 2, 1)
	blob(skin, 13, 7 + by, 12, 9, 3)
	local ey = 11 + by
	local ec = A.EYECOL[(av.eyes or 0) + 1]
	if pose.eyes == "closed" then
		P("#2a1e14", 15, ey + 1, 2, 1); P("#2a1e14", 21, ey + 1, 2, 1)
	elseif pose.eyes == "down" then
		P("#2a1e14", 15, ey + 1, 2, 1); P("#2a1e14", 21, ey + 1, 2, 1); P(ec, 15, ey, 2, 1); P(ec, 21, ey, 2, 1)
	else
		P(ec, 15, ey, 2, 2); P(ec, 21, ey, 2, 2); P("#1a1208", 16, ey + 1, 1, 1); P("#1a1208", 22, ey + 1, 1, 1); P("#ffffff", 15, ey, 1, 1); P("#ffffff", 21, ey, 1, 1)
	end
	P(shade(skin, 0.7), 18, ey + 3, 2, 1)
	if av.sex == "f" then P("#e8908a", 14, ey + 2, 1, 1); P("#e8908a", 23, ey + 2, 1, 1) end
	local function arm(side, mode)
		local x = side == "L" and 11 or 25
		if mode == "up" then blob(top, x, 11 + by, 2, 6, 1); blob(skin, x, 9 + by, 2, 2, 1)
		elseif mode == "wave1" then box(top, x, 12 + by, 2, 5); P(skin, x + (side == "L" and -1 or 1), 10 + by, 2, 2)
		elseif mode == "wave2" then box(top, x, 12 + by, 2, 5); P(skin, x, 10 + by, 2, 2)
		elseif mode == "front" then box(top, x, 17 + by, 2, 4); P(skin, side == "L" and 13 or 23, 21 + by, 2, 2)
		else blob(top, x, 17 + by, 2, 6, 1, true); blob(skin, x, 23 + by, 2, 2, 1) end
	end
	arm("L", pose.armL or "down")
	arm("R", pose.armR or "down")
end

-- предмети
local function hx(c: string): string return c:sub(1, 1) == "#" and c or "#" .. c end
local function cape(it, by)
	local a, b = hx(it.c[1]), hx(it.c[2])
	box(a, 12, 17 + by, 14, 14); P(b, 12, 30 + by, 14, 1)
	if it.sh == "fern" then for i = 0, 4 do P(b, 13 + i, 19 + i * 2 + by, 1, 1); P(b, 24 - i, 19 + i * 2 + by, 1, 1) end end
end
local function head(it, by)
	local a, b, sh = hx(it.c[1]), hx(it.c[2]), it.sh
	if sh == "acorn" then box(a, 13, 5 + by, 12, 3); for i = 14, 24, 2 do P(b, i, 6 + by, 1, 1) end; P(b, 18, 3 + by, 2, 2) end
	if sh == "mush" then box(a, 11, 5 + by, 16, 3); box(a, 13, 3 + by, 12, 2); P(a, 15, 2 + by, 8, 1); P(b, 14, 4 + by, 2, 1); P(b, 19, 3 + by, 2, 1); P(b, 23, 5 + by, 2, 1); P(b, 12, 6 + by, 1, 1) end
	if sh == "crown" then box(a, 13, 5 + by, 12, 2); P(a, 13, 3 + by, 1, 2); P(a, 17, 2 + by, 1, 3); P(a, 20, 2 + by, 1, 3); P(a, 24, 3 + by, 1, 2); P(b, 18, 5 + by, 2, 1); P(b, 15, 6 + by, 1, 1); P(b, 22, 6 + by, 1, 1) end
	if sh == "helm" then box(a, 12, 4 + by, 14, 6); P(a, 12, 10 + by, 2, 4); P(a, 24, 10 + by, 2, 4); P(b, 18, 4 + by, 2, 6); P(b, 12, 9 + by, 14, 1) end
	if sh == "hood" then box(a, 12, 5 + by, 14, 4); P(a, 11, 9 + by, 2, 8); P(a, 25, 9 + by, 2, 8); P(b, 12, 8 + by, 14, 1) end
end
local function face(it, by)
	local a, b = hx(it.c[1]), hx(it.c[2])
	if it.sh == "glasses" then P(a, 14, 10 + by, 4, 4); P(a, 20, 10 + by, 4, 4); P(a, 18, 11 + by, 2, 1); P(b, 15, 11 + by, 2, 2); P(b, 21, 11 + by, 2, 2) end
	if it.sh == "leafears" then box(a, 9, 9 + by, 3, 2); P(a, 8, 8 + by, 2, 1); box(a, 26, 9 + by, 3, 2); P(a, 28, 8 + by, 2, 1); P(b, 10, 10 + by, 2, 1); P(b, 26, 10 + by, 2, 1) end
end
local function torso(it, by)
	local a, b, sh = hx(it.c[1]), hx(it.c[2]), it.sh
	if sh == "scarf" then box(a, 13, 16 + by, 12, 2); box(a, 21, 18 + by, 2, 4); P(b, 21, 21 + by, 2, 1); P(b, 15, 16 + by, 1, 1); P(b, 19, 17 + by, 1, 1) end
	if sh == "shirt" then P(a, 13, 17 + by, 12, 7); for i = 13, 24, 2 do P(b, i, 18 + by, 1, 1); P(b, i + 1, 22 + by, 1, 1) end; P(b, 18, 19 + by, 2, 2) end
	if sh == "vest" then P(a, 13, 17 + by, 4, 8); P(a, 21, 17 + by, 4, 8); P(b, 16, 20 + by, 1, 1); P(b, 16, 22 + by, 1, 1) end
	if sh == "armor" then P(a, 13, 17 + by, 12, 8); P(b, 13, 19 + by, 12, 1); P(b, 13, 22 + by, 12, 1); box(a, 10, 16 + by, 4, 2); box(a, 24, 16 + by, 4, 2) end
	if sh == "robe" then box(a, 12, 17 + by, 14, 15); P(b, 18, 17 + by, 2, 15) end
end
local function held(it, by, pose)
	local a, b, sh = hx(it.c[1]), hx(it.c[2]), it.sh
	local hxp = 25
	local up = pose.armR == "up" or pose.armR == "wave1" or pose.armR == "wave2"
	local hy = up and 9 + by or 23 + by
	if sh == "staff" then P(shade(a, 0.6), hxp + 3, hy - 13, 1, 24); P(a, hxp + 2, hy - 13, 1, 24); box(b, hxp + 1, hy - 16, 3, 3); P("#ffffff", hxp + 2, hy - 16, 1, 1) end
	if sh == "lantern" then P(a, hxp + 2, hy + 1, 1, 2); box(a, hxp + 1, hy + 3, 3, 1); box(b, hxp + 1, hy + 4, 3, 3); P(a, hxp + 1, hy + 7, 3, 1) end
	if sh == "quill" then P(b, hxp + 2, hy - 2, 1, 4); box(a, hxp + 2, hy - 7, 2, 5); P(a, hxp + 4, hy - 8, 1, 3) end
	if sh == "book" then box(a, hxp + 1, hy - 2, 4, 5); P(b, hxp + 2, hy - 1, 2, 3) end
	if sh == "horn" then box(a, hxp + 1, hy - 1, 2, 2); box(a, hxp + 2, hy - 3, 3, 2); box(a, hxp + 3, hy - 6, 4, 3); P(b, hxp + 4, hy - 5, 2, 1) end
	if sh == "fang" then box(a, hxp + 1, hy - 5, 3, 5); P(a, hxp + 2, hy - 7, 1, 2); P(b, hxp + 1, hy, 3, 1) end
end
local function pet(it, t)
	local a, b, sh = hx(it.c[1]), hx(it.c[2]), it.sh
	local ph = math.floor(t / 4) % 2
	local px, py = 31, 30
	local save = OY
	if sh == "owl" then OY += math.floor(math.sin(t / 3) * 1.5) - 4 end
	if sh == "owl" then
		box(a, px, py, 7, 7); P(a, px, py - 1, 1, 1); P(a, px + 6, py - 1, 1, 1); P(b, px + 1, py + 1, 2, 2); P(b, px + 4, py + 1, 2, 2); P("#1a1208", px + 2, py + 2, 1, 1); P("#1a1208", px + 5, py + 2, 1, 1); P("#d4573b", px + 3, py + 4, 1, 1); P(shade(a, 0.7), ph == 1 and px - 1 or px + 7, py + 3, 1, 3)
	elseif sh == "snail" then
		box(b, px - 1, py + 6, 9, 2); P(b, px + 7, py + 3 - ph, 1, 3 + ph); box(a, px, py + 1, 6, 5); P(b, px + 2, py + 2, 2, 2); P(a, px + 3, py + 3, 1, 1)
	elseif sh == "frog" then
		local j = ph == 1 and -1 or 0
		box(a, px, py + 3 + j, 8, 5); P(a, px, py + 2 + j, 2, 1); P(a, px + 6, py + 2 + j, 2, 1); P(b, px, py + 2 + j, 1, 1); P(b, px + 7, py + 2 + j, 1, 1); P("#1a1208", px + 2, py + 6 + j, 4, 1)
	elseif sh == "cat" then
		box(a, px, py + 2, 8, 6); P(a, px, py + 1, 1, 1); P(a, px + 3, py + 1, 1, 1); box(a, px, py - 1, 4, 3); P(b, px + 1, py, 1, 1); P(b, px + 3, py, 1, 1); P(a, px + 8, py + 1 + ph, 1, 4); P(shade(a, 0.7), px + 2, py + 5, 4, 1)
	elseif sh == "shroom" then
		box("#e9dfc4", px + 2, py + 4 - ph, 4, 4 + ph); box(a, px, py + 1 - ph, 8, 3); P(b, px + 1, py + 1 - ph, 2, 1); P(b, px + 5, py + 2 - ph, 1, 1); P("#1a1208", px + 3, py + 5 - ph, 1, 1); P("#1a1208", px + 5, py + 5 - ph, 1, 1)
	end
	OY = save
end
local function aura(it, t)
	for i = 0, 5 do
		local ph = (t * 0.6 + i * 7) % 24
		local x = 10 + ((i * 7 + math.floor(t / 6)) % 20)
		P(i % 2 == 1 and hx(it.c[1]) or hx(it.c[2]), x, math.floor(34 - ph), 1, 1)
	end
end

local function poseFor(idle: string, t: number)
	local p = { by = 0, dx = 0, dy = 0, armL = "down", armR = "down", eyes = "open", fx = nil }
	local blink = t % 48 < 2
	p.by = math.floor(t / 8) % 2
	if blink then p.eyes = "closed" end
	if idle == "wave" then p.armR = (math.floor(t / 3) % 2 == 1) and "wave1" or "wave2"
	elseif idle == "read" then p.armL = "front"; p.armR = "front"; p.eyes = blink and "closed" or "down"; p.fx = "book"
	elseif idle == "hop" then local seq = { 0, 0, -1, -3, -4, -4, -3, -1, 0, 0, 0, 0 }; p.dy = seq[t % #seq + 1]; p.by = 0
	elseif idle == "dance" then local sw = { -1, 0, 1, 0 }; p.dx = sw[math.floor(t / 3) % 4 + 1]; local u = math.floor(t / 6) % 2 == 1; p.armL = u and "up" or "down"; p.armR = u and "down" or "up"
	elseif idle == "sleep" then p.eyes = "closed"; p.by = math.floor(t / 12) % 2; p.fx = "z"
	elseif idle == "magic" then p.armL = "up"; p.armR = "up"; p.fx = "spark"
	elseif idle == "float" then p.dy = -3 - math.round(math.sin(t / 5) * 2); p.fx = "float" end
	return p
end

-- Малює кадр у буфер. items: {slot = item}
function A.draw(av, items, idle: string?, t: number)
	table.clear(buf)
	table.clear(alphaBuf)
	OX, OY, ALPHA = 0, 0, 0
	P("#132010", 0, 0, W, H)
	for i = 0, 4 do P("#1e2c14", 0, 34 + i * 2, W, 1) end
	P("#2c4419", 0, 36, W, 8); P("#3e5a2a", 0, 36, W, 1)
	P("#86ad52", 3, 35, 1, 1); P("#86ad52", 40, 35, 1, 1); P("#86ad52", 8, 35, 1, 1)
	items = items or {}
	local p = poseFor(idle or "breathe", t)
	local sw = p.dy < -2 and 8 or 12
	P(SHADOW, 19 - sw / 2, 35, sw, 2)
	OX, OY = p.dx, p.dy
	if items.cape then cape(items.cape, p.by) end
	hairBack(av, p.by)
	body(av, p)
	if items.body then torso(items.body, p.by) end
	if not items.head or (items.head.sh ~= "helm" and items.head.sh ~= "hood") then hairFront(av, p.by) end
	if items.head then head(items.head, p.by) end
	if items.face then face(items.face, p.by) end
	if p.fx == "book" then
		box("#8c3221", 15, 20 + p.by, 8, 5); P("#e9dfc4", 16, 21 + p.by, 3, 3); P("#e9dfc4", 19, 21 + p.by, 3, 3)
		if math.floor(t / 10) % 2 == 1 then P("#ecd062", 19, 21 + p.by, 1, 3) end
	elseif items.held then
		held(items.held, p.by, p)
	end
	OX, OY = 0, 0
	if p.fx == "z" then local zt = t % 24; local zx, zy = 28 + bit32.rshift(zt, 3), bit32.rshift(zt, 2); P("#d6d6e6", zx, 6 - zy, 2, 1); P("#d6d6e6", zx, 7 - zy, 1, 1); P("#d6d6e6", zx + 1, 8 - zy, 2, 1) end
	if p.fx == "spark" then for k = 0, 5 do local a = t / 3 + k; P(k % 2 == 1 and "#ecd062" or "#c98be0", 19 + math.round(math.cos(a) * 11), 9 + p.by + math.round(math.sin(a) * 5), 1, 1) end end
	if p.fx == "float" then for f = 0, 2 do P("#c3d98a", 14 + f * 5, 37 - ((t + f * 3) % 5), 1, 1) end end
	if items.aura then aura(items.aura, t) end
	if items.pet then pet(items.pet, t) end
end

-- Сітка з Frame у GUI, що оновлюється кадр за кадром.
function A.mount(parent: GuiObject, size: number, getState: () -> any)
	local holder = Instance.new("Frame")
	holder.Name = "PixelAvatar"
	holder.Size = UDim2.fromOffset(size, size)
	holder.BackgroundColor3 = col("#132010")
	holder.BorderSizePixel = 0
	holder.Parent = parent
	local px = size / W
	local cells = {}
	for y = 0, H - 1 do
		for x = 0, W - 1 do
			local f = Instance.new("Frame")
			f.BorderSizePixel = 0
			f.Position = UDim2.fromOffset(math.floor(x * px), math.floor(y * px))
			f.Size = UDim2.fromOffset(math.ceil(px), math.ceil(px))
			f.Parent = holder
			cells[y * W + x + 1] = f
		end
	end
	local t = 0
	local alive = true
	local function frame()
		local s = getState()
		A.draw(s.av, s.items, s.idle, t)
		for i = 1, W * H do
			local c = buf[i]
			local f = cells[i]
			if not c then
				f.BackgroundTransparency = 1
			elseif c == SHADOW then
				f.BackgroundColor3 = Color3.new(0, 0, 0)
				f.BackgroundTransparency = 0.6
			else
				f.BackgroundColor3 = col(c :: string)
				f.BackgroundTransparency = 0
			end
		end
		t += 1
	end
	frame()
	task.spawn(function()
		while alive and holder.Parent do
			task.wait(0.125)
			if holder.Parent then frame() end
		end
	end)
	holder.Destroying:Connect(function() alive = false end)
	return holder
end

return A
