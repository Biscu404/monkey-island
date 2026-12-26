from PIL import Image
for i,name in [(1,'Teal'),(3,'Clay')]:
 a=Image.open('qa/base%d.png'%i).convert('RGBA')
 b=Image.open('sheets/'+name+'05.png').convert('RGBA')
 def cell(j):
  x,y=j%24*48,j//24*48
  return b.crop((x,y,x+48,y+48))
 diff=[(x-20,y-40) for y in range(40) for x in range(40) if a.getpixel((x,y))[3]==255 and a.getpixel((x,y))!=cell(1280).getpixel((x+4,y))]
 print(name,"VF03 opaque differences",diff)
 for j in range(1459):
  im=cell(j)
  box=im.getchannel('A').point(lambda x:255 if x==255 else 0).getbbox()
  assert min(box)>0 and max(box)<48
  if 1440<=j<1456 or j==1280: assert box[3]-box[1]==32,(j,box)
 print('32px turn and clear borders PASS')
 assert not diff
 for k in (8,44):
  for m,n in [(0,8),(8,12),(20,16)]:
   def delta(x,y):return sum(u!=v for u,v in zip(x.get_flattened_data(),y.get_flattened_data()))
   values=[delta(cell(80*d+k+m+j),cell(80*d+k+m+(j+1)%n)) for d in [0,2,4,6,8,10,12,14,16,17] for j in range(n)]
   print('walk' if k==8 else 'run',n,'mean changed pixels',round(sum(values)/len(values),1),'max',max(values),'identical',values.count(0))
 for clip in ['walk','run','idle','clockwise','counter']:
  gif=Image.open('previews/'+name+'-'+clip+'.gif')
  print(clip,gif.n_frames)
  for frame in range(gif.n_frames):gif.seek(frame);gif.load()

