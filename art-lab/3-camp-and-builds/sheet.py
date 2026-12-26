# sheet.py asset file... -> sheet_<asset>.png at 6x on the meadow green and as silhouettes
import sys,glob
from PIL import Image
asset=sys.argv[1]; files=sys.argv[2:]; S=int(__import__('os').environ.get('S','5'))
ims=[Image.open(f).convert('RGBA') for f in files]
W=sum(i.width*S+20 for i in ims[:6])
rows=[ims[i:i+6] for i in range(0,len(ims),6)]
H=sum(max(i.height for i in r)*S+20 for r in rows)+max(i.height for i in ims)*2+20
W=max(sum(i.width*S+20 for i in r) for r in rows)
out=Image.new('RGB',(W,H),(103,125,70)); y=10
for r in rows:
    x=10
    for i in r:
        b=i.resize((i.width*S,i.height*S),0); out.paste(b,(x,y),b); x+=b.width+20
    y+=max(i.height for i in r)*S+20
x=10
for i in rows[0]:
    sil=Image.new('RGBA',i.size,(30,24,30,255)); b=sil.resize((i.width*2,i.height*2),0); m=i.split()[3].resize((i.width*2,i.height*2),0); out.paste(b,(x,y),m); x+=b.width+20
out.save('sheet_%s.png'%asset)
