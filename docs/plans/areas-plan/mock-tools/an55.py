import glob,re,numpy as np
from PIL import Image
K='broken pines gold berry old pale lake boulder palm sands crab'.split()
def feats(p,mode):
    a=np.asarray(Image.open(p).convert('RGB').resize((427,240),Image.BILINEAR)).astype('f4')/255
    H,W,_=a.shape; a=a[int(H*.12):int(H*.8)]   # leave out the bars of the screen
    if mode=='night': a=a*.3
    g=a@np.array([.3,.59,.11],'f4')
    if mode=='colour':
        q=(a*5.999).astype(int); h=np.bincount((q[...,0]*36+q[...,1]*6+q[...,2]).ravel(),minlength=216)
        return np.sqrt(h/h.sum())
    h=np.histogram(g,32,(0,1))[0]; f=[np.sqrt(h/h.sum())]
    # texture: brightness steps at 3 sizes
    for s in (1,3,8):
        e=np.abs(g[:,s:]-g[:,:-s]); hh=np.histogram(e,12,(0,.4))[0]; f.append(np.sqrt(hh/hh.sum()))
    return np.concatenate(f)
def load(pre):
    out=[]
    for p in sorted(glob.glob('/tmp/w/t/*.png')):
        m=re.search(pre+r'_('+'|'.join(K)+r')(\d)\.png',p)
        if m: out.append((K.index(m[1]),p))
    return out
for pre in ('now\\d','new_[a-z]+'):
    L=load(pre); y=np.array([a for a,_ in L]); print(pre,len(L),np.bincount(y,minlength=11))
    for mode in('colour','grey'):
        X=np.array([feats(p,mode) for _,p in L]); D=((X[:,None]-X[None])**2).sum(-1); np.fill_diagonal(D,9)
        # mean distance to each area's other pictures
        S=np.stack([[D[i][(y==k)&(np.arange(len(y))!=i)].mean() for k in range(11)] for i in range(len(y))])
        g=S.argmin(1); ok=g==y
        print(' ',mode,f'{ok.sum()}/{len(y)}',{K[k]:int(ok[y==k].sum()) for k in range(11)})
        print('   mix-ups',[f'{K[a]}->{K[b]}' for a,b in zip(y,g) if a!=b])
def pat(p):
    a=np.asarray(Image.open(p).convert('L').resize((427,240),Image.BILINEAR)).astype('f4'); a=a[28:192]; a=(a-a.mean())/a.std()
    f=[]
    h=np.histogram(a,32,(-3,3))[0]; f.append(np.sqrt(h/h.sum()))
    for s in (1,2,4,8,16):
        for e in (np.abs(a[:,s:]-a[:,:-s]),np.abs(a[s:]-a[:-s])): hh=np.histogram(e,12,(0,4))[0]; f.append(np.sqrt(hh/hh.sum()))
    return np.concatenate(f)
print('--- pattern only (grey, same brightness and contrast)')
for pre in ('now\\d','new_[a-z]+'):
    L=load(pre); y=np.array([a for a,_ in L]); X=np.array([pat(p) for _,p in L]); D=((X[:,None]-X[None])**2).sum(-1)
    S=np.stack([[D[i][(y==k)&(np.arange(len(y))!=i)].mean() for k in range(11)] for i in range(len(y))]); g=S.argmin(1)
    print(pre,(g==y).sum(),[f'{K[a]}->{K[b]}' for a,b in zip(y,g) if a!=b])
    X=np.array([feats(p,'colour') for _,p in L]); D=((X[:,None]-X[None])**2).sum(-1)
    M=np.array([[D[np.ix_(y==a,y==b)].mean() for b in range(11)] for a in range(11)])
    pr=sorted((M[a,b],K[a],K[b]) for a in range(11) for b in range(a)); print(' closest pairs',[(round(float(v),2),a,b) for v,a,b in pr[:6]],'within',round(float(np.mean([M[a,a]*5/4 for a in range(11)])),2),'between',round(float(np.mean([v for v,_,_ in pr])),2))
from PIL import ImageDraw
sh=Image.new('RGB',(5*320*2+20,11*180))
for c,pre in enumerate(('now\\d','new_[a-z]+')):
    cnt={}
    for k,p in load(pre):
        j=int(p[-5]); im=Image.open(p).convert('RGB').resize((320,180)); sh.paste(im,(c*1620+j*320,k*180))
d=ImageDraw.Draw(sh)
for k in range(11): d.text((5,k*180+5),K[k],fill='white')
sh.save('/tmp/w/sheet55.png')
