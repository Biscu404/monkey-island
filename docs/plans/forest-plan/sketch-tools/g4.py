exec(open('/tmp/w/grow.py').read())
RT=int(sys.argv[1]) if len(sys.argv)>1 else 3
def pale(s,X,A,size,rt):
    if size==0: stem(s,X,A,3,30,BIRCH,41,rt);place(s,crownof('Tall narrow'),X,A-52)
    if size==1: stem(s,X,A,7,46,BIRCH,31,rt);place(s,flame(FRESH,56,94,(8,12),201,1),X,A-88)
    if size==2: stem(s,X,A,16,72,BIRCH,51,rt);place(s,flame(FRESH,100,142,(12,17),211,2),X,A-132)
s=S(470,350,3);A=222
s.plants(46,5,[(60,60,110,225),(110,60,110,225),(235,30,100,225),(300,60,50,225),(400,70,0,225),(235,240,226,350)])
atlas(s,'Tall narrow',40,A);atlas(s,'Trumpet tree',105,A)
pale(s,215,A,0,RT);pale(s,285,A,1,RT);pale(s,395,A,2,RT)
s.a[236:239]=(34,44,26,255);s.a[20:236,155:157]=(34,44,26,255)
B2=322
for i in(0,1,2):
    X=34+i*156
    pale_=[(X,3,24,41),(X+34,7,32,31),(X+88,16,40,51)]
    for x,h,L,sd in pale_: stem(s,x,B2,h,L,BIRCH,sd,i+1)
out(s,'/tmp/w/s/pale-family.png',[(66,218),(246,218),(338,216)],[(72,4,'NOW IN THE GAME',26),(310-65,4,'NEW: ONE TREE THAT GROWS UP',26),
 (215,228-1,'',10),(94,242,'ROOTS 1: straight into the grass',21),(94+142,242,'ROOTS 2: a few real roots',21),(396,242,'ROOTS 3: soft folds',21)])
# others
s=S(560,240,8);A=220;s.plants(34,9)
def remap(im,a,b):
    o=im.copy()
    for p,q in zip(a,b): o[(im[...,:3]==np.array(p[:3])).all(-1),:3]=q[:3]
    return o
TW=ramp('6a5440 86694e a58662 bfa27c d4bc94')
p=src.split('"name": "Twin stem"')[1];tc=remap(cutr(R(p.split('"crowns"')[1])),FRESH,ramp('203426 2c442c 3c5634 526a3e 6c7e4a 7e8e52 8c9a58'));tt=remap(cutr(R(p.split('"trunk"')[1])),TW,BRN);f=V(p.split('"foot"')[1])
stem(s,27,A,3,34,BRN,61,RT,'line');place(s,crownof('Young round'),27,A-51)
put(s.a,tt,78-f[0],A-f[1]);place(s,tc,78,A-41)
stem(s,150,A,8,72,BRN,62,RT,'line');place(s,crownof('Sea almond'),150,A-96)
stem(s,262,A,17,70,BRN,63,RT,'line');place(s,crownof('Kapok'),262,A-118)
s.a[:,346:349]=(34,44,26,255)
stem(s,374,A,3,16,BRN,64,RT,'line');place(s,spire(26,48,71),374,A-37)
stem(s,425,A,7,34,BRN,65,RT,'line');place(s,crownof('Island pine'),425,A-76)
stem(s,503,A,16,50,BRN,66,RT,'line');place(s,spire(88,160,72),503,A-118)
out(s,'/tmp/w/s/other-families.png',[(108,214),(398,214)],[(172,4,'LEAFY: already one tree growing up,\nonly the roots and the twin stem\'s colours change',22),(454,4,'PINE: small and big are new',22)])
