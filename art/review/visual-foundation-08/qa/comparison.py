from pathlib import Path
from PIL import Image,ImageDraw
root=Path('art/review')
old=root/'visual-foundation-07'/'sheets'; new=root/'visual-foundation-08'/'sheets'
for who in ('Teal','Clay'):
 imgs=[Image.open(old/f'{who}B07.png').convert('RGBA'),Image.open(new/f'{who}B08.png').convert('RGBA')]
 for gait,offset in [('walk',8),('run',44)]:
  out=Image.new('RGB',(960,520),'#e9d8b7'); dr=ImageDraw.Draw(out)
  for y,d in enumerate((2,14,6,10,8)):
   for j,im in enumerate(imgs):
    dr.text((8+j*480,y*104+4),f'{["VF07","VF08"][j]}  { ["SW","SE","NW","NE","N"][y]}  {gait}',fill='#152d2d')
    for i in range(8):
     n=d*80+offset+i; x=n%24*48; yy=n//24*48
     c=im.crop((x+8,yy+4,x+40,yy+44)).resize((48,60),Image.Resampling.NEAREST)
     out.paste(c,(8+j*480+i*58,y*104+22),c)
  out.save(new.parent/'previews'/f'{who}-{gait}-comparison.png')
