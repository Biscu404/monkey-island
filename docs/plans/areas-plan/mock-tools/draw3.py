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
plan={1:('pale',1),4:('pale',1),15:('pale',1),2:('pine',1),3:('pine',1.25),11:('pine',1),12:('pine',1.3),6:('leafy',1),7:('leafy',1),16:('leafy',1),5:('broken',.8),13:('palm',1.2),17:('palm',1.2)}
SHIFT={5:(1750,-20),2:(700,-100),3:(150,-650),16:(-650,-150)}
rng=np.random.default_rng(3)
def blob(poly,fam):
    m=Image.new('L',(W,H),0); ImageDraw.Draw(m).polygon(poly,fill=255); mm=(np.array(m)>0)&g
    n=nz((H,W),5,7)>0.08; aa=np.array(im); c=np.array(FC[fam]); aa[mm]=c; aa[mm&n]=np.minimum(c*1.22+8,255); 
    return Image.fromarray(aa.astype('u1'))
PONDS={'big1':((9000,11350),330,210,41),'big2':((12350,12750),300,230,43),'s1':((8050,12700),120,90,45),'s2':((5650,11150),120,85,47),'s3':((7150,9050),130,90,49),'s4':((3350,14150),110,75,51),'s5':((3600,14350),80,60,53)}

def EXTRA():
    global im
    a=np.array(im).copy(); yy,xx=np.mgrid[0:H,0:W]; X=xx/k+X0; Y=yy/k+Y0
    WAT=np.array((93,148,170)); 
    r=np.random.default_rng(11)
    def noise(sc,seed): return nz((H,W),sc*k,seed)
    lm=Image.new('L',(W,H)); ImageDraw.Draw(lm).polygon(f(pts(one('LAKE'))),fill=1); lm=np.array(lm)>0
    from scipy import ndimage as N
    sd=(N.distance_transform_edt(lm)-N.distance_transform_edt(~lm))/k
    w=sd+900*noise(620,21)+420*noise(230,22)
    inside=~out
    near=(abs(sd)<520)&inside
    lake=(w>0)
    isl=Image.new('L',(W,H)); ImageDraw.Draw(isl).polygon(f(pts(one('LAKE_ISLET'))),fill=1); isl=np.array(isl)>0
    landcol=np.array(R['Lakeside'][0]); pale=np.array(R['Pale Wood'][0])
    li=N.distance_transform_edt(~(g&~lm),return_distances=False,return_indices=True); base_c=col[li[0],li[1]]
    a[near&lake]=WAT; dry=near&~lake; a[dry]=base_c[dry]
    a[near&(abs(w)<45)]=(60,104,122); a[isl&inside]=(143,162,95)
    for n,(c,rx,ry,s) in PONDS.items():
        e=np.hypot((X-c[0])/rx,(Y-c[1])/ry)+1.1*nz((H,W),330*k,s)+.5*nz((H,W),130*k,s+1)
        a[e<1.18]=(a[e<1.18]*.72).astype('u1'); a[e<1]=WAT; a[e<.45]=(76,128,156)
    def mesa(cx,cy,rx,ry,s,cs):
        for (q,dy,c) in ((1.0,60,cs[0]),(.98,20,cs[1]),(.93,-15,cs[2]),(.8,-45,cs[3])):
            e=np.hypot((X-cx)/(rx*q),(Y-cy-dy)/(ry*q))+.5*nz((H,W),300*k,s); a[e<1]=c
        return
    mesa(10750,12020,470,270,31,((104,56,40),(168,92,58),(200,124,74),(226,170,104)))
    for (cx,cy) in ((5750,11850),(7200,11250),(7650,13900)): mesa(cx,cy,215,135,int(cx),((74,72,64),(112,108,98),(138,134,120),(176,188,130)))
    im=Image.fromarray(a.astype('u1'))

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
MOVE={'mushroom_ring':(8300,13350),'stone_heads':(6900,9900),'sun_stones':(9450,10750),'lonely_door':(10300,13450),'giant_hand':(3750,11550),'straw_man':(9850,12250),'shark_jaw':(3650,14600),'standing_boat':(4500,12900),'cairn':(5650,12500),'eye_rock':(4900,11600),'umbrella':(7000,14950)}
allm={**{n:BIG[n] for n in BIG},'cairn':0,'eye_rock':0,'umbrella':0}
for n,p in allm.items():
    p=MOVE.get(n,p); t=Image.open(ART+n+'.png').convert('RGBA'); s=62/max(t.size); t=t.resize((int(t.width*s),int(t.height*s)),Image.NEAREST); x,y=f([p])[0]; im.paste(t,(int(x-t.width/2),int(y-t.height/2)),t)
G='/home/user/monkey-island/art/landmarks/'
for n,p in {'lone_tree':OLD['lone tree'],'old_camp':OLD['old camp'],'whale_skeleton':OLD['whale bones']}.items():
    t=Image.open(G+n+'.png').convert('RGBA'); s=72/max(t.size); t=t.resize((int(t.width*s),int(t.height*s)),Image.NEAREST); x,y=f([p])[0]; im.paste(t,(int(x-t.width/2),int(y-t.height/2)),t)
d=ImageDraw.Draw(im)
# lake shore + ponds first
EXTRA()
d=ImageDraw.Draw(im)
L={'Pale Wood':(5900,9350),'Lakeside':(11300,10350),'Berry Meadow':(8500,10350),'Gold Plains':(10050,13200),'The Pines':(12200,11800),'Old Forest':(7450,12400),'Boulder Fields':(5600,10900),'White Sands':(2650,12050),'Crab Rocks':(3000,13800),'Palm Coast':(7300,14500),'Broken Wood':(11450,14650)}
for n,p in L.items():
    x,y=f([p])[0]; d.text((x,y),n,font=F(27),fill='white',stroke_width=4,stroke_fill=(20,24,20),anchor='mm')
starts={'a':(12270,14828),'b':(8400,14850),'c':(4350,14100),'d':(4430,10860),'e':(10300,10000),'f':(7600,9600),'g':(9850,12750)}
for i,(n,p) in enumerate(starts.items()):
    x,y=f([p])[0]; d.ellipse((x-12,y-12,x+12,y+12),fill=(255,222,120),outline=(20,24,20),width=3); d.text((x,y),str(i+1),font=F(15),fill=(20,24,20),anchor='mm')

def lab(x,y,s,z=19,c='white'):
    p=f([(x,y)])[0]; d.multiline_text(p,s,font=F(z),fill=c,stroke_width=4,stroke_fill=(20,24,20),anchor='mm',align='center')
lab(10750,12420,'Table Rock',22,(255,226,140)); lab(9000,11660,'big pond'); lab(12350,13100,'big pond'); lab(8050,12880,'pond',16); lab(5650,11310,'pond',16); lab(7150,9240,'pond',16); lab(3950,14480,'rock pools',16)
lab(10550,8800,'Central Lake',24)
for q in ((5750,12080),(7200,11480),(7650,14020)): lab(*q,'low hill',16,(255,226,140))
x,y=f([(1000,15450)])[0]; mw=60*173/S*k; d.line([(x+20,y),(x+20+mw,y)],fill='white',width=5); d.text((x+20,y-30),'1 minute of walking',font=F(18),fill='white')
im.crop((0,0,W,int((15800-Y0)*k))).save('/tmp/w/new/sector-1-changes.png')

print({n:at(*p) for n,p in starts.items()}) if 'at' in globals() else None

for i,n in enumerate(names): print(n,f'{(idx==i).sum()/(idx>=0).sum():.1%}',round(math.sqrt((idx==i).sum())/.05*S/173),'s')
at=lambda p:names[idx[int((p[1]-Y0)*.05),int((p[0]-X0)*.05)]]
print({n:at(p) for n,p in starts.items()}); print({n:at(MOVE.get(n,BIG.get(n))) for n in allm})
for n in plan:
    c=P[n]['c']; q=SHIFT.get(n,(0,0)); print(n,plan[n][0],at((c[0]+q[0],c[1]+q[1])),end='; ')
json.dump({str(n):{'family':v[0],'grow':v[1],'shift':SHIFT.get(n,(0,0))} for n,v in plan.items()},open('/tmp/w/new/forests.json','w'))
lut=np.array([R[n][0] for n in names]+[(0,0,0)],'u1'); Image.fromarray(lut[idx[::2,::2]]).save('/tmp/w/new/area-map.png')
