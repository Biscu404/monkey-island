from PIL import Image
import numpy as np, base64, io, json
from collections import deque
t=np.array(Image.open('ids.png').convert('RGB')).copy();H,W,_=t.shape
q=deque((y,x) for y in range(H) for x in range(W) if t[y,x,0]!=255)
while q:
    y,x=q.popleft()
    for dy,dx in((1,0),(-1,0),(0,1),(0,-1)):
        a,b=y+dy,x+dx
        if 0<=a<H and 0<=b<W and t[a,b,0]==255:t[a,b]=t[y,x];q.append((a,b))
def u(im,lossless=True):
    b=io.BytesIO();im.save(b,'PNG');return 'data:image/png;base64,'+base64.b64encode(b.getvalue()).decode()
R=np.random.default_rng(7)
def noise(cell,N=512):   # periodic smooth noise, quintic
    n=N//cell;g=R.random((n,n));c=np.arange(N)/cell;i=c.astype(int);f=c-i;f=f*f*f*(f*(f*6-15)+10)
    j=(i+1)%n;a=g[np.ix_(i,i)]*(1-f)+g[np.ix_(i,j)]*f;b=g[np.ix_(j,i)]*(1-f)+g[np.ix_(j,j)]*f
    r=a*(1-f[:,None])+b*f[:,None];r=(r-r.mean())/r.std()*.2+.5;return np.clip(r,0,1)
nz=np.stack([noise(64)*.7+noise(32)*.3,noise(16)*.7+noise(8)*.3,noise(8)*.6+noise(16)*.4],-1)
noi=Image.fromarray((nz*255).round().astype('uint8'));noi.save('noise.png')
def cells(n,N=512,sy=1.0,jit=.75):   # periodic: nearest-seed number and distance
    yy,xx=np.mgrid[0:N,0:N];c=N/n;best=np.full((N,N),1e9);num=np.zeros((N,N))
    sx=(R.random((n,n))-.5)*jit+.5;syy=(R.random((n,n))-.5)*jit+.5;val=R.random((n,n))
    gx=(xx//c).astype(int);gy=(yy//c).astype(int)
    for j in(-1,0,1):
        for i in(-1,0,1):
            a,b=(gy+j),(gx+i);aa,bb=a%n,b%n
            d=np.hypot((b+sx[aa,bb])*c-xx-.5,((a+syy[aa,bb])*c-yy-.5)*sy);m=d<best;best=np.where(m,d,best);num=np.where(m,val[aa,bb],num)
    return num,best/c
sl,_=cells(38,sy=1.5);sm,_=cells(74,sy=1.4);_,d=cells(64,sy=1.25)
sh=np.stack([sl,sm,np.clip(1-d,0,1)],-1);shp=Image.fromarray((sh*255).round().astype('uint8'));shp.save('shapes.png')
ids=Image.fromarray(t);ids.save('ids_full.png')
# test plate: round islands of every ground in every other, 160 wu texels
g=[0,8,12,3,4,2]   # sand stone ash gold meadow pines
S=9;p=np.zeros((S*6,S*7,3),'uint8');p[...,1]=200
for r in range(6):
    p[r*S:(r+1)*S,:,0]=g[r]
    for c in range(6):
        yy,xx=np.mgrid[0:S,0:S];m=(yy-4)**2+(xx-4)**2<=6.5
        p[r*S:(r+1)*S,c*S+4:(c+1)*S+4,0][m]=g[c]
A={'noise':u(noi),'shapes':u(shp),'ids':u(ids),'plate':u(Image.fromarray(p)),'grain':u(Image.open('/home/user/monkey-island/art/grain.png').convert('RGB'))}
C={'stone_sand':(19565,48655),'three':(27474,46644),'burnt':(44070,57430)}
for s in C:
    for k in('today','things'):
        im=Image.open(f'{k}_{s}.png');im=im.convert('RGB') if k=='today' else im
        A[f'{k}_{s}']=u(Image.fromarray(np.array(im)[::2,::2]))
open('page/assets.js','w').write('const A='+json.dumps(A)+';')
print({k:len(v)//1000 for k,v in A.items()})
im=Image.new('RGB',(1800,467))
for i,s in enumerate(C): im.paste(Image.open(f'today_{s}.png').convert('RGB').resize((600,467),0),(600*i,0))
im.save('sheet_today.png')
sv=Image.fromarray(np.array(Image.open('sv.png').convert('RGBA'))[::2,::2]);print(sv.getbbox())
sv=sv.crop((0,10,320,50));A['man']=u(sv)
for k in list(A):   # keep the page light
    if k.startswith(('today','things')):
        im=Image.open(io.BytesIO(base64.b64decode(A[k].split(',')[1])));b=io.BytesIO();im.save(b,'WEBP',lossless=True,exact=True,quality=60);A[k]='data:image/webp;base64,'+base64.b64encode(b.getvalue()).decode()
open('page/assets.js','w').write('const A='+json.dumps(A)+';')
z=Image.new('RGB',(960,120),(207,185,135));s2=sv.resize((960,120),0);z.paste(s2,(0,0),s2);z.save('sv2.png');print(sum(map(len,A.values()))//1000)
