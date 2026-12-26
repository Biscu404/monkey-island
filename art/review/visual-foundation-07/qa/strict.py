from pathlib import Path
src=Path('sources/studio.lua').read_text().split('local function produce')[0]
old=Path('sources/VF06/strict.lua').read_text()
tail=old[old.index('local bad='):]
tail=tail.replace('   local ims=pose','   local ims=pose').replace('    for _,pair','    ims[4]:drawImage(ims[22]) ims[16]:drawImage(ims[23])\n    for _,pair')
Path('qa/strict.lua').write_text(src+tail)
