from life import *
# one cast: float on top, two twitches, under, E, fish. 70 frames
W,H=150*Z,96*Z
b=bgs('edge',(640-W//2,360-60,640-W//2+W,360-60+H))
M=50
def line(a,p,q,sag,c,al):
    n=60
    for k in range(n+1):
        u=k/n; px(a,p[0]+(q[0]-p[0])*u,p[1]+(q[1]-p[1])*u+sag*4*u*(1-u),c,al)
def fl(a,x,y,down):
    rows=[(0,(236,232,214)),(1,(214,84,62)),(2,(214,84,62)),(3,(150,50,44))]
    for r,c in rows:
        yy=y-3+r+down
        if yy<=y+.5:
            for dx in((0,) if r in(0,3) else(-1,0,1)): px(a,x+dx,yy,c)
def fr(i,catch):
    a=b[i%50].copy(); t=i*.136; hand=(79,21); tip=(89,9); f=(94,64)
    down=0; T1=(1.2,2.3); bite=3.6
    fishd=max(0,1-(t-.3)/3.1)
    near=[1.2,2.3]
    ang=math.pi+.35
    # the fish comes closer, nibbles, backs off
    if t<bite:
        k=6+20*max(0,1-t/1.2) if t<1.2 else (7+5*abs(math.sin((t-1.2)*math.pi/1.1)) if t<2.3 else 7+8*math.sin(min(1,(t-2.3)/1.2)*math.pi))
        shadow(a,f[0]+k,f[1]+4+k*.35,ang,t,L=5,al=.42)
        for n in near:
            u=(t-n)
            if 0<=u<.35: down=1.5*math.sin(u/.35*math.pi)
            if 0<=u<.6: ring(a,f[0],f[1]+1,2+u*11,1.6*(1-u/.6))
        down+= .5*(math.sin(t*3)>0)*(down==0)
    if catch and bite<=t<4.6:
        down=9; u=t-bite
        for z in(0,.3,.6):
            if 0<=u-z<.6: ring(a,f[0],f[1]+1,2+(u-z)*16,2*(1-(u-z)/.6))
        shadow(a,f[0]+2+math.sin(t*11)*2,f[1]+5+math.cos(t*9),ang,t*2,L=5,al=.6)
        splash(a,f[0],f[1],u/.5)
    if catch and 4.6<=t:
        u=(t-4.6)/1.0
        if u<1.0:
            splash(a,f[0],f[1],(t-4.6)/.5)
            x=round(f[0]+(hand[0]-f[0])*u); y=round(f[1]+(hand[1]-f[1])*u-26*4*u*(1-u)*.6)
            line(a,hand,tip,0,(92,70,46),1); line(a,tip,(x,y),0,(232,232,222),.7)
            for r,row in enumerate(FISH):
                for c,ch in enumerate(row):
                    if ch!='.': px(a,x-5+c,y-1+r,PAL[ch])
        else:
            line(a,hand,tip,0,(92,70,46),1)
            for r,row in enumerate(FISH):
                for c,ch in enumerate(row):
                    if ch!='.': px(a,hand[0]-3+c,hand[1]+1+r,PAL[ch])
        return a
    if not catch and t>=bite+.2:
        down=-1 if t<bite+.5 else .5*(math.sin(t*3)>0)
        if t<bite+.8: ring(a,f[0],f[1]+1,2+(t-bite-.2)*9,1.2*(1-(t-bite-.2)/.6))
        k=(t-bite)*26; 
        if k<46: shadow(a,f[0]+7+k,f[1]+6+k*.2,.2,t*2,L=5,al=.42*max(0,1-k/46))
    line(a,hand,tip,0,(92,70,46),1); line(a,tip,(f[0],f[1]-2+max(0,min(down,3))),7 if down<5 else 1,(232,232,222),.6)
    fl(a,*f,round(down))
    return a
import life; life.N=M
life.sheet([[fr(i,True) for i in range(M)],[fr(i,False) for i in range(M)]],['Under it goes: press E now and you have it','It got away: the float pops back up'],2,'The float: twitch, twitch, bite','out/biting-float.gif')
