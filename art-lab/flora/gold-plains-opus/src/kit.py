# small hand-drawing kit: canvas, one-pixel curves, letter pictures, saving
import os
from PIL import Image
HERE=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def rgb(h): return tuple(int(h[i:i+2],16) for i in (0,2,4))
class C:
    def __init__(s,w,h): s.w,s.h,s.p=w,h,{}
    def set(s,x,y,c):
        x,y=round(x),round(y)
        if c and 0<=x<s.w and 0<=y<s.h: s.p[x,y]=c
    def get(s,x,y): return s.p.get((x,y))
    def curve(s,a,b,c,col,col2=None,cut=.5):
        pts=curve(a,b,c)
        for i,(x,y) in enumerate(pts): s.set(x,y,col if (col2 is None or i<len(pts)*cut) else col2)
        return pts
    def art(s,x,y,rows,key,flip=False):
        for j,r in enumerate(rows):
            if flip: r=r[::-1]
            for i,ch in enumerate(r):
                if ch in key: s.set(x+i,y+j,key[ch])
    def save(s,name,shadow=None):
        im=Image.new('RGBA',(s.w,s.h))
        for (x0,x1,y) in (shadow or []):      # soft flat shadow, three rows, pointed ends, leaning right
            for r,(a,b) in enumerate([(2,-1),(0,1),(3,0)]):
                for x in range(x0+a,x1+b+1):
                    if 0<=x<s.w and 0<=y-1+r<s.h: im.putpixel((x,y-1+r),(10,20,12,60))
        for (x,y),c in s.p.items(): im.putpixel((x,y),rgb(c)+(255,))
        im.save(os.path.join(HERE,name+'.png')); return im
def curve(a,b,c):
    out=[]
    for i in range(201):
        t=i/200; q=(round((1-t)**2*a[0]+2*t*(1-t)*b[0]+t*t*c[0]),round((1-t)**2*a[1]+2*t*(1-t)*b[1]+t*t*c[1]))
        if not out or out[-1]!=q: out.append(q)
    i=1
    while i<len(out)-1:   # no stair corners, so a stem stays one pixel wide
        p,q,r=out[i-1],out[i],out[i+1]
        if abs(p[0]-r[0])==1 and abs(p[1]-r[1])==1: out.pop(i)
        else: i+=1
    return out
