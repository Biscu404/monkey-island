import sys,os
from PIL import Image,ImageDraw
H=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
A=r'D:\Monkey Island\.claude\worktrees\linux\art'
def sand(w,h,col='eadfb4'):
    g=Image.open(A+r'\grain.png').convert('RGB'); s=Image.new('RGB',(w,h))
    for y in range(0,h,256):
        for x in range(0,w,256): s.paste(g,(x,y))
    from PIL import ImageChops
    return ImageChops.multiply(s,Image.new('RGB',(w,h),'#'+col))
if __name__=='__main__':
    out,sc=sys.argv[1],int(sys.argv[2]); W=1500//sc; s=sand(W,900//sc).convert('RGBA'); x=y=4;h=0;lab=[]
    for n in sys.argv[3:]:
        f=n if n.endswith('.png') else os.path.join(H,n+'.png'); c=Image.open(f).convert('RGBA')
        if x+c.width>W: x=4;y+=h+6;h=0
        s.alpha_composite(c,(x,y)); lab.append((x*sc,(y+c.height)*sc+2,os.path.basename(n))); x+=c.width+5; h=max(h,c.height)
    s=s.crop((0,0,W,y+h+4)).resize((W*sc,(y+h+4)*sc),0); d=ImageDraw.Draw(s)
    for a,b,t in lab: d.text((a,b),t,fill='black')
    s.convert('RGB').save(out)
