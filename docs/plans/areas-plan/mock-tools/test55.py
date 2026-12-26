import sys,os,json,subprocess,shutil
sys.path.insert(0,'/tmp/w/py'); sys.path.insert(0,'/tmp/w')
from regions import *
from scipy import ndimage as N
from concurrent.futures import ThreadPoolExecutor
src=open('/tmp/w/mocks.py').read().split('def run(n)')[0]; exec(src)
M['lake']=("",dict(ground="6f9a5c",fam=dict(big=[0],medium=[0],small=[1]),trees={"giant_tree":.03,"medium_tree":.05,"small_tree":.02,"fallen_tree":.02},tall=0,under="dark_grass",ggrid=420.0,clump=0.0,mix=dict(grass=["lk"],low=["ground_leaf_1","ground_leaf_2","fern_1","flowers_violet"],dry=0,bare=0),groups={"lk":dict(large="big_leaf_1",mids=["big_leaf_2","fern_2"],smalls=["flowers_violet","ground_leaf_1","fern_1","flowers_violet","ground_leaf_2"])}))
K=dict(zip(names,['broken','pines','gold','berry','old','pale','lake','boulder','palm','sands','crab']))
idx=classify(.05); rng=np.random.default_rng(11); pts_={}
gr=grid(.05); im=Image.new('L',gr.T.shape,0); d=ImageDraw.Draw(im); f=lambda p:[((x-X0)*.05,(y-Y0)*.05) for x,y in p]
for p in polys('GRASS')+polys('MEADOW')+polys('FORESTS'): d.polygon(f(pts(p)),fill=1)
green=np.array(im)>0
for i,n in enumerate(names):
    m=N.binary_erosion(idx==i,iterations=8); m&=(~green if K[n] in('palm','sands','crab') else green)
    m=N.binary_erosion(m,iterations=5) if N.binary_erosion(m,iterations=5).sum()>50 else m
    ys,xs=np.nonzero(m); out=[]
    while len(out)<5:
        j=rng.integers(len(xs)); q=(int(xs[j]/.05+X0),int(ys[j]/.05+Y0))
        if all(math.dist(q,o)>250 for o in out) or rng.random()<.02: out.append(q)
    pts_[n]=out
json.dump(pts_,open('/tmp/w/pts.json','w'))
os.makedirs('/tmp/w/t',exist_ok=True)
def go(a):
    pre,mock,sp=a; e=dict(os.environ); e.pop('MOCK',None)
    if mock: e['MOCK']=json.dumps(mock)
    subprocess.run(['/tmp/w/shoot.sh',pre,sp],env=e)
jobs=[]
for n in names:
    sp=';'.join(f'{K[n]}{j}:{x},{y}' for j,(x,y) in enumerate(pts_[n])); jobs.append(('/tmp/w/t/new_'+K[n]+'_',M[K[n]][1],sp))
al=[f'{K[n]}{j}:{x},{y}' for n in names for j,(x,y) in enumerate(pts_[n])]
for c in range(3): jobs.append((f'/tmp/w/t/now{c}_',None,';'.join(al[c::3])))
with ThreadPoolExecutor(4) as ex: list(ex.map(go,jobs))
