import sys; sys.path.insert(0,'/tmp/w/py')
src=open('/tmp/w/py/island.py').read().replace("t(cx,cy+2750,'burnt ground around it',17)","t(14900,6750,'ash and burnt\\nground around it',17)")
exec(src); im.save('/tmp/w/p1.png')
# ---- hard regions on the island
A=im.copy().convert('RGBA'); 
def blob(ps,c,al=105):
    global A
    o=Image.new('RGBA',A.size,(0,0,0,0)); ImageDraw.Draw(o).polygon(f(ps),fill=c+(al,)); A=Image.alpha_composite(A,o)
base=Image.new('RGB',(W,H),(79,130,151)); d=ImageDraw.Draw(base)
for p in polys('HALO'): d.polygon(f(pts(p)),fill=(104,158,166))
for n,c in (('LAND',(176,196,132)),('ISLETS',(176,196,132)),('GRASS',(176,196,132)),('FORESTS',(120,150,92)),('RIDGES',(84,82,78)),('REEF',(214,120,104))):
    for p in polys(n): d.polygon(f(pts(p)),fill=c)
for p in polys('RIVERS'): d.line(f(pts(p)),fill=(70,130,170),width=int(399*k),joint='curve')
d.polygon(f(pts(one('LAKE'))),fill=(70,130,170))
A=base.convert('RGBA')
gf=pts(polys('FORESTS')[0]); ew=pts(polys('FORESTS')[1])
blob(gf,(232,170,60),150); blob(ew,(232,170,60),150)
hard=[(14300,3300),(16200,2700),(17900,3100),(18900,3700),(19200,5300),(18700,5950),(17300,6050),(15400,6050),(14200,4900)]
blob(hard,(206,58,40),170)
tr=[(5750+620*np.cos(a)*(1+.1*np.sin(3*a)),11850+520*np.sin(a)*(1+.08*np.cos(2*a))) for a in np.linspace(0,6.28,40)]
blob(tr,(232,170,60),200)
im=A.convert('RGB'); d=ImageDraw.Draw(im); d.polygon(f(v),fill=(110,58,48)); d.line(f(border),fill=(255,255,255),width=4)
t(16700,4600,'Volcano basin\nhard'); t(5600,5700,'Great Forest\nmiddle'); t(18900,7900,'East Wood\nmiddle'); t(8800,12600,'Sector 1: easy',28); t(5750,10900,'one harder corner',19)
def arrow(a,b):
    (x0,y0),(x1,y1)=f([a,b]); d.line([(x0,y0),(x1,y1)],fill=(255,240,170),width=8); an=np.arctan2(y1-y0,x1-x0)
    d.polygon([(x1+14*np.cos(an),y1+14*np.sin(an))]+[(x1+18*np.cos(an+q),y1+18*np.sin(an+q)) for q in (2.3,-2.3)],fill=(255,240,170))
arrow((13000,5000),(14100,4700)); arrow((13700,1900),(14600,3000)); arrow((17000,7600),(16900,6400))
im.save('/tmp/w/p6.png')
