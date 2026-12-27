# insects of Gold Plains and the lake: every picture drawn as letters or placed pixel by pixel
import sys,os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); sys.dont_write_bytecode=True
from PIL import Image
from kit import rgb
H=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT={}
def put(name,P):                            # P: {(x,y):(hex,alpha)}, trimmed and saved
    x0=min(x for x,_ in P); y0=min(y for _,y in P); w=max(x for x,_ in P)-x0+1; h=max(y for _,y in P)-y0+1
    im=Image.new('RGBA',(w,h))
    for (x,y),(c,a) in P.items(): im.putpixel((x-x0,y-y0),rgb(c)+(a,))
    im.save(f'{H}/{name}.png'); OUT[name]=(w,h)
def art(name,rows,key,al={}):
    put(name,{(i,j):(key[ch],al.get(ch,255)) for j,r in enumerate(rows) for i,ch in enumerate(r) if ch in key})
# ---------------- butterflies: right wing + body; open, half open, shut
def fly(name,wing,body,key,shut):
    n=max(map(len,wing)); top=body[0]; bl=body[1]
    def fr(k):
        P={}
        for j,r in enumerate(wing):
            cols=range(n) if k==0 else [round(i*(n-1)/(max(2,round(n*.55))-1)) for i in range(max(2,round(n*.55)))]
            for i,q in enumerate(cols):
                if q<len(r) and r[q] in key: 
                    jj=j-(1 if k and i>=len(cols)//2 else 0)
                    for s in(1,-1): P[s*(i+1),jj]=(key[r[q]],255)
        for j in range(bl): P[0,top+j]=(key['b'],255)
        P[-1,top-1]=P[1,top-1]=(key['b'],255)
        return P
    put(name+'_1',fr(0)); put(name+'_2',fr(1)); art(name+'_3',shut,key)
G_=dict(r='6b4423',g='d58a2c',y='f0bd4c',c='f8e6b0',b='46302a',u='a8743a')
GC=dict(r='7d5a35',g='e0b064',y='f2d590',c='fbf0cc',b='4f3a2e',u='b48f58')
BL=dict(r='273a66',m='3c70c6',l='76b0ee',p='d6ebfa',b='2b2f45',u='8a9cb8')
WH=dict(r='8d927c',w='f6f3e6',s='d5d6c4',t='55574f',g='7f9a63',b='4c4a44',u='b9bca8')
fly('gold_butterfly_a',['..rrr','.rgcr','rgyyr','gyyyr','ggyr.','grrr.','gyyr.','rgcyr','.rrr.'],(1,6),G_,['...rr','..ruu','.ruyr','ruyur','ruur.','.rr..'])
fly('gold_butterfly_b',['....rr','..rrgr','rrgyr.','ggyygr','gygyrr','ggrr..','rgyyr.','.rgygr','..rr.r'],(2,6),G_,['...r.','..rrr','.ruur','ruyr.','.ruur','..r.r'])
fly('gold_butterfly_c',['....rrr','..rggyr','rggyyr.','gyycr..','ggyr...','.ggr...','..r....'],(0,6),GC,['....rr','..ruur','.ruyr.','ruur..','.r....'])
fly('blue_butterfly_a',['.rrr','rllr','mlpr','mmlr','mrr.','mllr','rmr.'],(1,5),BL,['..rr','.ruu','ruur','.rr.'])
fly('blue_butterfly_b',['...rr','.rrmr','rmllr','mllr.','mmrr.','rmlr.','.rllr','..rpr','...r.','...r.'],(2,5),BL,['...rr','..rur','.ruur','ruur.','.rur.','..r..','..r..'])
fly('blue_butterfly_c',['..rrrr','.rmmpr','rmmlpr','mmlpr.','mllpr.','mrlpr.','rmllpr','.rmlpr','..rrr.'],(2,6),BL,['..rrr','.ruur','rulur','ruuur','.ruur','..rr.'])
fly('white_butterfly_a',['..ttt','.wwtt','wwwwr','swwtr','swwwr','ssrr.','wwwr.','rwwr.','.rr..'],(1,6),WH,['..rtt','.rwwt','rwwwr','ruwr.','.rr..'])
fly('white_butterfly_b',['...rrr','.rwwwt','rwwwwr','swwrr.','ssr...','wwwrr.','.rwwwr','...rr.'],(1,6),WH,['...rrt','.rwwwr','ruwwr.','.rrr..'])
fly('white_butterfly_c',['....g','..rgg','rwwwg','wwwwg','swwr.','sswwr','wgwgr','rwwr.','.rgr.'],(1,7),WH,['...g','.rgg','rwwg','rwgr','.rwr','..r.'])
# ---------------- dragonflies: seen from above, eight directions from three drawings (up, right, up-right), two wing beats
DG={0:([(7,4),(7,3),(6,3),(6,2),(5,1),(6,1)],(5,0),[(6,5),(5,5),(5,4),(4,5),(4,4),(3,4)],(2,4)),        # diagonal wings, one side; the other side is mirrored over the body
    1:([(7,4),(6,4),(6,3),(5,3),(5,2),(4,2)],(3,1),[(6,5),(5,5),(5,6),(4,5),(4,6)],(3,6)),
    2:([(7,4),(6,4),(5,3),(4,3)],(3,2),[(6,6),(5,6),(4,6)],(3,6)), 3:([(7,4),(6,3),(6,2)],(5,1),[(6,6),(5,5),(4,5)],(3,4))}
def dragon(name,L,span,body,thor,eye,wing,spot,tail,wide=0,wa=175,slim=False,dark=None):
    for f in(1,2):
        P={}                                                   # flying up
        for w in(0,1):
            sl=(-.18 if w==0 else .16)*(1 if f==1 else -1.5)+(.45 if slim else 0); b=2+w*2
            for s in(1,-1):
                for k in range(1,span+1-w):
                    y=b+round(k*sl); tip=k==span-w; c=spot if tip and spot else dark if dark and k>1 else wing
                    if not slim and k>1 and (s*k,y+1) not in P: P[s*k,y+1]=(wing,wa-45)
                    P[s*k,y]=(c,255 if c in(spot,dark) else wa)
        for i in range(1,L):
            c=thor if i<=4 else tail if i==L-1 else body[i%len(body)]; P[0,i]=(c,255)
            if (2<=i<=4 and not slim) or (wide and 4<i<L-2): P[1,i]=P[-1,i]=(c,255)
        for x in(-1,0,1): P[x,0 if x else 1]=(eye,255)
        P[0,0]=(thor,255) if not slim else (eye,255)
        put(f'{name}_u{f}',P); put(f'{name}_r{f}',{(-y,x):v for (x,y),v in P.items()})
        P={}; mir=lambda q:(13-q[1],13-q[0]); A,ta,B,tb=DG[f-1+(2 if slim else 0)]           # flying up and right
        for pts,tip in((A,ta),(B,tb)):
            for n,q in enumerate(pts+[tip]):
                c=spot if q==tip and spot else dark if dark and n else wing
                for z in(q,mir(q)): P[z]=(c,255 if c in(spot,dark) else wa)
        n=round((L-4)*.8)
        for t in range(n):
            x,y=7-t,6+t; c=tail if t==n-1 else body[t%len(body)]; P[x,y]=(c,255)
            if wide and t<n-1: P[x+1,y]=P[x,y-1]=(c,255)
        for q in((9,4),(8,5))+(((8,4),(9,5),(7,5),(8,6)) if not slim else ()): P[q]=(thor,255)
        for q in((10,3),(9,3),(10,4)): P[q]=(eye,255)
        put(f'{name}_d{f}',P)
W='dceef0'
dragon('blue_dragonfly_a',12,6,['3f86d8','2f66b4'],'2c4a86','1f3358',W,'3b4a5c','223a66')
dragon('blue_dragonfly_b',10,6,['7db6ea','5f9ede'],'4a4038','3a2f2c',W,'5a4636','2f4f86',wide=1)
dragon('blue_dragonfly_c',14,7,['3a8be6','3a8be6','24508f'],'6aa84a','2c5a3a',W,'3b4a5c','1f3a6e')
dragon('dragonfly_brown',10,6,['b5894e','8a6236'],'7a5a38','4a3426','efe6cc','6b4a2e','5b4028',wide=1)
dragon('dragonfly_green',12,6,['5fae52','3f7f42'],'3c6f3c','274a30',W,'3f5440','2c5632')
dragon('dragonfly_copper',11,6,['c06a4a','984a38'],'7d3f34','4d2a28','f0dcc6','7a4636','6b332c')
dragon('dragonfly_violet',11,6,['9a72c4','7a54a4'],'55407c','38294f',W,'4a3f5c','4a3570')
dragon('damselfly_a',11,5,['4fd0d8','2b8fa6'],'2a6f86','1f4a5c','e4f4f2',None,'bdf4f4',slim=True,wa=150)
dragon('damselfly_b',10,5,['2f7f96','245f7c'],'1f4f66','1d3a4c','2f4c86','1f2f58','2f7f96',slim=True,dark='2f4c86')
dragon('damselfly_c',13,6,['6fb870','4b8f58'],'3a6f4a','2a4a38','e8f2e0','fbfbf2','b8e0a8',slim=True,wa=140)
# resting on a reed: body level, wings held out
RK=dict(b='3f86d8',B='2f66b4',t='2c4a86',e='1f3358',w=W,v='b4ccd2',s='3b4a5c')
art('dragonfly_rest',['....sww......','.....wwv.....','......wwtte..','BbBbBbbtttee.','......vvt.k..','.....wwv.....','...sww.......'],{**RK,'k':'1f3358'},{'w':190,'v':170})
# ---------------- grasshoppers, from the side, facing right: sitting and jumping
GG=dict(k='3f6130',g='5f923d',l='9cc75e',D='2f4a2a',a='3f6130',w='c9dca0'); GS=dict(k='6e5230',g='a07c48',l='dcbd80',D='4f3a26',a='6e5230',w='3f86d8',v='8cc4f2'); GH=dict(k='56713a',g='84a24a',l='c2d47c',D='3f5530',a='56713a',w='dbe6b4')
SIT=['...k.......a.','..kkk.....a.a','.kk.kggggllga','.k.glllllggDg','kkgggggggkgg.','k...k..k..k..']
JMP=['...........aa','....www..llg.','..wwwwwgllgDg','.wwwwgggggkg.','...gggggk..k.','.kkkk........','kk...........']
JMB=['....ww.....aa','...wvvw..llg.','..wvvvvgllgDg','.wwvvvgggggg.','..gggggkk..k.','.kkkk........','kk...........']
art('grasshopper_a_1',SIT,GG); art('grasshopper_a_2',JMP,GG)
art('grasshopper_b_1',['...kk......a.','..kkkk....a.a','.kkgkkgglllga','.kgDllgDllgDg','kkggggDgggggg','k...k..k..k..'],GS); art('grasshopper_b_2',JMB,GS)
art('grasshopper_c_1',['...............a','....k........aa.','...k.k.....llg..','..k...kggllgD...','.k..gglllggg....','k.gggggggk.k....','k...k...k...k...'],GH)
art('grasshopper_c_2',['..............aa','.....www...llg..','...wwwwwglllgD..','..wwwggggggg....','..gggggk..k.....','kkkk............','k...............'],GH)
# singing at night: the hind leg rubs up (3) and down (4), the body stays still
def sing(n,pal,up,down): art(f'grasshopper_{n}_3',up,pal); art(f'grasshopper_{n}_4',down,pal)
sing('a',GG,['...kk........','..kkkk.....a.','..k.kk....a.a','.kk.kggggllgk','.k.glllllggDg','..gggggggkgg.','....k..k..k..'],['.............','...kk......a.','.kkkkk....a.a','kk..kggggllgk','k..glllllggDg','..gggggggkgg.','....k..k..k..'])
sing('b',GS,['...kk........','..kkkk.....a.','..k.gkk...a.a','.kk.kkgglllga','.k.DllgDllgDg','..gggDgggggg.','....k..k..k..'],['.............','...kkk.....a.','.kkkgk....a.a','kk..kkgglllga','k..DllgDllgDg','..gggDgggggg.','....k..k..k..'])
sing('c',GH,['....k..........a','...k.k.......aa.','...k..k....llg..','..k...kggllgD...','.k..gglllggg....','..gggggggk.k....','....k...k...k...'],['...............a','.....k.......aa.','...kk.k....llg..','.kk...kggllgD...','k...gglllggg....','..gggggggk.k....','....k...k...k...'])
# ---------------- on the water
K=dict(b='3a322c',B='6d5f4c',l='4b4138',o='cfe6e4'); AL={'o':150}
art('strider_a',['l.........l','.l.......l.','..l.l.l.l..','...l.b.l...','.....B.....','.....b.....','...llBll...','..l..b..l..','.l...b...l.','l.........l','o.........o'],K,AL)
art('strider_b',['....b....','...bBb...','l.bBBBb.l','.lbBBBbl.','..bBBBb..','.lbBBBbl.','l..bBb..l','....b....'],{**K,'b':'2f3638','B':'62726e','l':'46504c'})      # water boatman
art('strider_c',['.bbb.','bBWBb','bBbBb','bBbBb','bbbBb','.bbb.','..k..'],dict(b='232b38',B='4a5c74',W='d8e8f4',k='4a4a44'))                 # whirligig beetle
# ---------------- fireflies (the glow itself is painted by the page)
F=dict(b='4a3a2e',r='8a5a3c',y='f6f59a',Y='fffde0',w='8f9a7c')
art('firefly_a',['.b.','brb','yYy','.y.'],F); art('firefly_b',['..b..','.brb.','wbrbw','w.y.w','.yYy.','.yYy.','..y..'],F,{'w':170})
if __name__=='__main__': print(' '.join(f'{k}:{w}x{h}' for k,(w,h) in OUT.items()))
