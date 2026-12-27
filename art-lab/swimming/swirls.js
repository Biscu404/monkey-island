// The currents of the deepest water. World units and seconds. Only the clock and whole numbers go in, so the server
// and every player work out the same swirls without sending anything.
const SW={from:1750, cell:270, rMin:130, rMax:190, lifeMin:7, lifeMax:13, grow:1.6, spin:360, drift:38, flat:.75, most:300,
  pull:4, pullMore:.045, calmFrom:900, calmTo:1300};
// 0..1 from four whole numbers (32-bit; in GDScript: multiply, then & 0xffffffff after every step)
function rnd(i,j,n,k){let h=(Math.imul(i,374761393)+Math.imul(j,668265263)+Math.imul(n,1274126177)+Math.imul(k,1103515245))>>>0;
  h=Math.imul(h^(h>>>13),1274126177)>>>0;return((h^(h>>>16))>>>0)/4294967296}
// the swirl of one square of the sea at time t, or null. coast(x,y) = units from the shore
function swirlOf(i,j,t,coast){const life=SW.lifeMin+(SW.lifeMax-SW.lifeMin)*rnd(i,j,0,1),clock=t+life*rnd(i,j,0,2),n=Math.floor(clock/life),age=clock-n*life;
  if(rnd(i,j,n,3)>.88)return null;
  const a=rnd(i,j,n,4)*6.2832,go=SW.drift*(age-life/2),R=SW.rMin+(SW.rMax-SW.rMin)*rnd(i,j,n,5);
  const x=(i+.2+.6*rnd(i,j,n,6))*SW.cell+Math.cos(a)*go,y=(j+.2+.6*rnd(i,j,n,7))*SW.cell+Math.sin(a)*go;
  const past=coast(x,y)-SW.from-R*.6;if(past<0)return null;
  const s=Math.min(1,age/SW.grow,(life-age)/SW.grow)*Math.min(1,past/120)*Math.max(0,Math.min(1,(SW.calmTo-(coast(x,y)-SW.from))/(SW.calmTo-SW.calmFrom)));
  return s<=0?null:{x,y,R,s,turn:rnd(i,j,n,8)<.5?-1:1,end:life-age,id:rnd(i,j,n,9)}}
function swirlsNear(x,y,wx,wy,t,coast){const out=[],c=SW.cell;
  for(let j=Math.floor((y-wy)/c)-1;j<=Math.floor((y+wy)/c)+1;j++)for(let i=Math.floor((x-wx)/c)-1;i<=Math.floor((x+wx)/c)+1;i++){const s=swirlOf(i,j,t,coast);if(s)out.push(s)}return out}
// how the water moves you at x, y (units a second)
function push(x,y,t,coast,list){const past=coast(x,y)-SW.from;if(past<=0)return[0,0];let vx=0,vy=0;const edge=Math.min(1,past/100);
  for(const s of list||swirlsNear(x,y,1,1,t,coast)){const dx=x-s.x,dy=(y-s.y)/SW.flat,l=Math.hypot(dx,dy)||1,r=l/s.R;if(r>1.5)continue;
    const f=(r<.65?r/.65:Math.max(0,(1.5-r)/.85))*s.s*SW.spin,out=s.end<2.2?.75:-.12;   // round and a little in; when it dies it throws you out
    vx+=(-dy/l*s.turn+dx/l*out)*f;vy+=(dx/l*s.turn+dy/l*out)*f*SW.flat}
  const l=Math.hypot(vx,vy);if(l>SW.most){vx*=SW.most/l;vy*=SW.most/l}
  const e=8,gx=coast(x+e,y)-coast(x-e,y),gy=coast(x,y+e)-coast(x,y-e),g=Math.hypot(gx,gy)||1,p=(SW.pull+SW.pullMore*past)*edge;
  return[vx*edge-gx/g*p,vy*edge-gy/g*p]}
if(typeof module!='undefined')module.exports={SW,push,swirlsNear,swirlOf,rnd};
