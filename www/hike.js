/* Мохомова — стежка-похід від А до Б: локації для кожної мови, піксельні краєвиди, персонаж і пет. */
(function () {
  // b — біом (краєвид), p — проміжні місця (підписи вузлів стежки)
  var ROUTES = {
    en: { a: 'Рибальська бухта в Корнуолі', z: 'Замок у Шотландському нагір’ї', lv: {
      A1: { n: 'Узбережжя Корнуолу', b: 'coast', p: ['Рибальська бухта', 'Старий маяк', 'Скелі з тюленями', 'Портова таверна'] },
      A2: { n: 'Пагорби Котсуолдс', b: 'hills', p: ['Кам’яний місток', 'Вівчарня'] },
      B1: { n: 'Оксфорд — місто шпилів', b: 'town', p: ['Бібліотека', 'Ринкова площа'] },
      B2: { n: 'Озерний край', b: 'lakes', p: ['Тихе озеро', 'Перевал'] },
      C1: { n: 'Йоркширські пустища', b: 'moor', p: ['Вересова пустка', 'Руїни абатства'] },
      C2: { n: 'Шотландське нагір’я', b: 'highland', p: ['Туманна долина', 'Брама замку'] } } },
    ro: { a: 'Дельта Дунаю', z: 'Замок Бран', lv: {
      A1: { n: 'Дельта Дунаю', b: 'delta', p: ['Рибальське село', 'Очеретяні протоки', 'Пелікановий острів', 'Пристань Тулчі'] },
      A2: { n: 'Бухарест', b: 'town', p: ['Старе місто', 'Парк Чішміджіу'] },
      B1: { n: 'Карпати біля Сінаї', b: 'forest', p: ['Монастир у лісі', 'Замок Пелеш'] },
      B2: { n: 'Трансфагараш', b: 'mount', p: ['Серпантин', 'Озеро Балеа'] },
      C1: { n: 'Сібіу', b: 'town2', p: ['Міст брехунів', 'Велика площа'] },
      C2: { n: 'Долина Брашова', b: 'castle', p: ['Ворота Бран', 'Вежа замку'] } } },
    sj: { a: 'Туманна гавань', z: 'Місячна вежа', lv: {
      A1: { n: 'Срібні береги', b: 'elfcoast', p: ['Біла пристань', 'Перлинна затока', 'Лампи на пірсі', 'Сад мушель'] },
      A2: { n: 'Буковий ліс', b: 'beech', p: ['Золоті крони'] },
      B1: { n: 'Зоряне нагір’я', b: 'starry', p: ['Місячна вежа'] } } },
    tlh: { a: 'Космопорт воїнів', z: 'Велика зала Ради', lv: {
      A1: { n: 'Космопорт', b: 'port', p: ['Причал кораблів', 'Ринок зброї', 'Таверна з крововином', 'Тренувальна арена'] },
      A2: { n: 'Вулканічні пустища', b: 'lava', p: ['Річка лави'] },
      B1: { n: 'Ліс-кістяк', b: 'bones', p: ['Мисливський табір'] },
      B2: { n: 'Велика зала', b: 'hall', p: ['Трон Ради'] } } }
  };
  var PAL = {
    coast: ['#5e8436', '#4a6b2a', '#c9b27a', '#2f6f8f', '#7fb3c8'], hills: ['#5f8f34', '#4a7a2a', '#86ad52', '#8a8a7a', '#eef3dc'],
    town: ['#5a6a3e', '#4a5a34', '#8a8576', '#b4483a', '#d9c7a0'], lakes: ['#3f6f3a', '#2f5a2e', '#3a7aa0', '#7fb3c8', '#24401f'],
    moor: ['#6a5a4a', '#5a4a3e', '#8a5a7a', '#9a8a7a', '#4a3a2e'], highland: ['#3e5a36', '#2e4a2a', '#7a8494', '#eef3dc', '#5a6470'],
    delta: ['#4f7a3a', '#3f6a2e', '#3a7aa0', '#c9b27a', '#a8c070'], forest: ['#2f5a2a', '#244a22', '#3e7a30', '#6b4f2e', '#86ad52'],
    mount: ['#6a7060', '#5a6052', '#8a8a7a', '#eef3dc', '#3a7aa0'], town2: ['#5a6a3e', '#4a5a34', '#9a8a76', '#c9773a', '#e2d2a8'],
    castle: ['#3f6a2e', '#2f5a26', '#8a8576', '#b4483a', '#5a6470'],
    elfcoast: ['#7a9a8a', '#6a8a7a', '#d8d8e8', '#5a8ab0', '#b8d8e8'], beech: ['#7a6a2e', '#6a5a26', '#d9a35a', '#e2b95e', '#4a6b2a'],
    starry: ['#2a3450', '#222a44', '#c8c8e8', '#ecd062', '#3a4468'],
    port: ['#4a4e56', '#3e424a', '#7a8090', '#d4573b', '#9aa0aa'], lava: ['#2a2220', '#3a2a24', '#d4573b', '#ecd062', '#1a1412'],
    bones: ['#3a3a2e', '#2e2e24', '#e9dfc4', '#8a8a6a', '#5a5a44'], hall: ['#3a1e1e', '#2e1818', '#8c3221', '#ecd062', '#1a1010']
  };
  function rnd(seed) { var x = seed % 2147483647; if (x <= 0) x += 2147483646; return function () { x = x * 16807 % 2147483647; return (x - 1) / 2147483646; }; }

  // ---- декор біомів (на пікс. полотні зі масштабом 1/3) ----
  function deco(x, b, P, w, y0, h, R) {
    var c = PAL[b];
    function F(col, a, bb, ww, hh) { x.fillStyle = col; x.fillRect(Math.round(a), Math.round(bb), ww || 1, hh || 1); }
    function tree(tx, ty, col, dark) { F('#5a3e22', tx, ty + 4, 1, 3); F(dark, tx - 3, ty, 7, 4); F(col, tx - 2, ty - 2, 5, 5); F(col, tx - 1, ty - 4, 3, 2); F(shade(col, 1.2), tx - 1, ty - 2, 2, 1); }
    function pine(tx, ty, col) { F('#4a3a22', tx, ty + 5, 1, 2); for (var i = 0; i < 4; i++) F(col, tx - i, ty - 3 + i * 2, i * 2 + 1, 2); }
    function house(tx, ty, wall, roof) { F(wall, tx, ty, 8, 6); F(roof, tx - 1, ty - 3, 10, 3); F(roof, tx + 1, ty - 4, 6, 1); F('#2a1e14', tx + 3, ty + 3, 2, 3); F('#ecd062', tx + 1, ty + 1, 1, 1); }
    function rock(tx, ty, col) { F(shade(col, .7), tx, ty + 2, 6, 1); F(col, tx, ty, 5, 2); F(shade(col, 1.2), tx + 1, ty, 2, 1); }
    function mountain(tx, ty, s, col, snow) { for (var i = 0; i < s; i++) F(i < s * .3 && snow ? snow : col, tx - i, ty + i, i * 2 + 1, 1); }
    var i, n = Math.round(h / 9);
    for (i = 0; i < n; i++) {
      var dx = R() * w, dy = y0 + R() * h, side = dx < w * .5 ? -1 : 1;
      var near = Math.abs(dx - P(dy)) < 18; if (near) continue;
      var r = R();
      switch (b) {
        case 'coast': if (dx < w * .25) { F(c[3], 0, dy, dx, 2); F(c[4], dx - 6, dy, 4, 1); } else if (r < .4) rock(dx, dy, '#8a8a7a'); else F(c[2], dx, dy, 3, 1); break;
        case 'hills': if (r < .3) { F('#eef3dc', dx, dy, 3, 2); F('#2a1e14', dx + 3, dy, 1, 1); } else if (r < .5) F('#8a8a7a', dx, dy, 12, 1); else tree(dx, dy, c[2], c[1]); break;
        case 'town': case 'town2': if (r < .55) house(dx, dy, c[4], c[3]); else if (r < .7) { F(c[2], dx, dy - 10, 2, 14); F(c[3], dx - 1, dy - 12, 4, 2); } else tree(dx, dy, '#5e8436', '#3e5a2a'); break;
        case 'lakes': if (r < .35) { F(c[2], dx - 10, dy, 22, 4); F(c[3], dx - 6, dy + 1, 6, 1); } else pine(dx, dy, c[4]); break;
        case 'moor': if (r < .5) F(c[2], dx, dy, 2, 1); else if (r < .8) rock(dx, dy, c[3]); else { F(c[3], dx, dy - 6, 2, 8); F(c[3], dx + 6, dy - 6, 2, 8); F(c[3], dx, dy - 7, 8, 2); } break;
        case 'highland': if (r < .4) mountain(dx, dy - 8, 9, c[2], c[3]); else pine(dx, dy, '#24401f'); break;
        case 'delta': if (r < .4) { F(c[2], dx - 12, dy, 24, 3); } else if (r < .7) { for (var k = 0; k < 4; k++) F(c[4], dx + k * 2, dy - (k % 2) * 2, 1, 4); } else { F('#eef3dc', dx, dy, 3, 2); F('#d9a35a', dx + 3, dy, 2, 1); } break;
        case 'forest': if (r < .85) pine(dx, dy, r < .4 ? c[2] : '#2a4a20'); else rock(dx, dy, '#7a7a6a'); break;
        case 'mount': if (r < .5) mountain(dx, dy - 8, 10, c[2], c[3]); else if (r < .7) { F(c[4], dx - 8, dy, 16, 4); } else rock(dx, dy, '#9a9a8a'); break;
        case 'castle': if (r < .6) tree(dx, dy, '#5e8436', '#2f5a26'); else rock(dx, dy, c[2]); break;
        case 'elfcoast': if (dx < w * .25) { F(c[3], 0, dy, dx, 2); F(c[4], dx - 6, dy, 4, 1); } else if (r < .4) { F('#eef3dc', dx, dy - 4, 1, 5); F('#ecd062', dx - 1, dy - 6, 3, 2); } else F(c[2], dx, dy, 2, 1); break;
        case 'beech': tree(dx, dy, r < .5 ? c[2] : c[3], c[1]); break;
        case 'starry': F(r < .5 ? c[2] : c[3], dx, dy, 1, 1); if (r < .15) F(c[2], dx - 1, dy, 3, 1); break;
        case 'port': if (r < .3) { F(c[2], dx, dy, 10, 3); F(c[3], dx + 8, dy + 1, 3, 1); F(c[4], dx + 2, dy - 2, 5, 2); } else if (r < .6) F(c[4], dx, dy, 6, 6); else F(c[3], dx, dy, 1, 1); break;
        case 'lava': if (r < .45) { F(c[2], dx - 8, dy, 16, 2); F(c[3], dx - 3, dy, 4, 1); } else rock(dx, dy, '#4a3a34'); break;
        case 'bones': if (r < .6) { F(c[2], dx, dy - 8, 1, 10); F(c[2], dx - 3, dy - 6, 7, 1); F(c[2], dx - 2, dy - 3, 5, 1); } else rock(dx, dy, c[3]); break;
        case 'hall': if (r < .5) { F(c[2], dx, dy - 10, 3, 12); F(c[3], dx, dy - 12, 3, 2); } else F(c[3], dx, dy, 1, 1); break;
      }
    }
  }
  function shade(hex, k) { return MohoAvatar.shade(hex, k); }
  function finale(x, b, cx, cy) {
    function F(col, a, bb, ww, hh) { x.fillStyle = col; x.fillRect(Math.round(a), Math.round(bb), ww || 1, hh || 1); }
    var c = PAL[b], wall = b === 'starry' ? '#c8c8e8' : b === 'hall' ? '#5a2a22' : '#8a8576';
    F(shade(wall, .7), cx - 22, cy - 2, 44, 3);
    F(wall, cx - 20, cy - 20, 40, 18); F(wall, cx - 24, cy - 30, 10, 28); F(wall, cx + 14, cy - 30, 10, 28); F(wall, cx - 5, cy - 38, 10, 18);
    for (var i = 0; i < 5; i++) { F(wall, cx - 24 + i * 2.4, cy - 33, 1.4, 3); F(wall, cx + 14 + i * 2.4, cy - 33, 1.4, 3); }
    F(b === 'hall' ? '#8c3221' : '#b4483a', cx - 6, cy - 44, 12, 6); F('#2a1e14', cx - 4, cy - 10, 8, 8); F('#ecd062', cx - 21, cy - 24, 2, 3); F('#ecd062', cx + 18, cy - 24, 2, 3); F('#ecd062', cx - 1, cy - 32, 2, 3);
    F('#d4573b', cx, cy - 52, 1, 8); F('#ecd062', cx + 1, cy - 52, 5, 3);
  }
  function start(x, cx, cy) {
    function F(col, a, bb, ww, hh) { x.fillStyle = col; x.fillRect(Math.round(a), Math.round(bb), ww || 1, hh || 1); }
    F('#6b4f2e', cx - 1, cy - 14, 2, 16); F('#c9a44a', cx - 9, cy - 14, 18, 6); F('#8a6a44', cx - 9, cy - 9, 18, 1);
  }

  var H = {};
  H.ROUTES = ROUTES;
  // Будує стежку. units: [{i, title, sub, lvl, done(0..1)}], levels: ['A1',..], cur: індекс поточного уроку
  H.render = function (host, o) {
    var lang = o.lang, R0 = ROUTES[lang], W = host.clientWidth || 360;
    var GAP = 112, TOP = 120, LVH = 70, BOT = 190;
    var y = TOP, pts = [], heads = [];
    o.levels.forEach(function (lv, li) {
      heads.push({ lv: lv, y: y + 26, info: R0.lv[lv] });
      y += LVH;
      var k = 0;
      o.units.forEach(function (u) { if (u.lvl !== lv) return; pts.push({ u: u, y: y + GAP / 2, lv: lv, k: k++, b: R0.lv[lv].b }); y += GAP; });
    });
    var Ht = y + BOT;
    function px(yy) { return W / 2 + Math.sin(yy / 150) * W * 0.26; }
    pts.forEach(function (p) { p.x = px(p.y); });
    // ---- фон ----
    var S3 = 3, cw = Math.ceil(W / S3), ch = Math.ceil(Ht / S3);
    var cv = document.createElement('canvas'); cv.className = 'bgc'; cv.width = cw; cv.height = ch; cv.style.height = Ht + 'px';
    var x = cv.getContext('2d');
    // смуги біомів
    var bands = heads.map(function (hd, i) { return { y0: i === 0 ? 0 : hd.y - 26, y1: i < heads.length - 1 ? heads[i + 1].y - 26 : Ht, b: hd.info.b }; });
    var R = rnd(lang.length * 977 + 13);
    bands.forEach(function (bd) {
      var c = PAL[bd.b];
      x.fillStyle = c[0]; x.fillRect(0, bd.y0 / S3, cw, (bd.y1 - bd.y0) / S3 + 1);
      if (bd.b === 'coast' || bd.b === 'elfcoast' || bd.b === 'delta') { // море/вода вздовж лівого краю з хвилястим берегом
        for (var yy2 = bd.y0 / S3; yy2 < bd.y1 / S3; yy2++) { var edge = cw * (bd.b === 'delta' ? .12 : .2) + Math.sin(yy2 / 7) * 4 + Math.sin(yy2 / 3.1) * 1.5; x.fillStyle = c[3]; x.fillRect(0, yy2, edge, 1); x.fillStyle = bd.b === 'delta' ? c[4] : c[2]; x.fillRect(edge, yy2, 3, 1); if (R() < .12) { x.fillStyle = c[4]; x.fillRect(R() * (edge - 6), yy2, 4, 1); } }
      }
      for (var t = 0; t < (bd.y1 - bd.y0) / 9; t++) { x.fillStyle = c[1]; x.fillRect(R() * cw | 0, (bd.y0 + R() * (bd.y1 - bd.y0)) / S3 | 0, 2 + (R() * 4 | 0), 1); }
    });
    // плавний перехід між біомами
    bands.slice(1).forEach(function (bd, i) { var prev = PAL[bands[i].b][0]; for (var k = 0; k < 6; k++) { x.fillStyle = prev; for (var q = 0; q < cw; q += 2) if (R() < (6 - k) / 7) x.fillRect(q, bd.y0 / S3 + k, 2, 1); } });
    // стежка
    for (var yy = 0; yy < Ht - 60; yy += 1.5) {
      var cx = px(yy) / S3, cy = yy / S3;
      x.fillStyle = '#3a2a1a'; x.fillRect(cx - 4, cy, 9, 1);
      x.fillStyle = '#a88a5a'; x.fillRect(cx - 3, cy, 7, 1);
      if (R() < .05) { x.fillStyle = '#8a7048'; x.fillRect(cx - 2 + (R() * 4 | 0), cy, 1, 1); }
    }
    bands.forEach(function (bd) { deco(x, bd.b, function (yy) { return px(yy * S3) / S3; }, cw, bd.y0 / S3, (bd.y1 - bd.y0) / S3, R); });
    start(x, px(40) / S3, 40 / S3 + 2);
    finale(x, bands[bands.length - 1].b, px(Ht - 80) / S3, (Ht - 60) / S3);
    host.innerHTML = '';
    host.style.height = Ht + 'px';
    host.appendChild(cv);
    function el(tag, cls, html) { var d = document.createElement(tag); if (cls) d.className = cls; if (html != null) d.innerHTML = html; host.appendChild(d); return d; }
    var e1 = el('div', 'loc', '<b>А · ' + o.esc(R0.a) + '<small>Початок походу</small></b>'); e1.style.top = '28px';
    heads.forEach(function (hd) {
      var d = el('div', 'loc' + (o.dimLv(hd.lv) ? ' dim' : ''), '<b>' + hd.lv + ' · ' + o.esc(hd.info.n) + '<small>' + o.esc(o.lvName(hd.lv)) + '</small></b>');
      d.style.top = hd.y + 'px';
    });
    var e2 = el('div', 'loc', '<b>Б · ' + o.esc(R0.z) + '<small>Кінець походу</small></b>'); e2.style.top = (Ht - 26) + 'px';
    pts.forEach(function (p, j) {
      var u = p.u, place = (R0.lv[p.lv].p || [])[p.k] || u.title;
      var b = el('button', 'wp' + (u.done >= 1 ? ' done' : '') + (j === o.cur ? ' cur' : '') + (o.dimLv(p.lv) && u.done < 1 && j !== o.cur ? ' lock' : ''),
        '<span>' + (u.i + 1) + '</span><span class="lab">' + o.esc(place) + '</span>');
      b.style.left = p.x + 'px'; b.style.top = p.y + 'px';
      b.setAttribute('aria-label', (u.i + 1) + '. ' + place + ': ' + u.title + ' — ' + u.sub);
      b.onclick = function () { o.onUnit(u.i); };
      p.el = b;
    });
    // ---- мандрівник і пет ----
    var walker = el('canvas', 'walker'), petc = o.pet ? el('canvas', 'petc') : null;
    walker.width = 48; walker.height = 48; if (petc) { petc.width = 48; petc.height = 48; }
    function posAt(j) { var p = pts[Math.max(0, Math.min(pts.length - 1, j))]; return p ? { x: p.x + 46, y: p.y + 22 } : { x: W / 2, y: 60 }; }
    function along(from, to, t) { // точка на стежці між вузлами з плавною траєкторією
      var a = pts[from] ? pts[from].y : 40, b2 = pts[to] ? pts[to].y : 40, yy = a + (b2 - a) * t;
      return { x: px(yy) + 46, y: yy + 22 };
    }
    var target = o.cur < 0 ? pts.length - 1 : o.cur, from = o.prev == null ? target : Math.min(o.prev, target);
    var t = 0, tt = 0, walking = from !== target, prog = 0, dur = Math.max(1, target - from) * 900;
    var st0 = performance.now(), wx = 0, wy = 0, hist = [];
    var reduce = window.matchMedia && matchMedia('(prefers-reduced-motion: reduce)').matches;
    if (reduce) { walking = false; from = target; }
    function place(c, p) { c.style.left = p.x + 'px'; c.style.top = p.y + 'px'; }
    var id = setInterval(function () {
      if (!host.isConnected) { clearInterval(id); return; }
      var now = performance.now();
      if (walking) {
        prog = Math.min(1, (now - st0) / dur);
        var e = prog < .5 ? 2 * prog * prog : 1 - Math.pow(-2 * prog + 2, 2) / 2;
        var pos = along(from, target, e);
        if (tt % 4 === 0) o.step && o.step();
        if (prog >= 1) { walking = false; o.arrived && o.arrived(); }
        wx = pos.x; wy = pos.y;
      } else { var pp = posAt(target); wx = pp.x; wy = pp.y; }
      hist.push({ x: wx, y: wy }); if (hist.length > 40) hist.shift();
      place(walker, { x: wx, y: wy });
      MohoAvatar.draw(walker.getContext('2d'), o.av, o.items, walking ? 'walk' : (o.idle || 'breathe'), reduce ? 0 : t, { bg: false, noPet: true });
      if (petc) {
        var back = walking ? hist[Math.max(0, hist.length - 9)] : { x: wx + 34, y: wy + 4 };
        place(petc, back);
        var pc = petc.getContext('2d'); pc.clearRect(0, 0, 48, 48);
        MohoAvatar.drawPet(pc, o.pet, reduce ? 0 : t, 24, 44, walking);
      }
      t++; tt++;
    }, 110);
    // прокрутити до мандрівника
    var tp = posAt(target);
    return { y: tp.y, scrollTo: function () { var r = host.getBoundingClientRect(); window.scrollTo({ top: Math.max(0, window.scrollY + r.top + tp.y - innerHeight * 0.45), behavior: reduce ? 'auto' : 'smooth' }); } };
  };
  window.MohoHike = H;
})();
