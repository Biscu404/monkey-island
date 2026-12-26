import os
from sheet import sand,H,A
from PIL import Image,ImageOps
import walk as K
im=lambda n:Image.open(f'{H}/{n}.png').convert('RGBA'); me=Image.open(A+'/me.png').convert('RGBA')
g=Image.open(H+'/page/ground_a.png').convert('RGB')
def sh(b,i,x,y,low=False):          # the same shadow as in the field
    i=K.clean(i); s,sx,sy=K.shade(i,i.width/2,i.getbbox()[3],'low' if low else 'cast'); q=Image.new('RGBA',s.size,(0,0,0,0)); q.putalpha(s.split()[3].point(lambda v:66 if v else 0))
    l=Image.new('RGBA',b.size); l.paste(q,(x+sx,y+sy)); b.alpha_composite(l); b.alpha_composite(i,(x,y))
def boulder(k,over=None,dx=0,dy=0,p=None):  # one game boulder with something on it
    r=K.RK[k]; c=Image.new('RGBA',(r.width+16,r.height+12)); c.alpha_composite(r,(8,10))
    if p: c.alpha_composite(K.paint(r,p[0],p[1]),(8,10))
    if over: c.alpha_composite(K.own(over),(8+dx,10+dy))
    return c.crop(c.getbbox())
JUN=boulder('L3','juniper_top',-1,-4)
P={'red_moss_a':(im('red_moss_a'),1),'red_moss_b':(im('red_moss_b'),1),'red_moss_c':(boulder('L2',p=('c',90)),0),
 'daisy_a':(im('daisy_a'),0),'daisy_b':(im('daisy_b'),0),'daisy_c':(boulder('L1','daisy_c',10,3),0),
 'moss_a':(im('moss_a'),0),'moss_b':(im('moss_b'),0),'moss_c':(im('moss_c'),1),
 'cactus_a':(im('cactus_a'),0),'cactus_b':(im('cactus_b'),0),'cactus_c':(im('cactus_c'),1)}
def big(i,low,out,w=56,h=36):
    b=sand(w,h,'8f9c79').convert('RGBA'); sh(b,i,(w-i.width)//2-2,(h-i.height)//2,low); b.resize((w*16,h*16),0).convert('RGB').save(f'{H}/page/{out}.png')
if __name__=='__main__':
    for k in('red_moss','daisy','moss','cactus'):
        for c in 'abc': big(*P[k+'_'+c],k+'_'+c)
        b=sand(240,34,'8f9c79').convert('RGBA'); sh(b,me.crop(me.getbbox()),8,31-me.getbbox()[3]+me.getbbox()[1]); x=34
        for c in 'abc': i,l=P[k+'_'+c]; sh(b,i,x,31-i.height,l); x+=i.width+14
        b.resize((960,136),0).convert('RGB').save(f'{H}/page/{k}_size.png')
    for new,old in(('red_moss','red_moss'),('rock_daisy','daisy'),('cushion_moss','moss'),('prickly_pear','cactus')):
        for n,c in enumerate('abc',1): P[f'{old}_{c}'][0].save(f'{H}/{new}_{n}.png')
    for o in 'ab': big(boulder('L1',p=(o,sum(map(ord,'L1'))+3)),0,'lich_'+o)
    big(boulder('L1'),0,'lich_n'); big(JUN,0,'juniper'); big(im('silver_sword'),0,'silver',72,46)
    for m in 'abc': Image.open(f'{H}/page/ground_{m}.png').convert('RGB').crop((330,300,570,475)).resize((960,700),0).quantize(255,dither=0).save(f'{H}/page/field_{m}.png')
    S=3; r=Image.new('RGBA',(346,46)); b=sand(346,46,'8f9c79').convert('RGBA'); x=4
    for i,l in[(K.RK['G1'],0),P['red_moss_a'],(im('src/ref/tall_grass_1'),0),P['daisy_a'],(im('src/ref/fern_1'),0),P['moss_b'],P['cactus_a'],(im('src/ref/flint'),1),(JUN,0),(im('src/ref/berry_ripe'),0),(im('silver_sword'),0)]:
        i=K.clean(i); i=i.crop(i.getbbox()); sh(b,i,x,43-i.height,l); x+=i.width+5
    print('set width',x); b=b.resize((346*S,46*S),0).convert('RGB'); o=Image.new('RGB',(b.width,b.height*2)); o.paste(b,(0,0)); o.paste(ImageOps.grayscale(b).convert('RGB'),(0,b.height)); o.save(H+'/page/set.png')
