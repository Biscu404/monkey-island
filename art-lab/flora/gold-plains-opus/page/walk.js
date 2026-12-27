{ // walk through Gold Plains: moving, sliding and shadows as in the boulder field; the insects, the wind and the night are new
const D=WALK,B=D.bug,cv=document.getElementById('c'),g=cv.getContext('2d'),keys={},me={x:D.start[0],y:D.start[1],f:1,p:0,m:false};
const pick={red:'m',beard:'m',mound:'m',velvet:'y',gold:'m',blue:'m',white:'m',hop:'m',drag:'m',other:'y',damsel:'m',water:'m',fire:'m',tumble:'y'};
const mk=(w,h)=>{const c=document.createElement('canvas');c.width=w;c.height=h;return c},pic=u=>new Promise((r,n)=>{const i=new Image();i.onload=()=>r(i);i.onerror=n;i.src=u});
let nogo,zoom=innerWidth<700?6:3,hold=null,live=[],shadeCv=mk(D.W,D.H),crownCv=mk(D.W,D.H),I={},P={},SH={},TW=[],GR,GL,last=0,T=0,night=false,dark=0,bugs=[],rolls=[],man=mk(12,18),mg=man.getContext('2d');
const DARK=.26,calm=matchMedia('(prefers-reduced-motion: reduce)').matches,R=Math.random,ab=(a,b)=>a+R()*(b-a);
// how many plants: level 1 to 10. Every tuft has a fixed number of its own, so a lower level only takes tufts away
let level=7;
const luck=t=>{const v=Math.abs(Math.sin(t[1]*12.9898+t[3]*78.233)*43758.5453);return v-Math.floor(v)},
  share=(t,q=(level-1)/9)=>/^tall_grass/.test(t[0])?.45+.55*q:t[5]==='red'||t[5]==='beard'?.2+.8*q:/^(grass_low|flowers|fern|dry_grass)/.test(t[0])?.35+.65*q:1;
function rebuild(){ // every shadow goes on one sheet, so overlapping ones never get darker
  const a=shadeCv.getContext('2d'),b=crownCv.getContext('2d');a.clearRect(0,0,D.W,D.H);b.clearRect(0,0,D.W,D.H);
  live=D.items.filter(t=>luck(t)<share(t)&&(!t[5]||t[6].includes(pick[t[5]])));
  for(const t of live){const s=I[t[0]];a.drawImage(s.s,t[1]+s.x,t[2]+s.y);if(t[4]===2)b.drawImage(s.s,t[1]+s.x,t[2]+s.y)}
  const cd=b.getImageData(0,0,D.W,D.H).data;
  live=live.map(t=>{const i=I[t[0]].i;let c=i,under=false;
    if(t[4]!==2)for(const[u,v]of[[0,0],[.5,.5],[1,0],[0,1],[1,1]]){const x=Math.min(D.W-1,Math.max(0,Math.round(t[1]+u*i.width))),y=Math.min(D.H-1,Math.max(0,Math.round(t[2]+v*i.height)));if(cd[(y*D.W+x)*4+3])under=true}
    if(under){c=mk(i.width,i.height);const q=c.getContext('2d');q.drawImage(i,0,0);q.globalCompositeOperation='source-atop';q.globalAlpha=DARK;q.drawImage(crownCv,-t[1],-t[2])}
    return{c,o:i,x:t[1],y:t[2],s:t[3],low:t[4]===1,solid:t[7],tall:t[8],wind:t[9]}});
  live.sort((p,q)=>p.s-q.s)}
const water=(x,y)=>nogo[(Math.round(y)*D.W+Math.round(x))*4]>127;
function blocked(x,y,r=3){if(x<8||y<18||x>D.W-8||y>D.H-22)return true;
  for(const o of[-4,0,4])if(water(x+o,y)||water(x+o,y-2))return true;
  for(const t of live)if(t.solid){const s=t.solid;if(((x-s[0])/(s[2]+r))**2+((y-s[1]+1)/(s[3]+2))**2<1)return true}return false}
// ---- insects. x,y = the spot on the ground below, z = how high it flies
const far=c=>Math.hypot(c.x-me.x,(c.y-me.y)*1.3),V='abc',OTHER=['dragonfly_brown','dragonfly_green','dragonfly_copper','dragonfly_violet'];
const FLY={gold:'gold_butterfly_',blue:'blue_butterfly_',white:'white_butterfly_'};
function hatch(){bugs=[];const o4=Math.floor(R()*4);
  const put=(k,L,f)=>{if(pick[k]==='n')return;L.forEach(([x,y],n)=>bugs.push({k,v:pick[k]==='m'?V[n%3]:pick[k],hx:x,hy:y,x,y,z:0,t:R()*4,ph:R()*9,...f(n)}))};
  for(const k in FLY)put(k,B[k],n=>({n:FLY[k],st:'fly',tx:B[k][n][0],ty:B[k][n][1],z:12}));
  put('hop',B.hop,()=>({st:'sit',d:R()<.5?-1:1,w:ab(2,9)}));
  put('drag',B.drag,()=>({n:'blue_dragonfly_',st:'hover',z:14,a:0,w:R()}));
  put('damsel',B.damsel,()=>({n:'damselfly_',st:'hover',z:9,a:0,w:R()}));
  if(pick.other==='y')B.drag.forEach(([x,y],n)=>{if(n<3)bugs.push({k:'other',v:'',n:OTHER[(n+o4)%4],hx:x-20,hy:y+25,x:x-20,y:y+25,z:14,st:'hover',a:2,w:R(),t:0,ph:n})});
  if(pick.drag!=='n')B.reeds.forEach(([x,y,h],n)=>{if(n%16===1)bugs.push({k:'rest',v:'',x,y,z:h,d:n%32===1?-1:1,t:0,ph:n})});
  put('water',B.water,()=>({st:'float',vx:0,vy:0,w:ab(.2,1.5),r:9}));
  put('fire',B.fire,()=>({z:ab(6,20),w:ab(2.2,4.5)}))}
const toward=(c,x,y,sp,dt)=>{const dx=x-c.x,dy=y-c.y,l=Math.hypot(dx,dy)||1,s=Math.min(l,sp*dt);c.x+=dx/l*s;c.y+=dy/l*s;return l<3};
function live1(c,dt){c.t+=dt;const k=c.k;
  if(FLY[k]){
    if(c.st==='rest'){c.z+=(2-c.z)*Math.min(1,dt*4);if(far(c)<22||c.t>c.w){c.st='fly';c.t=0;c.tx=c.hx+ab(-70,70);c.ty=c.hy+ab(-45,45)}}
    else{const w=Math.sin(T*3+c.ph)*16,q=toward(c,c.tx+w,c.ty,far(c)<30?48:26,dt);c.z+=((11+4*Math.sin(T*4.3+c.ph))-c.z)*Math.min(1,dt*3);
      if(q||c.t>7){c.t=0;if(R()<.45&&!water(c.x,c.y)){c.st='rest';c.w=ab(2,5)}else{c.tx=Math.max(20,Math.min(D.W-20,c.hx+ab(-70,70)));c.ty=Math.max(40,Math.min(D.H-30,c.hy+ab(-45,45)))}}}}
  else if(k==='drag'||k==='damsel'||k==='other'){const quick=k!=='damsel';
    if(c.st==='hover'){c.z+=Math.sin(T*5+c.ph)*dt*3;if(c.t>c.w||far(c)<20){c.st='dart';c.t=0;const s=quick?75:34;c.tx=Math.max(20,Math.min(D.W-20,c.hx+ab(-s,s)));c.ty=Math.max(50,Math.min(D.H-30,c.hy+ab(-s*.7,s*.7)));c.a=(Math.round(Math.atan2(c.ty-c.y,c.tx-c.x)/(Math.PI/4))+8)%8;c.z=quick?14:9}}
    else if(toward(c,c.tx,c.ty,quick?125:48,dt)||c.t>3){c.st='hover';c.t=0;c.w=quick?ab(.5,1.8):ab(1,3)}}
  else if(k==='hop'){
    if(c.st==='sit'){const n=far(c)<30;if(n||!night&&c.t>c.w){const l=Math.hypot(c.x-me.x,c.y-me.y)||1,s=n?ab(42,62):ab(14,26),a=n?0:R()*6.28;for(let q=0;q<6;q++){const e=(n?Math.atan2((c.y-me.y)/l,(c.x-me.x)/l):a)+(q?ab(-1.3,1.3):ab(-.4,.4)),x=c.x+Math.cos(e)*s,y=c.y+Math.sin(e)*s*.7;if(!blocked(x,y)){c.sx=c.x;c.sy=c.y;c.tx=x;c.ty=y;c.st='jump';c.t=0;c.d=Math.cos(e)<0?-1:1;c.hi=n?17:9;break}}if(c.st==='sit')c.t=0}}
    else{const q=Math.min(1,c.t/.42);c.x=c.sx+(c.tx-c.sx)*q;c.y=c.sy+(c.ty-c.sy)*q;c.z=4*c.hi*q*(1-q);if(q===1){c.st='sit';c.t=0;c.z=0;c.w=ab(3,10)}}}
  else if(k==='water'){c.r+=dt*14;
    if(c.v==='c'){c.ph+=dt*(2.2+Math.sin(T+c.hx));c.vx=Math.cos(c.ph)*26;c.vy=Math.sin(c.ph)*15}
    else if(c.t>c.w){c.t=0;c.w=ab(.7,2.4);const h=Math.hypot(c.x-c.hx,c.y-c.hy)>34,a=h?Math.atan2(c.hy-c.y,c.hx-c.x):R()*6.28,s=c.v==='a'?85:42;c.vx=Math.cos(a)*s;c.vy=Math.sin(a)*s*.7;c.r=0}
    const x=c.x+c.vx*dt,y=c.y+c.vy*dt;if(x>4&&y>4&&x<D.W-4&&y<D.H-26&&[-6,6].every(o=>water(x+o,y)&&water(x,y+o))){c.x=x;c.y=y}else{c.vx*=-1;c.vy*=-1}
    if(c.v!=='c'){const f=Math.exp(-dt*3.2);c.vx*=f;c.vy*=f}}
  else if(k==='fire'){c.x=c.hx+Math.sin(T*.5+c.ph)*16;c.y=c.hy+Math.sin(T*.37+c.ph*2)*9}}
// which picture, and which way round: right, down-right, down, down-left, left, up-left, up, up-right
const DIR=[['r',1,1],['d',1,-1],['u',1,-1],['d',-1,-1],['r',-1,1],['d',-1,1],['u',1,1],['d',1,1]];
function look(c){const k=c.k;
  if(FLY[k]){const s=c.st==='rest'?(Math.sin(T*1.6+c.ph)>.1?3:Math.sin(T*1.6+c.ph)>-.25?2:1):[1,2,3,2][Math.floor(T*11+c.ph)%4];return[c.n+c.v+'_'+s,1,1]}
  if(k==='drag'||k==='damsel'||k==='other'){const q=DIR[c.a||0];return[c.n+c.v+'_'+q[0]+(1+Math.floor(T*16+c.ph)%2),q[1],q[2]]}
  if(k==='rest')return['dragonfly_rest',c.d,1];
  if(k==='hop')return['grasshopper_'+c.v+(c.st==='jump'?'_2':rub(c)),c.d,1];
  if(k==='water')return['strider_'+c.v,1,1];
  return['firefly_'+(c.v==='a'?'a':'b'),1,1]}
// at night a grasshopper sits and rubs its legs: three quick chirps, then a rest
const rub=c=>{if(dark<.5)return'_1';const q=(T+c.ph)%3.4;return q<1.5&&q%.5<.36?(Math.floor(T*18)%2?'_3':'_4'):'_1'};
const stamp=(i,x,y,a,b)=>{g.save();g.translate(x,y);g.scale(a,b);g.drawImage(i,-(i.width>>1),-(i.height>>1));g.restore()};
const day=c=>c.k==='water'||c.k==='hop'||c.k==='rest';
function bugDraw(c){const[n,a,b]=look(c),i=P[n];stamp(i,Math.round(c.x),Math.round(c.y)-Math.round(c.z)-(c.k==='hop'?i.height-(i.height>>1):0),a,b)}
function bugShade(c){const[n,a,b]=look(c),i=SH[n],x=Math.round(c.x),y=Math.round(c.y);
  if(c.k==='rest')return;
  if(c.k==='water'){stamp(i,x+1,y+3,a,b);return}
  const lift=Math.min(8,c.z*.4);g.save();g.translate(x+1+Math.round(lift),y+Math.round(lift*.5));g.scale(a*.85,b*(c.k==='hop'?.5:.6));g.drawImage(i,-(i.width>>1),-(i.height>>1));g.restore()}
// ---- tumbleweeds roll with the wind, from west to east, and go round what is solid
const newRoll=(n,x)=>({x,y:[330,505,520][n%3]+ab(-14,14),z:0,v:0,t:R()*6,ph:R()*9,f:0});
function rollStep(c,dt){c.t+=dt;const gust=Math.max(.12,Math.sin(T*.45+c.ph)+.35),sp=46*gust;c.v+=(sp-c.v)*Math.min(1,dt*1.4);const x=c.x+c.v*dt;
  if(x>1010){Object.assign(c,newRoll(Math.floor(R()*3),12));return}
  if(blocked(x,c.y,8)&&x>30)c.y+=(c.y>400?-1:1)*30*dt;else c.x=x;c.f+=c.v*dt/5.2;c.z=Math.abs(Math.sin(c.x*.06+c.ph))*Math.min(7,c.v*.12)}
function person(){const f=me.m?Math.floor(me.p)%4:0,x=Math.round(me.x),y=Math.round(me.y);
  mg.globalCompositeOperation='source-over';mg.globalAlpha=1;mg.setTransform(1,0,0,1,0,0);mg.clearRect(0,0,12,18);
  if(me.f<0){mg.translate(12,0);mg.scale(-1,1)}mg.drawImage(I.me,f*12,0,12,18,0,0,12,18);mg.setTransform(1,0,0,1,0,0);
  mg.globalCompositeOperation='source-atop';mg.globalAlpha=DARK*(1-dark);mg.drawImage(crownCv,-(x-6),-(y-18));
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
const wave=(x,y)=>calm?0:Math.sin(T*1.7-x*.021-y*.012+Math.sin(y*.03)*.8)>.62?1:0;    // a gust that travels over the plain
function draw(){const vw=1920/zoom,vh=1080/zoom;
  cx=vw>D.W?(D.W-vw)/2:Math.max(0,Math.min(D.W-vw,me.x-vw/2));cy=vh>D.H?(D.H-vh)/2:Math.max(0,Math.min(D.H-vh,me.y-8-vh/2));cx=Math.round(cx*zoom)/zoom;cy=Math.round(cy*zoom)/zoom;
  g.setTransform(1,0,0,1,0,0);g.globalAlpha=1;g.fillStyle='#5a5a34';g.fillRect(0,0,1920,1080);g.setTransform(zoom,0,0,zoom,-cx*zoom,-cy*zoom);g.imageSmoothingEnabled=false;
  const inn=c=>c.x>cx-20&&c.x<cx+vw+20&&c.y>cy-20&&c.y<cy+vh+45,awake=c=>c.k!=='fire'&&(dark<.5||day(c));
  g.drawImage(GR,0,0);
  const seen=bugs.filter(c=>inn(c)&&awake(c)),rl=pick.tumble==='y'?rolls.filter(inn):[];
  g.strokeStyle='#cfe6e0';g.lineWidth=1;for(const c of seen)if(c.k==='water'&&c.r<9&&c.v!=='c'){g.globalAlpha=.5*(1-c.r/9);g.beginPath();g.ellipse(Math.round(c.x)+.5,Math.round(c.y)+.5,4+c.r,(4+c.r)*.6,0,0,7);g.stroke()}
  g.globalAlpha=DARK*(1-dark);if(dark<.98)g.drawImage(shadeCv,0,0);                                  // no sun, no shadows
  g.fillStyle='#000';g.beginPath();g.ellipse(Math.round(me.x)+1,Math.round(me.y)+.5,6,2,0,0,7);g.fill();
  for(const c of rl){g.beginPath();g.ellipse(Math.round(c.x)+2+c.z*.4,Math.round(c.y)+.5,6.5-c.z*.2,2.2,0,0,7);g.fill()}for(const c of seen)bugShade(c);g.globalAlpha=1;
  const pc=p=>dark>.5?p.o:p.c,see=live.filter(p=>p.x<cx+vw+1&&p.x+p.c.width>cx&&p.y<cy+vh&&p.y+p.c.height>cy);
  for(const p of see)if(p.low)g.drawImage(pc(p),p.x,p.y);
  const mv=[{s:me.y,f:person},...rl.map(c=>({s:c.y,f:()=>g.drawImage(TW[Math.floor(c.f)%4],Math.round(c.x)-7,Math.round(c.y-c.z)-13)})),...seen.map(c=>({s:c.y+(c.z>3?12:c.k==='rest'?1:0),f:()=>bugDraw(c)}))].sort((p,q)=>p.s-q.s);let n=0;
  for(const p of see){if(p.low)continue;while(n<mv.length&&mv[n].s<p.s)mv[n++].f();
    if(p.tall&&me.y<p.s&&me.y>p.y+6&&me.x>p.x+4&&me.x<p.x+p.c.width-4)g.globalAlpha=.45;
    if(p.wind&&wave(p.x,p.s)){const h=p.c.height,w=p.c.width,t=Math.ceil(h*.5);g.drawImage(pc(p),0,0,w,t,p.x+1,p.y,w,t);g.drawImage(pc(p),0,t,w,h-t,p.x,p.y+t,w,h-t)}else g.drawImage(pc(p),p.x,p.y);g.globalAlpha=1}
  while(n<mv.length)mv[n++].f();
  if(dark>.01){g.globalAlpha=dark*.62;g.fillStyle='#0d1736';g.fillRect(cx,cy,vw,vh);
    for(const c of bugs)if(c.k==='fire'&&inn(c)){const q=Math.max(0,Math.sin(T*6.28/c.w+c.ph))**2,r=c.v==='a'?11:17;g.globalAlpha=dark*(.12+.88*q);g.globalCompositeOperation='lighter';g.drawImage(GL,c.x-r,c.y-c.z-r,2*r,2*r);g.globalCompositeOperation='source-over';g.globalAlpha=dark*(.35+.65*q);bugDraw(c)}g.globalAlpha=1}}
function frame(ms){requestAnimationFrame(frame);const t=ms/1000,dt=Math.min(.05,t-last);last=t;T+=dt;dark+=((night?1:0)-dark)*Math.min(1,dt*2.5);step(dt);for(const c of bugs)live1(c,dt);for(const c of rolls)rollStep(c,dt);draw()}
const MOVE=/^(Key[WASD]|Arrow|Shift)/;
const inView=()=>{const r=cv.getBoundingClientRect();return r.bottom>120&&r.top<innerHeight-120};
addEventListener('keydown',e=>{if(e.ctrlKey||e.metaKey||e.altKey||!MOVE.test(e.code)||!inView())return;keys[e.code]=true;if(e.code.startsWith('Arrow'))e.preventDefault()});
addEventListener('keyup',e=>keys[e.code]=false);addEventListener('blur',()=>{for(const k in keys)keys[k]=false});
cv.onpointerdown=cv.onpointermove=e=>{if(e.type==='pointerdown'||hold)hold=[e.offsetX/cv.clientWidth*1920,e.offsetY/cv.clientHeight*1080]};
addEventListener('pointerup',()=>hold=null);addEventListener('pointercancel',()=>hold=null);
const PL=['red','beard','mound','velvet','tumble'],set=(k,v)=>{pick[k]=v;if(k==='tumble')return;PL.includes(k)?rebuild():hatch()};
const btn=(id,t,f)=>{const b=document.createElement('button');b.type='button';b.textContent=t;b.onclick=()=>{f(b);b.blur()};document.getElementById(id).append(b);return b};
const say=v=>({m:'mixed',n:'none',y:'yes'})[v]||v.toUpperCase();
const nb=btn('go','Make it night',b=>{night=!night;b.textContent=night?'Make it day':'Make it night'});
const lv=n=>{level=Math.max(1,Math.min(10,level+n));rebuild();amount.textContent='Amount of plants: '+level+' of 10'};
btn('go','Fewer plants',()=>lv(-1));btn('go','More plants',()=>lv(1));const amount=document.createElement('b');amount.className='amount';amount.setAttribute('role','status');amount.textContent='Amount of plants: 7 of 10';document.getElementById('go').append(amount);
const Z=[1.5,3,6];btn('go','Closer',()=>zoom=Z[Math.min(2,Z.indexOf(zoom)+1)]);btn('go','Further away',()=>zoom=Z[Math.max(0,Z.indexOf(zoom)-1)]);
const go=(x,y)=>{me.x=x;me.y=y};btn('go','Go to the termite mounds',()=>go(262,196));btn('go','Go to the lake',()=>go(1052,415));btn('go','Go to the open plain',()=>go(600,560));
for(const[id,q,L]of[['plants','mabc',[['red','Red grass'],['beard','Beard grass'],['mound','Termite mound']]],['insects','mabcn',[['gold','Gold butterfly'],['blue','Blue butterfly'],['white','White butterfly'],['hop','Grasshopper'],['drag','Blue dragonfly'],['damsel','Damselfly'],['water','Water insects'],['fire','Fireflies']]]])
  for(const[k,n]of L)btn(id,n+': mixed',b=>{let s=k==='fire'?'mabn':q;const v=s[s.indexOf(pick[k])+1]||s[0];set(k,v);b.textContent=n+': '+say(v);if(k==='fire'&&!night)nb.click()});
for(const[id,k,n]of[['plants','velvet','Velvet leaf'],['plants','tumble','Tumbleweed'],['insects','other','Other dragonflies']])btn(id,n+': yes',b=>{set(k,pick[k]==='y'?'n':'y');b.textContent=n+': '+(pick[k]==='y'?'yes':'no')});
(async()=>{I.me=await pic(D.me);{const c=mk(D.W,D.H),q=c.getContext('2d');q.drawImage(await pic(D.nogo),0,0);nogo=q.getImageData(0,0,D.W,D.H).data}
  await Promise.all([...Object.entries(D.spr).map(async([k,v])=>I[k]={i:await pic(v[0]),s:await pic(v[1]),x:v[2],y:v[3]}),...Object.entries(B.pic).map(async([k,v])=>{const i=P[k]=await pic(v),c=SH[k]=mk(i.width,i.height),q=c.getContext('2d');q.drawImage(i,0,0);q.globalCompositeOperation='source-in';q.fillRect(0,0,99,99)}),...B.tumble.map(async(v,n)=>TW[n]=await pic(v)),(async()=>GR=await pic('ground.png'))()]);
  GL=mk(40,40);{const q=GL.getContext('2d'),r=q.createRadialGradient(20,20,1,20,20,20);r.addColorStop(0,'rgba(246,244,140,.75)');r.addColorStop(.35,'rgba(214,226,96,.28)');r.addColorStop(1,'rgba(180,210,80,0)');q.fillStyle=r;q.fillRect(0,0,40,40)}
  rolls=[newRoll(1,470),newRoll(0,330),newRoll(2,60)];rebuild();hatch();
  window.M={me,level:n=>lv(n-level),bugs:()=>bugs,rolls,live:()=>live,pick,set,draw,zoom:z=>zoom=z,night:v=>{night=v;dark=v?1:0},blocked,water,keys,go};requestAnimationFrame(frame)})().catch(e=>{console.error(e);document.getElementById('how').textContent='The plain did not load. Please reload the page.'});
}
