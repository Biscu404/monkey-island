import sys,os,math,random
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sheet import sand,A,H
from PIL import Image,ImageOps
W,Q=640,360
B=[[0,8,2,10],[12,4,14,6],[3,11,1,9],[15,7,13,5]]
def dit(x,y,v): return v*16>B[y%4][x%4]+.5
s=sand(W,Q); P=s.load()
wt=Image.open(A+r'\water.png').convert('RGB').load()
def mul(c,k): return tuple(min(255,int(a*b)) for a,b in zip(c,k))
def mix(a,b,t): return tuple(int(p+(q-p)*t) for p,q in zip(a,b))
def crest(x): return 92+10*math.sin(x/95+.6)+4*math.sin(x/37)-x*.02
def shore(x): return 300+9*math.sin(x/88+2)+4*math.sin(x/31)+2*math.sin(x/13)-x*.03
def mark(x): return shore(x)-39+5*math.sin(x/60+1)
def hgt(x): return max(0,min(1,(x-20)/90,(470-x)/120))      # dune fades out at both ends
rnd=random.Random(5)
for x in range(W):
    c,sh,mk,h=int(crest(x)),shore(x),mark(x),hgt(x)
    for y in range(Q):
        p=P[x,y]; d=y-c
        if h>0:
            if -3*h<=d<0: p=mul(p,(1.075,1.07,1.06))
            elif -22*h<d<0 and dit(x,y,.8*(1+d/(22*h))): p=mul(p,(1.04,1.035,1.02))
            elif 0<=d<26*h:
                t=1-d/(26*h)
                p=mul(p,(.86,.85,.86)) if dit(x,y,t*1.5) else (mul(p,(.93,.925,.925)) if dit(x,y,t*2.4) else p)
        e=y-sh
        if y>mk+3 and e<0:
            t=(y-mk-3)/(sh-mk-3)
            if dit(x,y,t*3): p=mul(p,(.93,.91,.86))
            if dit(x,y,(t-.5)*2.6): p=mul(p,(.92,.93,.93))
        if e>=0:
            w=wt[x%128,y%128]; pale=(178,216,190); mid=mix(pale,w,.45)
            t=e/42
            p=w if dit(x,y,(t-.62)*2.8) else (mid if dit(x,y,(t-.12)*2.4) else pale)
            hole=math.sin(x/7.3)+math.sin(x/17+1)
            if e<2+(hole>.3): p=(244,246,232) if hole>-1.3 else pale
            f2=sh+13+3*math.sin(x/23)
            if 0<=y-f2<1 and math.sin(x/11)+math.sin(x/29+2)>.3: p=(224,238,220)
        P[x,y]=p
s=s.convert('RGBA'); cover=Image.new('L',(W,Q))
def im(f): return Image.open(f if ':' in f else os.path.join(H,f+'.png')).convert('RGBA')
def ga(f): return im(A+'\\'+f+'.png')
def shadow(cx,y,rx,ry,a=60):
    o=Image.new('RGBA',(W,Q)); q=o.load()
    for yy in range(int(y-ry),int(y+ry)+1):
        for xx in range(int(cx-rx),int(cx+rx)+1):
            if 0<=xx<W and 0<=yy<Q and ((xx-cx)/rx)**2+((yy-y)/ry)**2<=1: q[xx,yy]=(10,20,12,a)
    s.alpha_composite(o)
def ground(i,x,y): s.alpha_composite(i,(int(x),int(y))); cover.paste(255,(int(x),int(y)),i.getchannel('A').point(lambda v:255*(v>70)))
items=[]
def put(i,x,foot,flip=False):
    if flip: i=ImageOps.mirror(i)
    items.append((foot,i,int(x),int(foot-i.height)))
R=ga(r'ground\sand_ripples')
for x,y in[(350,165),(60,186),(215,18),(560,222)]: s.alpha_composite(R,(x,y))
# real palms
sheet=im(A+r'\palm_cut.png')
def palm(box,foot,x,y):
    f=sheet.crop((0,box[0],box[1],box[0]+box[2])); shadow(x+14,y-1,22,4)
    items.append((y,f,x-foot[0],y-foot[1]))
palm((376,72,87),(33,84),566,128); palm((684,92,79),(12,76),548,150); palm((1009,56,91),(27,88),40,118)
def rock(n,x,y,a=17):
    i=ga('rocks\\'+n); shadow(x+i.width/2+3,y-2,i.width/2+1,4); put(i,x,y)
rock('rock_group_1',596,206); rock('rock_group_2',95,58); ground(ga(r'rocks\pebbles'),580,208); 
i=ga(r'wood\driftwood_1'); 
lx,ly=462,232
shadow(lx+15,ly-2,14,3); put(i,lx,ly); put(im('wild_spider_lily'),lx+20,ly+3)
i=ga(r'wood\driftwood_2'); y=int(mark(175)); shadow(194,y-1,14,3); put(i,179,y)
# dune crest: one loose row of oats
for n,x,dy in[('sea_oats_3',88,1),('sea_oats_a',128,2),('sea_oats_2',171,1),('sea_oats_a',236,2),('sea_oats_3',262,0),('sea_oats_2',318,1),('sea_oats_a',352,2),('sea_oats_3',402,1)]:
    i=im(n); put(i,x,int(crest(x+i.width/2))+dy)
for n,x,y in[('salt_cushion_a',186,132),('salt_cushion_3',219,139),('salt_cushion_2',338,124)]: put(im(n),x,y)
# runner over bare sand, wrack along the mark
for n,x,y in[('white_glory_a',236,176),('white_glory_2',277,180),('white_glory_a',302,184)]: ground(im(n),x,y)
for n,x in[('wrack_line_2',2),('wrack_line_3',44),('wrack_line_2',68),('wrack_line_3',104),('wrack_line_a',131),('wrack_line_2',206),('wrack_line_a',243),('wrack_line_3',298),
    ('wrack_line_2',356),('wrack_line_3',393),('wrack_line_a',416),('wrack_line_2',471),('wrack_line_3',560),('wrack_line_2',588)]:
    i=im(n); ground(i,x,mark(x+i.width/2)-5)
ground(ga(r'shore\shells'),420,int(mark(420))+14)
me=im(r'D:\Monkey Island\art-lab\1-character\now.png')
for x,y in[(284,96),(400,226)]: shadow(x+6,y,6,2,70); put(me,x,y)
for f,i,x,y in sorted(items,key=lambda t:t[0]):
    s.paste(i,(x,y),i); cover.paste(255,(x,y),i.getchannel('A').point(lambda v:255*(v>70)))
land=[(x,y) for x in range(0,W,2) for y in range(0,Q,2) if y<shore(x)]
print('bare %.1f%%'%(100-100*sum(cover.getpixel(p)>0 for p in land)/len(land)))
s=s.convert('RGB'); s.save(H+'/check/scene_1x.png')
s.resize((1920,1080),0).save(H+'/scene.png'); ImageOps.grayscale(s).resize((1920,1080),0).save(H+'/scene_grey.png')
