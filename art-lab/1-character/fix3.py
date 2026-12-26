exec(open('fix.py').read().split("block(1,'torso'")[0])
block(2,'torso','''
8 7 f21sf2
9 7 f21f12
10 8 3212
11 8 3223
12 8 323
13 8 3334
14 8 wwyww
15 7 43
16 7 4
17 6 5''')
block(4,'torso','''
8 6 112111sS
9 4 3221s2112S
10 3 43 k321223
11 3 4   322233
12 2 4    32233
13 8 32234
14 8 wxXxw
15 8 222334
16 7 3322334
17 7 4 33 44''')
block(6,'torso','''
6 3 ee
7 2 fecd
8 2 ecdc e211112e
9 2 roOR 3211122c
10 2 ecdc 32211123
11 2 dccc 32221223
12 3 cc   3222123
13 7 3322234
14 6 wWXfdXWw
15 4 Nn fen234
16 4 nfeM33444
17 5 nM 4 4 5
18 5 n''')
block(7,'torso','''
8 2 hJ Jh 3211sS
9 1 JhH hh 32112SSs
10 2 hJ Jh s2112SSs
11 1 hH  h  3211122
12 2 h  J   3221123
13 2 J      3322233
14 7 yYyXyYf
15 7 2232233f
16 7 3223233c
17 6 33233434
18 6 4 34 4 5''')
open('chars.lua','w').write(s)
