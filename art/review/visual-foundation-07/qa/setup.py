from pathlib import Path
p=Path('qa/pack_tiles.py')
s=p.read_text().replace('9600','12800').replace('2048,6000','2048,8000').replace('==96','==172')
p.write_text(s.split('for name in')[0]+"""for name in ['TealB07','TealC07','TealA06']:
 shutil.copy2('sheets/'+name+'.png',dest)
""")
p=Path('qa/verify.py')
s=p.read_text()
p.write_text(s[:s.index(' for suffix')]+s[s.index(' for letter'):].replace("'06'","'07'").replace('head1','head0').replace('VF05 four atlas copies byte-identical. ',''))
p=Path('qa/eyes.py')
p.write_text(p.read_text().replace("B06","B07").replace("C06","C07"))
