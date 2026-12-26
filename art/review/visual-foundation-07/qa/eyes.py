from PIL import Image
from pathlib import Path
inks=['fff0cd','1a7579','132e39','64c8c0']
for who in ('Teal','Clay'):
 for version in ('05','B07','C07'):
  im=Image.open(('sources/VF05/' if version=='05' else 'sheets/')+who+version+'.png').convert('RGBA')
  spans=[]
  widths=[]
  for d in [2,14]:
   for f in range(80):
    if f==7:continue
    i=80*d+f
    x=i%24*48
    y=i//24*48
    eyes=[]
    for row in range(y+12,y+15):
     for col in range(x+14,x+35):
      c=im.getpixel((col,row))
      if bytes(c[:3]).hex() in inks:eyes.append(col-x)
    gaps=[b-a-1 for a,b in zip(eyes,eyes[1:]) if b>a+1]
    assert len(gaps)==1,(d,f,eyes)
    widths.append(len(eyes))
    spans.extend(gaps)
  print(who,version,len(spans),'nonblink forward diagonal cells. Nose gap',min(spans),max(spans),'eye marks',min(widths),max(widths))
  assert min(spans)==(1 if version=='05' else 2)
print('PASS')
