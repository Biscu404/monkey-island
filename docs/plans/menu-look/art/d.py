from a import *
def dim(im,k=.55):
    a=np.array(im).astype(float);a[...,:3]=a[...,:3]*k+np.array([8,12,26])*(1-k);return Image.fromarray(a.astype('uint8'))
IK,SO='3b2f2f','7a6450'
def base(on):
    im=dim(Image.open('beach.png').convert('RGBA'));d=ImageDraw.Draw(im)
    x,y,w,h=208,30,392,300
    text(im,48,34,'Settings','ffd884',True,2)
    for rx in (54,164):
        for Y in range(66,250,8): im.alpha_composite(ROPE,(rx,Y))
    for i,t in enumerate(('Screen','Controls','Accessibility','Language')):
        hot=t==on;button(im,38+(10 if hot else 0),82+i*36,140,t,hot)
    im.alpha_composite(plank(140),(38,262));ctext(im,108,273,'Back')
    f=nine(FRAME,12,w,h);shadow(im,f,x,y,4,5,110);im.alpha_composite(f,(x,y));im.alpha_composite(nine(PAPER,4,w-22,h-22),(x+11,y+11))
    return im,d,x+24,y+20,w-48
def switch(im,xr,y,v,hot=False):
    b=nine(TAB,4,44,20);im.alpha_composite(b,(xr-44,y))
    if v:
        d=ImageDraw.Draw(im);d.rectangle((xr-42,y+3,xr-4,y+15),fill=hexc('6f8d50'))
    k=nine(TABON,4,22,20);im.alpha_composite(k,(xr-22 if v else xr-44,y))
    t='On' if v else 'Off';text(im,xr-44-6-tw(t),y+3,t,IK if v else SO,False)
def pick(im,xr,y,v,w=120):
    for X,ch in ((xr-w,'<'),(xr-20,'>')): im.alpha_composite(nine(TAB,4,20,20),(X,y));ctext(im,X+10,y+9,ch)
    d=ImageDraw.Draw(im);d.rectangle((xr-w+22,y+1,xr-23,y+17),fill=hexc('f0e2c4'),outline=hexc('7a5236'));ctext(im,xr-w/2,y+9,v,IK,False)
def foot(im,x,w,msg,ap,normal='Back to normal'):
    y=290;tb=nine(TAB,4,tw(normal)+20,22);im.alpha_composite(tb,(x-4,y));ctext(im,x-4+tb.width/2,y+10,normal)
    if ap:
        tb=nine(TABON,4,70,22);d=ImageDraw.Draw(im);d.rectangle((x+w-68,y-2,x+w+5,y+23),outline=hexc('d9962e'),width=2);im.alpha_composite(tb,(x+w-66,y));ctext(im,x+w-31,y+10,'Apply',IK,False)
    if msg:
        text(im,x+w-74-tw(msg)if ap else x+w-tw(msg),y+4,msg,'8a4a22' if ap else SO,False)
def screen():
    im,d,x,y,w=base('Screen')
    rows=[('Full screen','Alt+Enter does the same',('s',1),1),('Monitor','Which screen the game is on',('p','2'),0),('V-Sync','Stops the picture from tearing',('s',1),0),('Highest frame rate','Lower keeps a laptop cooler',('p','60'),1),('Show frame rate','A small number in the corner',('s',0),0)]
    for i,(a,b,c,ch) in enumerate(rows):
        Y=y+6+i*44
        if ch: d.rectangle((x-6,Y-5,x+w+5,Y+33),fill=hexc('ead29a'));d.rectangle((x-6,Y-5,x-4,Y+33),fill=hexc('d9962e'))
        text(im,x,Y,a,IK,False);text(im,x,Y+14,b,SO,False)
        (switch if c[0]=='s' else pick)(im,x+w,Y+4,c[1])
        if i<4: 
            for q in range(x,x+w,4): d.point((q,Y+36),fill=hexc('a98a5c'))
    foot(im,x,w,'2 changes',True);return im
def keyb(im,xr,y,s,wait=False):
    w=max(18,tw(s)+10);d=ImageDraw.Draw(im);d.rectangle((xr-w,y,xr,y+15),fill=hexc('d9962e' if wait else '3b2f2f'));d.rectangle((xr-w,y+14,xr,y+16),fill=hexc('8a4a22' if wait else '1c1418'));ctext(im,xr-w/2+.5,y+7,s,IK if wait else 'f0e2c4',False)
def controls():
    im,d,x,y,w=base('Controls');c=(w-24)//2
    def grp(X,Y,t,rows):
        text(im,X,Y,t,'8a4a22',False);d.line((X+tw(t)+6,Y+7,X+c,Y+7),fill=hexc('a98a5c'));Y+=18
        for a,k in rows:
            wt=k=='press a key'
            if wt:d.rectangle((X-4,Y-2,X+c+3,Y+17),fill=hexc('ead29a'))
            text(im,X,Y+1,a,IK,False);keyb(im,X+c,Y,k,wt);Y+=20
        return Y+6
    Y=grp(x,y,'Moving',[('Walk up','W'),('Walk left','A'),('Walk down','S'),('Walk right','D'),('Sprint','Shift'),('Crouch','Ctrl'),('Step aside','Space')])
    grp(x,Y,'Fighting',[('Strike, chop','Left mouse'),('Guard','Right mouse')])
    Y=grp(x+c+24,y,'Hands',[('Use, take','E'),('Stash','R'),('Drop','Q'),('Give','G'),('The wheel','press a key')])
    grp(x+c+24,Y,'Other',[('Map','M'),('Skills','K'),('Help up','C'),('Talk','Enter')])
    # scroll bar
    d.rectangle((x+w+7,y,x+w+9,y+250),fill=hexc('b89a6a'));d.rectangle((x+w+6,y,x+w+10,y+150),fill=hexc('6b4630'))
    foot(im,x,w,'Press the new key',False,'All keys back to normal');return im
def friend():
    im=dim(Image.open('beach.png').convert('RGBA'));d=ImageDraw.Draw(im);x,y,w,h=170,40,300,280
    f=nine(FRAME,12,w,h);shadow(im,f,x,y,4,5,110);im.alpha_composite(f,(x,y));im.alpha_composite(nine(PAPER,4,w-22,h-22),(x+11,y+11));x+=26;w-=52;y+=20
    text(im,x,y,'Play with a friend on this PC','8a4a22',False)
    for i,(a,v) in enumerate((('Mode','Action points'),('Points refill','Every 6 hours'),('First start','Spread out'),('Island','Sector 1'))): text(im,x,y+27+i*28,a,IK,False);pick(im,x+w,y+24+i*28,v,146)
    button(im,x+(w-200)//2,y+140,200,'Host this island',True)
    text(im,x,y+178,"Friend's address",IK,False);d.rectangle((x+w-146,y+175,x+w-1,y+192),fill=hexc('f0e2c4'),outline=hexc('7a5236'));text(im,x+w-140,y+177,'127.0.0.1',IK,False)
    button(im,x,y+204,w//2-4,'Join');button(im,x+w//2+4,y+204,w//2-4,'Back');return im
if __name__=='__main__':
    save(screen(),'settings-screen');save(controls(),'settings-controls');save(friend(),'friend')
