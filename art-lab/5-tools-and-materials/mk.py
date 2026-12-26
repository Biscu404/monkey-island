from scenes import *
for _,g in GROUPS:
    for a in g.split():
        for n in range(7): extra(a,n).save(f"cells/{a}_{n}_x.png",optimize=True)
s=Image.new("RGBA",(560,416))
for i,(a,n) in enumerate([("fire_axe",1),("flint_spear_held",4),("fishing_rod",2),("torch_lit",1),("snips",5),("flint_spear_held",6),("pen",1),("stone_axe",3)]): s.paste(Image.open(f"cells/{a}_{n}_x.png"),((i%2)*280,(i//2)*104))
import sys; s.save(sys.argv[1])
