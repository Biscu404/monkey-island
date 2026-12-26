# beach sunflower, second drawing after Biscu's words: more green, fewer flowers, not so cramped
# in nature: loose heart-shaped leaves on creeping stems, single yellow daisies standing clear above them
import random,sys
from kit import C,curve
import draw
from draw import G,SU,BR,WD
L1=['.4.3.','44333','34332','.332.','..2..']      # heart from above: one lit half, one shaded half
L2=['.43.','4433','3332','.32.']
L3=['.44..','4433.','.3333','...2.']            # turned to the side
L4=['.4.','433','.2.']
DAISY=['.k.k.','kkkkk','.kbj.','kjjjj','.j.j.']; DS=['.k.','kbk','.j.']
DK={'k':SU[2],'j':SU[1],'b':BR}
def patch(w,h,seed,blobs,flowers,runners,gap):
    c=C(w,h); r=random.Random(seed)
    d=lambda x,y:max(1-((x-a)/p)**2-((y-b)/q)**2 for a,b,p,q in blobs)
    for a,b,e in runners: 
        for i,(x,y) in enumerate(curve(a,b,e)): c.set(x,y,WD[2] if i%5>2 else G[1])
        x,y=e; c.art(x-1,y-1,L4,{str(i):G[min(5,i+1)] for i in range(5)},e[0]<w/2)
        x,y=curve(a,b,e)[len(curve(a,b,e))//2]; c.art(x-1,y-2,L4,{str(i):G[i] for i in range(5)})
    pts=[]
    for _ in range(4000):
        x,y=r.uniform(0,w),r.uniform(0,h); v=d(x,y)
        if v>0 and all(((x-a)/gap[0])**2+((y-b)/gap[1])**2>1 for a,b,_ in pts): pts.append((x,y,v))
    for x,y,v in pts:                                   # dark underside only below the thick middle
        if v>.3:
            for i in range(-2,3):
                for j in range(-1,3):
                    if abs(i)+abs(j)<4: c.set(x+i,y+j,G[0] if j>0 else G[1])
    for n,(x,y,v) in enumerate(sorted(pts,key=lambda q:q[1])):
        s=r.choice((L1,L2,L3,L1)) if v>.25 else r.choice((L2,L4,L4)); t=r.choice((0,0,1)) if y>h*.42 else r.choice((1,1,2))
        W,H=len(s[0]),len(s); X=max(0,min(w-W,round(x-W/2))); Y=max(0,min(h-H,round(y-H/2)))
        c.art(X,Y,s,{str(i):G[max(1,min(5,i+t-1))] for i in range(5)},r.random()<.5)
    for x,y,s in flowers:
        c.art(x,y,DAISY if s else DS,DK)
        if s:
            for i in(1,2,3): c.set(x+i,y+5,G[1])        # its own small dark edge lifts it off the leaves
    return c
P={
'beach_sunflower_d':lambda:patch(42,20,3,[(16,11,14,7),(28,10,11,6)],[(10,4,1),(26,6,1),(19,12,0)],[((5,12),(2,14),(1,17)),((36,11),(39,12),(40,15))],(4.7,3.7)),
'beach_sunflower_d2':lambda:patch(36,17,9,[(15,8,13,6.5),(25,9,9,5)],[],[((30,10),(33,12),(34,14))],(4.7,3.7)),
'beach_sunflower_d3':lambda:patch(24,14,5,[(11,7,10,5.5)],[(12,3,1)],[((4,9),(2,10),(1,12))],(4.7,3.7)),
'beach_sunflower_d4':lambda:patch(17,11,7,[(8,5.5,7.5,4.6)],[],[],(4.4,3.5))}
if __name__=='__main__':
    for n,f in P.items(): f().save(n)
