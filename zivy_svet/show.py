import sys
from history import *
W=make_world(int(sys.argv[1])); l,p=simulate(W,int(sys.argv[2])); N=NATIONS
for e in l:
    d={k:(N[v] if k in('nat','a','b','side','foe','victim','new','frm','by','over') and isinstance(v,int) and 0<=v<6 and not(e['k']=='escape' and k=='frm') else v) for k,v in e.items() if k not in('t','k')}
    if 'hit' in d: d['hit']=[N[x] for x in d['hit']]
    if e['k'] not in('found',) : print(f"{e['t']//12}.{e['t']%12:02d} {e['k']}",{k:(round(v,1) if isinstance(v,float) else v) for k,v in d.items() if k!='xy'})
print(N);print(np.array(p)[9::10].round().astype(int))
