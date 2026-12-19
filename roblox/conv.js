const fs=require('fs');
const html=fs.readFileSync('www/index.html','utf8');
const a=html.indexOf('const LANGS = {'), b=html.indexOf('\n};',a);
const LANGS=eval('('+html.slice(a+14,b+2)+')');
global.window={};eval(fs.readFileSync('www/levels.js','utf8'));
for(const [k,L] of Object.entries(LANGS)){L.units.forEach(u=>u.lvl=u.lvl||'A1');if(window.MOHO_LEVELS[k])L.units.push(...window.MOHO_LEVELS[k])}
const ent=s=>s.replace(/&nbsp;/g,' ').replace(/&amp;/g,'&');
function rich(h){
  let s=h.replace(/\s*\n\s*/g,' ');
  s=s.replace(/<h3>(.*?)<\/h3>/g,(m,t)=>'\n<b><font color="#ecd062">'+t+'</font></b>\n');
  s=s.replace(/<em>(.*?)<\/em>/g,(m,t)=>'<font color="#ecd062">'+t+'</font>');
  s=s.replace(/<table>(.*?)<\/table>/g,(m,t)=>{
    const rows=[...t.matchAll(/<tr>(.*?)<\/tr>/g)].map(r=>[...r[1].matchAll(/<t[hd][^>]*>(.*?)<\/t[hd]>/g)].map(c=>c[1]));
    return '\n'+rows.map((r,i)=>(i===0&&t.includes('<th>')?'<b>'+r.join('   ·   ')+'</b>':'• '+r.join('   ·   '))).join('\n')+'\n';
  });
  s=s.replace(/<p>(.*?)<\/p>/g,'$1\n');
  s=s.replace(/<(?!\/?(b|font)\b)[^>]+>/g,'');
  s=ent(s).replace(/&(?!amp;|lt;|gt;|quot;|apos;)/g,'&amp;');
  return s.replace(/\n{3,}/g,'\n\n').trim();
}
const q=s=>JSON.stringify(String(s));
const arr=a=>'{'+a.map(q).join(', ')+'}';
let out='-- Згенеровано з курсів застосунку Мохомова. Не редагуйте вручну.\nlocal C = {}\nC.LVLS = {"A1", "A2", "B1", "B2", "C1", "C2"}\nC.LVLNAME = {A1 = "Початковий", A2 = "Елементарний", B1 = "Середній", B2 = "Вище середнього", C1 = "Просунутий", C2 = "Вільне володіння"}\nC.ORDER = {'+Object.keys(LANGS).map(q).join(', ')+'}\n';
for(const [k,L] of Object.entries(LANGS)){
  out+=`C[${q(k)}] = {\n\tname = ${q(L.name)}, self = ${q(L.self)}, code = ${q(L.code)}, loose = ${!!L.loose}, approx = ${!!L.approx},\n\tvoice = ${k!=='ro'}, blurb = ${q(L.blurb)},\n\tai = ${q(L.ai)},\n\tunits = {\n`;
  for(const u of L.units){
    out+=`\t\t{\n\t\t\tlvl = ${q(u.lvl)}, id = ${q(u.id)}, title = ${q(u.title)}, sub = ${q(u.sub)},\n`;
    out+=`\t\t\tvocab = {${u.vocab.map(v=>arr(v)).join(', ')}},\n`;
    out+=`\t\t\tsents = {${u.sents.map(v=>arr(v)).join(', ')}},\n`;
    out+=`\t\t\tgram = {${u.gram.map(g=>`{q = ${q(g.q)}, a = ${q(g.a)}, o = ${arr(g.o)}, uk = ${q(g.uk||'')}}`).join(', ')}},\n`;
    out+=`\t\t\twhy = ${q(u.why)},\n\t\t\ttheory = ${q(rich(u.theory))},\n\t\t\twrite = ${q(u.write)},\n\t\t},\n`;
  }
  out+='\t},\n}\n';
}
out+='return C\n';
fs.writeFileSync('roblox/src/shared/Courses.luau',out);
console.log(out.length, Object.keys(LANGS));
