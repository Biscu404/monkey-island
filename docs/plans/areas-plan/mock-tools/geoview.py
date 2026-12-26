from regions import *
from scipy import ndimage as N
k=.05; g=grid(k)>0; W,H=g.shape[1],g.shape[0]
def draw(fn):
    im=Image.new('L',(W,H),0); d=ImageDraw.Draw(im); f=lambda p:[((x-X0)*k,(y-Y0)*k) for x,y in p]; fn(d,f); return np.array(im)>0
lake=draw(lambda d,f:d.polygon(f(pts(one('LAKE'))),fill=1))
riv=draw(lambda d,f:[d.line(f(pts(p)),fill=1,width=int(399*k)) for p in polys('RIVERS')])&~lake
land=draw(lambda d,f:[d.polygon(f(pts(p)),fill=1) for p in polys('LAND')])
sea=~land&~lake&~riv
rid=draw(lambda d,f:[d.polygon(f(pts(p)),fill=1) for p in polys('RIDGES')])
hw=int(427/S*k); hh=int(240/S*k); print('half screen px',hw,hh)
box=np.ones((2*hh+1,2*hw+1))
see=lambda m:N.binary_dilation(m,structure=box)
for n,m in dict(lake=lake,river=riv,sea=sea,ridge=rid,anywater=lake|riv|sea).items():
    d=N.distance_transform_edt(~m)/k*S/173 if m.any() else None
    print(n,'on screen from',round(float((see(m)&g).sum()/g.sum()),3),'median walk s',None if d is None else round(float(np.median(d[g]))),'farthest',None if d is None else round(float(d[g].max())))
