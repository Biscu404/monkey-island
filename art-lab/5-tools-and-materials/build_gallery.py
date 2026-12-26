import base64, json
from scenes import GROUPS
# asset: (name, favourite, why, six lines)
T = {
"fire_axe":("Fire axe",1,"it looks the most like a real find from the plane.",["Chipped red head with a back pick, straight wooden handle.","Scorched by the crash, pale cloth on the handle.","Yellow handle with a black grip.","Rusted all over, only the edge bright, double rope wrap.","Long curved handle.","Cracked handle repaired with rope."]),
"flint_axe":("Flint axe",2,"the dark sharp head and pale grip read best.",["Flint tied into a split handle.","Head pushed through the handle, cloth grip.","Bent root handle.","Thick double rope wrap.","Long thin handle, small head.","Plane metal pipe handle."]),
"stone_axe":("Stone axe",2,"the biggest head, so it looks heavy.",["Stone tied into a split handle.","Head pushed through the handle, cloth grip.","Bent root handle.","Thick double rope wrap.","Long thin handle, small head.","Plane metal pipe handle."]),
"flint_knife":("Flint knife",1,"the leaf blade is the clearest.",["Leaf-shaped blade, green wrap.","Jagged blade.","Long narrow blade.","Bone grip with flint.","Plane metal shard.","Barbed, fishing style."]),
"flint_spear":("Flint spear",1,"point and shaft both read at small size.",["Leaf-shaped point.","Jagged point.","Long narrow point.","Bone fittings and flint, hanging cord.","Plane metal point and pipe shaft.","Barbed bone fishing spear."]),
"flint_spear_held":("Flint spear, held",1,"it matches my spear pick and stands out on sand.",["Leaf-shaped point.","Jagged point, bent shaft.","Long narrow point.","Bone fittings, hanging cord.","Metal point and pipe shaft.","Barbed bone point."]),
"digging_stick":("Digging stick",1,"the flattened end says digging, not fighting.",["Straight stick with a flattened end.","Bent natural branch.","Knotted jungle wood.","Bone blade tied on.","Plane metal scoop.","Cross handle and root tip."]),
"torch":("Torch",1,"the grass head is clear and natural.",["Grass-wrapped.","Cloth-wrapped.","Bark bundle.","Resin-dripping and dark.","Rough forked stick.","Metal and wire from the wreck."]),
"torch_lit":("Torch, lit",1,"the flame sits well on the grass head.",["Grass head burning.","Cloth head burning.","Bark bundle burning.","Dripping resin burning.","Forked stick burning.","Wreck metal cup burning."]),
"torch_burnt":("Torch, burnt",3,"the split charred bark is obviously used up.",["Charred grass stubs.","Burnt rag.","Charred bark strips.","Black resin lump.","Charred forked stick.","Sooty metal cup."]),
"fire_bow":("Fire bow",5,"the round bow gives the clearest shape.",["Bow, spindle and hearth board in plain wood.","Cloth grip and red binding.","Crooked natural branch bow.","Dark wood.","Round bent bow.","Metal from the wreck."]),
"fire_bow_worn":("Fire bow, worn",1,"the snapped cord shows plainly.",["Plain wood, cord snapped.","Cloth grip, frayed.","Crooked bow, broken.","Dark wood, broken.","Round bow, broken.","Wreck metal, broken cord."]),
"tinder":("Tinder",4,"the glowing ember makes it unmistakable.",["Dry grass nest.","Pale cloth threads.","Bundle of bark.","Dark nest with an ember.","Splintered twigs and shavings.","Wire nest from the wreck."]),
"charcoal":("Charcoal",1,"a plain black heap reads at once.",["Loose heap of lumps.","A burnt stick tied with cloth.","Charred log piece.","Lumps with one live ember.","Burnt forked twig.","Charcoal in a metal dish."]),
"fishing_rod":("Fishing rod",2,"the natural branch looks handmade and clear.",["Straight cane.","Bent natural branch.","Bamboo with joints.","Bone fittings.","Bright cloth binding.","Wreck metal."]),
"hook_rod":("Hook rod",2,"it pairs with the branch rod and the claw shows.",["Straight cane.","Bent natural branch.","Bamboo with joints.","Bone fittings.","Bright cloth binding.","Wreck metal."]),
"snips":("Snips",5,"one huge claw is the easiest to recognise.",["One claw on a split stick.","Two claws crossed.","Long bamboo handles.","Knobbed bone handles.","Stubby, one huge claw.","Wreck metal handle."]),
"red_claw":("Red claw",1,"the clean pincer shape carries over to the hook and snips.",["Clean pincer.","Claw turned upward.","Claw with its leg joint.","Claw on a bone stub.","Claw with teal weed.","Claw with a scrap of wreck metal."]),
"rope_cutting":("Rope cutting",2,"the S bend looks like a living cutting.",["Stem with leaves, tied.","S-shaped cutting.","Long thin cutting.","Cutting with pale ties.","Curled cutting.","Cutting set in a metal holder."]),
"feather_white":("White feather",4,"the curve is graceful and unmistakable.",["Slim and clean.","Rough, with notches.","Big and ragged.","Curved.","Short downy feather.","Thread and shell bead."]),
"feather_red":("Red feather",4,"it matches my white pick.",["Slim and clean.","Rough, with notches.","Big and ragged.","Curved.","Short downy feather.","Thread and shell bead."]),
"feather_blue":("Blue feather",4,"it matches my white pick.",["Slim and clean.","Rough, with notches.","Big and ragged.","Curved.","Short downy feather.","Thread and shell bead."]),
"pen":("Pen",2,"the hand-cut wood fits the island.",["Slim and clean.","Rough, hand-cut.","Feathery tuft at the end.","Wrapped grip.","Short and stubby.","Thread and beads."]),
"pen_charcoal":("Charcoal pen",2,"the black tip shows well on the wood.",["Slim and clean.","Rough, hand-cut.","Tuft at the end.","Wrapped grip.","Short and stubby.","Thread and beads."]),
"pen_red":("Red pen",2,"the red tip is easy to see.",["Slim and clean.","Rough, hand-cut.","Tuft at the end.","Wrapped grip.","Short and stubby.","Thread and beads."]),
"pen_quill":("Quill pen",4,"the curved quill with a wrapped grip looks used.",["Slim quill.","Rough quill.","Ragged quill.","Curved quill, wrapped grip.","Short quill.","Quill with a bead."]),
"head_band":("Head band",3,"three feathers make it a real head piece.",["Brown band, white feather.","Cord band, feather laid low.","Three feathers on a red band.","Curved blue feathers.","Short down feathers on a woven band.","Cloth band with shell and red feather."]),
"branch":("Branch",1,"the fork reads at once.",["Forked branch.","Bent branch with a leaf.","Bundle of sticks.","Knotty branch.","Pale driftwood.","Dark, mossy jungle wood."]),
"log":("Log",3,"moss and fungus make it feel found.",["Round log.","Split half log.","Mossy log with shelf mushrooms.","Log with a bark strip off.","Pale driftwood log.","Fat dark stump with roots."]),
"plank":("Plank",3,"a stack of three reads best as timber.",["Two planks.","One thick board.","Stack of three.","Boards with bark edges.","Pale driftwood boards.","Dark jungle boards."]),
"resin":("Resin",5,"the faceted lump has the best glint.",["Amber drop.","Cluster of lumps.","Resin on a stick.","Dull crumbly lump.","Faceted bright amber.","Dark red resin."]),
"moss":("Moss",2,"a loose clump, not a ball.",["Square tuft.","Spreading clump.","Moss on a stone.","Hanging moss.","Moss on driftwood.","Flat olive patch."]),
"husk":("Husk",2,"the split shells say coconut.",["Whole fibrous husk.","Split shell pieces.","Dark shredded husk.","Husk opened like a cup.","Pale driftwood husk.","Dark wet husk."]),
"palm_leaf":("Palm leaf",1,"a single frond is clearest.",["Single loose frond.","Folded and tied.","Rolled up.","Long and hanging.","Rough and frayed.","Neat trimmed bundle."]),
"vine":("Vine",3,"the coil is tidy and still clearly vine.",["Loose length with leaves.","Tied bundle.","Rolled into a ring.","Hanging loops.","Rough woody vine.","Tight coil."]),
"dry_grass":("Dry grass",2,"the tied sheaf is unmistakable.",["Loose fan.","Tied sheaf.","Rolled heap.","Hanging tassel.","Frayed pile.","Neat cut bundle."]),
"fibre":("Fibre",4,"the hanging hank sits clearly between grass and rope.",["Loose strands.","Folded and tied.","Wound ring.","Hanging hank.","Rough tangle.","Neat combed hanks."]),
"rope":("Rope",3,"a thick coil is the classic rope shape.",["Loose loops.","Folded and tied.","Flat coil.","Hanging loop.","Frayed end.","Tight wound bundle."]),
"cloth":("Cloth",3,"the roll is clean and reads as plane fabric.",["Loose scrap with a red stripe.","Folded and tied.","Rolled up.","Hung on a stick.","Torn rag.","Neat folded square."]),
"stone":("Stone",1,"it stays close to today's, with better light.",["Close to today's, better light.","Flat skipping stone.","Angular chunk.","Two stones together.","Pitted volcanic stone.","Banded stone."]),
"flint":("Flint",1,"near black with a pale crust and a glint.",["Sharp flake with pale crust.","Long blade flake.","Broken nodule.","Three flakes.","Leaf-shaped flake.","Glassy lump."]),
"steel":("Steel",1,"it stays close to today's, which you liked.",["Close to today's, better light.","Bent panel.","Bolt and plate.","Torn sheet.","Twisted strip.","Pipe piece."]),
"clay":("Clay",2,"the thumbed lump looks soft and worked.",["Close to today's, better light.","Thumbed lump.","Clay slab.","Ball with finger marks.","Wet red clay.","Two-tone clay."]),
"hide":("Hide",1,"the frame says raw hide at once.",["Stretched on a frame.","Rolled and tied.","Folded, ragged edge.","Hung over a stick.","Fresh and rough.","Cleaned and cut."]),
"leather":("Leather",2,"the dark roll is clearly finished leather.",["Stretched on a frame.","Rolled and tied.","Folded and stitched.","Hung over a stick.","Soft folded pile.","Cut pieces."]),
"bone":("Bone",1,"one long bone needs no explaining.",["One long bone.","Small pile of bones.","Rib piece.","Bones tied on a stick.","Fresh, rough bone.","Split and cleaned."]),
"tusk":("Tusk",1,"a clean curve.",["Single curved tusk.","Tied pair.","Tusk with its root.","Hung from a stick.","Fresh, red root.","Cleaned, with a cloth tie."]),
"fat":("Fat",2,"the tied roll differs most from the others.",["Soft slab.","Rolled and tied.","Folded, ragged.","Strips over a stick.","Fresh lumps.","Cut blocks."]),
}
def uri(p): return "data:image/png;base64,"+base64.b64encode(open(p,"rb").read()).decode()
S=[];D={}
for gi,(title,g) in enumerate(GROUPS):
    g=g.split(); D[f"black{gi}"]=uri(f"cells/black{gi}.png")
    S.append({"group":title,"black":gi,"cols":[T[a][0] for a in g],"items":[{"id":a,"name":T[a][0],"fav":T[a][1],"why":T[a][2],"lines":T[a][3]} for a in g]})
    for a in g:
        assert len(T[a][3])==6,a
        for n in range(7):
            for k in "bmx": D[f"{a}_{n}_{k}"]=uri(f"cells/{a}_{n}_{k}.png")
data=json.dumps({"groups":S,"img":D})
html='''<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Beyond the Reef: tools and materials</title>
<meta name="claude:search" content="A picking gallery of pixel art options for 48 tools, weapons and raw materials of an island survival game. Each item shows the current art and six numbered options on game ground, in an item slot and in a hand.">
<style>
body{margin:0;background:#121116;color:#e8e4da;font:16px/1.45 system-ui,sans-serif}
main{max-width:760px;margin:0 auto;padding:16px 12px 80px}
h1{font-size:22px;margin:6px 0}h2{font-size:22px;margin:40px 0 4px;border-top:2px solid #555;padding-top:18px}
h3{font-size:19px;margin:28px 0 4px;border-top:1px solid #333;padding-top:14px}
p{margin:6px 0;color:#bdb8ad}
nav{padding:8px 0;z-index:2;display:flex;flex-wrap:wrap;gap:6px}
nav a,button{color:#e8e4da;background:#24222c;border:1px solid #3a3744;border-radius:6px;padding:5px 9px;font:inherit;font-size:14px;text-decoration:none;cursor:pointer}
.card{background:#1b1a21;border:1px solid #2c2a35;border-radius:10px;padding:10px;margin:12px 0}
.card.fav{border:2px solid #d9a441}
.head{display:flex;gap:12px;align-items:center}
.num{font-size:40px;font-weight:800;min-width:34px;line-height:1}
.num.now{font-size:20px}
.tag{color:#e8b755;font-size:14px}
.nm{font-size:13px;color:#8f8a80}
img{image-rendering:pixelated;display:block;max-width:100%;height:auto}
.row{display:flex;flex-wrap:wrap;gap:8px;margin:8px 0}
.big{width:720px}
.meadow .b,.m{display:none}.meadow .m{display:block}
.label{font-size:12px;color:#8f8a80;margin-top:8px}
</style></head><body><main>
<h1>Beyond the Reef: tools and materials</h1>
<p>48 items, six options each. "Now" is what the game shows today. Answer with a name and a number, for example "fire axe 3, rope 2". Mixes are fine, such as "handle of 2, head of 6". One number for a whole group also works, such as "axes 2".</p>
<p>A gold border marks my favourite. These are still pictures on real game ground; nothing is in the game yet.</p>
<p>Weak spots, so you can judge them: the six fire bows look much alike; the fishing rods and hook rods differ more in material than in shape; the planks look a bit like loaves; the six fire axes share one outline and differ mostly in wear and handle; the three feather colours and the four pens reuse the same six shapes on purpose, with a different colour or tip.</p>
<nav id="nav"></nav><div id="root"></div></main>
<script>
const G=DATA;
const root=document.getElementById('root'),nav=document.getElementById('nav');
const el=(t,c,h)=>{const e=document.createElement(t);if(c)e.className=c;if(h!=null)e.innerHTML=h;return e};
const toggle=el('button',null,'Ground: beach');toggle.onclick=()=>{const m=document.body.classList.toggle('meadow');toggle.textContent='Ground: '+(m?'meadow':'beach')};
nav.appendChild(toggle);
const img=(k,c)=>{const i=el('img',c);i.alt=k;i.loading='lazy';i.src=G.img[k];return i};
G.groups.forEach((g,gi)=>{
 const a=el('a',null,(gi+1)+'. '+g.group);a.href='#g'+gi;nav.appendChild(a);
 const h=el('h2',null,(gi+1)+'. '+g.group);h.id='g'+gi;root.appendChild(h);
 root.appendChild(el('p','label','Shape test, in black. Columns: '+g.cols.join(', ')+'. Rows: now (0), then options 1 to 6.'));
 root.appendChild(img('black'+g.black));
 g.items.forEach(s=>{
  root.appendChild(el('h3',null,s.name));
  root.appendChild(el('p',null,'My favourite: <b>'+s.name.toLowerCase()+' '+s.fav+'</b>, because '+s.why));
  for(let n=0;n<7;n++){
   const c=el('div','card'+(n===s.fav?' fav':''));
   const hd=el('div','head');
   hd.appendChild(el('div','num'+(n?'':' now'),n?n:'Now'));
   hd.appendChild(el('div',null,'<div class="nm">'+s.name+(n?' '+n:'')+'</div>'+(n?s.lines[n-1]+(n===s.fav?' <span class="tag">My favourite</span>':''):"Today's picture.")));
   c.appendChild(hd);
   c.appendChild(el('div','label','Game size, beside the survivor and the plane'));
   const r=el('div','row');r.appendChild(img(s.id+'_'+n+'_b','b'));r.appendChild(img(s.id+'_'+n+'_m','m'));c.appendChild(r);
   c.appendChild(el('div','label','Item slot, on sand, on grass, in the hand (tools)'));
   const r2=el('div','row');r2.appendChild(img(s.id+'_'+n+'_x'));c.appendChild(r2);
   c.appendChild(el('div','label','Three times game size'));
   const big=el('div','row');big.appendChild(img(s.id+'_'+n+'_b','b big'));big.appendChild(img(s.id+'_'+n+'_m','m big'));c.appendChild(big);
   root.appendChild(c);
  }
 });
});
</script></body></html>'''
open("gallery.html","w",encoding="utf-8").write(html.replace("const G=DATA;","const G="+data+";"))
