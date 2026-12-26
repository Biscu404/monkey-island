import re,ast
from shapely.geometry import Polygon,Point,LineString
from shapely.ops import unary_union
s=open('/home/user/monkey-island/scripts/map_data.gd').read()
def arr(name):
    i=s.index('static var '+name+' ')
    j=s.find('\nstatic var',i+10); k=s.find('\nconst',i+10); 
    e=min(x for x in (j,k,len(s)) if x>0)
    return [[float(v) for v in m.split(',')] for m in re.findall(r'PackedFloat32Array\(\[([^\]]*)\]\)',s[i:e])]
def polys(n): return [Polygon(list(zip(a[::2],a[1::2]))).buffer(0) for a in arr(n)]
SC=3.984802
B=[4055, 9671, 4315, 9571, 5418, 8929, 6862, 8468, 7864, 8127, 8265, 8127, 9468, 8468, 11072, 8729,12476, 8829, 12616, 8929, 12536, 9431, 12616, 9832, 12977, 10834, 13117, 12438, 13238, 13641, 13378, 14844, 13518, 16047]
bl=list(zip(B[::2],B[1::2]))
sector=Polygon([(-3000,bl[0][1])]+bl+[(bl[-1][0],18000),(-3000,18000)])
