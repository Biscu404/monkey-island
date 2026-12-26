# palms on stilts, second drawing: four different trees. Roots leave the trunk at different heights,
# arch out, sag and bend their own way; some fork, some hang and have not reached the sand yet.
import random
from kit import C
from draw import WD,strap,bez
def limb(c,pts,w0,w1,dark=0):
    P=[]; 
    for i in range(0,len(pts)-2,2): P+=[(x,y) for _,x,y in bez(pts[i],pts[i+1],pts[i+2])]
    for n,(x,y) in enumerate(P):
        w=max(1,round(w0+(w1-w0)*n/len(P)))
        for d in range(w): c.set(x+d,y,WD[max(0,(3 if d==0 and w>2 else 2 if d<w/2 else 1 if d<w-1 or w<3 else 0)-dark)])
HD=[(-8,-7,-5,-8,2.2,1),(8,-7,5,-8,2.2,1),(-2,-12,-1,-7,2.2,1),(4,-11,2,-7,2.2,2),(-14,-1,-9,-10,2.6,3),(14,0,9,-10,2.6,2),(-13,7,-11,-5,2.6,2),(13,8,12,-5,2.6,1),(-6,9,-7,-2,2.4,3),(6,10,8,-2,2.4,2),(-9,-4,-4,-7,2,4)]
def head(c,x,y,s,seed):
    r=random.Random(seed); m=r.choice((-1,1))
    for dx,dy,bx,by,w,k in HD:
        j=r.uniform(.85,1.15); strap(c,(x,y),(x+m*bx*s,y+by*s*j),(x+m*dx*s*j,y+(dy+r.uniform(-1.5,1.5))*s),w,k)
def rings(c,x,a,b,w=4):
    for y in range(a,b,3):
        for d in range(w):
            if (x+d,y) in c.p: c.set(x+d,y,WD[0 if d>w//3 else 1])
def tree(w,h,back,front,trunk,arms,heads,ring,sh):
    c=C(w,h)
    for p in back: limb(c,p,2,1,1)
    for p in front: limb(c,p,2.4,1.6)
    for p,a,b in trunk+arms: limb(c,p,a,b)
    rings(c,*ring)
    for q in heads: head(c,*q)
    return c,[sh]
def rt(x0,y0,x1,y1,b=0,k=0):      # b: how far the middle swells out, k: which way the last part bends
    dx,dy=x1-x0,y1-y0; m=(x0+dx*(.5+b),y0+dy*(.46+abs(b)*.2))
    return [(x0,y0),(x0+dx*(.26+b),y0+dy*.12),m,(m[0]+dx*.1+k,y0+dy*.76),(x1,y1)]
def stilt_palm_1():     # three heads, roots thrown out to both sides
    return tree(62,60,
     [rt(29,39,21,51,.1,1),rt(31,37,41,51,.2,-1),rt(30,43,34,52,0,-2)],
     [rt(28,34,9,54,.12,2),rt(28,39,15,57,.28,-1),rt(28,43,23,58,-.2,-3),rt(30,43,29,59,1,3),rt(31,41,39,58,.3,-2),rt(31,33,52,54,.02,3),rt(31,38,45,56,.3,1),rt(43,47,49,57,.1,-2)],
     [([(29,44),(28,36),(30,27)],4,4)],[([(30,29),(28,23),(20,21)],3,2),([(31,29),(34,23),(43,25)],3,2),([(30,29),(31,21),(32,14)],3,2)],
     [(44,24,.85,1),(19,21,.95,2),(32,14,1.05,3)],(29,29,42),(12,48,55))
def stilt_palm_2():     # pushed over by the wind, the long roots prop it up on the leaning side
    return tree(66,54,
     [rt(26,37,18,46,.1,1),rt(31,31,42,45,.15,-2)],
     [rt(25,38,8,49,.1,2),rt(25,41,17,52,.3,-2),rt(27,39,26,53,1,2),rt(29,36,34,52,.3,-3),rt(32,32,45,50,.25,2),rt(34,28,57,48,.04,-3),rt(37,24,51,42,.2,2)],
     [([(24,43),(27,34),(35,26)],4,4),([(35,26),(39,21),(44,18)],4,3)],[([(35,26),(33,20),(28,17)],3,2)],
     [(27,17,.8,4),(46,17,1.1,5)],(26,34,40),(10,54,49))
def stilt_palm_3():     # young: one head, a few thin roots
    return tree(34,38,
     [rt(17,24,21,33,.2,-1),rt(16,25,12,32,0,1)],
     [rt(16,21,6,34,.14,1),rt(16,25,14,36,-.4,-2),rt(18,24,19,37,.8,2),rt(18,21,28,35,.05,-2)],
     [([(16,27),(15,21),(17,13)],3,3)],[],[(17,13,.95,6)],(16,17,26,3),(8,26,34))
def stilt_palm_4():     # old and tall: five heads, a thicket of roots
    return tree(78,76,
     [rt(37,48,25,65,.15,2),rt(41,46,52,64,.2,-2),rt(38,54,37,68,1,2),rt(40,52,45,67,0,2)],
     [rt(36,42,11,68,.08,3),rt(36,46,18,71,.26,-2),rt(37,51,25,73,.15,3),rt(37,55,32,75,-.3,-3),rt(40,55,41,75,1.5,3),rt(41,51,50,74,.35,-3),rt(42,45,58,71,.28,2),rt(42,40,67,66,.04,-3),rt(24,54,22,67,.8,-2),rt(56,53,63,69,.2,1),rt(35,44,31,58,.4,1),rt(43,43,48,54,.3,0)],
     [([(37,57),(36,44),(39,33)],5,4)],[([(39,35),(33,27),(20,30)],3,2),([(40,35),(48,27),(60,31)],3,2),([(39,34),(33,23),(28,17)],3,2),([(40,34),(47,24),(51,19)],3,2),([(39,33),(38,24),(39,13)],3,2)],
     [(18,30,.85,7),(61,31,.85,8),(27,18,.95,9),(52,19,.95,10),(39,13,1.05,11)],(37,36,53,5),(14,62,70))
if __name__=='__main__':
    for n in '1234': c,s=globals()['stilt_palm_'+n](); c.save('stilt_palm_'+n,s)
