from pathlib import Path
from zipfile import ZipFile,ZIP_DEFLATED
import hashlib,shutil
a=Path.cwd()
b=a.parents[2]/'build'/'VisualFoundation06'
v=b/'.vf06-source'
assert (a/'qa/check-final.txt').read_text().strip().endswith("PASS")
assert (a/'qa/verified.txt').read_text().strip().endswith("PASS")
assert 'Disconnected limbs\t0\tof\t56320' in (a/'qa/strict.log').read_text()
assert (a/'qa/survivor.log').read_text().count("reopen PASS")==10
assert (a/'qa/lua.log').read_text().count("reopen PASS")==20
assert (a/'qa/studies.log').read_text().count("reopen PASS")==2
for size in ('1280x720','1920x1080'):
 log=(a/'qa'/(size+'.log')).read_text()
 assert 'VF06 PASS' in log and log.count('mismatches 0')==13 and 'SCRIPT ERROR' not in log and 'FAIL' not in log
 assert "Equipment / secondary / legs / vertical route exercised" in log
 assert (a/'qa'/(size+'.log')).stat().st_mtime>(b/'MonkeyIsland.exe').stat().st_mtime
docs=['review.md','research.md','verification.md']
for fn in docs:shutil.copy2(a/fn,b/fn)
with ZipFile(b/'MonkeyIsland-win.zip','w',ZIP_DEFLATED,compresslevel=5) as z:
 for name in ['MonkeyIsland.exe',*docs]:z.write(b/name,name)
with ZipFile(b/'VisualFoundation06-source.zip','w',ZIP_DEFLATED,compresslevel=5) as z:
 for base,folder in [(v,'Viewer'),(a,'Artwork')]:
  for p in base.rglob('*'):
   if p.is_file() and '.godot' not in p.parts and not p.name.startswith('test.'):
    z.write(p,folder+'/'+p.relative_to(base).as_posix())
for path in b.glob('*.zip'):
 with ZipFile(path) as z:
  assert z.testzip() is None
  if 'source' in path.name:
   assert 'Viewer/project.godot' in z.namelist()
   assert len([n for n in z.namelist() if n.endswith('.aseprite')])==33
   assert len([n for n in z.namelist() if n.endswith('.gif')])==30
  else: assert hashlib.sha256(z.read('MonkeyIsland.exe')).digest()==hashlib.sha256((b/'MonkeyIsland.exe').read_bytes()).digest()
  print(path.name,len(z.namelist()),'entries verified')
print('PASS')
