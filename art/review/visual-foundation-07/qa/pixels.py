from pathlib import Path
from PIL import Image
for w,z in ((1280,2),(1920,3)):
 a=Image.open('sheets/TealB07.png').convert('RGBA')
 idx=14*80
 colors=[]
 for x in range(48):
  for y in range(48):
   c=a.getpixel((idx%24*48+x,idx//24*48+y))
   if c[3]==255:colors.append((w//2+(x-24)*z,w*9//32+(y-25)*z,c))
 for scene in [376,346,252,365,393,540]:
  values=[]
  for j in range(3):
   im=Image.open(f'qa/{w}-light{scene}-{j}.png').convert('RGB')
   assert im.size==(w,w*9//16)
   lum=[]
   for x,y,c in colors:
    p=im.getpixel((x,y))
    if j==0:assert max(abs(c[k]-p[k]) for k in range(3))<=2,(x,y,c,p)
    lum.append(.299*p[0]+.587*p[1]+.114*p[2])
   values.append(round(sum(lum)/len(lum),2))
  assert values[0]>values[2]>values[1],values
  print(w,scene,len(colors),'opaque RGB samples, weighted values for original / matched / lifted',values)
 for i in [0,1,2,3,4,5,6,7]:
  im=Image.open(f'qa/{w}-joints{i}.png')
  assert im.width==w
print('PASS')
