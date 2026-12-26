from pathlib import Path
from PIL import Image
from collections import Counter
root=Path('art/review/visual-foundation-08'); old=root.parent/'visual-foundation-07'/'sheets'
def crop(im,n,w,h):
 return im.crop((n%24*w,n//24*h,(n%24+1)*w,(n//24+1)*h))
def comp(im):
 pix=im.load(); pts={(x,y) for y in range(im.height) for x in range(im.width) if pix[x,y][3]}; sizes=[]
 while pts:
  q=[pts.pop()]; sz=0
  while q:
   x,y=q.pop(); sz+=1
   for p in [(x+1,y),(x-1,y),(x,y+1),(x,y-1)]:
    if p in pts: pts.remove(p); q.append(p)
  sizes.append(sz)
 return sorted(sizes,reverse=True)
for who in ('Teal','Clay'):
 for typ in 'BC':
  ident=who+typ
  head=Image.open(root/'sheets'/f'{ident}_head0.png').convert('RGBA')
  tail=Image.open(root/'sheets'/f'{ident}_tail.png').convert('RGBA')
  legs=Image.open(root/'sheets'/f'{ident}_legs.png').convert('RGBA')
  prev=Image.open(old/f'{ident}_legs.png').convert('RGBA')
  arms=[Image.open(root/'sheets'/f'{ident}_{k}.png').convert('RGBA') for k in ('near','far')]
  disconnected=[]; isolated=[]; arm_islands=[]; leg_diffs=0
  for d in (2,6,8,10,14):
   for f in range(80):
    n=d*80+f; h=crop(head,n,32,40); h.alpha_composite(crop(tail,n,32,40)); sizes=comp(h)
    if len(sizes)>1: disconnected.append((d,f,sizes))
    if 1 in sizes: isolated.append((d,f,sizes))
    for i,arm in enumerate(arms):
     a=comp(crop(arm,n,32,40))
     if len(a)>1: arm_islands.append((d,f,i,a))
    if d!=8 and crop(legs,n,32,40).tobytes()!=crop(prev,n,32,40).tobytes(): leg_diffs+=1
  print(ident,'head disconnected',len(disconnected),'single pixels',len(isolated),'arm component islands',len(arm_islands),'changed diagonal legs',leg_diffs)
  print('  first head/arm examples:',disconnected[:2],arm_islands[:2]); assert leg_diffs==0
  # Eyes remain separated in diagonal front frames; check palette whites.
  for d in [2,14]:
   for off in [8,44]:
    for i in range(8):
     h=crop(head,d*80+off+i,32,40); assert any(p[:3]==(255,240,205) and p[3]==255 for p in h.getdata()),(ident,d,off,i)
print('PASS: diagonal legs preserved; front-eye whites present.')
