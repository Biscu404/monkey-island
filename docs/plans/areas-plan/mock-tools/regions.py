from base import *
from measure_landmarks import OLD,BIG,SMALL
import math,json
R={ # name: (colour, seeds)
'Broken Wood':((150,112,88),[(10900,14700),(9900,14500),(12000,14950)]),
'The Pines':((52,96,98),[(12700,14300),(12500,13000),(12300,11600),(11900,11800),(11700,13500)]),
'Gold Plains':((206,170,84),[(10900,12300),(9900,13300),(10300,11800)]),
'Berry Meadow':((134,176,82),[(8300,11000),(9400,11200),(7700,10700)]),
'Old Forest':((44,84,50),[(7300,12600),(8100,12900),(6700,12700),(8700,13150)]),
'Pale Wood':((196,204,150),[(8000,8900),(6700,9100),(5700,9700),(8900,9500)]),
'Lakeside':((82,146,120),[(10100,10100),(11300,10000),(12500,9900)]),
'Boulder Fields':((142,140,136),[(5500,11600),(6100,11100),(5400,12400)]),
'Palm Coast':((226,196,120),[(6400,14600),(7600,14400),(8500,14500)]),
'White Sands':((238,222,180),[(2600,11800),(4100,11700),(4700,13000)]),
'Crab Rocks':((150,130,84),[(2900,14300),(4300,14100)]),
}
names=list(R)
def nz(shape,scale,seed):
    r=np.random.default_rng(seed); h,w=shape
    im=Image.fromarray(r.random((int(h/scale)+3,int(w/scale)+3)).astype('f4')).resize((w,h),Image.BICUBIC); return np.array(im)-.5
BW=[(11150,13780),(10900,14300),(10560,14700),(10480,15500),(13300,15600),(13250,14650),(12750,14480),(12100,14330),(11650,13980)]
def broken(idx,k,x,y):
    H,W=idx.shape; b=names.index('Broken Wood'); order=[i for i in range(len(names)) if i!=b]
    best=np.full(idx.shape,1e18); other=idx.copy()
    seeds={n:list(R[n][1]) for n in names}; seeds['Palm Coast']+= [(9600,14800),(10200,14900)]; seeds['Gold Plains']+=[(10400,14000)]
    for i in order:
        for sx,sy in seeds[names[i]]:
            d=(x-sx)**2+(y-sy)**2; m=d<best; best[m]=d[m]; other[m]=i
    out=np.where(idx==b,other,idx)
    yy,xx=np.mgrid[0:H,0:W]; X=xx/k+X0+500*nz(idx.shape,420*k,61); Y=yy/k+Y0+500*nz(idx.shape,420*k,62)
    mk=Image.new('L',(W+200,H+200)); ImageDraw.Draw(mk).polygon([((a-X0)*k+100,(b_-Y0)*k+100) for a,b_ in BW],fill=1)
    inside=np.array(mk)[np.clip(((Y-Y0)*k+100).astype(int),0,H+199),np.clip(((X-X0)*k+100).astype(int),0,W+199)]>0
    out[inside]=b; return out
def classify(k=0.05):
    g=grid(k); H,W=g.shape; yy,xx=np.mgrid[0:H,0:W]; x=xx/k+X0; y=yy/k+Y0
    x=x+1100*nz(g.shape,1000*k,1)+180*nz(g.shape,300*k,2); y=y+1100*nz(g.shape,1000*k,3)+180*nz(g.shape,300*k,4)
    best=np.full(g.shape,1e18); idx=np.zeros(g.shape,int)
    for i,n in enumerate(names):
        for sx,sy in R[n][1]:
            d=(x-sx)**2+(y-sy)**2; m=d<best; best[m]=d[m]; idx[m]=i
    idx=broken(idx,k,x,y)
    # drop loose bits: every small island of an area joins its neighbour
    from scipy import ndimage as N
    idx[g==0]=-1
    for i in range(len(names)):
        lab,n=N.label(idx==i)
        if n<2: continue
        sz=np.bincount(lab.ravel())[1:]
        for j,z in enumerate(sz):
            if j!=sz.argmax() and z<(900*k)**2:
                m=lab==j+1; r=N.binary_dilation(m,iterations=2)&~m&(idx>=0)
                if r.any(): idx[m]=np.bincount(idx[r]).argmax()
    return idx
if __name__=='__main__':
    k=.05; idx=classify(k); tot=(idx>=0).sum()
    for i,n in enumerate(names):
        a=(idx==i).sum(); w=math.sqrt(a)/k*S/173; print(f'{n:15} {a/tot:5.1%}  ~{w:3.0f} s across')
    at=lambda x,y:names[idx[int((y-Y0)*k),int((x-X0)*k)]] if idx[int((y-Y0)*k),int((x-X0)*k)]>=0 else 'water'
    print({n:at(*p) for n,p in starts.items()})
    for n,p in {**OLD,**BIG}.items(): print(n,at(*p),end='; ')
    print()
    for f in json.load(open('/mnt/project-files/forest-plan/forest-patches.json')): print(f['n'],f['family'],at(*f['c']),end='; ')
