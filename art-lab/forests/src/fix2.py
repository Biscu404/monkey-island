p='src/core.py';s=open(p).read()
a=s.index("        n=noise(W,H,70,seed)");b=s.index("        g=np.array(Image.open(G+\"art/grain.png\")")
s=s[:a]+s[b:]
s=s.replace("    def spr(s,k,i=None):","""    def patches(s,n,mul,area=lambda x,y:True):      # the game's soft grass patches, in this area's own ground colour
        for j in range(n):
            x,y=s.rnd.randint(0,s.W),s.rnd.randint(0,s.H)
            if not area(x,y): continue
            k='dark_grass_%d'%(1+j%2); q='gp%d%s'%(1+j%2,mul)
            if q not in s.sprites:
                a=np.array(art(k)); m=a[...,3]>0; l=a[...,:3].mean(-1); l=l/l[m].mean(); a[...,:3]=np.clip(s.ground*np.array(mul)*l[...,None],0,255); s.sprites[q]=Image.fromarray(a)
            s.flat(q,x,y)
    def spr(s,k,i=None):""",1)
open(p,'w').write(s)
p='src/scene_pines.py';s=open(p).read()
s=s.replace("    # ---- giants:","""    # open windows: no crown may hang over these spots, so the floor is seen (x, y, half width, half height)
    WIN=[(608,262,112,50),(205,335,70,34),(395,425,46,26),(800,385,48,28),(425,150,44,28),(880,170,36,28)]
    def shut(x,y,up,cw,ch): return any(((x-a)/(rx+cw*.42))**2+((y-up-b)/(ry+ch*.42))**2<1 for a,b,rx,ry in WIN)
    s.patches(26,(.92,.94,.95)); s.patches(12,(1.06,1.05,1.0),lambda x,y:y>edge(x)-20)
    # ---- giants:""")
s=s.replace("big=[(300,505),(450,470),(470,290),(735,300),(690,455),(120,430),(270,300),(880,400),(560,150),(700,140),(345,190)]","big=[(735,270),(482,262),(120,345),(300,330)]")
s=s.replace("s.near(x,y,big)<98 or","s.near(x,y,big)<106 or shut(x,y,118,88,160) or")
s=s.replace("s.near(x,y,med)<58 or","s.near(x,y,med)<60 or shut(x,y,76,48,108) or")
s=s.replace("s.near(x,y,small)<30 or","s.near(x,y,small)<30 or shut(x,y,37,26,48) or")
s=s.replace("dist_line(x,y,PATH)<40 or r.random()<.62","dist_line(x,y+59,PATH)<30 or shut(x,y,59,88,160) or r.random()<.5")
s=s.replace("    for m in med: k=r.choice([1,2]);","""    for i,(ax,ay) in enumerate(big):       # neighbours' needles run together
        for bx,by in big[i+1:]:
            if math.hypot(ax-bx,ay-by)<150: k=r.choice([0,1,3]); s.flat(beds[k],(ax+bx)/2+r.randint(-9,9),(ay+by)/2+r.randint(-5,9),n(beds[k]))
    for m in med:
        if edge(m[0])-m[1]<45 and r.random()<.6: continue
        k=r.choice([1,2]);""")
s=s.replace("[(395,300,44,24,0),(205,470,50,22,-.2),(590,430,52,22,.15),(800,480,50,20,-.1),(110,190,48,26,0),(420,110,46,22,.1),(800,130,40,22,.3)]",
 "[(420,428,42,20,.1),(790,372,46,22,0),(405,145,40,20,0),(505,232,30,14,0),(880,160,34,20,.2),(600,470,46,18,.1),(95,200,40,20,0),(250,480,40,16,0)]")
s=s.replace("770+r.gauss(0,45),690+r.gauss(0,16)","640+r.gauss(0,50),682+r.gauss(0,15)").replace("s.start=(432,655)","s.start=(434,642)")
open(p,'w').write(s)
