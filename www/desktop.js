/* Мохомова для Windows (Electron): ШІ-вчитель через ваш ключ Gemini, нагадування, голоси Piper. */
(function () {
  var D = window.mohoDesktop;
  if (!D) return;
  var CFG_KEY = 'moho-cfg';
  var cfg = { key: '', model: 'gemini-flash-latest', remind: 19 };
  try { Object.assign(cfg, JSON.parse(localStorage.getItem(CFG_KEY) || '{}')); } catch (e) {}
  if (/^sk-ant/.test(cfg.key || '')) cfg.key = '';
  if (!/^gemini/.test(cfg.model || '') || cfg.model === 'gemini-flash-lite-latest') cfg.model = 'gemini-flash-latest';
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

  var sample = window.MohoGemini.make(function (url, headers, body) { return D.post(url, headers, body); }, function () { return cfg; });

  // tts: null — застосунок сам озвучує через голоси Windows (speechSynthesis).
  var caps = { tts: null, dictation: null, sample: sample, db: null, user: null };
  window.claude = { use: function (n) { return Promise.resolve(caps[n] || null); } };
  window.__moho = {
    hasKey: function () { return !!cfg.key; },
    setKey: function (k) { cfg.key = String(k || '').replace(/\s+/g, ''); saveCfg(); },
    model: function () { return cfg.model; },
    setModel: function (m) { cfg.model = m; saveCfg(); },
    remind: function () { return cfg.remind; },
    setRemind: function (h) { cfg.remind = h; saveCfg(); },
    schedule: function (S) { schedule(S); },
    desktop: true, provider: 'gemini'
  };
  setTimeout(function () { try { schedule(JSON.parse(localStorage.getItem('mohomova-v1') || 'null')); } catch (e) {} }, 2000);
})();
