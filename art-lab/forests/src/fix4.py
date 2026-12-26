p='src/core.py';s=open(p).read()
s=s.replace("s.plants.append([k,round(x),round(y),int(s.rnd.random()<.5),int(new)])","""
        soft=re.match(r'(fern|bush|big_leaf|ground_leaf|grass|leaf_litter|bracken|fan_|seedling|pinepink|pine_cones|tall_grass|burnt_grass|burnt_bush)',k)   # only soft plants may be mirrored: the light stays upper left
        s.plants.append([k,round(x),round(y),int(bool(soft) and s.rnd.random()<.5),int(new)])""")
s=s.replace("FALLEN=[]","""def brown(i):       # leaves killed by the heat: same crown, dead-leaf colours
    a=np.array(i); m=a[...,3]>0; l=a[...,:3]@np.array([.3,.59,.11]); q=np.quantile(l[m],[.12,.34,.62,.88])
    a[m,:3]=np.array([(0x42,0x30,0x26),(0x5a,0x40,0x2a),(0x75,0x54,0x33),(0x8e,0x69,0x3e),(0xa6,0x80,0x4c)])[np.digitize(l[m],q)]
    return Image.fromarray(a)
for n in list(TREES): TREES['Scorched '+n]=dict(TREES[n],crowns=[brown(c) for c in TREES[n]['crowns']])
FALLEN=[]""",1)
open(p,'w').write(s)
p='src/page.html';s=open(p,encoding='utf8').read()
s=s.replace("""c=mk(i.width,i.height),q=c.getContext('2d');
    if(p[3])""","""c=mk(i.width,i.height),q=c.getContext('2d');
    if(/^wreck/.test(p[0])){const w=i.width*2/3,h=i.height*2/3;return{c:i,x:Math.round((p[1]-w/2)*3)/3,y:Math.round((p[2]-h)*3)/3,s:p[2],w,h,n:p[4]}}   // plane parts use the finer pixels, 2 on the screen
    if(p[3])""")
s=s.replace("if(!/^(snag|torn)/","if(!/^(snag|torn|charred|snapped)/").replace("tall:/^snag/.test(p[0])","w:i.width,h:i.height,tall:({snag_1:8,snag_2:6,charred_tree_big_1:22,charred_tree_big_b:22,charred_tree_big_c:22,charred_tree_medium_1:12,charred_tree_medium_2:12,charred_tree_small_1:6,charred_tree_small_2:6})[p[0]]||0")
s=s.replace("p.x+p.c.width<cx","p.x+p.w<cx").replace("p.y+p.c.height<cy","p.y+p.h<cy").replace("g.drawImage(p.c,p.x,p.y);\n    else","g.drawImage(p.c,p.x,p.y,p.w,p.h);\n    else")
s=s.replace("Math.abs(me.x-p.x-p.c.width/2)<9)g.globalAlpha=.45;g.drawImage(p.c,p.x,p.y)","Math.abs(me.x-p.x-p.w/2)<p.tall)g.globalAlpha=.45;g.drawImage(p.c,p.x,p.y,p.w,p.h)")
s=s.replace("""<button id="br">""","""<button id="bb">B · Before the fire</button><button id="br">""")
s=s.replace("br=document.getElementById('br'),","br=document.getElementById('br'),bb=document.getElementById('bb'),")
s=s.replace("bp.onclick=","let cur=0;function burn(){const n=D.forests[cur].twin;if(n!==undefined)go(n,true)}bb.onclick=()=>{burn();bb.blur()};\nbp.onclick=").replace("if(!e.repeat){","if(!e.repeat){if(e.code==='KeyB')burn();")
s=s.replace("async function go(n){F=await prep(D.forests[n]);[me.x,me.y]=F.d.start;reveal=0;","""const ready=[];async function go(n,stay){const d=D.forests[n];F=ready[n]||(ready[n]=await prep(d));cur=n;
  if(!stay){[me.x,me.y]=d.start;reveal=0}else for(let r=0;blocked(me.x,me.y)&&r<80;r+=3)for(let a=0;a<6.3;a+=.4)if(!blocked(me.x+Math.cos(a)*r,me.y+Math.sin(a)*r)){me.x+=Math.cos(a)*r;me.y+=Math.sin(a)*r;break}
  bp.hidden=!d.old.length;bb.hidden=d.twin===undefined;bb.textContent='B · '+(d.before?'Before the fire':'After the crash');""")
s=s.replace("b.setAttribute('aria-pressed',i===n)","b.setAttribute('aria-pressed',b.textContent===D.forests[n].name)").replace("D.forests.forEach((f,i)=>{","D.forests.forEach((f,i)=>{if(f.before)return;").replace("(b,i)=>b.set","b=>b.set")
s=s.replace("#bar button:focus","#bar button[hidden]{display:none}\n#bar button:focus")
open(p,'w',encoding='utf8').write(s)
p='src/build.py';s=open(p).read()
a=s.index("for mod,name in FORESTS");b=s.index("open(R+'page")
s=s[:a]+"""def add(s,name,**k):
    d=s.build(); d.update(name=name,start=s.start,**k); D['forests'].append(d); print(name,len(s.trees),'trees',len(s.plants),'plants')
import scene_pines,scene_broken
add(scene_pines.make(),'The Pines')
add(scene_broken.make(True),'Broken Wood',twin=2)
add(scene_broken.make(False),'Broken Wood',twin=1,before=True)
"""+s[b:]
open(p,'w').write(s)
