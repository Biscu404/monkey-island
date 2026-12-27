{ // walk over the first hills: the ground, the pictures and the walls are the game's own files
const D=WALK,cv=document.getElementById('c'),g=cv.getContext('2d'),keys={},me={x:0,y:0,f:1,p:0,m:false},$=i=>document.getElementById(i);
const pic=u=>new Promise((r,n)=>{const i=new Image();i.onload=()=>r(i);i.onerror=n;i.src=u}),P={};
const SPOT={table:['table',1530,1215],side:['table',2850,790],back:['table',1750,270],bank:['table',290,1455],rocky:['rocky',800,850],soft:['soft',420,720]};
const Z=[.43,.8,1.4,2.22,3,4],R=4,size=()=>Math.max(Z[zi],cv.width/cur.w,cv.height/cur.h);let zi=4,place,cur=null,man,last=0,hold=null,cx=0,cy=0,loading=0;
async function load(n){if(!P[n]){const[a,r,t,w]=await Promise.all([n+'.webp',n+'_roof.webp',n+'_trees.webp',D[n].walk].map(pic)),c=document.createElement('canvas');c.width=a.width;c.height=a.height;
  const q=c.getContext('2d',{willReadFrequently:true});q.drawImage(w,0,0);P[n]={g:a,r,t,m:q.getImageData(0,0,a.width,a.height).data,w:a.width,h:a.height,trees:[...D[n].trees].sort((p,q)=>p[7]-q[7])}}return P[n]}
async function go(k){const id=++loading,[n,x,y]=SPOT[k],p=await load(n);if(id!==loading)return;cur=p;place=n;me.x=x;me.y=y;for(const b of $('go').children)b.setAttribute('aria-pressed',b.dataset.k===k)}
const at=(c,x,y,i)=>c.m[(Math.round(y)*c.w+Math.round(x))*4+i]>127;
function blocked(x,y){const c=cur;if(x<10||y<20||x>c.w-10||y>c.h-8)return true;
  for(const[a,b]of[[0,0],[-R,0],[R,0],[0,-R],[0,R],[-3,-3],[3,-3],[-3,3],[3,3]])if(at(c,x+a,y+b,0))return true;
  for(const t of c.trees){const r=t[8]==='trunk'?9:4;if(Math.abs(x-t[6])<r+R&&((x-t[6])/(r+R))**2+((y-t[7])/(r*.5+R))**2<1)return true}return false}
const slow=()=>at(cur,me.x,me.y,1);
function step(dt){let dx=(keys.KeyD||keys.ArrowRight?1:0)-(keys.KeyA||keys.ArrowLeft?1:0),dy=(keys.KeyS||keys.ArrowDown?1:0)-(keys.KeyW||keys.ArrowUp?1:0);
  if(hold){const s=size();dx=hold[0]/s+cx-me.x;dy=hold[1]/s+cy-me.y+8;if(Math.hypot(dx,dy)<5)dx=dy=0}
  me.m=!!(dx||dy);if(!me.m)return;
  const pace=(slow()?.6:1)*(keys.ShiftLeft||keys.ShiftRight?1.35:1),n=Math.ceil(dt*pace*86.5),l=Math.hypot(dx,dy),d=dt*pace*86.5/n;dx=dx/l*d;dy=dy/l*d;
  for(let i=0;i<n;i++){const a=Math.abs(dx),b=Math.abs(dy);
    if(!blocked(me.x+dx,me.y))me.x+=dx;else if(b<a*.3){if(!blocked(me.x+dx*.3,me.y+a))me.y+=a;else if(!blocked(me.x+dx*.3,me.y-a))me.y-=a}
    if(!blocked(me.x,me.y+dy))me.y+=dy;else if(a<b*.3){if(!blocked(me.x+b,me.y+dy*.3))me.x+=b;else if(!blocked(me.x-b,me.y+dy*.3))me.x-=b}}
  if(Math.abs(dx)>.1*d)me.f=dx;me.p+=dt*pace*8}
function person(){const f=me.m?Math.floor(me.p)%4:0,x=Math.round(me.x),y=Math.round(me.y);g.save();g.translate(x,y-18);if(me.f<0)g.scale(-1,1);g.drawImage(man,f*12,0,12,18,-6,0,12,18);g.restore()}
function draw(){const s=size(),vw=cv.width/s,vh=cv.height/s,c=cur;
  cx=Math.round(Math.max(0,Math.min(c.w-vw,me.x-vw/2))*s)/s;cy=Math.round(Math.max(0,Math.min(c.h-vh,me.y-8-vh/2))*s)/s;
  g.setTransform(s,0,0,s,-cx*s,-cy*s);g.imageSmoothingEnabled=s<2;const X=Math.floor(cx),Y=Math.floor(cy),W=Math.min(c.w-X,Math.ceil(vw)+1),H=Math.min(c.h-Y,Math.ceil(vh)+1);
  g.drawImage(c.g,X,Y,W,H,X,Y,W,H);g.globalAlpha=.26;g.fillStyle='#000';g.beginPath();g.ellipse(Math.round(me.x)+1,Math.round(me.y)+.5,6,2,0,0,7);g.fill();g.globalAlpha=1;
  let put=false;for(const t of c.trees){if(!put&&t[7]>me.y){person();put=true}
    if(t[4]>cx+vw||t[4]+t[2]<cx||t[5]>cy+vh||t[5]+t[3]<cy)continue;
    if(put&&me.x>t[4]+4&&me.x<t[4]+t[2]-4&&me.y>t[5]+8&&me.y-14<t[5]+t[3])g.globalAlpha=.5;g.drawImage(c.t,t[0],t[1],t[2],t[3],t[4],t[5],t[2],t[3]);g.globalAlpha=1}
  if(!put)person();g.globalAlpha=.85;g.drawImage(c.r,X,Y,W,H,X,Y,W,H);g.globalAlpha=1}
function frame(ms){requestAnimationFrame(frame);const t=ms/1000,dt=Math.min(.05,t-last);last=t;if(cur){step(dt);draw()}}
const MOVE=/^(Key[WASD]|Arrow|Shift)/,inView=()=>{const r=cv.getBoundingClientRect();return r.bottom>120&&r.top<innerHeight-120};
addEventListener('keydown',e=>{if(e.ctrlKey||e.metaKey||e.altKey||!MOVE.test(e.code)||!inView())return;keys[e.code]=true;if(e.code.startsWith('Arrow'))e.preventDefault()});
addEventListener('keyup',e=>keys[e.code]=false);addEventListener('blur',()=>{for(const k in keys)keys[k]=false});
cv.onpointerdown=cv.onpointermove=e=>{if(e.type==='pointerdown'||hold)hold=[e.offsetX/cv.clientWidth*cv.width,e.offsetY/cv.clientHeight*cv.height]};
addEventListener('pointerup',()=>hold=null);addEventListener('pointercancel',()=>hold=null);
const oops=e=>{console.error(e);$('how').textContent='The hills did not load. Please reload the page.'};
for(const b of $('go').children)b.onclick=()=>{b.blur();go(b.dataset.k).catch(oops)};
const zoom=n=>{zi=Math.max(0,Math.min(5,zi+n));$('near').disabled=zi===5;$('far').disabled=zi===0};$('all').onclick=e=>{zoom(-5);e.target.blur()};$('near').onclick=e=>{zoom(1);e.target.blur()};$('far').onclick=e=>{zoom(-1);e.target.blur()};
(async()=>{man=await pic(D.me);await go('table');window.M={me,go,blocked,slow,keys,zoom,draw,cur:()=>cur,place:()=>place};requestAnimationFrame(frame)})().catch(oops);
}
