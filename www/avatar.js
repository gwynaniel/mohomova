/* Мохомова — піксельний аватар у стилі Stardew Valley / Terraria.
   Усе малюється округлими піксельними фігурами (еліпси, капсули) з автоматичним темним контуром,
   тож персонаж не виглядає «квадратним». Полотно 48×48, персонаж стоїть на y≈43. */
(function () {
  var W = 48, H = 48;
  var A = {};
  A.SKIN = ['#f4d6b6', '#e2b48c', '#bf855a', '#7d5234', '#9cc07a'];
  A.SKIN_N = ['Світла', 'Пшенична', 'Смаглява', 'Темна', 'Гоблінська'];
  A.HAIRCOL = ['#6a4422', '#241a12', '#e2b95e', '#b4483a', '#5e8436', '#d8d8e8'];
  A.HAIRCOL_N = ['Каштанове', 'Чорне', 'Русяве', 'Руде', 'Мохове', 'Срібне'];
  A.EYECOL = ['#6a4426', '#3a6ab0', '#3f8a3a', '#7a8494', '#c9952e', '#8a4ab0'];
  A.EYECOL_N = ['Карі', 'Блакитні', 'Зелені', 'Сірі', 'Бурштинові', 'Фіолетові'];
  A.TOPCOL = ['#86ad52', '#d4573b', '#4a7fb0', '#c9a44a', '#8a6a44', '#7a4a9a'];
  A.HAIR = {
    f: ['Довге пряме', 'Хвостик', 'Кучеряве каре'],
    m: ['Коротка стрижка', 'Скуйовджене', 'Пучок']
  };
  A.OUTFITS = ['Туніка мандрівника', 'Комбінезон фермера', 'Сукня травниці'];
  A.IDLES = [
    { id: 'breathe', n: 'Спокій', d: 'Є з самого початку' },
    { id: 'wave', n: 'Помах рукою', d: 'Загальний рівень 10' },
    { id: 'read', n: 'Читання', d: '5 виконаних контрактів' },
    { id: 'hop', n: 'Підстрибування', d: 'Загальний рівень 20' },
    { id: 'dance', n: 'Танець', d: '15 виконаних контрактів' },
    { id: 'sleep', n: 'Дрімота', d: 'Тижневий похід' },
    { id: 'magic', n: 'Чари', d: 'Перемога над босом' },
    { id: 'float', n: 'Левітація', d: 'Загальний рівень 30' }
  ];

  function shade(hex, k) {
    var n = parseInt(hex.slice(1), 16), r = n >> 16, g = (n >> 8) & 255, b = n & 255;
    r = Math.max(0, Math.min(255, Math.round(r * k))); g = Math.max(0, Math.min(255, Math.round(g * k))); b = Math.max(0, Math.min(255, Math.round(b * k)));
    return '#' + ((1 << 24) + (r << 16) + (g << 8) + b).toString(16).slice(1);
  }
  function outl(c) { return shade(c, 0.5); }
  A.shade = shade;

  // ---------- піксельний буфер ----------
  var X, BUF, OX = 0, OY = 0;
  function px(c, x, y) { x = Math.round(x + OX); y = Math.round(y + OY); if (x < 0 || y < 0 || x >= W || y >= H) return; BUF[y * W + x] = c; }
  function P(c, x, y, w, h) { w = w || 1; h = h || 1; for (var j = 0; j < h; j++) for (var i = 0; i < w; i++) px(c, x + i, y + j); }
  // маска: функція (x,y) -> bool у межах рамки
  function mask(x0, y0, x1, y1, f) {
    var m = [];
    for (var y = Math.floor(y0) - 1; y <= Math.ceil(y1) + 1; y++) for (var x = Math.floor(x0) - 1; x <= Math.ceil(x1) + 1; x++) if (f(x + 0.5, y + 0.5)) m.push([x, y]);
    return m;
  }
  function paint(m, c, o) {
    if (o !== false) {
      var oc = o || outl(c), seen = {};
      for (var k = 0; k < m.length; k++) seen[m[k][0] + ',' + m[k][1]] = 1;
      for (k = 0; k < m.length; k++) {
        var x = m[k][0], y = m[k][1];
        [[1, 0], [-1, 0], [0, 1], [0, -1]].forEach(function (d) { if (!seen[(x + d[0]) + ',' + (y + d[1])]) px(oc, x + d[0], y + d[1]); });
      }
    }
    for (var i = 0; i < m.length; i++) px(c, m[i][0], m[i][1]);
  }
  function ell(c, cx, cy, rx, ry, o) { paint(mask(cx - rx, cy - ry, cx + rx, cy + ry, function (x, y) { var a = (x - cx) / rx, b = (y - cy) / ry; return a * a + b * b <= 1; }), c, o); }
  // капсула між двома точками заданої товщини
  function cap(c, x1, y1, x2, y2, r, o) {
    paint(mask(Math.min(x1, x2) - r, Math.min(y1, y2) - r, Math.max(x1, x2) + r, Math.max(y1, y2) + r, function (x, y) {
      var dx = x2 - x1, dy = y2 - y1, L = dx * dx + dy * dy, t = L ? Math.max(0, Math.min(1, ((x - x1) * dx + (y - y1) * dy) / L)) : 0;
      var ex = x - (x1 + t * dx), ey = y - (y1 + t * dy); return ex * ex + ey * ey <= r * r;
    }), c, o);
  }
  // заокруглений прямокутник
  function rr(c, x, y, w, h, r, o) { paint(mask(x, y, x + w, y + h, function (a, b) { var dx = Math.max(x + r - a, 0, a - (x + w - r)), dy = Math.max(y + r - b, 0, b - (y + h - r)); return a >= x && a <= x + w && b >= y && b <= y + h && dx * dx + dy * dy <= r * r; }), c, o); }
  // трапеція (ширина зверху wt, знизу wb) з округленими кутами
  function trap(c, cx, y, wt, wb, h, r, o) {
    paint(mask(cx - Math.max(wt, wb) / 2, y, cx + Math.max(wt, wb) / 2, y + h, function (a, b) {
      var t = (b - y) / h, hw = (wt + (wb - wt) * t) / 2; if (b < y || b > y + h || Math.abs(a - cx) > hw) return false;
      var cy = b - y < r ? y + r : (y + h - b < r ? y + h - r : b), cxx = Math.abs(a - cx) > hw - r ? cx + Math.sign(a - cx) * (hw - r) : a;
      var dx = a - cxx, dy = b - cy; return dx * dx + dy * dy <= r * r;
    }), c, o);
  }
  function poly(c, pts, o) {
    var xs = pts.map(function (p) { return p[0]; }), ys = pts.map(function (p) { return p[1]; });
    paint(mask(Math.min.apply(0, xs), Math.min.apply(0, ys), Math.max.apply(0, xs), Math.max.apply(0, ys), function (x, y) {
      var inside = false; for (var i = 0, j = pts.length - 1; i < pts.length; j = i++) { var xi = pts[i][0], yi = pts[i][1], xj = pts[j][0], yj = pts[j][1]; if (((yi > y) !== (yj > y)) && (x < (xj - xi) * (y - yi) / (yj - yi) + xi)) inside = !inside; } return inside;
    }), c, o);
  }
  function flush(ctx, ox, oy) {
    for (var y = 0; y < H; y++) for (var x = 0; x < W; x++) { var c = BUF[y * W + x]; if (c) { ctx.fillStyle = c; ctx.fillRect((ox || 0) + x, (oy || 0) + y, 1, 1); } }
  }

  // ---------- волосся (ті самі стилі, що й на портреті) ----------
  var HX = 24, HY = 13; // центр голови
  function R(hex) { return window.MohoLook ? MohoLook.ramp(hex) : { b: hex, d: shade(hex, .8), d2: shade(hex, .65), l: shade(hex, 1.1), l2: shade(hex, 1.25), o: shade(hex, .45) }; }
  function hairBack(lk, by) {
    var r = R(lk.hairCol), c = r.b, o = r.o, s = lk.hair;
    if (s === 2) { rr(c, 14, 9 + by, 20, 18, 6, o); }
    if (s === 3) { rr(c, 13, 9 + by, 22, 20, 7, o); P(r.d, 14, 24 + by, 1, 3); P(r.d, 33, 24 + by, 1, 3); }
    if (s === 4) { rr(c, 14, 8 + by, 20, 14, 6, o); }
    if (s === 5) { cap(c, 33, 12 + by, 36, 23 + by, 2.4, o); }
    if (s === 6) { ell(c, HX, 2.5 + by, 4, 3.2, o); }
    if (s === 7) { for (var i = 0; i < 6; i++) ell(c, 15 + i * 3.6, 6 + by + (i % 2) * 1.5, 3.4, 3.4, o); ell(c, 15, 15 + by, 3, 4, o); ell(c, 33, 15 + by, 3, 4, o); }
    if (s === 9) { for (var k = 0; k < 4; k++) ell(c, 15.5 + k * 0.3, 19 + by + k * 3, 2, 1.8, o); }
  }
  function hairFront(lk, by) {
    var r = R(lk.hairCol), c = r.b, d = r.d, l = r.l2, o = r.o, s = lk.hair, y = HY + by;
    if (s !== 8) paint(mask(HX - 10, y - 10, HX + 10, y + 2, function (a, b) { var A1 = (a - HX) / 9.6, B1 = (b - y + 0.5) / 9; return A1 * A1 + B1 * B1 <= 1 && b < y - 1.5 + Math.abs(a - HX) * 0.35; }), c, o);
    if (s === 1) poly(c, [[HX - 9, y - 4], [HX - 7, y - 11], [HX - 4, y - 7], [HX - 1, y - 12], [HX + 2, y - 7], [HX + 6, y - 11], [HX + 9, y - 4]], o);
    if (s === 2 || s === 3) { cap(c, 15, y - 3, 15, y + 9, 2.2, false); cap(c, 33, y - 3, 33, y + 9, 2.2, false); }
    if (s === 4) { cap(c, 15, y - 3, 15, y + 6, 2.2, false); cap(c, 33, y - 3, 33, y + 6, 2.2, false); }
    if (s === 7) { for (var i = -2; i <= 2; i++) ell(c, HX + i * 4, y - 6 + Math.abs(i) * 1.2, 3, 2.6, false); }
    if (s === 8) { rr(c, HX - 3, y - 13, 6, 9, 2, o); P(d, HX - 8, y - 6, 3, 1); P(d, HX + 6, y - 6, 3, 1); }
    if (s === 9) cap(c, 15.5, y - 2, 15.5, y + 6, 2, false);
    var bg = lk.bangs;
    if (bg === 1) for (var x = HX - 8; x <= HX + 8; x++) P(c, x, y - 5, 1, x % 2 ? 2 : 3);
    if (bg === 2) poly(c, [[HX - 9, y - 6], [HX + 9, y - 6], [HX + 9, y - 3], [HX - 4, y - 2], [HX - 9, y + 1]], false);
    if (bg === 3) { poly(c, [[HX - 1, y - 8], [HX - 9, y - 4], [HX - 9, y + 1]], false); poly(c, [[HX + 1, y - 8], [HX + 9, y - 4], [HX + 9, y + 1]], false); }
    if (bg === 4) for (var t = 0; t < 5; t++) poly(c, [[HX - 9 + t * 4, y - 6], [HX - 6 + t * 4, y - 6], [HX - 7 + t * 4, y - 2]], false);
    if (bg === 5) poly(c, [[HX - 3, y - 7], [HX + 9, y - 6], [HX + 9, y + 4], [HX + 3, y - 2]], false);
    P(l, HX - 4, y - 8, 5, 1); P(d, HX + 2, y - 5, 4, 1);
  }

  // ---------- тіло ----------
  function body(lk, pose) {
    var sk = R(lk.skin), skin = sk.b, sd = sk.d, sk2 = sk.l2;
    var tr = R(lk.top), top = tr.b, topD = tr.d, topL = tr.l, t2 = R(lk.top2);
    var by = pose.by, lg = pose.leg || 0, cl = lk.clothes;
    var pants = R(lk.pants || '#4d3c2b').b, shoe = R(lk.shoes || '#3a2a1e').b;
    var dress = cl === 3;
    // ноги
    if (dress) { cap(skin, 20, 35, 20 - lg, 40, 1.6, sk.o); cap(skin, 28, 35, 28 + lg, 40, 1.6, sk.o); }
    else { cap(pants, 20.5, 32 + by, 20.5 - lg, 39.5, 2.3); cap(pants, 27.5, 32 + by, 27.5 + lg, 39.5, 2.3); }
    ell(shoe, 20 - lg - 0.5, 41.5, 3.2, 1.8); ell(shoe, 28 + lg + 0.5, 41.5, 3.2, 1.8);
    function arm(side, mode) {
      var sx = side === 'L' ? 16.5 : 31.5, sy = 24 + by, dir = side === 'L' ? -1 : 1, hx, hy;
      if (mode === 'up') { hx = sx + dir * 2; hy = 13 + by; }
      else if (mode === 'wave1') { hx = sx + dir * 4; hy = 15 + by; }
      else if (mode === 'wave2') { hx = sx + dir * 1; hy = 14 + by; }
      else if (mode === 'front') { hx = side === 'L' ? 20 : 28; hy = 30 + by; }
      else if (mode === 'swingF') { hx = sx + dir * 0.5 + 1; hy = 31 + by; }
      else if (mode === 'swingB') { hx = sx + dir * 0.5 - 1; hy = 31 + by; }
      else { hx = sx + dir * 1; hy = 31 + by; }
      var sleeve = cl === 4 ? top : cl === 3 ? skin : top;
      cap(sleeve, sx, sy, (sx + hx) / 2, (sy + hy) / 2, 2, cl === 3 ? sk.o : tr.o);
      cap(skin, (sx + hx) / 2, (sy + hy) / 2, hx, hy, 1.7, sk.o);
      ell(skin, hx, hy, 1.9, 1.9, sk.o);
    }
    // тулуб
    if (dress) { trap(top, 24, 22 + by, 13, 19, 14 - by, 3, tr.o); P(topL, 21, 24 + by, 2, 6); P(t2.b, 20, 22 + by, 1, 2); P(t2.b, 27, 22 + by, 1, 2); P(topD, 18, 33 + by, 12, 1); }
    else {
      trap(top, 24, 22 + by, 14, 13, 11, 3.5, tr.o); P(topL, 19, 24 + by, 2, 5); P(topD, 19, 31 + by, 10, 1);
      if (cl === 0) { P(t2.b, 18, 30 + by, 12, 1); P(skin, 23, 22 + by, 2, 2); }
      if (cl === 1) { P(t2.b, 19, 22 + by, 10, 1); P(t2.l2, 22, 23 + by, 1, 3); P(t2.l2, 26, 23 + by, 1, 3); P(topD, 20, 28 + by, 8, 1); }
      if (cl === 2) { P('#f4efe6', 21, 22 + by, 2, 2); P('#f4efe6', 25, 22 + by, 2, 2); P(t2.d, 24, 24 + by, 1, 7); }
      if (cl === 4) { rr(t2.b, 21.5, 22 + by, 5, 10, 1, false); P(tr.o, 21, 23 + by, 1, 8); P(tr.o, 27, 23 + by, 1, 8); }
      if (cl === 5) { P(topD, 21, 22 + by, 6, 1); P(t2.b, 18, 27 + by, 12, 1); }
    }
    arm('L', pose.armL || 'down'); arm('R', pose.armR || 'down');
    P(sd, 22, 21 + by, 4, 2);
    // голова
    var y = HY + by;
    ell(skin, HX, y, 9.4, 8.6, sk.o);
    ell(sd, HX + 3, y + 4, 4.5, 2.6, false); ell(skin, HX, y, 8, 7.2, false); P(sk2, HX - 5, y - 4, 3, 1);
    ell(skin, HX - 9.4, y + 1, 1.4, 2, sk.o); ell(skin, HX + 9.4, y + 1, 1.4, 2, sk.o);
    if (lk.ear) { var ec = R(lk.earCol || '#e8c040').b; P(ec, HX - 10, y + 3, 1, lk.ear === 2 ? 2 : 1); P(ec, HX + 10, y + 3, 1, lk.ear === 2 ? 2 : 1); }
    // обличчя
    var ey = y + 1, er = R(lk.eyeCol), ink = sk.o;
    if (pose.eyes === 'closed') { P(ink, HX - 6, ey + 1, 3, 1); P(ink, HX + 3, ey + 1, 3, 1); }
    else if (pose.eyes === 'happy') { P(ink, HX - 5, ey, 1, 1); P(ink, HX - 6, ey + 1, 1, 1); P(ink, HX - 4, ey + 1, 1, 1); P(ink, HX + 4, ey, 1, 1); P(ink, HX + 3, ey + 1, 1, 1); P(ink, HX + 5, ey + 1, 1, 1); }
    else if (pose.eyes === 'down') { P(ink, HX - 6, ey + 1, 3, 1); P(ink, HX + 3, ey + 1, 3, 1); P(er.b, HX - 5, ey + 2, 2, 1); P(er.b, HX + 4, ey + 2, 2, 1); }
    else {
      P(ink, HX - 6, ey - 1, 3, 1); P(ink, HX + 3, ey - 1, 3, 1);
      P(er.b, HX - 6, ey, 3, 3); P(er.b, HX + 3, ey, 3, 3); P(er.d, HX - 6, ey, 3, 1); P(er.d, HX + 3, ey, 3, 1);
      P(er.o, HX - 5, ey + 1, 2, 2); P(er.o, HX + 4, ey + 1, 2, 2);
      P('#ffffff', HX - 6, ey, 1, 1); P('#ffffff', HX + 3, ey, 1, 1);
    }
    if (lk.sex === 'f') { P(ink, HX - 7, ey - 1, 1, 1); P(ink, HX + 6, ey - 1, 1, 1); }
    if (lk.blush) { P('#e8968e', HX - 8, ey + 3, 2, 1); P('#e8968e', HX + 6, ey + 3, 2, 1); }
    P(shade(skin, 0.72), HX - 1, ey + 3, 1, 1);
    if (pose.eyes === 'happy' || lk.mouth === 1) { P('#9a4b3c', HX - 2, ey + 5, 5, 1); P('#fbf6ee', HX - 1, ey + 5, 3, 1); P('#9a4b3c', HX - 1, ey + 6, 3, 1); }
    else if (lk.mouth === 4) { P('#6a2a2a', HX - 1, ey + 5, 2, 2); }
    else P('#9a4b3c', HX - 1, ey + 5, 3, 1);
    if (lk.beard >= 2) { var bc = R(lk.hairCol); P(bc.b, HX - 3, ey + 4, 7, 1); if (lk.beard >= 3) { rr(bc.b, HX - 6, ey + 5, 13, lk.beard === 4 ? 6 : 4, 2, bc.o); P('#9a4b3c', HX - 1, ey + 5, 3, 1); } }
    else if (lk.beard === 1) for (var bx = HX - 6; bx <= HX + 6; bx += 2) P(sd, bx, ey + 6, 1, 1);
    if (lk.glasses) { var gc = R(lk.glassCol || '#2a1e14').b; P(gc, HX - 7, ey - 1, 5, 1); P(gc, HX + 2, ey - 1, 5, 1); P(gc, HX - 7, ey + 2, 5, 1); P(gc, HX + 2, ey + 2, 5, 1); P(gc, HX - 2, ey, 4, 1); }
  }

  // ---------- предмети на персонажі ----------
  function cape(it, by) { var a = it.c[0], b = it.c[1]; trap(a, 24, 21 + by, 14, 20, 18 - by, 3); if (it.sh === 'fern') { for (var i = 0; i < 6; i++) { P(b, 17 + i, 25 + i * 2 + by, 1, 1); P(b, 31 - i, 25 + i * 2 + by, 1, 1); } } else P(b, 17, 37, 14, 1); }
  function head(it, by) {
    var a = it.c[0], b = it.c[1], sh = it.sh, y = HY + by;
    if (sh === 'acorn') { ell(a, HX, y - 6, 10, 4.6); for (var i = HX - 7; i <= HX + 7; i += 3) P(b, i, y - 7 + (i % 2), 1, 1); cap(shade(a, 0.7), HX, y - 11, HX + 1, y - 13, 1); }
    if (sh === 'mush') { ell(a, HX, y - 7, 13, 5.5); P(b, HX - 8, y - 9, 3, 2); P(b, HX - 1, y - 11, 3, 2); P(b, HX + 6, y - 8, 3, 2); P(shade(a, 0.75), HX - 11, y - 4, 22, 1); }
    if (sh === 'crown') { poly(a, [[HX - 8, y - 4], [HX - 8, y - 11], [HX - 4, y - 7], [HX, y - 13], [HX + 4, y - 7], [HX + 8, y - 11], [HX + 8, y - 4]]); P(b, HX - 1, y - 8, 2, 2); P(b, HX - 6, y - 6, 1, 1); P(b, HX + 5, y - 6, 1, 1); }
    if (sh === 'helm') { ell(a, HX, y - 3, 10.5, 9.5); P(b, HX - 1, y - 12, 2, 9); rr(shade(a, 0.7), HX - 8, y - 1, 16, 3, 1, false); ell('#e2b48c', HX, y + 4, 6, 3.5, false); }
    if (sh === 'hood') { ell(a, HX, y - 2, 11, 10.5); ell(A_SKINTMP, HX, y + 2, 7.5, 6.5, false); P(b, HX - 8, y - 9, 16, 1); }
  }
  var A_SKINTMP = '#f4d6b6';
  function face(it, by) {
    var a = it.c[0], b = it.c[1], y = HY + by;
    if (it.sh === 'glasses') { ell(a, HX - 4.5, y + 2, 3, 2.6); ell(a, HX + 4.5, y + 2, 3, 2.6); ell(b, HX - 4.5, y + 2, 2, 1.6, false); ell(b, HX + 4.5, y + 2, 2, 1.6, false); P(a, HX - 1, y + 1, 2, 1); }
    if (it.sh === 'leafears') { poly(a, [[HX - 9, y], [HX - 15, y - 4], [HX - 10, y + 3]]); poly(a, [[HX + 9, y], [HX + 15, y - 4], [HX + 10, y + 3]]); P(b, HX - 12, y - 1, 2, 1); P(b, HX + 11, y - 1, 2, 1); }
  }
  function torso(it, by) {
    var a = it.c[0], b = it.c[1], sh = it.sh;
    if (sh === 'scarf') { cap(a, 18, 22 + by, 30, 22 + by, 2); cap(a, 27, 23 + by, 28, 29 + by, 1.6); P(b, 20, 22 + by, 1, 1); P(b, 25, 22 + by, 1, 1); P(b, 27, 28 + by, 2, 1); }
    if (sh === 'shirt') { trap(a, 24, 22 + by, 14, 13, 10, 3.5); for (var i = 18; i < 30; i += 3) { P(b, i, 25 + by, 1, 1); P(b, i + 1, 29 + by, 1, 1); } }
    if (sh === 'vest') { rr(a, 17.5, 22 + by, 5, 10, 1.5); rr(a, 25.5, 22 + by, 5, 10, 1.5); P(b, 21, 26 + by, 1, 1); P(b, 21, 29 + by, 1, 1); }
    if (sh === 'armor') { trap(a, 24, 22 + by, 15, 14, 10, 3); P(b, 18, 25 + by, 12, 1); P(b, 18, 28 + by, 12, 1); ell(a, 16, 23 + by, 3, 2.2); ell(a, 32, 23 + by, 3, 2.2); }
    if (sh === 'robe') { trap(a, 24, 22 + by, 15, 21, 19 - by, 3); P(b, 23, 22 + by, 2, 19 - by); }
  }
  function held(it, by, pose) {
    var a = it.c[0], b = it.c[1], sh = it.sh;
    var up = pose.armR === 'up' || pose.armR === 'wave1' || pose.armR === 'wave2';
    var hx = up ? 34 : 33, hy = up ? 14 + by : 31 + by;
    if (sh === 'staff') { cap(a, hx, hy - 14, hx, hy + 9, 0.9); ell(b, hx, hy - 16, 2.4, 2.4); P('#ffffff', hx - 1, hy - 17, 1, 1); }
    if (sh === 'lantern') { P(a, hx, hy + 1, 1, 2); rr(b, hx - 2, hy + 3, 5, 5, 1.5, a); P('#fff6c0', hx, hy + 5, 1, 1); }
    if (sh === 'quill') { cap(b, hx, hy - 1, hx + 1, hy + 2, 0.6); ell(a, hx + 2, hy - 5, 1.6, 4); }
    if (sh === 'book') { rr(a, hx - 1, hy - 3, 6, 7, 1); P(b, hx, hy - 2, 4, 5); }
    if (sh === 'horn') { cap(a, hx, hy, hx + 3, hy - 6, 1.6); ell(a, hx + 4, hy - 8, 2.4, 2); P(b, hx + 3, hy - 8, 2, 1); }
    if (sh === 'fang') { poly(a, [[hx - 1, hy + 1], [hx + 3, hy + 1], [hx + 1, hy - 8]]); P(b, hx - 1, hy + 1, 4, 1); }
  }

  // ---------- пети (стоять праворуч унизу) ----------
  function pet(it, t, px0, py0) {
    var a = it.c[0], b = it.c[1], sh = it.sh, ink = '#1a1208';
    var ph = Math.floor(t / 4) % 2, x = px0 == null ? 38 : px0, y = py0 == null ? 41 : py0; // y — земля
    if (sh === 'owl') { var f = Math.round(Math.sin(t / 3) * 1.5) - 6; ell(a, x, y - 5 + f, 4, 4.5); P(a, x - 3, y - 10 + f, 1, 2); P(a, x + 3, y - 10 + f, 1, 2); ell(b, x - 1.6, y - 6 + f, 1.6, 1.6, false); ell(b, x + 1.6, y - 6 + f, 1.6, 1.6, false); P(ink, x - 2, y - 6 + f, 1, 1); P(ink, x + 1, y - 6 + f, 1, 1); P('#d4573b', x, y - 4 + f, 1, 1); cap(shade(a, 0.7), ph ? x - 4 : x + 4, y - 5 + f, ph ? x - 5 : x + 5, y - 3 + f, 0.9); }
    else if (sh === 'snail') { cap(b, x - 4, y - 1, x + 4, y - 1, 1.4); cap(b, x + 4, y - 2, x + 5, y - 5 - ph, 0.7); ell(a, x - 1, y - 4, 3.4, 3.4); P(b, x - 1, y - 5, 2, 1); P(b, x, y - 4, 1, 1); }
    else if (sh === 'frog') { var j = ph ? -1 : 0; ell(a, x, y - 3 + j, 4.4, 3); ell(a, x - 2.4, y - 6 + j, 1.5, 1.5); ell(a, x + 2.4, y - 6 + j, 1.5, 1.5); P(ink, x - 3, y - 6 + j, 1, 1); P(ink, x + 2, y - 6 + j, 1, 1); P(ink, x - 2, y - 2 + j, 4, 1); }
    else if (sh === 'cat') { ell(a, x, y - 3, 4, 2.8); ell(a, x - 3, y - 7, 2.8, 2.6); poly(a, [[x - 5.5, y - 8], [x - 5, y - 11], [x - 3.5, y - 9]]); poly(a, [[x - 2.5, y - 9], [x - 1, y - 11], [x - 0.5, y - 8]]); P(b, x - 4, y - 7, 1, 1); P(b, x - 2, y - 7, 1, 1); cap(a, x + 4, y - 3, x + 6, y - 7 - ph, 0.8); }
    else if (sh === 'shroom') { var bb = ph; rr('#e9dfc4', x - 2, y - 5 + bb, 4, 5 - bb, 1.2); ell(a, x, y - 6 + bb, 4.6, 2.8); P(b, x - 2, y - 8 + bb, 1, 1); P(b, x + 2, y - 7 + bb, 1, 1); P(ink, x - 1, y - 3 + bb, 1, 1); P(ink, x + 1, y - 3 + bb, 1, 1); }
  }

  // ---------- аура ----------
  function aura(it, t) {
    for (var i = 0; i < 7; i++) {
      var ph = (t * 0.6 + i * 7) % 28;
      var x = 13 + ((i * 7 + Math.floor(t / 6)) % 22), y = 42 - ph;
      P(i % 2 ? it.c[0] : it.c[1], x, y, 1, 1);
    }
  }

  // ---------- кадр анімації ----------
  function poseFor(idle, t) {
    var p = { by: 0, dx: 0, dy: 0, armL: 'down', armR: 'down', eyes: 'open', fx: null, leg: 0 };
    var breath = (Math.floor(t / 8) % 2);
    var blink = t % 48 < 2;
    p.by = breath; if (blink) p.eyes = 'closed';
    switch (idle) {
      case 'wave': p.armR = (Math.floor(t / 3) % 2) ? 'wave1' : 'wave2'; break;
      case 'read': p.armL = 'front'; p.armR = 'front'; p.eyes = blink ? 'closed' : 'down'; p.fx = 'book'; break;
      case 'hop': { var seq = [0, 0, -1, -3, -4, -4, -3, -1, 0, 0, 0, 0]; p.dy = seq[t % seq.length]; p.by = 0; break; }
      case 'dance': { var sw = [-1, 0, 1, 0]; p.dx = sw[Math.floor(t / 3) % 4]; p.armL = (Math.floor(t / 6) % 2) ? 'up' : 'down'; p.armR = (Math.floor(t / 6) % 2) ? 'down' : 'up'; break; }
      case 'sleep': p.eyes = 'closed'; p.by = Math.floor(t / 12) % 2; p.fx = 'z'; break;
      case 'magic': p.armL = 'up'; p.armR = 'up'; p.fx = 'spark'; break;
      case 'float': p.dy = -3 - Math.round(Math.sin(t / 5) * 2); p.fx = 'float'; break;
      case 'cheer': { var hp = [0, -1, -3, -4, -3, -1, 0, 0]; p.dy = hp[t % 8]; p.by = 0; p.armL = 'up'; p.armR = (Math.floor(t / 2) % 2) ? 'wave1' : 'wave2'; p.eyes = 'happy'; break; }
      case 'walk': { var st = Math.floor(t / 2) % 4; p.leg = [1, 0, -1, 0][st]; p.by = st % 2 ? 0 : -1; p.dy = st % 2 ? 0 : -1; p.armL = p.leg > 0 ? 'swingB' : 'swingF'; p.armR = p.leg > 0 ? 'swingF' : 'swingB'; p.eyes = blink ? 'closed' : 'open'; break; }
    }
    return p;
  }

  function begin(ctx) { X = ctx; BUF = new Array(W * H); OX = 0; OY = 0; }

  // av: {sex, skin, hair, hairCol, eyes, outfit, top}; items: {slot: item}; opts: {bg:false, noPet:true}
  A.draw = function (ctx, av, items, idle, t, opts) {
    begin(ctx); opts = opts || {}; av = av || {};
    ctx.clearRect(0, 0, W, H);
    if (opts.bg !== false) {
      P('#132010', 0, 0, W, H);
      for (var i = 0; i < 4; i++) P('#1e2c14', 0, 36 + i * 2, W, 1);
      P('#2c4419', 0, 40, W, 8); P('#3e5a2a', 0, 40, W, 1);
      P('#86ad52', 4, 39, 1, 1); P('#86ad52', 44, 39, 1, 1); P('#86ad52', 9, 39, 1, 1); P('#86ad52', 40, 38, 1, 2);
    }
    items = items || {};
    if (window.MohoLook) av = MohoLook.norm(av);
    A_SKINTMP = av.skin || '#f4d6b6';
    var p = poseFor(idle || 'breathe', t || 0);
    var sw = p.dy < -2 ? 9 : 14;
    P('rgba(0,0,0,.35)', 24 - sw / 2, 42, sw, 2);
    OX = p.dx; OY = p.dy;
    if (items.cape) cape(items.cape, p.by);
    hairBack(av, p.by);
    body(av, p);
    if (items.body) torso(items.body, p.by);
    if (!items.head || items.head.sh === 'glasses' || (items.head.sh !== 'helm' && items.head.sh !== 'hood')) hairFront(av, p.by);
    if (items.head) head(items.head, p.by);
    if (items.face) face(items.face, p.by);
    if (p.fx === 'book') { rr('#8c3221', 18, 27 + p.by, 12, 7, 1); P('#e9dfc4', 19, 28 + p.by, 4, 5); P('#e9dfc4', 25, 28 + p.by, 4, 5); if (Math.floor(t / 10) % 2) P('#ecd062', 25, 28 + p.by, 1, 5); }
    else if (items.held) held(items.held, p.by, p);
    OX = 0; OY = 0;
    if (p.fx === 'z') { var zt = t % 24; P('#d6d6e6', 35 + (zt >> 3), 6 - (zt >> 2), 3, 1); P('#d6d6e6', 37 + (zt >> 3), 7 - (zt >> 2), 1, 1); P('#d6d6e6', 36 + (zt >> 3), 8 - (zt >> 2), 1, 1); P('#d6d6e6', 35 + (zt >> 3), 9 - (zt >> 2), 3, 1); }
    if (p.fx === 'spark') { for (var k = 0; k < 7; k++) { var a = t / 3 + k; P(k % 2 ? '#ecd062' : '#c98be0', 24 + Math.round(Math.cos(a) * 14), 12 + p.by + Math.round(Math.sin(a) * 7), 1, 1); } }
    if (p.fx === 'float') { for (var f = 0; f < 3; f++) P('#c3d98a', 18 + f * 6, 44 - ((t + f * 3) % 5), 1, 1); }
    if (items.aura) aura(items.aura, t || 0);
    if (items.pet && !opts.noPet) pet(items.pet, idle === 'cheer' ? (t || 0) * 2 : (t || 0), 39, idle === 'cheer' ? 41 + [0, -1, -3, -4, -3, -1, 0, 0][((t || 0) + 3) % 8] : 41);
    flush(ctx);
  };

  // Окремо пет (для стежки: іде слідом за персонажем). x — центр, y — земля на полотні ctx.
  A.drawPet = function (ctx, it, t, x, y, walk) {
    begin(ctx);
    var save = W; // буфер 48×48 навколо пета
    OX = 0; OY = 0;
    pet(it, walk ? t * 2 : t, 24, 40);
    flush(ctx, Math.round(x - 24), Math.round(y - 40));
  };

  // Іконка предмета: силует персонажа з предметом або сам пет.
  A.icon = function (ctx, it, t) {
    begin(ctx); ctx.clearRect(0, 0, W, H);
    P('#0f170a', 0, 0, W, H);
    if (it.s === 'use') { rr(it.c[0], 19, 12, 10, 24, 2); rr(it.c[0], 13, 19, 22, 9, 2); P(it.c[1], 23, 14, 2, 20); P(it.c[1], 15, 23, 18, 2); flush(ctx); return; }
    if (it.s === 'pet') { // пет крупно, по центру іконки
      var tmp = document.createElement('canvas'); tmp.width = W; tmp.height = H; var save = BUF; BUF = new Array(W * H);
      pet(it, t || 0, 24, 40); flush(tmp.getContext('2d')); BUF = save; flush(ctx);
      ctx.imageSmoothingEnabled = false; ctx.drawImage(tmp, 0, 0, W, H, 24 - 24 * 2.4, 26 - 34 * 2.4, W * 2.4, H * 2.4); return; }
    var ghost = window.MohoLook ? MohoLook.norm({ v: 2, sex: 'm', hair: 0, bangs: 0, blush: false }) : {};
    var p = poseFor('breathe', 0);
    body(ghost, p);
    // приглушити силует
    for (var i = 0; i < BUF.length; i++) if (BUF[i] && BUF[i] !== '#0f170a') BUF[i] = '#2a3a1e';
    if (it.s === 'cape') cape(it, 0);
    if (it.s === 'head') head(it, 0);
    if (it.s === 'face') face(it, 0);
    if (it.s === 'body') torso(it, 0);
    if (it.s === 'held') held(it, 0, p);
    if (it.s === 'aura') { for (var k = 0; k < 14; k++) P(k % 2 ? it.c[0] : it.c[1], 8 + (k * 7) % 32, 6 + (k * 11) % 34, 2, 2); }
    flush(ctx);
  };

  // Анімація на canvas: getState() -> {av, items, idle}
  A.animate = function (canvas, getState, opts) {
    canvas.width = W; canvas.height = H;
    var ctx = canvas.getContext('2d'), t = 0;
    var reduce = window.matchMedia && matchMedia('(prefers-reduced-motion: reduce)').matches;
    function frame() {
      if (!canvas.isConnected) { clearInterval(id); return; }
      var s = getState();
      A.draw(ctx, s.av, s.items, s.idle, reduce ? 0 : t, opts);
      t++;
    }
    var id = setInterval(frame, 125);
    frame();
    return function () { clearInterval(id); };
  };
  A.W = W; A.H = H;
  window.MohoAvatar = A;
})();
