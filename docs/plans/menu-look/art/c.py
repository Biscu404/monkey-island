from a import *
INKC=hexc('5b3a28')
def chart():
    n=noise(2,[(160,1),(60,.7),(24,.35),(8,.12)]);B=bay();yy,xx=np.mgrid[0:H,0:W].astype(float)
    ed=np.minimum(np.minimum(xx,W-xx),np.minimum(yy,H-yy));v=n-np.clip((46-ed)/46,0,1)**2*1.3
    pal=np.array([hexc(c) for c in ('8f713f','a98a54','c2a468','d3b87f','dfc791')]);i=np.floor(np.interp(v,[-1.2,-.7,-.25,.1,.5],[0,1,2,3,4])+B*.8).clip(0,4).astype(int)
    rgb=pal[i].astype(int)
    for k in range(40,W,80): rgb[:,k]=rgb[:,k]*.9
    for k in range(20,H,80): rgb[k]=rgb[k]*.9
    def isl(cx,cy,rx,ry,seed,rings=3):
        d=((xx-cx)/rx)**2+((yy-cy)/ry)**2+noise(seed,[(36,.75),(14,.35)]);d=np.sqrt(np.clip(d,0,9))
        land=d<1;m=np.array(Image.fromarray(land).convert('L').filter(ImageFilter.MaxFilter(3)))>0
        rgb[land]=np.where((B<.5)[...,None],hexc('b4ad6c'),hexc('aba464'))[land];rgb[m&~land]=INKC
        base=land
        for q in range(rings):
            big=np.array(Image.fromarray(base).convert('L').filter(ImageFilter.MaxFilter(9+q*2)))>0
            o=np.array(Image.fromarray(big).convert('L').filter(ImageFilter.MaxFilter(3)))>0
            k=o&~big;rgb[k]=rgb[k]*.78;base=o
        return land
    lands=[isl(520,238,84,58,6),isl(92,70,44,30,9),isl(70,300,30,22,14,2)]
    im=Image.fromarray(rgb.clip(0,255).astype('uint8')).convert('RGBA');d=ImageDraw.Draw(im)
    r=np.random.default_rng(5)
    def palm(x,y): 
        d.line((x,y,x+1,y-6),fill=INKC)
        for dx,dy in ((-4,1),(-3,-2),(4,1),(4,-2),(0,-3)): d.line((x+1,y-6,x+1+dx,y-6+dy),fill=hexc('4a5a34'))
    for L in lands:
        ys,xs=np.where(np.array(Image.fromarray(L).convert('L').filter(ImageFilter.MinFilter(13)))>0)
        for j in r.integers(0,len(xs),len(xs)//330+3): palm(int(xs[j]),int(ys[j])+3)
    # mountain and wreck cross on the big island
    for mx,my,s in ((520,232,15),(536,236,11),(506,238,10)):
        d.polygon((mx-s,my,mx,my-s-4,mx+s,my),fill=hexc('c2a468'),outline=INKC);d.line((mx,my-s-4,mx+2,my-4),fill=INKC);d.line((mx+4,my-s+3,mx+7,my-2),fill=INKC)
    red=hexc('9c3a30')
    pts=[(250+q*4.6,62+22*np.sin(q/9)-q*.0+ (q/52)**3*150) for q in range(52)]
    for q in range(22,50,2): x,y=pts[q];d.rectangle((x,y,x+3,y+1),fill=red)
    x,y=487,226
    for t in (-1,0,1): d.line((x-6+t,y-6,x+6+t,y+6),fill=red);d.line((x-6+t,y+6,x+6+t,y-6),fill=red)
    # waves
    for _ in range(60):
        x,y=int(r.integers(10,620)),int(r.integers(10,345))
        if any(L[max(0,y-9):y+9,max(0,x-12):x+18].any() for L in lands) or (190<x<440 and y>10): continue
        for q in (0,5): d.arc((x+q,y,x+q+5,y+5),180,360,fill=hexc('9a7a4a'))
    # compass
    cx,cy=560,78
    d.ellipse((cx-24,cy-24,cx+24,cy+24),outline=INKC);d.ellipse((cx-21,cy-21,cx+21,cy+21),outline=hexc('9a7a4a'))
    for ang,l,w in [(45+90*k,18,4) for k in range(4)]+[(90*k,32,5) for k in range(4)]:
        a=np.radians(ang);b=a+np.pi/4;tip=(cx+l*np.sin(a),cy-l*np.cos(a))
        for s,c in ((1,INKC),(-1,hexc('dfc791'))):
            bb=a+s*np.pi/4;d.polygon((tip,(cx+w*np.sin(bb),cy-w*np.cos(bb)),(cx,cy)),fill=c,outline=INKC)
    text(im,cx-3,cy-48,'N','5b3a28',False)
    # the drawn sailing ship, turned into brown ink
    sh=Image.open(U+'8-big-places/_sheet_ship.png').convert('RGB')
    s=sh.crop((36,316,452,596));s=s.resize((s.width//2,s.height//2),0)
    a=np.array(s).astype(int);bg=np.array(sh.getpixel((5,300)));m=(np.abs(a-bg).sum(2)>24)
    lum=a.mean(2)/255;al=m
    cols=np.array([hexc(c) for c in ('4a2e20','6b4630','8f6a44','b8935e','dcc592')]);ii=np.floor(np.clip(lum*5.6-.4,0,4)).astype(int)
    o=np.zeros((*m.shape,4),'uint8');o[...,:3]=cols[ii];o[...,3]=al*255
    s=Image.fromarray(o);s=s.resize((s.width*3//5,s.height*3//5),0) if 0 else s
    im.alpha_composite(s,(6,138))
    return im
def menuc(im):
    L=logo(ramp=('7a4a30','6b3a28','5b2e22'),edge='e6d09c',drop=(120,90,54,255))
    im.alpha_composite(L,((W-L.width)//2-4,18));d=ImageDraw.Draw(im)
    cx=W//2-4
    text(im,cx-88,136,'This map belongs to','7a5a3a',False);n='Biscu';text(im,cx+20,136,n,'3b2f2f',False)
    d.line((cx+18,149,cx+88,149),fill=INKC)
    for i,t in enumerate(('Wake up on the island','Practise alone','Settings','Leave')):
        y=182+i*30
        if i==0:
            p=nine(PAPER,4,190,26);shadow(im,p,cx-95,y-13,1,2,70);im.alpha_composite(p,(cx-95,y-13))
            for t2 in (0,1): d.line((cx-86+t2,y-5,cx-77+t2,y+4),fill=hexc('9c3a30'));d.line((cx-86+t2,y+4,cx-77+t2,y-5),fill=hexc('9c3a30'))
        ctext(im,cx,y-1,t,'9c3a30' if i==0 else '4a2e20',False)
        if i: 
            for q in range(cx-60,cx+60,6): d.point((q,y+12),fill=hexc('8f713f'))
    ctext(im,cx,308,'Play with a friend on this PC','7a5a3a',False);text(im,14,H-20,'Early alpha 0.10','5b3a28',False)
if __name__=='__main__':
    im=chart();im.save('/tmp/w/chart.png');menuc(im);save(im,'look-c')
