from PIL import Image,ImageDraw,ImageFont
F=lambda s:ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',s)
def sheet(items,cols,out,w=640,h=360):
    r=-(-len(items)//cols); o=Image.new('RGB',(cols*(w+10)-10,r*(h+10)-10),(20,24,20)); d=ImageDraw.Draw(o)
    for i,(p,t) in enumerate(items):
        x,y=i%cols*(w+10),i//cols*(h+10); im=Image.open(p).convert('RGB')
        im=im.resize((w,h),Image.LANCZOS) if im.size!=(w,h) else im
        o.paste(im,(x,y)); d.text((x+14,y+10),t,font=F(24),fill='white',stroke_width=4,stroke_fill=(20,24,20))
    o.save(out)
W='/tmp/w/'
sheet([(W+f'now_{c}.png',t) for c,t in zip('abcdefghi',['1. west','2. north','3. by the lake','4. inland from West Bay','5. middle','6. east','7. southeast','8. south','9. behind Crash Beach'])],3,W+'1-today-nine-places.png')
lk=Image.open('/mnt/project-files/forest-plan/5-lake.png').convert('RGB').crop((0,780,1280,1452)); lk.crop((60,0,1254,672)).save(W+'lake.png')
N=[('pines','The Pines'),('gold','Gold Plains'),('berry','Berry Meadow'),('old','Old Forest'),('pale','Pale Wood'),('boulder','Boulder Fields'),('palm','Palm Coast'),('broken','Broken Wood'),('crab','Crab Rocks'),('sands','White Sands')]
sheet([(W+f'new_{a}_x.png',t) for a,t in N]+[(W+'lake.png','Lakeside (the lake sketch)')],3,W+'2-planned-eleven-areas.png')
sheet([(W+'now_islet.png','TODAY: patches everywhere, no reason'),(W+'new_islet_x4.png','PLANNED: few patches, each with a reason')],2,W+'4-one-patch-with-a-reason.png',900,506)
