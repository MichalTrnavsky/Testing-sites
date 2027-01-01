"""Generátor sveta: výšková mapa, vlhkosť, miesta pre mestá, cestné vzdialenosti."""
import numpy as np, cv2, sys, os
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import dijkstra

GW, GH = 480, 270
SEA = 0.0


def fbm(rng, h, w, base=3, octaves=6, gain=0.5, ridged=False):
    out = np.zeros((h, w), np.float32); amp = 1.0; tot = 0
    for o in range(octaves):
        n = base * 2 ** o
        gh, gw = n + 3, int(n * w / h) + 3
        g = rng.standard_normal((gh, gw)).astype(np.float32)
        # hladká (bikubická) interpolácia mriežky šumu
        ys = np.linspace(1, gh - 2, h, dtype=np.float32); xs = np.linspace(1, gw - 2, w, dtype=np.float32)
        mx, my = np.meshgrid(xs, ys)
        layer = cv2.remap(g, mx, my, cv2.INTER_CUBIC, borderMode=cv2.BORDER_REFLECT)
        if ridged: layer = 1 - np.abs(layer) * 1.4
        out += amp * layer; tot += amp; amp *= gain
    return out / tot


def make_world(seed, n_sites=40):
    rng = np.random.default_rng(seed)
    y, x = np.mgrid[0:GH, 0:GW].astype(np.float32)
    nx, ny = x / GW * 2 - 1, y / GH * 2 - 1
    edge = np.maximum(np.abs(nx) ** 3.2, np.abs(ny) ** 3.2)
    cont = fbm(rng, GH, GW, 2, 6, 0.52)
    ridge = fbm(rng, GH, GW, 3, 5, 0.5, ridged=True)
    mask = cv2.GaussianBlur(np.clip(fbm(rng, GH, GW, 2, 3) * 2 + .3, 0, 1), (0, 0), 5)
    h = cont * 1.5 + 0.22 - edge * 1.5
    h = np.where(h > 0, h * .55 + np.clip(ridge - .18, 0, 1) * mask * 1.5 * np.clip(h * 5, 0, 1), h)
    moist = fbm(rng, GH, GW, 3, 5) * 1.2 + .5
    land = h > SEA
    grad = np.hypot(*np.gradient(cv2.GaussianBlur(h, (0, 0), 1.0))) * 30
    cost = np.where(land, 1 + np.clip(h - .25, 0, 1) * 9 + grad * .8, 2.2)
    shore = land ^ (cv2.erode(land.astype(np.uint8), np.ones((3, 3))) > 0)
    cost = cost + shore * .6
    # graf 8-susednosti
    idx = np.arange(GH * GW).reshape(GH, GW); I, J, V = [], [], []
    for dy, dx, l in [(0, 1, 1), (1, 0, 1), (1, 1, 1.4142), (1, -1, 1.4142)]:
        a = idx[:GH - dy, max(0, -dx):GW - max(0, dx)]; b = idx[dy:, max(0, dx):GW + min(0, dx)]
        c = (cost.ravel()[a] + cost.ravel()[b]) / 2 * l
        I += [a.ravel(), b.ravel()]; J += [b.ravel(), a.ravel()]; V += [c.ravel()] * 2
    G = coo_matrix((np.concatenate(V), (np.concatenate(I), np.concatenate(J))), shape=(GH * GW,) * 2).tocsr()
    # miesta pre mestá: úrodné, nízke, pri pobreží
    dsea = cv2.distanceTransform(land.astype(np.uint8), cv2.DIST_L2, 5)
    fert = np.clip(1.15 - np.abs(moist - .6) - np.clip(h - .2, 0, 1) * 3, .15, 1) * land
    score = fert + .35 * np.exp(-((dsea - 4) / 4) ** 2) + rng.random((GH, GW)) * .25
    score[(dsea < 2.5) | (h > .42)] = -1
    score[:16] = score[-26:] = -1; score[:, :16] = score[:, -16:] = -1
    sites = []
    s = score.copy()
    while len(sites) < n_sites and s.max() > .3:
        p = np.unravel_index(s.argmax(), s.shape); sites.append((p[1], p[0]))
        cv2.circle(s, (int(p[1]), int(p[0])), 25, -1, -1)
    src = [idx[y, x] for x, y in sites]
    D, P = dijkstra(G, indices=src, return_predecessors=True)
    _, comp = cv2.connectedComponents(land.astype(np.uint8), connectivity=8)
    return dict(seed=seed, h=h, moist=moist, land=land, fert=fert, sites=np.array(sites),
                D=D.reshape(-1, GH, GW).astype(np.float32), P=P.astype(np.int32),
                isle=np.array([comp[y, x] for x, y in sites]),
                sfert=np.array([cv2.GaussianBlur(fert.astype(np.float32), (0, 0), 6)[y, x] for x, y in sites]))


def path(w, a, b):
    """Cesta z miesta a do miesta b ako pole bodov (x, y) + kumulatívna cena."""
    x, y = w['sites'][b]; k = y * GW + x; out = []
    while k >= 0: out.append((k % GW, k // GW)); k = w['P'][a][k]
    pts = np.array(out[::-1], np.float32)
    return pts


if __name__ == '__main__':
    tiles = []
    for s in range(int(sys.argv[1]), int(sys.argv[1]) + 12):
        w = make_world(s)
        h = w['h']; img = np.where(w['land'][..., None], np.dstack([60 + 0 * h, 140 - h * 60, 90 + h * 220]), np.dstack([120 + h * 60, 80 + h * 50, 30 + h * 20])).clip(0, 255).astype(np.uint8).copy()
        for i, (x, y) in enumerate(w['sites']): cv2.circle(img, (int(x), int(y)), 3, (255, 255, 255), -1)
        cv2.putText(img, f"{s} n={len(w['sites'])} isles={len(set(w['isle']))}", (8, 20), 0, .5, (255, 255, 255), 1); tiles.append(img)
    cv2.imwrite(sys.argv[2], np.vstack([np.hstack(tiles[i:i + 4]) for i in (0, 4, 8)]))
