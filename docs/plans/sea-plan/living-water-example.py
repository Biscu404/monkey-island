import numpy as np, math, random, sys
from PIL import Image, ImageDraw, ImageFont
N=50; Z=3
F=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',19)
FS=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',15)
def bgs(pre,box):
    out=[]
    for i in range(N):
        im=Image.open(f'out/{pre}_{i:03d}.png').convert('RGB').crop(box)
        out.append(np.array(im.resize(((box[2]-box[0])//Z,(box[3]-box[1])//Z),Image.NEAREST)))
    return out
def px(a,x,y,c,al=1.0):
    x=int(round(x));y=int(round(y))
    if 0<=y<a.shape[0] and 0<=x<a.shape[1]: a[y,x]=(a[y,x]*(1-al)+np.array(c)*al).astype('u1')
def shadow(a,x,y,ang,t,L=5,al=.42):
    seen=set()
    ca,sa=math.cos(ang),math.sin(ang)
    for k in range(-L,L+4):
        w=(2.1*math.sqrt(max(0,1-(k/L)**2))) if k<=L*0.8 else (0 if k<=L else (k-L)*.7)
        wig=math.sin(t*9+k*.5)*.7*max(0,(k+L)/(2*L))
        for j in np.arange(-w,w+.1,.5):
            u=-k;v=j+wig
            q=(int(round(x+u*ca-v*sa)),int(round(y+(u*sa+v*ca)*.75)))
            if q not in seen: seen.add(q); px(a,*q,(14,50,66),al)
def ring(a,x,y,r,al):
    for k in range(int(8*r)+8):
        th=2*math.pi*k/(int(8*r)+8)
        if math.sin(th*3+x)>-.75: px(a,x+r*math.cos(th),y+r*.5*math.sin(th),(214,238,230),al*.45)
FISH=[".....dd...","s...dbbdd.","ss.bbbbbkb","sssbwwwwwb","ss.wwwwww.","s...ww...."]
PAL={'d':(58,96,112),'b':(104,150,166),'w':(226,238,232),'k':(24,30,36),'s':(80,124,140)}
def jump(a,x,y,dr,u):
    if u<0 or u>1: return
    X=x+dr*(u-.5)*22; Y=y-24*4*u*(1-u)*.8
    for k in range(-3,4): px(a,X+k,y+ (0 if abs(k)<3 else 0),(14,50,66),.35)
    sl=math.atan2(-(1-2*u)*1.7,1)
    sp=[(c,r,ch) for r,row in enumerate(FISH) for c,ch in enumerate(row) if ch!='.']
    M=Image.new('RGBA',(10,6))
    for c,r,ch in sp: M.putpixel((c,r),PAL[ch]+(255,))
    M=M.resize((40,24),0).rotate(-math.degrees(sl),expand=True,resample=0); M=M.resize((M.width//4,M.height//4),0)
    if dr<0: M=M.transpose(0)
    for j in range(M.height):
        for i in range(M.width):
            p=M.getpixel((i,j))
            if p[3]: px(a,X-M.width/2+i,Y-M.height/2+j,p[:3])
def splash(a,x,y,u):
    if u<0 or u>1: return
    for k in range(9):
        th=math.pi*(k+.5)/9; r=3+8*u
        px(a,x+r*math.cos(th)*.9,y-r*math.sin(th)*(1-u)*1.4,(238,250,246),1-u*.6)
        if k%2: px(a,x+r*math.cos(th)*.6,y-r*math.sin(th)*(1-u)*.8,(238,250,246),1-u)
    ring(a,x,y+1,3+9*u,1.6*(1-u))
def life(a,i,cx,cy,cfg,seed,spot):
    t=i/10; T=N/10; R=random.Random(seed)
    sh,bub,jumps,rings,boil,rad=cfg
    if boil:
        for k in range(int(boil*90)):
            th=R.random()*6.283; r=R.random()**.6*17*(.6+.4*boil); ph=R.random()
            if (t/T*4+ph)%1<.5: px(a,cx+r*math.cos(th),cy+r*.55*math.sin(th),(196,232,222),.55)
    for k in range(sh):
        if spot:
            w=2*math.pi/T*(1+k%2); r=rad*((.95 if k%2 else .55)+.1*R.random()); th=(k//2)*2*math.pi/max(1,(sh+1)//2)+w*t
            x=cx+r*math.cos(th); y=cy+r*.6*math.sin(th); ang=th+math.pi/2
        else:
            r=9+R.random()*14; ox=(R.random()-.5)*2*rad; oy=(R.random()-.5)*1.3*rad; dr=R.choice([1,-1]); th=R.random()*6.283+dr*2*math.pi*t/T
            x=cx+ox+r*math.cos(th); y=cy+oy+r*.6*math.sin(th); ang=th+dr*math.pi/2
        shadow(a,x,y,ang,t*2*math.pi*7/T/9,L=5 if spot else 4,al=.42 if spot else .3)
    for k in range(bub):
        ph=R.random(); th=R.random()*6.283; r=R.random()*15; u=(t/T*R.choice([2,3,4])+ph)%1
        x=cx+r*math.cos(th); y=cy+r*.55*math.sin(th)
        if u<.75:
            q=R.choice([1,2,2,3]); yy=y+5-u*9
            for dx in range(q):
                for dy in range(q):
                    if q<3 or (dx,dy) not in((0,0),(2,2),(0,2),(2,0)): px(a,x+dx,yy+dy,(226,246,240),.95)
            if q==3: px(a,x+1,yy+1,(150,205,200),.9)
        else: ring(a,x+1,y-2,1+(u-.75)*18,2.2*(1-u)*4*.5)
    for k in range(rings):
        x=cx+(R.random()-.5)*2*rad; y=cy+(R.random()-.5)*rad; u=((t-T*(k+R.random()*.5)/max(1,rings))%T)/1.4
        if u<1: ring(a,x,y,1+u*9,1.9*(1-u)); ring(a,x,y,max(0,u*9-3),1.2*(1-u))
    for k in range(jumps):
        x=cx+(R.random()-.5)*1.3*rad; y=cy+(R.random()-.5)*.8*rad+5; dr=R.choice([1,-1]); s=(t-T*(k+.4*R.random())/jumps)%T
        splash(a,x-dr*11,y,s/.5); jump(a,x,y,dr,(s-.1)/.9); splash(a,x+dr*11,y,(s-.95)/.6)
def sheet(frames,labels,cols,title,name):
    pw,ph=frames[0][0].shape[1]*Z,frames[0][0].shape[0]*Z; cap=34; g=6; head=44
    rows=(len(labels)+cols-1)//cols; ims=[]
    for i in range(N):
        im=Image.new('RGB',(cols*pw+(cols-1)*g,head+rows*(ph+cap+g)),(26,28,26)); d=ImageDraw.Draw(im)
        d.text((8,11),title,font=F,fill=(255,236,200))
        for k,l in enumerate(labels):
            x=(k%cols)*(pw+g); y=head+(k//cols)*(ph+cap+g)
            im.paste(Image.fromarray(frames[k][i]).resize((pw,ph),0),(x,y)); d.text((x+8,y+ph+7),l,font=FS,fill=(235,232,215))
        ims.append(im)
    pal=ims[0].quantize(128,dither=0)
    q=[m.quantize(palette=pal,dither=0) for m in ims]
    q[0].save(name,save_all=True,append_images=q[1:],duration=100,loop=0); ims[7].save(name.replace('.gif','.png'))
if __name__=='__main__':
    W,H=132*Z,84*Z
    B=[bgs("far",(60,60,60+W,60+H))]
    L=['Fresh','Stage 1','Stage 2','Stage 3','Stage 4','Stage 5: empty']
    S=[(11,16,5,2,1,30),(8,11,3,2,.75,28),(6,7,1,2,.45,26),(3,3,0,2,.15,24),(1,1,0,1,0,20),(0,0,0,0,0,1)]
    O=[(5,0,1,4,0,34),(4,0,0,3,0,34),(3,0,0,2,0,34),(2,0,0,1,0,34),(1,0,0,0,0,30),(0,0,0,0,0,1)]
    for cfg,spot,tt,nm in((S,1,'A bubbling spot getting tired','living-spot'),(O,0,'Ordinary water getting tired','living-water')):
        fr=[]
        for k in range(6):
            p=[]
            for i in range(N):
                a=B[0][i].copy(); life(a,i,66,46,cfg[k],5+k*0,spot); p.append(a)
            fr.append(p)
        sheet(fr,L,3,tt,f'out/{nm}.gif')
