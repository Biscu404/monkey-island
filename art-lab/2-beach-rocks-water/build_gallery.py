import base64, json
S = [
 ("palm","Coconut palm",1,"it reads as a coconut palm from across the beach and still leaves the ground around it clear.",[
  "The planned coconut palm: leaning tan trunk, full crown, three nuts.",
  "Wind-bent: the trunk sweeps over and every frond blows one way.",
  "Old giant: tall grey trunk with a skirt of dead fronds.",
  "Heavy: short thick trunk, wide crown, a big cluster of nuts.",
  "Storm-broken: snapped top, bare stalks, one dead frond hanging.",
  "Twin: two trunks from one foot."]),
 ("boulder","Boulder group",5,"the moss and vines tie it to the new trees.",[
  "Split block: one rock cracked in two.",
  "Slabs leaning on each other.",
  "Sea-worn: one round, pitted mass.",
  "Volcanic columns, dark and sharp.",
  "Overgrown: moss cap and hanging vines.",
  "Balanced: a big rock resting on small ones."]),
 ("lowrocks","Low rocks (flat, pile, pebbles)",2,"the quietest set, so it can be scattered a lot without tiring the eye.",[
  "Broken slabs.","River stones, rounded.","Volcanic shards.","Pale coral rock.","Mossy forest stones.","Layered sandstone."]),
 ("wood","Driftwood and fallen log",3,"the root ball and the shelf mushrooms give both pieces a clear shape.",[
  "Antler branch, and a log with a jagged broken end.",
  "Silver plank, and a split log.",
  "Root ball, and a mossy log with shelf mushrooms.",
  "Half buried in sand, and a log sunk among ferns.",
  "Wood caught in rope and net, and a log cut by an axe.",
  "Worm-eaten, and a hollow log."]),
 ("tangle","Root tangle",1,"it says 'you cannot walk through here' at a glance.",[
  "Thick arching roots.","Thorny vines woven tight.","A fallen crown of dead branches.",
  "Roots gripping a boulder.","A curtain of hanging vines and roots.","Bamboo fallen crosswise."]),
 ("spring","Spring",1,"the falling water makes it easy to find.",[
  "Water from a crack in a rock face.","A clear pool among tree roots.","A mossy hollow with ferns leaning over.",
  "Stepped: the upper pool spills into the lower.","A deep blue hole with a pale sandy rim.","Muddy forest spring with one stepping stone."]),
 ("pool","Small water pool",5,"rain caught in a piece of the plane ties it to the crash.",[
  "A hollow in one flat rock.","A puddle in packed, cracked earth.","A giant fallen leaf holding water.",
  "A hollow stump full of water.","Bent aircraft metal holding rain.","A rock pool with a pale salt rim."]),
 ("clay","Clay bank and mud wallow",4,"the hanging roots break up the bank and the broken reeds say an animal lives here.",[
  "Cut bank with pale layers, and a round wallow with hoof prints.",
  "Slumped red bank, and a long body-shaped hollow.",
  "Dug holes and claw marks, and standing water.",
  "Bank under hanging roots, and a wallow with broken reeds.",
  "Wet bank at the water, and a dry cracked wallow.",
  "Pale and red bands, and a wallow against a rubbed root."]),
]
D={}
for a,*_ in S:
    for n in range(7):
        for g in ("beach","meadow"):
            D[f"{a}_{n}_{g}"]="data:image/png;base64,"+base64.b64encode(open(f"cells/{a}_{n}_{g}.png","rb").read()).decode()
data=json.dumps({"sections":[{"id":a,"name":nm,"fav":f,"why":w,"lines":l} for a,nm,f,w,l in S],"img":D})
html='''<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Beyond the Reef: palms, rocks, wood and water places</title>
<meta name="claude:search" content="A picking gallery of pixel art options for palms, boulders, low rocks, driftwood, root tangles, springs, pools and clay banks. Each asset shows today's art and six numbered options on game ground.">
<style>
body{margin:0;background:#121116;color:#e8e4da;font:16px/1.45 system-ui,sans-serif}
main{max-width:1100px;margin:0 auto;padding:16px 12px 80px}
h1{font-size:22px;margin:6px 0}h2{font-size:20px;margin:36px 0 10px;border-top:1px solid #333;padding-top:18px}
p{margin:6px 0;color:#bdb8ad}
nav{position:sticky;top:0;background:#121116ee;padding:8px 0;z-index:2;display:flex;flex-wrap:wrap;gap:6px}
nav a,button{color:#e8e4da;background:#24222c;border:1px solid #3a3744;border-radius:6px;padding:5px 9px;font:inherit;font-size:14px;text-decoration:none;cursor:pointer}
.card{background:#1b1a21;border:1px solid #2c2a35;border-radius:10px;padding:10px;margin:12px 0}
.card.fav{border-color:#d9a441}
.head{display:flex;gap:12px;align-items:center}
.num{font-size:40px;font-weight:800;min-width:34px;line-height:1}
.num.now{font-size:20px}
.tag{color:#e8b755;font-size:14px}
img{image-rendering:pixelated;display:block;max-width:100%;height:auto}
.small{display:flex;flex-wrap:wrap;gap:8px;margin:8px 0}
.big{margin-top:8px}
.big img{width:100%}
.meadow .big .b,.big .m{display:none}.meadow .big .m{display:block}
.label{font-size:12px;color:#8f8a80;margin-top:8px}
</style></head><body><main>
<h1>Beyond the Reef: palms, rocks, wood and water places</h1>
<p>Eight assets, six options each. "Now" is what the game shows today. Answer with a name and a number, for example "palm 3, boulder 5". Mixes are fine, such as "trunk of 2, crown of 4".</p>
<p>A gold border marks my favourite. These are still pictures of the art on real game ground; nothing is in the game yet.</p>
<p>Choices I made: I made the palm trunks a warmer tan and built each frond as one solid slit blade, because thin strokes looked like rain. Weakest group: the clay banks. I redrew them once and they are better, but I would rate them lower than the rest. Also small: boulder 3 has a heavy dark patch, and the tree trunks in spring 2 and wallow 6 end flat at the top.</p>
<nav id="nav"></nav><div id="root"></div></main>
<script>
const G=DATA;
const root=document.getElementById('root'),nav=document.getElementById('nav');
const el=(t,c,h)=>{const e=document.createElement(t);if(c)e.className=c;if(h!=null)e.innerHTML=h;return e};
const toggle=el('button',null,'Big view: beach');toggle.onclick=()=>{const m=document.body.classList.toggle('meadow');toggle.textContent='Big view: '+(m?'meadow':'beach')};
nav.appendChild(toggle);
function img(k,scale){const i=el('img');i.alt=k;i.onload=()=>{if(scale){i.style.maxWidth=(i.naturalWidth*scale)+'px'}};i.src=G.img[k];return i}
G.sections.forEach((s,si)=>{
 const a=el('a',null,(si+1)+'. '+s.id);a.href='#'+s.id;nav.appendChild(a);
 const h=el('h2',null,(si+1)+'. '+s.name);h.id=s.id;root.appendChild(h);
 root.appendChild(el('p',null,'My favourite: <b>'+s.id+' '+s.fav+'</b>, because '+s.why));
 for(let n=0;n<7;n++){
  const c=el('div','card'+(n===s.fav?' fav':''));
  const hd=el('div','head');
  hd.appendChild(el('div','num'+(n?'':' now'),n?n:'Now'));
  hd.appendChild(el('div',null,n?s.lines[n-1]+(n===s.fav?' <span class="tag">My favourite</span>':''):"Today's picture."));
  c.appendChild(hd);
  c.appendChild(el('div','label','Game size'));
  const sm=el('div','small');sm.appendChild(img(s.id+'_'+n+'_beach'));sm.appendChild(img(s.id+'_'+n+'_meadow'));c.appendChild(sm);
  c.appendChild(el('div','label','Three times game size (smaller on a narrow screen)'));
  const big=el('div','big');const b=img(s.id+'_'+n+'_beach',3);b.className='b';const m=img(s.id+'_'+n+'_meadow',3);m.className='m';
  big.appendChild(b);big.appendChild(m);c.appendChild(big);
  root.appendChild(c);
 }
});
</script></body></html>'''
open("gallery.html","w",encoding="utf-8").write(html.replace("const G=DATA;","const G="+data+";"))
