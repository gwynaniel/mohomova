/* Мохомова — піксельний аватар у стилі Stardew Valley / Terraria: персонаж, одяг, предмети, idle-анімації, пети. */
(function () {
  var W = 44, H = 44;
  var A = {};
  A.SKIN = ['#f2d3b1', '#e0b088', '#b97f55', '#7a4f32', '#9cc07a'];
  A.SKIN_N = ['Світла', 'Пшенична', 'Смаглява', 'Темна', 'Гоблінська'];
  A.HAIRCOL = ['#5a3a1e', '#1f1810', '#e0b65a', '#b0473a', '#5e8436', '#d6d6e6'];
  A.HAIRCOL_N = ['Каштанове', 'Чорне', 'Русяве', 'Руде', 'Мохове', 'Срібне'];
  A.EYECOL = ['#6a4426', '#3a6ab0', '#4a8a3a', '#7a8494', '#c9952e', '#8a4ab0'];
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
  A.shade = shade;

  // ---------- примітиви ----------
  var X, OX = 0, OY = 0;
  function P(c, x, y, w, h) { X.fillStyle = c; X.fillRect(OX + x, OY + y, w || 1, h || 1); }
  // контур: прямокутник з темною обводкою (класичний піксель-арт)
  function box(c, x, y, w, h) { P(shade(c, 0.55), x - 1, y, w + 2, h); P(shade(c, 0.55), x, y - 1, w, h + 2); P(c, x, y, w, h); }
  // Округла фігура: кути зрізані сходинками радіуса r, темний контур по краю.
  function inset(i, h, r) { if (i < r) return r - i; if (i > h - 1 - r) return i - (h - 1 - r); return 0; }
  function blob(c, x, y, w, h, r, rTopOnly) {
    var o = shade(c, 0.55), k, n;
    for (k = 0; k < h; k++) { n = (rTopOnly && k > h / 2) ? 0 : inset(k, h, r); P(o, x + n - 1, y + k, w - 2 * n + 2, 1); }
    n = inset(0, h, r); P(o, x + n, y - 1, w - 2 * n, 1);
    n = rTopOnly ? 0 : inset(h - 1, h, r); P(o, x + n, y + h, w - 2 * n, 1);
    for (k = 0; k < h; k++) { n = (rTopOnly && k > h / 2) ? 0 : inset(k, h, r); P(c, x + n, y + k, w - 2 * n, 1); }
  }

  // ---------- волосся ----------
  function hairBack(av, by) {
    var c = A.HAIRCOL[av.hairCol || 0];
    if (av.sex === 'f' && av.hair === 0) { blob(c, 12, 10 + by, 14, 14, 2); }
    if (av.sex === 'f' && av.hair === 2) { blob(c, 12, 10 + by, 14, 8, 2); }
  }
  function hairFront(av, by) {
    var c = A.HAIRCOL[av.hairCol || 0], d = shade(c, 0.75), l = shade(c, 1.25);
    var s = av.sex, h = av.hair;
    if (s === 'f') {
      if (h === 0) { blob(c, 13, 6 + by, 12, 4, 2, true); P(c, 13, 10 + by, 2, 5); P(c, 23, 10 + by, 2, 5); P(l, 15, 7 + by, 4, 1); P(d, 19, 9 + by, 4, 1); }
      if (h === 1) { blob(c, 13, 6 + by, 12, 4, 2, true); P(c, 13, 10 + by, 1, 3); P(c, 24, 10 + by, 1, 2); blob(c, 26, 9 + by, 3, 7, 1); P('#d4573b', 25, 9 + by, 1, 2); P(l, 15, 7 + by, 5, 1); }
      if (h === 2) { blob(c, 12, 5 + by, 14, 5, 2, true); P(c, 12, 10 + by, 2, 6); P(c, 24, 10 + by, 2, 6); P(d, 14, 5 + by, 1, 1); P(d, 17, 5 + by, 1, 1); P(d, 21, 5 + by, 1, 1); P(l, 15, 7 + by, 2, 1); P(l, 19, 6 + by, 2, 1); }
    } else {
      if (h === 0) { blob(c, 13, 6 + by, 12, 3, 2, true); P(c, 13, 9 + by, 1, 3); P(c, 24, 9 + by, 1, 3); P(l, 15, 7 + by, 6, 1); }
      if (h === 1) { blob(c, 13, 6 + by, 12, 3, 2, true); P(c, 13, 5 + by, 2, 1); P(c, 16, 4 + by, 2, 2); P(c, 20, 5 + by, 2, 1); P(c, 23, 4 + by, 1, 2); P(c, 14, 9 + by, 2, 2); P(c, 22, 9 + by, 2, 1); P(l, 17, 7 + by, 3, 1); }
      if (h === 2) { blob(c, 13, 6 + by, 12, 3, 2, true); blob(c, 17, 2 + by, 4, 3, 1); P(c, 13, 9 + by, 1, 2); P(c, 24, 9 + by, 1, 2); P(l, 18, 3 + by, 2, 1); P(d, 16, 5 + by, 6, 1); }
    }
  }

  // ---------- тіло ----------
  // pose: { by: зсув голови/тулуба, armL: 'down'|'up'|'front', armR: 'down'|'up'|'front'|'wave1'|'wave2', eyes: 'open'|'closed'|'down' }
  function body(av, pose) {
    var skin = A.SKIN[av.skin || 0], sd = shade(skin, 0.82);
    var top = A.TOPCOL[av.top || 0], topD = shade(top, 0.75);
    var by = pose.by;
    var pants = '#4a3a2a', shoe = '#2a1e14';
    // ноги
    if (av.outfit === 2) { // сукня
      blob(top, 13, 25 + by, 12, 5, 1); P(topD, 13, 29 + by, 12, 1);
      P(skin, 15, 31, 2, 2); P(skin, 21, 31, 2, 2);
    } else {
      var legC = av.outfit === 1 ? '#3a5a8a' : pants;
      blob(legC, 14, 25 + by, 4, 7 - by, 1); blob(legC, 20, 25 + by, 4, 7 - by, 1);
    }
    blob(shoe, 13, 32, 5, 2, 1); blob(shoe, 20, 32, 5, 2, 1);
    // тулуб
    blob(top, 13, 17 + by, 12, 8, 2, true);
    P(topD, 13, 24 + by, 12, 1);
    if (av.outfit === 0) { P('#5a3e22', 13, 23 + by, 12, 1); P('#c9a44a', 18, 23 + by, 2, 1); }
    if (av.outfit === 1) { box('#3a5a8a', 15, 20 + by, 8, 5); P('#3a5a8a', 15, 17 + by, 1, 3); P('#3a5a8a', 22, 17 + by, 1, 3); P('#e0b65a', 15, 20 + by, 1, 1); P('#e0b65a', 22, 20 + by, 1, 1); }
    if (av.outfit === 2) { P(shade(top, 1.2), 17, 18 + by, 4, 1); P('#f6eedc', 18, 17 + by, 2, 1); }
    // шия й голова
    P(sd, 18, 16 + by, 2, 1);
    blob(skin, 13, 7 + by, 12, 9, 3);
    // обличчя
    var ey = 11 + by;
    if (pose.eyes === 'closed') { P('#2a1e14', 15, ey + 1, 2, 1); P('#2a1e14', 21, ey + 1, 2, 1); }
    else if (pose.eyes === 'down') { P('#2a1e14', 15, ey + 1, 2, 1); P('#2a1e14', 21, ey + 1, 2, 1); P(A.EYECOL[av.eyes || 0], 15, ey, 2, 1); P(A.EYECOL[av.eyes || 0], 21, ey, 2, 1); }
    else { var ec = A.EYECOL[av.eyes || 0]; P(ec, 15, ey, 2, 2); P(ec, 21, ey, 2, 2); P('#1a1208', 16, ey + 1, 1, 1); P('#1a1208', 22, ey + 1, 1, 1); P('#ffffff', 15, ey, 1, 1); P('#ffffff', 21, ey, 1, 1); }
    P(shade(skin, 0.7), 18, ey + 3, 2, 1);
    if (av.sex === 'f') { P('#e8908a', 14, ey + 2, 1, 1); P('#e8908a', 23, ey + 2, 1, 1); }
    // руки
    function arm(side, mode) {
      var x = side === 'L' ? 11 : 25;
      if (mode === 'up') { blob(top, x, 11 + by, 2, 6, 1); blob(skin, x, 9 + by, 2, 2, 1); }
      else if (mode === 'wave1') { box(top, x, 12 + by, 2, 5); P(skin, x + (side === 'L' ? -1 : 1), 10 + by, 2, 2); }
      else if (mode === 'wave2') { box(top, x, 12 + by, 2, 5); P(skin, x, 10 + by, 2, 2); }
      else if (mode === 'front') { box(top, x, 17 + by, 2, 4); P(skin, side === 'L' ? 13 : 23, 21 + by, 2, 2); }
      else { blob(top, x, 17 + by, 2, 6, 1, true); blob(skin, x, 23 + by, 2, 2, 1); }
    }
    arm('L', pose.armL || 'down'); arm('R', pose.armR || 'down');
  }

  // ---------- предмети на персонажі ----------
  function cape(it, by) { var a = it.c[0], b = it.c[1]; box(a, 12, 17 + by, 14, 14); P(b, 12, 30 + by, 14, 1); if (it.sh === 'fern') { for (var i = 0; i < 5; i++) { P(b, 13 + i, 19 + i * 2 + by, 1, 1); P(b, 24 - i, 19 + i * 2 + by, 1, 1); } } }
  function head(it, by) {
    var a = it.c[0], b = it.c[1], sh = it.sh;
    if (sh === 'acorn') { box(a, 13, 5 + by, 12, 3); for (var i = 14; i < 25; i += 2) P(b, i, 6 + by, 1, 1); P(b, 18, 3 + by, 2, 2); }
    if (sh === 'mush') { box(a, 11, 5 + by, 16, 3); box(a, 13, 3 + by, 12, 2); P(a, 15, 2 + by, 8, 1); P(b, 14, 4 + by, 2, 1); P(b, 19, 3 + by, 2, 1); P(b, 23, 5 + by, 2, 1); P(b, 12, 6 + by, 1, 1); }
    if (sh === 'crown') { box(a, 13, 5 + by, 12, 2); P(a, 13, 3 + by, 1, 2); P(a, 17, 2 + by, 1, 3); P(a, 20, 2 + by, 1, 3); P(a, 24, 3 + by, 1, 2); P(b, 18, 5 + by, 2, 1); P(b, 15, 6 + by, 1, 1); P(b, 22, 6 + by, 1, 1); }
    if (sh === 'helm') { box(a, 12, 4 + by, 14, 6); P(a, 12, 10 + by, 2, 4); P(a, 24, 10 + by, 2, 4); P(b, 18, 4 + by, 2, 6); P(b, 12, 9 + by, 14, 1); }
    if (sh === 'hood') { box(a, 12, 5 + by, 14, 4); P(a, 11, 9 + by, 2, 8); P(a, 25, 9 + by, 2, 8); P(b, 12, 8 + by, 14, 1); }
  }
  function face(it, by) {
    var a = it.c[0], b = it.c[1];
    if (it.sh === 'glasses') { P(a, 14, 10 + by, 4, 4); P(a, 20, 10 + by, 4, 4); P(a, 18, 11 + by, 2, 1); P(b, 15, 11 + by, 2, 2); P(b, 21, 11 + by, 2, 2); }
    if (it.sh === 'leafears') { box(a, 9, 9 + by, 3, 2); P(a, 8, 8 + by, 2, 1); box(a, 26, 9 + by, 3, 2); P(a, 28, 8 + by, 2, 1); P(b, 10, 10 + by, 2, 1); P(b, 26, 10 + by, 2, 1); }
  }
  function torso(it, by) {
    var a = it.c[0], b = it.c[1], sh = it.sh;
    if (sh === 'scarf') { box(a, 13, 16 + by, 12, 2); box(a, 21, 18 + by, 2, 4); P(b, 21, 21 + by, 2, 1); P(b, 15, 16 + by, 1, 1); P(b, 19, 17 + by, 1, 1); }
    if (sh === 'shirt') { P(a, 13, 17 + by, 12, 7); for (var i = 13; i < 25; i += 2) { P(b, i, 18 + by, 1, 1); P(b, i + 1, 22 + by, 1, 1); } P(b, 18, 19 + by, 2, 2); }
    if (sh === 'vest') { P(a, 13, 17 + by, 4, 8); P(a, 21, 17 + by, 4, 8); P(b, 16, 20 + by, 1, 1); P(b, 16, 22 + by, 1, 1); }
    if (sh === 'armor') { P(a, 13, 17 + by, 12, 8); P(b, 13, 19 + by, 12, 1); P(b, 13, 22 + by, 12, 1); box(a, 10, 16 + by, 4, 2); box(a, 24, 16 + by, 4, 2); }
    if (sh === 'robe') { box(a, 12, 17 + by, 14, 15); P(b, 18, 17 + by, 2, 15); }
  }
  function held(it, by, pose) {
    var a = it.c[0], b = it.c[1], sh = it.sh;
    var hx = 25, hy = (pose.armR === 'up' || pose.armR === 'wave1' || pose.armR === 'wave2') ? 9 + by : 23 + by;
    if (sh === 'staff') { P(shade(a, 0.6), hx + 3, hy - 13, 1, 24); P(a, hx + 2, hy - 13, 1, 24); box(b, hx + 1, hy - 16, 3, 3); P('#ffffff', hx + 2, hy - 16, 1, 1); }
    if (sh === 'lantern') { P(a, hx + 2, hy + 1, 1, 2); box(a, hx + 1, hy + 3, 3, 1); box(b, hx + 1, hy + 4, 3, 3); P(a, hx + 1, hy + 7, 3, 1); }
    if (sh === 'quill') { P(b, hx + 2, hy - 2, 1, 4); box(a, hx + 2, hy - 7, 2, 5); P(a, hx + 4, hy - 8, 1, 3); }
    if (sh === 'book') { box(a, hx + 1, hy - 2, 4, 5); P(b, hx + 2, hy - 1, 2, 3); }
    if (sh === 'horn') { box(a, hx + 1, hy - 1, 2, 2); box(a, hx + 2, hy - 3, 3, 2); box(a, hx + 3, hy - 6, 4, 3); P(b, hx + 4, hy - 5, 2, 1); }
    if (sh === 'fang') { box(a, hx + 1, hy - 5, 3, 5); P(a, hx + 2, hy - 7, 1, 2); P(b, hx + 1, hy, 3, 1); }
  }

  // ---------- пети (зліва знизу від персонажа: справа) ----------
  function pet(it, t) {
    var a = it.c[0], b = it.c[1], sh = it.sh;
    var ph = Math.floor(t / 4) % 2, px = 31, py = 30;
    var save = OY; OY += (sh === 'owl') ? (Math.sin(t / 3) * 1.5 | 0) - 4 : 0;
    if (sh === 'owl') { box(a, px, py, 7, 7); P(a, px, py - 1, 1, 1); P(a, px + 6, py - 1, 1, 1); P(b, px + 1, py + 1, 2, 2); P(b, px + 4, py + 1, 2, 2); P('#1a1208', px + 2, py + 2, 1, 1); P('#1a1208', px + 5, py + 2, 1, 1); P('#d4573b', px + 3, py + 4, 1, 1); P(shade(a, 0.7), ph ? px - 1 : px + 7, py + 3, 1, 3); }
    else if (sh === 'snail') { box(b, px - 1, py + 6, 9, 2); P(b, px + 7, py + 3 - ph, 1, 3 + ph); box(a, px, py + 1, 6, 5); P(b, px + 2, py + 2, 2, 2); P(a, px + 3, py + 3, 1, 1); }
    else if (sh === 'frog') { var j = ph ? -1 : 0; box(a, px, py + 3 + j, 8, 5); P(a, px, py + 2 + j, 2, 1); P(a, px + 6, py + 2 + j, 2, 1); P(b, px, py + 2 + j, 1, 1); P(b, px + 7, py + 2 + j, 1, 1); P('#1a1208', px + 2, py + 6 + j, 4, 1); }
    else if (sh === 'cat') { box(a, px, py + 2, 8, 6); P(a, px, py + 1, 1, 1); P(a, px + 3, py + 1, 1, 1); box(a, px, py - 1, 4, 3); P(b, px + 1, py, 1, 1); P(b, px + 3, py, 1, 1); P(a, px + 8, py + 1 + ph, 1, 4); P(shade(a, 0.7), px + 2, py + 5, 4, 1); }
    else if (sh === 'shroom') { var bb = ph; box('#e9dfc4', px + 2, py + 4 - bb, 4, 4 + bb); box(a, px, py + 1 - bb, 8, 3); P(b, px + 1, py + 1 - bb, 2, 1); P(b, px + 5, py + 2 - bb, 1, 1); P('#1a1208', px + 3, py + 5 - bb, 1, 1); P('#1a1208', px + 5, py + 5 - bb, 1, 1); }
    OY = save;
  }

  // ---------- аура ----------
  function aura(it, t) {
    for (var i = 0; i < 6; i++) {
      var ph = (t * 0.6 + i * 7) % 24;
      var x = 10 + ((i * 7 + Math.floor(t / 6)) % 20), y = 34 - ph;
      P(i % 2 ? it.c[0] : it.c[1], x, y, 1, 1);
    }
  }

  // ---------- кадр анімації ----------
  function poseFor(idle, t) {
    var p = { by: 0, dx: 0, dy: 0, armL: 'down', armR: 'down', eyes: 'open', fx: null };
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
    }
    return p;
  }

  // av: {sex, skin, hair, hairCol, outfit, top}; items: {slot: item}
  A.draw = function (ctx, av, items, idle, t, opts) {
    X = ctx; opts = opts || {};
    X.clearRect(0, 0, W, H);
    if (opts.bg !== false) {
      P('#132010', 0, 0, W, H);
      for (var i = 0; i < 5; i++) P('#1e2c14', 0, 34 + i * 2, W, 1);
      P('#2c4419', 0, 36, W, 8); P('#3e5a2a', 0, 36, W, 1);
      P('#86ad52', 3, 35, 1, 1); P('#86ad52', 40, 35, 1, 1); P('#86ad52', 8, 35, 1, 1);
    }
    items = items || {};
    var p = poseFor(idle || 'breathe', t || 0);
    // тінь
    OX = 0; OY = 0;
    var sw = p.dy < -2 ? 8 : 12;
    P('rgba(0,0,0,.35)', 19 - sw / 2, 35, sw, 2);
    OX = p.dx; OY = p.dy;
    if (items.cape) cape(items.cape, p.by);
    hairBack(av, p.by);
    body(av, p);
    if (items.body) torso(items.body, p.by);
    if (!items.head || items.head.sh === 'glasses') hairFront(av, p.by);
    else if (items.head.sh !== 'helm' && items.head.sh !== 'hood') hairFront(av, p.by);
    if (items.head) head(items.head, p.by);
    if (items.face) face(items.face, p.by);
    if (p.fx === 'book') { box('#8c3221', 15, 20 + p.by, 8, 5); P('#e9dfc4', 16, 21 + p.by, 3, 3); P('#e9dfc4', 19, 21 + p.by, 3, 3); if (Math.floor(t / 10) % 2) P('#ecd062', 19, 21 + p.by, 1, 3); }
    else if (items.held) held(items.held, p.by, p);
    OX = 0; OY = 0;
    if (p.fx === 'z') { var zt = t % 24; P('#d6d6e6', 28 + (zt >> 3), 6 - (zt >> 2), 2, 1); P('#d6d6e6', 28 + (zt >> 3), 7 - (zt >> 2), 1, 1); P('#d6d6e6', 29 + (zt >> 3), 8 - (zt >> 2), 2, 1); }
    if (p.fx === 'spark') { for (var k = 0; k < 6; k++) { var a = t / 3 + k; P(k % 2 ? '#ecd062' : '#c98be0', 19 + Math.round(Math.cos(a) * 11), 9 + p.by + Math.round(Math.sin(a) * 5), 1, 1); } }
    if (p.fx === 'float') { for (var f = 0; f < 3; f++) P('#c3d98a', 14 + f * 5, 37 - ((t + f * 3) % 5), 1, 1); }
    if (items.aura) aura(items.aura, t || 0);
    if (items.pet) pet(items.pet, t || 0);
  };

  // Іконка предмета: силует персонажа з предметом або сам пет.
  A.icon = function (ctx, it, t) {
    X = ctx; X.clearRect(0, 0, W, H); OX = 0; OY = 0;
    P('#0f170a', 0, 0, W, H);
    if (it.s === 'use') { box(it.c[0], 18, 12, 8, 20); box(it.c[0], 13, 18, 18, 8); P(it.c[1], 21, 14, 2, 16); P(it.c[1], 15, 21, 14, 2); return; }
    if (it.s === 'pet') { OX = -12; OY = -8; pet(it, t || 0); OX = 0; OY = 0; return; }
    var ghost = { sex: 'm', skin: 0, hair: 0, hairCol: 1, outfit: 0, top: 4 };
    X.globalAlpha = 0.28;
    var items = {}; items[it.s] = it;
    var p = poseFor('breathe', 0);
    if (it.s === 'cape') cape(it, 0);
    body(ghost, p);
    X.globalAlpha = 1;
    if (it.s === 'cape') { X.globalAlpha = 0.28; body(ghost, p); X.globalAlpha = 1; cape(it, 0); }
    if (it.s === 'head') head(it, 0);
    if (it.s === 'face') face(it, 0);
    if (it.s === 'body') torso(it, 0);
    if (it.s === 'held') held(it, 0, p);
    if (it.s === 'aura') { for (var i = 0; i < 12; i++) P(i % 2 ? it.c[0] : it.c[1], 8 + (i * 7) % 28, 6 + (i * 11) % 30, 2, 2); }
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
