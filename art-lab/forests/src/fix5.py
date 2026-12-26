p='src/core.py';s=open(p).read()
s=s.replace("class Scene:","""def comp(base,i,x,y):      # paste only where the picture is
    x,y=round(x),round(y); a,b=max(0,-x),max(0,-y); c,d=min(i.width,base.width-x),min(i.height,base.height-y)
    if c>a and d>b: base.alpha_composite(i,(x+a,y+b),(a,b,c,d))
class Scene:""",1)
s=s.replace("""i=s.sprites[k]; g.alpha_composite(Image.new('RGBA',(W,H)),(0,0)) if 0 else None
            lay=Image.new('RGBA',(W,H)); lay.paste(i,(round(x-i.width/2),round(y-i.height/2))); g=Image.alpha_composite(g,lay)""","i=s.sprites[k]; comp(g,i,x-i.width/2,y-i.height/2)")
a=s.index("            c=TREES[n]['crowns'][l]; m=Image.new('L'");b=s.index("        out=Image.fromarray(np.clip(a*shade")
s=s[:a]+"""            m=np.array(TREES[n]['crowns'][l])[...,3]>127; h,w=m.shape; X,Y=round(x-w/2+7),round(y-h/2-11); x0,y0,x1,y1=max(0,X),max(0,Y),min(W,X+w),min(H,Y+h)
            if x1>x0 and y1>y0: shade[y0:y1,x0:x1]*=np.where(m[y0-Y:y1-Y,x0-X:x1-X],.76,1)
"""+s[b:]
s=s.replace("lay=Image.new('RGBA',(W,H)); lay.paste(SUN,(x-70,y-52-9)); out=Image.alpha_composite(out,lay)","comp(out,SUN,x-70,y-61)")
s=s.replace("lay=Image.new('RGBA',(W,H+P)); lay.paste(c,(round(x-c.width/2),round(cy-c.height/2)+P)); can=Image.alpha_composite(can,lay)","comp(can,c,x-c.width/2,round(cy-c.height/2)+P)")
s=s.replace("        T=[]\n        for n,x,y,l in s.trees:","        T=[]; ground=np.array(out.convert('RGB'))\n        for n,x,y,l in s.trees:").replace("np.array(out.convert('RGB'))[min(","ground[min(")
s=s.replace("b.getvalue()","b.getvalue()").replace("optimize=True","compress_level=9")
open(p,'w').write(s)
p='src/scene_broken.py';s=open(p).read()
s=s.replace("r=62+62*","r=84+44*").replace("ax,bx=SCAR[0]+40","ax,bx=SCAR[0]+10")
s=s.replace("['Sea almond','Sea almond','Island pine']","['Sea almond']*6+['Island pine']").replace("['Twin stem','Young round','Tall narrow']","['Twin stem','Young round','Young round']")
s=s.replace("    if burnt:\n        # ground","""    H_={}
    for n,x,y,kind in T:                 # a crown over the fire dies too, even when its foot is outside
        h=max(heat(x,y),heat(x,y-TREES[n]['up'])-.3) if burnt else -1
        if burnt and shut(x,y,n,CR) and h>.1: h=max(h,1.1)
        H_[x,y]=h
    if burnt:
        # ground""")
s=s.replace("if h>1.0 and not inscar","if h>.92 and not inscar").replace("        for lay in ('_rim','_ash'):","""        for n,x,y,kind in T:              # every burnt tree stands in its own ash
            if H_[x,y]>=1 and not inscar(x,y,14): spots.append((3 if kind!='b' else 2,x,y-2))
        for lay in ('_rim','_ash'):""")
s=s.replace("h=heat(x,y) if burnt else -1; l=look","h=H_[x,y]; l=look").replace("        if burnt and shut(x,y,n,CR) and h>-.75: h=max(h,1.1)\n","")
s=s.replace("CR=[(585,440,330,95)]","CR=[(610,435,300,80)]")
open(p,'w').write(s)
