"""Orchestrálna hudba (vlastná skladba, nástroje MuseScore_General, licencia MIT), zvuky a mix s rozprávačom.
Použitie: sound.py narration.wav OUT.wav"""
import numpy as np, sys, json, os, wave, subprocess, tempfile, mido
HERE = os.path.dirname(os.path.abspath(__file__)); TL = json.load(open(f'{HERE}/timeline.json')); SR = 44100; LEN = TL['length']; N = int(LEN * SR); R = np.random.default_rng(7)
SEC = {n: (a, b) for n, a, b in TL['sections']}; _a = np.array(TL['anchors']); new = lambda old: float(np.interp(old, _a[:, 1], _a[:, 0]))
SF = '/usr/share/sounds/sf3/MuseScore_General_Full.sf3'
CH = dict(str=(0, 48, .1), hi=(1, 49, -.35), stac=(2, 48, -.15), choir=(3, 52, 0), horn=(4, 60, -.3), brass=(5, 61, .2), tbn=(6, 57, .4), bass=(7, 43, .35), cello=(8, 42, .25), trem=(10, 44, 0), harp=(11, 46, -.5), timp=(12, 47, .1), taiko=(13, 116, 0), flute=(14, 73, .15), bell=(15, 14, .3))
EV = []
def n(i, t, d, p, v): t = max(0, t + R.normal(0, .007)); c = CH[i][0]; v = int(np.clip(v + R.normal(0, 3), 1, 127)); EV.append((t, 1, mido.Message('note_on', channel=c, note=p, velocity=v))); EV.append((t + d, 0, mido.Message('note_off', channel=c, note=p)))
def cc(i, t0, t1, a, b):
    k = max(2, int((t1 - t0) * 12))
    for u in np.linspace(0, 1, k): EV.append((t0 + (t1 - t0) * u, .5, mido.Message('control_change', channel=CH[i][0], control=11, value=int(np.clip(a + (b - a) * u, 0, 127)))))
def perc(t, p, v): t = max(0, t); EV.append((t, 1, mido.Message('note_on', channel=9, note=p, velocity=int(v)))); EV.append((t + 1, 0, mido.Message('note_off', channel=9, note=p)))
C = dict(Dm=(38, [57, 62, 65]), Bb=(34, [58, 62, 65]), F=(41, [57, 60, 65]), C=(36, [55, 60, 64]), Gm=(43, [58, 62, 67]), A=(33, [57, 61, 64]), Am=(33, [57, 60, 64]), Dsus=(38, [57, 62, 67]), D=(38, [57, 62, 66]))
THEME = [[(62, 1.5), (64, .5), (65, 2)], [(74, 2), (72, 1), (70, 1)], [(69, 3), (72, 1)], [(67, 1.5), (69, .5), (64, 2)], [(65, 1.5), (67, .5), (69, 2)], [(77, 2), (76, 1), (74, 1)], [(70, 1.5), (69, .5), (67, 2)], [(69, 4)]]
TCH = ['Dm', 'Bb', 'F', 'C', 'Dm', 'Bb', 'Gm', 'A']
def bars(s, target, a=0, b=1):
    t0, t1 = s if isinstance(s, tuple) else SEC[s]; t0, t1 = t0 + (t1 - t0) * a, t0 + (t1 - t0) * b; k = max(1, round((t1 - t0) / target)); return [(t0 + (t1 - t0) * i / k, (t1 - t0) / k) for i in range(k)]
CHD = []
def chord(i, t, d, c, v, up=0, over=.25):
    CHD.append((t, c))
    for p in C[c][1]: n(i, t, d + over, p + up, v)
def low(t, d, c, v, i='bass'): n(i, t, d + .2, C[c][0], v)
MEL = []
def mel(i, t, bar, k, v, up=0):
    MEL.append((t, k % 8))
    q = bar / 4
    for p, l in THEME[k % 8]: n(i, t, l * q * 1.02, p + up, v); t += l * q
def ost(t, bar, c, v, div=8, up=0):
    CHD.append((t, c))
    r = C[c][1]; pat = [r[0] - 12, r[1] - 12, r[2] - 12, r[1] - 12, r[0], r[1] - 12, r[2] - 12, r[1] - 12]
    for j in range(div): n('stac', t + bar * j / div, bar / div * .55, pat[j % 8] + up, v + (18 if (j % 8) in (0, 3, 6) else 0))
def drums(t, bar, lvl, fill=False):
    q = bar / 16
    for s, v, p in [(0, 1, 45), (3, .55, 52), (6, .8, 48), (8, .6, 45), (10, .7, 52), (12, .9, 45), (14, .6, 52)] + ([(13, .6, 52), (15, .8, 48)] if fill else []): n('taiko', t + s * q, .8, p, 118 * v * lvl)
    perc(t, 36, 110 * lvl); perc(t + 6 * q, 36, 80 * lvl); n('timp', t, .9, 38, 105 * lvl); n('timp', t + 12 * q, .5, 45, 85 * lvl)
def hit(t, c='Dm', v=118):
    low(t, 3.5, c, v); low(t, 3.5, c, v, 'tbn'); chord('brass', t, 2.6, c, v - 6); chord('choir', t, 3.6, c, v, 0); chord('choir', t, 3.6, c, v - 10, 12); chord('str', t, 3.4, c, v); n('taiko', t, 2, 40, 127); n('taiko', t + .03, 2, 45, 120); n('timp', t, 2.5, 38, 120); perc(t, 36, 127); perc(t, 49, 100); perc(t, 57, 92)
def swell(t, d, v=90):  # činel a tympany nabiehajúce do t
    for j in range(int(d * 14)): u = j / (d * 14); n('timp', t - d + d * u, .12, 38, 20 + v * u ** 1.6)
for i in CH: EV += [(0, 0, mido.Message('program_change', channel=CH[i][0], program=CH[i][1])), (0, .1, mido.Message('control_change', channel=CH[i][0], control=10, value=int(64 + 60 * CH[i][2]))), (0, .1, mido.Message('control_change', channel=CH[i][0], control=91, value=70)), (0, .1, mido.Message('control_change', channel=CH[i][0], control=7, value=100)), (0, .1, mido.Message('control_change', channel=CH[i][0], control=11, value=110))]
EV.append((0, 0, mido.Message('program_change', channel=9, program=48)))

# HOOK – tichý zbor, sólo violončelo
a, b = SEC['hook']; low(a, b - a, 'Dm', 62); cc('choir', a, b - .8, 30, 105)
for (t, d), c in zip(bars('hook', 3.9), ['Dm', 'Bb', 'Gm', 'A']): chord('choir', t, d, c, 66)
for p, l, u in [(50, 2.2, .6), (57, 1.2, 2.8), (58, 1.4, 4.0), (57, 2.2, 5.4)]: n('cello', a + u, l, p, 78)
swell(b, 1.6, 95)
# TITUL – plný úder a téma
a, b = SEC['title']; hit(a); cc('choir', a, b, 120, 85); bs = bars('title', 2.9)
for k, (t, d) in enumerate(bs): mel('horn', t, d, k, 112); mel('brass', t, d, k, 84); drums(t, d, .75); c = TCH[k]; chord('str', t, d, c, 96, 12); low(t, d, c, 100); ost(t, d, c, 82)
# RAST – ostináto, harfa, téma v rohoch
for k, (t, d) in enumerate(bars('growth', 2.9)):
    c = TCH[k % 8]; g = min(1, .6 + k * .09); ost(t, d, c, 62 * g, 8, 12); low(t, d, c, 78 * g); chord('str', t, d, c, 62 * g)
    for j, p in enumerate(C[c][1] + [C[c][1][0] + 12]): n('harp', t + d * j / 8, 1.5, p + 12, 74)
    if k >= 1: mel('horn', t, d, k, 84)
    if k >= 3: n('taiko', t, 1, 43, 70); n('taiko', t + d * .75, .8, 50, 48)
# PRÍSAHA – teplé sláčiky, flauta
for k, (t, d) in enumerate(bars('oath', 2.8)):
    c = ['F', 'C', 'Bb', 'F', 'Gm', 'A'][k % 6]; chord('str', t, d, c, 78); chord('hi', t, d, c, 64, 12); low(t, d, c, 74); mel('flute', t, d, [2, 3, 1, 2, 6, 7][k % 6], 88, 12); mel('cello', t, d, [2, 3, 1, 2, 6, 7][k % 6], 66, -12)
    for j, p in enumerate(C[c][1]): n('harp', t + d * j / 6, 2, p + 12, 66)
# SUCHO – tremolo, prázdno
a, b = SEC['drought']; cc('trem', a, b, 45, 118); low(a, b - a, 'Dm', 72)
for (t, d), c in zip(bars('drought', 3.4), ['Dm', 'Gm', 'Dsus', 'A']):
    chord('trem', t, d, c, 78, 0); n('hi', t, d, 86, 46); n('taiko', t, 2, 38, 84); n('taiko', t + .28, 2, 38, 58)
for p, l, u in [(81, 1.6, 1.0), (79, .5, 2.7), (77, .5, 3.2), (76, 2.4, 3.7)]: n('flute', a + u, l, p, 70)
swell(b, 1.8, 90)
# POCHOD
B = bars('march', 2.3)
for k, (t, d) in enumerate(B):
    c = TCH[(k - 1) % 8] if k else 'Dm'; g = .66 + .3 * k / len(B); drums(t, d, g, k % 2); ost(t, d, c, 84 * g, 8); ost(t, d, c, 60 * g, 8, 12); low(t, d, c, 105 * g); n('tbn', t, d * .9, C[c][0] + 12, 88 * g)
    if k >= 1: mel('horn', t, d, k - 1, 98 * g, 0)
# OBLIEHANIE 1 a 2 – plný orchester a zbor; pri smrti kráľovnej stíchne len zbor a violončelo
fall, fall2 = new(75.5), new(88.1); hitB = [(SEC['siege'][0], fall, 0), (fall, new(81.6), 1), (new(81.6), fall2, 2), (fall2, SEC['siege2'][1], 3)]
for s0, s1, part in hitB:
    B = bars((s0, s1), 2.1)
    for k, (t, d) in enumerate(B):
        if part == 1:
            c = ['Dm', 'Bb', 'Gm', 'A'][k % 4]; chord('choir', t, d, c, 104); chord('hi', t, d, c, 78, 12); low(t, d, c, 88); mel('cello', t, d, [4, 1, 6, 7][k % 4], 104, -12); n('taiko', t, 2, 38, 82)
        else:
            c = TCH[k % 8]; drums(t, d, 1 if part else .9, k % 2); ost(t, d, c, 96, 16); ost(t, d, c, 78, 16, 12); low(t, d, c, 114); n('tbn', t, d * .9, C[c][0] + 12, 104); chord('choir', t, d, c, 100, 12 if part else 0); mel('horn', t, d, k, 112); mel('brass', t, d, k, 88); chord('hi', t, d, c, 84, 12)
swell(fall, 1.0); hit(fall); swell(fall2, 1.0); hit(fall2, 'Dm', 122); perc(fall2 + 1.2, 49, 70)
# MORE – samota
a, b = SEC['sea']; cc('hi', a, b, 60, 100)
for k, (t, d) in enumerate(bars('sea', 3.3)):
    c = ['Bb', 'F', 'Gm', 'Dm', 'Bb', 'A'][k % 6]; chord('hi', t, d, c, 60, 12); low(t, d, c, 58); chord('choir', t, d, c, 34)
    for j, p in enumerate([C[c][1][0], C[c][1][1], C[c][1][2], C[c][1][1] + 12, C[c][1][2], C[c][1][1]]): n('harp', t + d * j / 6, 2.2, p + 12, 62 - j * 2)
    mel('cello', t, d, [1, 2, 6, 4, 5, 7][k % 6], 92, -12)
# STRETNUTIE – takmer ticho
a, b = SEC['meeting']; cc('choir', a, b, 50, 95); n('bell', a + .1, 5, 62, 70); n('bell', a + (b - a) * .55, 5, 57, 52); low(a, b - a, 'Dm', 54)
for (t, d), c in zip(bars('meeting', 4.2), ['Bb', 'Dsus', 'Dm']): chord('choir', t, d, c, 58)
# BITKA
B = bars('battle', 1.9)
for k, (t, d) in enumerate(B): c = ['Dm', 'Bb', 'Gm', 'A'][k % 4]; drums(t, d, .92, True); ost(t, d, c, 92, 16); low(t, d, c, 108); n('tbn', t, d * .9, C[c][0] + 12, 98); mel('horn', t, d, k + 4, 106); chord('choir', t, d, c, 78)
# MIER – elégia
for k, (t, d) in enumerate(bars('peace', 3.2)): c = ['Dm', 'Gm', 'Bb', 'A'][k % 4]; chord('str', t, d, c, 70); chord('hi', t, d, c, 58, 12); low(t, d, c, 66); mel('flute', t, d, [4, 6, 1, 7][k % 4], 80, 12); k == 0 and n('bell', t, 5, 62, 78)
# SPOJENECTVO – téma v dur, postupne celý orchester
B = bars('alliance', 2.8); cc('choir', *SEC['alliance'], 55, 115)
for k, (t, d) in enumerate(B):
    c = ['F', 'C', 'Dm', 'Bb', 'Gm', 'A'][k % 6]; g = .68 + .3 * k / len(B); mel('horn', t, d, [2, 3, 4, 5, 6, 7][k % 6], 106 * g); chord('str', t, d, c, 90 * g); chord('hi', t, d, c, 80 * g, 12); low(t, d, c, 96 * g); ost(t, d, c, 66 * g, 8, 12); chord('choir', t, d, c, 78 * g); n('taiko', t, 1, 43, 92 * g); n('taiko', t + d * .75, .8, 50, 66 * g)
    for j, p in enumerate(C[c][1]): n('harp', t + d * j / 6, 2, p + 12, 70)
# ZÁVER – otázka visí, posledný úder
a, b = SEC['end']; last = new(155.0) + .55; cc('trem', a, last, 50, 120); cc('choir', a, last, 40, 110); low(a, last - a, 'A', 70)
for (t, d), c in zip(bars((a, last), 3.2), ['Gm', 'A', 'Bb', 'A']): chord('trem', t, d, c, 74); chord('choir', t, d, c, 66); n('taiko', t, 2, 38, 80); n('taiko', t + .28, 2, 38, 55)
swell(last, 2.0, 100); hit(last, 'Dm', 125); mel('horn', last, 3.2, 0, 116)

for t, k in MEL:  # kontrola: melódia vždy hrá nad akordom, pre ktorý je napísaná
    bad = {c for u, c in CHD if abs(u - t) < .02} - {TCH[k]}; assert not bad, (t, k, bad)

def render():
    mf = mido.MidiFile(ticks_per_beat=1000); tr = mido.MidiTrack(); mf.tracks.append(tr); tr.append(mido.MetaMessage('set_tempo', tempo=1000000)); t = 0
    for a, _, m in sorted(EV, key=lambda e: (e[0], e[1])): k = int(round(a * 1000)); m.time = max(0, k - t); t = max(t, k); tr.append(m)
    d = tempfile.mkdtemp(); mf.save(f'{d}/m.mid'); subprocess.run(['fluidsynth', '-ni', '-q', '-g', '.45', '-r', str(SR), '-o', 'synth.polyphony=1024', '-o', 'synth.reverb.room-size=0.82', '-o', 'synth.reverb.level=0.75', '-o', 'synth.reverb.width=1', '-o', 'synth.reverb.damp=0.35', '-F', f'{d}/m.wav', SF, f'{d}/m.mid'], check=True)
    return rd(f'{d}/m.wav')
def rd(f): w = wave.open(f); return np.frombuffer(w.readframes(w.getnframes()), '<i2').astype(np.float32).reshape(-1, w.getnchannels()) / 32768
def fit(x): return np.pad(x, ((0, max(0, N - len(x))), (0, 0)))[:N]
def filt(x, lo, hi): F = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR); return np.fft.irfft(F / (1 + (f / hi) ** 4) * (1 - 1 / (1 + (f / lo) ** 4)), len(x)).astype(np.float32)
fx = np.zeros((N + SR * 4, 2), np.float32)
def put(x, t, g, pan=0): i = int(t * SR); x = x[:max(0, len(fx) - i)]; fx[i:i + len(x)] += x[:, None] * g * np.array([1 - max(0, pan), 1 + min(0, pan)])
def amb(a, b, lo, hi, g):
    m = int((b - a) * SR); e = np.minimum(1, np.minimum(np.arange(m), np.arange(m)[::-1]) / SR / 1.2); q = np.arange(m) / SR
    for p in (-.8, .8): x = filt(R.standard_normal(m), lo, hi); put(x / x.std() * e * (1 + .6 * np.sin(2 * np.pi * .16 * q + p)), a, g, p)
def crack(a, b):
    for t in a + R.random(int((b - a) * 17)) * (b - a): k = np.arange(int(.2 * SR)) / SR; put(filt(R.standard_normal(len(k)), 900, 5500) * np.exp(-k * 90), t, .5 * R.random() ** 2, R.random() * 1.4 - .7)
def clank(a, b):
    for t in a + R.random(int((b - a) * 7)) * (b - a): k = np.arange(int(.6 * SR)) / SR; f = R.uniform(1500, 3600); put(sum(np.sin(2 * np.pi * f * q * k) * np.exp(-k * (13 + 5 * q)) for q in (1, 1.47, 2.09, 2.83)).astype(np.float32), t, .018 * (.4 + R.random()), R.random() * 1.2 - .6)

def box(x, k): c = np.cumsum(np.concatenate([np.zeros(k // 2 + 1), x, np.zeros(k - k // 2)])); return (c[k:] - c[:-k])[:len(x)] / k

if __name__ == '__main__':
    mus = fit(render()); v = fit(rd(sys.argv[1]))[:, 0]; a, b = SEC['hook']; amb(a, b, 90, 800, .03); amb(SEC['sea'][0], SEC['meeting'][1], 90, 800, .028); amb(*SEC['drought'], 250, 1200, .02); amb(new(72), new(82), 60, 420, .04); amb(new(86.5), SEC['siege2'][1], 60, 420, .04); crack(new(72), new(82)); crack(new(86.5), SEC['siege2'][1]); clank(new(70), new(75)); clank(*SEC['battle'])
    k = int(1.6 * SR); lv = np.sqrt(np.convolve(np.pad((mus ** 2).mean(1), (k // 2, k // 2), 'edge')[::441], np.ones(k // 441) / (k // 441), 'same')) + 1e-4; lv = np.interp(np.arange(N), np.arange(len(lv)) * 441 - k // 2, lv); mus = mus * (lv ** -.36)[:, None]  # vyrovnanie tichých a hlasných častí
    mus = mus / np.sqrt((mus ** 2).mean()) * .115
    e = box(np.abs(v), int(.12 * SR)) > .006; k = int(.45 * SR); duck = box(box(e, k) > .02, k); mus *= (1 - .58 * duck)[:, None]  # hudba pod hlasom ustúpi asi o 8 dB
    m = int(1.9 * SR); q = np.arange(m) / SR; L = N + m; wet = []
    for c in range(2): ir = filt(R.standard_normal(m), 200, 3800) * np.exp(-q * 3.6); ir /= np.sqrt((ir ** 2).sum()); wet.append(np.fft.irfft(np.fft.rfft(v, L) * np.fft.rfft(ir, L), L)[:N])
    vo = v[:, None] * 1.0 + np.stack(wet, 1) * .13; x = mus + fx[:N] * .8 + vo; t = np.arange(N) / SR; x *= np.minimum(1, (LEN - t) / 1.6)[:, None]
    dB = lambda z: 20 * np.log10(np.sqrt((z ** 2).mean()) + 1e-9); print('hlas nad hudbou počas reči: %.1f dB' % (dB(vo[duck > .99]) - dB(mus[duck > .99])), {s: round(float(dB(mus[int(p * SR):int(r * SR)])), 1) for s, (p, r) in SEC.items()})
    x = np.tanh(x * .8) ; x = x / np.abs(x).max() * .89; w = wave.open(sys.argv[2], 'wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype('<i2').tobytes()); w.close()
