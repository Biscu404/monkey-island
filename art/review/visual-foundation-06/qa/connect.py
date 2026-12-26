from PIL import Image
from collections import Counter
import sys
def count(im):
 pts={(x,y) for y in range(im.height) for x in range(im.width) if im.getpixel((x,y))[3]==255}
 sizes=[]
 while pts:
  todo=[pts.pop()]
  n=0
  while todo:
   x,y=todo.pop()
   n+=1
   for u in range(x-1,x+2):
    for v in range(y-1,y+2):
     if (u,v) in pts:pts.remove((u,v));todo.append((u,v))
  sizes.append(n)
 return sorted(sizes,reverse=True)
for path in sys.argv[1:]:
 im=Image.open(path).convert('RGBA')
 w,h=(48,48) if im.width==1152 else (32,40)
 issues=[]
 for i in range(1440):
  x,y=i%24*w,i//24*h
  p=im.crop((x,y,x+w,y+h))
  s=count(p)
  if len(s)>1: issues.append((i//80,i%80,s))
 print(path,len(issues),Counter(d for d,f,s in issues),issues[:8])

