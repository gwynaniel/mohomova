"""Озвучує всі слова й речення курсів Мохомови нейронними голосами Piper.

Запуск з кореня репозиторію:  python3 tools/gen_audio.py <тека_з_голосами>
Результат: www/audio/pack-<мова>.js (MP3 у base64) і www/audio/index.js (список хешів текстів).
Окремі MP3 кешуються в tools/cache/<мова>/, щоб не синтезувати повторно.
Синдарин читається валлійськими правилами espeak (синдарин побудований на
валлійській фонетиці), клінгонська — за фонетикою Окранда, обидві англомовним голосом.
"""
import base64, hashlib, json, os, re, subprocess, sys, tempfile, unicodedata, wave
import numpy as np
from piper_tts import PiperVoice
from piper_tts.voice import SynthesisConfig
from piper_tts.phonemize_espeak import EspeakPhonemizer

VD = sys.argv[1]
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, 'www', 'audio')
LANGS = json.load(open(sys.argv[2] if len(sys.argv) > 2 else '/tmp/langs.json'))
VOICES = {'en': 'en_GB-cori-high', 'ro': 'ro_RO-mihai-medium', 'sj': 'en_GB-alan-medium', 'tlh': 'en_US-ryan-high'}
ESP = EspeakPhonemizer()


def key(t):
    return hashlib.sha1(t.strip().encode()).hexdigest()[:10]


# ---------- синдарин → валлійське написання ----------
LONG = {'á': 'â', 'é': 'ê', 'í': 'î', 'ó': 'ô', 'ú': 'ŵ', 'ý': 'ŷ', 'â': 'â', 'ê': 'ê', 'î': 'î', 'ô': 'ô', 'û': 'ŵ', 'ŷ': 'ŷ'}
def sj_word(w):
    w = w.lower()
    out, i = '', 0
    while i < len(w):
        c, n2 = w[i], w[i:i + 2]
        if n2 in ('lh',): out += 'll'; i += 2; continue
        if n2 == 'dh': out += 'dd'; i += 2; continue
        if n2 == 'ph': out += 'ff'; i += 2; continue
        if n2 in ('ch', 'th', 'rh', 'ng', 'ae', 'ai', 'ei', 'oe'): out += n2; i += 2; continue
        if n2 == 'au': out += 'aw'; i += 2; continue
        if n2 == 'ui': out += 'wi'; i += 2; continue
        if c == 'f': out += 'f' if i == len(w) - 1 else 'ff'
        elif c == 'v': out += 'f'
        elif c == 'k': out += 'c'
        elif c == 'u': out += 'w'
        elif c == 'y': out += 'u'
        elif c == 'w' and i + 1 < len(w) and w[i + 1] in 'aeiou': out += 'w'
        elif c in LONG: out += LONG[c]
        elif c == 'ú': out += 'ŵ'
        else: out += c
        i += 1
    return out
def sj_phon(text):
    t = re.sub(r"[A-Za-zÀ-ÿŷ]+", lambda m: sj_word(m.group(0)), text.replace('’', "'"))
    return [p for s in ESP.phonemize('cy', t) for p in s]


# ---------- клінгонська (фонетика Окранда) ----------
TLH = [('tlh', 'tɬ'), ('ch', 'tʃ'), ('gh', 'ɣ'), ('ng', 'ŋ'), ('a', 'ɑ'), ('b', 'b'), ('D', 'ɖ'), ('e', 'ɛ'), ('H', 'x'),
       ('I', 'ɪ'), ('j', 'dʒ'), ('l', 'l'), ('m', 'm'), ('n', 'n'), ('o', 'o'), ('p', 'p'), ('q', 'q'), ('Q', 'qχ'), ('r', 'r'),
       ('S', 'ʂ'), ('t', 't'), ('u', 'u'), ('v', 'v'), ('w', 'w'), ('y', 'j'), ("'", 'ʔ'), ('’', 'ʔ')]
def tlh_phon(text):
    out = []
    for tok in re.findall(r"[A-Za-z'’]+|[.,!?;:]|\s+", text):
        if tok.isspace(): out.append(' '); continue
        if tok in '.,!?;:': out.append(tok); continue
        word, i, first = [], 0, True
        while i < len(tok):
            for a, b in TLH:
                if tok.startswith(a, i):
                    if first and b in ('ɑ', 'ɛ', 'ɪ', 'o', 'u'):
                        word.append('ˈ'); first = False
                    word.extend(list(b)); i += len(a); break
            else:
                i += 1
        out.extend(word)
    return list(unicodedata.normalize('NFD', ''.join(out)))


def synth(voice, text, lang):
    if lang == 'sj': ph = sj_phon(text)
    elif lang == 'tlh': ph = tlh_phon(text)
    else: ph = [p for s in voice.phonemize(text) for p in s]
    idmap = voice.config.phoneme_id_map
    ph = [p for p in ph if p in idmap]
    ids = voice.phonemes_to_ids(ph)
    cfg = SynthesisConfig(length_scale=1.05 if lang in ('sj', 'tlh') else 1.0)
    audio = voice.phoneme_ids_to_audio(ids, cfg)
    return audio, voice.config.sample_rate


def write_mp3(audio, sr, path):
    pcm = (np.clip(audio, -1, 1) * 32767).astype(np.int16)
    pad = np.zeros(int(sr * 0.12), dtype=np.int16)
    pcm = np.concatenate([pad, pcm, pad])
    p = subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 's16le', '-ar', str(sr), '-ac', '1', '-i', '-',
                        '-af', 'loudnorm=I=-18:TP=-2', '-ar', '22050', '-c:a', 'libmp3lame', '-b:a', '40k', path],
                       input=pcm.tobytes())
    assert p.returncode == 0


def texts(L):
    s = []
    for u in L['units']:
        s += [v[0] for v in u['vocab']] + [x[0] for x in u['sents']]
        s += [g['q'].replace('___', g['a']) for g in u['gram']]
    return list(dict.fromkeys(x.strip() for x in s if x.strip()))


index = {}
for lang, vname in VOICES.items():
    voice = PiperVoice.load(os.path.join(VD, vname + '.onnx'))
    d = os.path.join(ROOT, 'tools', 'cache', lang); os.makedirs(d, exist_ok=True)
    keep = set()
    for t in texts(LANGS[lang]):
        k = key(t); keep.add(k + '.mp3')
        f = os.path.join(d, k + '.mp3')
        if not os.path.exists(f):
            a, sr = synth(voice, t, lang)
            write_mp3(a, sr, f)
    for f in os.listdir(d):
        if f not in keep: os.remove(os.path.join(d, f))
    index[lang] = sorted(k[:-4] for k in keep)
    pack = {k: base64.b64encode(open(os.path.join(d, k + '.mp3'), 'rb').read()).decode() for k in index[lang]}
    with open(os.path.join(OUT, 'pack-' + lang + '.js'), 'w') as f:
        f.write('// Озвучка курсу (' + lang + '), MP3 у base64. Згенеровано tools/gen_audio.py\n(window.MOHO_AUDIO_PACKS=window.MOHO_AUDIO_PACKS||{})[' + json.dumps(lang) + ']=' + json.dumps(pack) + ';\n')
    print(lang, len(keep))

with open(os.path.join(OUT, 'index.js'), 'w') as f:
    f.write('// Згенеровано tools/gen_audio.py. Голоси Piper: ' + ', '.join(f'{k}={v}' for k, v in VOICES.items()) + '\n')
    f.write('window.MOHO_AUDIO=' + json.dumps({k: ' '.join(v) for k, v in index.items()}, ensure_ascii=False) + ';\n')
