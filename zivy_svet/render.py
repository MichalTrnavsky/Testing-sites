"""Vykreslenie epizódy. Použitie: render.py still OUT.png T [T..] | render.py video OUT.mp4 [procesy]"""
import numpy as np, cv2, sys, os, math, subprocess, pickle
from PIL import Image, ImageDraw, ImageFont
from world import make_world, path, fbm, GW, GH
import history as H, episode as EP
cv2.setNumThreads(1)
W_, H_, FPS = 1920, 1080, 30
HERE = os.path.dirname(os.path.abspath(__file__)); CACHE = os.environ.get('ZS_CACHE', '/tmp/zivy_svet'); os.makedirs(CACHE, exist_ok=True)
COL = np.array([(178, 48, 44), (206, 156, 46), (78, 138, 74), (122, 76, 146), (62, 154, 150), (46, 96, 172)], np.float32)
LIGHT = [(255, 138, 124), (244, 206, 112), (150, 214, 140), (206, 160, 230), (140, 224, 218), (140, 192, 255)]
S = 12  # px základnej mapy na bunku
def font(n, s): return ImageFont.truetype(f'{HERE}/fonts/{n}.ttf', s)
def ss(x, a, b): x = np.clip((x - a) / (b - a), 0, 1); return x * x * (3 - 2 * x)


# ---------- základná mapa ----------
def build_base(w):
    f = f"{CACHE}/base_{w['seed']}.npz"
    if os.path.exists(f): z = np.load(f); return z['base'], z['dry'], z['land']
    rng = np.random.default_rng(w['seed'] + 99); h_, w_ = GH * S, GW * S
    up = lambda a, k=cv2.INTER_CUBIC: cv2.resize(a.astype(np.float32), (w_, h_), interpolation=k)
    h = cv2.GaussianBlur(up(w['h']), (0, 0), 9); det = fbm(rng, h_, w_, 40, 5, .55)
    hh = h + det * .018 * np.clip(.4 + np.abs(h) * 4, 0, 1)
    for x, y in w['sites']:  # okolie miest je vždy pevnina
        cv2.circle(hh, (int(x * S + 6), int(y * S + 6)), 14, .06, -1) if hh[y * S + 6, x * S + 6] < .02 else None
    land = hh > 0; m = cv2.GaussianBlur(up(w['moist']), (0, 0), 9) + det * .25
    relief = hh * 1.0 + np.clip(hh - .22, 0, 1) * fbm(rng, h_, w_, 30, 5, .55, ridged=True) * .55
    gy, gx = np.gradient(cv2.GaussianBlur(relief, (0, 0), 1.6)); k = 95
    shade = (1 + k * (gx * .7 + gy * .7)) / np.sqrt(1 + (k * gx) ** 2 + (k * gy) ** 2); shade = np.clip(shade, .15, 1.7)
    def mix(a, b, t): return a + (b - a) * t[..., None]
    c = lambda *v: np.array(v, np.float32)
    g = mix(c(196, 178, 122), c(104, 134, 74), ss(m, .15, .75)); g = mix(g, c(150, 132, 104), ss(hh, .24, .42)); g = mix(g, c(232, 232, 230), ss(relief, .56, .74))
    d = mix(c(206, 176, 118), c(168, 132, 80), ss(m, .2, .9)); d = mix(d, c(158, 132, 104), ss(hh, .24, .42)); d = mix(d, c(228, 224, 216), ss(relief, .6, .78))
    crack = np.abs(fbm(rng, h_, w_, 60, 3, .5)); d *= (1 - .28 * np.exp(-(crack / .035) ** 2))[..., None]
    out = []
    dist = cv2.distanceTransform((~land).astype(np.uint8), cv2.DIST_L2, 5)
    sea = mix(c(98, 158, 164), c(20, 52, 78), 1 - np.exp(-dist / 75)); sea = mix(sea, c(13, 36, 60), ss(-h, .15, .8))
    for i, r in enumerate((16, 34, 56)): sea += (np.exp(-((dist - r - det * 8) / 1.7) ** 2) * (34 - i * 9))[..., None]
    tree = np.argwhere((m[::13, ::13] > .5) & (hh[::13, ::13] > .035) & (hh[::13, ::13] < .30) & (rng.random(m[::13, ::13].shape) < np.clip(m[::13, ::13] - .38, 0, .8)))
    jit = rng.integers(-5, 6, (len(tree), 2)); rad = rng.integers(4, 8, len(tree)); tint = rng.random(len(tree))
    clear = np.ones((h_, w_), np.uint8)
    for x, y in w['sites']: cv2.circle(clear, (int(x * S + 6), int(y * S + 6)), 50, 0, -1)
    for n, a in enumerate((g, d)):
        a = a * shade[..., None] * (1 + det * .18)[..., None]; a = np.where(land[..., None], a, sea).clip(0, 255).astype(np.uint8).copy()
        for (ty, tx), (jy, jx), r, t in zip(tree, jit, rad, tint):
            x, y = int(tx * 13 + jx), int(ty * 13 + jy)
            if not clear[min(y, h_ - 1), min(x, w_ - 1)]: continue
            cc = (62 + 22 * t, 92 + 24 * t, 50 + 14 * t) if n == 0 else (138 + 20 * t, 102 + 18 * t, 58)
            cv2.circle(a, (x + 3, y + 3), r, tuple(int(v * .5) for v in cc), -1, cv2.LINE_AA); cv2.circle(a, (x, y), r, cc, -1, cv2.LINE_AA)
            cv2.circle(a, (x - 1, y - 2), r // 2, tuple(min(255, v * 1.28) for v in cc), -1, cv2.LINE_AA)
        e = cv2.morphologyEx(land.astype(np.uint8) * 255, cv2.MORPH_GRADIENT, np.ones((3, 3), np.uint8)); e = cv2.GaussianBlur(e, (0, 0), 1)[..., None] / 255.
        a = (a * (1 - e * .65) + np.array([44, 38, 30]) * e * .65).astype(np.uint8); out.append(a)
    np.savez(f, base=out[0], dry=out[1], land=land.astype(np.uint8) * 255); return out[0], out[1], land.astype(np.uint8) * 255


# ---------- sprity ----------
def city_sprite(nat, tier, cap, seed):
    R = np.random.default_rng(seed); k = 2; im = Image.new('RGBA', (512 * k, 400 * k)); d = ImageDraw.Draw(im); col = tuple(int(v) for v in COL[nat]); out = (38, 28, 22, 255)
    def poly(p, f, o=5): d.polygon([(x * k, y * k) for x, y in p], f); d.line([(x * k, y * k) for x, y in p + p[:1]], out, o, joint='curve')
    sh = Image.new('RGBA', im.size); ImageDraw.Draw(sh).ellipse([(150 - 35 * tier) * k, 262 * k, (380 + 35 * tier) * k, (335 + 12 * tier) * k], (10, 8, 5, 80)); from PIL import ImageFilter
    im.alpha_composite(sh.filter(ImageFilter.GaussianBlur(18))); wall = (214, 200, 172); dark = (168, 152, 126)
    def house(x, y, s):
        t = R.random() * .25 + .85; rc = tuple(int(v * t) for v in col); hw, hh = 26 * s, 24 * s
        poly([(x - hw, y), (x - hw, y - hh), (x - hw + 20 * s, y - hh - 24 * s), (x - hw + 40 * s, y - hh), (x - hw + 40 * s, y)], wall, 4)
        poly([(x - hw + 40 * s, y), (x - hw + 40 * s, y - hh), (x + hw + 24 * s, y - hh), (x + hw + 24 * s, y)], dark, 4)
        poly([(x - hw + 20 * s, y - hh - 24 * s), (x + hw + 6 * s, y - hh - 24 * s), (x + hw + 28 * s, y - hh), (x - hw + 42 * s, y - hh)], rc, 4)
        d.rectangle([(x - hw + 14 * s) * k, (y - 16 * s) * k, (x - hw + 26 * s) * k, y * k], (62, 46, 34))
    def tower(x, y, wd, ht, flag=False):
        poly([(x - wd, y), (x - wd, y - ht), (x + wd, y - ht), (x + wd, y)], wall); d.rectangle([(x + wd * .25) * k, (y - ht + 3) * k, (x + wd - 2) * k, (y - 3) * k], dark)
        poly([(x - wd - 5, y - ht), (x, y - ht - wd * 2.1), (x + wd + 5, y - ht)], col)
        d.rectangle([(x - 4) * k, (y - ht * .7) * k, (x + 3) * k, (y - ht * .7 + 14) * k], (50, 38, 30))
        if flag:
            ty = y - ht - wd * 2.1; d.line([x * k, ty * k, x * k, (ty - 40) * k], out, 6); poly([(x, ty - 40), (x + 36, ty - 30), (x, ty - 18)], col, 3)
    n = [3, 6, 10, 15][tier]; pts = []
    for i in range(n * 30):
        a, r = R.random() * 6.28, R.random() ** .5; p = (256 + math.cos(a) * r * (70 + 38 * tier), 285 + math.sin(a) * r * (26 + 14 * tier))
        if all(math.hypot(p[0] - q[0], (p[1] - q[1]) * 1.7) > 46 for q in pts) and len(pts) < n: pts.append(p)
    items = [(y, 'h', x) for x, y in pts] + ([(282, 'c', 256)] if cap else [(272, 't', 262)] if tier > 1 else [])
    for y, t, x in sorted(items):
        if t == 'h': house(x, y, .78 + R.random() * .2)
        elif t == 't': tower(x, y, 20, 96)
        else:
            tower(x - 58, y, 21, 104); tower(x + 58, y, 21, 104); tower(x, y - 14, 31, 142, True)
            poly([(x - 58, y + 2), (x - 58, y - 56)] + sum([[(x - 58 + j * 16.6, y - 56 - (10 if j % 2 else 0)), (x - 58 + (j + 1) * 16.6, y - 56 - (10 if j % 2 else 0))] for j in range(7)], []) + [(x + 58, y + 2)], wall)
            d.pieslice([(x - 15) * k, (y - 34) * k, (x + 15) * k, (y + 34) * k], 180, 360, (48, 34, 26))
    return np.asarray(im.resize((512, 400), Image.LANCZOS)).astype(np.float32)


def soldier_sprite(nat):
    k = 4; im = Image.new('RGBA', (48 * k, 72 * k)); d = ImageDraw.Draw(im); c = tuple(int(v) for v in COL[nat]); o = (30, 22, 18, 255); R = lambda *b: [v * k for v in b]
    d.ellipse(R(8, 62, 40, 71), (0, 0, 0, 90)); d.line(R(37, 4, 37, 64), (92, 66, 40), 10); d.polygon(R(37, 0, 32, 11, 42, 11), (222, 226, 232))
    d.rectangle(R(17, 50, 22, 66), (58, 44, 34)); d.rectangle(R(26, 50, 31, 66), (58, 44, 34)); d.rounded_rectangle(R(13, 26, 35, 53), 20, c, o, 8)
    d.ellipse(R(15, 9, 33, 28), (226, 188, 152), o, 8); d.pieslice(R(13, 5, 35, 28), 180, 360, (176, 182, 190), o, 8)
    d.ellipse(R(5, 30, 24, 51), tuple(min(255, int(v * 1.3)) for v in c), o, 8); d.ellipse(R(12, 38, 17, 43), (232, 214, 160))
    return np.asarray(im.resize((96, 144), Image.LANCZOS)).astype(np.float32)


def ship_sprite(nat):
    k = 2; im = Image.new('RGBA', (300 * k, 280 * k)); d = ImageDraw.Draw(im); c = tuple(int(v) for v in COL[nat]); o = (34, 24, 18, 255); P = lambda p: [(x * k, y * k) for x, y in p]
    d.line(P([(150, 24), (150, 210)]), (70, 48, 32), 14); d.polygon(P([(74, 46), (226, 46), (242, 158), (150, 174), (60, 158)]), (236, 224, 196), o)
    d.polygon(P([(128, 46), (172, 46), (178, 172), (150, 174), (122, 172)]), c); d.line(P([(74, 46), (226, 46), (242, 158), (150, 174), (60, 158), (74, 46)]), o, 8)
    d.polygon(P([(30, 188), (54, 206), (246, 206), (276, 180), (250, 246), (64, 246)]), (112, 72, 42), o); d.line(P([(44, 222), (262, 222)]), (76, 48, 30), 6); d.line(P([(30, 188), (54, 206), (246, 206), (276, 180), (250, 246), (64, 246), (30, 188)]), o, 8)
    return np.asarray(im.resize((300, 280), Image.LANCZOS)).astype(np.float32)


_rs = {}
def scaled(key, spr, width):
    wd = max(4, int(round(width))); k = (key, wd)
    if k not in _rs:
        if len(_rs) > 900: _rs.clear()
        p = spr.copy(); p[..., :3] *= p[..., 3:] / 255; _rs[k] = cv2.resize(p, (wd, max(4, int(wd * spr.shape[0] / spr.shape[1]))), interpolation=cv2.INTER_AREA)
    return _rs[k]


def blit(img, s, x, y, alpha=1., flip=False):
    """x, y = ľavý horný roh (subpixel cez posun)"""
    if flip: s = s[:, ::-1]
    xi, yi = math.floor(x), math.floor(y); fx, fy = x - xi, y - yi
    s = cv2.warpAffine(s, np.float32([[1, 0, fx], [0, 1, fy]]), (s.shape[1] + 1, s.shape[0] + 1))
    h, w = s.shape[:2]; x0, y0, x1, y1 = max(0, xi), max(0, yi), min(W_, xi + w), min(H_, yi + h)
    if x0 >= x1 or y0 >= y1: return
    s = s[y0 - yi:y1 - yi, x0 - xi:x1 - xi]; r = img[y0:y1, x0:x1]; r *= 1 - s[..., 3:] * (alpha / 255); r += s[..., :3] * alpha


# ---------- text ----------
_tx = {}
WORDS = {**{n: LIGHT[i] for i, n in enumerate(H.NATIONS)}, **{n: LIGHT[i] for i, n in EP.NAMES}}
def text_img(s, fn='Garamond', size=58, color=(248, 242, 230), track=0, hi=True):
    k = (s, fn, size, color, track)
    if k in _tx: return _tx[k]
    f = font(fn, size); lines = s.split('\n'); lh = int(size * 1.22); ws = [sum(f.getlength(c) + track for c in l) if track else f.getlength(l) for l in lines]
    im = Image.new('RGBA', (int(max(ws)) + 80, lh * len(lines) + 70)); d = ImageDraw.Draw(im); sp = f.getlength(' ')
    for i, l in enumerate(lines):
        x = (im.width - ws[i]) / 2; y = 30 + i * lh
        if track:
            for c in l: d.text((x, y), c, color, font=f); x += f.getlength(c) + track
        else:
            for wd in l.split(' '):
                d.text((x, y), wd, WORDS.get(wd.strip('.,’\'s—?!:') if wd.strip('.,?!:') not in WORDS else wd.strip('.,?!:'), color) if hi else color, font=f); x += f.getlength(wd) + sp
    a = np.asarray(im).astype(np.float32); al = a[..., 3]; sh = np.clip(cv2.GaussianBlur(al, (0, 0), 9) * 1.5 + cv2.GaussianBlur(al, (0, 0), 3) * .8, 0, 235)
    out = np.zeros_like(a); af = al / 255; out[..., :3] = a[..., :3] * af[..., None] + np.array([8, 7, 8]) * (sh / 255 * (1 - af))[..., None]; out[..., 3] = np.maximum(al, al + sh * (1 - af)); _tx[k] = out; return out


def put_text(img, s, cx, y, alpha, **k):
    if alpha > .01: t = text_img(s, **k); blit(img, t, cx - t.shape[1] / 2, y, alpha)


# ---------- scéna ----------
class Scene:
    def __init__(s):
        s.w = make_world(EP.WORLD); s.log, s.fr = H.simulate(s.w, EP.SEED, True); s.base, s.dry, s.land = build_base(s.w)
        s.mip = [[a] + [cv2.resize(a, None, fx=f, fy=f, interpolation=cv2.INTER_AREA) for f in (.5, .25)] for a in (s.base, s.dry, s.land)]
        n = len(s.w['sites']); T = len(s.fr); s.R = np.zeros((n, T), np.float32); s.Pp = np.zeros((n, T), np.float32); s.own = np.full((n, T), -1); s.sg = np.zeros((n, T), np.float32); s.names = {}; s.cap = np.zeros((n, T), bool); s.Dr = np.array([f['dry'] for f in s.fr], np.float32)
        for t, f in enumerate(s.fr):
            for c in f['cities']: s.own[c[0], t], s.Pp[c[0], t], s.R[c[0], t], s.cap[c[0], t], s.sg[c[0], t], s.names[c[0]] = c[1], c[2], c[3], c[4], c[5], c[6]
        ker = np.ones(9) / 9
        for i in range(n):
            a = s.R[i].copy(); ex = a > 0
            if ex.any(): a[~ex] = 0; s.R[i] = np.maximum(np.convolve(np.pad(a, 4, 'edge'), ker, 'valid'), 0) * ex; s.Pp[i] = np.where(ex, np.convolve(np.pad(s.Pp[i], 4, 'edge'), ker, 'valid'), 0)
        s.caps = [e for e in s.log if e['k'] == 'capture']; s.spr = {('s', i): soldier_sprite(i) for i in range(6)} | {('b', i): ship_sprite(i) for i in range(6)}
        R = np.random.default_rng(5); s.cloud = np.clip(np.tile(fbm(R, 1024, 1024, 3, 6, .55), (1, 1)) * 1.5, 0, 1); s.cloud = s.mktile(s.cloud); s.glint = s.mktile(fbm(R, 1024, 1024, 24, 4, .6)); s.grain = [R.normal(0, 1.8, (H_, W_, 1)).astype(np.float32) for _ in range(6)]
        yy, xx = np.mgrid[0:H_, 0:W_]; s.vig = (1 - .5 * np.clip(np.hypot((xx - 960) / 1150, (yy - 540) / 700) - .45, 0, 1) ** 1.4)[..., None].astype(np.float32)
        s.low = ss(yy, 800, 1060)[..., None].astype(np.float32); s.esc = [e for e in s.log if e['k'] == 'escape']
        for e in s.esc:
            p = path(s.w, e['frm'], e['to']); d = s.w['D'][e['frm']]; e['p'] = p; e['c'] = np.array([d[int(b), int(a)] for a, b in p]); e['l'] = s.w['land'][p[:, 1].astype(int), p[:, 0].astype(int)]

    @staticmethod
    def mktile(a):
        n = a.shape[0]; r = np.linspace(0, 1, n, dtype=np.float32); wx = np.abs(r * 2 - 1); m = wx[None] ** 3; a = a * (1 - m) + np.roll(a, n // 2, 1) * m; m = m.T; return (a * (1 - m) + np.roll(a, n // 2, 0) * m).astype(np.float32)

    def sprite(s, nat, tier, cap, i):
        k = ('c', nat, tier, cap, i)
        if k not in s.spr: s.spr[k] = city_sprite(nat, tier, cap, i)
        return k, s.spr[k]

    def frame(s, t):
        m = min(EP.month(t), len(s.fr) - 1.001); mi = int(m); mf = m - mi; cx, cy, z = EP.camera(t); ppc = 4 * z; g = EP.grade(t)
        L = lambda a: a[:, mi] * (1 - mf) + a[:, min(mi + 1, a.shape[1] - 1)] * mf
        X = lambda x, y: ((x + .5 - cx) * ppc + 960, (y + .5 - cy) * ppc + 540)
        lv = 0 if z > 1.5 else 1; sc = S / 2 ** lv; f = ppc / sc
        M = np.float32([[f, 0, 960 - cx * ppc], [0, f, 540 - cy * ppc]])
        warp = lambda a, M=M, sz=(W_, H_): cv2.warpAffine(a, M, sz, flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
        img = warp(s.mip[0][lv]).astype(np.float32); half = np.float32([[ppc / 2, 0, 480 - (cx - .5) * ppc / 2], [0, ppc / 2, 270 - (cy - .5) * ppc / 2]])
        hw = lambda a, il=cv2.INTER_CUBIC: cv2.warpAffine(a, half, (960, 540), flags=il, borderMode=cv2.BORDER_REPLICATE)
        full = lambda a: cv2.resize(a, (W_, H_), interpolation=cv2.INTER_LINEAR)
        land = warp(s.mip[2][lv]).astype(np.float32) / 255; landh = cv2.resize(land, (960, 540), interpolation=cv2.INTER_AREA)
        # sucho
        dv = L(s.Dr.T)
        if dv.max() > .02 or EP.dryness(t) > 0:
            e = next(e for e in s.log if e['k'] == 'drought'); q = hw(np.exp(-(s.w['D'][e['site']] / e['rad']) ** 2)); q = full(np.clip(q * 1.35, 0, 1))[..., None] * EP.dryness(t) * .92
            img += (warp(s.mip[1][lv]).astype(np.float32) - img) * q
        # územia
        r = L(s.R) * 1.3; own = s.own[:, mi]; act = [i for i in range(len(own)) if own[i] >= 0]; r = np.where((s.own[:, min(mi + 1, s.own.shape[1] - 1)] >= 0) & (r > 0), r, r)
        F = np.stack([hw(s.w['D'][i]) / max(r[i], .5) for i in act]); ar = F.argmin(0); mn = F.min(0); lab = np.array([own[i] for i in act])[ar]
        for e in s.caps:  # dobyté mesto: farba sa šíri z mesta von
            dt = m - e['t']
            if 0 <= dt < 5 and e['site'] in act:
                j = act.index(e['site']); lab = np.where((ar == j) & (F[j] * r[e['site']] > (dt / 5) * 32), e['frm'], lab)
        ins = (mn < 1) & (landh > .5); lab = np.where(ins, lab, 6).astype(np.uint8)
        edge = np.zeros_like(lab); dx = lab[:, 1:] != lab[:, :-1]; dy = lab[1:] != lab[:-1]; edge[:, 1:] |= dx; edge[1:] |= dy; d = cv2.distanceTransform(1 - edge, cv2.DIST_L2, 5)
        gw = 9 + 5 * z; al = np.where(ins, .26 + .46 * np.exp(-d / gw), 0).astype(np.float32); al = np.where(ins & (d < 1.6), .95, al).astype(np.float32); ccol = np.vstack([COL, [[0, 0, 0]]])[lab].astype(np.float32); ccol[d < 1.6] *= .62
        pm = cv2.GaussianBlur(np.dstack([ccol * al[..., None], al]), (0, 0), .9); pm = full(pm); a = pm[..., 3:] * land[..., None] * EP.terr(t)
        lum = img.mean(2, keepdims=True) / 150; img += (pm[..., :3] / np.maximum(pm[..., 3:], .01) * (.45 + .6 * lum) - img) * a
        # more
        o = (t * 9) % 1024; yy = np.float32([[z * .9, 0, -cx * ppc * 1 + o], [0, z * .9, -cy * ppc]])
        def tile(a, sx, ox, oy):
            M2 = np.float32([[1 / sx, 0, ox], [0, 1 / sx, oy]]); return cv2.warpAffine(a, M2, (480, 270), flags=cv2.INTER_LINEAR | cv2.WARP_INVERSE_MAP, borderMode=cv2.BORDER_WRAP)
        k = 480 / (GW / z); gx, gy = cx * 4.2, cy * 4.2; s1 = z * .9
        gl = tile(s.glint, s1, gx * 1 + t * 5 - 240 / s1, gy - 135 / s1) * tile(s.glint, s1 * .8, gx - t * 6 + 300 - 300 / s1, gy + t * 3 - 169 / s1)
        img += full(np.clip(gl - .05, 0, .5) * 170)[..., None] * (1 - land)[..., None] * np.array([.8, 1, 1], np.float32)
        # objekty zoradené podľa y
        obj = []; p = L(s.Pp); px = (ppc / 4) ** .92
        for i in act:
            if p[i] <= 0: continue
            x, y = X(*s.w['sites'][i]); nat = own[i]; tier = int(np.digitize(p[i], [2.2, 5, 11])); cap = bool(s.cap[i, mi]) or i in EP.CASTLES; wd = (52 + 8 * math.sqrt(p[i])) * px * (1.15 if cap else 1); obj.append((y, 'city', i, x, y, nat, tier, cap, wd))
        fire = {}
        for i in act: fire[i] = .55 * min(1, s.sg[i, mi] * (1 - mf) + s.sg[i, min(mi + 1, 1199)] * mf) * (1 if s.sg[i, mi] > 0 else 0)
        for e in s.caps:
            if 0 <= m - e['t'] < 9: fire[e['site']] = max(fire.get(e['site'], 0), 1 - (m - e['t']) / 9)
        f0, f1 = s.fr[mi]['armies'], {a[0]: a for a in s.fr[min(mi + 1, 1199)]['armies']}; sh = 12 * (ppc / 4) ** .8
        for A in f0:
            B = f1.get(A[0], A); ax, ay = A[3] * (1 - mf) + B[3] * mf, A[4] * (1 - mf) + B[4] * mf; C = f1.get(A[0]); prev = next((q for q in s.fr[max(0, mi - 3)]['armies'] if q[0] == A[0]), A); vx = B[3] - prev[3]
            x, y = X(ax, ay); near = any(np.hypot(*(s.w['sites'][i] - np.array([ax, ay]))) < 4.5 for i in act) and A[5] in ('idle', 'march') and ppc > 12; y += 13 * px * near; x += 13 * px * near; obj.append((y + 4, 'army', A, x, y, vx, 1 if C or A[5] != 'battle' else 1 - mf, A[2] * (1 - mf) + (C[2] if C else 0) * mf))
        for e in s.esc:
            if e['t'] <= m < e['t'] + e['dur'] + 1.5:
                q = min(1, (m - e['t']) / e['dur']) * e['c'][-1]; ix = np.interp(q, e['c'], np.arange(len(e['c']))); pos = [np.interp(min(ix, len(e['c']) - 7), np.arange(len(e['c'])), e['p'][:, j]) if True else 0 for j in (0, 1)]; x, y = X(*pos); u = max(0, 1 - (m - e['t']) / 5); x -= 32 * px * u; y += 11 * px * u; obj.append((y + 30 * u, 'exile', e, x, y, ix))
        for ob in sorted(obj, key=lambda o: o[0]):
            if not (-300 < ob[3] < 2220 and -300 < ob[4] < 1400): continue
            if ob[1] == 'city':
                _, _, i, x, y, nat, tier, cap, wd = ob; k, sp = s.sprite(nat, tier, cap, i); q = scaled(k, sp, wd); blit(img, q, x - q.shape[1] / 2, y - q.shape[0] * .72)
                if fire.get(i, 0) > .02: s.fire(img, x, y - wd * .1, wd, fire[i], t, i)
            elif ob[1] == 'army': s.army(img, t, sh, *ob[2:])
            else: s.exile(img, t, z, *ob[2:])
        # oblaky
        ca = .5 * ss(-z, -2.6, -1.1) + .1; s2 = z * 1.5
        cl = tile(s.cloud, s2, gx * .7 + t * 4 - 240 / s2, gy * .7 - 135 / s2); cs = tile(s.cloud, s2, gx * .7 + t * 4 - 240 / s2 + 26, gy * .7 - 135 / s2 + 34)
        img *= 1 - full(np.clip(cs - .25, 0, 1))[..., None] * ca * .7; cl = full(np.clip(cl - .25, 0, 1))[..., None] * ca; img += (np.array([240, 238, 232], np.float32) - img) * np.clip(cl, 0, .8)
        # popisky
        la = EP.labels(t)
        for i in act:
            if la[1] > .01 and p[i] > 0:
                x, y = X(*s.w['sites'][i])
                if 0 < x < W_ and 0 < y < H_ - 260 and not (x < 440 and y < 130): put_text(img, s.names[i], x, y + 11 * px - 18, la[1], size=int(24 + 3 * z), fn='GaramondI', hi=False)
        if la[0] > .01:
            for nat in range(6):
                q = [i for i in act if own[i] == nat]
                if q: x, y = X(*s.w['sites'][max(q, key=lambda i: p[i])]); put_text(img, H.NATIONS[nat].upper(), np.clip(x, 200, 1720), max(y - 112 - 12 * z, -14), la[0], fn='Cinzel', size=34, color=tuple(LIGHT[nat]), track=7)
        # farebná nálada, vinetácia
        img *= np.array(g[:3], np.float32); img = (img - 110) * g[3] + 110 if g[3] != 1 else img; img *= s.vig
        cap = EP.caption(t); img *= 1 - s.low * .72 * EP.capshade(t)
        EP.overlay(s, img, t, m, put_text, ss)
        for (txt, a, y, kw) in cap: put_text(img, txt, 960, y, a, **kw)
        img += s.grain[int(t * FPS) % 6]; img *= EP.fade(t)
        return np.clip(img, 0, 255).astype(np.uint8)

    def fire(s, img, x, y, wd, a, t, seed):
        a, x, y, wd = float(a), float(x), float(y), float(wd); r = np.random.default_rng(seed); n = int(26 * a) + 6; pad = int(wd * 1.9); x0, y0, x1, y1 = [int(v) for v in (max(0, x - pad), max(0, y - pad * 1.6), min(W_, x + pad), min(H_, y + pad * .6))]
        if x1 - x0 < 8 or y1 - y0 < 8: return
        sm = np.zeros((y1 - y0, x1 - x0), np.float32); fl = np.zeros((y1 - y0, x1 - x0, 3), np.float32)
        for i in range(n):
            ox, oy, sp, ph = (r.random() - .5) * .75, (r.random() - .5) * .3, .28 + r.random() * .25, r.random()
            u = (t * sp + ph) % 1; q = (int(x - x0 + (ox + u * .38) * wd), int(y - y0 + (oy - u * 1.25) * wd)); k = np.zeros_like(sm) if False else None
            tmp = (1 - u) * min(1, u * 5) * .42 * a; rr = max(2, int(wd * (.07 + u * .17))); ya, yb, xa, xb = max(0, q[1] - rr), min(sm.shape[0], q[1] + rr + 1), max(0, q[0] - rr), min(sm.shape[1], q[0] + rr + 1)
            if ya < yb and xa < xb: Y, X_ = np.ogrid[ya - q[1]:yb - q[1], xa - q[0]:xb - q[0]]; b = np.clip(1 - (Y * Y + X_ * X_) / rr ** 2, 0, 1); sm[ya:yb, xa:xb] = 1 - (1 - sm[ya:yb, xa:xb]) * (1 - b * tmp)
            u = (t * sp * 3.2 + ph) % 1; q = (int(x - x0 + (ox + math.sin(t * 3 + i) * .02) * wd), int(y - y0 + (oy - u * .3) * wd)); cv2.circle(fl, q, max(1, int(wd * .055 * (1 - u))), (255 * a, (200 - 130 * u) * a, 50 * a * (1 - u)), -1)
            u = (t * sp * 1.5 + ph * 3) % 1; cv2.circle(fl, (int(x - x0 + (ox * 1.3 + u * .5 + math.sin(t * 2 + i) * .05) * wd), int(y - y0 - u * 1.3 * wd)), max(1, int(wd * .006)), (255, 170, 70), -1)
        R = img[y0:y1, x0:x1]; R += (np.array([46, 40, 38], np.float32) - R) * sm[..., None]; sg = max(1, wd * .018); R += cv2.GaussianBlur(fl, (0, 0), sg) * .95 + cv2.resize(cv2.GaussianBlur(cv2.resize(fl, None, fx=.25, fy=.25, interpolation=cv2.INTER_AREA), (0, 0), max(1, wd * .03)), (x1 - x0, y1 - y0)) * (.75 + .12 * math.sin(t * 17 + seed))

    def army(s, img, t, sh, A, x, y, vx, alpha, size):
        uid, nat, _, _, _, st = A; n = int(np.clip(size * 9, 4, 48)); r = np.random.default_rng(uid); flip = vx < 0; sp = scaled(('s', nat), s.spr['s', nat], sh * .667); pts = []
        cols = max(3, int(math.ceil(math.sqrt(n * 2.1))))
        side = -1 if nat == 0 else 1
        for i in range(n):
            a, b = i % cols, i // cols; jx, jy, ph = r.random() - .5, r.random() - .5, r.random() * 6.28; ox, oy = (a - cols / 2 + .5 * (b % 2)) * .62 + jx * .2, (b - n / cols / 2) * .5 + jy * .12; bob = 0
            if st == 'siege': an = 3.5 + (i / n) * 5.6; rr = 4.2 + (i % 3) * .55; ox, oy = math.cos(an) * rr * 1.15, abs(math.sin(an)) * rr * .55 * (1 if math.sin(an) < 0 else 1) + .6; bob = -abs(math.sin(t * 5 + ph)) * .1
            elif st == 'battle': ox = side * (abs(ox) * .55 - .2 + .35 * math.sin(t * 4 + ph)); oy = oy * 1.35 + jy * .7; ox += jx * 1.1; bob = -abs(math.sin(t * 9 + ph)) * .22
            elif st == 'march': bob = -abs(math.sin(t * 8 + ph)) * .13
            pts.append((oy, ox, bob))
        if st != 'siege': fl = s.flag(nat, t, sh); blit(img, fl, x - fl.shape[1] * .2, y - fl.shape[0] - sh * .5 + 0, alpha)
        for oy, ox, bob in sorted(pts):
            fx = {'siege': ox > 0, 'battle': side > 0}.get(st, flip); blit(img, sp, x + ox * sh - sp.shape[1] / 2, y + (oy + bob) * sh - sp.shape[0] * .9, alpha, fx)
        if st == 'siege': # šípy
            for i in range(12):
                u = (t * 1.1 + i * .083 * 1.7) % 1; a0 = 3.5 + (i * .618 % 1) * 5.6; x0, y0 = x + math.cos(a0) * 4.6 * sh, y + abs(math.sin(a0)) * 2.4 * sh; f = lambda u: (x0 + (x - x0) * u, y0 + (y - sh * 1.2 - y0) * u - math.sin(u * math.pi) * 2.2 * sh); p, q = f(u), f(min(1, u + .05)); cv2.line(img, (int(p[0]), int(p[1])), (int(q[0]), int(q[1])), (255, 214, 130), 2, cv2.LINE_AA)
        if st == 'battle':
            for i in range(5):
                u = (t * 2.3 + i * .2) % 1; rr = np.random.default_rng(int(t * 2.3 + i * .2) * 7 + i); px_, py = x - side * sh * (.5 + rr.random()), y + (rr.random() - .5) * 2.5 * sh - sh * .5
                if u < .35: L_ = sh * .5 * (1 - u); cv2.line(img, (int(px_ - L_), int(py)), (int(px_ + L_), int(py)), (255, 246, 210), 2, cv2.LINE_AA); cv2.line(img, (int(px_), int(py - L_)), (int(px_), int(py + L_)), (255, 246, 210), 2, cv2.LINE_AA)

    def flag(s, nat, t, sh):
        h = int(sh * 2.5); w = int(h * .8); im = np.zeros((h * 2, w * 2, 4), np.float32); cv2.line(im, (w // 3, 2), (w // 3, h * 2), (52, 36, 26, 255), max(2, h // 18), cv2.LINE_AA); n = 12; x0 = w // 3
        top = [(x0 + i * w * 1.3 / n, 5 + math.sin(t * 6 - i * .55) * h * .05 * i / n) for i in range(n + 1)]; P = np.array(top + [(a, b + h * .85) for a, b in top[::-1]], np.int32); c = COL[nat]
        cv2.fillPoly(im, [P], (*c.tolist(), 255), cv2.LINE_AA); cv2.polylines(im, [P], True, (30, 22, 18, 255), max(1, h // 30), cv2.LINE_AA); q = top[n // 2]; cv2.circle(im, (int(q[0]), int(q[1] + h * .42)), int(h * .18), (240, 220, 160, 255), -1, cv2.LINE_AA)
        im[..., :3] *= im[..., 3:] / 255; return cv2.resize(im, (w, h), interpolation=cv2.INTER_AREA)

    def exile(s, img, t, z, e, x, y, ix):
        on = e['l'][int(min(ix, len(e['l']) - 7))]; d = e['p'][min(int(ix) + 6, len(e['p']) - 1)] - e['p'][max(0, int(ix) - 6)]; nat = e['nat']
        cv2.circle(img, (int(x), int(y)), int(26 * z ** .5), tuple(LIGHT[nat]), 2, cv2.LINE_AA) if z < 2.5 else None
        if on:
            sh = 13 * z ** .78; sp = scaled(('s', nat), s.spr['s', nat], sh * .667)
            for i, (a, b) in enumerate([(-.55, -.15), (0, 0), (.55, -.1)]): blit(img, sp, x + a * sh - sp.shape[1] / 2, y + b * sh - sp.shape[0] * .9 - abs(math.sin(t * 7 + i)) * sh * .12, 1, d[0] < 0)
        else:
            wd = 30 * z ** .8; sp = scaled(('b', nat), s.spr['b', nat], wd); a = math.sin(t * 2.1) * .05; dr = -np.sign(d[0]) or 1
            for i in range(9): u = ((i / 9 + t * .22) % 1); cv2.ellipse(img, (int(x + dr * wd * (.35 + u * 1.3)), int(y + wd * .02)), (int(wd * (.1 + u * .22)), int(wd * (.02 + u * .05))), 0, 0, 360, tuple(float(v) for v in np.array([176, 212, 216]) * (1 - u * .35)), 1, cv2.LINE_AA)
            h, w = sp.shape[:2]; M = cv2.getRotationMatrix2D((w / 2, h * .8), math.degrees(a), 1); blit(img, cv2.warpAffine(sp, M, (w, h)), x - w / 2, y - h * .82 + math.sin(t * 1.7) * wd * .025, 1, d[0] < 0)
        if EP.warp(t) > 10: put_text(img, e['name'], x, y - (34 if on else 42) * z ** .8 - 62, 1, size=40, fn='GaramondI')


def worker(a):
    i, f0, f1, out = a; s = Scene(); p = subprocess.Popen(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{W_}x{H_}', '-r', str(FPS), '-i', '-', '-c:v', 'libx264', '-preset', 'medium', '-crf', '20', '-threads', '1', '-pix_fmt', 'yuv420p', out], stdin=subprocess.PIPE)
    for f in range(f0, f1): p.stdin.write(s.frame(f / FPS).tobytes())
    p.stdin.close(); assert p.wait() == 0; return out


if __name__ == '__main__':
    if sys.argv[1] == 'still':
        import time; s = Scene(); ts = [float(v) for v in sys.argv[3:]]; q = time.time(); im = [s.frame(t) for t in ts]; print('s/snímka', (time.time() - q) / len(ts))
        if len(im) > 1: im = [cv2.resize(i, (960, 540), interpolation=cv2.INTER_AREA) for i in im]; im += [im[-1] * 0] * (len(im) % 2); im = [np.vstack([np.hstack(im[i:i + 2]) for i in range(0, len(im), 2)])]
        cv2.imwrite(sys.argv[2], im[0][..., ::-1])
    else:
        from multiprocessing import Pool
        k = 4; n = int(EP.LENGTH * FPS); Scene(); c = np.linspace(0, n, 25).astype(int); jobs = [(i, c[i], c[i + 1], f'{CACHE}/part{i:02d}.mp4') for i in range(24)]
        with Pool(k) as P: parts = P.map(worker, jobs, chunksize=1)
        open(f'{CACHE}/l.txt', 'w').write(''.join(f"file '{p}'\n" for p in parts)); subprocess.check_call(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'concat', '-safe', '0', '-i', f'{CACHE}/l.txt', '-c', 'copy', sys.argv[2]])
