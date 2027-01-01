"""Pôvodná hudba a zvuky, celé vypočítané (žiadne cudzie nahrávky). Použitie: sound.py OUT.wav"""
import numpy as np, sys, wave, cv2
import episode as EP
SR = 44100; N = int(EP.LENGTH * SR); R = np.random.default_rng(3); mix = np.zeros((N + SR * 6, 2), np.float32); wet = np.zeros_like(mix)
hz = lambda m: 440 * 2 ** ((m - 69) / 12)
def filt(x, lo=None, hi=None):
    F = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR)
    if hi: F *= 1 / (1 + (f / hi) ** 4)
    if lo: F *= 1 - 1 / (1 + (f / lo) ** 4)
    return np.fft.irfft(F, len(x)).astype(np.float32)
def put(x, t, g=1., pan=0., rev=.35):
    i = int(t * SR); x = x[:max(0, len(mix) - i)]; lr = np.array([np.cos((pan + 1) * np.pi / 4), np.sin((pan + 1) * np.pi / 4)]) * 1.41 * g
    if i >= 0 and len(x): s = x[:, None] * lr; mix[i:i + len(x)] += s * (1 - rev * .5); wet[i:i + len(x)] += s * rev
def env(n, a, r): e = np.ones(n, np.float32); a, r = int(a * SR), int(r * SR); e[:a] = np.sin(np.linspace(0, np.pi / 2, a)) ** 2; e[-r:] *= np.cos(np.linspace(0, np.pi / 2, r)) ** 2; return e
def pad(m, d, br=5, a=1.4):
    n = int(d * SR); t = np.arange(n) / SR; x = np.zeros(n)
    for dt in (-.07, 0, .06):
        f = hz(m + dt); vib = .0035 * np.sin(2 * np.pi * 4.7 * t + dt * 40) / 4.7 * f
        for k in range(1, 12): x += np.sin(2 * np.pi * k * f * t + k * vib * 2 * np.pi + R.random() * 6.3) / k * np.exp(-k / br)
    return (x * env(n, min(a, d / 3), min(1.8, d / 2.5)) * .1).astype(np.float32)
def pluck(m, d=3.2):
    f = hz(m); n = int(d * SR); t = np.arange(n) / SR; x = sum(np.sin(2 * np.pi * f * k * (1 + .0004 * k * k) * t) * np.exp(-t * (1.3 + .9 * k)) / k ** 1.25 for k in range(1, 9)); return (x * np.minimum(1, t / .004) * .3).astype(np.float32)
def drum(f=52, d=1.3, c=.25): n = int(d * SR); t = np.arange(n) / SR; x = np.sin(2 * np.pi * (f * t + 2.2 * (1 - np.exp(-t * 26)))) * np.exp(-t * 4.2); return (x + filt(R.standard_normal(n), 200, 1800) * np.exp(-t * 38) * c * 3).astype(np.float32)
def bell(m, d=5): n = int(d * SR); t = np.arange(n) / SR; return sum(a * np.sin(2 * np.pi * hz(m) * r * t) * np.exp(-t * q) for r, a, q in ((.5, .5, .7), (1, 1, 1), (1.19, .5, 1.5), (2, .5, 2), (2.74, .3, 3), (4.1, .15, 5))).astype(np.float32) * .2
def noise(a, b, lo, hi, g, mod=.5):
    n = int((b - a) * SR); x = filt(R.standard_normal(n), lo, hi); l = np.repeat(1 + mod * np.sin(2 * np.pi * np.arange(n // 441 + 1) * .01 * .17) * 1, 441)[:n]; x = x / x.std() * l * env(n, 1.5, 1.5); put(x.astype(np.float32), a, g, -.4, .1); put(np.roll(x, 9000).astype(np.float32), a, g, .4, .1)
# --- harmónia: (od, do, akordy, takt) ---
Dm, Bb, F, C, Gm, A, Am = [50, 57, 62, 65], [46, 58, 62, 65], [41, 57, 60, 65], [48, 55, 64, 67], [43, 58, 62, 67], [45, 57, 61, 64], [45, 57, 60, 64]
def harm(a, b, ch, bar, g=1., br=4):
    i = 0
    while a < b - .1:
        d = min(bar, b - a)
        for j, m in enumerate(ch[i % len(ch)]): put(pad(m, d + 1.6, br), a, g * (.95 if j == 0 else .6), (-.5, -.2, .25, .5)[j], .5)
        a += bar; i += 1
harm(0, 9.5, [Dm, Bb], 4.8, .75, 2.5); harm(10.2, 17.2, [Dm, F], 3.6, 1.1, 5)
harm(17.2, 46, [F, C, Dm, Bb], 3.6, .7, 3); harm(46.3, 55, [Dm, Gm], 4.4, .9, 3); harm(55, 73, [Dm, Dm, Bb, A], 3.6, .8, 4.5); harm(73, 92, [Dm, Bb, Gm, A], 3.2, 1.05, 6)
harm(92.8, 110.8, [Bb, F, Gm, Dm], 4.5, .7, 2.5); harm(110.8, 118.4, [Bb, A], 3.8, .55, 2); harm(118.6, 127.6, [Dm, A], 2.25, 1.05, 6); harm(127.6, 149, [F, C, Bb, F, Gm, A], 3.6, .8, 3.5); harm(149, 157, [Dm, Bb], 4, .9, 4)
# --- harfa a melódia ---
def arp(a, b, ch, bar, step, g, seed):
    r = np.random.default_rng(seed); i = 0
    while a < b - .05:
        c = ch[int(i * step // bar) % len(ch)]; pat = [c[1], c[2], c[3], c[2] + 12, c[3], c[2]]; put(pluck(pat[i % 6] + 12), a, g * (1.1 if i % 6 == 0 else .7) * (.85 + .3 * r.random()), np.sin(i * 1.3) * .5, .5); a += step; i += 1
arp(17.2, 46, [F, C, Dm, Bb], 3.6, .6, .5, 1); arp(92.8, 110.5, [Bb, F, Gm, Dm], 4.5, .75, .42, 2); arp(127.8, 149, [F, C, Bb, F, Gm, A], 3.6, .6, .5, 3); arp(2, 9.3, [Dm, Bb], 4.8, 1.2, .35, 4)
def mel(notes, t, g, br=5):
    for m, d in notes:
        if m: put(pad(m, d + .5, br, .25), t, g, .1, .6)
        t += d
TH = [(69, 1.8), (72, 1.8), (70, .9), (69, .9), (67, 1.8), (69, 2.7), (65, .9), (67, 1.8), (62, 1.8)]
mel(TH, 10.4, .55) ; mel(TH + [(69, 1.8), (72, 1.8), (74, 1.8), (72, 1.8)], 24.4, .42, 3); mel([(74, 1.6), (77, 1.6), (76, .8), (74, .8), (73, 1.6), (74, 3.2), (70, 1.6), (69, 3.2)], 76.2, .55, 6); mel([(70, 2.25), (74, 2.25), (72, 2.25), (69, 2.25), (70, 2.25), (67, 2.25), (69, 3)], 93.5, .45, 2.5); mel([(70, 2.4), (69, 4)], 112, .42, 2.5); mel(TH, 131.2, .5, 4); mel([(69, 2), (72, 2), (74, 4)], 149.4, .45)
# --- bubny ---
def beat(a, b, step, pat, g0, g1):
    i = 0; t = a
    while t < b:
        v = pat[i % len(pat)]; g = g0 + (g1 - g0) * (t - a) / (b - a)
        if v: put(drum(46 if v > .8 else 68, 1.1, .2), t + R.normal(0, .006), v * g, (i % 3 - 1) * .25, .3)
        i += 1; t += step
beat(55, 73, .45, [1, 0, 0, .5, 0, .6, 1, 0], .35, .85); beat(73, 86, .4, [1, 0, .5, .6, 1, 0, .7, .5], .85, 1); beat(86, 92.2, .4, [1, .4, .5, .6, 1, .5, .7, .6], .9, 1.1); beat(118.8, 127.5, .36, [1, .4, .6, .5, 1, .5, .8, .5], .8, 1.1)
for t in (10.15, 46.3, 75.6, 88.2, 127.5, 149.1): put(drum(36, 3, .1), t, 1.5, 0, .7)
for t, m in ((10.2, 62), (75.7, 57), (88.3, 57), (111.4, 69), (127.9, 62), (150.4, 69), (150.9, 65)): put(bell(m), t, .55, 0, .7)
# --- zvuky ---
noise(0, 10, 90, 750, .035, .9); noise(92.6, 118.5, 90, 750, .032, .9); noise(46.5, 70, 250, 1100, .02, .8); noise(71.5, 82.2, 60, 420, .05); noise(86, 92.4, 60, 420, .05); noise(127.5, 158, 250, 900, .01, .8)
def ticks(a, b, rate, lo, hi, g, dec):
    for t in np.sort(a + R.random(int((b - a) * rate)) * (b - a)): n = int(.25 * SR); k = np.arange(n) / SR; put(filt(R.standard_normal(n), lo, hi) * np.exp(-k * dec), t, g * R.random() ** 2, R.random() * 1.4 - .7, .2)
ticks(72, 82, 16, 900, 5000, .55, 90); ticks(86, 92.4, 16, 900, 5000, .55, 90)
for a, b in ((120.8, 127.3),):
    for t in a + R.random(46) * (b - a): n = int(.6 * SR); k = np.arange(n) / SR; f = R.uniform(1500, 3800); put(sum(np.sin(2 * np.pi * f * q * k) * np.exp(-k * (12 + 5 * q)) for q in (1, 1.47, 2.09, 2.83)).astype(np.float32), t, .028 * (.4 + R.random()), R.random() * 1.2 - .6, .4)
# --- dozvuk a zvládnutie hlasitosti ---
n = int(3.2 * SR); k = np.arange(n) / SR; L = len(wet) + n
for c in range(2):
    ir = filt(R.standard_normal(n), 180, 4200) * np.exp(-k * 2.1); ir /= np.sqrt((ir ** 2).sum()); mix[:, c] += .55 * np.fft.irfft(np.fft.rfft(wet[:, c], L) * np.fft.rfft(ir, L), L)[:len(wet)]
x = mix[:N]; t = np.arange(N) / SR; x *= (np.minimum(1, t / .8) * np.minimum(1, (EP.LENGTH - t) / 2.2))[:, None]; x = np.tanh(x / np.percentile(np.abs(x), 99.7) * .8); x = x / np.abs(x).max() * .89
w = wave.open(sys.argv[1], 'wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype('<i2').tobytes()); w.close()
