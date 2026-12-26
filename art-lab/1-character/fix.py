import re
s=open('chars.lua').read()
def block(n,key,text):
    global s
    a=s.index('C[%d] = {'%n); b=s.index(key+'=[[\n',a)+len(key)+4; e=s.index(']],',b)
    s=s[:b]+text.strip('\n')+'\n'+s[e:]
block(1,'torso','''
8 6 3211sS23
9 6 32111S23
10 7 3211223
11 8 321223
12 8 43223
13 8 43334
14 8 wWXyXW''')
block(1,'back','''
9 5 34
10 5 34
11 5 45
12 4 sk
13 4 sk
14 4 sk
15 4 Sk
16 4 sk''')
block(1,'front','''
9 13 423
10 13 4234
11 14 34
12 14 Ss
13 15 Ss
14 15 Ss
15 15 LSk
16 15 ss''')
block(2,'torso','''
8 7 f21sf2
9 7 f21f12
10 8 3212
11 8 3223
12 9 23
13 8 4334
14 8 wwyww''')
block(2,'back','''
9 6 34
10 6 34
11 6 34
12 5 45
13 5 34
14 5 45
15 5 Sk
16 5 sk''')
block(2,'front','''
9 13 42
10 13 4S
11 13 LS
12 14 Ss
13 14 Ss
14 14 Ss
15 14 SL
16 14 ss''')
block(5,'head','''
0 9 uu
1 7 uuuuuu
2 6 uuuuuuuu
3 5 uuuuuuuuu
4 5 uuuuuzzzz
5 4 uuuuuzzzzu
6 4 uuu uzzz
7 3 uu   zz''')
block(5,'torso','''
8 6 22233334
9 5 1222333344
10 5 1223333444
11 4 122233 3445
12 3 1222333 3445
13 2 12223334 345
14 2 1223334455
15 1 122 33 44 5
16 1 12  3  4  5
17 0 1   3    4''')
block(5,'back','''
11 4 u''')
block(5,'front','''
11 15 uu
12 16 uu
13 16 uz
14 17 uz
15 17 tu''')
block(5,'legs','''
15 8 uzzzz
16 8 uzzzz
17 8 uz uzz
18 8 uz  uz
19 8 uz  uz
20 7 tuz  uz
21 7 uz   uz
22 7 uz   uz
23 6 tuzz  uzz
24 6 zzz   zzzz''')
block(7,'head','''
0 7 JJj
1 5 hJJjJJj
2 4 hJjHJJJHJh
3 3 JJHhJHhHhHsL
4 3 hJhHJhHHskSks
5 2 JhHhJHhhsSSLS
6 2 hJ hJHh hksSk
7 1 JhH Jh    ks''')
block(7,'torso','''
8 2 hJ Jh 3211sS
9 1 JhH hh 32121SSs
10 2 hJ Jh s2132SSs
11 1 hH  h  k3121sS
12 2 h  J   ks312
13 2 J      ks43k
14 7 yYyXyYf
15 7 XyXXyXfc
16 7 yXwyXwec
17 6 XwyXwyX
18 6 X w yw w''')
block(8,'torso','''
8 5 223221
9 4 12222333d4
10 4 22223334cd
11 4 223333 4 d
12 3 233 3 3344
13 3 34  3 34 45
14 3 4   wXw 4 5
15 2 4   3 4  5''')
block(8,'head','''
2 10 1223
3 9 12223344
4 8 122234555
5 8 2234kkskKs
6 8 234deksSLs
7 8 34 ddeksk
8 7 d3  cdedk''')
block(8,'back','''
11 4 34
12 4 ks
13 4 ks
14 4 ks
15 4 ks
16 4 ss
17 4 sk''')
s=s.replace('rim=true,','rim=true,').replace('t="#75736f",u="#302628"','t="#c9c0a6",u="#302628"')
open('chars.lua','w').write(s)
b=open('build.lua').read()
b=b.replace('if ch.rim and not top[k-N] and not v[2]:match("%d") then c="t" end','if ch.rim and not v[2]:match("%d") and (not top[k-N] or (not top[k-1] and y<34)) then c="t" end')
open('build.lua','w').write(b)
sh=open('sheet.py').read()
sh=sh.replace("d=ImageDraw.Draw(out,'RGBA')","sh=Image.new('RGBA',out.size); d=ImageDraw.Draw(sh)\n    for n in range(8):\n        for row in (0,1): d.ellipse((n*44*k+14*k,H*row+43*k,n*44*k+34*k,H*row+47*k),fill=(20,15,25,80))\n    out.alpha_composite(sh); d=ImageDraw.Draw(out)")
sh=sh.replace("            d.ellipse((x+14*k,H*row+43*k,x+34*k,H*row+47*k),fill=(20,15,25,80))\n","")
open('sheet.py','w').write(sh)
