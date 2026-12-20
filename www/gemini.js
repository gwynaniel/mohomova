/* Мохомова — ШІ-вчитель через Google Gemini API (безкоштовний ключ з aistudio.google.com).
   MohoGemini.make(post, getCfg) повертає функцію sample(input, opts) у форматі, якого чекає застосунок.
   post(url, headers, body) -> Promise<{status, text}>. */
(function () {
  var BASE = 'https://generativelanguage.googleapis.com/v1beta/models/';
  var FALLBACK = 'gemini-flash-lite-latest';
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
    function call(input, opts, model, plain) {
      var cfg = getCfg(); opts = opts || {};
      if (!cfg.key) return Promise.reject(err('no_key'));
      model = model || cfg.model || 'gemini-flash-latest';
      var gen = { maxOutputTokens: 2048, temperature: 0.8 };
      if (opts.json) gen.responseMimeType = 'application/json';
      if (!plain) gen.thinkingConfig = { thinkingBudget: 0 };
      var body = { contents: toContents(input, opts.audio), generationConfig: gen,
        safetySettings: [{ category: 'HARM_CATEGORY_HARASSMENT', threshold: 'BLOCK_ONLY_HIGH' }] };
      return post(BASE + encodeURIComponent(model) + ':generateContent', { 'content-type': 'application/json', 'x-goog-api-key': cfg.key }, JSON.stringify(body))
        .then(function (r) {
          if (r.status === 0) throw err('offline');
          var j = null; try { j = JSON.parse(r.text); } catch (e) {}
          var m = (j && j.error && (j.error.message || '')) || '';
          if (r.status === 400 && /API key/i.test(m)) throw err('bad_key');
          if (r.status === 400 && !plain && /thinking|budget|Unknown name|Invalid JSON payload/i.test(m)) return call(input, opts, model, true);
          if (r.status === 401 || r.status === 403) throw err('bad_key');
          if (r.status === 404 && model !== FALLBACK) return call(input, opts, FALLBACK, plain);
          if (r.status === 429 || r.status === 503) { if (model !== FALLBACK) return call(input, opts, FALLBACK, plain); throw err('rate_limited'); }
          if (r.status < 200 || r.status >= 300) throw err('http', m || ('http ' + r.status));
          var c = j && j.candidates && j.candidates[0];
          if (!c) throw err('blocked');
          return ((c.content && c.content.parts) || []).filter(function (p) { return p.text && !p.thought; }).map(function (p) { return p.text; }).join('');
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
    return sample;
  }
  window.MohoGemini = { make: make, MODELS: [['gemini-flash-latest', 'Gemini Flash — розумніший'], ['gemini-flash-lite-latest', 'Gemini Flash-Lite — швидший, більший ліміт']] };
})();
