p='src/scene_pines.py';s=open(p).read()
s=s.replace("[(255,585,75,16,.12),(560,560,70,15,-.05),(880,560,70,15,.05),(60,600,40,14,0)]","[(255,585,62,24,.12),(560,558,58,22,-.05),(880,556,60,22,.05),(60,600,38,20,0)]")
s=s.replace("[('bracken_1',4),('bracken_4',3),('bracken_2',6),('bracken_3',6)],12","[('bracken_1',6),('bracken_4',5),('bracken_2',9),('bracken_3',7)],10")
s=s.replace("group(ROCK[0]+4,ROCK[1]+30,58,10,[('bracken_2',4),('bracken_3',5)],11)","group(ROCK[0]+22,ROCK[1]+36,40,17,[('bracken_1',3),('bracken_4',2),('bracken_2',5),('bracken_3',4)],10)")
s=s.replace("group(690,275,34,18,[('bracken_1',2),('bracken_2',3),('bracken_3',3)])","group(692,284,36,22,[('bracken_1',3),('bracken_4',2),('bracken_2',4),('bracken_3',4)],10)")
s=s.replace("group(560,300,60,9,[('bracken_4',2),('bracken_2',3),('bracken_3',3)])","group(545,306,34,14,[('bracken_1',2),('bracken_4',2),('bracken_2',3),('bracken_3',3)],10)")
s=s.replace("    # outside: the game's","""    # seedlings come up where the light reaches the floor, low grass on the green between the needle beds
    for wx,wy,rx,ry in WIN[1:]:
        for _ in range(5):
            x,y=wx+r.uniform(-1,1)*rx,wy+r.uniform(-1,1)*ry
            if ok(x,y,15): k='seedling_%d'%r.choice([1,2]); s.plant(k,x,y,n(k)); used.append((x,y))
    for _ in range(500):
        x,y=r.randint(8,992),r.randint(120,560)
        if noise_at(x,y)>.6 and s.near(x,y,big+med)>42 and ok(x,y,15,12): s.plant(r.choice(['grass_low_3','grass_low_3','grass_low_1']),x,y,new=False); used.append((x,y))
    # outside: the game's""")
open(p,'w').write(s)
