# signed distance to the coast (world units, + = sea) around sector 1, and beach width
from geo import *
import numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage as ni
CELL=32.0
X0,Y0,X1,Y1=-1200*SC,7000*SC,14500*SC,17000*SC
W,H=int((X1-X0)/CELL),int((Y1-Y0)/CELL)
def mask(ps,ss=2):
    im=Image.new('L',(W*ss,H*ss),0);d=ImageDraw.Draw(im)
    for p in ps:
        for g in getattr(p,'geoms',[p]):
            d.polygon([((x*SC-X0)/CELL*ss,(y*SC-Y0)/CELL*ss) for x,y in g.exterior.coords],fill=255)
    return np.array(im)>127
S=4
land=mask(polys('LAND')+polys('ISLETS'),S); grass=mask(polys('GRASS')+polys('MEADOW')+polys('FORESTS'),S)
sd=(ni.distance_transform_edt(~land)-ni.distance_transform_edt(land))*CELL/S
sd=sd[S//2::S,S//2::S]
bw=(ni.distance_transform_edt(~grass)*CELL/S)[S//2::S,S//2::S]
np.savez('field.npz',sd=sd.astype('f4'),bw=bw.astype('f4'),x0=X0,y0=Y0,cell=CELL)
print(W,H,sd.min(),sd.max(), W*H*2/1e6,'MB')
