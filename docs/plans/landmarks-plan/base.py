from geo import *
# base map: plan window x 900..13400, y 7900..16000
X0,Y0,X1,Y1=900,7900,13500,15900
def base(k):   # k px per plan unit
    W,H=int((X1-X0)*k),int((Y1-Y0)*k)
    im=Image.new('RGB',(W,H),(79,130,151)); d=ImageDraw.Draw(im)
    f=lambda p:[((x-X0)*k,(y-Y0)*k) for x,y in p]
    for p in polys('LAND'): d.polygon(f(pts(p)),fill=(217,193,141))
    for p in polys('GRASS'): d.polygon(f(pts(p)),fill=(143,162,95))
    for p in polys('MEADOW'): d.polygon(f(pts(p)),fill=(162,178,108))
    for p in polys('FORESTS'): d.polygon(f(pts(p)),fill=(82,117,62))
    for p in polys('RIDGES'): d.polygon(f(pts(p)),fill=(113,109,92))
    for p in polys('RIVERS'): d.line(f(pts(p)),fill=(93,148,170),width=int(399*k),joint='curve')
    d.polygon(f(pts(one('LAKE'))),fill=(93,148,170)); d.polygon(f(pts(one('LAKE_ISLET'))),fill=(143,162,95))
    return im,f
def grid(k=0.025):
    W,H=int((X1-X0)*k),int((Y1-Y0)*k); im=Image.new('L',(W,H),0); d=ImageDraw.Draw(im)
    f=lambda p:[((x-X0)*k,(y-Y0)*k) for x,y in p]
    for p in polys('LAND'): d.polygon(f(pts(p)),fill=1)
    for p in polys('RIVERS'): d.line(f(pts(p)),fill=0,width=int(399*k))
    d.polygon(f(pts(one('LAKE'))),fill=0)
    for p in polys('RIDGES'): d.polygon(f(pts(p)),fill=0)
    a=Image.new('L',(W,H),0); ImageDraw.Draw(a).polygon(f(area),fill=1)
    return np.array(im)&np.array(a)
if __name__=='__main__':
    im,f=base(0.11); d=ImageDraw.Draw(im)
    d.line(f(border),fill=(197,63,50),width=3)
    for gx in range(1000,13500,1000): d.line(f([(gx,Y0),(gx,Y1)]),fill=(0,0,0),width=1); d.text(f([(gx,Y0)])[0],str(gx),fill='white')
    for gy in range(8000,16000,1000): d.line(f([(X0,gy),(X1,gy)]),fill=(0,0,0),width=1); d.text(f([(X0,gy)])[0],str(gy),fill='white')
    for n,p in starts.items(): x,y=f([p])[0]; d.ellipse((x-7,y-7,x+7,y+7),fill=(255,222,120)); d.text((x+8,y-5),n,fill='black')
    im.save('grid.png'); g=grid(); print(g.shape,g.sum()*(S/0.025)**2/1e6,'M u2')
