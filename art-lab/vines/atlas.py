import sys,json,re; sys.path.insert(0,'/tmp/v'); sys.argv=['x','x']
import vines as V
from PIL import Image
P=[[ [int(float(n)) for n in r.split(',')] for r in re.findall(r'Rect2\(([^)]*)\)',m)] for m in re.findall(r'"poses": \[(.*?)\],\n',V.SRC)]
C=[[ [int(float(n)) for n in r.split(',')] for r in re.findall(r'Rect2\(([^)]*)\)',m)] for m in re.findall(r'"cuts": \[(.*?)\], "stump"',V.SRC)]
S=V.rects('stump'); PF=re.findall(r'"pose_foot": Vector2\((\d+), (\d+)\)',V.SRC)
CR=[[ [int(float(n)) for n in r.split(',')] for r in re.findall(r'Rect2\(([^)]*)\)',m)][:3] for m in re.findall(r'"crowns": (.*)',V.SRC)]
names=[h[0] for h in V.heads]; items=[]; meta={'trees':{},'decor':{}}
def add(im): items.append(im); return len(items)-1
for n in V.USE:
    i=names.index(n);T=V.TREES[n]
    meta['trees'][n]=dict(up=T['up'],foot=[T['fx'],T['fy']],pf=[int(x) for x in PF[i]],big=T['half']>10,trunk=add(V.crop(T['t'])),stump=add(V.crop(S[i])),
        cuts=[add(V.crop(r)) for r in C[i]],crown=[add(V.crop(r)) for r in CR[i]],poses=[add(V.crop(r)) for r in P[i]],vine={st:add(Image.open(f'/tmp/v/out/{st}_{n.lower().replace(" ","_")}.png')) for st in V.STYLES})
for d in 'plants/fern_1 plants/fern_2 plants/grass_low_1 plants/grass_low_2 plants/grass_low_3 plants/ground_leaf_1 wood/leaf_litter_1 wood/leaf_litter_2 plants/big_leaf_1'.split(): meta['decor'][d]=add(Image.open('art/'+d+'.png').convert('RGBA'))
W=2880; order=sorted(range(len(items)),key=lambda i:-items[i].height); x=y=h=0; R=[None]*len(items)
for i in order:
    w,hh=items[i].size
    if x+w>W: x=0;y+=h+1;h=0
    R[i]=[x,y,w,hh];x+=w+1;h=max(h,hh)
A=Image.new('RGBA',(W,y+h))
for i,im in enumerate(items): A.paste(im,tuple(R[i][:2]))
A.save('/tmp/v/page/atlas.png',optimize=True); meta['r']=R; json.dump(meta,open('/tmp/v/page/meta.json','w'),separators=(',',':')); print(A.size)
