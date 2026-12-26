# Wind gate, version 2 (Biscu, 26 December 2026): no rocks, random gusts, a rare long calm, fainting instead of instant death.
import random
L=1950;W=173.;S=W*1.35;BAR=10.
def wind(p):
    while True:
        yield 'calm', random.uniform(8,12) if random.random()<p else random.uniform(.5,2)
        yield 'gust', random.uniform(3,8)
def go(speed,p,first=None,slow=.15):
    x=c=t=0;w=wind(p);n=0
    while True:
        k,d=next(w)
        if first and n==0: d=first
        n+=1
        v=speed*(1 if k=='calm' else slow); r=.5 if k=='calm' else 1.
        need=(L-x)/v; full=(BAR-c)/r; s=min(d,need,full); x+=v*s;c+=r*s;t+=s
        if x>=L-1e-6: return True,t,c/BAR
        if c>=BAR-1e-6: return False,t,x/L
random.seed(1);N=200000
for p in (.01,.02,.03):
    r=[go(S,p) for _ in range(N)]; ok=[a for a in r if a[0]]; bad=[a for a in r if not a[0]]
    cyc=(1-p)*1.25+p*10+5.5
    print(p,'sprints in at any calm: through 1 in',round(N/max(1,len(ok))),'| faints after',round(sum(a[1] for a in bad)/len(bad),1),'s at',round(100*sum(a[2] for a in bad)/len(bad)),'% | long calm every',round(cyc/p/60,1),'min')
r=[go(S,.02,random.uniform(8,12)) for _ in range(N)]; print('starts right at a long calm: through',round(100*sum(a[0] for a in r)/N),'%')
for late in (1,2,3):
    r=[go(S,.02,random.uniform(8,12)-late) for _ in range(N)]; print(' starts',late,'s late',round(100*sum(a[0] for a in r)/N),'%')
r=[go(W,.02) for _ in range(N)]; print('walks',sum(a[0] for a in r)/N)
print('clothes',round(L/(W*.75),1),'s')
