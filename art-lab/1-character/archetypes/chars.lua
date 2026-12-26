-- The eight survivors, drawn row by row. Each line: "row col pixels". Digits are the tinted top.
-- Grid: column 10 = middle of the feet (canvas 24), row 0 = canvas row 19, soles on row 24.
local C = {}

C[1] = { name="Grown up",
head=[[
1 8 JjjJ
2 7 JjjJJH
3 7 HJHHsL
4 7 HHskSks
5 8 hsSSLS
6 9 ksSk
7 9 ks
]],
torso=[[
8 6 3211sS23
9 6 32111S23
10 7 3211223
11 8 321223
12 8 43223
13 8 43334
14 8 wWXyXW
]],
back=[[
9 5 34
10 5 34
11 5 45
12 4 sk
13 4 sk
14 4 sk
15 4 Sk
16 4 sk
]],
front=[[
9 13 423
10 13 4234
11 14 34
12 14 Ss
13 15 Ss
14 15 Ss
15 15 LSk
16 15 ss
]],
legs=[[
15 7 pQQQqp
16 7 pQqpQp
17 7 qQp pQq
18 7 qqp pQp
19 7 pQp  Qqp
20 7 qqp  qQp
21 7 qqp  qqp
22 7 pp   qp
23 6 WxW  WxXX
24 6 wwW  wwWW
]],
rig={hipb=8,hipf=12,shb={6,9},shf={13,9},arm={sleeve=3,w=2},leg={"Q","q","p",nil,"x","w"},w=2},
}

C[2] = { name="The passenger",
head=[[
0 7 jyj
1 6 jyyyj
2 7 XjXjyjj
3 7 XXXxjXsL
4 6 xXxskSks
5 6 x xsSSLS
6 9 ksSk
7 9 ks
]],
torso=[[
8 7 f21sf2
9 7 f21f12
10 8 3212
11 8 3223
12 8 323
13 8 3334
14 8 wwyww
15 7 43
16 7 4
17 6 5
]],
back=[[
9 6 34
10 6 34
11 6 34
12 5 45
13 5 34
14 5 45
15 5 Sk
16 5 sk
]],
front=[[
9 13 42
10 13 4S
11 13 LS
12 14 Ss
13 14 Ss
14 14 Ss
15 14 SL
16 14 ss
]],
legs=[[
15 8 aAAaa
16 8 aAaAa
17 8 aA aA
18 8 aA aA
19 8 aA sS
20 8 aa aSa
21 8 aa  Aa
22 8 aa  sk
23 7 WxW  sSS
24 7 wwW  kss
]],
map={a="#343a48",A="#4c5468"},
rig={hipb=8,hipf=12,shb={7,9},shf={13,9},arm={sleeve=6,w=2,sleevef=1},leg={"A","a","a",nil,"x","w"},w=2},
}

C[3] = { name="The heavy",
head=[[
2 8 HJJH
3 7 HJsSSL
4 7 HskkSks
5 7 ksSSSLS
6 7 khJJJJh
7 8 hhJhh
]],
torso=[[
7 5 33     333
8 4 32211hsS11123
9 4 4321111S11223
10 5 432111112234
11 6 43211223344
12 7 4322223
13 7 4333334
14 6 wWWXyXWWw
]],
back=[[
9 3 345
10 2 3445
11 2 4455
12 2 Ssk
13 2 Ssk
14 2 Ssk
15 2 sskk
16 2 SSk
17 2 sk
]],
front=[[
9 15 423
10 15 4234
11 15 4334
12 15 kLSs
13 15 kLSs
14 16 SSk
15 16 Ssk
16 16 LSS
17 16 sk
]],
legs=[[
15 6 wXXXXxxxw
16 6 WXXxwXxxw
17 5 WXXx  WXxx
18 5 WXx   WXxw
19 4 WXXx    XXxw
20 4 WXx     XXx
21 4 Wxx     Xxx
22 4 wW      xW
23 3 WxxW    WxXXx
24 3 wwwW    wwWWW
]],
rig={hipb=7,hipf=12,shb={4,9},shf={15,9},arm={sleeve=3,w=3},leg={"X","x","W",nil,"x","w"},w=3},
}

C[4] = { name="The runner",
head=[[
0 9 HJj
1 6 HH HjjJH
2 4 HJJHnNHJHsL
3 4 Hh  HHsSSLL
4 3 h    HskSks
5 9 sSSLS
6 9 ksk
7 9 ks
]],
torso=[[
8 6 112111sS
9 4 3221s2112S
10 3 43 k321223
11 3 4   322233
12 2 4    32233
13 8 32234
14 8 wxXxw
15 8 222334
16 7 3322334
17 7 4 33 44
]],
back=[[
9 6 sk
10 5 Ss
11 5 sk
12 4 Ss
13 4 sk
14 4 ec
15 4 dc
16 5 sk
]],
front=[[
9 14 Ss
10 14 kSs
11 15 Ss
12 15 kSs
13 16 Ss
14 16 fe
15 16 ed
16 17 Ss
]],
legs=[[
15 8 wXXXxw
16 7 WXXxXxw
17 7 XxW  SSs
18 6 SSk    Ss
19 6 Ss     Ss
20 5 fed     fe
21 5 edc     ed
22 4 fed      fe
23 3 sSk       sSS
24 3 kk        kkk
]],
rig={hipb=8,hipf=12,shb={7,9},shf={14,9},arm={sleeve=0,w=2,wrap=true},leg={"S","s","k","wrap","S","k"},w=2,lean=1},
}

C[5] = { name="The silhouette",
head=[[
0 9 uu
1 7 uuuuuu
2 6 uuuuuuuu
3 5 uuuuuuuuu
4 5 uuuuuzzzz
5 4 uuuuuzzzzu
6 4 uuu uzzz
7 3 uu   zz
]],
torso=[[
8 6 22233334
9 5 1222333344
10 5 1223333444
11 4 122233 3445
12 3 1222333 3445
13 2 12223334 345
14 2 1223334455
15 1 122 33 44 5
16 1 12  3  4  5
17 0 1   3    4
]],
back=[[
11 4 u
]],
front=[[
11 15 uu
12 16 uu
13 16 uz
14 17 uz
15 17 tu
]],
legs=[[
15 8 uzzzz
16 8 uzzzz
17 8 uz uzz
18 8 uz  uz
19 8 uz  uz
20 7 tuz  uz
21 7 uz   uz
22 7 uz   uz
23 6 tuzz  uzz
24 6 zzz   zzzz
]],
map={t="#c9c0a6",u="#302628",z="#1e181e"},
rim=true,
rig={hipb=8,hipf=12,shb={6,10},shf={14,10},arm={sleeve=2,w=2,c={"u","z"}},leg={"u","z","z",nil,"u","z"},w=2},
}

C[6] = { name="The wreck-dweller",
head=[[
1 8 NNnn
2 6 nNNNfnnM
3 5 nnMnnnMsL
4 4 nM HHskSks
5 4 M  HhsSSLS
6 9 ksSk
7 8 ceks
]],
torso=[[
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
18 5 n  4 4 5
]],
back=[[
9 5 34
10 5 34
11 5 34
12 4 334
13 4 34
14 4 34
15 5 Sk
16 5 sk
]],
front=[[
9 13 cfe
10 13 cedc
11 14 ec
12 13 cfed
13 14 XxW
14 14 ed
15 14 LSk
16 14 ss
]],
legs=[[
15 7 xXXXxw
16 7 xXxWXx
17 7 xXx WXx
18 7 xXx deX
19 7 xXx  cXx
20 7 XyX  xXx
21 7 xXx  xxW
22 7 WW   ce
23 6 WxxW WxXXy
24 6 wwww wwwWW
]],
map={G="#343a48"},
rig={hipb=8,hipf=12,shb={6,9},shf={13,9},arm={sleeve=0,w=2,c={"e","c"},cuff=6,backshirt=true},leg={"X","x","W",nil,"x","w"},w=2},
}

C[7] = { name="The islander",
head=[[
0 7 JJj
1 5 hJJjJJj
2 4 hJjHJJJHJh
3 3 JJHhJHhHhHsL
4 3 hJhHJhHHskSks
5 2 JhHhJHhhsSSLS
6 2 hJ hJHh hksSk
7 1 JhH Jh    ks
]],
torso=[[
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
18 6 4 34 4 5
]],
back=[[
9 5 sk
10 5 sk
11 5 sk
12 5 sk
13 5 sk
14 5 sk
15 5 Sk
16 5 sk
]],
front=[[
9 14 Ss
10 14 Ss
11 14 kSs
12 14 yY
13 14 kSs
14 14 Ss
15 14 LSk
16 14 ss
]],
legs=[[
15 8 kssk
16 8 ss sS
17 8 sk sS
18 8 sk sSs
19 8 ss  Ss
20 7 sSk  sS
21 7 ss   sS
22 7 sk   sk
23 6 sSSk  sSSS
24 6 kkkk  kkkk
]],
skin={k="#3e2c1d",s="#5d3f29",S="#8c664e",L="#aa8062"},
rig={hipb=8,hipf=12,shb={6,9},shf={14,9},arm={sleeve=0,w=2},leg={"S","s","k",nil,"S","k"},w=2},
}

C[8] = { name="The weathered one",
head=[[
2 10 1223
3 9 12223344
4 8 122234555
5 8 2234kkskKs
6 8 234deksSLs
7 8 34 ddeksk
8 7 d3  cdedk
]],
torso=[[
8 5 223221
9 4 12222333d4
10 4 22223334cd
11 4 223333 4 d
12 3 233 3 3344
13 3 34  3 34 45
14 3 4   wXw 4 5
15 2 4   3 4  5
]],
back=[[
11 4 34
12 4 ks
13 4 ks
14 4 ks
15 4 ks
16 4 ss
17 4 sk
]],
front=[[
10 13 323
11 14 43
12 14 4Ss
13 15 Ss
14 15 ks
15 15 ks
16 15 LS
17 15 sk
]],
legs=[[
15 8 aAAaa
16 8 aAaAa
17 8 aa  Aa
18 7 aa   Aa
19 7 kS   aa
20 7 ks    sS
21 7 aa   sk
22 8 sk   sk
23 7 xXW  xXXy
24 7 www  wwWW
]],
map={K="#171319",a="#2e1f16",A="#453120"},
skin={k="#453120",s="#8c664e",S="#aa8062",L="#c9c0a6"},
rig={hipb=8,hipf=12,shb={6,11},shf={14,11},arm={sleeve=2,w=2,thin=true},leg={"A","a","a",nil,"x","w"},w=2,hdx=1,hdy=1},
}
return C
