import json,subprocess,sys,os
from concurrent.futures import ThreadPoolExecutor
P=["pebbles"]
T0={"giant_tree":0,"medium_tree":0,"small_tree":0,"fallen_tree":0}
M={
'pines':("12400,13400",dict(under="bare_earth",ggrid=640.0,clump=-0.05,ground="5d7556",fam=dict(big=[0],medium=[1],small=[2]),trees={"giant_tree":0,"medium_tree":.5,"small_tree":.05,"fallen_tree":.12},tall=0,
   mix=dict(grass=["needle"],low=["leaf_litter_1","leaf_litter_2","leaf_litter_1","fern_1","ground_leaf_1","pebbles"],dry=0,bare=.45),
   groups={"needle":dict(large="fern_1",mids=["fern_2","root_tangle"],smalls=["leaf_litter_1","leaf_litter_2","ground_leaf_1","leaf_litter_1","pebbles"])})),
'gold':("10900,12500",dict(under="",clump=-0.1,tallshade=False,ground="a39a55",fam=dict(big=[0],medium=[0],small=[1]),trees={"giant_tree":0,"medium_tree":.012,"small_tree":0,"fallen_tree":.05},tall=1,tallgrid=235.0,
   mix=dict(grass=["dryg"],low=["grass_low_4"]*7+["pebbles"],dry=.85,bare=.1),
   groups={"dryg":dict(large="tall_grass_edge_1",mids=["tall_grass_edge_1","tall_grass_edge_1"],smalls=["grass_low_4"]*6)})),
'berry':("8600,10900",dict(under="dark_grass",ggrid=560.0,clump=0.0,ground="86a850",fam=dict(big=[0],medium=[0],small=[1]),trees={"giant_tree":0,"medium_tree":0,"small_tree":.05,"fallen_tree":0},tall=0,
   mix=dict(grass=["rb"],low=["flowers_white","flowers_yellow","flowers_violet","flowers_white","flowers_yellow","flowers_violet","grass_low_1","grass_low_2"],dry=0,bare=0),
   groups={"rb":dict(large="bush_large_1",mids=["bush_large_2","bush_large_1"],smalls=["flowers_white","flowers_yellow","flowers_violet"]*3)})),
'old':("7250,12500",dict(ground="4c6640",fam=dict(big=[0,1],medium=[0],small=[1]),
   mix=dict(grass=["grove","logs"],low=["fern_1","fern_2","ground_leaf_2"],dry=0,bare=0))),
'pale':("8300,9100",dict(under="dark_grass",ggrid=700.0,clump=-0.05,ground="97a765",fam=dict(big=[0],medium=[2],small=[2,2,0]),trees={"giant_tree":0,"medium_tree":.42,"small_tree":.35,"fallen_tree":.05},tall=0,
   mix=dict(grass=["pl"],low=["flowers_white","flowers_white","flowers_white","grass_low_2","grass_low_1","leaf_litter_1"],dry=.15,bare=0),
   groups={"pl":dict(large="fern_2",mids=["fern_1","fern_2"],smalls=["flowers_white"]*8)})),
'boulder':("5600,11600",dict(under="",ggrid=300.0,clump=-0.05,ground="868f78",fam=dict(big=[0],medium=[0],small=[1]),trees={"giant_tree":0,"medium_tree":0,"small_tree":.012,"fallen_tree":0},tall=0,
   mix=dict(grass=["rk","rk2"],low=["pebbles"]*5+["grass_low_1","grass_low_4"],dry=.1,bare=.35),
   groups={"rk":dict(large="rock_group_1",mids=["rock_group_2","rock_group_1"],smalls=P*9),"rk2":dict(large="rock_group_2",mids=["rock_group_1","rock_pile"],smalls=P*8)})),
'broken':("10300,14250",dict(under="",ggrid=420.0,clump=0.02,ground="7a7c56",fam=dict(big=[0],medium=[0],small=[1]),trees={"giant_tree":0,"medium_tree":.03,"small_tree":.02,"fallen_tree":.95},tall=0,
   mix=dict(grass=["wr","wr2"],low=["pebbles","grass_low_4","leaf_litter_1","leaf_litter_2","scraps"],dry=.1,bare=.8),
   groups={"wr":dict(large="wing_sheet",mids=["scraps","suitcase_open"],smalls=["scraps","pebbles","leaf_litter_1","pebbles","scraps"]),"wr2":dict(large="seats",mids=["scraps","rock_group_2"],smalls=["pebbles","scraps","leaf_litter_2"])})),
'palm':("8400,14700",dict(under='',ggrid=520.0,clump=0.05,trees=dict(T0,palm=.33),sandlow=['shells','beach_vine_1','beach_vine_2','pebbles'],sandgroups=['pg'],groups={'pg':dict(large='beach_shrub_2',mids=['beach_shrub_1','beach_vine_2'],smalls=['beach_vine_1','shells','beach_vine_2','shells'])})),
'islet':("10300,9350;x2:10450,9250;x3:10200,9200;x4:10600,9400",dict(under='dark_grass',ggrid=760.0,clump=0.05,tall=0,fam=dict(big=[0],medium=[0],small=[1]),trees={'giant_tree':0,'medium_tree':.03,'small_tree':.03,'fallen_tree':.05},mix=dict(grass=['g'],low=['grass_low_1','grass_low_2','ground_leaf_1','flowers_violet'],dry=0,bare=0),groups={'g':dict(large='bush_large_2',mids=['big_leaf_1','fern_1','big_leaf_2'],smalls=['grass_low_1','flowers_violet','ground_leaf_1','flowers_violet','grass_low_3','grass_low_2','ground_leaf_2'])})),
'crab':("3300,14250",dict(under="",ggrid=330.0,clump=-0.1,sand="a39f86",ground="7d8668",
   trees=T0,sandlow=["pebbles","pebbles","pebbles","seaweed_1","seaweed_2","shells"],sandgroups=["cr"],
   groups={"cr":dict(large="rock_group_2",mids=["rock_group_1","rock_group_2"],smalls=["seaweed_1","seaweed_2","pebbles","shells","seaweed_1","pebbles"])})),
'sands':("3300,11600",dict(under="",ggrid=700.0,clump=0.1,sand="eadfb4",trees=T0,sandlow=["sand_ripples","sand_ripples","shells"],sandgroups=["ws"],
   groups={"ws":dict(large="driftwood_2",mids=["driftwood_1"],smalls=["shells","sand_ripples"])})),
}
def run(n):
    e=dict(os.environ,MOCK=json.dumps(M[n][1])); subprocess.run(['/tmp/w/shoot.sh',f'/tmp/w/new_{n}_',f'x:{M[n][0]}'],env=e)
    r=open(f'/tmp/w/new_{n}_log').read()
    if 'SCRIPT ERROR' in r: print(n,r[r.index('SCRIPT ERROR'):][:300])
with ThreadPoolExecutor(3) as ex: list(ex.map(run,sys.argv[1:] or M))
from PIL import Image
if len(sys.argv)>1: M={n:0 for n in sys.argv[1:]}
o=Image.new('RGB',(1940,1470),(20,24,20))
for i,n in enumerate(list(M)):
    try:o.paste(Image.open(f'/tmp/w/new_{n}_x.png').convert('RGB').resize((640,360)),(i%3*650,i//3*370))
    except Exception as ex: print(ex)
o.save('/tmp/w/new9.png')
