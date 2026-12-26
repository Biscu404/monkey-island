from PIL import Image
for who,name in enumerate(['Teal','Clay']):
 ref=Image.open('sheets/'+name+'B07.png').convert('RGBA')
 for z in [2,3]:
  sheet=Image.open('qa/'+str(210*z)+'-sheet'+str(who)+'.png').convert('RGB')
  samples=0
  for col,d in enumerate([2,14,6,10,8]):
   for row in range(16):
    idx=80*d+(8+row if row<8 else 36+row)
    for y in range(5,44):
     for x in range(8,40):
      c=ref.getpixel((idx%24*48+x,idx//24*48+y))
      if c[3]!=255:continue
      pixel=sheet.getpixel(((col*42+21+x-24)*z,(row*44+22+y-25)*z))
      assert max(abs(c[k]-pixel[k]) for k in range(3))<=2,(name,d,row,x,y,c,pixel)
      samples+=1
  print(name,z,'x',80,'poses at five headings,',samples,'opaque samples matched')
  for gait in ['Walk','Run']:
   gif=Image.open(f'previews/{name}-Beach-{gait}-{360*z}.gif')
   assert gif.n_frames==8
   for f in range(8):gif.seek(f);gif.load()
print('PASS')
