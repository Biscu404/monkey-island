const {spawn}=require('child_process'),fs=require('fs'),dir=process.argv[2],prof=dir+'/chrome-profile',port=9371,sl=ms=>new Promise(r=>setTimeout(r,ms));
const ch=spawn('C:/Program Files/Google/Chrome/Application/chrome.exe',['--headless=new','--no-first-run','--mute-audio',`--remote-debugging-port=${port}`,`--user-data-dir=${prof}`,'--window-size=1300,900','about:blank'],{stdio:'ignore'});
(async()=>{let L;for(let i=0;i<40&&!L;i++){await sl(250);try{L=(await(await fetch(`http://127.0.0.1:${port}/json`)).json()).find(t=>t.type==='page')}catch{}}
const ws=new WebSocket(L.webSocketDebuggerUrl);await new Promise(r=>ws.onopen=r);let id=0;const W={},err=[];
ws.onmessage=m=>{const d=JSON.parse(m.data);if(d.id)W[d.id](d);else if(d.method==='Runtime.exceptionThrown')err.push(d.params.exceptionDetails.exception?.description||d.params.exceptionDetails.text);else if(d.method==='Runtime.consoleAPICalled'&&d.params.type==='error')err.push(JSON.stringify(d.params.args.map(a=>a.description||a.value)))};
const S=(method,params={})=>new Promise(r=>{W[++id]=r;ws.send(JSON.stringify({id,method,params}))});
const E=async x=>{const q=await S('Runtime.evaluate',{expression:x,awaitPromise:true,returnByValue:true});if(q.result.exceptionDetails)err.push(q.result.exceptionDetails.exception.description);return q.result.result.value};
const size=(w,h)=>S('Emulation.setDeviceMetricsOverride',{width:w,height:h,deviceScaleFactor:1,mobile:w<500});
const png=async(n,clip)=>fs.writeFileSync(`${dir}/${n}.png`,Buffer.from((await S('Page.captureScreenshot',{format:'png',...(clip?{clip:{...clip,scale:1},captureBeyondViewport:true}:{})})).result.data,'base64'));
const shot=async n=>{await E("document.getElementById('c').scrollIntoView()");await png('s_'+n)};
const key=async(code,ms)=>{await E(`dispatchEvent(new KeyboardEvent('keydown',{code:'${code}'}))`);await sl(ms);await E(`dispatchEvent(new KeyboardEvent('keyup',{code:'${code}'}))`)};
await S('Runtime.enable');await S('Page.enable');await size(1300,900);const url='file:///D:/Monkey%20Island/art-lab/flora/gold-plains-opus/page/index.html';
const load=async()=>{await S('Page.navigate',{url});for(let i=0;i<80;i++){await sl(200);if(await E('!!window.M'))return true}return false};
const r={loaded:await load()};await E("document.getElementById('c').scrollIntoView()");await sl(1500);await shot('start').catch(e=>r.taint=1);
r.x0=await E('M.me.x');await key('KeyD',700);r.x1=await E('M.me.x');r.solid=await E('[M.blocked(150,175),M.blocked(1300,450),M.blocked(560,400)]');
await E('M.go(1000,415)');await key('KeyD',2500);r.lake=await E('[M.me.x,M.me.y,M.water(M.me.x,M.me.y)]');await shot('lake').catch(()=>{});
await E('M.go(150,230)');await key('KeyW',1200);r.mound=await E('[M.me.x,M.me.y]');
await E('M.go(262,196)');await sl(300);await shot('mounds').catch(()=>{});await E('M.go(600,560)');await sl(300);await shot('red').catch(()=>{});
r.moved=await E("(async()=>{const a=M.bugs().map(c=>[c.x,c.y]);await new Promise(r=>setTimeout(r,2500));const n={};M.bugs().forEach((c,i)=>{const q=(n[c.k]??=[0,0]);q[1]++;if(Math.hypot(c.x-a[i][0],c.y-a[i][1])>2)q[0]++});return n})()");
r.onLand=await E("M.bugs().filter(c=>c.k==='water'&&!M.water(c.x,c.y)).length");r.rolls=await E('M.rolls.map(c=>[c.x|0,c.y|0])');
r.hop=await E("(async()=>{const h=M.bugs().find(c=>c.k==='hop'&&c.st==='sit');M.go(h.x+8,h.y+4);await new Promise(r=>setTimeout(r,150));return h.st})()");
r.fps=await E('(async()=>{let n=0,t=performance.now();while(performance.now()-t<2000){await new Promise(requestAnimationFrame);n++}return n/2})()');
r.drawMs=await E('(()=>{const t=performance.now();for(let i=0;i<30;i++)M.draw();document.title;return(performance.now()-t)/30})()');
r.levels=[];for(const n of[1,4,7,10]){await E(`M.level(${n})`);r.levels.push(await E('M.live().length'))}
await E('M.level(4);M.go(560,400);M.zoom(1.5)');await sl(300);await shot('level4');await E('M.level(1)');await sl(200);await shot('level1');await E('M.level(4);M.zoom(3)');
await E('M.go(1035,560);M.night(true)');await sl(700);await shot('night').catch(()=>{});
r.nightHops=await E("(async()=>{let j=0;for(let i=0;i<40;i++){j+=M.bugs().filter(c=>c.k==='hop'&&c.st==='jump'&&Math.hypot(c.x-M.me.x,c.y-M.me.y)>60).length;await new Promise(r=>setTimeout(r,100))}return j})()");
r.nightNear=await E("(async()=>{const h=M.bugs().find(c=>c.k==='hop'&&c.st==='sit');M.go(h.x+8,h.y+4);await new Promise(r=>setTimeout(r,150));return h.st})()");
await E("(()=>{M.go(420,600)})()");await sl(400);await shot('night_red').catch(()=>{});await E('M.night(false)');await sl(600);await shot('day_red').catch(()=>{});await E('M.night(true)');
r.labels=await E("(()=>{const b=[...document.querySelectorAll('.bar button')];for(const x of b)for(let i=0;i<5;i++)x.click();return b.map(x=>x.textContent).join(' | ')})()");
r.broken=await E('[...document.images].filter(i=>!i.naturalWidth).length');
const h=await E('document.documentElement.scrollHeight');await png('full',{x:0,y:0,width:1300,height:Math.min(h,9000)});
await size(390,844);r.again=await load();await sl(500);r.phoneWidth=await E('document.documentElement.scrollWidth');await png('phone');r.err=err;console.log(JSON.stringify(r,null,1));
await S('Browser.close');await sl(2500);try{fs.rmSync(prof,{recursive:true,force:true,maxRetries:5,retryDelay:400})}catch{};process.exit()})().catch(e=>{console.log(e);ch.kill();process.exit(1)})
