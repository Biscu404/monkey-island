from PIL import Image
from pathlib import Path
import json,sys,shutil
dest=Path(sys.argv[1])
cells={}
atlas=Image.new("RGBA",(2048,6000))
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
   assert j<9600
   atlas.paste(tile,(32*(j%64),40*(j//64)))
   cells[raw]=j
  ids.append(cells[raw])
 lookup[p.stem]=ids
print(len(cells),len(lookup))
assert len(lookup)==96
atlas.crop((0,0,2048,40*((len(cells)+63)//64))).save(dest/'layers.png')
(dest/'tiles.gd').write_text('extends RefCounted\nconst RAW="""'+json.dumps(lookup,separators=(',',':')).replace('],','],\n')+'"""\n')
for name in ['Teal','Clay']:
 shutil.copy2('sheets/'+name+'B06.png',dest)





shutil.copy2('sheets/TealC06.png',dest)
