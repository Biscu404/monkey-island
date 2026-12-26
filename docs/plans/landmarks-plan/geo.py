import re
from PIL import Image, ImageDraw
import numpy as np
SRC=open('/home/user/monkey-island/scripts/map_data.gd').read()
def polys(name):
    m=re.search(r'(?:static var|const) '+name+r'\s*:?=\s*(.*?)(?=\n(?:static var|const|#|\n)|\Z)',SRC,re.S)
    return [[float(v) for v in re.findall(r'-?\d+\.?\d*',b)] for b in re.findall(r'PackedFloat32Array\(\[(.*?)\]\)',m.group(1),re.S)]
def one(name):
    m=re.search(r'static var '+name+r' := PackedFloat32Array\(\[(.*?)\]\)',SRC,re.S)
    return [float(v) for v in re.findall(r'-?\d+\.?\d*',m.group(1))]
def pts(p): return list(zip(p[::2],p[1::2]))
T=open('/home/user/monkey-island/scripts/tune.gd').read()
S=3.984802
border=pts([float(x) for x in re.findall(r'-?\d+',re.search(r'SECTOR_BORDER := \[(.*?)\]',T,re.S).group(1))])
area=[(-3000,border[0][1])]+border+[(border[-1][0],18000),(-3000,18000)]
starts={'1 Crash Beach':(12270,14828),'2 South Beach':(8400,14850),'3 Hook Bay':(5000,14030),'4 West Bay':(4430,10860),'5 Lakeside':(10300,10000),'6 Berry Meadow':(7600,10800),'7 South Meadows':(11000,12200)}
if __name__=='__main__':
    print(re.findall(r'^(?:static var|const) (\w+)',SRC,re.M)); print(border)
    for n in re.findall(r'^static var (\w+)',SRC,re.M): print(n,len(polys(n)))
