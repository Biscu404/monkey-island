from PIL import Image
from pathlib import Path
import json,sys,shutil
dest=Path(sys.argv[1])
cells={}
atlas=Image.new("RGBA",(4096,8000))
lookup={}
for p in sorted(Path('sheets').glob('*_*.png')):
 im=Image.open(p).convert("RGBA")
 ids=[]
 for i in range(1462):
  x,y=i%24*32,i//24*40
  tile=im.crop((x,y,x+32,y+40))
  raw=tile.tobytes()
  if raw not in cells:
   j=len(cells)
   assert j<25600
   atlas.paste(tile,(32*(j%128),40*(j//128)))
   cells[raw]=j
  ids.append(cells[raw])
 lookup[p.stem]=ids
print(len(cells),len(lookup))
assert len(lookup)>=172
atlas.crop((0,0,4096,40*((len(cells)+127)//128))).save(dest/'layers.png')
(dest/'tiles.gd').write_text('extends RefCounted\nconst RAW="""'+json.dumps(lookup,separators=(',',':')).replace('],','],\n')+'"""\n')
for name in ['TealB08','TealC08','TealVF07']:
 shutil.copy2('sheets/'+name+'.png',dest)

