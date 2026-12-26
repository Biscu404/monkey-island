from geo import *
from PIL import ImageFont,ImageFilter
F=lambda s:ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',s)
X0,Y0,X1,Y1=-700,-2700,24700,16700; k=.075; W,H=int((X1-X0)*k),int((Y1-Y0)*k)
im=Image.new('RGB',(W,H),(79,130,151)); d=ImageDraw.Draw(im); f=lambda p:[((x-X0)*k,(y-Y0)*k) for x,y in p]
for p in polys('HALO'): d.polygon(f(pts(p)),fill=(104,158,166))
for n,c in (('LAND',(217,193,141)),('ISLETS',(217,193,141)),('GRASS',(143,162,95)),('MEADOW',(162,178,108)),('FORESTS',(82,117,62)),('RIDGES',(113,109,102)),('REEF',(214,120,104))):
    for p in polys(n): d.polygon(f(pts(p)),fill=c)
for p in polys('RIVERS'): d.line(f(pts(p)),fill=(70,130,170),width=int(399*k),joint='curve')
d.polygon(f(pts(one('LAKE'))),fill=(70,130,170)); d.polygon(f(pts(one('LAKE_ISLET'))),fill=(143,162,95))
v=pts(one('VOLCANO')); d.polygon(f(v),fill=(150,84,62)); cx=sum(p[0] for p in v)/len(v); cy=sum(p[1] for p in v)/len(v)
for s,c in ((.6,(122,66,52)),(.28,(70,44,42)),(.14,(236,140,60))): d.polygon(f([(cx+(x-cx)*s,cy+(y-cy)*s) for x,y in v]),fill=c)
# lighter side / ash belt ring
def ring(r):
    o=Image.new('RGBA',(W,H),(0,0,0,0)); q=ImageDraw.Draw(o); x,y=f([(cx,cy)])[0]
    q.ellipse((x-r*k,y-r*k,x+r*k,y+r*k),outline=(255,214,150,255),width=4); return o
im.paste(ring(3300),(0,0),ring(3300)); d=ImageDraw.Draw(im)
d.line(f(border),fill=(214,60,46),width=5)
def t(x,y,s,z=24): 
    p=f([(x,y)])[0]; d.multiline_text(p,s,font=F(z),fill='white',stroke_width=4,stroke_fill=(20,24,20),anchor='mm',align='center')
t(cx,cy-300,'Volcano',28); t(cx,cy+2750,'burnt ground around it',17)
t(20300,5000,'East Ridge'); t(8300,2900,'Northern Ridge'); t(12000,8300,'Central Lake',28); t(5600,5700,'Great Forest'); t(18900,7700,'East Wood'); t(16300,10700,'Reef Gulf and coral',22); t(12600,-300,'North Reach'); t(22600,6900,'Windward\nSteps',20)
t(5600,11600,'SECTOR 1\nno giant of its own today',26)
x,y=f([(300,15900)])[0]; mw=60*173/S*k*2; d.line([(x,y),(x+mw,y)],fill='white',width=6); d.text((x,y-32),'2 minutes of walking',font=F(18),fill='white')
im.save('/tmp/w/p1.png'); print(im.size)
