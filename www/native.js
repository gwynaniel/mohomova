/* Мохомова — нативний міст: голос, розпізнавання мови, ШІ-вчитель, збереження, віджет, нагадування */
(function () {
  var Cap = window.Capacitor;
  if (!Cap || !Cap.isNativePlatform || !Cap.isNativePlatform()) return;
  var Pl = Cap.Plugins;
  var Prefs = Pl.Preferences, TTS = Pl.TextToSpeech, SR = Pl.SpeechRecognition,
      LN = Pl.LocalNotifications, WB = Pl.WidgetBridge, SB = Pl.StatusBar;

  /* ---------- налаштування (кеш у пам'яті, джерело — Preferences) ---------- */
  var cfg = { key: '', model: 'gemini-flash-latest', remind: 19 };
  var cfgReady = Prefs.get({ key: 'cfg' }).then(function (r) {
    try { if (r && r.value) Object.assign(cfg, JSON.parse(r.value)); } catch (e) {}
    // старий ключ Claude більше не використовується — вчитель тепер на Gemini
    if (/^sk-ant/.test(cfg.key || '')) cfg.key = '';
    if (!/^gemini/.test(cfg.model || '') || cfg.model === 'gemini-flash-lite-latest') cfg.model = 'gemini-flash-latest';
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

  /* ---------- ШІ-вчитель через Google Gemini (ваш безкоштовний ключ) ---------- */
  var sample = window.MohoGemini.make(function (url, headers, body) {
    return cfgReady.then(function () {
      return fetch(url, { method: 'POST', headers: headers, body: body }).then(function (r) {
        return r.text().then(function (t) { return { status: r.status, text: t }; });
      }, function () { return { status: 0, text: '' }; });
    });
  }, function () { return cfg; });

  /* ---------- API, яке очікує код застосунку ---------- */
  var caps = { tts: TTS ? ttsApi : null, dictation: SR ? dictApi : null, sample: sample, db: null, user: null };
  window.claude = { use: function (n) { return Promise.resolve(caps[n] || null); } };
  window.__moho = {
    hasKey: function () { return !!cfg.key; },
    setKey: function (k) { cfg.key = String(k || '').replace(/\s+/g, ''); saveCfg(); },
    model: function () { return cfg.model; },
    setModel: function (m) { cfg.model = m; saveCfg(); },
    remind: function () { return cfg.remind; },
    setRemind: function (h) { cfg.remind = h; saveCfg(); },
    schedule: function (S) { schedule(S); },
    test: function () { return sample.test(); },
    provider: 'gemini', native: true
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
