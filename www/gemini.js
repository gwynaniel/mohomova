/* Мохомова — ШІ-вчитель через Google Gemini API (безкоштовний ключ з aistudio.google.com).
   MohoGemini.make(post, getCfg) повертає функцію sample(input, opts) у форматі, якого чекає застосунок.
   post(url, headers, body) -> Promise<{status, text}>. */
(function () {
  var BASE = 'https://generativelanguage.googleapis.com/v1beta/models/';
  // ланцюжок запасних моделей: якщо модель недоступна (404) або вичерпано ліміт (429) — пробуємо наступну
  var CHAIN = ['gemini-flash-latest', 'gemini-3.6-flash', 'gemini-3.5-flash-lite', 'gemini-2.5-flash', 'gemini-2.5-flash-lite'];
  function err(code, msg) { var e = new Error(msg || code); e.code = code; return e; }
  function toContents(input, audio) {
    var msgs = typeof input === 'string' ? [{ role: 'user', content: input }] : input;
    var out = msgs.map(function (m) {
      var parts = typeof m.content === 'string' ? [{ text: m.content }] : (m.content || []).map(function (p) { return p.type === 'text' ? { text: p.text } : p; });
      return { role: m.role === 'assistant' ? 'model' : 'user', parts: parts };
    });
    if (audio) out[out.length - 1].parts.push({ inline_data: { mime_type: audio.mime || 'audio/wav', data: audio.data } });
    return out;
  }
  function make(post, getCfg) {
    function call(input, opts, model, plain, tried) {
      var cfg = getCfg(); opts = opts || {}; tried = tried || [];
      if (!cfg.key) return Promise.reject(err('no_key'));
      model = model || cfg.model || CHAIN[0];
      function next(e) { var t2 = tried.concat(model), n = [cfg.model].concat(CHAIN).filter(function (x) { return x && t2.indexOf(x) < 0; })[0]; if (n) return call(input, opts, n, false, t2); throw e; }
      // plain — найпростіший запит без додаткових налаштувань (запасний варіант для будь-якої моделі)
      var gen = { maxOutputTokens: 4096, temperature: 0.8 };
      if (opts.json && !plain) gen.responseMimeType = 'application/json';
      if (!plain) gen.thinkingConfig = { thinkingBudget: 0 };
      var body = { contents: toContents(input, opts.audio), generationConfig: gen };
      return post(BASE + encodeURIComponent(model) + ':generateContent', { 'content-type': 'application/json', 'x-goog-api-key': cfg.key }, JSON.stringify(body))
        .then(function (r) {
          if (r.status === 0) throw err('offline');
          var j = null; try { j = JSON.parse(r.text); } catch (e) {}
          var m = (j && j.error && (j.error.message || '')) || '';
          if ((r.status === 400 || r.status === 403) && /API key|API_KEY/i.test(r.text)) throw err('bad_key', m);
          if (r.status === 400 && /location is not supported|not available in your country/i.test(m)) throw err('region', m);
          if (r.status === 400 && !plain) return call(input, opts, model, true, tried);
          if (r.status === 401 || r.status === 403) throw err('bad_key', m);
          if (r.status === 404) return next(err('http', m || 'модель недоступна'));
          if (r.status === 429 || r.status === 503 || r.status === 500) return next(err('rate_limited', m));
          if (r.status < 200 || r.status >= 300) throw err('http', m || ('http ' + r.status));
          var c = j && j.candidates && j.candidates[0];
          if (!c) throw err('blocked', (j && j.promptFeedback && j.promptFeedback.blockReason) || '');
          var out = ((c.content && c.content.parts) || []).filter(function (p) { return p.text && !p.thought; }).map(function (p) { return p.text; }).join('');
          if (!out && !plain) return call(input, opts, model, true, tried);
          if (!out) throw err('empty', c.finishReason || '');
          return out;
        });
    }
    function sample(input, opts) { return call(input, opts).then(function (t) { return { text: t, truncated: false }; }); }
    sample.json = function (input, opts) {
      opts = Object.assign({}, opts || {}, { json: true });
      return call(input, opts).then(function (t) {
        var a = t.indexOf('{'), b = t.lastIndexOf('}');
        if (a < 0 || b < a) return { reply: t };
        try { return JSON.parse(t.slice(a, b + 1)); } catch (e) { return { reply: t }; }
      });
    };
    sample.limits = function () { return Promise.resolve({ images: false, webSearch: false, audio: true }); };
    sample.audio = true;
    // перевірка ключа: короткий запит, повертає 'ok' або кидає помилку з поясненням
    sample.test = function () { return call('Reply with the single word: ok', {}).then(function (t) { return String(t).trim(); }); };
    return sample;
  }
  window.MohoGemini = { make: make, MODELS: [['gemini-flash-latest', 'Gemini Flash — найновіша'], ['gemini-2.5-flash', 'Gemini 2.5 Flash'], ['gemini-2.5-flash-lite', 'Gemini 2.5 Flash-Lite — швидша, більший ліміт']] };
})();
