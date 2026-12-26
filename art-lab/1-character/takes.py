# seven new takes on number 1: same man, different drawing styles
s=open('archetypes/chars.lua').read()
head=s[:s.index('C[2] = {')]
RIG='rig={hipb=8,hipf=12,shb={6,9},shf={13,9},arm={sleeve=3,w=2},leg={"Q","q","p",nil,"x","w"},w=2},'
def ch(n,name,extra,h,t,b,f,l,rig=RIG):
    return 'C[%d] = { name="%s",%s\nhead=[[\n%s\n]],\ntorso=[[\n%s\n]],\nback=[[\n%s\n]],\nfront=[[\n%s\n]],\nlegs=[[\n%s\n]],\n%s\n}\n\n'%(n,name,extra,h.strip(),t.strip(),b.strip(),f.strip(),l.strip(),rig)
o=''
# 2 painted like the plane: broken outline, hard light, patches and wear
o+=ch(2,'Painted like the wreck','outline="broken",',
'''0 9 y  y
1 7 yjyyJy
2 6 jyyjJJJH
3 7 jJHLLL
4 7 JHskSkL
5 8 HsSSLL
6 9 ksSk
7 9 ks''','''8 5 11111sL134
9 5 1111122345
10 6 1f112345
11 7 1112455
12 7 2oO2455
13 7 2 o2 455
14 7 wYyXyXW
15 7 3     5''','''9 5 23
10 5 34
11 5 45
12 4 sk
13 4 sk
14 4 ed
15 4 Sk
16 4 sk''','''9 13 423
10 13 4234
11 14 45
12 14 LS
13 15 Ls
14 15 ed
15 15 LSk
16 15 ss''','''15 7 pQQQqp
16 7 QQqppp
17 7 Qqp pqp
18 7 Qqp pQp
19 7 Qqp  edp
20 7 qqp  deq
21 7 eqp  Qqp
22 7 p    qp
23 6 XyW  XyyX
24 6 wwW  wwWW''')
# 3 soft shapes, no outline, rim of light
o+=ch(3,'Soft shapes, no outline','outline="none",rim=true,map={t="#b48854"},',
'''1 8 hhhhh
2 7 hhhhhhh
3 6 hhhhhSSSS
4 6 hhhskkSkS
5 7 hhsSSSS
6 8 hsSSS
7 9 ss''','''8 6 332222333
9 6 332223333
10 6 332223333
11 7 32223334
12 7 32233334
13 7 33334444
14 7 33334444
15 7 3 3333 4''','''9 5 33
10 5 33
11 5 34
12 5 34
13 5 ss
14 5 ss
15 5 ss''','''9 15 33
10 15 33
11 15 33
12 15 34
13 16 SS
14 16 SS
15 16 SS''','''16 7 qqqqqqq
17 7 qqqqqqq
18 7 qqq qqq
19 7 qqq qqq
20 7 qqq qqq
21 7 qqq qqq
22 7 ppp ppp
23 6 wwww wwww
24 6 wwww wwww''','rig={hipb=8,hipf=12,shb={6,9},shf={15,9},arm={sleeve=5,w=2},leg={"q","q","p",nil,"w","w"},w=3},')
# 4 bold and clean: full outline, flat two tones, clear face and hands
o+=ch(4,'Bold and clean','outline="full",',
'''1 7 JJJJJ
2 6 JJJJJJJ
3 6 JJJSSSSS
4 6 JJSSKSSK
5 6 JsSSSSSS
6 7 sSSSSSS
7 9 sss''','''8 5 2222sSS222
9 5 22222S2222
10 6 44222222
11 7 4222222
12 7 4222222
13 7 4444444
14 7 wwwYYww''','''9 4 444
10 4 444
11 4 444
12 4 ss
13 4 ss
14 4 ss
15 3 sss
16 3 sss''','''9 14 222
10 14 222
11 14 444
12 15 SS
13 15 SS
14 15 SS
15 15 SSS
16 15 sSS''','''15 7 QQQQQQq
16 7 qqQQqQQ
17 7 qqq QQQ
18 7 qqq QQQ
19 7 qqq QQQ
20 7 qqq QQQ
21 7 qqq QQQ
22 7 qqq QQQ
23 6 xxxx XXXXX
24 6 wwww wwwww''','rig={hipb=7,hipf=12,shb={5,9},shf={14,9},arm={sleeve=3,w=3},leg={"Q","q","q",nil,"x","w"},w=3},')
# 5 tall and slim: real proportions, small head, long legs
o+=ch(5,'Tall and slim','outline="broken",',
'''-1 9 JjJ
0 8 JjjJH
1 8 HJsSL
2 8 HskSk
3 8 hsSSL
4 9 ksk
5 9 ks
6 9 ks''','''7 7 321sS23
8 7 3211223
9 8 32123
10 8 32123
11 8 32234
12 8 43334
13 8 wXyXw''','''8 6 34
9 6 34
10 6 45
11 6 sk
12 5 sk
13 5 sk
14 5 sk
15 5 Sk
16 5 sk''','''8 13 23
9 13 423
10 13 434
11 14 Ss
12 14 Ss
13 14 Ss
14 14 Ss
15 14 LS
16 14 ss''','''14 8 pQQqp
15 8 pQqQp
16 8 pQ pQ
17 8 qp pQ
18 8 qp pQ
19 8 qp  Qq
20 8 qp  Qq
21 8 qp  qq
22 8 pp  qp
23 7 WxW WxXX
24 7 wwW wwWW''','rig={hipb=8,hipf=12,shb={7,8},shf={13,8},arm={sleeve=3,w=2,thin=true},leg={"Q","q","p",nil,"x","w"},w=2},')
# 6 stocky and expressive: bigger head with a real face
o+=ch(6,'Short and solid','outline="broken",',
'''3 7 JjjjJ
4 6 JjjJJJHH
5 5 HJJHHHLLL
6 5 HJHSkkSkk
7 5 hHsSSKSSK
8 6 hsSSSSLLs
9 7 kskkkSk
10 8 kSSsk''','''11 6 32111123
12 5 3211112233
13 6 43211223
14 6 43222234
15 6 43333334
16 6 wWXXyXWW''','''12 4 34
13 4 34
14 4 sk
15 4 sk
16 4 Sk
17 4 sk''','''12 14 423
13 14 434
14 15 Ss
15 15 Ss
16 15 LSk
17 15 ss''','''17 7 pQQQQqp
18 7 qQqpqQp
19 7 qQp qQp
20 7 qqp qQp
21 7 qqp qqp
22 7 pp  qp
23 6 WxxW WxXXy
24 6 wwwW wwWWW''','rig={hipb=8,hipf=12,shb={6,12},shf={14,12},arm={sleeve=3,w=2},leg={"Q","q","p",nil,"x","w"},w=3},')
# 7 painterly: coloured edges instead of ink, dithered cloth
o+=ch(7,'Painterly','outline="selout",',
'''1 8 jjJj
2 7 jJjJJH
3 7 JHJHSL
4 7 HHsksks
5 8 hsSsLS
6 9 ksSk
7 9 ks''','''8 6 32121sS3
9 6 43211S23
10 7 3212123
11 7 4321232
12 7 4323234
13 8 43434
14 8 xXxXx''','''9 5 34
10 5 43
11 5 45
12 4 sk
13 4 ks
14 4 sk
15 4 Ss
16 4 sk''','''9 13 323
10 13 4234
11 14 43
12 14 Ss
13 15 sS
14 15 Ss
15 15 LSs
16 15 ss''','''15 7 pQqQqp
16 7 pqQqQq
17 7 qpq qQq
18 7 pqp Qqp
19 7 qpp  qQq
20 7 pqp  Qqp
21 7 qpp  qpq
22 7 pp   qp
23 6 xWx  xXxX
24 6 WwW  WxWx''')
# 8 gritty: ink in the shadows, brow, stubble, rolled sleeves
o+=ch(8,'Rough and inked','outline="full",',
'''1 8 HJjH
2 7 HHJjJH
3 6 KHHHKSSL
4 6 KHHkKKSKL
5 7 KHksSSLS
6 8 KkhhSh
7 9 Kk''','''8 6 5321sS2K
9 5 5321KS2234
10 6 5K2112K5
11 7 53212K5
12 7 532K34
13 8 5K344
14 7 KwXyXWK''','''9 4 45
10 4 45
11 4 23
12 4 ks
13 4 ks
14 4 Kk
15 4 sk
16 4 kk''','''9 14 25
10 14 235
11 15 12
12 14 KSk
13 15 Sk
14 15 Sk
15 15 LSk
16 15 sk''','''15 7 pqQQqK
16 7 pqKpqp
17 7 pqK Kqp
18 7 Kqp  qQp
19 6 Kqp   qQp
20 6 KqK   Kqp
21 6 pp     qp
22 6 pp     qp
23 5 WxWK   WxXX
24 5 KKKK   KKKKK''')
# 1 keeps the ink outline it had
s=head+o+'return C\n'
open('chars.lua','w').write(s)
