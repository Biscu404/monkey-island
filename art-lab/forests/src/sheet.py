# contact sheet: python -I sheet.py out.png scale bg file...
import sys,os
from PIL import Image,ImageDraw
out,sc,bg=sys.argv[1],int(sys.argv[2]),sys.argv[3]
W=1500;s=Image.new('RGB',(W,4000),bg);d=ImageDraw.Draw(s);x=y=6;h=0
for f in sys.argv[4:]:
    try:c=Image.open(f).convert('RGBA')
    except Exception as e:continue
    c=c.resize((c.width*sc,c.height*sc),0);n=os.path.basename(f)[:-4];w=max(c.width,len(n)*6)+8
    if x+w>W:x=6;y+=h+18;h=0
    s.paste(c,(x,y),c);d.text((x,y+c.height),n,fill='white');x+=w;h=max(h,c.height)
s.crop((0,0,W,y+h+20)).save(out)
