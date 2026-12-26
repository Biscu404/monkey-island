import sys; sys.path.insert(0,'/tmp/w/py')
from regions import *
from PIL import ImageFont
from scipy import ndimage as N
F=lambda s:ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',s)
k=.13; im,f=base(k); W,H=im.size
g=grid(k)>0
m=Image.new('L',(W,H),0); d=ImageDraw.Draw(m); land=Image.new('L',(W,H),0); dl=ImageDraw.Draw(land)
for p in polys('LAND'): dl.polygon(f(pts(p)),fill=1)
for p in polys('RIVERS'): dl.line(f(pts(p)),fill=0,width=int(399*k))
dl.polygon(f(pts(one('LAKE'))),fill=0); water=np.array(land)==0
hw,hh=round(427/S*k),round(240/S*k)
see=N.maximum_filter(water,size=(2*hh+1,2*hw+1))
tr=[(5750+620*np.cos(a)*(1+.1*np.sin(3*a)),11850+520*np.sin(a)*(1+.08*np.cos(2*a))) for a in np.linspace(0,6.28,60)]
q=Image.new('L',(W,H),0); ImageDraw.Draw(q).polygon(f(tr),fill=1); T=np.array(q)>0
sT=N.maximum_filter(T,size=(2*hh+1,2*hw+1)); dT=N.distance_transform_edt(~T)/k*S/173
print('water on screen',(see&g).sum()/g.sum(),'table rock',(sT&g).sum()/g.sum(),'within 60s',((dT<60)&g).sum()/g.sum(),'width s',2*620*S/173, 'start4 s',min(math.dist(p,starts['4 West Bay']) for p in tr)*S/173)
a=np.array(im); no=g&~see; a[no]=(a[no]*.45+np.array([70,30,30])*.55).astype('u1'); a[see&g]=(190,214,170)
A=Image.new('L',(W,H),0); ImageDraw.Draw(A).polygon(f(area),fill=1); out=(np.array(A)==0); a[out]=(a[out]*.4).astype('u1')
im=Image.fromarray(a); d=ImageDraw.Draw(im); 
# table rock: a wall with two gaps
c=np.array(f(tr)); mid=c.mean(0); n=len(c)
gap=lambda i: i in range(5,8) or i in range(41,44)
d.polygon([tuple(p) for p in c],fill=(134,128,108))
for i in range(n-1):
    if not gap(i): d.line([tuple(c[i]),tuple(c[i+1])],fill=(72,68,62),width=22); d.ellipse((c[i][0]-11,c[i][1]-11,c[i][0]+11,c[i][1]+11),fill=(72,68,62))
def t(x,y,s,z=26):
    p=f([(x,y)])[0]; d.multiline_text(p,s,font=F(z),fill='white',stroke_width=4,stroke_fill=(20,24,20),anchor='mm',align='center')
t(5750,11850,'Table Rock\n(my idea)',20); t(9300,12000,'dark: nothing big is ever on your screen\n(water, hill or mountain)'); t(10300,8500,'Central Lake'); t(4500,9000,'West River',22)
im.crop((0,0,W,int((15800-Y0)*k))).save('/tmp/w/p2.png')
# sheets
from PIL import ImageFilter
KEY={'pines':'The Pines','gold':'Gold Plains','pale':'Pale Wood','berry':'Berry Meadow','boulder':'Boulder Fields','crab':'Crab Rocks'}
import glob
w,h=300,169; sh=Image.new('RGB',(6*w+5*6+24,len(KEY)*(h+34)+46),(24,28,24)); d=ImageDraw.Draw(sh)
d.text((6,6),'Today',font=F(26),fill='white'); d.text((3*(w+6)+24+6,6),'With the first plan',font=F(26),fill='white')
for r,(n,nm) in enumerate(KEY.items()):
    y=46+r*(h+34); d.text((6,y+3),nm,font=F(20),fill=(230,230,210)); d.text((3*(w+6)+30,y+3),nm,font=F(20),fill=(230,230,210))
    for j in range(3):
        for c_,pat_ in enumerate((f'now?_{n}{j}',f'new_{n}_{n}{j}')):
            p=glob.glob(f'/tmp/w/t/{pat_}.png')[0]; sh.paste(Image.open(p).convert('RGB').resize((w,h),Image.LANCZOS),(j*(w+6)+c_*(3*(w+6)+24),y+30))
sh.save('/tmp/w/p3.png')
nm={'thick':'Thick part','clear':'Clearing','fallen':'Fallen trees','rocky':'Between the rocks'}
o=Image.new('RGB',(1610,2*(450+40)),(24,28,24)); d=ImageDraw.Draw(o)
for i,(n,l) in enumerate(nm.items()):
    x,y=i%2*810,i//2*490; d.text((x+8,y+6),l,font=F(24),fill='white'); o.paste(Image.open(f'/tmp/w/r/{n}_{"abba"[i]}.png').convert('RGB').resize((800,450),Image.LANCZOS),(x,y+38))
o.save('/tmp/w/p4.png')
