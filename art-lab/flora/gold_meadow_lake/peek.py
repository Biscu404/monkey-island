import os,glob,sys
from PIL import Image,ImageDraw
H=os.path.dirname(os.path.abspath(__file__))
def sheet(names,bg,out,k=8,W=1300):
    x=y=h=0; items=[]
    for n in names:
        i=Image.open(os.path.join(H,n+'.png')).convert('RGBA'); b=i.resize((i.width*k,i.height*k),0)
        if x+b.width>W: x=0;y+=h+24;h=0
        items.append((b,x,y,n)); x+=max(b.width,len(n)*6)+16; h=max(h,b.height)
    S=Image.new('RGB',(W,y+h+20),bg); d=ImageDraw.Draw(S)
    for b,x,y,n in items: S.paste(b,(x,y),b); d.text((x,y+b.height+2),n,fill=(0,0,0))
    S.save(out)
names=sorted(os.path.basename(f)[:-4] for f in glob.glob(os.path.join(H,'*.png')) if 'scene' not in f)
plant=[n for n in names if n.split('_')[0] in('red','beard','termite')]
bugs=[n for n in names if n not in plant]
sheet(plant,(194,180,104),sys.argv[1]+'/plants.png',7)
sheet(bugs,(150,165,110),sys.argv[1]+'/bugs.png',7)
