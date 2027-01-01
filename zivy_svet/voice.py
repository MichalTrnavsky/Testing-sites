"""Rozprávač: otvorený model Kokoro-82M (Apache 2.0), beží lokálne. Cesta k modelu: premenná ZS_TTS (k.onnx, config.json, voices/)."""
import numpy as np, json, os, re, subprocess, wave, sys
T = os.environ.get('ZS_TTS', '/tmp/zivy_svet_tts'); SR = 44100; _s = None
NAMES = {'Dravengard': 'dɹˈævənɡˌɑːd', 'Varnholt': 'vˈɑːnhˌQlt', 'Kael': 'kˈAl', 'Dagny': 'dˈæɡni', 'Wenwick': 'wˈɛnwɪk', 'Dravos': 'dɹˈɑːvɒs', 'Varni': 'vˈɑːɹni', 'Johanna': 'ʤQhˈænə', 'Helga': 'hˈɛlɡə', 'Bram': 'bɹˈæm', 'Cedric': 'sˈɛdɹɪk'}
MAP = [('aɪ', 'I'), ('aʊ', 'W'), ('dʒ', 'ʤ'), ('eɪ', 'A'), ('tʃ', 'ʧ'), ('ɔɪ', 'Y'), ('əʊ', 'Q'), ('eə', 'ɛː'), ('ɚ', 'əɹ'), ('r', 'ɹ'), ('x', 'k'), ('ɐ', 'ə'), ('ʲ', ''), ('\u0303', ''), ('\u0361', ''), ('\u0329', '')]


def phon(text):
    out = []
    for part in re.split(r'([.,!?;:…—]+|\b(?:' + '|'.join(NAMES) + r')\b)', text):
        if part in NAMES: out.append(NAMES[part]); continue
        if not re.search(r'\w', part): out.append(part.replace('...', '…')); continue
        p = ' '.join(subprocess.run(['espeak-ng', '-v', 'en-gb', '--ipa', '-q', part], capture_output=True, text=True).stdout.split())
        for a, b in MAP: p = p.replace(a, b)
        p = p.replace('ðɛːwˌɒz', 'ðɛː wɒz').replace('ðɛːwˌɜː', 'ðɛː wɜː')
        out.append((' ' if part[0] == ' ' else '') + p + (' ' if part[-1] == ' ' else ''))
    return re.sub(r' +', ' ', ''.join(out)).strip()


def say(text, voices, speed=.85, drop=.93):
    """voices: {hlas: váha}. drop < 1 zníži výšku aj rezonanciu (väčšie, staršie telo hlasu)."""
    global _s
    if _s is None:
        import onnxruntime as o; op = o.SessionOptions(); op.intra_op_num_threads = 2; _s = (o.InferenceSession(f'{T}/k.onnx', op), json.load(open(f'{T}/config.json'))['vocab'])
    s, V = _s; p = phon(text); bad = [c for c in p if c not in V]; assert not bad, (bad, p); ids = [V[c] for c in p]
    st = sum(w * np.fromfile(f'{T}/voices/{v}.bin', np.float32).reshape(-1, 256)[len(ids)] for v, w in voices.items()) / sum(voices.values())
    x = s.run(None, dict(input_ids=np.array([[0, *ids, 0]]), style=st[None].astype(np.float32), speed=np.array([speed / drop], np.float32)))[0].ravel()
    n = int(len(x) * SR / 24000 / drop); F = np.fft.rfft(np.pad(x, (0, 2400))); m = int((len(x) + 2400) * SR / 24000 / drop); G = np.zeros(m // 2 + 1, complex); k = min(len(G), len(F)); G[:k] = F[:k]; x = np.fft.irfft(G, m) * m / (len(x) + 2400)
    a = np.abs(x); i = np.where(a > .012 * a.max())[0]; return x[max(0, i[0] - 900):i[-1] + 3500].astype(np.float32)


def master(x):
    """Teplo, prítomnosť, kompresia. Dozvuk sa pridáva až v mixe."""
    F = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR); g = lambda c, w, d: 10 ** (d * np.exp(-(np.log2(np.maximum(f, 1) / c) / w) ** 2) / 20)
    x = np.fft.irfft(F * g(125, .8, 4.5) * g(330, .7, -2) * g(3200, .9, 2.5) / (1 + (60 / np.maximum(f, 1)) ** 4), len(x))
    e = np.sqrt(np.convolve(x ** 2, np.ones(1323) / 1323, 'same')) + 1e-5; r = np.percentile(e, 90); x = x * np.minimum(1, (r * .6 / np.maximum(e, r * .6)) ** .45); x = np.tanh(x / np.abs(x).max() * 1.5)
    return (x / np.sqrt((x[np.abs(x) > .05] ** 2).mean()) * .16).astype(np.float32)


def f0(x):
    r = []
    for i in range(0, len(x) - 4096, 2048):
        w = x[i:i + 4096] * np.hanning(4096)
        if (w ** 2).mean() < 1e-4: continue
        a = np.fft.irfft(np.abs(np.fft.rfft(w, 8192)) ** 2); lo, hi = SR // 260, SR // 55; j = a[lo:hi].argmax() + lo
        if a[j] > .4 * a[0]: r.append(SR / j)
    return np.median(r), np.percentile(r, 90) - np.percentile(r, 10)


def save(x, f): w = wave.open(f, 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(x, -1, 1) * 32767).astype('<i2').tobytes()); w.close()
