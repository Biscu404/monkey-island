exec(open('fix.py').read().split("block(1,'torso'")[0])
block(6,'torso','''
6 3 ee
7 2 fecd
8 2 ecdc 2111p21e
9 2 roOR 3211qe222
10 2 ecdc 321pq2223
11 2 dccc 32qp22223
12 3 cc   3qp222234
13 7 3qp222334
14 6 wWXfdXWww
15 4 Nn fen23344
16 4 nfeM3334445
17 5 nM 33344455
18 5 n  4 4 5''')
open('chars.lua','w').write(s)
