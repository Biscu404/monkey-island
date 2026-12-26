"""Quick look: every option large on its ground, plus silhouettes. python -I peek.py out.png"""
import os,sys
from PIL import Image,ImageDraw
H=os.path.dirname(os.path.abspath(__file__))
def p(n): return Image.open(os.path.join(H,n+'.png')).convert('RGBA')
old=['heliconia','bromeliad','glow_shroom','morpho','leaf_ant']; pale=['swamp_orchid','water_fern','bark_curls','woodpecker','white_moth']
S=Image.new('RGBA',(1500,1500),(30,30,30,255)); d=ImageDraw.Draw(S); y=0
for n in old+pale:
    g=(0x4c,0x66,0x40,255) if n in old else (0xa3,0xb2,0x72,255)
    ims=[p(n+'_'+l) for l in 'abc']; h=max(i.height for i in ims)*6+12
    if n=='morpho' or n=='leaf_ant' or n=='white_moth': h=max(h,70)
    S.paste(g,(0,y,1500,y+h)); d.text((2,y+2),n,fill='white'); x=90
    for i in ims:
        S.alpha_composite(i.resize((i.width*6,i.height*6),0),(x,y+6)); x+=i.width*6+20
    for i in ims: # real size and silhouette
        k=2 if n=='woodpecker' else 3
        b=i.resize((i.width*k,i.height*k),0); S.alpha_composite(b,(x+20,y+6))
        sil=Image.new('RGBA',b.size,(0,0,0,255)); S.paste(sil,(x+400,y+6),b.getchannel('A').point(lambda a:255 if a>200 else 0)); x+=b.width+14
    y+=h+4
S.crop((0,0,1500,y)).save(sys.argv[1])
x=0
W=Image.new('RGBA',(520,130),(0x4c,0x66,0x40,255))
for n in ['wild_stone_head','wild_ghost','bromeliad_top_1','glow_shroom_a_night','heliconia_2','heliconia_3','swamp_orchid_2','water_fern_2','water_fern_3','woodpecker_knock2','woodpecker_fly1','woodpecker_fly2','morpho_2','morpho_3']:
    i=p(n)
    if x+i.width>520: break
    W.alpha_composite(i,(x,40-i.height)); x+=i.width+4
W.crop((0,0,520,44)).resize((520*6//2*1,44*3),0).save(sys.argv[1].replace('.png','2.png'))
