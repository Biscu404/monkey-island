# the survivor's walk frames, copied from art-lab/forests/src/build.py
from PIL import Image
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
