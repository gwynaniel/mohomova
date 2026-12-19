/* Мохомова для Windows (Electron): ШІ-вчитель через ваш ключ, нагадування. Голос — системні голоси Windows. */
(function () {
  var D = window.mohoDesktop;
  if (!D) return;
  var CFG_KEY = 'moho-cfg';
  var cfg = { key: '', model: 'claude-sonnet-5-5', remind: 19 };
  try { Object.assign(cfg, JSON.parse(localStorage.getItem(CFG_KEY) || '{}')); } catch (e) {}
  function saveCfg() { try { localStorage.setItem(CFG_KEY, JSON.stringify(cfg)); } catch (e) {} }

  function todayKey() {
    var d = new Date();
    return d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0');
  }
  function schedule(S) {
    if (cfg.remind < 0) return;
    var now = new Date(), at = new Date();
    at.setHours(cfg.remind, 0, 0, 0);
    if ((S && S.lastGoal === todayKey()) || at <= now) at.setDate(at.getDate() + 1);
    var streak = S ? S.streak || 0 : 0;
    D.remind(at.getTime(), 'Збережи свій стрік!', streak > 0 ? 'Стрік ' + streak + ' дн. чекає на сьогоднішній урок.' : 'Один короткий урок — і новий стрік розпочато.');
  }
  var saveT = null;
  window.__mohoSave = function (S) { clearTimeout(saveT); saveT = setTimeout(function () { schedule(S); }, 500); };

  function err(code) { var e = new Error(code); e.code = code; return e; }
  function callClaude(input) {
    if (!cfg.key) return Promise.reject(err('no_key'));
    var messages = typeof input === 'string' ? [{ role: 'user', content: input }] : input;
    return D.claude(cfg.key, { model: cfg.model, max_tokens: 1500, messages: messages }).then(function (r) {
      if (r.status === 0) throw err('offline');
      if (r.status === 401 || r.status === 403) throw err('bad_key');
      if (r.status === 429 || r.status === 529) throw err('rate_limited');
      if (r.status < 200 || r.status >= 300) throw err('http');
      var j = JSON.parse(r.text);
      return (j.content || []).filter(function (b) { return b.type === 'text'; }).map(function (b) { return b.text; }).join('');
    });
  }
  function sample(input) { return callClaude(input).then(function (t) { return { text: t, truncated: false }; }); }
  sample.json = function (input) {
    return callClaude(input).then(function (t) {
      var a = t.indexOf('{'), b = t.lastIndexOf('}');
      if (a < 0 || b < a) return { reply: t };
      try { return JSON.parse(t.slice(a, b + 1)); } catch (e) { return { reply: t }; }
    });
  };
  sample.limits = function () { return Promise.resolve({ images: false, webSearch: false }); };

  // tts: null — застосунок сам озвучує через голоси Windows (speechSynthesis).
  var caps = { tts: null, dictation: null, sample: sample, db: null, user: null };
  window.claude = { use: function (n) { return Promise.resolve(caps[n] || null); } };
  window.__moho = {
    hasKey: function () { return !!cfg.key; },
    setKey: function (k) { cfg.key = k; saveCfg(); },
    model: function () { return cfg.model; },
    setModel: function (m) { cfg.model = m; saveCfg(); },
    remind: function () { return cfg.remind; },
    setRemind: function (h) { cfg.remind = h; saveCfg(); },
    schedule: function (S) { schedule(S); },
    desktop: true
  };
  setTimeout(function () { try { schedule(JSON.parse(localStorage.getItem('mohomova-v1') || 'null')); } catch (e) {} }, 2000);
})();
