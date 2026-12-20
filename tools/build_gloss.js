// Збирає www/gloss.js: підказки до слів з tools/gloss/*.json + словники курсу. Запуск: node tools/build_gloss.js
const fs = require('fs');
const html = fs.readFileSync('www/index.html', 'utf8');
const a = html.indexOf('const LANGS = {'), b = html.indexOf('\n};', a);
const LANGS = eval('(' + html.slice(a + 14, b + 2) + ')');
global.window = {}; eval(fs.readFileSync('www/levels.js', 'utf8'));
for (const [k, L] of Object.entries(LANGS)) if (window.MOHO_LEVELS[k]) L.units.push(...window.MOHO_LEVELS[k]);
const out = {}, key = w => w.toLowerCase().replace(/’/g, "'");
for (const k of Object.keys(LANGS)) {
  const g = JSON.parse(fs.readFileSync('tools/gloss/' + k + '.json')), d = {};
  for (const [w, t] of Object.entries(g)) if (!/неправильн/.test(t)) d[key(w)] = t;
  LANGS[k].units.forEach(u => u.vocab.forEach(v => { if (!d[key(v[0])]) d[key(v[0])] = v[1]; }));
  out[k] = d;
}
fs.writeFileSync('www/gloss.js', '// Підказки до слів (натисніть на слово). Згенеровано tools/build_gloss.js.\nwindow.MOHO_GLOSS=' + JSON.stringify(out) + ';\n');
