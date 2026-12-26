import os
from sheet import sand,H,A
from PIL import Image,ImageOps
im=lambda n:Image.open(f'{H}/{n}.png').convert('RGBA')
me=Image.open(r'D:\Monkey Island\art-lab\1-character\now.png').convert('RGBA')
def big(n,out,w=72,h=40):
    i=im(n); b=sand(w,h).convert('RGBA'); b.alpha_composite(i,((w-i.width)//2,(h-i.height)//2)); b.resize((w*12,h*12),0).convert('RGB').save(f'{H}/page/{out}.png')
for k in('spider_lily','sea_grape','beach_sunflower','beach_vine'):
    im(k+'_a').save(f'{H}/{k}_1.png'); names=[f'{k}_{c}' for c in 'abc']
    for n in names: big(n,n)
    b=sand(240,44).convert('RGBA'); b.alpha_composite(me,(8,42-me.height)); x=34
    for n in names: i=im(n); b.alpha_composite(i,(x,42-i.height)); x+=i.width+12
    b.resize((720,132),0).convert('RGB').save(f'{H}/page/{k}_size.png')
big('beach_sunflower_d','beach_sunflower_new'); big('beach_sunflower_d2','beach_sunflower_new2'); 
b=sand(240,44).convert('RGBA'); b.alpha_composite(me,(8,42-me.height)); x=34
for n in('d','d2','d3','d4','a'): i=im('beach_sunflower_'+n); b.alpha_composite(i,(x,42-i.height)); x+=i.width+8
b.resize((720,132),0).convert('RGB').save(f'{H}/page/beach_sunflower_size.png')
for k,w,h in(('1',72,64),('2',72,64),('3',72,64),('4',84,78)): big('stilt_palm_'+k,'stilt_'+k,w,h)
b=sand(300,82).convert('RGBA'); b.alpha_composite(me,(8,78-me.height)); x=32
for k in '3214': i=im('stilt_palm_'+k); b.alpha_composite(i,(x,80-i.height)); x+=i.width+6
b.resize((900,246),0).convert('RGB').save(f'{H}/page/stilt_size.png')
# one set with the game's own pieces? colour above, grey below
L=[A+'/rocks/rock_group_1',H+'/sea_grape_1',A+'/plants/berry_ripe',H+'/spider_lily_1',A+'/plants/tall_grass_1',H+'/beach_sunflower_d',A+'/plants/bush_large_1',H+'/beach_vine_2',A+'/plants/fern_1']
b=sand(364,40).convert('RGBA'); x=4
for f in L: i=Image.open(f+'.png').convert('RGBA'); b.alpha_composite(i,(x,38-i.height)); x+=i.width+6
b=b.convert('RGB'); o=Image.new('RGB',(364,80)); o.paste(b,(0,0)); o.paste(ImageOps.grayscale(b).convert('RGB'),(0,40)); o.resize((1456,320),0).save(H+'/page/set.png')
