# python -I sheet.py out.png name... : today's picture, options 1-6, black silhouettes
import sys,glob,os
from PIL import Image,ImageDraw
D='D:/Monkey Island/art-lab/6-food-and-luggage/'
G='D:/Monkey Island/.claude/worktrees/overnight/art/'
names=sys.argv[2:]
ws=[Image.open(D+n+'_1.png').size for n in names]
W=max(w for w,h in ws); z=max(2,min(6,150//W)); C=W*z+8
S=Image.new('RGB',(C*7+10+6*(W+4),sum(h*z+8 for w,h in ws)),(206,189,146));d=ImageDraw.Draw(S)
y=0
for r,n in enumerate(names):
    h=ws[r][1]*z+8
    if r%2: d.rectangle((0,y,C*7,y+h),fill=(103,125,70))
    for v in range(7):
        p=D+f'{n}_{v}.png' if v else (glob.glob(G+f'*/{n}.png') or [None])[0]
        if not p: continue
        im=Image.open(p).convert('RGBA')
        if not v and im.width>im.height*1.6: im=im.crop((0,0,im.height,im.height))
        s=im.resize((im.width*z,im.height*z),0)
        if not v and s.width>C: s=im.resize((im.width*z*24//32,im.height*z*24//32),0)
        S.paste(s,(v*C+max(0,(C-s.width)//2),y+4),s)
        if v: S.paste((30,24,30),(C*7+10+(v-1)*(W+4),y+4),im.split()[3])
    d.text((2,y+1),n,fill=(0,0,0)); y+=h
S.save(sys.argv[1])
