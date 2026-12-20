/* Мохомова — живий нейронний голос учителя (Piper у WebAssembly).
   Працює в застосунку для Android/iOS/Windows: моделі голосів завантажуються з Hugging Face при першому
   використанні й кешуються на пристрої. На вебсторінці в Claude не вмикається (там свій голос). */
(function () {
  var HF = 'https://huggingface.co/rhasspy/piper-voices/resolve/main/';
  var ORT = 'https://cdnjs.cloudflare.com/ajax/libs/onnxruntime-web/1.18.0/';
  var PH = 'https://cdn.jsdelivr.net/npm/@diffusionstudio/piper-wasm@1.0.0/build/piper_phonemize';
  var EN = [
    { id: 'en_GB-cori-medium', n: 'Корі — британка' },
    { id: 'en_US-ryan-medium', n: 'Райан — американець' },
    { id: 'en_GB-alan-medium', n: 'Алан — британець' },
    { id: 'en_US-amy-medium', n: 'Емі — американка' },
    { id: 'en_GB-northern_english_male-medium', n: 'Джо — північ Англії' },
    { id: 'en_US-libritts_r-medium', n: 'Свій голос (904 тембри)', multi: 904 }
  ];
  var VOICES = { en: EN, sj: EN, tlh: EN, ro: [{ id: 'ro_RO-mihai-medium', n: 'Міхай — румун' }] };
  var DEF = { en: 'en_GB-cori-medium', ro: 'ro_RO-mihai-medium', sj: 'en_GB-alan-medium', tlh: 'en_US-ryan-medium' };
  function path(id) { var p = id.split('-'), lang = p[0], fam = lang.split('_')[0]; return HF + fam + '/' + lang + '/' + p[1] + '/' + p[2] + '/' + id + '.onnx'; }
  var enabled = !!(window.__moho && window.WebAssembly);
  var sessions = {}, configs = {}, phon = null, ortP = null, cur = null, tok = 0, progressCb = null;

  function loadScript(src) { return new Promise(function (res, rej) { var s = document.createElement('script'); s.src = src; s.onload = res; s.onerror = function () { rej(new Error('load ' + src)); }; document.head.appendChild(s); }); }
  function ortReady() {
    if (!ortP) ortP = (window.ort ? Promise.resolve() : loadScript(ORT + 'ort.min.js')).then(function () { ort.env.wasm.wasmPaths = ORT; ort.env.wasm.numThreads = 1; return ort; });
    return ortP;
  }
  function getBytes(url, onProg) {
    var open = window.caches ? caches.open('moho-piper').catch(function () { return null; }) : Promise.resolve(null);
    return open.then(function (c) {
      return (c ? c.match(url) : Promise.resolve(null)).then(function (hit) {
        if (hit) return hit.arrayBuffer();
        return fetch(url).then(function (r) {
          if (!r.ok) throw new Error('http ' + r.status);
          var total = +r.headers.get('content-length') || 0, got = 0, chunks = [], rd = r.body && r.body.getReader ? r.body.getReader() : null;
          if (!rd) return r.arrayBuffer();
          function pump() { return rd.read().then(function (x) { if (x.done) return; chunks.push(x.value); got += x.value.length; onProg && onProg(got, total); return pump(); }); }
          return pump().then(function () { var b = new Uint8Array(got), o = 0; chunks.forEach(function (ch) { b.set(ch, o); o += ch.length; }); return b.buffer; });
        }).then(function (buf) { if (c) c.put(url, new Response(buf.slice(0))).catch(function () {}); return buf; });
      });
    });
  }
  function voice(id) {
    if (sessions[id]) return sessions[id];
    sessions[id] = Promise.all([ortReady(), getBytes(path(id) + '.json').then(function (b) { return JSON.parse(new TextDecoder().decode(b)); }), getBytes(path(id), function (g, t) { progressCb && progressCb(g, t); })])
      .then(function (r) { configs[id] = r[1]; return r[0].InferenceSession.create(r[2]); })
      .catch(function (e) { delete sessions[id]; throw e; });
    return sessions[id];
  }
  // ---- фонеми ----
  function phonemizer() {
    if (!phon) phon = (window.createPiperPhonemize ? Promise.resolve() : loadScript('vendor/piper_phonemize.js')).then(function () { return true; });
    return phon;
  }
  function espeakIds(text, lang) {
    return phonemizer().then(function () {
      return new Promise(function (res, rej) {
        window.createPiperPhonemize({
          print: function (l) { try { res(JSON.parse(l).phoneme_ids); } catch (e) { rej(e); } },
          printErr: function () {},
          locateFile: function (f) { return f.endsWith('.wasm') ? PH + '.wasm' : f.endsWith('.data') ? PH + '.data' : f; }
        }).then(function (m) { m.callMain(['-l', lang, '--input', JSON.stringify([{ text: text }]), '--espeak_data', '/espeak-ng-data']); }).catch(rej);
      });
    });
  }
  // синдарин → валлійське письмо (синдарин фонетично побудований на валлійській)
  var LONG = { 'á': 'â', 'é': 'ê', 'í': 'î', 'ó': 'ô', 'ú': 'ŵ', 'ý': 'ŷ', 'û': 'ŵ' };
  function sjWord(w) {
    w = w.toLowerCase(); var o = '', i = 0;
    while (i < w.length) {
      var c = w[i], d = w.substr(i, 2);
      if (d === 'lh') { o += 'll'; i += 2; continue; } if (d === 'dh') { o += 'dd'; i += 2; continue; } if (d === 'ph') { o += 'ff'; i += 2; continue; }
      if (['ch', 'th', 'rh', 'ng', 'ae', 'ai', 'ei', 'oe'].indexOf(d) >= 0) { o += d; i += 2; continue; }
      if (d === 'au') { o += 'aw'; i += 2; continue; } if (d === 'ui') { o += 'wi'; i += 2; continue; }
      if (c === 'f') o += i === w.length - 1 ? 'f' : 'ff'; else if (c === 'v') o += 'f'; else if (c === 'k') o += 'c'; else if (c === 'u') o += 'w'; else if (c === 'y') o += 'u'; else o += LONG[c] || c;
      i++;
    }
    return o;
  }
  var TLH = [['tlh', 'tɬ'], ['ch', 'tʃ'], ['gh', 'ɣ'], ['ng', 'ŋ'], ['a', 'ɑ'], ['b', 'b'], ['D', 'ɖ'], ['e', 'ɛ'], ['H', 'x'], ['I', 'ɪ'], ['j', 'dʒ'], ['l', 'l'], ['m', 'm'], ['n', 'n'], ['o', 'o'], ['p', 'p'], ['q', 'q'], ['Q', 'qχ'], ['r', 'r'], ['S', 'ʂ'], ['t', 't'], ['u', 'u'], ['v', 'v'], ['w', 'w'], ['y', 'j'], ["'", 'ʔ'], ['’', 'ʔ']];
  function tlhIds(text, cfg) {
    var map = cfg.phoneme_id_map, ids = [].concat(map['^'], map['_']);
    function add(p) { if (map[p]) { ids = ids.concat(map[p], map['_']); } }
    (text.match(/[A-Za-z'’]+|[.,!?;:]|\s+/g) || []).forEach(function (t) {
      if (/^\s+$/.test(t)) return add(' ');
      if (/^[.,!?;:]$/.test(t)) return add(t);
      var i = 0, first = true;
      while (i < t.length) {
        var hit = null; for (var k = 0; k < TLH.length; k++) if (t.substr(i, TLH[k][0].length) === TLH[k][0]) { hit = TLH[k]; break; }
        if (!hit) { i++; continue; }
        if (first && 'ɑɛɪou'.indexOf(hit[1]) >= 0) { add('ˈ'); first = false; }
        hit[1].normalize('NFD').split('').forEach(add); i += hit[0].length;
      }
    });
    return ids.concat(map['$']);
  }
  function wav(f32, sr) {
    var n = f32.length, b = new DataView(new ArrayBuffer(44 + n * 2)), i;
    function s(o, t) { for (i = 0; i < t.length; i++) b.setUint8(o + i, t.charCodeAt(i)); }
    s(0, 'RIFF'); b.setUint32(4, 36 + n * 2, true); s(8, 'WAVE'); s(12, 'fmt '); b.setUint32(16, 16, true); b.setUint16(20, 1, true); b.setUint16(22, 1, true);
    b.setUint32(24, sr, true); b.setUint32(28, sr * 2, true); b.setUint16(32, 2, true); b.setUint16(34, 16, true); s(36, 'data'); b.setUint32(40, n * 2, true);
    var peak = 0; for (i = 0; i < n; i++) peak = Math.max(peak, Math.abs(f32[i])); var g = peak > 0 ? Math.min(3, 0.9 / peak) : 1;
    for (i = 0; i < n; i++) b.setInt16(44 + i * 2, Math.max(-1, Math.min(1, f32[i] * g)) * 32767, true);
    return new Blob([b.buffer], { type: 'audio/wav' });
  }
  // vc: {id, sid, pitch (0.8..1.25), speed (0.7..1.3), expr (0.3..1)}
  function synth(text, lang, vc) {
    vc = vc || {}; var id = vc.id || DEF[lang] || DEF.en;
    return voice(id).then(function (sess) {
      var cfg = configs[id], pitch = vc.pitch || 1, speed = vc.speed || 1;
      var idsP = lang === 'tlh' ? Promise.resolve(tlhIds(text, cfg))
        : lang === 'sj' ? espeakIds(text.replace(/[A-Za-zÀ-ÿ]+/g, sjWord), 'cy') : espeakIds(text, cfg.espeak.voice);
      return idsP.then(function (ids) {
        var inf = cfg.inference || {}, ls = (inf.length_scale || 1) / speed * pitch;
        var feeds = { input: new ort.Tensor('int64', BigInt64Array.from(ids.map(BigInt)), [1, ids.length]), input_lengths: new ort.Tensor('int64', BigInt64Array.from([BigInt(ids.length)]), [1]),
          scales: new ort.Tensor('float32', Float32Array.from([vc.expr != null ? vc.expr : (inf.noise_scale || 0.667), ls, inf.noise_w || 0.8]), [3]) };
        if (cfg.num_speakers > 1) feeds.sid = new ort.Tensor('int64', BigInt64Array.from([BigInt(vc.sid || 0)]), [1]);
        return sess.run(feeds).then(function (out) { return { blob: wav(out.output.data, cfg.audio.sample_rate), pitch: pitch }; });
      });
    });
  }
  var P = {
    VOICES: VOICES, DEF: DEF,
    enabled: function () { return enabled; },
    ready: function (lang) { return enabled && !!VOICES[lang]; },
    onProgress: function (f) { progressCb = f; },
    stop: function () { tok++; if (cur) { try { cur.pause(); } catch (e) {} cur = null; } },
    speak: function (text, lang, vc, slow) {
      var my = ++tok; if (cur) { try { cur.pause(); } catch (e) {} cur = null; }
      return synth(String(text), lang, vc).then(function (r) {
        if (my !== tok) return;
        return new Promise(function (res, rej) {
          var a = new Audio(URL.createObjectURL(r.blob)); cur = a;
          try { a.preservesPitch = false; a.mozPreservesPitch = false; a.webkitPreservesPitch = false; } catch (e) {}
          a.playbackRate = r.pitch * (slow ? 0.8 : 1);
          a.onended = function () { URL.revokeObjectURL(a.src); res(); }; a.onerror = function () { rej(new Error('play')); };
          a.play().catch(rej);
        });
      });
    }
  };
  window.MohoPiper = P;
})();
