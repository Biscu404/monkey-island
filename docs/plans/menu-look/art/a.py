import sys;sys.path.insert(0,'/tmp/w')
from lib import *
def shore(seed=5,ph=0):
    yy,xx=np.mgrid[0:H,0:W].astype(float)
    line=150+22*np.sin(xx/83+.6)+10*np.sin(xx/37+2)-.06*(xx-320)+noise(seed,[(40,14),(16,5)])
    d=line-yy+2.2*np.sin(ph*np.pi/2)*(line-yy<26)*(line-yy>-14)  # + = sea; ph 0..3 moves the surf
    # a second, broken line of reef far out
    reef=46+10*np.sin(xx/60)+noise(seed+1,[(50,26),(20,10)])
    rd=np.abs(yy-reef);gap=noise(seed+2,[(90,1.6),(30,.6)])
    depth=np.where(d>0,d,0)+noise(seed+3,[(30,14),(12,6)])*np.clip(d/40,0,1)
    rd=rd+np.clip(-gap*60,0,90)
    depth=np.where(d>30,np.minimum(depth,30+rd*2.6),depth)
    B=bay();pal=[hexc(c) for c in ('96cec4','4ea4ac','2c7c98','1f5c80','1a4e70')]
    lv=np.interp(depth,[0,14,30,58,105],[0,1,2,3,4]);i=np.floor(lv+(B-.5)*.55+.5).clip(0,4).astype(int)
    rgb=np.array(pal)[i].astype(int)
    r=np.random.default_rng(9)
    for _ in range(170):
        x,y=r.integers(0,W-12),r.integers(0,150)
        n=r.integers(3,10)
        if depth[y,x]>42: rgb[y,x:x+n]=hexc('48708e' if r.random()<.4 else '488eaa')
    # coral and foam on the reef
    on=(rd<8)&(gap>-.12)&(d>45);cn=r.random((H,W))
    for c,t in (('c0604e',.975),('d98a5a',.988),('2a5a5e',.93)):
        k=on&(cn>t)&(cn<t+.012);rgb[k]=hexc(c);rgb[np.roll(k,1,1)]=hexc(c)
    f=on&(np.abs(yy-reef+5)<1.2)&(noise(4,[(9,1)])>.02);rgb[f]=hexc('dcece4')
    # beach
    wet=d<=0;sand=np.array([hexc('e4cf9e'),hexc('dcc592'),hexc('ecd6a4')])
    sn=noise(seed+7,[(60,1),(24,.7),(9,.3)]);si=np.where(sn+(B-.5)*.3>.18,2,np.where(sn+(B-.5)*.3<-.2,1,0))
    rgb[wet]=sand[si][wet]
    k=wet&(d>-13-(B-.5)*5);rgb[k]=hexc('d0b684')
    k=wet&(d>-6-(B-.5)*3);rgb[k]=hexc('bfa474')
    f=np.abs(d-1)<2.2+noise(8,[(14,2)]);rgb[f]=hexc('f4f0dc')
    f=(np.abs(d-10-1.5*np.cos(ph*np.pi/2)+1.5)<1.1)&(noise(18,[(18,1)])>-.02);rgb[f]=hexc('dcece4')
    r=np.random.default_rng(3)
    for _ in range(420):
        x,y=r.integers(1,W-3),r.integers(150,H-1)
        if d[y,x]<-16: rgb[y,x:x+r.integers(1,3)]=hexc('c9ae7c' if r.random()<.6 else 'f6e6bc')
    im=Image.fromarray(rgb.astype('uint8')).convert('RGBA');return im,d
def ell(im,cx,cy,rx,ry,c=(70,52,40),a=95):
    yy,xx=np.mgrid[0:H,0:W];v=((xx-cx)/rx)**2+((yy-cy)/ry)**2;k=v<.72+bay()*.4
    o=np.zeros((H,W,4),'uint8');o[k]=(*c,a);im.alpha_composite(Image.fromarray(o))
def put(im,p,x,y,flip=False,base=None):
    s=p if isinstance(p,Image.Image) else op(p)
    if flip:s=s.transpose(0)
    im.alpha_composite(s,(x,y)) if x>=0 and y>=0 else im.paste(s,(x,y),s)
    return s
def scene(ph=0,still=False):
    im,d=shore(ph=ph)
    W_='art/wreck/A_island_hopper/'
    # tail and wing out in the shallows, body aground, nose up the beach
    def wade(p,x,y,cut):
        s=op(p);a=np.array(s);h=a.shape[0];w=a.shape[1];yy,xx=np.mgrid[0:h,0:w]
        c=h-cut+2*np.sin(xx/5.)
        k=(yy>c)&(a[...,3]>0);a[k,:3]=(a[k,:3]*.35+np.array(hexc('3f93a2'))*.65).astype('uint8')
        e=np.zeros_like(k);al=a[...,3]>0;e=(np.abs(yy-c)<1)&al
        a[e]=(*hexc('f4f0dc'),255);s=Image.fromarray(a);im.alpha_composite(s,(x,y))
        for ex in (-6,w-6):
            for q in range(7): 
                X=x+ex+q
                if 0<=X<W: im.putpixel((X,int(y+h-cut+ (q%3==0))),(*hexc('dcece4'),255))
    wade(W_+'tail.png',548,62,16)
    wade(W_+'wing.png',404,112,8)
    ell(im,532,226,62,16);put(im,W_+'body.png',474,166)
    ell(im,470,268,36,9);put(im,W_+'cockpit.png',436,226)
    ell(im,592,280,24,8);put(im,W_+'engine.png',570,228)
    im.alpha_composite(op('art/debris/burn_mark.png'),(508,232))
    P=U+'2-beach-rocks-water/palm_%d.png'
    # jungle edge along the bottom
    can=Image.open('/mnt/project-files/itch/backgrounds/A-jungle.png').convert('RGBA').resize((480,270),0)
    c2=Image.new('RGBA',(W,H));c2.paste(can,(0,90));c2.paste(can,(480,90))
    yy,xx=np.mgrid[0:H,0:W].astype(float)
    side=np.minimum(xx,W-xx)
    edge=362-np.clip((190-side)/190,0,1)**1.5*(62+20*(xx>320))+noise(31,[(26,20),(10,8)])
    g=yy-edge
    gr=np.array(im);B=bay()
    k=g>-15+B*7;gr[k,:3]=hexc('8f9a5a');k=g>-8+B*5;gr[k,:3]=hexc('5f7a3c');im=Image.fromarray(gr)
    a=np.array(c2);a[...,3]=np.where(g>0,255,0);c2=Image.fromarray(a);
    sh=Image.new('RGBA',(W,H),(30,30,40,0));sh.putalpha(c2.getchannel('A').point(lambda v:v*90//255));im.alpha_composite(sh.crop((0,5,W,H)),(0,0)) 
    im.alpha_composite(c2)
    for n,x,y,f in ((2,14,140,False),(1,-30,176,True),(6,92,226,False),(3,16,246,False),(4,560,262,True),(1,478,276,False)):
        s=op(P%n);bx=s.getbbox()
        b=np.where(np.array(s)[bx[3]-6:bx[3],:,3].any(0))[0].mean();b=s.width-b if f else b;ell(im,int(x+b+16),y+bx[3]-3,24,5)
        if not still: put(im,s,x,y,f)
    for p,x,y in (('art/debris/suitcase_open.png',424,292),('art/debris/suitcase_shut.png',204,186),('art/debris/seats.png',400,246),('art/debris/scraps.png',452,214),('art/shore/shells.png',188,232),('art/shore/seaweed_1.png',232,176),('art/shore/seaweed_2.png',398,190),('art/wood/driftwood_1.png',196,298),('art/plants/beach_vine_1.png',176,322),('art/plants/beach_shrub_1.png',440,322),('art/rocks/rock_group_2.png',126,176),('art/ground/sand_ripples.png',200,240),('art/ground/sand_ripples.png',400,320)): put(im,p,x,y)
    if still: ell(im,178,216,9,3);return im
    cr=op('art/animals/crab.png');
    for i,(x,y) in enumerate(((190,262),(418,216),(208,336))): im.alpha_composite(cr.crop((0,i%2*14,18,i%2*14+14)),(x,y))
    ell(im,178,216,9,3);im.alpha_composite(op('art/survivor/down.png'),(166,204))
    gu=op('art/things/gull_up.png');gs=op('art/things/gull_shadow.png')
    for x,y in ((128,92),(150,104),(520,52)): im.alpha_composite(gs,(x+6,y+22));im.alpha_composite(gu,(x,y))
    return im
def menu(im,x=245,y=172,w=150):
    L=logo();im.alpha_composite(L,((W-L.width)//2,16))
    p=nine(PAPER,4,w,34);shadow(im,p,x,y);im.alpha_composite(p,(x,y))
    text(im,x+8,y+2,'Your name','7a6450',False);d=ImageDraw.Draw(im);d.rectangle((x+7,y+15,x+w-8,y+29),fill=(240,226,196),outline=hexc('7a5236'))
    text(im,x+11,y+16,'Biscu','3b2f2f',False)
    button(im,x-14,y+40,w+28,'Wake up on the island',True)
    button(im,x,y+69,w,'Practise alone')
    button(im,x,y+98,72,'Settings');button(im,x+w-72,y+98,72,'Leave')
    s='Play with a friend on this PC';ctext(im,W/2,y+133,s,'f0e2c4')
    text(im,6,H-16,'Early alpha 0.10','f0e2c4')
if __name__=='__main__':
    im=scene();im.save('/tmp/w/beach.png');menu(im);save(im,'look-a')
