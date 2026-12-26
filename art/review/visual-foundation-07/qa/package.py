from pathlib import Path
from zipfile import ZipFile,ZIP_DEFLATED
import hashlib,shutil
a=Path.cwd()
b=a.parents[2]/'build'/'VisualFoundation07'
v=b/'.vf07-source'
q=a/'qa'
for report in ['verified.txt','eyes.txt','anatomy.txt','film.txt','pixels.txt','check-committed.txt','check-final.txt']:
 assert (q/report).read_text().strip().endswith('PASS'),report
print('Shared working folder check:',(q/'check-final.txt').read_text().splitlines()[:6])
print('Committed baseline with VF07:',(q/'check-committed.txt').read_text().strip().splitlines()[-1])
assert 'Disconnected limbs\t0\tof\t56320' in (q/'strict.log').read_text()
assert (q/'art.log').read_text().count('reopen PASS')==20
assert (q/'studies.log').read_text().count('reopen PASS')==2
for size in ['1280x720','1920x1080']:
 log=(q/(size+'.log')).read_text()
 assert 'VF07 PASS' in log and log.count('mismatches 0')==19 and 'SCRIPT ERROR' not in log and 'FAIL' not in log
 assert (q/(size+'.log')).stat().st_mtime>(b/'MonkeyIsland.exe').stat().st_mtime
for name in ['Teal','Clay']:
 for component in (a/'sheets').glob(name+'A_*.png'):
  assert component.read_bytes()==(a.parent/'visual-foundation-06'/'sheets'/component.name.replace('A_','B_')).read_bytes()
docs=['review.md','research.md','verification.md']
for name in docs:shutil.copy2(a/name,b/name)
for name,source in [('MonkeyIsland-win.zip',False),('VisualFoundation07-source.zip',True)]:
 path=b/name
 with ZipFile(path,'w',ZIP_DEFLATED,compresslevel=5) as z:
  if source:
   for base,folder in [(v,'Viewer'),(a,'Artwork')]:
    for p in base.rglob('*'):
     if not p.is_file() or '.godot' in p.parts or p.suffix=='.import' or p.name in ['debug.out','debug.log','trial.lua','setup.py']:continue
     z.write(p,folder+'/'+p.relative_to(base).as_posix())
  else:
   for f in ['MonkeyIsland.exe',*docs]:z.write(b/f,f)
 with ZipFile(path) as z:
  assert z.testzip() is None
  if not source:assert z.read('MonkeyIsland.exe')==(b/'MonkeyIsland.exe').read_bytes()
  else:
   assert 'Viewer/project.godot' in z.namelist()
   assert 'Artwork/sources/TealB-Hybrid.aseprite' in z.namelist()
   assert 'Viewer/marks.gd' in z.namelist()
  print(name,len(z.namelist()),'entries verified')
files=['MonkeyIsland.exe','MonkeyIsland-win.zip','VisualFoundation07-source.zip']
(b/'SHA256SUMS.txt').write_text(''.join(hashlib.sha256((b/p).read_bytes()).hexdigest()+'  '+p+'\n' for p in files))
print('Archive integrity verified')
