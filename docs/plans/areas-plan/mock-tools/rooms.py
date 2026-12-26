import json,os,subprocess,copy
from concurrent.futures import ThreadPoolExecutor
exec(open('/tmp/w/mocks.py').read().split('def run(n)')[0])
P0=M['pines'][1]
def v(**k):
    a=copy.deepcopy(P0); a.update(k); return a
R_={
'thick':v(ground="4c6449",trees={"giant_tree":0,"medium_tree":.95,"small_tree":.03,"fallen_tree":.05},
  mix=dict(grass=["needle"],low=["fern_1","fern_2","leaf_litter_1","fern_1"],dry=0,bare=.1),ggrid=420.0,under="dark_grass"),
'clear':v(ground="6c8558",trees={"giant_tree":0,"medium_tree":.05,"small_tree":0,"fallen_tree":.05},tall=1,tallgrid=300.0,under="",
  mix=dict(grass=["needle"],low=["flowers_white","grass_low_1","grass_low_2","flowers_white","grass_low_1"],dry=0,bare=0)),
'fallen':v(trees={"giant_tree":0,"medium_tree":.07,"small_tree":0,"fallen_tree":1},ggrid=360.0,under="bare_earth",
  mix=dict(grass=["f"],low=["leaf_litter_1","leaf_litter_2","fern_1"],dry=0,bare=.7),
  groups={"f":dict(large="root_tangle",mids=["root_tangle","fern_1"],smalls=["leaf_litter_1","leaf_litter_2"]*4)}),
'rocky':v(trees={"giant_tree":0,"medium_tree":.2,"small_tree":0,"fallen_tree":.03},ggrid=330.0,under="",
  mix=dict(grass=["k"],low=["pebbles","pebbles","fern_1","leaf_litter_1"],dry=0,bare=.3),
  groups={"k":dict(large="rock_group_1",mids=["rock_group_2","rock_group_1"],smalls=["pebbles"]*6+["fern_1"])}),
}
def go(n):
    e=dict(os.environ,MOCK=json.dumps(R_[n])); subprocess.run(['/tmp/w/shoot.sh',f'/tmp/w/r/{n}_','a:12400,13400;b:12300,12900'],env=e)
with ThreadPoolExecutor(4) as ex: list(ex.map(go,R_))
from PIL import Image
o=Image.new('RGB',(1290,1460))
for i,n in enumerate(R_):
    for j,s in enumerate('ab'):
        o.paste(Image.open(f'/tmp/w/r/{n}_{s}.png').convert('RGB').resize((640,360)),(j*650,i*365))
o.save('/tmp/w/rooms.png')
