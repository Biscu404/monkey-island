from PIL import Image
from pathlib import Path
for name in ['Teal','Clay']:
 a=Image.open(Path('../../../build/VisualFoundation05/.vf05-source')/(name+'.png')).convert('RGBA')
 b=Image.open('sheets/'+name+'05.png').convert('RGBA')
 def rect(pic,x,y):return pic.crop((48*x,48*y,48*x+48,48*y+48))
 def delta(x,y):return sum(u!=v for u,v in zip(x.get_flattened_data(),y.get_flattened_data()))
 for title,frames in [('04-8',[rect(a,0,8+i) for i in range(8)]),('05-8',[rect(b,i*2,60) for i in range(8)]),('05-16',[rect(b,i,60) for i in range(16)])]:
  values=[delta(frame,frames[(j+1)%len(frames)]) for j,frame in enumerate(frames)]
  print(name,title,'mean',round(sum(values)/len(values),1),'largest',max(values),'successive RGBA differences',values)

