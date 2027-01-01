"""Simulácia dejín po mesiacoch. Nič nie je naskriptované: udalosti vznikajú z pravidiel a náhody."""
import numpy as np, math, pickle, sys, os
from world import make_world, path

NATIONS = ['Varni', 'Oressa', 'Kelmar', 'Thuun', 'Isolde', 'Dravos']
CAPS = ['Varnholt', 'Oressium', 'Kelmouth', 'Thuunar', 'Isenmark', 'Dravengard']
SYL = dict(
    a=['Bel', 'Cor', 'Dun', 'Esk', 'Fal', 'Gar', 'Hal', 'Jor', 'Lan', 'Mor', 'Nor', 'Ost', 'Pel', 'Rav', 'Sel', 'Tor', 'Ulm', 'Vel', 'Wen', 'Yar'],
    b=['wick', 'mar', 'haven', 'stead', 'ford', 'gate', 'moor', 'fell', 'watch', 'holm'])
MALE = ['Aldric', 'Bram', 'Cedric', 'Doran', 'Edmar', 'Falk', 'Goran', 'Hadric', 'Ivar', 'Joren', 'Kael', 'Leoric', 'Magnus', 'Osric', 'Roderic', 'Stellan', 'Theron', 'Ulric', 'Viggo', 'Wolfram']
FEM = ['Aveline', 'Brenna', 'Carys', 'Dagny', 'Elara', 'Freya', 'Gisela', 'Helga', 'Isaura', 'Johanna', 'Kaya', 'Liora', 'Mirela', 'Nerys', 'Oda', 'Rhea', 'Signe', 'Thora', 'Una', 'Ysolt']
YEARS = 100


class City:
    __slots__ = 'site name owner pop r cap founded siege'.split()


class Army:
    __slots__ = 'nat size home pts cum pos goal state loc busy foe skill uid'.split()


def simulate(w, seed, rec=False):
    R = np.random.default_rng(seed); rnd = R.random
    S, D = w['sites'], w['D']
    n = len(S); CC = np.array([[D[i][S[j][1], S[j][0]] for j in range(n)] for i in range(n)])
    main = np.bincount(w['isle']).argmax(); mainl = [i for i in range(n) if w['isle'][i] == main]
    names = [a + b for a in SYL['a'] for b in SYL['b']]; R.shuffle(names)
    used = {'M': list(R.permutation(MALE)), 'F': list(R.permutation(FEM))}

    def person(t, age):
        sx = 'M' if rnd() < .5 else 'F'
        if not used[sx]: used[sx] = list(R.permutation(MALE if sx == 'M' else FEM))
        return dict(name=str(used[sx].pop()), sex=sx, born=t - age * 12, amb=rnd(), skill=.75 + rnd() * .55)
    cities = {}; log = []; frames = []; uid = [0]

    def ev(t, k, **a): log.append(dict(t=t, k=k, **a))

    def add(site, owner, pop, t, name=None):
        c = City(); c.site = site; c.owner = owner; c.pop = pop; c.r = 2.; c.cap = False; c.founded = t; c.siege = 0
        c.name = name or str(names.pop()); cities[site] = c; return c
    # štart: 6 národov, každý jedno mesto, ďaleko od seba
    st = [int(R.choice(mainl))]
    while len(st) < 6: st.append(max(mainl, key=lambda i: min(CC[i][j] for j in st) + rnd() * 25))
    N = []
    for i, s in enumerate(st):
        c = add(s, i, 3 + rnd() * 6, 0, CAPS[i]); c.cap = True; c.r = 10
        N.append(dict(alive=True, ruler=person(0, 25 + rnd() * 20), heir=person(0, 3 + rnd() * 15), rest=0, exile=None, rout=0, pow=0))
    rel = R.random((6, 6)) * .6 - .3; rel = (rel + rel.T) / 2
    war, ally = {}, set(); armies = []; dry = np.zeros(n); dryt = 0

    def capital(i): return next((c for c in cities.values() if c.owner == i and c.cap), None)
    def own(i): return [c for c in cities.values() if c.owner == i]
    def key(a, b): return (min(a, b), max(a, b))
    def enemies(i): return [b if a == i else a for a, b in war if i in (a, b)]
    def neigh(a, b): return min((CC[x.site][y.site] for x in own(a) for y in own(b)), default=999)

    def dead(i, t, by):
        N[i]['alive'] = False; ev(t, 'nation_dies', nat=i, by=by)
        for k in [k for k in war if i in k]: del war[k]
        for k in [k for k in ally if i in k]: ally.discard(k)
        armies[:] = [a for a in armies if a.nat != i]

    def send(a, goal):
        if a.loc == goal: a.pts = None; a.goal = goal; return
        a.pts = path(w, a.loc, goal); d = D[a.loc]
        a.cum = np.array([d[int(p[1]), int(p[0])] for p in a.pts]); a.pos = 0.; a.goal = goal; a.state = 'march'

    def xy(a):
        if a.pts is None: return S[a.loc].astype(float)
        return np.array([np.interp(a.pos, a.cum, a.pts[:, 0]), np.interp(a.pos, a.cum, a.pts[:, 1])])

    def declare(t, a, b, why):
        war[key(a, b)] = dict(t=t, by=a, loss={a: 0, b: 0}); ally.discard(key(a, b)); rel[a][b] = rel[b][a] = -1
        ev(t, 'war', a=a, b=b, why=why)
        for c in range(6):
            if c in (a, b) or not N[c]['alive']: continue
            for x, y in ((a, b), (b, a)):
                if key(c, x) in ally and key(c, y) not in war and rnd() < .75 and neigh(c, y) < 90:
                    war[key(c, y)] = dict(t=t, by=c, loss={c: 0, y: 0}); ally.discard(key(c, y)); rel[c][y] = rel[y][c] = -1
                    ev(t, 'join', nat=c, side=x, foe=y); break

    for t in range(YEARS * 12):
        yr = t / 12
        # sucho
        if dryt > 0:
            dryt -= 1
            if dryt == 0: dry[:] = 0; ev(t, 'rain')
        elif t > 60 and rnd() < 1 / 260:
            c0 = int(R.choice([c.site for c in cities.values()])); rad = 35 + rnd() * 30
            dry = np.exp(-(CC[c0] / rad) ** 2) * .85; dryt = int(30 + rnd() * 40)
            ev(t, 'drought', site=c0, rad=float(rad), months=dryt, hit=[c.owner for c in cities.values() if dry[c.site] > .4])
        for c in list(cities.values()):
            K = (26 if c.cap else 13) * w['sfert'][c.site] * (1 - dry[c.site]) + .5
            c.pop += c.pop * (.0038 if c.pop < K else .012) * (1 - c.pop / K); c.pop = max(c.pop, .3)
            tr = 9 + 4.2 * math.sqrt(c.pop); c.r += (tr - c.r) * .05
        for i in range(6):
            M = N[i]
            if not M['alive']: M['pow'] = 0; continue
            cs = own(i); M['pow'] = sum(c.pop for c in cs); M['rest'] = max(0, M['rest'] - 1)
            # nové mesto
            big = [c for c in cs if c.pop > 5]
            if big and rnd() < .011 and len(cities) < n:
                c = big[int(rnd() * len(big))]
                free = [s for s in range(n) if s not in cities and CC[c.site][s] < 52]
                if free:
                    s = min(free, key=lambda s: CC[c.site][s] - 25 * w['sfert'][s] + 30 * dry[s]); c.pop -= 1.2
                    q = add(s, i, 1.2, t); ev(t, 'found', nat=i, site=s, name=q.name)
            # vládca
            ru, he = M['ruler'], M['heir']; age = (t - ru['born']) / 12
            if he is None and age < 60 and rnd() < .02: M['heir'] = person(t, 0)
            if rnd() < .0004 * math.exp(max(0, age - 35) / 11):
                ev(t, 'ruler_dies', nat=i, name=ru['name'], sex=ru['sex'], age=int(age), heir=he and he['name'], hsex=he and he['sex'], hage=he and int((t - he['born']) / 12))
                M['ruler'] = he or person(t, 30); M['heir'] = None
                for j in range(6): rel[i][j] = rel[j][i] = rel[i][j] * .5
        alive = [i for i in range(6) if N[i]['alive']]
        top = max(alive, key=lambda i: N[i]['pow'])
        if t % 12 == 0:
            for a in alive:
                for b in alive:
                    if a >= b: continue
                    d = neigh(a, b); k = (a, b)
                    dr = R.normal(0, .07) - (.05 if d < 45 else 0)
                    if top not in k and N[top]['pow'] > 1.25 * max(N[a]['pow'], N[b]['pow']): dr += .09
                    rel[a][b] = np.clip(rel[a][b] + dr, -1, 1); rel[b][a] = rel[a][b]
                    if k not in war and k not in ally and rel[a][b] > .35 and d < 110: ally.add(k); ev(t, 'ally', a=a, b=b)
                    if k in ally and rel[a][b] < -.1: ally.discard(k); ev(t, 'ally_end', a=a, b=b)
                    if k not in war and k not in ally and yr > 12 and d < 60 and not N[a]['rest'] and not N[b]['rest']:
                        for x, y in ((a, b), (b, a)):
                            hunger = max([dry[c.site] for c in own(x)] + [0]) * .5
                            p = (.04 + .12 * N[x]['ruler']['amb'] + hunger) * np.clip(N[x]['pow'] / max(N[y]['pow'], 1), .35, 1.8) * (rel[a][b] < .1)
                            if rnd() < p and k not in war: declare(t, x, y, 'hunger' if hunger > .2 else 'ambition')
        # zrada
        for (a, b), W in list(war.items()):
            for x, y in ((a, b), (b, a)):
                for z in enemies(y):
                    if z == x or (key(x, z) in war): continue
                    # x a z bojujú spolu proti y; x môže prebehnúť
                    if t - W['t'] > 10 and rnd() < .006 * N[x]['ruler']['amb'] * (N[y]['pow'] > N[x]['pow'] or N[z]['pow'] > 1.3 * N[x]['pow']) and key(x, y) in war and neigh(x, z) < 70:
                        del war[key(x, y)]; ally.discard(key(x, z)); ev(t, 'betrayal', nat=x, victim=z, new=y)
                        rel[x][y] = rel[y][x] = .6; ally.add(key(x, y)); rel[x][z] = rel[z][x] = -1
                        war[key(x, z)] = dict(t=t, by=x, loss={x: 0, z: 0}); break
        # armády
        for i in alive:
            if enemies(i) and not any(a.nat == i for a in armies) and N[i]['rout'] <= t and own(i):
                c = capital(i) or max(own(i), key=lambda c: c.pop)
                a = Army(); a.nat = i; a.size = N[i]['pow'] * .16 * (1 - .3 * dry[c.site]); a.loc = c.site; a.home = c.site; a.pts = None; a.goal = None
                a.state = 'idle'; a.busy = 0; a.foe = None; a.skill = N[i]['ruler']['skill']; a.pos = 0; a.cum = None; uid[0] += 1; a.uid = uid[0]; armies.append(a)
        for a in list(armies):
            if a not in armies: continue
            en = enemies(a.nat)
            if not en: armies.remove(a); continue
            if a.state == 'battle': continue
            if a.pts is not None:
                a.pos += 5.5
                if a.pos >= a.cum[-1]: a.loc = a.goal; a.pts = None; a.state = 'idle'
            if a.pts is None:
                c = cities.get(a.loc)
                if c and c.owner in en:
                    a.state = 'siege'; df = .5 + c.pop * (.09 if c.cap else .07); c.siege += a.size / df * .075
                    c.pop *= .985; a.size *= .994
                    if c.siege >= 1:
                        old = c.owner; was = c.cap; c.owner = a.nat; c.siege = 0; c.r *= .35; c.pop *= .7; c.cap = False; a.state = 'idle'
                        k = key(a.nat, old); war[k]['loss'][old] += 1
                        ev(t, 'capture', nat=a.nat, frm=old, site=c.site, name=c.name, capital=was, pop=c.pop)
                        rest = own(old)
                        if was:
                            M = N[old]; ru, he = M['ruler'], M['heir']; died = rnd() < .65; esc = he is not None and rnd() < .7
                            if died and esc:
                                free = [s for s in range(n) if s not in cities and CC[c.site][s] > 60 and w['isle'][s] != main]
                                if free:
                                    s = min(free, key=lambda s: CC[c.site][s]); ev(t, 'king_falls', nat=old, name=ru['name'], sex=ru['sex'], site=c.site)
                                    M['ruler'] = he; M['heir'] = None; ln = len(path(w, c.site, s))
                                    dur = max(3, int(CC[c.site][s] / 12)); ev(t, 'escape', nat=old, name=he['name'], sex=he['sex'], age=int((t - he['born']) / 12), frm=c.site, to=s, dur=dur)
                                    M['exile'] = (t + dur, s, he['name'])
                                else: ev(t, 'king_falls', nat=old, name=ru['name'], sex=ru['sex'], site=c.site); M['ruler'] = he; M['heir'] = None
                            elif died:
                                ev(t, 'king_falls', nat=old, name=ru['name'], sex=ru['sex'], site=c.site); M['ruler'] = he if esc else person(t, 30); M['heir'] = None
                            if rest: q = max(rest, key=lambda c: c.pop); q.cap = True; ev(t, 'new_capital', nat=old, site=q.site, name=q.name)
                        if not rest and not N[old]['exile']: dead(old, t, a.nat)
                        continue
                else:
                    c and setattr(c, 'siege', max(0, c.siege - .05))
                    # cieľ: brániť obliehané mesto, inak najbližšie nepriateľské
                    th = [c for c in own(a.nat) if c.siege > .1 and any(b.nat in en and b.loc == c.site and b.state == 'siege' and b.size < a.size * 1.5 for b in armies)]
                    tg = th or [c for e in en for c in own(e)]
                    if tg: send(a, min(tg, key=lambda c: CC[a.loc][c.site] - (12 if c.cap else 0)).site)
        # stretnutia
        for a in armies:
            for b in armies:
                if a.uid < b.uid and key(a.nat, b.nat) in war and a.state != 'battle' and b.state != 'battle' and np.hypot(*(xy(a) - xy(b))) < 9:
                    a.state, b.state = 'battle', 'battle'; a.foe, b.foe = b.uid, a.uid; a.busy = b.busy = 0
                    ev(t, 'battle', a=a.nat, b=b.nat, sa=a.size, sb=b.size, xy=((xy(a) + xy(b)) / 2).tolist())
        for a in list(armies):
            if a.state != 'battle': continue
            b = next((b for b in armies if b.uid == a.foe), None)
            if b is None: a.state = 'idle' if a.pts is None else 'march'; continue
            if a.uid > b.uid: continue
            a.busy += 1; fa, fb = a.size * a.skill * (.7 + .6 * rnd()), b.size * b.skill * (.7 + .6 * rnd())
            a.size -= min(fb * .11, a.size * .6); b.size -= min(fa * .11, b.size * .6)
            if a.busy >= 4:
                W, L = (a, b) if a.size * a.skill > b.size * b.skill else (b, a); armies.remove(L); N[L.nat]['rout'] = t + 16
                W.state = 'march' if W.pts is not None else 'idle'
                ev(t, 'victory', nat=W.nat, over=L.nat, left=W.size, xy=((xy(W) + xy(L)) / 2).tolist())
        # exil
        for i in alive:
            X = N[i]['exile']
            if X and t >= X[0]:
                N[i]['exile'] = None
                if X[1] not in cities:
                    for c in own(i): c.cap = False
                    q = add(X[1], i, 1.6, t); q.cap = True; N[i]['rest'] = 180; ev(t, 'exile_lands', nat=i, site=X[1], name=q.name, who=X[2])
                else:
                    ev(t, 'exile_meets', nat=i, site=X[1], host=cities[X[1]].owner, name=cities[X[1]].name, who=X[2])
                    if not own(i): dead(i, t, -1)
        # mier
        for k, W in list(war.items()):
            a, b = k
            if k in war and (rnd() < .004 * max(0, t - W['t'] - 30) / 12 or neigh(a, b) > 150):
                del war[k]; N[a]['rest'] = max(N[a]['rest'], 60); N[b]['rest'] = max(N[b]['rest'], 60); rel[a][b] = rel[b][a] = -.3; ev(t, 'peace', a=a, b=b)
        for i in alive:
            if N[i]['alive'] and not own(i) and not N[i]['exile']: dead(i, t, -1)
        if rec:
            frames.append(dict(cities=[(c.site, c.owner, c.pop, c.r, c.cap, c.siege, c.name) for c in cities.values()],
                               armies=[(a.uid, a.nat, a.size, *xy(a), a.state) for a in armies], dry=dry.copy(), pow=[m['pow'] for m in N]))
        elif t % 12 == 0: frames.append([m['pow'] for m in N])
    return log, frames


def score(log, pw):
    """Ohodnotí drámu: outsider -> sucho -> vojna s ríšou -> zrada -> pád hlavného mesta ríše -> útek dediča."""
    pw = np.array(pw); best = (0, None)
    for cap in [e for e in log if e['k'] == 'capture' and e['capital']]:
        t, u, v = cap['t'], cap['nat'], cap['frm']
        if not 35 * 12 < t < 96 * 12: continue
        wr = [e for e in log if e['k'] in ('war', 'join') and e['t'] < t and {u, v} == ({e['a'], e['b']} if e['k'] == 'war' else {e['nat'], e['foe']})]
        if not wr: continue
        y0 = wr[-1]['t'] // 12; y1 = t // 12; s = 0
        s += 3 * (pw[y0].argmax() == v) + 2 * (pw[y0][u] < .6 * pw[y0][v]); s += 2 * (pw[20][u] <= np.sort(pw[20])[1])
        s += 3 * any(e['k'] == 'escape' and e['t'] == t for e in log)
        s += 3 * any(e['k'] == 'betrayal' and wr[-1]['t'] <= e['t'] <= t and {u, v} & {e['victim'], e['new']} and e['nat'] not in (u, v) for e in log)
        s += 2 * any(e['k'] == 'drought' and wr[-1]['t'] - 90 < e['t'] <= wr[-1]['t'] and u in e['hit'] for e in log)
        s += sum(e['k'] == 'victory' and wr[-1]['t'] <= e['t'] <= t and {e['nat'], e['over']} == {u, v} for e in log) * .5
        s += (t - wr[-1]['t'] < 14 * 12)
        if s > best[0]: best = (s, (u, v, t, wr[-1]['t']))
    return best


if __name__ == '__main__':
    from multiprocessing import Pool
    ws, n = int(sys.argv[1]), int(sys.argv[2]); W = make_world(ws)
    def job(s):
        l, p = simulate(W, s); return (*score(l, p), s, len(l))
    with Pool(4) as p: res = p.map(job, range(n), chunksize=20)
    res.sort(key=lambda r: -r[0])
    for r in res[:8]: print(r)
    print('skóre>0:', sum(r[0] > 0 for r in res))
