# python src/build.py  -> page/index.html and check pictures
import sys,json,importlib
sys.path.insert(0,'D:/Monkey Island/art-lab/forests/src'); sys.dont_write_bytecode=True
from core import *
R="D:/Monkey Island/art-lab/forests/"
LEG=["...OPPpPPO..|...OPPOPpO..|...OPPOPpO..|...OFFOFFO..|....OO.OO...","...OPPpPPO..|...OPPOPpO..|..OPPO.OPpO.|..OFFO.OFFO.|...OO...OO..","...OPPpPPO..|...OPPOPpO..|...OPPOPpO..|...OFFOFFO..|....OO.OO...","...OPPpPPO..|..OPPO.OPpO.|..OPPO.OPpO.|..OFFO..OFO.|..OO.....O.."]
BODY="....OOOO....|...OHHHHO...|..OHHHHHHO..|..OHSSSSHO..|..OSeSSeSO..|..OSSSSSsO..|...OBbBBO...|..OTTTTTtOO.|.OSTTTtTTtSO|.OSTTTTTTtsO|.OsOTTTTtOsO|..O.PPPPpO.."
PAL=dict(O=(28,24,22),H=(52,40,32),S=(170,128,98),s=(140,102,78),e=(36,30,28),B=(70,54,42),b=(90,70,54),P=(82,86,92),p=(62,66,72),F=(44,36,30),T=(152,96,112),t=(119,75,87))
def person():
    i=Image.new('RGBA',(48,18))
    for f in range(4):
        b=f%2
        for y,row in enumerate(BODY.split('|')):
            for x,c in enumerate(row):
                if c!='.': i.putpixel((f*12+x,y+1-b),PAL[c]+(255,))
        for y,row in enumerate(LEG[f].split('|')):
            for x,c in enumerate(row):
                if c!='.': i.putpixel((f*12+x,y+13),PAL[c]+(255,))
    return i
D={'me':b64(person()),'forests':[]}
for k in ('butterfly_1','butterfly_2'): D[k]=b64(art(k))
for k in ('hop1','hop2','fly1','fly2'): D['b_'+k]=b64(im(LAB+f'flora/pines/yellowthroat_{k}.png'))
D['cloud']=b64(art('dark_grass_1'))
LIST=[('pines','The Pines',(),{}),('broken','Broken Wood',(True,),dict(twin=2)),('broken','Broken Wood',(False,),dict(twin=1,before=True)),('old','Old Forest',(),{})]
def one(t):
    mod,name,args,k=t; s=importlib.import_module('scene_'+mod).make(*args); d=s.build(); d.update(name=name,start=s.start,**k); return d
if __name__=='__main__':
    from concurrent.futures import ProcessPoolExecutor
    with ProcessPoolExecutor(3) as ex: D['forests']=list(ex.map(one,LIST))      # each forest on its own, three at a time
    for d in D['forests']: print(d['name'],len(d['trees']),'trees',len(d['plants']),'plants')
    open(R+'page/index.html','w',encoding='utf8').write(open(R+'src/page.html',encoding='utf8').read().replace('/*DATA*/null',json.dumps(D,separators=(',',':'))))
