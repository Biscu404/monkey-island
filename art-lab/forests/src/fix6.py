p='src/scene_broken.py';s=open(p).read()
s=s.replace("if h>.92 and not inscar(X,Y,4)","if h>.92")
s=s.replace("if q<.2: b('burnt_stump_2'","if q<.2 or (SCAR[0]-20<x<SCAR[0]+390 and 0<y-SCAR[1]<115): b('burnt_stump_2'")
s=s.replace("def heat(x,y):","""def fresh(i):
    \"\"\"The game's plane parts are overgrown. This one just crashed: vines become soot, or nothing at the edge.\"\"\"
    a=np.array(i).astype(int); g=(a[...,3]>0)&(a[...,1]>a[...,0]+8)&(a[...,1]>a[...,2]+8); e=np.pad(a[...,3]>0,1)
    for _ in range(3): edge=g&(a[...,3]>0)&~(e[:-2,1:-1]&e[2:,1:-1]&e[1:-1,:-2]&e[1:-1,2:]); a[edge,3]=0; e=np.pad(a[...,3]>0,1)
    a[g&(a[...,3]>0),:3]=(0x4d,0x37,0x2e); return Image.fromarray(a.astype('uint8'))
def heat(x,y):""",1).replace('\\"','"')
for k in('body','tail','cockpit'): s=s.replace(f"im(G+'wreck/A_island_hopper/{k}.png')",f"fresh(im(G+'wreck/A_island_hopper/{k}.png'))")
open(p,'w').write(s)
