from b import *
def ladder(im,cx,top,L=None,friend=True):
    w=172;x=cx-w//2;y=top+54
    for rx in (x+15,x+w-19):
        for Y in range(top,y+124,8): im.alpha_composite(ROPE,(rx,Y))
    p=nine(PAPER,4,w,32);shadow(im,p,x,y-10);im.alpha_composite(p,(x,y-10))
    text(im,x+8,y-8,'Your name','7a6450',False);d=ImageDraw.Draw(im);d.rectangle((x+7,y+4,x+w-8,y+17),fill=(240,226,196),outline=hexc('7a5236'));text(im,x+11,y+4,'Biscu','3b2f2f',False)
    for i,t in enumerate(('Wake up on the island','Practise alone','Settings','Leave')): button(im,x,y+30+i*31,w,t,i==0)
    ctext(im,cx,y+164,'Play with a friend on this PC');text(im,6,H-16,'Early alpha 0.10')
def flat(im,cx,y,w=150):
    x=cx-w//2;p=nine(PAPER,4,w,34);shadow(im,p,x,y);im.alpha_composite(p,(x,y))
    text(im,x+8,y+2,'Your name','7a6450',False);d=ImageDraw.Draw(im);d.rectangle((x+7,y+15,x+w-8,y+29),fill=(240,226,196),outline=hexc('7a5236'));text(im,x+11,y+16,'Biscu','3b2f2f',False)
    button(im,x-14,y+40,w+28,'Wake up on the island',True);button(im,x,y+69,w,'Practise alone');button(im,x,y+98,72,'Settings');button(im,x+w-72,y+98,72,'Leave')
    ctext(im,cx,y+133,'Play with a friend on this PC');text(im,6,H-16,'Early alpha 0.10')
LN=dict(ramp=('ffe9b0','f7bd6b','e07f3c'),drop=(8,10,24,255));L=logo()
def shot(bg,kw,at,fn,name):
    im=Image.open(bg).convert('RGBA');fn(im);im.alpha_composite(logo(**kw),at);save(im,name)
cx=18+L.width//2;mx=(W-L.width)//2
shot('beach.png',{},(mx,16),lambda i:ladder(i,320,72),'day-hanging');shot('night.png',LN,(18,16),lambda i:ladder(i,cx,72),'night-hanging')
shot('beach.png',{},(mx,16),lambda i:flat(i,320,172),'day-flat');shot('night.png',LN,(18,16),lambda i:flat(i,cx,122),'night-flat')
for k in ('hanging','flat'):
    S=Image.new('RGB',(1920,2170),(20,20,28));S.paste(Image.open(f'day-{k}.png'),(0,0));S.paste(Image.open(f'night-{k}.png'),(0,1090));S.save(f'pair-{k}.png')
