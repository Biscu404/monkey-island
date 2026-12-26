from pathlib import Path
from PIL import Image
import json
def cells(sheet):
 im=Image.open('sheets/'+sheet+'.png').convert('RGBA')
 for i in range(1440):
  x=i%24*32
  y=i//24*40
  yield im.crop((x,y,x+32,y+40))
def relative(pic):
 return pic.crop(pic.getbbox()).tobytes()
for person in ['Teal','Clay']:
 for style in 'ABC':
  key=person+style
  total=0
  changes=0
  for i,(live,quiet) in enumerate(zip(cells(key+'_body'),cells(key+'_bodyq'))):
   if i%80<8: continue
   if i%80==8: normal=relative(live)
   total+=1
   changes+=normal!=relative(live)
   if style!='A':
    assert relative(live)==relative(quiet)
    assert relative(live)==normal,(key,i)
  print(key,'moving torso cells',total,'different from first walk after aligning',changes)
data=json.loads(Path('qa/marks.json').read_text())
for d in (2,6,8,10,14):
 for mode in ('B','upright','restore'):
  for i in range(8):
   pts=data[mode][80*d+44+i]
   for start in [8,16]:
    sx,sy,ex,ey,wx,wy,hx,hy=pts[start:start+8]
    assert max(abs(hx-wx),abs(hy-wy))<=1
    if mode=='B' and abs(wx-ex)>=2:
     assert (hx-wx)*(wx-ex)>=0,(d,i,pts)
 print('Hybrid',d,'8 runs x 3 studies. Fist centres adjacent to wrists.')
for who in ['Teal','Clay']:
 for style in 'BC':
  for gait in ['walk','run','idle']:
   pic=Image.open('previews/'+who+style+'-'+gait+'.gif')
   assert pic.n_frames==8
   t=0
   for j in range(8):
    pic.seek(j)
    t+=pic.info['duration']
   assert t=={'walk':720,'run':480,'idle':3830}[gait],t
   print(who,style,gait,pic.n_frames,t,'ms')
print('PASS')
