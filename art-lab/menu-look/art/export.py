from b import *;import json,os
D='/mnt/project-files/menu-look/title/';os.makedirs(D,exist_ok=True)
strip=Image.new('RGBA',(W,H*4))
for p in range(4): strip.paste(scene(p,True),(0,H*p))
clearing(True).convert('RGB').save(D+'night.png');logo(ramp=('ffe9b0','f7bd6b','e07f3c'),drop=(8,10,24,255)).save(D+'logo_night.png')
strip.convert('RGB').save(D+'beach_4_frames.png');logo().save(D+'logo.png')
for n in (1,2,3,4,6): op(U+'2-beach-rocks-water/palm_%d.png'%n).save(D+f'palm_{n}.png')
json.dump({"art_px":[W,H],"logo":[(W-logo().width)//2,16],"palms_drawn_in_this_order":[{"file":f"palm_{n}.png","x":x,"y":y,"flip":f} for n,x,y,f in ((2,14,140,False),(1,-30,176,True),(6,92,226,False),(3,16,246,False),(4,560,262,True),(1,478,276,False))],"crabs":[[190,262],[418,216],[208,336]],"gulls":[[128,92],[150,104],[520,52]],"survivor_down":[166,204],"menu_day":{"centre_x":320,"rope_top":72,"name_paper":[234,116,172,32],"planks_x_w_h":[234,172,24],"planks_y":[156,187,218,249],"friend_link_centre":[320,290]},"menu_night":{"logo":[18,16],"shift_x_from_day":18+logo().width//2-320},"night_fire_sprite":[362,250],"version":[6,344]},open(D+"layout.json","w"),indent=1)
