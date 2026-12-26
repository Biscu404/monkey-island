from a import *
def clearing(still=False):
    g=op('art/ground.png').resize((400,400),0);im=Image.new('RGBA',(W,H));
    from PIL import ImageOps
    n=noise(21,[(70,1),(22,.6),(7,.35)]);B=bay();pal=np.array([hexc(c) for c in ('4c6a36','567640','62824a','6f8d50')])
    im=Image.fromarray(pal[np.floor(np.interp(n,[-.5,-.15,.15,.5],[0,1,2,3])+B*.7).clip(0,3).astype(int)].astype('uint8')).convert('RGBA')
    for n in ('dark_grass_1','dark_grass_2','dry_grass_patch_1'):
        r=np.random.default_rng(len(n)*7+ord(n[-1]))
        for _ in range(3): put(im,f'art/ground/{n}.png',int(r.integers(120,480)),int(r.integers(120,300)))
    P='art/wreck/A_island_hopper/'
    ell(im,470,176,64,16,(10,20,10),120);put(im,P+'body_smoulder.png',410,112)
    ell(im,574,214,40,10,(10,20,10),120);put(im,P+'tail.png',528,126)
    r=np.random.default_rng(12);pl=['fern_1','fern_2','big_leaf_1','big_leaf_2','tall_grass_1','tall_grass_3','flowers_white','flowers_yellow','grass_low_1','grass_low_2','ground_leaf_1','bush_large_1']
    for _ in range(46):
        x,y=int(r.integers(20,610)),int(r.integers(110,330))
        if (260<x<430 and y>190) or (400<x<600 and 110<y<220): continue
        put(im,f'art/plants/{pl[r.integers(len(pl))]}.png',x,y)
    for p,x,y in (('art/wood/fallen_log_1.png',300,284),('art/wood/fallen_log_2.png',420,270),('art/debris/suitcase_open.png',470,236),('art/things/crate.png',500,232),('art/things/crate.png',512,235),('art/rocks/rock_group_1.png',560,262),('art/debris/seats.png',444,212)): put(im,p,x,y)
    now=op(U+'1-character/now.png')
    for x,y,c in ((318,262,None),(436,250,(150,190,255)),(404,218,(255,215,140))):
        ell(im,x+6,y+17,7,2);im.alpha_composite(tint(now,c) if c else now,(x,y))
    im.alpha_composite(op('art/builds/campfire_%s.png'%('out' if still else 'lit')),(362,250))
    can=Image.open('/mnt/project-files/itch/backgrounds/A-jungle.png').convert('RGBA').resize((480,270),0)
    c2=Image.new('RGBA',(W,H))
    for x in (0,480):
        for y in (0,270): c2.paste(can,(x,y))
    yy,xx=np.mgrid[0:H,0:W].astype(float)
    v=((xx-400)/262)**2+((yy-218)/132)**2+noise(3,[(44,.75),(18,.4)])
    a=np.array(c2);a[...,3]=np.where(v>1.12,255,0);c2=Image.fromarray(a)
    s=Image.new('RGBA',(W,H),(6,14,16,0));s.putalpha(c2.getchannel('A').point(lambda q:q*130//255))
    im.alpha_composite(s,(0,9)) ;im.alpha_composite(c2)
    # night, as in the Esc menu: dithered steps, warm round the fire
    q=np.array(im)[...,:3].astype(float);B=bay();fx,fy=374,262
    warm=np.clip(1-np.hypot(xx-fx,(yy-fy)*1.25)/235,0,1);warm=np.floor(warm*7+B)/7
    lum=q.mean(2,keepdims=True)
    night=(q*.45+lum*.55)*np.array([.36,.46,.64])+np.array([3,7,20])
    day=q*np.array([1.42,1.05,.68])+np.array([14,4,0])
    o=night*(1-warm[...,None])+day*warm[...,None]
    im=Image.fromarray(o.clip(0,255).astype('uint8')).convert('RGBA')
    if still: im.alpha_composite(op('art/builds/campfire_out.png'),(362,250));return im
    im.alpha_composite(op('art/builds/campfire_lit.png'),(362,250))
    r=np.random.default_rng(1)
    for i in range(16):
        x,y=int(374+r.normal(0,14)),int(250-r.integers(4,80));c=(255,190,90,255) if i%2 else (240,120,50,255)
        im.putpixel((x,y),c);im.putpixel((x,y+1),c)
    for i in range(14):
        x,y=int(r.integers(210,620)),int(r.integers(90,340));im.putpixel((x,y),(214,240,140,255))
    return im
def menub(im):
    L=logo(ramp=('ffe9b0','f7bd6b','e07f3c'),drop=(8,10,24,255));x,w=34,172
    im.alpha_composite(L,(18,16))
    cx=18+L.width//2;x=cx-w//2
    y=128
    for rx in (x+15,x+w-19):
        for Y in range(100,y+124,8): im.alpha_composite(ROPE,(rx,Y))
    p=nine(PAPER,4,w,32);shadow(im,p,x,y-10);im.alpha_composite(p,(x,y-10))
    text(im,x+8,y-8,'Your name','7a6450',False);d=ImageDraw.Draw(im);d.rectangle((x+7,y+4,x+w-8,y+17),fill=(240,226,196),outline=hexc('7a5236'));text(im,x+11,y+4,'Biscu','3b2f2f',False)
    for i,(t,h) in enumerate((('Wake up on the island',1),('Practise alone',0),('Settings',0),('Leave',0))): button(im,x,y+30+i*31,w,t,bool(h))
    ctext(im,cx,y+164,'Play with a friend on this PC');text(im,6,H-16,'Early alpha 0.10')
if __name__=='__main__':
    im=clearing();im.save('/tmp/w/night.png');menub(im);save(im,'look-b')
