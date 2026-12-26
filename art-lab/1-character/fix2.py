exec(open('fix.py').read().split("block(1,'torso'")[0])
block(2,'head','''
0 7 jyj
1 6 jyyyj
2 7 XjXjyjj
3 7 XXXxjXsL
4 6 xXxskSks
5 6 x xsSSLS
6 9 ksSk
7 9 ks''')
block(2,'torso','''
8 7 f21sf2
9 7 f21f12
10 8 3212
11 8 3223
12 9 23
13 8 4334
14 8 wwyww
15 7 4
16 7 4
17 6 5''')
block(6,'torso','''
6 3 ee
7 2 fecd
8 2 ecdc e3211sGe
9 2 roOR ed321GGce
10 2 ecdc  32GG12d
11 2 dccc  3GG122
12 3 cc   GG1oO3
13 7 G3roo4
14 6 wWXfdXWw
15 4 Nn fen
16 4 nfeM
17 5 nM
18 5 n''')
open('chars.lua','w').write(s)
