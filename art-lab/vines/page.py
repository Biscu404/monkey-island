m=open('/tmp/v/page/meta.json').read()
h='''<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width">
<title>Vines on the trunks</title><meta name="claude:search" content="Three drawn ways for vines to grow on pixel art tree trunks in a survival game. Click a tree to chop it and watch the vines come loose, drop and pile up at the foot. Below: which trees, what falls, and what other games do.">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Pixelify+Sans:wght@500;600&family=Nunito+Sans:wght@400;700&display=swap">
<style>:root{color-scheme:dark}*{box-sizing:border-box;min-width:0}body{margin:0;background:#22301f;color:#eef0dc;font:17px/1.55 "Nunito Sans",sans-serif;overflow-x:clip}
header,.t,.low{max-width:1240px;margin:auto;padding:0 20px}h1{font:600 46px/1.05 "Pixelify Sans",sans-serif;margin:34px 0 8px}h2{font:600 32px/1.1 "Pixelify Sans",sans-serif;margin:0}p{max-width:66ch;margin:8px 0}
.t{display:flex;flex-wrap:wrap;gap:8px 24px;align-items:end;justify-content:space-between;padding-top:34px;padding-bottom:12px}
button{font:700 16px "Nunito Sans",sans-serif;min-height:44px;padding:0 20px;border:0;border-radius:4px;background:#d9b36a;color:#22180c;cursor:pointer}button:focus-visible,canvas:focus-visible{outline:3px solid #fff;outline-offset:2px}
.s{overflow-x:auto;background:#5b7049}canvas{display:block;margin:auto;image-rendering:pixelated;cursor:pointer}
.low{padding-top:44px;padding-bottom:60px;display:grid;gap:36px;grid-template-columns:repeat(auto-fit,minmax(min(100%,340px),1fr))}.low li{margin:8px 0}ul{padding-left:20px;margin:10px 0}a{color:#e6c98c}</style></head><body>
<header><h1>Vines on the trunks</h1><p>Click a tree to chop it. The vines come loose with every few hits, and the trunk is bare by the time the tree goes over. It grows back after a few seconds so you can try again.</p></header>
<main id="m"></main>
<div class="low"><section><h2>How it would work</h2><ul><li>The vine is drawn over the bark with its own shade on it, and turns darker on the shaded side of the trunk and under the crown.</li><li>It replaces the loose vine that lies beside the tree today. You pick it from the trunk, the trunk is then bare, and it grows back.</li><li>If you cut the tree instead, the vine falls in three parts and the heap at the foot is what you pick up. Today it disappears with the tree.</li><li>Big and medium trees get vines. Small trees are too thin, and burnt trees stay bare.</li></ul></section>
<section><h2>What other games do</h2><ul><li>Stardew Valley puts moss right on the trunk picture, so <a href="https://www.destructoid.com/how-to-get-moss-in-stardew-valley/">you see which tree has it</a> and hitting it gives you the moss.</li><li>Survival: Fountain of Youth winds lianas round the trunk. They can be <a href="https://www.gamepressure.com/S013-amp.asp?ID=21727">spotted from far away</a> and they grow back.</li><li>Don't Starve Together hangs vines from the crown. A <a href="https://forums.kleientertainment.com/klei-bug-tracker/dont-starve-together/chopping-down-an-above-average-tree-removes-fig-vines-created-by-other-trees-r31732/">reported bug</a>: cutting one tree also removed its neighbours' vines. Ours belong to one tree each.</li><li>In Conan Exiles, <a href="https://forums.funcom.com/t/vines-no-longer-drop-from-trees/50394">players complained</a> when cut trees stopped giving vines. So the vines that fall should be yours to take.</li></ul></section></div>
<script>{const M=__META__,R=M.r;
const S=[['ivy','A. Ivy that climbs','Thick at the foot and thinner higher up. It holds on to the bark, then peels off from the top.'],['liana','B. Liana that winds round','A woody stem goes round the trunk with tufts of leaves and a loose end. It snaps off turn by turn.'],['curtain','C. Strands that hang down','They come out from under the crown at different lengths, over the bark. They drop and crumple.']];
const N=['Kapok','Strangler fig','Great pine','Great pale tree','Sea almond','Pale tree','Island pine'],W=[166,160,112,122,112,80,74],Z=2,H=236,G=214,TW=W.reduce((a,b)=>a+b)+130;
const box=document.getElementById('m'),img=new Image(),scenes=[],quiet=matchMedia('(prefers-reduced-motion:reduce)').matches;
const F=[.35,.25,.18,.12];
const hit=t=>{if(t.fall!=null)return;t.hits++;t.shake=performance.now();const n=performance.now();for(let i=0;i<6;i++)t.bits.push({x:t.x+8*Math.random()-4,y:G-15,vx:70*Math.random()-20,vy:-60*Math.random()-10,t:n,f:G-4+Math.random()*9,c:i%2?'#c89a5a':'#6b9150'});if(t.hits%2==0){t.stage=t.hits/2;t.drop=n}if(t.hits>=6)t.fall=n+850};
for(const[id,name,text]of S){const s=document.createElement('section');s.innerHTML=`<div class="t"><div><h2>${name}</h2><p>${text}</p></div><button>Chop all of them</button></div><div class="s"><canvas tabindex="0" role="img" aria-label="${name}: seven trees you can chop"></canvas></div>`;box.append(s);
const c=s.querySelector('canvas');c.width=TW;c.height=H;c.style.width=TW*Z+'px';let x=10;const tr=N.map((n,i)=>{const o={n,x:x+W[i]/2|0,hits:0,stage:0,bits:[],w:W[i]};x+=W[i];return o});
const dec=[];let sd=id.length*7+3;const rnd=()=>(sd=sd*16807%2147483647)/2147483647;const D=Object.values(M.decor);for(let i=0;i<34;i++){const y=G-26+rnd()*44;dec.push([D[rnd()*D.length|0],rnd()*TW|0,y|0])}dec.sort((a,b)=>a[2]-b[2]);
const sc={id,c,g:c.getContext('2d'),tr,dec};scenes.push(sc);
c.onclick=e=>{const b=c.getBoundingClientRect(),px=(e.clientX-b.left)/b.width*TW;const t=tr.reduce((a,o)=>Math.abs(o.x-px)<Math.abs(a.x-px)?o:a);hit(t)};
let run=0;const all=()=>{if(run)return;run=1;let k=0;const f=()=>{tr.forEach((t,i)=>setTimeout(()=>hit(t),i*60));if(++k<6)setTimeout(f,650);else run=0};f()};s.querySelector('button').onclick=all;c.onkeydown=e=>{if(e.key=='Enter'||e.key==' '){e.preventDefault();all()}}}
const draw=(g,i,x,y)=>{const r=R[i];g.drawImage(img,r[0],r[1],r[2],r[3],x|0,y|0,r[2],r[3])};
const paint=now=>{for(const s of scenes){const b=s.c.getBoundingClientRect();if(b.bottom<0||b.top>innerHeight)continue;const g=s.g;g.fillStyle='#5b7049';g.fillRect(0,0,TW,H);for(const[i,x,y]of s.dec)if(!s.tr.some(t=>Math.abs(t.x-x)<30&&y>G-14))draw(g,i,x-R[i][2]/2,y-R[i][3]);
for(const t of s.tr){const T=M.trees[t.n],fx=T.foot[0],fy=T.foot[1],X=t.x-fx,Y=G-fy;let fell=t.fall!=null&&now>=t.fall,ft=(now-t.fall)/1000;
if(fell&&ft>5){Object.assign(t,{hits:0,stage:0,fall:null,drop:null});fell=false}
draw(g,fell?T.stump:T.trunk,X,Y);
const v=R[T.vine[s.id]],k=t.stage?(t.stage-1)*10+Math.min(10,quiet?10:1+Math.floor((now-t.drop)/83)):0;g.drawImage(img,v[0]+k*R[T.trunk][2],v[1],R[T.trunk][2],v[3],X,Y,R[T.trunk][2],v[3]);
const sh=now-t.shake<60?1:now-t.shake<120?2:0;
if(!fell){const d=Math.ceil(t.hits/2);if(d)draw(g,T.cuts[Math.min(d,T.big?2:3)-1],X,Y);const c=T.crown[quiet?0:sh];draw(g,c,t.x-R[c][2]/2,G-T.up-R[c][3]/2)}
else if(ft<2){let f=0,a=ft;if(T.big){f=a<.3?1:2;a-=.3;for(let i=0;i<4&&a>F[i];i++){a-=F[i];f++}f=Math.min(6,f)}else f=ft<.06?0:ft<.21?2:ft<.33?3:ft<.42?5:6;g.globalAlpha=ft>1.5?.5:1;draw(g,T.poses[f],t.x-T.pf[0],G-T.pf[1]);g.globalAlpha=1}
t.bits=t.bits.filter(b=>now-b.t<700);for(const b of t.bits){const a=(now-b.t)/1000;g.fillStyle=b.c;g.fillRect(Math.round(b.x+b.vx*a),Math.min(b.f|0,Math.round(b.y+b.vy*a+210*a*a)),2,1)}}}
requestAnimationFrame(paint)};
img.onload=()=>requestAnimationFrame(paint);img.src='atlas.png'}</script></body></html>'''
open('/tmp/v/page/index.html','w').write(h.replace('__META__',m))
