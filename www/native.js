/* Мохомова — нативний міст: голос, розпізнавання мови, ШІ-вчитель, збереження, віджет, нагадування */
(function () {
  var Cap = window.Capacitor;
  if (!Cap || !Cap.isNativePlatform || !Cap.isNativePlatform()) return;
  var Pl = Cap.Plugins;
  var Prefs = Pl.Preferences, TTS = Pl.TextToSpeech, SR = Pl.SpeechRecognition,
      LN = Pl.LocalNotifications, WB = Pl.WidgetBridge, SB = Pl.StatusBar;

  /* ---------- налаштування (кеш у пам'яті, джерело — Preferences) ---------- */
  var cfg = { key: '', model: 'claude-sonnet-5-5', remind: 19 };
  var cfgReady = Prefs.get({ key: 'cfg' }).then(function (r) {
    try { if (r && r.value) Object.assign(cfg, JSON.parse(r.value)); } catch (e) {}
  }).catch(function () {});
  function saveCfg() { Prefs.set({ key: 'cfg', value: JSON.stringify(cfg) }).catch(function () {}); }

  /* ---------- відновлення прогресу, якщо WebView очистив localStorage ---------- */
  var KEY = 'mohomova-v1';
  Prefs.get({ key: 'state' }).then(function (r) {
    if (!r || !r.value) return;
    var local = null;
    try { local = JSON.parse(localStorage.getItem(KEY) || 'null'); } catch (e) {}
    var saved = JSON.parse(r.value);
    if (!local || (saved.xp || 0) > (local.xp || 0)) {
      localStorage.setItem(KEY, r.value);
      location.reload();
    }
  }).catch(function () {});

  function todayKey() {
    var d = new Date();
    return d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0');
  }

  /* ---------- нагадування «Збережи стрік» ---------- */
  function schedule(S) {
    if (!LN) return;
    LN.cancel({ notifications: [{ id: 1001 }] }).catch(function () {}).then(function () {
      if (cfg.remind < 0) return;
      var now = new Date(), at = new Date();
      at.setHours(cfg.remind, 0, 0, 0);
      var doneToday = S && S.lastGoal === todayKey();
      if (doneToday || at <= now) at.setDate(at.getDate() + 1);
      var streak = S ? S.streak || 0 : 0;
      var body = streak > 0
        ? 'Стрік ' + streak + ' дн. чекає на сьогоднішній урок. Кілька хвилин — і він живий!'
        : 'Один короткий урок — і новий стрік розпочато.';
      return LN.schedule({ notifications: [{ id: 1001, title: 'Збережи свій стрік!', body: body, schedule: { at: at, allowWhileIdle: true }, smallIcon: 'ic_stat_moho' }] });
    }).catch(function () {});
  }

  /* ---------- збереження + віджет ---------- */
  var saveT = null, lastS = null;
  window.__mohoSave = function (S) {
    lastS = S;
    clearTimeout(saveT);
    saveT = setTimeout(function () {
      var json = JSON.stringify(lastS);
      Prefs.set({ key: 'state', value: json }).catch(function () {});
      var t = todayKey();
      var w = { streak: lastS.streak || 0, lastGoal: lastS.lastGoal || '', freezes: lastS.freezes || 0,
                goal: lastS.goal || 20, todayXp: (lastS.days && lastS.days[t]) || 0, today: t };
      Prefs.set({ key: 'widget', value: JSON.stringify(w) }).then(function () {
        if (WB) WB.reload({ data: JSON.stringify(w) }).catch(function () {});
      }).catch(function () {});
      schedule(lastS);
    }, 400);
  };

  /* ---------- голос (TTS) ---------- */
  var LANGMAP = { en: 'en-GB', ro: 'ro-RO', cy: 'en-GB' };
  var ttsTok = 0;
  var ttsApi = {
    speak: function (text, o) {
      o = o || {};
      var lang = LANGMAP[o.language] || (o.language === 'en' ? 'en-GB' : 'en-US');
      if (window.__mohoLangTts) lang = window.__mohoLangTts;
      var rate = o.rate ? Math.max(0.5, Math.min(1.5, o.rate)) : 1;
      var my = ++ttsTok;
      return TTS.stop().catch(function () {}).then(function () {
        if (my !== ttsTok) return;
        return TTS.speak({ text: String(text), lang: lang, rate: rate, pitch: 1, volume: 1, category: 'playback' });
      }).catch(function (e) {
        // перерване новим звуком — старий текст не повторюємо
        if (my !== ttsTok) throw e;
        return TTS.speak({ text: String(text), lang: 'en-US', rate: rate });
      });
    },
    stop: function () { ttsTok++; return TTS.stop(); },
    onState: function () {}
  };

  /* ---------- розпізнавання мови ---------- */
  var cb = { p: null, f: null, s: null }, last = '', listening = false, permOk = false;
  if (SR) {
    SR.addListener('partialResults', function (d) {
      var m = d && d.matches && d.matches[0];
      if (m) { last = m; cb.p && cb.p({ text: m }); }
    });
    SR.addListener('listeningState', function (d) {
      if (d && d.status === 'started') { listening = true; cb.s && cb.s({ state: 'listening' }); }
      if (d && d.status === 'stopped') { finish(); }
    });
  }
  function finish() {
    if (!listening && !last) { cb.s && cb.s({ state: 'idle', reason: 'stopped' }); return; }
    listening = false;
    var t = last; last = '';
    if (t) cb.f && cb.f({ text: t });
    cb.s && cb.s({ state: 'idle', reason: 'stopped' });
  }
  var dictApi = {
    onPartial: function (f) { cb.p = f; }, onFinal: function (f) { cb.f = f; }, onState: function (f) { cb.s = f; },
    start: function () {
      last = '';
      var go = function () {
        cb.s && cb.s({ state: 'listening' }); listening = true;
        return SR.start({ language: window.__mohoLang || 'en-US', maxResults: 1, partialResults: true, popup: false })
          .catch(function (e) { listening = false; cb.s && cb.s({ state: 'idle', reason: 'error' }); throw e; });
      };
      if (permOk) return go();
      return SR.requestPermissions().then(function (p) {
        if (p && p.speechRecognition === 'granted') { permOk = true; return go(); }
        var err = new Error('no mic'); err.code = 'dismissed'; throw err;
      });
    },
    stop: function () { return SR.stop().catch(function () {}).then(function () { setTimeout(finish, 250); }); }
  };

  /* ---------- ШІ-вчитель через Claude API ---------- */
  function callClaude(input, opts) {
    return cfgReady.then(function () {
      if (!cfg.key) { var e = new Error('no key'); e.code = 'no_key'; throw e; }
      var messages = typeof input === 'string' ? [{ role: 'user', content: input }] : input;
      return fetch('https://api.anthropic.com/v1/messages', {
        method: 'POST',
        headers: { 'content-type': 'application/json', 'x-api-key': cfg.key, 'anthropic-version': '2023-06-01',
                   'anthropic-dangerous-direct-browser-access': 'true' },
        body: JSON.stringify({ model: cfg.model, max_tokens: 1500, messages: messages })
      }).catch(function () { var e = new Error('offline'); e.code = 'offline'; throw e; });
    }).then(function (r) {
      if (r.status === 401 || r.status === 403) { var e = new Error('bad key'); e.code = 'bad_key'; throw e; }
      if (r.status === 429 || r.status === 529) { var e2 = new Error('busy'); e2.code = 'rate_limited'; throw e2; }
      if (!r.ok) { var e3 = new Error('http ' + r.status); e3.code = 'http'; throw e3; }
      return r.json();
    }).then(function (j) {
      return (j.content || []).filter(function (b) { return b.type === 'text'; }).map(function (b) { return b.text; }).join('');
    });
  }
  function sample(input, opts) { return callClaude(input, opts).then(function (t) { return { text: t, truncated: false }; }); }
  sample.json = function (input, opts) {
    return callClaude(input, opts).then(function (t) {
      var a = t.indexOf('{'), b = t.lastIndexOf('}');
      if (a < 0 || b < a) return { reply: t };
      try { return JSON.parse(t.slice(a, b + 1)); } catch (e) { return { reply: t }; }
    });
  };
  sample.limits = function () { return Promise.resolve({ images: false, webSearch: false }); };

  /* ---------- API, яке очікує код застосунку ---------- */
  var caps = { tts: TTS ? ttsApi : null, dictation: SR ? dictApi : null, sample: sample, db: null, user: null };
  window.claude = { use: function (n) { return Promise.resolve(caps[n] || null); } };
  window.__moho = {
    hasKey: function () { return !!cfg.key; },
    setKey: function (k) { cfg.key = k; saveCfg(); },
    model: function () { return cfg.model; },
    setModel: function (m) { cfg.model = m; saveCfg(); },
    remind: function () { return cfg.remind; },
    setRemind: function (h) { cfg.remind = h; saveCfg(); },
    schedule: function (S) { schedule(S); }
  };

  /* ---------- старт ---------- */
  if (SB) { SB.setBackgroundColor({ color: '#1e2c14' }).catch(function () {}); SB.setStyle({ style: 'DARK' }).catch(function () {}); }
  if (LN) {
    setTimeout(function () {
      LN.requestPermissions().catch(function () {}).then(function () {
        try { schedule(JSON.parse(localStorage.getItem(KEY) || 'null')); } catch (e) {}
      });
    }, 2500);
  }
  if (SR) SR.available().then(function (r) { if (!r || !r.available) caps.dictation = null; }).catch(function () {});
  document.addEventListener('click', function (e) {
    var a = e.target.closest && e.target.closest('a[href^="http"]');
    if (a) { e.preventDefault(); window.open(a.href, '_system'); }
  }, true);
})();
