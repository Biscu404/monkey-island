{ // walk through the coast: moving and sliding come from art-lab/forests
const D=WALK,cv=document.getElementById('c'),g=cv.getContext('2d'),keys={},me={x:D.start[0],y:D.start[1],f:1,p:0,m:false},pick={purs:'a',glass:'a',wood:'a',weed:'a',lich:'a',sand:'a',oxeye:'y',star:'y'};
const mk=(w,h)=>{const c=document.createElement('canvas');c.width=w;c.height=h;return c},pic=u=>new Promise((r,n)=>{const i=new Image();i.onload=()=>r(i);i.onerror=n;i.src=u});
let nogo,crabs=[],zoom=innerWidth<700?6:3,hold=null,live=[],shadeCv=mk(D.W,D.H),crownCv=mk(D.W,D.H),I={},G={},last=0,man=mk(12,18),mg=man.getContext('2d');
const DARK=.26;
function rebuild(){ // every shadow goes on one sheet, so overlapping ones never get darker
  const a=shadeCv.getContext('2d'),b=crownCv.getContext('2d');a.clearRect(0,0,D.W,D.H);b.clearRect(0,0,D.W,D.H);
  live=D.items.filter(t=>!t[5]||pick[t[5]]===t[6]);
  for(const t of live){const s=I[t[0]];a.drawImage(s.s,t[1]+s.x,t[2]+s.y);if(t[4]===2)b.drawImage(s.s,t[1]+s.x,t[2]+s.y)}
  live=live.map(t=>{const i=I[t[0]].i,c=mk(i.width,i.height),q=c.getContext('2d');q.drawImage(i,0,0);
    if(t[4]!==2){q.globalCompositeOperation='source-atop';q.globalAlpha=DARK;q.drawImage(crownCv,-t[1],-t[2])}
    return{c,x:t[1],y:t[2],s:t[3],low:t[4]===1,solid:t[7],tall:t[8]}});
  live.sort((p,q)=>p.s-q.s)}
const water=(x,y)=>nogo[(Math.round(y)*D.W+Math.round(x))*4]>127;
function blocked(x,y){if(x<8||y<18||x>D.W-8||y>D.H-22)return true;
  for(const o of[-4,0,4])if(water(x+o,y)||water(x+o,y-2))return true;
  for(const t of live)if(t.solid)for(const s of(Array.isArray(t.solid[0])?t.solid:[t.solid]))if(((x-s[0])/(s[2]+3))**2+((y-s[1]+1)/(s[3]+2))**2<1)return true;return false}
// the game's own crab: sits, sidesteps, eats, blows bubbles, and digs itself in when somebody comes close
const ROWS={idle:[0,4,.7],walk:[1,4,.09],eat:[2,2,.25],hide:[4,3,.14],bub:[8,4,.25]};
const crab=(c,s)=>{c.st=s;c.t=0;c.len=s==='walk'?.5+Math.random()*.9:s==='idle'?1+Math.random()*3:1.6;if(s==='walk')c.d=c.x>c.hx+22?-1:c.x<c.hx-22?1:Math.random()<.5?-1:1};
function crabStep(dt){for(const c of crabs){c.t+=dt;const far=Math.hypot(me.x-c.x,(me.y-c.y)*1.3);
  if(far<34){if(c.st!=='hide')crab(c,'hide');continue}
  if(c.st==='hide'){if(far>58)crab(c,'idle');continue}
  if(c.st==='walk'){const x=c.x+c.d*26*dt;if(blocked(x,c.y))c.d=-c.d;else c.x=x}
  if(c.t>c.len)crab(c,c.st!=='idle'?'idle':['walk','walk','eat','bub'][Math.floor(Math.random()*4)])}}
function crabDraw(c){const[r,n,s]=ROWS[c.st],f=c.st==='hide'?Math.min(n-1,Math.floor(c.t/s)):Math.floor(c.t/s)%n,k=2/3;
  g.drawImage(I.crab,f*20,r*14,20,14,Math.round(c.x*zoom-10*k*zoom)/zoom,Math.round(c.y*zoom-13*k*zoom)/zoom,20*k,14*k)}
function person(){const f=me.m?Math.floor(me.p)%4:0,x=Math.round(me.x),y=Math.round(me.y);
  mg.globalCompositeOperation='source-over';mg.globalAlpha=1;mg.setTransform(1,0,0,1,0,0);mg.clearRect(0,0,12,18);
  if(me.f<0){mg.translate(12,0);mg.scale(-1,1)}mg.drawImage(I.me,f*12,0,12,18,0,0,12,18);mg.setTransform(1,0,0,1,0,0);
  mg.globalCompositeOperation='source-atop';mg.globalAlpha=DARK;mg.drawImage(crownCv,-(x-6),-(y-18));
  g.drawImage(man,x-6,y-18)}
function step(dt){
  let dx=(keys.KeyD||keys.ArrowRight?1:0)-(keys.KeyA||keys.ArrowLeft?1:0),dy=(keys.KeyS||keys.ArrowDown?1:0)-(keys.KeyW||keys.ArrowUp?1:0);
  if(hold){dx=hold[0]/zoom+cx-me.x;dy=hold[1]/zoom+cy-me.y+8;if(Math.hypot(dx,dy)<5)dx=dy=0}
  me.m=!!(dx||dy);if(!me.m)return;
  const sp=86.5*(keys.ShiftLeft||keys.ShiftRight?1.35:1),l=Math.hypot(dx,dy),sx=dx/l*sp*dt,sy=dy/l*sp*dt,a=Math.abs(sx),b=Math.abs(sy);
  if(!blocked(me.x+sx,me.y))me.x+=sx;else if(b<a*.2){if(!blocked(me.x+sx*.3,me.y+a))me.y+=a;else if(!blocked(me.x+sx*.3,me.y-a))me.y-=a}
  if(!blocked(me.x,me.y+sy))me.y+=sy;else if(a<b*.2){if(!blocked(me.x+b,me.y+sy*.3))me.x+=b;else if(!blocked(me.x-b,me.y+sy*.3))me.x-=b}
  if(Math.abs(dx)>.1)me.f=dx;me.p+=dt*(sp/86.5)*8}
let cx=0,cy=0;
function draw(){const vw=1920/zoom,vh=1080/zoom;
  cx=vw>D.W?(D.W-vw)/2:Math.max(0,Math.min(D.W-vw,me.x-vw/2));cy=vh>D.H?(D.H-vh)/2:Math.max(0,Math.min(D.H-vh,me.y-8-vh/2));cx=Math.round(cx*zoom)/zoom;cy=Math.round(cy*zoom)/zoom;
  g.setTransform(1,0,0,1,0,0);g.fillStyle='#2c302c';g.fillRect(0,0,1920,1080);g.setTransform(zoom,0,0,zoom,-cx*zoom,-cy*zoom);g.imageSmoothingEnabled=false;
  g.drawImage(G[pick.sand],0,0);g.globalAlpha=DARK;g.drawImage(shadeCv,0,0);
  g.fillStyle='#000';g.beginPath();g.ellipse(Math.round(me.x)+1,Math.round(me.y)+.5,6,2,0,0,7);g.fill();for(const c of crabs)if(c.st!=='hide'||c.t<.2){g.beginPath();g.ellipse(c.x+.7,c.y,5,1.4,0,0,7);g.fill()}g.globalAlpha=1;
  const see=live.filter(p=>p.x<cx+vw&&p.x+p.c.width>cx&&p.y<cy+vh&&p.y+p.c.height>cy);
  for(const p of see)if(p.low)g.drawImage(p.c,p.x,p.y);
  const mv=[{s:me.y,f:person},...crabs.map(c=>({s:c.y,f:()=>crabDraw(c)}))].sort((p,q)=>p.s-q.s);let n=0;
  for(const p of see){if(p.low)continue;while(n<mv.length&&mv[n].s<p.s)mv[n++].f();
    if(p.tall&&me.y<p.s&&me.y>p.y+6&&me.x>p.x+4&&me.x<p.x+p.c.width-4)g.globalAlpha=.45;g.drawImage(p.c,p.x,p.y);g.globalAlpha=1}
  while(n<mv.length)mv[n++].f()}
function frame(ms){requestAnimationFrame(frame);const t=ms/1000,dt=Math.min(.05,t-last);last=t;step(dt);crabStep(dt);draw()}
const MOVE=/^(Key[WASD]|Arrow|Shift)/;
const inView=()=>{const r=cv.getBoundingClientRect();return r.bottom>120&&r.top<innerHeight-120};
addEventListener('keydown',e=>{if(e.ctrlKey||e.metaKey||e.altKey||!MOVE.test(e.code)||!inView())return;keys[e.code]=true;if(e.code.startsWith('Arrow'))e.preventDefault()});
addEventListener('keyup',e=>keys[e.code]=false);addEventListener('blur',()=>{for(const k in keys)keys[k]=false});
cv.onpointerdown=cv.onpointermove=e=>{if(e.type==='pointerdown'||hold)hold=[e.offsetX/cv.clientWidth*1920,e.offsetY/cv.clientHeight*1080]};
addEventListener('pointerup',()=>hold=null);addEventListener('pointercancel',()=>hold=null);
const ROW=[['purs','Sea purslane'],['glass','Glasswort'],['wood','Buttonwood'],['weed','Pool weed'],['lich','Lichen'],['sand','Sand']],bar=document.getElementById('bar');
const btn=(t,f)=>{const b=document.createElement('button');b.type='button';b.textContent=t;b.onclick=()=>{f(b);b.blur()};bar.append(b);return b};
const set=(k,v)=>{pick[k]=v;if(k!=='sand')rebuild()};
for(const[k,n]of ROW)btn(n+': A',b=>{const q=k==='lich'?'abn':'abc',v=q[q.indexOf(pick[k])+1]||'a';set(k,v);b.textContent=n+': '+(v==='n'?'none':v.toUpperCase())});
for(const[k,n]of[['oxeye','Yellow flowers'],['star','Crab sand stars']])btn(n+': yes',b=>{set(k,pick[k]==='y'?'n':'y');b.textContent=n+': '+(pick[k]==='y'?'yes':'no')});
const Z=[1.5,3,6];btn('Closer',()=>zoom=Z[Math.min(2,Z.indexOf(zoom)+1)]);btn('Further away',()=>zoom=Z[Math.max(0,Z.indexOf(zoom)-1)]);
(async()=>{I.me=await pic(D.me);I.crab=await pic(D.crab);{const c=mk(D.W,D.H),q=c.getContext('2d');q.drawImage(await pic(D.nogo),0,0);nogo=q.getImageData(0,0,D.W,D.H).data}crabs=D.crabs.map(([x,y])=>{const c={x,y,hx:x,d:1};crab(c,'idle');c.t=Math.random();return c});await Promise.all(Object.entries(D.spr).map(async([k,v])=>I[k]={i:await pic(v[0]),s:await pic(v[1]),x:v[2],y:v[3]}));
  await Promise.all(['a','b','c'].map(async m=>G[m]=await pic(`ground_${m}.png`)));rebuild();
  window.M={me,crabs,live:()=>live,pick,set,draw,zoom:z=>zoom=z,blocked,keys};requestAnimationFrame(frame)})().catch(()=>{document.getElementById('how').textContent='The coast did not load. Please reload the page.'});
}
