from base import *
import math
OLD={'plane cockpit':(11055,14685),'plane body':(10335,11715),'plane engine':(9990,8895),'whale bones':(3150,14300),'lone tree':(8250,10950),'old camp':(7300,12900)}
BIG={'stone_heads':(5950,10350),'giant_hand':(3750,11550),'shoe_tree':(11650,12700),'lonely_door':(9900,13550),'split_egg':(11150,10400),'red_pool':(7350,9350),'mushroom_ring':(8750,13050),'shark_jaw':(6350,14850),'straw_man':(8150,14150),'sun_stones':(9650,10650),'standing_boat':(5150,13150),'stone_arch':(12450,11500)}
SMALL={'cairn':(6650,11300),'propeller':(10550,13250),'lone_seat':(9900,14900),'umbrella':(2500,11700),'hand_rock':(8850,9900),'anchor':(5150,10250),'stone_foot':(4900,12000),'skull_pole':(6250,13700),'eye_rock':(9000,11900),'bathtub':(12150,13700),'ladder':(6500,12200),'bottle_stick':(12050,9500)}
if __name__=='__main__':
    g=grid(); k=0.025
    ok=lambda x,y:0<=(x-X0)*k<g.shape[1] and 0<=(y-Y0)*k<g.shape[0] and g[int((y-Y0)*k),int((x-X0)*k)]
    for n,p in {**BIG,**SMALL}.items():
        if not ok(*p): print('NOT LAND',n)
    for n,s in starts.items():
        d=sorted((math.dist(s,p)*S/173,m) for m,p in {**OLD,**BIG}.items()); print(n,[(m,round(t)) for t,m in d[:3]])
    al=list({**OLD,**BIG}.items()); 
    print('closest',sorted((round(math.dist(p,q)*S/173),a,b) for i,(a,p) in enumerate(al) for b,q in al[:i])[:5])
    rng=np.random.default_rng(1)
    ys,xs=np.nonzero(g); land=np.stack([xs/k+X0,ys/k+Y0],1)
    ab=[]
    while len(ab)<1500:
        a,b=land[rng.integers(len(land),size=2)]; L=math.dist(a,b)
        if L<2000: continue
        q=a+(b-a)*np.linspace(0,1,int(L/40)+1)[:,None]
        if all(ok(*p) for p in q[::3]): ab.append(q)
    def clues(p,n=10,r0=350,r1=1300,sd=0): return [(p[0]+math.cos(i*2.399+sd)*(r0+(r1-r0)*(i+.5)/n)/S,p[1]+math.sin(i*2.399+sd)*(r0+(r1-r0)*(i+.5)/n)/S) for i in range(n)]
    def run(name,groups):
        gaps=[];T=0;ev=0;first=[]
        for q in ab:
            last=None; t0=0; got=set(); 
            seen=np.zeros((len(q),len(groups)),bool)
            for j,(ps,hx,hy) in enumerate(groups):
                for p in ps: seen[:,j]|=(abs(q[:,0]-p[0])*S<hx)&(abs(q[:,1]-p[1])*S<hy)
            dt=math.dist(q[0],q[-1])*S/173/(len(q)-1)
            any_=seen.any(1); T+=dt*len(q)
            new=(seen&~np.vstack([np.zeros((1,len(groups)),bool),seen[:-1]])).sum(); ev+=new
            r=0
            for v in any_:
                if v:
                    if r: gaps.append(r*dt); r=0
                else: r+=1
            if r: gaps.append(r*dt)
        gaps=np.array(gaps); w=gaps.sum()/T
        print(f'{name:44s} one every {T/ev:4.0f} s | empty stretch: typical {np.median(gaps):3.0f} s, 9 of 10 under {np.quantile(gaps,.9):3.0f} s | time with something on screen {100-100*w:2.0f}%')
    big=lambda d:[([p],427+110,240+110) for p in d.values()]; sm=lambda d:[([p],427+35,240+35) for p in d.values()]
    cl=lambda d:[([p]+clues(p),427+30,240+30) for p in d.values()]
    run('now: 6',big(OLD)); run('18 big',big({**OLD,**BIG})); run('18 big + 12 small',big({**OLD,**BIG})+sm(SMALL))
    run('18 big with clues',cl({**OLD,**BIG})); run('18 big with clues + 12 small',cl({**OLD,**BIG})+sm(SMALL))
    print(len(ab),'walks, mean length s',np.mean([math.dist(q[0],q[-1]) for q in ab])*S/173)
    F=['stone_heads','giant_hand','shoe_tree','straw_man','sun_stones','standing_boat']
    run('part 2: 6 old + 6 new, all with clues',cl({**OLD,**{k:BIG[k] for k in F}}))
    al={**OLD,**BIG}; d=min_=None
    L=land[::7]; D=np.min([np.hypot(L[:,0]-p[0],L[:,1]-p[1]) for p in al.values()],0)*S/173; print('walk to nearest big: median',np.median(D),'95%',np.quantile(D,.95),'max',D.max())
