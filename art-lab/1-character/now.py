# today's survivor from the game's own letter grids, and the size line-up beside the boar and cockpit
exec(open('sheet.py').read().split("lineup('test")[0])
import re,json
src=open('D:/Monkey Island/.claude/worktrees/overnight/scripts/art.gd').read()
body=re.findall(r'"([^"]*)"',src.split('const BODY := [')[1].split('\n]')[0])
legs=re.findall(r'"([^"]*)"',src.split('const LEGS := [')[1].split('],')[0])
pal={"O":(28,24,22),"H":(52,40,32),"S":(170,128,98),"s":(140,102,78),"e":(36,30,28),"B":(70,54,42),"b":(90,70,54),"P":(82,86,92),"p":(62,66,72),"F":(44,36,30),"T":(155,122,128),"t":(121,95,100)}
rows=body[:12]+legs
im=Image.new('RGBA',(12,len(rows)))
for y,r in enumerate(rows):
    for x,c in enumerate(r):
        if c in pal: im.putpixel((x,y),pal[c]+(255,))
im.save('now.png'); print(len(body),len(rows))
boar=Image.open('D:/Monkey Island/.claude/worktrees/overnight/art/animals/boar.png').convert('RGBA').crop((0,0,34,24)); boar.save('boar1.png')
plane=Image.open(R+'liked-plane-cockpit.png').convert('RGBA')
W=8*30+12+34+plane.width+50; H=62
out=Image.new('RGBA',(W*2,H*2*2))
for row,(g,pos) in enumerate(((beach,(420,400)),(meadow,(100,500)))):
    tile=g.crop((pos[0],pos[1],pos[0]+440,pos[1]+H*2))
    for x in range(0,W*2,440): out.paste(tile,(x,row*H*2))
    c=Image.new('RGBA',(W,H))
    c.alpha_composite(im.resize((18,26),0) if False else Image.new('RGBA',(1,1)))
    big=im.resize((im.width*3,im.height*3),0)
    for n in range(8): c.alpha_composite(frame(n+1,0),(n*30-10+14,4))
    c.alpha_composite(boar,(8*30+26,48-24))
    c.alpha_composite(plane,(8*30+66,max(0,48-plane.height)))
    out.alpha_composite(c.resize((W*2,H*2),0),(0,row*H*2))
    out.alpha_composite(big,(4,row*H*2+96-big.height))
out.resize((out.width*2,out.height*2),0).save('test_scale.png')
