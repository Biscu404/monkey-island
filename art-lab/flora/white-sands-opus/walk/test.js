// node walk/test.js : walks into things in a hidden Chrome and checks collision, reach and speed
const {spawn}=require('child_process'),fs=require('fs'),os=require('os'),path=require('path');const port=9377,dir=fs.mkdtempSync(path.join(os.tmpdir(),'ws-test-'));
const ch=spawn('C:/Program Files/Google/Chrome/Application/chrome.exe',['--headless','--remote-debugging-port='+port,'--user-data-dir='+dir,'--window-size=1280,720','file:///D:/Monkey%20Island/art-lab/flora/white-sands-opus/walk/index.html'],{stdio:'ignore'});
const w=ms=>new Promise(r=>setTimeout(r,ms));setTimeout(()=>{console.log('TIMEOUT');ch.kill();process.exit(1)},55000);
const inPage=async()=>{const D=[...document.scripts].map(s=>s.textContent).find(s=>s.includes('const D=')),d=JSON.parse(D.slice(D.indexOf('const D=')+8,D.indexOf(';\nconst cv')));
 const w=ms=>new Promise(r=>setTimeout(r,ms)),K=(c,t)=>dispatchEvent(new KeyboardEvent(t,{code:c})),out={solids:d.solid.length,start:[M.me.x,M.me.y]};
 out.walkThroughSolids=d.solid.filter(s=>!M.blocked(s[0],s[1])).length;
 const g=4,seen=new Set(),q=[[Math.round(M.me.x/g),Math.round(M.me.y/g)]];seen.add(q[0]+'');while(q.length){const[a,b]=q.pop();for(const[x,y]of[[a+1,b],[a-1,b],[a,b+1],[a,b-1]]){const k=x+','+y;if(!seen.has(k)&&!M.blocked(x*g,y*g)){seen.add(k);q.push([x,y])}}}
 let free=0;for(let x=0;x<350;x++)for(let y=0;y<225;y++)if(!M.blocked(x*g,y*g))free++;out.reach=seen.size+'/'+free;
 const go=async(s,n)=>{M.set(s[0]-s[2]-22,s[1]+.5,3,true);const f=M.me.x;K('KeyD','keydown');await w(900);K('KeyD','keyup');out[n]={from:Math.round(f-s[0]),to:Math.round(M.me.x-s[0]),dy:Math.round(M.me.y-s[1])};await w(60)};
 const near=k=>{const i=d.items.find(p=>p[0]===k);return d.solid.reduce((a,s)=>Math.hypot(s[0]-i[1]-15,s[1]-i[3])<Math.hypot(a[0]-i[1]-15,a[1]-i[3])?s:a)};
 await go(d.solid[16],'palm');for(const k of['rock_pile','salt_cushion_a','wild_spider_lily','driftwood_1','beach_shrub_1'])await go(near(k),k);
 M.set(1050,690,1.5,true);K('KeyS','keydown');await w(2600);K('KeyS','keyup');out.seaDepth=M.sea(M.me.x,M.me.y);
 for(const z of[3,1.5]){M.set(420,600,z,true);let n=0,s=performance.now();out['ms at zoom '+z]=await new Promise(r=>{const f=()=>++n<90?requestAnimationFrame(f):r(+((performance.now()-s)/90).toFixed(1));requestAnimationFrame(f)})}return out};
(async()=>{let t;for(let i=0;i<40&&!t;i++){await w(250);try{t=(await(await fetch(`http://127.0.0.1:${port}/json`)).json()).find(x=>x.type==='page')}catch{}}
 const s=new WebSocket(t.webSocketDebuggerUrl);await new Promise(r=>s.onopen=r);let id=0;const P={};s.onmessage=m=>{m=JSON.parse(m.data);if(m.id)P[m.id](m.result);else if(m.method==='Runtime.exceptionThrown')console.log('PAGE ERROR',m.params.exceptionDetails.exception?.description)};
 const c=(method,params={})=>new Promise(r=>{P[++id]=r;s.send(JSON.stringify({id,method,params}))});const ev=e=>c('Runtime.evaluate',{expression:e,awaitPromise:true,returnByValue:true});
 await c('Runtime.enable');for(let i=0;i<40&&!(await ev('!!window.M')).result.value;i++)await w(250);
 const r=await ev(`(${inPage})()`);console.log(r.exceptionDetails?r.exceptionDetails.exception.description:JSON.stringify(r.result.value,null,1));
 await ev('M.set(420,592,3,true)');await w(400);const p=await c('Page.captureScreenshot');fs.writeFileSync('D:/Monkey Island/art-lab/flora/white-sands-opus/check/w3.png',Buffer.from(p.data,'base64'));
 await c('Browser.close').catch(()=>{});process.exit(0)})();
