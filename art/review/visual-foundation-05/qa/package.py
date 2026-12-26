from pathlib import Path
from zipfile import ZipFile,ZIP_DEFLATED
import hashlib,shutil
a=Path.cwd()
b=a.parents[2]/'build'/'VisualFoundation05'
v=b/'.vf05-source'
assert (a/'qa/check-final.txt').read_text().strip().endswith("PASS")
for size in ('1280x720','1920x1080'):
 log=(a/'qa'/(size+'.log')).read_text()
 assert 'VF05 PASS' in log and 'mismatches 0' in log and 'SCRIPT ERROR' not in log
for fn in ['review.md','research.md','verification.md']:
 shutil.copy2(a/fn,b/fn)
with ZipFile(b/'MonkeyIsland-win.zip','w',ZIP_DEFLATED,compresslevel=5) as z:
 for name in ['MonkeyIsland.exe','review.md','verification.md','research.md']:z.write(b/name,name)
with ZipFile(b/'VisualFoundation05-source.zip','w',ZIP_DEFLATED,compresslevel=5) as z:
 for base,folder in [(v,'Viewer'),(a,'Artwork')]:
  for p in base.rglob('*'):
   if p.is_file() and '.godot' not in p.parts and not p.name.startswith('test.'):
    z.write(p,folder+'/'+p.relative_to(base).as_posix())
for path in b.glob('*.zip'):
 with ZipFile(path) as z:
  assert z.testzip() is None
  if 'source' in path.name:
   assert 'Viewer/project.godot' in z.namelist()
   assert len([n for n in z.namelist() if n.endswith('.aseprite')])==11
  else: assert hashlib.sha256(z.read('MonkeyIsland.exe')).digest()==hashlib.sha256((b/'MonkeyIsland.exe').read_bytes()).digest()
  print(path.name,path.stat().st_size,len(z.namelist()),'PASS')

