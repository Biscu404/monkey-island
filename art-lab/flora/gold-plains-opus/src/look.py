import sys; from sheet import *
from PIL import ImageOps
out,sc,col=sys.argv[1],int(sys.argv[2]),sys.argv[3]; W=1500//sc; s=sand(W,900,col).convert('RGBA'); x=y=4;h=0
for n in sys.argv[4:]:
    if n=='+': x=4;y+=h+4;h=0;continue
    c=Image.open(A+'/'+n[1:].strip('/')+'.png' if n[0]=='@' else f'{H}/{n}.png').convert('RGBA')
    if n=='@/me': c=c.crop(c.getbbox())
    if x+c.width>W: x=4;y+=h+4;h=0
    s.alpha_composite(c,(x,y));x+=c.width+5;h=max(h,c.height)
s=s.crop((0,0,W,y+h+4)).convert('RGB'); a=s.resize((s.width*sc,s.height*sc),0); g=ImageOps.grayscale(s).convert('RGB').resize((s.width*3,s.height*3),0)
o=Image.new('RGB',(a.width,a.height+g.height)); o.paste(a,(0,0)); o.paste(g,(0,a.height)); o.paste(s,(g.width+10,a.height)); o.save(H+'/check/'+out)
