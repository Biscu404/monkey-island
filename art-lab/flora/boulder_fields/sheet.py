import os,glob
from PIL import Image,ImageDraw
H=os.path.dirname(os.path.abspath(__file__))
rows=[['red_moss_a','red_moss_b','red_moss_c'],['rock_daisy_a','rock_daisy_b','rock_daisy_c'],['cushion_moss_a','cushion_moss_b','cushion_moss_c'],['prickly_pear_a','prickly_pear_b','prickly_pear_c'],['lichen_a','lichen_b','wild_footprint'],['red_moss_2','red_moss_3','rock_daisy_2','cushion_moss_2','cushion_moss_3','prickly_pear_2','lichen_2','lichen_3']]
G=(0x8f,0x98,0x92,255);S=Image.new('RGBA',(130,110),G);y=2
for r in rows:
    x=2;h=0
    for n in r:
        i=Image.open(os.path.join(H,n+'.png')).convert('RGBA');S.alpha_composite(i,(x,y));x+=(40 if len(r)<4 else i.width+3);h=max(h,i.height)
    y+=h+3
S=S.crop((0,0,130,y));S.resize((S.width*8,S.height*8),0).save(os.path.join(H,'sheet.png'))
