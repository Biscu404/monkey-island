import base64,io,json
from PIL import Image
def uri(im):
    b=io.BytesIO(); im.save(b,'PNG'); return 'data:image/png;base64,'+base64.b64encode(b.getvalue()).decode()
R='../_reference/'
def load(p): return Image.open(p).convert('RGBA')
data={'opts':[{k:uri(load(f'{p}_{n}.png')) for k,p in (('body','sheet'),('shirt','sheetshirt'),('axe','sheetaxe'))} for n in range(1,9)],
 'now':uri(load('now.png')),'sand':uri(load(R+'game-beach.png').crop((440,400,560,480))),
 'grass':uri(load(R+'game-meadow-top-half.png').crop((100,500,240,590))),
 'boar':uri(load('boar1.png')),'plane':uri(load(R+'liked-plane-cockpit.png'))}
info=[('The first one',"Number 1 from before, unchanged. The one you kept."),
('Painted like the wreck','Broken outline, hard light, tufted hair, a torn hem, patches and rust.'),
('Soft shapes','No outline and no face detail, only shape and a warm rim of light.'),
('Bold and clean','Thick outline, two flat tones, a clear face and big hands.'),
('Tall and slim','Small head, long legs, realistic proportions.'),
('Short and solid','Bigger head with a real face: brow, nose, stubble.'),
('Painterly','Coloured edges instead of black ink, grain in the cloth.'),
('Rough and inked','Heavy black shadows, shadowed eyes, a harder mood.')]
FAV=5
why="My favourite of the new ones: he reads as a grown man at game size and still belongs beside the plane."
html='''<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Beyond the Reef: one survivor, 8 looks</title>
<meta name="claude:search" content="A dark gallery of eight pixel art drawings of one survivor for the game Beyond the Reef, one man drawn in eight styles, with animations on sand and grass. Pick one by its number.">
<style>body{margin:0;background:#17131a;color:#e8e2d2;font:15px/1.45 system-ui,sans-serif;padding:14px;max-width:760px;margin:auto}
h1{font-size:28px;line-height:1.2}h2{font-size:20px;border-top:1px solid #3a3440;padding-top:18px;margin:26px 0 4px}.n{display:inline-block;font-size:34px;font-weight:800;margin-right:10px;color:#ffd56c}
canvas{image-rendering:pixelated;display:block;max-width:100%}.row{display:flex;flex-wrap:wrap;gap:10px;align-items:flex-end;margin:8px 0}
.cap{font-size:12px;color:#a29c8c}.fav{background:#3a2e14;border-left:3px solid #ffd56c;padding:6px 10px}.scroll{overflow-x:auto}.scroll canvas{max-width:none}
a{color:#ffd56c}nav a{display:inline-block;margin-right:14px;font-size:20px;font-weight:700}</style></head><body>
<h1>Beyond the Reef: one survivor, 8 looks</h1>
<p>Answer with a number, such as "look 5". All eight are the same man drawn differently. Mixes are welcome ("face of 6, legs of 5"). Nothing is in the game yet.</p>
<nav>'''+''.join(f'<a href="#o{n}">{n}</a>' for n in range(1,9))+'''</nav>
<h2>All eight at game size</h2><div class="scroll" id="line"></div>
<p class="cap">Sand, grass and in black, then today's survivor beside a boar and the plane cockpit.</p>
<h2>Now</h2><p class="cap">Today's survivor, at game size and three times that.</p><div class="row" id="now"></div>
'''
for n,(name,line) in enumerate(info,1):
    fav=f'<p class="fav">★ {why}</p>' if n==FAV else ''
    html+=f'<section id="o{n}"><h2><span class="n">{n}</span>{name}</h2><p>{line}</p>{fav}<div class="row opt" data-n="{n-1}"></div></section>'
html+='''<h2>Where I would still push</h2><ul>
<li>Walk, swing and crouch use simpler limbs than the standing frames, so the styles look more alike in motion. They get redrawn properly for the one you pick.</li></ul>
<script>
const D='''+json.dumps(data)+''';
const img=s=>new Promise(r=>{const i=new Image();i.onload=()=>r(i);i.src=s});
const cv=(w,h)=>{const c=document.createElement('canvas');c.width=w;c.height=h;return c};
function tinted(sh,col){const c=cv(sh.width,sh.height),x=c.getContext('2d');x.drawImage(sh,0,0);x.globalCompositeOperation='multiply';x.fillStyle=col;x.fillRect(0,0,c.width,c.height);x.globalCompositeOperation='destination-in';x.drawImage(sh,0,0);return c}
(async()=>{
const sand=await img(D.sand),grass=await img(D.grass),now=await img(D.now),boar=await img(D.boar),plane=await img(D.plane);
const O=[];for(const o of D.opts){const b=await img(o.body),s=await img(o.shirt),a=await img(o.axe);
 const sheet=col=>{const c=cv(b.width,48),x=c.getContext('2d');x.drawImage(b,0,0);x.drawImage(tinted(s,col),0,0);return c};
 O.push({p:sheet('#9b7a80'),a,sheet})}
const shadow=(x,cx,cy,w)=>{x.fillStyle='rgba(23,19,25,.3)';x.beginPath();x.ellipse(cx,cy,w,4,0,0,7);x.fill()};
const bg=(x,g,w,h)=>{for(let i=0;i<w;i+=g.width)for(let j=0;j<h;j+=g.height)x.drawImage(g,i,j)};
// a survivor on ground; art pixels are 2 screen pixels, shown at zoom z
function stage(parent,z,g,draw,label){const d=document.createElement('div'),c=cv(84,70);c.style.width=84*z+'px';d.append(c);
 if(label){const s=document.createElement('div');s.className='cap';s.textContent=label;d.append(s)}parent.append(d);
 const x=c.getContext('2d');x.imageSmoothingEnabled=false;return f=>{bg(x,g,84,70);shadow(x,42,63,13);draw(x,f)}}
const spr=(x,sheet,i)=>x.drawImage(sheet,i*48,0,48,48,-6,-26,96,96);
const anim=[];
const A={idle:[[0,600],[1,600]],walk:[2,3,4,5,6,7].map(i=>[i,100]),swing:[[8,220],[9,70],[10,160],[0,500]]};
const at=(a,t)=>{let T=a.reduce((s,f)=>s+f[1],0);t%=T;for(const f of a){if((t-=f[1])<0)return f[0]}return a[0][0]};
for(const el of document.querySelectorAll('.opt')){const o=O[el.dataset.n];
 for(const [g,l] of [[sand,'sand'],[grass,'grass']]){for(const z of [1,3])stage(el,z,g,x=>spr(x,o.p,0),l+(z==1?', game size':', 3×'))(0)}
 for(const k in A){const draw=stage(el,3,k=='walk'?grass:sand,(x,i)=>{spr(x,o.p,i);spr(x,o.a,i)},k);anim.push(t=>draw(at(A[k],t)))}
 const strip=document.createElement('div');strip.className='scroll';strip.style.width='100%';const c=cv(12*30,34);c.style.width='1080px';strip.append(c);el.append(strip);
 const x=c.getContext('2d');for(let i=0;i<12;i++){x.drawImage(o.p,i*48+9,13,30,34,i*30,0,30,34);x.drawImage(o.a,i*48+9,13,30,34,i*30,0,30,34)}
 for(const [col,l] of [['#5f7f9f','blue'],['#6f8a55','green'],['#b08a4a','ochre']])stage(el,2,sand,y=>spr(y,o.sheet(col),0),l)(0);
 stage(el,2,sand,y=>{const k=cv(48,48),q=k.getContext('2d');q.drawImage(o.p,0,0,48,48,0,0,48,48);q.globalCompositeOperation='source-in';q.fillStyle='#000';q.fillRect(0,0,48,48);y.drawImage(k,-6,-26,96,96)},'black')(0)}
const n=document.getElementById('now');for(const g of [sand,grass])for(const z of [1,3])stage(n,z,g,x=>x.drawImage(now,30,29,36,51),z==1?'game size':'3×')(0);
const L=document.getElementById('line'),W=600;
for(const [g,black] of [[sand,0],[grass,0],[null,1]]){const c=cv(W,black?84:110);c.style.width=W+'px';L.append(c);const x=c.getContext('2d');x.imageSmoothingEnabled=false;
 if(g)bg(x,g,W,c.height);else{x.fillStyle='#c7bfa0';x.fillRect(0,0,W,84)}
 O.forEach((o,i)=>{const px=i*(black?70:72)-14,y=black?-30:-26;if(!black){shadow(x,px+48,y+89,13);x.drawImage(o.p,0,0,48,48,px,y,96,96)}
  else{const k=cv(48,48),q=k.getContext('2d');q.drawImage(o.p,0,0,48,48,0,0,48,48);q.globalCompositeOperation='source-in';q.fillStyle='#000';q.fillRect(0,0,48,48);x.drawImage(k,px,y,96,96)}
  x.fillStyle=black?'#000':'#171319';x.font='bold 13px sans-serif';x.fillText(i+1,px+44,black?80:80)});
 }
// today's survivor, a boar and the cockpit under the line-up
for(const g of [sand,grass]){const c=cv(330,110);c.style.width='330px';L.append(c);const x=c.getContext('2d');x.imageSmoothingEnabled=false;bg(x,g,330,110);
 x.drawImage(now,10,50,36,51);x.drawImage(boar,70,54,68,48);x.drawImage(plane,160,102-plane.height*2,plane.width*2,plane.height*2)}
const tick=t=>{for(const f of anim)f(t);requestAnimationFrame(tick)};requestAnimationFrame(tick)})();
</script></body></html>'''
open('gallery.html','w',encoding='utf-8').write(html)
