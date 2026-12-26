# test pictures: line-up and frames on the game's own ground
import sys
from PIL import Image, ImageDraw, ImageChops
D='.'; R='../_reference/'
beach=Image.open(R+'game-beach.png').convert('RGBA'); meadow=Image.open(R+'game-meadow-top-half.png').convert('RGBA')
def tint(im,c):
    t=ImageChops.multiply(im,Image.new('RGBA',im.size,c+(255,))); t.putalpha(im.getchannel('A')); return t
def frame(n,i,c=(155,122,128),axe=False):
    b=Image.open(f'sheet_{n}.png').convert('RGBA').crop((i*48,0,i*48+48,48))
    s=Image.open(f'sheetshirt_{n}.png').convert('RGBA').crop((i*48,0,i*48+48,48))
    b.alpha_composite(tint(s,c))
    if axe: b.alpha_composite(Image.open(f'sheetaxe_{n}.png').convert('RGBA').crop((i*48,0,i*48+48,48)))
    return b
def lineup(path,k=2,z=3):
    W,H=8*44*k,56*k
    out=Image.new('RGBA',(W,H*3))
    for row,bg,box in ((0,beach,(420,400,420+W,400+H)),(1,meadow,(100,500,100+W,500+H))):
        g=bg.crop(box) if box[2]<=bg.width else bg.crop((0,box[1],W,box[3]))
        out.paste(g,(0,H*row))
    sh=Image.new('RGBA',out.size); d=ImageDraw.Draw(sh)
    for n in range(8):
        for row in (0,1): d.ellipse((n*44*k+14*k,H*row+43*k,n*44*k+34*k,H*row+47*k),fill=(20,15,25,80))
    out.alpha_composite(sh); d=ImageDraw.Draw(out)
    for n in range(1,9):
        x=(n-1)*44*k
        for row in (0,1):
            out.alpha_composite(frame(n,0).resize((48*k,48*k),0),(x,H*row))
        d.rectangle((x,H*2,x+44*k,H*3),fill=(200,190,160,255))
        sil=frame(n,0); blk=Image.new('RGBA',sil.size,(0,0,0,255)); blk.putalpha(sil.getchannel('A'))
        out.alpha_composite(blk.resize((48*k,48*k),0),(x,H*2))
        d.text((x+4,H*2+2),str(n),fill=(0,0,0,255))
    out.resize((out.width*z//2,out.height*z//2),0).save(path)
def poses(path,ns):
    out=Image.new('RGBA',(12*48*4,len(ns)*48*4),(174,148,104,255))
    for r,n in enumerate(ns):
        for i in range(12): out.alpha_composite(frame(n,i,axe=True).resize((192,192),0),(i*192,r*192))
    out.save(path)
lineup('test_lineup.png'); poses('test_poses.png',range(1,9))
