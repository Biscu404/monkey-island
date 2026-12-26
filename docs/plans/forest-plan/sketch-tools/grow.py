import sys,re,glob;sys.path.insert(0,'/tmp/w')
from pal import *
import pal
from PIL import ImageFont,ImageDraw
at=np.array(Image.open('/tmp/n/art/trees/trees.png').convert('RGBA'))
src=open('/tmp/n/scripts/tree_art.gd').read()
nums=lambda s:[int(float(v)) for v in s.split(',')]
def R(s): return nums(re.search(r'Rect2\(([^)]*)\)',s).group(1))
def cutr(r): x,y,w,h=r;return at[y:y+h,x:x+w].copy()
def V(s): return nums(re.search(r'Vector2\(([^)]*)\)',s).group(1))
P='/tmp/n/art/plants/'
tuft=[np.array(Image.open(P+n+'.png').convert('RGBA')) for n in('grass_low_1','grass_low_2','grass_low_3','grass_low_4')]
flw=[np.array(Image.open(P+n+'.png').convert('RGBA')) for n in('flowers_white','flowers_violet')]
FRESH=ramp('1f3a2a 2e5034 42683e 587f48 709552 8aab60 a3bd6e')
BIRCH=ramp('5f5a50 837c6e a8a08f c8c0ae ded7c5')
BRN=ramp('2e241e 403226 544230 66523c 7a6448')
PINE=ramp('10242a 173436 1f4542 2a574e 37685a 487a66 5c8c72')
OLIVE=G['almond']
BL=ramp('35532f 56803a 6c8c3a 82a54a')
SOIL=(74,84,44)
class S:
    def __init__(s,w,h,seed=1):
        s.W,s.H=w,h;s.a=new(w,h);X,Y=grid(s.a)
        n=noise(X,Y,26,seed)*.6+noise(X,Y,7,seed+1)*.4
        c=np.array([(98,122,60),(104,128,64),(109,134,67)],np.uint8);i=np.clip(np.floor(n*3+(by(X,Y)-.5)*.5),0,2).astype(int)
        s.a[...,:3]=c[i];s.a[...,3]=255;s.surv=[]
    def plants(s,n,seed,avoid=()):
        r=rng(seed)
        for _ in range(n):
            p=(tuft*3+flw)[int(r()*14)];x=int(r()*s.W);y=int(r()*(s.H-14))+12
            if any(abs(x-a)<w and y0-6<y<y1+6 for a,w,y0,y1 in avoid): continue
            put(s.a,p,x-p.shape[1]//2,y-p.shape[0])
def flame(ram,w,h,cl,seed,cols,prof=(.42,.74,.92,1,1,.97,.8)):
    im=new(w+16,h+16);r=rng(seed);rx,ry=w/2,h/2;lo,hi=cl;out=[];step=(lo+hi)/2*.92
    n=int((h-2*lo)/step)+1
    for i in range(n):
        t=i/(n-1);y=-ry+lo+t*(h-2*lo-2);q=t*(len(prof)-1);j=min(int(q),len(prof)-2)
        half=rx*(prof[j]*(1-q+j)+prof[j+1]*(q-j))
        for side in(-1,1):
            rad=(lo+r()*(hi-lo))*(.8 if t<.15 else 1);out.append(((n-i)+r(),side*max(0,half-rad)*(.86+r()*.16),y+(r()-.5)*step*.7,rad,(.2 if side<0 else -.13)-t*.12))
        for c in range(cols if t>.12 else 1):
            f=((c+.5)/cols-.5)*2;out.append(((n-i)+r()*1.6,f*half*.55+(r()-.5)*5,y-2+(r()-.5)*4,lo+r()*(hi-lo),.1-f*.14-t*.2))
    out.sort()
    for k,(z,x,y,rad,t) in enumerate(out,1): clump(im,ram,im.shape[1]/2+x,im.shape[0]/2+y,rad,t,1,k,seed,5)
    return tidy(im)
def spire(w,h,seed):
    im=new(w+16,h+16);r=rng(seed);rx,ry=w/2,h/2;tiers=max(6,round(h/6.4));out=[];s=(w/48)**1.0
    for i in range(tiers):
        t=i/(tiers-1);y=-ry+5*s+t*(h-12*s);half=3*s+min(1,t*1.7)**.8*(rx-6*s)*(.86+r()*.28)
        if i%2: half*=.86
        n=max(1,int(half/(5*s)))
        for j in range(-n,n+1):
            x=j/n*(half-4*s)+(r()-.5)*2.5*s;out.append((i*100+r(),x,y+abs(j)*1.1*s+(r()-.5)*2,(4.4+t*1.4+r())*s,.2-x/rx*.34-t*.14+(i%2)*.08))
    out.sort()
    for k,(z,x,y,rad,t) in enumerate(out,1): clump(im,PINE,im.shape[1]/2+x,im.shape[0]/2+y,rad,t,.8,k,seed,4)
    return tidy(im)
def stem(s,X,A,half,L,bark,seed,root,marks='birch',lean=0,back=None):
    """root: 1 straight into grass, 2 separate roots, 3 soft folds"""
    a=s.a;r=rng(seed+77)
    def dot(x,y,c,al=1.):
        x,y=int(round(x)),int(round(y))
        if 0<=x<s.W and 0<=y<s.H: a[y,x,:3]=(a[y,x,:3]*(1-al)+np.array(c[:3])*al).astype(np.uint8)
    rw=half*(1.25 if root==1 else 1.7 if root==3 else 1.9)+2
    # soft shade on the ground, a little to the right and down (light from top left)
    for y in range(int(A-half*.6-3),int(A+half*.7+5)):
        for x in range(int(X-rw-4),int(X+rw+8)):
            d=((x-X-1.5)/rw)**2+((y-A)/(half*.42+2.2))**2
            if d<1 and (d<.62 or (x+y)%2): dot(x,y,(38,56,28),.34)
    def bk(v,w,u,x,y):
        q=v/max(w,1);t=2.75-q*1.45+(float(noise(v*2.1+300,u*.33+50,3.,seed+9))-.5)*1.1
        if marks=='birch':
            m=float(noise(v*(.3 if half>10 else .42)+40,u*.95,2.6 if half>4 else 2.,seed+4))
            if m>(.74 if half>4 else .7): t-=1.9
        else:
            if (int(u+float(noise(v+99,u+99,4.,5))*3)%(13 if half>10 else 9))==0: t-=.9
        if q>.75: t-=.5
        if u>L-9: t-=(u-L+9)*.14
        return t
    def col(t,x,y): return bark[int(np.clip(np.floor(t+(float(BAYER[y%4,x%4])/16-.47)*.6+.5),0,4))]
    # separate roots, painted before the trunk: (start side -1..1, reach sideways, reach down, thickness)
    if root==2:
        k=half
        specs=[(-.95,-1.35,.30,.5),(1.0,1.25,.22,.46),(-.5,-.95,.86,.5),(.12,.3,1.0,.42),(.66,1.0,.74,.48)] if half>4 else [(-.8,-2.1,.35,.5),(.7,1.9,.55,.5),(-.1,-.35,1.1,.4)]
        for sx,dx,dy,th in specs:
            x0=X+sx*k*.74;y0=A-(k*.75 if abs(sx)>.8 else -k*.12)-1;n=int(k*5+16)
            wob=r()*6
            for i in range(n+1):
                t=i/n;px=x0+dx*k*(t**.85)*.95+math.sin(t*4+wob)*k*.05;py=y0+(A+dy*k*.9-y0)*(1-(1-t)**1.9);wd=max(.5,th*k*(1-t)**1.05)
                for q in np.arange(-wd,wd+.01,.5):
                    c=col(2.7-(q/wd)*1.5-(.6 if sx>0 else 0)-t*.7,int(px),int(py+q*.7))
                    if t>.72: c=tuple(int(c[j]*(1-(t-.72)*1.9)+SOIL[j]*(t-.72)*1.9) for j in range(3))
                    dot(px,py+q*.7,c)
    foot={}
    for x in range(int(X-half*1.7-2),int(X+half*1.7+3)):
        for y in range(int(A-L),int(A+half*.5+3)):
            u=A-y;v=x+.5-X-lean*max(u,0)
            w=half*(1+.05*(1-min(1,max(0,u)/L)))
            if root==3: 
                e=max(0,1-max(u,0)/(half*1.25+3));w=w+half*.34*e**2.4+(.7*e if half<5 else 0)
            else: w+=half*(.16 if root==2 else .06)*max(0,1-max(u,0)/(half*.8+3))
            if abs(v)>w: continue
            low=-(half*.30)*math.sqrt(max(0,1-(v/w)**2))   # the foot is round, seen from above
            if root==3:
                f=math.cos(v/w*math.pi*2.6+.6);low-=f*half*.08+ .3
            if u<low: continue
            t=bk(v,w,u,x,y)
            if root==2 and u<half*.5 and half>4: t-=.5*(1-u/(half*.5))*(math.cos(v/w*7)>.2)
            if root==3 and half>4:
                h=half*(1.05+.45*math.sin(v*1.7+seed))
                if u<h:
                    g=math.cos(v/w*math.pi*2.6+.6+u*.02);t+= (g*.95-.25)*(1-u/h)**.7
            if u<low+2.2: t-=.7
            dot(x,y,col(t,x,y));foot[x]=max(foot.get(x,-1),y)
    # blades of grass lapping over the foot
    dens={1:.8,2:.42,3:.45}[root]
    for x,y in sorted(foot.items()):
        if r()<dens:
            tall=1+int(r()*(3.4 if root==1 else 2.4)*(1+(half>10)*.5));sh=int(r()*3)
            for i in range(tall): dot(x,y+1-i,BL[min(3,sh+(i==tall-1))])
            if tall>2: dot(x+1,y+1,BL[sh])
    return
def place(s,crown_,X,cy): put(s.a,crown_,X-crown_.shape[1]//2,int(cy-crown_.shape[0]//2))
def atlas(s,name,X,A,trunkonly=False):
    p=src.split('"name": "%s"'%name)[1];c=cutr(R(p.split('"crowns"')[1]));t=cutr(R(p.split('"trunk"')[1]));f=V(p.split('"foot"')[1]);up=int(re.search(r'"up": (\d+)',p).group(1))
    put(s.a,t,X-f[0],A-f[1]);place(s,c,X,A-up)
def crownof(name): return cutr(R(src.split('"name": "%s"'%name)[1].split('"crowns"')[1]))
g=np.array(Image.open('/mnt/user-data/uploads/30d52cf3-image.png').convert('RGBA'))[350:406,530:570]
r_,g_,b_=[g[...,i].astype(int) for i in range(3)]
g[...,3]=np.where((g_>r_+4)&(g_>b_+18)|((g_>r_+2)&(g_>b_+22)),0,255)
SV=Image.fromarray(g)
def out(s,fn,survs,labels,foot=0,z=3,scale=1):
    im=Image.fromarray(s.a).resize((s.W*z,s.H*z),0).convert('RGB')
    q=SV if z==3 else SV.resize((SV.width*z//3,SV.height*z//3),0)
    for x,y in survs: im.paste(q,(x*z-q.width//2,y*z-q.height+4),q)
    o=Image.new('RGB',(im.width,im.height+foot),(34,44,26));o.paste(im,(0,0));d=ImageDraw.Draw(o)
    B='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
    for x,y,t,sz in labels: d.multiline_text((x*z,y*z),t,font=ImageFont.truetype(B,sz),fill=(255,255,255),anchor='ma',align='center',stroke_width=3,stroke_fill=(34,44,26))
    o.save(fn);print(fn,o.size)
