"""Scenár ukážky: len kamera, tempo a texty. Všetky udalosti pochádzajú zo simulácie (world 1, seed 9611)."""
import numpy as np, math, json, os
WORLD, SEED, OLD = 1, 9611, 158
NAMES = [(0, n) for n in ('Cedric', 'Kael', 'Varnholt', 'Bram')] + [(5, n) for n in ('Dagny', 'Johanna', 'Dravengard', 'Helga', 'Wenwick')]
CASTLES = {14, 16}
CUTS = [10, 92.5]  # okamihy strihu (prestrih cez čiernu)
# čas videa -> mesiac simulácie
TM = [(0, 923.6), (9.99, 926.2), (10, 0), (17, 0), (21.5, 3), (33, 478), (36, 481), (43, 744), (46, 846), (49, 852), (55, 853.5), (68.5, 878), (72, 881.5), (75.6, 885), (82, 887.5), (84.5, 890), (88.2, 905), (92.49, 908), (92.5, 905), (108, 923), (112, 926), (118, 928), (119, 932.5), (122, 935), (127.5, 938), (130, 943), (136.6, 1056), (142, 1064), (146, 1085), (158, 1195)]
# kamera: čas, x, y (bunky), zoom
CAM = [(0, 158, 172, 4.6), (9.99, 155, 169, 5.6), (10, 250, 138, 1.02), (17, 255, 135, 1.0), (33, 262, 128, 1.14), (38, 290, 84, 2.1), (47, 291, 82, 2.25), (55, 291, 82, 2.45), (61, 288, 80, 2.9), (67, 296, 62, 3.1), (71, 302, 33, 5.2), (78.5, 303, 29, 5.9), (80.8, 300, 36, 5.0), (84, 290, 108, 3.8), (86.2, 285, 124, 5.2), (92.49, 283, 122, 5.9), (92.5, 232, 128, 2.1), (99, 214, 142, 2.3), (105, 178, 158, 3.2), (111, 158, 170, 5.0), (117.5, 155, 169, 5.7), (121, 326, 145, 5.0), (128, 326, 144, 5.8), (134, 262, 128, 1.35), (141, 270, 105, 1.5), (147, 300, 40, 3.2), (158, 303, 30, 4.4)]
_T = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'timeline.json'))); LENGTH = _T['length']; _A = np.array(_T['anchors'])
def warp(t): return min(float(np.interp(t, _A[:, 0], _A[:, 1])), OLD - .001)  # čas videa -> pôvodný čas obrazu (kamera, tempo); časovanie určuje rozprávač


def _i(tab, t, k): a = np.array([r[0] for r in tab]); return float(np.interp(t, a, [r[k] for r in tab]))
def _month(t): return _i(TM, t, 1)
def sm(x): x = min(1, max(0, x)); return x * x * x * (x * (6 * x - 15) + 10)
def _cam(t):
    for a, b in zip(CAM, CAM[1:]):
        if a[0] <= t < b[0]: break
    else: a = b = CAM[-1]
    u = (t - a[0]) / max(b[0] - a[0], 1e-6) if a is not b else 0; return [a[1] + (b[1] - a[1]) * u, a[2] + (b[2] - a[2]) * u, math.exp(math.log(a[3]) + math.log(b[3] / a[3]) * u)]
def _camera(t):
    """Lineárne kľúče vyhladené kĺzavým oknom, okno neprekročí strih."""
    lo = max([c for c in CUTS if c <= t], default=0); hi = min([c for c in CUTS if c > t], default=OLD) - .011; n = 13; w = 1.6; ws = [1 + math.cos(math.pi * (i / (n - 1) * 2 - 1)) for i in range(n)]
    p = [_cam(min(hi, max(lo, t + (i / (n - 1) * 2 - 1) * w))) for i in range(n)]; x, y, z = (sum(a * q[k] for a, q in zip(ws, p)) / sum(ws) for k in range(3))
    hx, hy = 240 / z, 135 / z; return min(480 - hx, max(hx, x)), min(270 - hy, max(hy, y)), z
def win(t, a, b, f=.6): return sm(min((t - a) / f, (b - t) / f))
def _dryness(t): return win(t, 47.2, 97, 4) if t < 51.2 else win(t, 40, 97, 6)
def _terr(t): return 1 - .25 * win(t, -5, 10)
def _labels(t): return (win(t, 17.5, 35, .8) + win(t, 131.5, 142.5, .8), .9 * (win(t, 35, 66, 1) + win(t, 69.5, 91.5) + win(t, 102.5, 110) + win(t, 120, 129) + win(t, 142.5, 149.2)))
GR = [(0, .52, .62, .92, 1.05), (9.99, .55, .64, .92, 1.05), (10, .5, .55, .7, 1), (15, .6, .62, .72, 1), (18, 1.05, 1.03, .98, 1.06), (44, 1.05, 1.03, .98, 1.06), (51, 1.14, 1.0, .84, 1.08), (68, 1.1, .97, .84, 1.08), (73, .98, .74, .62, 1.14), (80, .95, .74, .64, 1.14), (83, 1.0, .88, .8, 1.1), (88, .9, .68, .62, 1.14), (92.49, .9, .68, .62, 1.14), (92.5, .92, .94, .98, 1.05), (104, .78, .84, .98, 1.05), (112, .55, .64, .92, 1.05), (118, .55, .64, .92, 1.05), (121, .96, .86, .78, 1.1), (128, .96, .86, .78, 1.1), (134, 1.06, 1.04, .98, 1.06), (147, 1.08, 1.0, .9, 1.06), (158, 1.0, .9, .78, 1.06)]
def _grade(t): return tuple(_i(GR, t, k) for k in (1, 2, 3, 4))
def month(t): return _month(warp(t))
def camera(t): return _camera(warp(t))
def dryness(t): return _dryness(warp(t))
def terr(t): return _terr(warp(t))
def labels(t): return _labels(warp(t))
def grade(t): return _grade(warp(t))
def fade(t):
    f = min(1, t / .8) * min(1, (LENGTH - t) / 1.4)
    for c in CUTS: f *= min(1, abs(t - float(np.interp(c, _A[:, 1], _A[:, 0]))) / .4)
    return max(0, f)
def caption(t): return [(s, win(t, a - .12, b + .45, .25), 940, dict(size=46)) for a, b, s in _T['subs'] if a - .12 < t < b + .45]
def capshade(t): return max([win(t, a - .3, b + .6, .5) for a, b, _ in _T['subs']] + [0]) * .75
def overlay(sc, img, t, m, put, ss):
    t = warp(t)
    a = win(t, 10.8, 16.6, .9)
    if a > 0: put(img, 'THE LIVING WORLD', 960, 385, a, fn='Cinzel', size=112, track=12); put(img, 'Two Exiles', 960, 545, a * sm((t - 11.8) / .9), fn='GaramondI', size=72, color=(226, 200, 146))
    y = win(t, 17.3, 149.5, .7)
    if y > 0: put(img, f'YEAR {max(1, int(m // 12))}', 170, 34, y * .95, fn='Cinzel', size=46, track=4)
    v = win(t, 149.2, 159.5, .8)
    if v > 0:
        img *= 1 - .58 * v; put(img, 'Should Varni give Dravengard back?', 960, 300, v, size=88)
        for i, (w, x, c) in enumerate((('YES', 690, (140, 192, 255)), ('NO', 1230, (255, 138, 124)))): put(img, w, x, 470, v * sm((t - 150.4 - i * .4) / .6), fn='Cinzel', size=120, color=c, track=8)
        put(img, 'Vote in the comments', 960, 690, v * sm((t - 152) / .7), fn='GaramondI', size=54, hi=False)
