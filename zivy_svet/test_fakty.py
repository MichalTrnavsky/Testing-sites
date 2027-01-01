"""Overí, že každé tvrdenie v rozprávaní naozaj nastalo v simulácii. Spustenie: python3 test_fakty.py"""
from history import simulate, NATIONS
from world import make_world
import episode as EP
L, F = simulate(make_world(EP.WORLD), EP.SEED, True)
V, D = NATIONS.index('Varni'), NATIONS.index('Dravos')
def q(k, **a): return [e for e in L if e['k'] == k and all(e.get(x) == y for x, y in a.items())]
def one(k, **a): r = q(k, **a); assert len(r) == 1, (k, a, r); return r[0]
def dead(n): e = [e for e in L if e['k'] in ('ruler_dies', 'king_falls') and e['name'] == n]; assert len(e) == 1, (n, e); return e[0]
T = []
def ok(txt, c): T.append(bool(c)); print('OK ' if c else 'ZLE', txt)
al = q('ally', a=V, b=D); end = one('ally_end', a=V, b=D); war = q('war')
ok('rok 1: šesť národov po jednom meste', sorted(c[1] for c in F[0]['cities']) == list(range(6)) and sorted(c[1] for c in F[3]['cities']) == list(range(6)))
ok('sedemdesiat rokov bez vojny', war[0]['t'] >= 70 * 12 and not any(e['k'] in ('battle', 'capture') and e['t'] < 840 for e in L))
ok('rok 40 spojenectvo, trvá 22 rokov', al[0]['t'] == 480 and end['t'] - al[0]['t'] == 264)
ok('sucho a hladom vyvolaná vojna Varni proti Dravos', one('drought')['t'] == war[0]['t'] and (war[0]['a'], war[0]['b'], war[0]['why']) == (V, D, 'hunger') and len(war) == 1)
fd, fv = one('capture', name='Dravengard'), [e for e in q('capture', name='Varnholt') if e['nat'] == D][0]
ok('obe armády vyrazia naraz a do pádu oboch miest sa nestretnú', {a[1] for a in F[war[0]['t']]['armies']} == {V, D} and not any(e['k'] == 'battle' and e['t'] <= fv['t'] for e in L))
def away(n, xy, t0, t1): return all(abs(a[3] - xy[0]) + abs(a[4] - xy[1]) > 15 for t in range(t0, t1) for a in F[t]['armies'] if a[1] == n)
ok('Dravengard bez obrany', away(D, (303, 29), 870, fd['t'] + 1)); ok('Varnholt bez obrany', away(V, (283, 125), 880, fv['t'] + 1))
ok('Dagny a Cedric padnú so svojimi mestami', dead('Dagny')['t'] == fd['t'] and dead('Cedric')['t'] == fv['t'])
ej, ek = one('escape', name='Johanna'), one('escape', name='Kael')
ok('Johanna aj Kael utekajú na ten istý ostrov', ej['to'] == ek['to'] and ej['t'] == fd['t'] and ek['t'] == fv['t'])
ok('Johanna takmer dva roky na úteku v čase Kaelovho úteku', 18 <= ek['t'] - ej['t'] < 24)
la, me = one('exile_lands', name='Wenwick'), one('exile_meets', who='Kael')
ok('Wenwick založený pred Kaelovým príchodom', la['who'] == 'Johanna' and la['t'] < me['t'] and me['host'] == D)
vi, pe = one('victory', nat=V, over=D), one('peace', a=V, b=D)
ok('posledná armáda Dravos zničená, o 4 mesiace mier', pe['t'] - vi['t'] == 4 and not any(a[1] == D for a in F[vi['t']]['armies']))
k, j = dead('Kael'), dead('Johanna')
ok('Kael zomiera ako 28-ročný, Johanna o dva roky', k['age'] == 28 and 24 <= j['t'] - k['t'] < 36)
ok('rok 88: detskí vládcovia Bram a Helga obnovia spojenectvo', al[1]['t'] == 88 * 12 and (k['heir'], j['heir']) == ('Bram', 'Helga') and k['hage'] + 6 < 18 and j['hage'] + 4 < 18 and not any(e['k'] == 'ruler_dies' and e['name'] in ('Bram', 'Helga') for e in L))
ok('Varni na konci sídli v Dravengarde', [c[1] for c in F[-1]['cities'] if c[6] == 'Dravengard' and c[4]] == [V])
txt = ' '.join(x[2] for x in EP._T['subs'])
ok('rozprávač hovorí len overené čísla', all(k in txt for k in ('For seventy years', 'fortieth year', 'twenty-two years', 'almost two years', 'Four months later', 'died at twenty-eight', 'two years after him', 'eighty-eighth year')))
assert all(T)
