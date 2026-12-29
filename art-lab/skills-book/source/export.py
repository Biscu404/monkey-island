# Cuts the book into the pictures the game needs (art/), then puts every page together from ONLY those pictures
# and the game's letters (pages/). compose() below is the exact layout for the build: 1 unit here = 2 in the game.
exec(open('paintings.py').read().split("if __name__=='__main__'")[0])
import os,sys
from PIL import ImageChops
ROOT=sys.argv[1]
for d in('art','pages'):os.makedirs(f'{ROOT}/{d}',exist_ok=True)
SKN=['survival']+SK
def put(im,name): im.save(f'{ROOT}/art/{name}.png')
def drawn(fn,box,seed=5):
    global RN
    RN=random.Random(seed);im=Image.new('RGBA',(W,H));fn(im);return im.crop(box)
def blank(k):
    im=book2(k);margin(im);underline(im,38,190,64);underline(im,334,580,54)
    if k=='survival':underline(im,334,580,220)
    rope(im);g=base();diff=ImageChops.difference(im.convert('RGB'),g.convert('RGB')).convert('L').point(lambda v:255 if v else 0)
    # outside the wooden board the game shows through
    ImageDraw.floodfill(diff,(0,0),128);ImageDraw.floodfill(diff,(639,0),128) if diff.getpixel((639,0))==0 else None;ImageDraw.floodfill(diff,(0,359),128) if diff.getpixel((0,359))==0 else None;ImageDraw.floodfill(diff,(639,359),128) if diff.getpixel((639,359))==0 else None
    im.putalpha(diff.point(lambda v:0 if v==128 else 255));return im
for k in SKN:put(blank(k),f'book_{k}')
for lv,_ in STAGES:put(stage(lv),f'camp_{lv:02d}')
for k in SK:put(painting(k).crop((26,60,310,232)),f'painting_{k}')
def ic(k):
    im=Image.new('RGBA',(20,20));icon(im,k,10,10);return im
for k in SK:put(ic(k),f'mark_{k}')
put(drawn(lambda im:ring(im,40,48,24,32,RUST,3,1.12),(0,0,80,96)),'ring_level_1')
put(drawn(lambda im:ring(im,50,48,37,32,RUST,3,1.12),(0,0,100,96)),'ring_level_2')
for n,rx in(('s',26),('m',38),('l',54)):put(drawn(lambda im:ring(im,60,20,rx,15,GREEN,1),(0,0,120,40)),f'ring_next_{n}')
put(drawn(lambda im:inkarrow(im,4,10),(0,0,28,20)),'arrow_green');put(drawn(lambda im:inkarrow(im,4,10,RUST),(0,0,28,20)),'arrow_rust')
put(drawn(lambda im:scrawl(im,(2,4),(162,4),INK,5),(0,0,166,9)),'xp_ink');put(drawn(lambda im:scrawl(im,(2,4),(162,4),PENCIL,1),(0,0,166,9)),'xp_line')
put(drawn(lambda im:scrawl(im,(1,4),(9,4),GREEN,5),(0,0,11,9)),'xp_tip');put(drawn(lambda im:scrawl(im,(2,3),(250,2),PENCIL,1),(0,0,252,6)),'row_line')

# ---------------------------------------------------------------- the layout
A_=lambda n:Image.open(f'{ROOT}/art/{n}.png').convert('RGBA')
def xpbar(im,x,y,share):          # x,y = left end, top of the 9 high strip
    im.alpha_composite(A_('xp_line'),(x,y));a=2+int(160*share);im.alpha_composite(A_('xp_ink').crop((0,0,a,9)),(x,y))
    if a+9<166:im.alpha_composite(A_('xp_tip'),(x+a-1,y))
def level(im,cx,n):
    r=A_(f'ring_level_{len(str(n))}');im.alpha_composite(r,(cx-r.width//2,246-48));text(im,cx-width(str(n))*2,218,str(n),CHAR,k=4);centre(im,cx,288,'level',INK)
def xprow(im,x,y,have,need):text(im,x,y,str(have),RUST,k=2);text(im,x+width(str(have))*2+6,y+7,f'of {need} XP',INK)
def compose(k,lv,data):
    im=base();im.alpha_composite(A_('book_'+k));T_=lambda *a,**b:text(im,*a,**b)
    if k=='survival':
        T_(38,24,'Survival',CHAR,k=3);T_(200,48,'my camp so far',SEP)
        im.alpha_composite(A_(f'camp_{lv//2*2:02d}'),(22,56));level(im,66,lv)
        if lv<40:xprow(im,108,218,*data['xp']);xpbar(im,108,242,data['xp'][0]/data['xp'][1])
        T_(108,256,f"{data['refill'][0]} things each refill",INK)
        if data['refill'][1]:T_(108,270,'%d at level %d'%data['refill'][1],GREEN)
        T_(108,288,f"If I die I keep {data['keep']}%",SEP)
        T_(40,310,'The camp changes as I do.',SOFT)
        T_(334,26,'What changed in me',CHAR,k=2);T_(334,192,'What my hands know',CHAR,k=2)
        for i,(n,cap) in enumerate(CAPS):
            x_=336+i%2*134;y_=66+i//2*40;a=val(cap,n,lv);T_(x_,y_,n,SEP);T_(x_,y_+15,a,CHAR)
            if lv<40:im.alpha_composite(A_('arrow_green'),(x_+width(a)+2,y_+12));T_(x_+width(a)+30,y_+15,val(cap,n,lv+1),GREEN)
        for i,s in enumerate(SK):
            x_=336+i%2*134;y_=230+i//2*27;im.alpha_composite(A_('mark_'+s),(x_-1,y_-2));T_(x_+22,y_+1,NAME[s],INK);T_(x_+96,y_-6,str(data['skills'][s]),CHAR,k=2)
        return im
    T_(38,24,NAME[k],CHAR,k=3);im.alpha_composite(A_('painting_'+k),(26,60));level(im,66,lv)
    y=234
    if k=='fighting':             # two bars, each with its own line for today
        for nm,l,have,need,day in data['bars']:
            T_(108,y-4,f'{nm} {l}',CHAR);right(im,298,y-4,f'{have} of {need} XP',RUST);xpbar(im,108,y+10,have/need);T_(108,y+20,day,SEP);y+=42
        T_(108,y,data['note'],INK)
    else:
        xprow(im,108,y,*data['xp']);xpbar(im,108,y+24,data['xp'][0]/data['xp'][1]);T_(108,y+36,data.get('day',''),SEP)
        if data.get('bonus'):T_(108,y+50,data['bonus'],GREEN)
        T_(108,y+66,data['note'][0],INK);T_(108,y+80,data['note'][1],INK)
    T_(334,26,f'Level {lv}',CHAR,k=2);x=334+width(f'Level {lv}')*2+8;im.alpha_composite(A_('arrow_green'),(x,30));T_(x+34,26,str(lv+1),GREEN,k=2)
    rows=data['rows'];step={3:84,4:66,5:53}[len(rows)]
    for i,(n,a,b,first) in enumerate(rows):
        y=66+i*step;T_(336,y,n,CHAR);right(im,586,y,f'first day {first}',SEP)
        T_(340,y+16,a,CHAR,k=2);im.alpha_composite(A_('arrow_rust'),(428,y+19));T_(476,y+16,b,GREEN,k=2)
        wb=width(b)*2;r=A_('ring_next_'+('s' if wb<=36 else 'm' if wb<=60 else 'l'));im.alpha_composite(r,(476+wb//2-60,y+9))
        if i<len(rows)-1:im.alpha_composite(A_('row_line'),(335,y+step-9))
    return im
FULL='Full XP for 1.4 more levels today'
# made-up survivor; the numbers are what tune.gd gives at these levels
D_=dict(
 foraging=(6,dict(xp=(120,200),day=FULL,note=('When I began I ate the','first thing I found.'),rows=[('Picking time','-12%','-14%','0%'),('Picked fruit stays fresh','+18%','+21%','0%'),('Luck','6%','7%','0%')])),
 fishing=(9,dict(xp=(190,275),day='82% XP. Full again in 5 h 10 min',note=('When I began, half my','casts came back empty.'),rows=[('Cast time','-18%','-20%','0%'),('Catch chance','68%','70%','50%'),('My fish stay fresh','+45%','+50%','0%')])),
 building=(4,dict(xp=(40,150),bonus='+30% XP for 12 min',note=('My first wall fell over','before I let go of it.'),rows=[('Felling time','-8%','-10%','0%'),("Breaking others' builds",'-8%','-10%','0%'),('My builds hold','+12%','+15%','0%')])),
 crafting=(3,dict(xp=(100,125),note=('My first axe came apart','on the first swing.'),rows=[('Uses of tools I make','+9%','+12%','0%'),('Chance a part is left','5%','6%','0%'),('My torches burn','+9%','+12%','0%')])),
 fighting=(5,dict(bars=[('Melee',5,60,175,FULL),('Ranged',2,30,100,'')],note='I used to swing blindly.',rows=[('Melee: harder hits','20%','24%','0%'),('Melee: ready again','-5%','-6%','0%'),('Ranged: harder hits','8%','12%','0%'),('Ranged: wind-up','-2%','-3%','0%'),('Stamina per strike','-8%','-9%','0%')])),
 defence=(2,dict(xp=(30,100),note=('When I began I flinched','at everything.'),rows=[('Shield covers','94 deg','96 deg','90 deg'),('Shield turns','+6%','+9%','0%'),('Block stamina','-3%','-5%','0%')])),
 sneaking=(1,dict(xp=(20,75),note=('Every twig on this island','used to give me away.'),rows=[('Sneak speed','51%','52%','50%'),('Seen from','157','154','160'),('Taking from a stash','-2%','-4%','0%')])))
KEEP=[(0,25),(5,25),(10,35),(20,42),(30,50),(40,55)]
def keep(l):
    for (a,p),(b,q) in zip(KEEP,KEEP[1:]):
        if l<=b:return round(p+(q-p)*(l-a)/(b-a))
def surv(lv):
    need=100+50*lv;got=5+sum(a<=lv for a in REFILL);n=[a for a in REFILL if a>lv]
    return dict(keep=keep(min(40,lv+.51)),xp=(round(need*.511),need),refill=(got,(got+1,n[0]) if n else None),skills={s:min(20,int(LV[s]*lv/7+.5)) for s in SK})
def out(im,n):im.convert('RGB').quantize(220,dither=0).save(f'{ROOT}/pages/{n}.png')
for lv in range(1,41):out(compose('survival',lv,surv(lv)),f'survival_{lv:02d}')
for k,(lv,d) in D_.items():out(compose(k,lv,d),k)
