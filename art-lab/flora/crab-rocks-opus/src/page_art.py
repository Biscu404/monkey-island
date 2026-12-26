import os
from sheet import sand,H,A
from PIL import Image,ImageOps
import numpy as np
im=lambda n:Image.open(f'{H}/{n}.png').convert('RGBA'); R=H+'/src/ref/'
me=Image.open(r'D:\Monkey Island\art-lab\1-character\now.png').convert('RGBA')
g=Image.open(H+'/page/ground_a.png').convert('RGB'); wt=Image.open(A+'/water.png').convert('RGB')
def ledge(w,h,top,dry=False):                 # a piece of the shelf's edge above water, for the weed to hang from
    b=Image.new('RGB',(w,h)); pool=g.getpixel((560,372))
    for x in range(0,w,60): b.paste(g.crop((640,352,700,352+top)),(x,0))
    a=np.array(b); a[top:]=np.array(sand(w,h).convert('RGB'))[top:] if dry else (63,114,112); a[top:top+4]=(65,68,56); a[top+4:top+6]=(44,48,44); return Image.fromarray(a).convert('RGBA')
def sh(b,i,x,y,low):                # same soft shadow as on the coast
    m=i.split()[3].point(lambda v:255 if v>199 else 0); s=Image.new('RGBA',i.size,(0,0,0,66)); s.putalpha(m.point(lambda v:66 if v else 0))
    if low: b.alpha_composite(s,(x+1,y+1))
    b.alpha_composite(i,(x,y))
def big(n,out,w=72,h=40):
    i=n if not isinstance(n,str) else im(n); weed=out.startswith('pool'); pb=out=='sea_purslane_b'; b=ledge(w,h,14 if pb else 10,pb) if weed or pb else sand(w,h).convert('RGBA')
    sh(b,i,(w-i.width)//2,9 if weed or pb else (h-i.height)//2,weed or 'purslane' in out); b.resize((w*12,h*12),0).convert('RGB').save(f'{H}/page/{out}.png')
if __name__=='__main__':
    for k in('sea_purslane','glasswort','buttonwood','pool_weed'):
        im(k+'_a').save(f'{H}/{k}_1.png'); names=[f'{k}_{c}' for c in 'abc']
        for n in names: big(n,n,72,44)
        weed=k=='pool_weed'; pu=k=='sea_purslane'; b=ledge(240,44,20 if pu else 26,pu) if weed or pu else sand(240,44).convert('RGBA'); b.alpha_composite(me,(8,(24 if weed else 42)-me.height)); x=34
        for n in names: i=im(n); sh(b,i,x,25 if weed else {'a':25,'b':16,'c':3}[n[-1]] if pu else 42-i.height,weed or 'purslane' in n); x+=i.width+12
        b.resize((960,176),0).convert('RGB').save(f'{H}/page/{k}_size.png')
    big('sea_oxeye','oxeye'); big('crab_star','star')
    for m in 'abc': Image.open(f'{H}/page/ground_{m}.png').convert('RGB').crop((250,380,490,555)).resize((960,700),0).quantize(255,dither=0).save(f'{H}/page/sand_{m}.png')
    from walk import lichen,rf
    for o in 'abn': big(rf('rock_group_1') if o=='n' else lichen(rf('rock_group_1'),o,len('rock_group_1')+ord('1')%7),'lich_'+o)
    # one set with the game's own pieces? colour above, grey below
    crab=Image.open(R+'crab.png').convert('RGBA').crop((0,0,20,14)); S=3
    L=[R+'rock_group_1',H+'/sea_purslane_1',A+'/plants/berry_ripe',H+'/glasswort_1',A+'/plants/tall_grass_1',H+'/buttonwood_1',H+'/sea_oxeye','crab',A+'/plants/fern_1']
    b=sand(346,40).convert('RGBA').resize((346*S,40*S),0); x=4
    for f in L:
        if f=='crab': i=crab.resize((40,28),0); 
        else: i=Image.open(f+'.png').convert('RGBA'); i=i.resize((i.width*S,i.height*S),0)
        b.alpha_composite(i,(x*S,38*S-i.height)); x+=i.width//S+6
    print('set width',x)
    b=b.convert('RGB'); o=Image.new('RGB',(b.width,b.height*2)); o.paste(b,(0,0)); o.paste(ImageOps.grayscale(b).convert('RGB'),(0,b.height)); o.save(H+'/page/set.png')
