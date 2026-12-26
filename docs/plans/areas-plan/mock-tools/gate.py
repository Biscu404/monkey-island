# OLD, replaced by gate2.py (Biscu, 26 December 2026: no rock to rock, random wind, fainting).
L=1950;W=173.;GUST,LULL=4.,2.;BAR=12.;HP=8.   # HP = seconds of full cold after the bar is full
rate=dict(gust=1.,lull=.8,rock=.5)
def end(cold): over=max(0,cold-BAR); return 'dead' if over>=HP else f'{100*(1-over/HP):.0f}% health'
def straight(phase):
    x=t=c=0;dt=.02
    while x<L:
        g=(t+phase)%6<GUST; x+=W*(.25 if g else 1)*dt; c+=rate['gust' if g else 'lull']*dt; t+=dt
        if c-BAR>=HP: return t,x/L,'dead'
    return t,1,end(c)
print('straight',[tuple(round(v,2) if not isinstance(v,str) else v for v in straight(p)) for p in (0,2,4)])
def back(phase):   # turns round when the bar is full; wind from behind
    x=t=c=0;dt=.02
    while c<BAR:
        g=(t+phase)%6<GUST; x+=W*(.25 if g else 1)*dt; c+=rate['gust' if g else 'lull']*dt; t+=dt
    t0=t
    while x>0:
        g=(t+phase)%6<GUST; x-=W*(1.25 if g else 1)*dt; c+=rate['gust' if g else 'lull']*dt; t+=dt
    return round(t0,1),round(t-t0,1),end(c)
print('turn back',[back(p) for p in (0,2,4)])
import math
def skilled(miss):  # sprints 1.35 from rock to rock in lulls
    n=math.ceil(L/(W*1.35*LULL)); c=n*LULL*.8+(n-1)*GUST*.5+miss*6*.5; return n,n*2+(n-1)*4+6*miss,end(c)
print('skilled',[skilled(m) for m in (0,1,2)])
print('clothes',L/(W*.75))
