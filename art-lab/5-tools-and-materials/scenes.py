import os,sys
from PIL import Image, ImageDraw
W="D:/Monkey Island/.claude/worktrees/overnight/art/"
beach=Image.open("../_reference/game-beach.png").convert("RGBA")
meadow=Image.open("../_reference/game-meadow-top-half.png").convert("RGBA")
plane=Image.open("../_reference/liked-plane-body.png").convert("RGBA")
sand=beach.crop((676,306,768,410)); grass=meadow.crop((548,300,608,390))
surv=beach.crop((617,306,663,371))
GROUPS=[("Axes","fire_axe flint_axe stone_axe"),("Knife, spear and digging stick","flint_knife flint_spear flint_spear_held digging_stick"),
("Fire things","torch torch_lit torch_burnt fire_bow fire_bow_worn tinder charcoal"),("Fishing and small tools","fishing_rod hook_rod snips red_claw rope_cutting"),
("Pens and head band","feather_white feather_red feather_blue pen pen_charcoal pen_red pen_quill head_band"),("Wood","branch log plank resin moss husk"),
("Leaf to rope","palm_leaf vine dry_grass fibre rope cloth"),("Stone, flint, steel and clay","stone flint steel clay"),("From animals","hide leather bone tusk fat")]
HAND=set("fire_axe flint_axe stone_axe flint_knife flint_spear flint_spear_held digging_stick torch torch_lit torch_burnt fishing_rod hook_rod snips rope_cutting pen pen_charcoal pen_red pen_quill".split())
def now(a):
    for d in("items","materials"):
        p=W+d+"/"+a+".png"
        if os.path.exists(p): return Image.open(p).convert("RGBA")
    raise Exception(a)
def spr(a,n): return now(a) if n==0 else Image.open(f"{a}_{n}.png").convert("RGBA")
def x2(s): return s.resize((s.width*2,s.height*2),Image.NEAREST)
def tile(t,w,h):
    im=Image.new("RGBA",(w,h))
    for x in range(0,w,t.width):
        for y in range(0,h,t.height): im.paste(t,(x,y))
    return im
def put(im,s,cx,base,shadow=True):
    b=s.getbbox(); s=x2(s.crop(b))
    if shadow:
        o=Image.new("RGBA",im.size,(0,0,0,0)); rw=max(14,s.width//2)
        ImageDraw.Draw(o).ellipse((cx-rw,base-5,cx+rw,base+5),fill=(30,25,20,70)); im.alpha_composite(o)
    im.alpha_composite(s,(cx-s.width//2,base-s.height+1))
def scene(a,n,t):
    im=tile(t,240,104); im.alpha_composite(surv,(2,31)); put(im,spr(a,n),82,90); im.alpha_composite(plane,(118,30)); return im
def figure(d,ox,oy):
    g=(128,128,128,255); k=(70,70,70,255)
    def r(x0,y0,x1,y1,c=g): d.rectangle((ox+x0*2,oy+y0*2,ox+x1*2+1,oy+y1*2+1),fill=c)
    r(4,0,9,6); r(3,7,10,16); r(1,8,2,15); r(11,8,12,11); r(12,11,13,13); r(14,13,15,14,(170,170,170,255)); r(4,17,6,25,k); r(8,17,10,25,k)
def extra(a,n):
    hand=a in HAND
    im=Image.new("RGBA",(280,104),(18,17,22,255)); d=ImageDraw.Draw(im); s=spr(a,n)
    d.rectangle((4,21,57,74),fill=(206,189,146,255),outline=(90,60,40,255))
    q=x2(s)
    if q.height>52 or q.width>52: q.thumbnail((52,52),Image.NEAREST)
    im.alpha_composite(q,(31-q.width//2,48-q.height//2))
    for i,t in enumerate((sand,grass)):
        c=tile(t,58,88); put(c,s,29,68,False) if max(s.size)<=28 else put(c,s,29,86,False); im.alpha_composite(c,(62+i*62,4))
    if hand:
        ox,oy=188,40; figure(d,ox,oy)
        tx,ty=(s.width*0.30,s.height*0.74)
        px=s.load(); gx,gy=min(((x,y) for y in range(s.height) for x in range(s.width) if px[x,y][3]>200),key=lambda p:(p[0]-tx)**2+(p[1]-ty)**2)
        over=Image.new("RGBA",im.size,(0,0,0,0)); 
        hx,hy=ox+30,oy+28
        big=Image.new("RGBA",(400,400),(0,0,0,0)); big.alpha_composite(im,(80,80)); big.alpha_composite(x2(s),(80+hx-gx*2-1,80+hy-gy*2-1)); im=big.crop((80,80,360,184))
        ImageDraw.Draw(im).rectangle((hx-1,hy+1,hx+1,hy+2),fill=(190,190,190,255))
    return im
if __name__=="__main__":
    names=[a for _,g in GROUPS for a in g.split()]
    for a in names:
        for n in range(7):
            scene(a,n,sand).save(f"cells/{a}_{n}_b.png",optimize=True); scene(a,n,grass).save(f"cells/{a}_{n}_m.png",optimize=True); extra(a,n).save(f"cells/{a}_{n}_x.png",optimize=True)
    out=sys.argv[1]
    for gi,(t,g) in enumerate(GROUPS):
        g=g.split()
        sh=Image.new("RGBA",(7*240,len(g)*200),(18,17,22,255))
        for i,a in enumerate(g):
            for n in range(7):
                sh.alpha_composite(Image.open(f"cells/{a}_{n}_b.png"),(n*240,i*200)); sh.alpha_composite(Image.open(f"cells/{a}_{n}_x.png"),(n*240,i*200+104))
            ImageDraw.Draw(sh).text((2,i*200+2),a,fill=(0,0,0,255))
        sh.save(f"{out}/g{gi}.png")
        blk=Image.new("RGBA",(len(g)*100+20,7*96),(230,225,210,255))
        for i,a in enumerate(g):
            for n in range(7):
                s=x2(x2(spr(a,n)))
                if s.width>96: s=s.resize((96,96),Image.NEAREST)
                k=Image.new("RGBA",s.size,(20,18,22,255)); blk.paste(k,(i*100+20,n*96),s.split()[3].point(lambda v:255 if v>100 else 0))
        for n in range(7): ImageDraw.Draw(blk).text((4,n*96+40),str(n),fill=(0,0,0,255))
        blk.save(f"cells/black{gi}.png",optimize=True)
