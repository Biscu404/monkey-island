from PIL import Image,ImageFilter
import numpy as np
P='/home/user/monkey-island/art/ground/'
nz=np.array(Image.open('noise.png')).astype(float)/255-.5
def blur(a,r):
    k=np.ones(2*r+1)/(2*r+1)
    for _ in(0,1):
        for ax in(0,1): a=np.apply_along_axis(lambda v:np.convolve(v,k,'same'),ax,a)
    return a
for n,f in enumerate(['bare_earth_1','bare_earth_2','dark_grass_1','dark_grass_2','dry_grass_patch_1','dry_grass_patch_2','sand_ripples']):
    a=np.array(Image.open(P+f+'.png').convert('RGBA')).astype(float);m=(a[...,3]>0)*1.;top=a[...,3].max();h,w=m.shape
    e=blur(m,3)+nz[40*n:40*n+h,:w,2]*.55
    full=(e>.62)&(blur(m,3)>.35);half=(e>.34)&(blur(m,3)>.12)
    for A in(full,half): A[0]=A[-1]=False;A[:,0]=A[:,-1]=False
    mean=a[m>0][:,:3].mean(0);rgb=np.where(m[...,None]>0,a[...,:3],mean)
    out=np.dstack([rgb,np.where(full,top,np.where(half,top*.45,0))]);out[~half]=0
    Image.fromarray(out.round().astype('uint8')).save(f'clean/{f}.png')
# cloud shadow at whole art pixels
s=np.array(Image.open(P+'dark_grass_1.png').convert('RGBA').getchannel('A').resize((384,240),2)).astype(float);s/=s.max()
s=np.pad(s,16);s=blur(s,14);hh,ww=s.shape;q=np.array(Image.fromarray((nz[:260,:210,0]*255).astype('float32')).resize((ww,hh),2))/255
e=s+q*.35;o=np.zeros((hh,ww,4),'uint8');o[...,:3]=255;o[...,3]=np.where((e>.6)&(s>.3),255,np.where((e>.32)&(s>.1),115,0));o[o[...,3]==0]=0
Image.fromarray(o).save('clean/cloud_shadow.png')
o=Image.new('RGB',(1500,900),(143,152,146));x=y=0
import glob
for f in sorted(glob.glob('clean/*.png')):
    i=Image.open(f);k=2 if 'cloud' in f else 3;i=i.resize((i.width*k,i.height*k),0)
    if 'cloud' in f: i.putalpha(i.getchannel('A').point(lambda v:int(v*.16)));i=Image.merge('RGBA',[Image.new('L',i.size,0)]*3+[i.getchannel('A')])
    if x+i.width>1500:x=0;y+=200
    if 'cloud' in f:x=500;y=380
    o.paste(i,(x,y),i);x+=i.width+10
    if 'cloud' in f:x=0;y=0;o.paste((143,152,146),(0,0,0,0))
o.save('p.png')
