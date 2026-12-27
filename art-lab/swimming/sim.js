// How it plays: 200 swimmers per habit, 50 s of strength from the edge of the deep water. node sim.js
const {push,SW}=require('./swirls.js');const C=(x,y)=>x-60*Math.sin(y/430)-26*Math.sin(y/170+1);
if(process.argv[2])Object.assign(SW,JSON.parse(process.argv[2]));
const sp=d=>173*(.25+.75*Math.exp(-Math.max(0,d)/460));
// how often a swim from the shallows to the dark water shows a small one (the game's normal view, 1280 x 720 units)
{let met=0,N=6000;const {swirlsNear}=require('./swirls.js');for(let k=0;k<N;k++){let x=350,y=k*911,hit=0;for(let t=0;t<30&&!hit;t+=2){x+=2*sp(x);if(swirlsNear(x,y,640,360,k*41+t,x=>x).some(s=>s.small))hit=1}met+=hit}console.log('small one on the screen in',(met/N*100).toFixed(2)+'% of swims')}
// the invisible squares: 300 swimmers who start in the middle water
for(const [name,from,dir] of [['hold still at 1500',1500,0],['hold still at 1250',1250,0],['swim home from 1200',1200,-1],['swim home from 1400',1400,-1],['swim home from 1600',1600,-1],['swim out from 900',900,1]]){let deep=0,home=0,T=[],flips=0;
 for(let k=0;k<300;k++){const y0=k*137;let y=y0,x=from+60*Math.sin(y/430)+26*Math.sin(y/170+1),was=0,end=0;
  for(let t=0;t<50;t+=1/30){const d=C(x,y),p=push(x,y,k*3.7+t,C);if(d<1750&&Math.abs(p[0])>8){const s=Math.sign(p[0]);if(was&&s!=was)flips++;was=s}
   x+=(dir*sp(d)+p[0])/30;y+=p[1]/30;if(C(x,y)>1800){deep++;if(dir>0)T.push(t);end=1;break}if(dir<1&&C(x,y)<1000){home++;if(dir<0)T.push(t);end=1;break}}}
 T.sort((a,b)=>a-b);console.log(name.padEnd(22),'ends deep',(deep/3).toFixed(0)+'%','back in calm water',(home/3).toFixed(0)+'%','median',(T[T.length>>1]||0).toFixed(0)+'s','changes of direction',(flips/300).toFixed(1))}
for(const habit of ['out then home at 5s','home','nothing','always out']){let back=0,T=[],far=0,turns=0,v=0,vn=0,vm=0,shoreT=0;
 for(let k=0;k<200;k++){let start=habit=='always out'||habit[0]=='o'?1750:1750+250+(k%5)*100,y=k*137,x=start+C(0,0)*-1+60*Math.sin(y/430)+26*Math.sin(y/170+1),t0=k*3.7,seen=habit[0]!='o',done=0,la=null,ang=0;
  for(let t=0;t<(habit[0]=="a"?200:45);t+=1/30){const d=C(x,y);const dir=habit=='nothing'?0:habit=='home'||(habit[0]=='o'&&t>5)?-1:1;const p=push(x,y,t0+t,C);const s=sp(d);
   x+=(dir*s+p[0])/30;y+=p[1]/30;far=Math.max(far,C(x,y)-1750);const l=Math.hypot(...p);if(d>1750){v+=l;vn++;vm=Math.max(vm,l)}
   const a=Math.atan2(p[1],p[0]);if(la!==null&&l>40){let q=a-la;q=Math.atan2(Math.sin(q),Math.cos(q));ang+=Math.abs(q)}la=a;
   if(C(x,y)<1765&&t>6&&habit!='always out'){back++;T.push(t);done=1;break}}
  turns+=ang/6.283}
 T.sort((a,b)=>a-b);console.log(habit.padEnd(22),'out of it in 45s',(back/2).toFixed(0)+'%','median',(T[T.length>>1]||0).toFixed(1)+'s','furthest',far.toFixed(0),'turns',(turns/200).toFixed(1),'push avg',(v/vn).toFixed(0),'max',vm.toFixed(0))}
