from PIL import Image,ImageChops
from pathlib import Path
import json,sys,hashlib
v=Path(sys.argv[1])
m=json.loads((v/'tiles.gd').read_text().split('"""')[1])
atlas=Image.open(v/'layers.png').convert('RGBA')
def tile(pic,i,w,h,cols=24):
 x=i%cols*w
 y=i//cols*h
 return pic.crop((x,y,x+w,y+h))
cache={}
def component(key,i):
 idx=m[key][i]
 if idx not in cache:cache[idx]=tile(atlas,idx,32,40,64)
 return cache[idx]
for who in ['Teal','Clay']:
 for suffix in ['', 'quiet']:
  name=who+'05'+suffix+'.png'
  assert (v/name).read_bytes()==(Path('sources/VF05')/name).read_bytes()
 for letter in 'BC':
  ident=who+letter
  for q in ['', 'q']:
   sheet=Image.open('sheets/'+ident+'06'+('quiet' if q else '')+'.png').convert('RGBA')
   layers=['shadow','back'+q,'far'+q,'legs','body'+q,'bag'+q,'near'+q,'head1','tail'+q]
   for i in range(1456):
    out=Image.new('RGBA',(32,40))
    for layer in layers:out.alpha_composite(component(ident+'_'+layer,i))
    full=tile(sheet,i,48,48)
    if i>=1440:
     box=full.getchannel('A').point(lambda a:255 if a==255 else 0).getbbox()
     assert box[3]-box[1]==32,(ident,i,box)
    ref=full.crop((8,4,40,44))
    assert ref.tobytes()==out.tobytes(), (ident,i,q)
   print(ident,q or 'live',1456,'composites match. All neutral angles 32 rows.')
  for d in [2,14]:
   assert len({m[ident+'_head'+str(e)][d*80] for e in range(3)})==3
  for i in range(1440):
   h=component(ident+'_head1',i)
   top=h.getbbox()[1]
   for x in range(32):
    for y in range(top,top+4):
     assert h.getpixel((x,y))[:3]!=(139,88,65)
print('VF05 four atlas copies byte-identical. Three distinct Hybrid eye options. No VF05 brown key in crown.')
gifs=list(Path('previews').glob('*.gif'))
for p in gifs:
 im=Image.open(p)
 assert im.n_frames>=2
 for j in range(im.n_frames):im.seek(j);im.load()
print(len(gifs),'animations decoded')
print('PASS')
