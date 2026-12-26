import os
from sheet import sand,H
from PIL import Image
os.makedirs(H+'/page',exist_ok=True)
im=lambda n:Image.open(f'{H}/{n}.png').convert('RGBA')
me=Image.open(r'D:\Monkey Island\art-lab\1-character\now.png').convert('RGBA')
for k,o in {'sea_oats':'abc','salt_cushion':'abc','white_glory':'abc','wrack_line':'ab'}.items():
    im(k+'_a').save(f'{H}/{k}_1.png')
    names=[f'{k}_{c}' for c in o]
    for n in names:
        i=im(n); b=sand(64,30).convert('RGBA'); b.alpha_composite(i,((64-i.width)//2,28-i.height if i.height>13 else (32-i.height)//2)); b.resize((768,360),0).convert('RGB').save(f'{H}/page/{n}.png')
    b=sand(240,34).convert('RGBA'); b.alpha_composite(me,(8,12)); x=34
    for n in names: i=im(n); b.alpha_composite(i,(x,30-i.height)); x+=i.width+12
    b.resize((720,102),0).convert('RGB').save(f'{H}/page/{k}_size.png')
i=im('wild_spider_lily'); b=sand(64,30).convert('RGBA'); b.alpha_composite(i,(16,10)); b.resize((768,360),0).convert('RGB').save(H+'/page/lily.png')
for n in('scene','scene_grey'): Image.open(f'{H}/{n}.png').quantize(255,dither=0).save(f'{H}/page/{n}.png')
