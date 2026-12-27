{
const $=i=>document.getElementById(i),c=$('c'),m=$('man'),E=makeEngine(c);
const STY=[['Today','What is in the game now.',0],
 ['Five stages','Five steps from one ground to the next, with a few patches.',5],
 ['Six stages','The same border and patches in six steps.',6],
 ['Seven stages','The same border and patches in seven steps.',7],
 ['Nine stages','The same border and patches in nine steps, the softest one.',9]];
const PL=[['stone_sand','Stone and sand',-420,-300],['three','Stone, meadow, forest',-150,-150],['burnt','Dry grass, pines, ash',-350,-350],['plate','Every pair',0,0]];
const ZO=[['Near',2],['Normal',1.5],['Far',1.11],['Map view',.35]];
let st=4,pl=0,zo=1,grey=0,x,y,face=0,walk=0,keys={},drag=null,last=0;
const base=()=>PL[pl][0]=='plate'?[5021,4303]:SCENES[PL[pl][0]];
const go=i=>{pl=i;const b=base();x=b[0]+PL[i][2];y=b[1]+PL[i][3];if(PL[i][0]=='plate'&&st==0)st=2;show()};
const btn=(box,txt,f)=>{const b=document.createElement('button');b.textContent=txt;b.onclick=()=>{f();b.blur()};$(box).append(b);return b};
const bs=STY.map((s,i)=>btn('gs',['Today','5 stages','6 stages','7 stages','9 stages'][i],()=>{st=i;show()})),bp=PL.map((s,i)=>btn('gp',s[1],()=>go(i))),bz=ZO.map((s,i)=>btn('gz',s[0],()=>{zo=i;show()}));
const bg=btn('gz','Without colour',()=>{grey^=1;show()});
function show(){const plate=PL[pl][0]=='plate';bs[0].disabled=plate;bs[0].style.opacity=plate?.4:1;
 [[bs,st],[bp,pl],[bz,zo]].forEach(([a,n])=>a.forEach((b,i)=>b.setAttribute('aria-pressed',i==n)));bg.setAttribute('aria-pressed',!!grey);
 c.className=m.className=grey?'grey':'';
 $('say').children[0].textContent=STY[st][0];$('say').children[1].textContent=(plate?'Test ground: every kind of ground in every other. ':'')+STY[st][1]+' Walk with WASD or drag. Keys 0, 5, 6, 7 and 9 switch the border.'+(st?' Cloud shadows are left out here, so you see only the ground.':'')+'';dirty=1}
let dirty=1;const man=new Image();man.src=A.man;
function frame(t){requestAnimationFrame(frame);const dt=Math.min(.05,(t-last)/1000);last=t;
 let dx=(keys.d||keys.arrowright?1:0)-(keys.a||keys.arrowleft?1:0),dy=(keys.s||keys.arrowdown?1:0)-(keys.w||keys.arrowup?1:0);
 const r=window.devicePixelRatio||1,W=Math.round($('view').clientWidth*r),H=Math.round($('view').clientHeight*r);
 if(c.width!=W||c.height!=H){c.width=m.width=W;c.height=m.height=H;dirty=1}
 if(dx||dy){const l=Math.hypot(dx,dy),v=173*(keys.shift?1.35:1)*(ZO[zo][1]<1?4:1);x+=dx/l*v*dt;y+=dy/l*v*dt;if(dx)face=dx<0?1:0;walk+=dt*8;dirty=1}else if(walk){walk=0;dirty=1}
 if(!dirty)return;dirty=0;
 const z=ZO[zo][1]*Math.max(1,H/1080>1?H/1080:1),b=base(),hw=PL[pl][0]=='plate'?5000:1800,hh=PL[pl][0]=='plate'?4300:1400;
 const lim=(v,o,h,s)=>s>=h*2?o:Math.max(o-h+s/2,Math.min(o+h-s/2,v));
 x=Math.max(b[0]-hw+20,Math.min(b[0]+hw-20,x));y=Math.max(b[1]-hh+60,Math.min(b[1]+hh-10,y));
 const cx=lim(x,b[0],hw,W/z),cy=lim(y,b[1],hh,H/z);
 E.draw(PL[pl][0],STY[st][2],cx,cy,z);
 const g=m.getContext('2d');g.clearRect(0,0,W,H);g.imageSmoothingEnabled=false;const f=face*8+(walk?Math.floor(walk)%8:0),k=2*z;
 g.drawImage(man,f*20,0,20,40,(x-cx)*z+W/2-10*k,(y-cy)*z+H/2-30*k,20*k,40*k);}
addEventListener('keydown',e=>{const k=e.key.toLowerCase();if('05679'.includes(k)&&!(k=='0'&&PL[pl][0]=='plate')){st=STY.findIndex(s=>s[2]==+k);show()}keys[k]=1;if(k.startsWith('arrow'))e.preventDefault()});
addEventListener('keyup',e=>{keys[e.key.toLowerCase()]=0});addEventListener('blur',()=>keys={});
$('view').addEventListener('pointerdown',e=>{drag=[e.clientX,e.clientY];$('view').setPointerCapture(e.pointerId)});
$('view').addEventListener('pointermove',e=>{if(!drag)return;const r=(window.devicePixelRatio||1)/ZO[zo][1];x-=(e.clientX-drag[0])*r;y-=(e.clientY-drag[1])*r;drag=[e.clientX,e.clientY];dirty=1});
$('view').addEventListener('pointerup',()=>drag=null);
if(!E)$('say').children[0].textContent='This browser cannot draw the page (it needs WebGL 2).';
else{go(0);Promise.all([E.ready,man.decode()]).then(()=>{window.ok=1;requestAnimationFrame(frame)});}
}
