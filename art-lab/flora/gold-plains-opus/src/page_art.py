# option pictures for the page, plus the numbered final files for the build chat
from sheet import sand,H,A
from PIL import Image,ImageOps
import walk as K
im=lambda n:Image.open(f'{H}/{n}.png').convert('RGBA'); me=Image.open(A+'/me.png').convert('RGBA'); me=me.crop(me.getbbox())
GOLD,GREEN,DRY,WATER,NIGHT='c2b468','6f9a5c','a87f56','4a8080','2a3440'
def lay(b,s,x,y,k): q=Image.new('RGBA',s.size,(0,0,0,0)); q.putalpha(s.split()[3].point(lambda v:k if v else 0)); l=Image.new('RGBA',b.size); l.paste(q,(x,y)); b.alpha_composite(l)
def sh(b,i,x,y,bug=False,low=False,lift=3):
    if bug: lay(b,i,x+2,y+lift,55)
    else: j=K.clean(i); s,sx,sy=K.shade(j,j.width/2,j.getbbox()[3],'low' if low else 'cast'); lay(b,s,x+sx,y+sy,66)
    b.alpha_composite(i,(x,y))
def bg(w,h,c):
    if c==WATER: return Image.new('RGBA',(w,h),K.rgb_(c))
    return sand(w,h,c).convert('RGBA')
K.rgb_=lambda h:tuple(int(h[i:i+2],16) for i in(0,2,4))+(255,)
SET=dict(red=(['red_%s'],GOLD,0),beard=(['beard_%s'],GOLD,0),mound=(['mound_%s'],DRY,0),
 gold=(['gold_butterfly_%s_1','gold_butterfly_%s_3'],GOLD,1),blue=(['blue_butterfly_%s_1','blue_butterfly_%s_3'],GREEN,1),white=(['white_butterfly_%s_1','white_butterfly_%s_3'],GREEN,1),
 hop=(['grasshopper_%s_1','grasshopper_%s_2'],GOLD,1),drag=(['blue_dragonfly_%s_u1','blue_dragonfly_%s_d1'],GREEN,1),damsel=(['damselfly_%s_u1','damselfly_%s_d1'],GREEN,1),water=(['strider_%s'],WATER,1))
def big(names,c,bug,out,w=None,h=None):
    w,h=(w,h) if w else (40,24) if bug else (56,38); b=bg(w,h,c); P=[im(n) for n in names]; x=(w-sum(p.width for p in P)-5*(len(P)-1))//2
    for p in P: sh(b,p,x,(h-p.height)//2-(1 if bug else 0),bug,out=='red_c',2 if c==WATER else 4); x+=p.width+5
    b.resize((w*20 if bug else w*16,h*20 if bug else h*16),0).convert('RGB').save(f'{H}/page/{out}.png')
def row(c,items,out,h=38,s=4,gap=12,grey=False,x0=8):
    P=[(im(n) if isinstance(n,str) else n,b) for n,b in items]; w=x0*2+sum(p.width+gap for p,_ in P); b=bg(w,h,c); x=x0
    for p,g in P: sh(b,p,x,h-4-p.height-(8 if g else 0),g,lift=8 if g and c!=WATER else 2); x+=p.width+gap
    b=b.resize((w*s,h*s),0).convert('RGB')
    if grey: o=Image.new('RGB',(b.width,b.height*2)); o.paste(b,(0,0)); o.paste(ImageOps.grayscale(b).convert('RGB'),(0,b.height)); b=o
    b.save(f'{H}/page/{out}.png')
if __name__=='__main__':
    for k,(N,c,g) in SET.items():
        for v in 'abc': big([n%v for n in N],c,g,k+'_'+v)
        row(c,[(me,0)]+[(N[0]%v,g) for v in 'abc'],k+'_size',38 if k!='water' else 26)
    for v in 'ab':                          # fireflies: at dusk, with their glow
        w,h=40,24; b=sand(w,h,'6f9a5c').convert('RGBA'); b=Image.blend(b,Image.new('RGBA',b.size,(13,23,54,255)),.62); p=im('firefly_'+v); b=b.resize((w*20,h*20),0); r=9 if v=='a' else 12
        px=b.load()
        for y in range(h*20):
            for x in range(w*20):
                d=((x//20+.5-w/2)**2+(y//20+.5-h/2-1)**2)**.5/r
                if d<1: q=(1-d)**1.7*.7; c=px[x,y]; px[x,y]=tuple(min(255,int(c[i]+(246,244,140)[i]*q)) for i in range(3))+(255,)
        p=p.resize((p.width*20,p.height*20),0); b.alpha_composite(p,((w*20-p.width)//40*20,(h*20-p.height)//40*20)); b.convert('RGB').save(f'{H}/page/fire_{v}.png')
    big(['velvet','velvet2'],GOLD,0,'velvet'); big(['tumble_1','tumble_3'],GOLD,0,'tumble'); big(['dragonfly_brown_u1','dragonfly_green_u1','dragonfly_copper_u1','dragonfly_violet_u1'],GREEN,1,'other',72,24)
    r=lambda n:K.clean(im('src/ref/'+n)).crop(K.clean(im('src/ref/'+n)).getbbox())
    row(GOLD,[(me,0),(r('tall_grass_1'),0),('red_a',0),('beard_a',0),(r('fern_1'),0),('velvet',0),('mound_a',0),(r('rock_group_1'),0),('tumble_1',0),('gold_butterfly_a_1',1),('grasshopper_a_1',0),(r('berry_ripe'),0),('blue_dragonfly_a_u1',1)],'set',44,3,6,True,5)
    import shutil,os                        # numbered files for the build chat
    F=H+'/final'; os.makedirs(F,exist_ok=True); L=[]
    def out(new,L0):
        for n,o in enumerate(L0,1): shutil.copy(f'{H}/{o}.png',f'{F}/{new}_{n}.png'); L.append(f'{new}_{n}')
    out('red_grass_a',['red_a','red_a2','red_a3']); out('red_grass_b',['red_b','red_b2']); out('red_grass_c',['red_c','red_c2']); out('beard_grass_a',['beard_a','beard_a2','beard_a3']); out('beard_grass_b',['beard_b','beard_b2']); out('beard_grass_c',['beard_c','beard_c2'])
    out('termite_mound_a',['mound_a','mound_a2','mound_a3']); out('termite_mound_b',['mound_b','mound_b2']); out('termite_mound_c',['mound_c','mound_c2']); out('velvet_leaf',['velvet','velvet2']); out('tumbleweed',[f'tumble_{i}' for i in(1,2,3,4)])
    from bugs import OUT
    for n in OUT: m=n.replace('strider_a','water_strider').replace('strider_b','water_boatman').replace('strider_c','whirligig_beetle'); shutil.copy(f'{H}/{n}.png',f'{F}/{m}.png'); L.append(m)
    open(H+'/check/final.txt','w').write(','.join(L)); print(len(L),'final files')
