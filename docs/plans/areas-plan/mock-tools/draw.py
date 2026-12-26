from regions import *
from PIL import ImageFont,ImageFilter
k=.13; idx=classify(.05)
def up(m,W,H): return np.array(Image.fromarray((m*255).astype('u1')).resize((W,H),Image.BICUBIC).filter(ImageFilter.GaussianBlur(3)))
im,f=base(k); W,H=im.size; base_im=im
g=np.array(Image.fromarray(grid(k)*255).resize((W,H)))>127
sc=np.stack([up(idx==i,W,H) for i in range(len(names))]); win=sc.argmax(0)
col=np.array([R[n][0] for n in names],'u1')[win]
a=np.array(im); a[g]=col[g]
e=np.zeros_like(win,bool); e[:,1:]|=win[:,1:]!=win[:,:-1]; e[1:]|=win[1:]!=win[:-1]
e=np.array(Image.fromarray((e&g).astype('u1')*255).filter(ImageFilter.MaxFilter(3)))>0
a[e&g]=(a[e&g]*.72).astype('u1')
# outside sector darker
A=Image.new('L',(W,H),0); ImageDraw.Draw(A).polygon(f(area),fill=1); out=np.array(A)==0; a[out]=(a[out]*.45).astype('u1')
im=Image.fromarray(a); d=ImageDraw.Draw(im)
P={p['n']:p for p in json.load(open('/mnt/project-files/forest-plan/forest-patches.json'))}
FC={'leafy':(30,64,36),'pine':(28,66,72),'pale':(150,160,104),'palm':(150,150,62),'broken':(112,80,62)}
plan={1:('pale',1),4:('pale',1),15:('pale',1),2:('pine',1),3:('pine',1.25),11:('pine',1),12:('pine',1.3),6:('leafy',1),7:('leafy',1),16:('leafy',1),5:('broken',1),13:('palm',1.2),17:('palm',1.2)}
SHIFT={2:(700,-100),3:(150,-650),16:(-650,-150)}
rng=np.random.default_rng(3)
def blob(poly,fam):
    m=Image.new('L',(W,H),0); ImageDraw.Draw(m).polygon(poly,fill=255); mm=(np.array(m)>0)&g
    n=nz((H,W),5,7)>0.08; aa=np.array(im); c=np.array(FC[fam]); aa[mm]=c; aa[mm&n]=np.minimum(c*1.22+8,255); 
    return Image.fromarray(aa.astype('u1'))
sg=[pts(p) for p in polys('FORESTS')][2]; im=blob(f(sg),'leafy')
tot=0
def ar(p): x,y=np.array(p).T; return abs(np.dot(x,np.roll(y,1))-np.dot(y,np.roll(x,1)))/2
land=grid(.05).sum()/.05**2
for n,(fam,s) in plan.items():
    c=P[n]['c']; sh=SHIFT.get(n,(0,0)); q=[(c[0]+sh[0]+(x-c[0])*s,c[1]+sh[1]+(y-c[1])*s) for x,y in P[n]['poly']]; tot+=ar(q); im=blob(f(q),fam)
print('forest share: grove',ar(sg)/land,'old17',sum(ar(p['poly']) for p in P.values())/land,'new',tot/land)
d=ImageDraw.Draw(im); d.line(f(border),fill=(197,63,50),width=4)
F=lambda s:ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',s)
ART='/mnt/project-files/landmarks-plan/art/'
MOVE={'mushroom_ring':(8300,13250),'stone_heads':(6900,9900),'sun_stones':(9450,10750),'lonely_door':(10300,13450),'giant_hand':(3750,11550),'straw_man':(10050,12150),'shark_jaw':(3650,14600),'standing_boat':(4500,12900),'cairn':(5650,12500),'eye_rock':(5450,11150),'umbrella':(7000,14950)}
allm={**{n:BIG[n] for n in BIG},'cairn':0,'eye_rock':0,'umbrella':0}
for n,p in allm.items():
    p=MOVE.get(n,p); t=Image.open(ART+n+'.png').convert('RGBA'); s=62/max(t.size); t=t.resize((int(t.width*s),int(t.height*s)),Image.NEAREST); x,y=f([p])[0]; im.paste(t,(int(x-t.width/2),int(y-t.height/2)),t)
G='/home/user/monkey-island/art/landmarks/'
for n,p in {'lone_tree':OLD['lone tree'],'old_camp':OLD['old camp'],'whale_skeleton':OLD['whale bones']}.items():
    t=Image.open(G+n+'.png').convert('RGBA'); s=72/max(t.size); t=t.resize((int(t.width*s),int(t.height*s)),Image.NEAREST); x,y=f([p])[0]; im.paste(t,(int(x-t.width/2),int(y-t.height/2)),t)
d=ImageDraw.Draw(im)
L={'Pale Wood':(7300,9550),'Lakeside':(11300,10350),'Berry Meadow':(8600,11500),'Gold Plains':(10450,12650),'The Pines':(12420,12900),'Old Forest':(7450,12400),'Boulder Fields':(5750,11800),'White Sands':(2650,12050),'Crab Rocks':(3000,13950),'Palm Coast':(7600,14100),'Broken Wood':(10700,14250)}
for n,p in L.items():
    x,y=f([p])[0]; d.text((x,y),n,font=F(27),fill='white',stroke_width=4,stroke_fill=(20,24,20),anchor='mm')
for i,(n,p) in enumerate(starts.items()):
    x,y=f([p])[0]; d.ellipse((x-12,y-12,x+12,y+12),fill=(255,222,120),outline=(20,24,20),width=3); d.text((x,y),str(i+1),font=F(15),fill=(20,24,20),anchor='mm')
x,y=f([(1000,15450)])[0]; mw=60*173/S*k; d.line([(x+20,y),(x+20+mw,y)],fill='white',width=5); d.text((x+20,y-30),'1 minute of walking',font=F(18),fill='white')
im.crop((0,0,W,int((15800-Y0)*k))).save('/tmp/w/map.png')
# metrics
at=lambda x,y:names[idx[int((y-Y0)*.05),int((x-X0)*.05)]]
print({n:at(*p) for n,p in starts.items()}); print({n:at(*MOVE.get(n,p)) for n,p in BIG.items()}); print({n:at(*P[n]['c']) for n in P})
for i,n in enumerate(names): print(n,f'{(idx==i).sum()/(idx>=0).sum():.1%}',round(math.sqrt((idx==i).sum())/.05*S/173),'s')
yy,xx=np.nonzero(idx>=0); X=xx/.05+X0; Y=yy/.05+Y0
circ=[(10827,15189,1400),(8409,11303,1300),(7253,12878,1200),(11835,8700,1400),(3400,9900,1600),(3000,14400,1500),(12193,11723,1900),(11088,12600,1900)]
c=np.zeros(len(X),bool)
for a_,b_,r in circ: c|=(X-a_)**2+(Y-b_)**2<r*r
vis=lambda D: np.logical_or.reduce([(abs(X-p[0])*S<427)&(abs(Y-p[1])*S<240) for p in D]).mean()
print('own mix today',c.mean(),'screen shows landmark: 6 ->',vis(list(OLD.values())),' 18 ->',vis(list(OLD.values())+list(BIG.values())),'30',vis(list(OLD.values())+list(BIG.values())+list(SMALL.values())))
json.dump({'unit':'plan units (x MAP_SCALE)','seeds':{n:R[n][1] for n in names},'forests':{str(n):{'family':v[0],'grow':v[1],'shift':SHIFT.get(n,(0,0))} for n,v in plan.items()},'removed_forests':[8,9,10,14],'landmarks_moved':MOVE},open('/tmp/w/regions.json','w'),indent=1)

from collections import OrderedDict
lut=np.array([R[n][0] for n in names]+[(0,0,0)],'u1'); small=idx[::2,::2]   # one pixel = 40 plan units
Image.fromarray(lut[small]).save('/tmp/w/area-map.png'); print(small.shape)
json.dump({'image':'area-map.png','origin':[X0,Y0],'pixel':40,'colours':{n:R[n][0] for n in names}},open('/tmp/w/area-map.json','w'),indent=1)
S0=[q for q in starts.items()]
