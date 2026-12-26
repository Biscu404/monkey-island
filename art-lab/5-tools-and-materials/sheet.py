# review sheet: python -I sheet.py out.png name1 name2 ...   (now, options 1-6, silhouettes)
import sys,glob
from PIL import Image,ImageDraw
D='D:/Monkey Island/art-lab/5-tools-and-materials/'
G='D:/Monkey Island/.claude/worktrees/overnight/art/'
names=sys.argv[2:]; k=6; C=28*k+4
S=Image.new('RGB',(C*7+24*6*2+20,len(names)*(C)),(206,189,146));d=ImageDraw.Draw(S)
for r,n in enumerate(names):
    y=r*C
    if r%2: d.rectangle((0,y,C*7,y+C),fill=(103,125,70))
    for v in range(7):
        if v: p=D+f'{n}_{v}.png'
        else:
            p=(glob.glob(G+f'*/{n}.png') or [None])[0]
        if not p: continue
        im=Image.open(p).convert('RGBA'); z=k if im.height<=28 else 4
        if not v: z=k*24//max(24,im.width+4)
        im=im.resize((im.width*z,im.height*z),0); S.paste(im,(v*C+(C-im.width)//2,y+(C-im.height)//2),im)
        if v:
            s=Image.open(p).convert('RGBA'); a=s.split()[3].resize((s.width*2,s.height*2),0)
            S.paste((30,24,30),(C*7+10+(v-1)*50,y+40),a)
    d.text((3,y+2),n,fill=(0,0,0))
S.save(sys.argv[1])
