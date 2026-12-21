/* Мохомова — портрет персонажа 64×64 у стилі модифікованих портретів Stardew Valley.
   Автоматичні тіні з освітленням згори-зліва, кольорові відтінки (hue shift), темний контур,
   пасма й блиск на волоссі. Тут же модель вигляду (MohoLook): усі кольори — довільні hex. */
(function () {
  // ---------- кольори ----------
  function hex2hsl(h) {
    var n = parseInt(h.slice(1), 16), r = (n >> 16) / 255, g = ((n >> 8) & 255) / 255, b = (n & 255) / 255;
    var mx = Math.max(r, g, b), mn = Math.min(r, g, b), l = (mx + mn) / 2, s = 0, hh = 0, d = mx - mn;
    if (d) { s = l > .5 ? d / (2 - mx - mn) : d / (mx + mn); hh = mx === r ? (g - b) / d + (g < b ? 6 : 0) : mx === g ? (b - r) / d + 2 : (r - g) / d + 4; hh *= 60; }
    return [hh, s * 100, l * 100];
  }
  function hsl2hex(h, s, l) {
    h = ((h % 360) + 360) % 360; s = Math.max(0, Math.min(100, s)) / 100; l = Math.max(0, Math.min(100, l)) / 100;
    var c = (1 - Math.abs(2 * l - 1)) * s, x = c * (1 - Math.abs((h / 60) % 2 - 1)), m = l - c / 2, r, g, b;
    if (h < 60) { r = c; g = x; b = 0; } else if (h < 120) { r = x; g = c; b = 0; } else if (h < 180) { r = 0; g = c; b = x; } else if (h < 240) { r = 0; g = x; b = c; } else if (h < 300) { r = x; g = 0; b = c; } else { r = c; g = 0; b = x; }
    function t(v) { return ('0' + Math.round((v + m) * 255).toString(16)).slice(-2); }
    return '#' + t(r) + t(g) + t(b);
  }
  function toward(h, target, amt) { var d = ((target - h + 540) % 360) - 180; return h + Math.sign(d) * Math.min(Math.abs(d), amt); }
  // рампа: o контур, d2 глибока тінь, d тінь, b основа, l світло, l2 блиск
  var RC = {};
  function ramp(hex) {
    if (RC[hex]) return RC[hex];
    var c = hex2hsl(hex), h = c[0], s = c[1], l = c[2], lowSat = s < 12;
    var r = {
      b: hex,
      d: hsl2hex(lowSat ? h : toward(h, 250, 10), s * 1.05 + 4, l - 13),
      d2: hsl2hex(lowSat ? h : toward(h, 255, 20), s * 1.08 + 6, l - 25),
      l: hsl2hex(lowSat ? h : toward(h, 55, 7), s * 0.98, l + 9),
      l2: hsl2hex(lowSat ? h : toward(h, 55, 12), s * 0.85, l + 18),
      o: hsl2hex(lowSat ? h : toward(h, 265, 28), Math.min(70, s * 0.85 + 10), Math.max(6, l * 0.28))
    };
    return (RC[hex] = r);
  }

  // ---------- модель вигляду ----------
  var L = {};
  L.SKINS = ['#fbe0c8', '#f1c9a2', '#e2ab7e', '#c9875a', '#a5673e', '#7a4a2c', '#5a3520', '#a9c98a', '#9ab8d8', '#c8a8e0'];
  L.HAIRS = ['#2a1d16', '#5a3a22', '#8a5a2e', '#c98a3a', '#e8c46a', '#f2e0a0', '#b8402e', '#e06a2a', '#d8d8e8', '#7a8494', '#3a6ad8', '#8a4ad0', '#e070b0', '#4a9a5a'];
  L.EYES = ['#5a3a22', '#2a6ac0', '#3a8a4a', '#7a8494', '#c98a2a', '#8a4ab0', '#c03a3a', '#2aa8a8'];
  L.CLOTH = ['#c8403a', '#e8c040', '#5aa040', '#3a78c8', '#7a4ab0', '#e07a9a', '#2a2a3a', '#e8e0d0', '#8a6a44', '#3aa8a0'];
  L.HAIR_N = ['Коротка класична', 'Скуйовджена', 'Довге пряме', 'Довге хвилясте', 'Каре', 'Хвіст', 'Пучок', 'Кучері', 'Ірокез', 'Коса через плече'];
  L.BANGS_N = ['Без чубчика', 'Рівний чубчик', 'Набік', 'Шторки', 'Пасма-голки', 'Довге пасмо на око'];
  L.FACE_N = ['Овальне', 'Кругле', 'Вилицювате'];
  L.EYE_N = ['Круглі', 'Мигдалеві', 'Сонні', 'Гострі'];
  L.BROW_N = ['Тонкі', 'Звичайні', 'Густі'];
  L.NOSE_N = ['Кнопка', 'Прямий', 'Широкий'];
  L.MOUTH_N = ['Усмішка', 'Широка усмішка', 'Спокійний', 'Хитра усмішка', 'Здивований'];
  L.BEARD_N = ['Без бороди', 'Щетина', 'Вуса', 'Коротка борода', 'Борода'];
  L.CLOTH_N = ['Туніка', 'Худі', 'Сорочка з комірцем', 'Сукня', 'Куртка поверх футболки', 'Светр'];
  L.GLASS_N = ['Без окулярів', 'Круглі', 'Прямокутні', 'Півмісяці'];
  L.EAR_N = ['Без сережок', 'Гвоздики', 'Кільця'];
  L.DEF = { sex: 'f', skin: '#f1c9a2', face: 0, eyes: 0, eyeCol: '#3a8a4a', brow: 1, browCol: '', nose: 0, mouth: 0, lip: '', blush: true, freckles: false, shadow: '',
    hair: 2, bangs: 3, hairCol: '#8a5a2e', hairTip: '', beard: 0, clothes: 0, top: '#5aa040', top2: '#e8c040', pants: '#4d3c2b', shoes: '#3a2a1e',
    glasses: 0, glassCol: '#2a1e14', ear: 0, earCol: '#e8c040', bg: '#3e5a2a' };
  // старі аватари (індекси) → нова модель
  var OLD_SKIN = ['#f4d6b6', '#e2b48c', '#bf855a', '#7d5234', '#9cc07a'], OLD_HAIR = ['#6a4422', '#241a12', '#e2b95e', '#b4483a', '#5e8436', '#d8d8e8'],
    OLD_EYE = ['#6a4426', '#3a6ab0', '#3f8a3a', '#7a8494', '#c9952e', '#8a4ab0'], OLD_TOP = ['#86ad52', '#d4573b', '#4a7fb0', '#c9a44a', '#8a6a44', '#7a4a9a'];
  L.norm = function (av) {
    av = av || {};
    if (av.v === 2) { var o = {}; for (var k in L.DEF) o[k] = av[k] != null ? av[k] : L.DEF[k]; o.name = av.name || ''; o.v = 2; return o; }
    var n = JSON.parse(JSON.stringify(L.DEF)); n.v = 2; n.name = av.name || '';
    n.sex = av.sex === 'm' ? 'm' : 'f';
    if (typeof av.skin === 'number') n.skin = OLD_SKIN[av.skin] || n.skin;
    if (typeof av.hairCol === 'number') n.hairCol = OLD_HAIR[av.hairCol] || n.hairCol;
    if (typeof av.eyes === 'number') n.eyeCol = OLD_EYE[av.eyes] || n.eyeCol;
    if (typeof av.top === 'number') n.top = OLD_TOP[av.top] || n.top;
    var hm = n.sex === 'f' ? [2, 5, 7] : [0, 1, 6], bm = n.sex === 'f' ? [3, 2, 1] : [2, 4, 0];
    n.hair = hm[av.hair || 0] != null ? hm[av.hair || 0] : 0; n.bangs = bm[av.hair || 0] || 0;
    n.clothes = av.outfit === 1 ? 4 : av.outfit === 2 ? 3 : 0;
    if (n.sex === 'm') { n.eyes = 1; n.blush = false; }
    return n;
  };
  L.ramp = ramp; L.hex2hsl = hex2hsl; L.hsl2hex = hsl2hex;
  window.MohoLook = L;

  // ---------- піксельний буфер з шарами ----------
  var W = 64, H = 64, BUF, TAG;
  function key(x, y) { return y * W + x; }
  function set(x, y, c, tag) { x |= 0; y |= 0; if (x < 0 || y < 0 || x >= W || y >= H || !c) return; BUF[key(x, y)] = c; TAG[key(x, y)] = tag || ''; }
  function get(x, y) { return x < 0 || y < 0 || x >= W || y >= H ? null : BUF[key(x, y)]; }
  function tag(x, y) { return x < 0 || y < 0 || x >= W || y >= H ? '' : TAG[key(x, y)]; }
  function M() { return { s: {}, n: 0 }; }
  function add(m, x, y) { if (x < 0 || y < 0 || x >= W || y >= H) return; if (!m.s[key(x, y)]) { m.s[key(x, y)] = 1; m.n++; } }
  function has(m, x, y) { return x >= 0 && y >= 0 && x < W && y < H && !!m.s[key(x, y)]; }
  function each(m, f) { for (var k in m.s) { k = +k; f(k % W, (k / W) | 0); } }
  function fromFn(x0, y0, x1, y1, f, m) { m = m || M(); for (var y = Math.floor(y0) - 1; y <= Math.ceil(y1) + 1; y++) for (var x = Math.floor(x0) - 1; x <= Math.ceil(x1) + 1; x++) if (f(x + .5, y + .5)) add(m, x, y); return m; }
  function ellM(cx, cy, rx, ry, m) { return fromFn(cx - rx, cy - ry, cx + rx, cy + ry, function (x, y) { var a = (x - cx) / rx, b = (y - cy) / ry; return a * a + b * b <= 1; }, m); }
  function polyM(p, m) {
    var xs = p.map(function (q) { return q[0]; }), ys = p.map(function (q) { return q[1]; });
    return fromFn(Math.min.apply(0, xs), Math.min.apply(0, ys), Math.max.apply(0, xs), Math.max.apply(0, ys), function (x, y) {
      var c = false; for (var i = 0, j = p.length - 1; i < p.length; j = i++) { var a = p[i], b = p[j]; if (((a[1] > y) !== (b[1] > y)) && (x < (b[0] - a[0]) * (y - a[1]) / (b[1] - a[1]) + a[0])) c = !c; } return c;
    }, m);
  }
  function capM(x1, y1, x2, y2, r, m) {
    return fromFn(Math.min(x1, x2) - r, Math.min(y1, y2) - r, Math.max(x1, x2) + r, Math.max(y1, y2) + r, function (x, y) {
      var dx = x2 - x1, dy = y2 - y1, L2 = dx * dx + dy * dy, t = L2 ? Math.max(0, Math.min(1, ((x - x1) * dx + (y - y1) * dy) / L2)) : 0, ex = x - x1 - t * dx, ey = y - y1 - t * dy; return ex * ex + ey * ey <= r * r;
    }, m);
  }
  function sub(m, n) { var o = M(); each(m, function (x, y) { if (!has(n, x, y)) add(o, x, y); }); return o; }
  function clipY(m, y0, y1) { var o = M(); each(m, function (x, y) { if (y >= y0 && y <= y1) add(o, x, y); }); return o; }
  // заливка з автоматичним освітленням згори-зліва і контуром
  function paint(m, rp, t, o) {
    o = o || {};
    if (o.outline !== false) {
      var oc = o.oc || rp.o;
      each(m, function (x, y) { [[1, 0], [-1, 0], [0, 1], [0, -1]].forEach(function (d) { var nx = x + d[0], ny = y + d[1]; if (!has(m, nx, ny) && !(o.keep && o.keep(nx, ny))) set(nx, ny, oc, t + 'O'); }); });
    }
    var sh = o.shade == null ? 1 : o.shade;
    each(m, function (x, y) {
      var c = rp.b;
      if (sh) {
        var ds = 4; for (var k = 1; k <= 3; k++) if (!has(m, x + k, y + k) || !has(m, x + k, y)) { ds = k; break; }
        var dl = 4; for (k = 1; k <= 3; k++) if (!has(m, x - k, y - k) || !has(m, x, y - k)) { dl = k; break; }
        if (ds === 1) c = rp.d2; else if (ds === 2 && sh > 1) c = rp.d; else if (dl === 1) c = rp.l2; else if (dl === 2 && sh > 1) c = rp.l;
        if (ds === 2 && sh === 1) c = rp.d;
      }
      set(x, y, c, t);
    });
  }
  function flat(m, c, t) { each(m, function (x, y) { set(x, y, c, t); }); }
  function px(c, x, y, w, h, t) { for (var j = 0; j < (h || 1); j++) for (var i = 0; i < (w || 1); i++) set(x + i, y + j, c, t || 'd'); }

  // ---------- геометрія голови ----------
  var CX = 32, CY = 28;
  function headM(lk) {
    var m;
    if (lk.face === 1) m = ellM(CX, CY, 13, 13.6);
    else if (lk.face === 2) { m = ellM(CX, CY - 2, 12.6, 12.5); polyM([[19.5, 27], [44.5, 27], [42, 37], [36, 42.3], [28, 42.3], [22, 37]], m); }
    else m = ellM(CX, CY, 12.4, 14.4);
    return m;
  }

  // ---------- волосся ----------
  function hairCapM(lk) {
    var m = fromFn(17, 11, 47, 27, function (x, y) { var a = (x - CX) / 14.2, b = (y - 25) / 13.6; return a * a + b * b <= 1 && y < 21.5 + Math.abs(x - CX) * 0.42; });
    capM(18.5, 19, 18.5, 28, 2, m); capM(45.5, 19, 45.5, 28, 2, m); // скроні
    return m;
  }
  function hairBack(lk) {
    var m = M(), s = lk.hair;
    if (s === 2) { polyM([[17, 16], [47, 16], [49, 60], [15, 60]], m); ellM(CX, 20, 16, 10, m); }
    if (s === 3) { fromFn(12, 14, 52, 64, function (x, y) { var w = 17 + Math.sin(y / 3.2) * 1.6 + (y > 40 ? (y - 40) * 0.12 : 0); return Math.abs(x - CX) <= w && y >= 16; }, m); ellM(CX, 21, 17.5, 11, m); }
    if (s === 4) { fromFn(15, 14, 49, 44, function (x, y) { var a = (x - CX) / 16, b = (y - 27) / 16.5; return a * a + b * b <= 1 && y <= 42.5; }, m); }
    if (s === 5) { capM(46, 17, 51, 30, 3.4, m); capM(51, 30, 50, 46, 3, m); capM(50, 46, 47, 55, 2.2, m); }
    if (s === 6) { ellM(CX, 9.5, 6.2, 5.2, m); }
    if (s === 7) { for (var a = 0; a < 15; a++) { var t = Math.PI * (0.92 + a * 0.083), r = 15.8; ellM(CX + Math.cos(t) * r * 1.03, 25 + Math.sin(t) * r * 0.95, 4.4, 4.2, m); } ellM(CX, 22, 15.5, 12, m); capM(17, 30, 17, 40, 4, m); capM(47, 30, 47, 40, 4, m); }
    if (s === 9) { ellM(CX, 20, 15, 9, m); }
    return m;
  }
  function hairFront(lk) {
    var s = lk.hair, m = hairCapM(lk);
    if (s === 1) { polyM([[17, 18], [16, 9], [22, 14], [24, 5], [29, 12], [33, 3], [36, 11], [41, 5], [42, 13], [48, 9], [47, 19]], m); }
    if (s === 6) { /* пучок окремо ззаду */ }
    if (s === 7) { m = sub(m, M()); for (var a = 0; a < 9; a++) { var t = Math.PI * (1.08 + a * 0.105); ellM(CX + Math.cos(t) * 12.5, 23 + Math.sin(t) * 11, 3.6, 3.4, m); } }
    if (s === 8) { m = fromFn(26, 4, 38, 22, function (x, y) { return Math.abs(x - CX) < 5.2 - (y < 9 ? (9 - y) * 0.5 : 0) && y > 3.5 && y < 21 + (Math.abs(x - CX) < 3 ? 0 : -2); }); polyM([[28, 8], [30, 1.5], [33, 7], [35, 2.5], [37, 9]], m); }
    if (s === 2 || s === 3) { capM(19, 22, 18.4, 47, 2.6, m); capM(45, 22, 45.6, 47, 2.6, m); }
    if (s === 4) { capM(19, 22, 18.6, 40.5, 2.6, m); capM(45, 22, 45.4, 40.5, 2.6, m); }
    if (s === 9) { capM(19, 22, 17.6, 34, 2.4, m); for (var b = 0; b < 7; b++) ellM(17.2 + b * 0.25, 36 + b * 3.4, 2.9 - b * 0.1, 2.2, m); }
    // чубчик
    var bg = lk.bangs;
    if (bg === 1) fromFn(19, 13, 45, 25, function (x, y) { return y > 13 && y < 22.5 + ((x | 0) % 3 === 0 ? 1 : 0) && Math.abs(x - CX) < 12.4 - Math.max(0, 18 - y) * 0.6; }, m);
    if (bg === 2) polyM([[18.5, 15], [46, 14], [45, 19], [33, 21], [24, 25.5], [19, 26]], m);
    if (bg === 3) { polyM([[31, 14], [33, 14], [28, 20], [22, 25], [19.2, 27], [19.5, 16]], m); polyM([[31, 14], [33, 14], [44.5, 16], [44.8, 27], [42, 25], [36, 20]], m); }
    if (bg === 4) { var tips = [[21, 24], [25.5, 25.5], [30, 24.5], [34.5, 25.5], [39, 24.5], [43.5, 23]]; tips.forEach(function (tp, i) { polyM([[tp[0] - 3.2, 15], [tp[0] + 2.4, 15], tp], m); }); }
    if (bg === 5) polyM([[25, 14], [46, 15], [45.5, 33], [42, 31], [37, 24], [30, 19]], m);
    if (s === 8 && bg) m = clipY(m, 0, 64);
    return m;
  }
  function hairSheen(m, rp, t) {
    each(m, function (x, y) {
      var c = get(x, y); if (c !== rp.b && c !== rp.l) return;
      var sx = x + Math.round((x - CX) * (y - 14) / 60); // пасма злегка розходяться донизу
      if ((sx % 4 === 1) && ((y * 5 + x) % 9 !== 0)) set(x, y, rp.d, t);
      var dx = (x + .5 - CX) / 11.5, dy = (y + .5 - 20.5) / 8.5, r = dx * dx + dy * dy;
      if (r > 0.75 && r < 1.05 && y < 21 && x < CX + 6 && x > CX - 10) set(x, y, rp.l2, t);
    });
  }

  // ---------- обличчя ----------
  var EYE = {
    0: ['.kkkk.', 'kwhiik', 'kwiipk', '.wiii.', '..ss..'],
    1: ['..kkkk', '.kwhik', 'kwiipk', '.kwii.', '..ss..'],
    2: ['......', '.kkkkk', 'kwhiik', '.wiipk', '..ss..'],
    3: ['kk....', '.kkkkk', '.whiik', '..iipk', '...ss.']
  };
  function eye(lk, cx, cy, mir, closed, sk, er, eshadow) {
    var T = EYE[lk.eyes] || EYE[0], ink = sk.o;
    for (var r = 0; r < T.length; r++) for (var c = 0; c < 6; c++) {
      var ch = T[r][c], x = mir ? cx + 5 - c : cx + c, y = cy + r, col = null;
      if (closed) { if (r === 2 && c > 0 && c < 5) col = ink; else continue; }
      else if (ch === 'k') col = ink; else if (ch === 'w') col = '#fbf6ee'; else if (ch === 'h') col = '#ffffff';
      else if (ch === 'i') col = r <= 1 ? er.d : er.b; else if (ch === 'p') col = er.o; else if (ch === 's') col = eshadow || sk.d;
      if (col) set(x, y, col, 'e');
    }
    if (lk.sex === 'f' && !closed) { set(mir ? cx + 6 : cx - 1, cy, ink, 'e'); set(mir ? cx + 7 : cx - 2, cy - 1, ink, 'e'); }
  }
  function brows(lk, sk, hc, by) {
    var c = lk.browCol ? ramp(lk.browCol).d : ramp(hc).d, ex = lk.eyes === 3 ? 1 : 0;
    for (var i = 0; i < 6; i++) {
      var yy = by + (i === 0 || i === 5 ? 1 : 0) + (ex && i > 2 ? -1 : 0);
      set(24 + i, yy, c, 'b'); set(39 - i, yy, c, 'b');
      if (lk.brow >= 1 && i > 0 && i < 5) { set(24 + i, yy + 1, lk.brow === 2 ? c : null, 'b'); set(39 - i, yy + 1, lk.brow === 2 ? c : null, 'b'); }
      if (lk.brow === 0 && (i === 0 || i === 5)) { set(24 + i, yy, get(24 + i, yy + 2), 'b'); set(39 - i, yy, get(39 - i, yy + 2), 'b'); }
    }
  }
  function nose(lk, sk) {
    if (lk.nose === 0) { set(32, 34, sk.d, 'n'); set(33, 34, sk.d, 'n'); set(31, 33, sk.l2, 'n'); }
    else if (lk.nose === 1) { set(33, 31, sk.d, 'n'); set(33, 32, sk.d, 'n'); set(33, 33, sk.d, 'n'); set(32, 34, sk.d, 'n'); set(33, 34, sk.d2, 'n'); set(31, 32, sk.l2, 'n'); }
    else { set(30, 34, sk.d, 'n'); set(31, 34, sk.d2, 'n'); set(32, 34, sk.d, 'n'); set(33, 34, sk.d2, 'n'); set(34, 34, sk.d, 'n'); set(32, 33, sk.l2, 'n'); }
  }
  function mouth(lk, sk, happy) {
    var lip = lk.lip ? ramp(lk.lip) : null, ln = sk.o, y = 37, m = happy ? 1 : lk.mouth;
    if (m === 0) { set(29, y - 1, ln, 'm'); [30, 31, 32, 33].forEach(function (x) { set(x, y, ln, 'm'); }); set(34, y - 1, ln, 'm'); if (lip) { set(31, y + 1, lip.b, 'm'); set(32, y + 1, lip.b, 'm'); } else set(31, y + 1, sk.d, 'm'); }
    else if (m === 1) { set(28, y - 1, ln, 'm'); for (var x = 29; x <= 34; x++) { set(x, y - 1, ln, 'm'); set(x, y, '#fbf6ee', 'm'); set(x, y + 1, x > 29 && x < 34 ? '#b04a4a' : ln, 'm'); } set(35, y - 1, ln, 'm'); for (x = 30; x <= 33; x++) set(x, y + 2, ln, 'm'); }
    else if (m === 2) { [30, 31, 32, 33].forEach(function (x) { set(x, y, ln, 'm'); }); if (lip) { set(31, y + 1, lip.b, 'm'); set(32, y + 1, lip.b, 'm'); } else set(31, y + 1, sk.d, 'm'); }
    else if (m === 3) { [30, 31, 32, 33].forEach(function (x) { set(x, y, ln, 'm'); }); set(34, y - 1, ln, 'm'); set(35, y - 2, ln, 'm'); set(32, y + 1, lip ? lip.b : sk.d, 'm'); }
    else { set(31, y - 1, ln, 'm'); set(32, y - 1, ln, 'm'); set(30, y, ln, 'm'); set(33, y, ln, 'm'); set(31, y, '#6a2a2a', 'm'); set(32, y, '#6a2a2a', 'm'); set(31, y + 1, ln, 'm'); set(32, y + 1, ln, 'm'); }
  }
  function beard(lk, sk, hc) {
    var b = lk.beard; if (!b) return;
    var rp = ramp(hc);
    if (b === 1) { for (var y = 33; y <= 42; y++) for (var x = 21; x <= 43; x++) { var tg = tag(x, y); if (tg === 'h' && ((x + y) % 2 === 0) && (y > 35 || Math.abs(x - CX) > 8)) set(x, y, sk.d, 'f'); } return; }
    var m = M();
    if (b >= 2) polyM([[27, 35.2], [37, 35.2], [38.4, 37.5], [35, 36.4], [29, 36.4], [25.6, 37.5]], m);
    if (b === 3) { fromFn(21, 33, 43, 44, function (x, y) { var a = (x - CX) / 11.5, bb = (y - 32) / 10.4; return a * a + bb * bb <= 1 && y > 35 && !(y < 39 && Math.abs(x - CX) < 3.5 && y > 36.5); }, m); }
    if (b === 4) { fromFn(18, 28, 46, 50, function (x, y) { var a = (x - CX) / 13, bb = (y - 33) / 14; return a * a + bb * bb <= 1 && (y > 34 || Math.abs(x - CX) > 9) && !(y < 39.5 && y > 36.5 && Math.abs(x - CX) < 3.5); }, m); }
    paint(m, rp, 'f', { shade: 1 });
  }

  // ---------- одяг і плечі ----------
  function torso(lk, it) {
    var top = ramp(lk.top), t2 = ramp(lk.top2), sk = ramp(lk.skin), st = lk.clothes;
    var body = fromFn(4, 46, 60, 64, function (x, y) { var w = 12 + (y - 46) * 2.6; return Math.abs(x - CX) < Math.min(27, w) && y >= 46; });
    var neck = polyM([[27, 38], [37, 38], [37.5, 49], [26.5, 49]]);
    if (st === 3) { // сукня: плечі відкриті
      paint(body, sk, 's'); paint(neck, sk, 's', { outline: false });
      var dress = fromFn(8, 50, 56, 64, function (x, y) { return Math.abs(x - CX) < 13 + (y - 50) * 1.4 && y >= 51.5 - Math.max(0, 6 - Math.abs(x - CX)) * 0.35; });
      paint(dress, top, 'c'); capM(22, 47, 21, 53, 0.9, M()); px(t2.b, 21, 46, 2, 6, 'c'); px(t2.b, 41, 46, 2, 6, 'c');
      for (var x = 22; x < 43; x += 3) set(x, 52 + (x % 2), t2.l, 'c');
      return;
    }
    paint(body, top, 'c', { shade: 2 });
    if (st === 1) { var hood = polyM([[19, 45], [45, 45], [41, 51], [23, 51]]); paint(hood, t2.b === top.b ? ramp(lk.top) : t2, 'c'); px(t2.l2, 28, 52, 1, 6, 'c'); px(t2.l2, 36, 52, 1, 6, 'c'); }
    paint(neck, sk, 's', { outline: false });
    each(neck, function (x, y) { if (y >= 46 || x >= 35) set(x, y, sk.d, 's'); });
    if (st === 0) { var v = polyM([[27, 46], [37, 46], [32, 54]]); paint(v, sk, 's', { outline: false }); px(t2.b, 26, 46, 1, 1, 'c'); for (var i = 0; i < 8; i++) { set(26 + i * 0.6, 46 + i, t2.b, 'c'); set(38 - i * 0.6, 46 + i, t2.b, 'c'); } }
    if (st === 2) { polyM([[25, 45], [31.5, 50], [28, 52], [23, 48]], M()); var col = polyM([[24, 45.5], [31.6, 49.8], [27.6, 52.5], [22.4, 48.5]]); polyM([[40, 45.5], [32.4, 49.8], [36.4, 52.5], [41.6, 48.5]], col); paint(col, ramp('#f4efe6'), 'c'); px(t2.b, 31, 51, 2, 13, 'c'); px(t2.l2, 31, 52, 1, 1, 'c'); }
    if (st === 4) { var shirt = polyM([[27, 46], [37, 46], [39, 64], [25, 64]]); paint(shirt, t2, 'c', { outline: false }); px(top.o, 26, 46, 1, 18, 'c'); px(top.o, 38, 46, 1, 18, 'c'); px(top.l, 22, 48, 3, 1, 'c'); px(top.l, 40, 48, 3, 1, 'c'); }
    if (st === 5) { var rn = fromFn(24, 44, 40, 50, function (x, y) { var a = (x - CX) / 7.2, b = (y - 45) / 3.6; return a * a + b * b <= 1 && y > 45; }); flat(rn, top.d, 'c'); for (x = 8; x < 58; x++) { if (has(body, x, 56)) set(x, 56, t2.b, 'c'); if (has(body, x, 57)) set(x, 57, t2.d, 'c'); } }
    // предмети на тілі
    if (it.body) {
      var a = ramp(it.body.c[0]), b2 = ramp(it.body.c[1]), sh = it.body.sh;
      if (sh === 'scarf') { var sc = fromFn(20, 43, 44, 51, function (x, y) { var a1 = (x - CX) / 11, b1 = (y - 47) / 3.6; return a1 * a1 + b1 * b1 <= 1; }); capM(36, 48, 37, 60, 2.2, sc); paint(sc, a, 'c'); for (x = 22; x < 43; x += 4) set(x, 47, b2.b, 'c'); px(b2.b, 35, 58, 4, 1, 'c'); }
      if (sh === 'vest') { paint(polyM([[17, 49], [27, 47], [28, 64], [12, 64]]), a, 'c'); paint(polyM([[47, 49], [37, 47], [36, 64], [52, 64]]), a, 'c'); px(b2.b, 26, 53, 1, 1, 'c'); px(b2.b, 26, 58, 1, 1, 'c'); }
      if (sh === 'armor') { var ar = fromFn(6, 47, 58, 64, function (x, y) { return Math.abs(x - CX) < Math.min(26, 13 + (y - 47) * 2.6) && y >= 47.5; }); paint(ar, a, 'c', { shade: 2 }); ellM(13, 52, 7, 5, ar); paint(ellM(13, 52, 7, 5), a, 'c'); paint(ellM(51, 52, 7, 5), a, 'c'); for (x = 12; x < 53; x++) if (has(ar, x, 57)) set(x, 57, b2.b, 'c'); }
      if (sh === 'robe') { paint(body, a, 'c', { shade: 2 }); paint(polyM([[26, 46], [38, 46], [32, 58]]), b2, 'c'); paint(neck, sk, 's', { outline: false }); }
      if (sh === 'shirt') { paint(body, a, 'c', { shade: 2 }); for (x = 10; x < 56; x += 4) for (var y = 50; y < 64; y += 4) if (has(body, x, y)) set(x + ((y / 4) % 2) * 2, y, b2.b, 'c'); paint(neck, sk, 's', { outline: false }); }
    }
  }

  // ---------- предмети на голові ----------
  function headItem(it, lk) {
    var a = ramp(it.c[0]), b = ramp(it.c[1]), sh = it.sh;
    if (sh === 'acorn') { var m = fromFn(14, 6, 50, 22, function (x, y) { var a1 = (x - CX) / 16, b1 = (y - 18) / 10; return a1 * a1 + b1 * b1 <= 1 && y < 20.5; }); paint(m, a, 'i', { shade: 2 }); for (var x = 18; x < 47; x += 3) for (var y = 10; y < 20; y += 3) if (has(m, x, y)) set(x + (y % 2), y, b.b, 'i'); paint(capM(32, 7, 34, 3, 1.2), ramp('#6a4a2a'), 'i'); }
    if (sh === 'mush') { var mm = fromFn(8, 2, 56, 22, function (x, y) { var a1 = (x - CX) / 23, b1 = (y - 18) / 14; return a1 * a1 + b1 * b1 <= 1 && y < 19.5; }); paint(mm, a, 'i', { shade: 2 }); [[20, 10, 3], [31, 7, 2.6], [42, 11, 3], [26, 15, 2], [38, 15, 2]].forEach(function (d) { flat(ellM(d[0], d[1], d[2], d[2] * 0.8), b.b, 'i'); }); }
    if (sh === 'crown') { var c = polyM([[20, 18], [20, 6], [25, 12], [32, 3], [39, 12], [44, 6], [44, 18]]); paint(c, a, 'i', { shade: 2 }); flat(ellM(32, 13, 2, 2), b.b, 'i'); flat(ellM(24, 15, 1.2, 1.2), b.b, 'i'); flat(ellM(40, 15, 1.2, 1.2), b.b, 'i'); }
    if (sh === 'helm') { var h = fromFn(16, 8, 48, 32, function (x, y) { var a1 = (x - CX) / 15.5, b1 = (y - 25) / 16; return a1 * a1 + b1 * b1 <= 1 && y < 27; }); paint(h, a, 'i', { shade: 2 }); px(b.b, 31, 8, 2, 18, 'i'); px(a.d2, 17, 26, 30, 2, 'i'); }
    if (sh === 'hood') { var hd = fromFn(12, 6, 52, 56, function (x, y) { var a1 = (x - CX) / 19, b1 = (y - 30) / 22; return a1 * a1 + b1 * b1 <= 1; }); return { back: hd, rp: a, trim: b }; }
    if (sh === 'glasses') { glasses({ glasses: 1, glassCol: it.c[0] }); }
    if (sh === 'leafears') { paint(polyM([[19, 28], [9, 21], [19, 33]]), a, 'i'); paint(polyM([[45, 28], [55, 21], [45, 33]]), a, 'i'); }
    return null;
  }
  function glasses(lk) {
    if (!lk.glasses) return;
    var c = ramp(lk.glassCol || '#2a1e14').b, lens = 'rgba(200,230,255,0.35)';
    function frame(cx) {
      if (lk.glasses === 1) { var r = ellM(cx, 31, 4.2, 3.6), inner = ellM(cx, 31, 3.1, 2.6); each(sub(r, inner), function (x, y) { set(x, y, c, 'g'); }); }
      if (lk.glasses === 2) { for (var x = cx - 4; x <= cx + 4; x++) { set(x, 28, c, 'g'); set(x, 34, c, 'g'); } for (var y = 28; y <= 34; y++) { set(cx - 4, y, c, 'g'); set(cx + 4, y, c, 'g'); } }
      if (lk.glasses === 3) { for (x = cx - 4; x <= cx + 4; x++) set(x, 31, c, 'g'); var hm = sub(ellM(cx, 31, 4.3, 3.7), ellM(cx, 31, 3.2, 2.6)); each(hm, function (x, y) { if (y >= 31) set(x, y, c, 'g'); }); }
      set(cx - 2, 30, '#ffffff', 'g');
    }
    frame(26); frame(38); set(31, 30, c, 'g'); set(32, 30, c, 'g'); set(33, 30, c, 'g');
    set(20, 30, c, 'g'); set(44, 30, c, 'g');
  }

  // ---------- головна функція ----------
  var P = {};
  P.W = W; P.H = H;
  // opts: {bg:true, blink:false, happy:false, items:{}, pet:item, t}
  P.draw = function (ctx, look, opts) {
    opts = opts || {}; var lk = L.norm(look), it = opts.items || {};
    BUF = new Array(W * H); TAG = new Array(W * H);
    var sk = ramp(lk.skin), hc = lk.hairCol, hr = ramp(hc), er = ramp(lk.eyeCol);
    // тло
    if (opts.bg !== false) {
      var bgr = ramp(lk.bg || '#3e5a2a');
      for (var y = 0; y < H; y++) for (var x = 0; x < W; x++) { var dx = x - 32, dy = y - 26, d = Math.sqrt(dx * dx + dy * dy); set(x, y, d < 20 ? bgr.l : d < 28 ? bgr.b : d < 34 ? bgr.d : bgr.d2, 'bg'); }
      for (var k = 0; k < 18; k++) { var sx = (k * 37 + 11) % 64, sy = (k * 23 + 5) % 60; if (Math.abs(sx - 32) > 17) set(sx, sy, bgr.l2, 'bg'); }
    }
    if (it.aura) { var au = it.aura.c, tt = opts.t || 0; for (k = 0; k < 16; k++) { var ax = (k * 13 + Math.floor(tt / 3) * (k % 3 + 1)) % 60 + 2, ay = 60 - ((k * 17 + tt) % 56); set(ax, ay, au[k % 2], 'a'); set(ax + 1, ay, au[k % 2], 'a'); } }
    if (it.cape) { var cp = ramp(it.cape.c[0]); paint(fromFn(4, 40, 60, 64, function (x, y) { return Math.abs(x - CX) < 14 + (y - 40) * 1.6; }), cp, 'k', { shade: 2 }); }
    var hood = it.head && it.head.sh === 'hood' ? headItem(it.head, lk) : null;
    if (hood) paint(hood.back, hood.rp, 'i', { shade: 2 });
    // волосся ззаду
    var back = hairBack(lk);
    if (!hood && back.n) { paint(back, hr, 'hb', { shade: 2 }); hairSheen(back, hr, 'hb'); }
    // тулуб
    torso(lk, it);
    if (hood) { var hb = sub(fromFn(14, 40, 50, 52, function (x, y) { var a = (x - CX) / 18, b = (y - 47) / 5; return a * a + b * b <= 1; }), M()); paint(hb, hood.rp, 'i'); }
    // вуха
    var ears = M(); ellM(19.4, 30, 2.2, 3.4, ears); ellM(44.6, 30, 2.2, 3.4, ears);
    paint(ears, sk, 'h');
    set(19, 30, sk.d, 'h'); set(45, 30, sk.d, 'h');
    // голова
    var head = headM(lk);
    paint(head, sk, 'h', { shade: 2 });
    // світло на щоці, тінь під підборіддям
    each(head, function (x, y) { if (y > 38 && x > 26) set(x, y, sk.d, 'h'); });
    if (lk.blush) { px('#f08a8a', 22, 35, 3, 1, 'h'); px('#f08a8a', 39, 35, 3, 1, 'h'); px(sk.l2, 23, 34, 1, 1, 'h'); }
    if (lk.freckles) { [[23, 33], [25, 34], [22, 35], [40, 33], [42, 34], [39, 35], [30, 33], [35, 33]].forEach(function (p) { set(p[0], p[1], sk.d2, 'h'); }); }
    // сережки
    if (lk.ear) { var ec = ramp(lk.earCol || '#e8c040'); if (lk.ear === 1) { set(18, 33, ec.l2, 'j'); set(45, 33, ec.b, 'j'); } else { [[18, 33], [17, 34], [17, 35], [18, 36], [19, 35]].forEach(function (p) { set(p[0], p[1], ec.b, 'j'); set(64 - p[0], p[1], ec.b, 'j'); }); } }
    // обличчя
    var blink = opts.blink, happy = opts.happy;
    var eshadow = lk.shadow ? ramp(lk.shadow).b : null;
    eye(lk, 23, 29, false, blink, sk, er, eshadow); eye(lk, 35, 29, true, blink, sk, er, eshadow);
    if (happy && !blink) { // усміхнені очі-дужки
      [23, 35].forEach(function (cx) { for (var r = 0; r < 5; r++) for (var c = 0; c < 6; c++) if (tag(cx + c, 29 + r) === 'e') set(cx + c, 29 + r, sk.b, 'h'); set(cx + 1, 31, sk.o, 'e'); set(cx + 2, 30, sk.o, 'e'); set(cx + 3, 30, sk.o, 'e'); set(cx + 4, 31, sk.o, 'e'); });
    }
    nose(lk, sk); mouth(lk, sk, happy);
    beard(lk, sk, hc);
    // волосся спереду
    if (!hood) {
      var front = hairFront(lk);
      if (lk.hair === 8) { // бокова щетина ірокеза
        each(hairCapM(lk), function (x, y) { if (!has(front, x, y) && tag(x, y) === 'h' && (x + y) % 2 && y < 19 && Math.abs(x - CX) > 4) set(x, y, hr.d, 'h'); });
      }
      paint(front, hr, 'hf', { shade: 2, keep: function (x, y) { return false; } });
      hairSheen(front, hr, 'hf');
      if (lk.hairTip) { var tp = ramp(lk.hairTip); each(front, function (x, y) { if (y > 22) set(x, y, get(x, y) === hr.d2 ? tp.d : tp.b, 'hf'); }); each(back, function (x, y) { if (y > 40 && tag(x, y) === 'hb') set(x, y, tp.b, 'hb'); }); }
      // тінь від волосся на лобі
      each(front, function (x, y) { for (var k = 1; k <= 2; k++) { var t = tag(x, y + k); if (t === 'h' && !has(front, x, y + k)) set(x, y + k, k === 1 ? sk.d2 : sk.d, 'h'); } });
    } else {
      var rim = sub(fromFn(14, 8, 50, 46, function (x, y) { var a = (x - CX) / 17, b = (y - 30) / 20; return a * a + b * b <= 1; }), fromFn(18, 12, 46, 44, function (x, y) { var a = (x - CX) / 13.6, b = (y - 31) / 16; return a * a + b * b <= 1; }));
      paint(rim, hood.rp, 'i'); each(rim, function (x, y) { if (y < 14) set(x, y, hood.trim.b, 'i'); });
    }
    brows(lk, sk, hc, 26);
    glasses(lk);
    if (it.head && it.head.sh !== 'hood') headItem(it.head, lk);
    if (it.face) headItem(it.face, lk);
    // пет у кутку
    if (opts.pet && window.MohoAvatar) { /* пет малюється окремо, див. drawPetCorner */ }
    // вивести
    ctx.clearRect(0, 0, W, H);
    for (var i = 0; i < W * H; i++) if (BUF[i]) { ctx.fillStyle = BUF[i]; ctx.fillRect(i % W, (i / W) | 0, 1, 1); }
  };
  // Анімація портрета: моргання, радість.
  P.animate = function (canvas, getState) {
    canvas.width = W; canvas.height = H;
    var ctx = canvas.getContext('2d'), t = 0, last = '';
    function frame() {
      if (!canvas.isConnected) { clearInterval(id); return; }
      var s = getState(), blink = t % 40 === 0 || t % 40 === 1 || (t % 97 === 3);
      var sig = JSON.stringify(s) + blink + (s.items && s.items.aura ? t : '');
      if (sig !== last) { P.draw(ctx, s.av, { items: s.items, blink: blink, happy: s.happy, t: t }); last = sig; }
      t++;
    }
    var id = setInterval(frame, 110); frame();
    return function () { clearInterval(id); };
  };
  window.MohoPortrait = P;
})();
