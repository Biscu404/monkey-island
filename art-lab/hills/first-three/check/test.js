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
await S('Runtime.enable');await S('Page.enable');await size(1300,900);const url=''+'file:///'+require('path').resolve(__dirname,'../page/index.html').replace(/\\/g,'/').replace(/ /g,'%20')+'';
const load=async()=>{await S('Page.navigate',{url});for(let i=0;i<100;i++){await sl(200);if(await E('!!window.M'))return true}return false};
const r={loaded:await load()};if(!r.loaded){console.log('NOT LOADED',err);ch.kill();process.exit(1)}
// pictures: at the four hills
for(const k of['table','side','back','rocky','soft','bank']){await E(`M.go('${k}')`);await sl(250);r[k]=await E('[M.place(),M.blocked(M.me.x,M.me.y)]');await shot(k)}
// can the top be reached, and only by the slopes? flood with the page's own walls, 2 pixels a step
const flood=`(k,from,to,shut)=>{const c=M.cur(),w=c.w>>1,h=c.h>>1,s=new Uint8Array(w*h),q=[from[0]>>1,from[1]>>1];s[(from[1]>>1)*w+(from[0]>>1)]=1;while(q.length){const y=q.pop(),x=q.pop();if(Math.abs(x-(to[0]>>1))<2&&Math.abs(y-(to[1]>>1))<2)return true;for(const[a,b]of[[1,0],[-1,0],[0,1],[0,-1]]){const X=x+a,Y=y+b;if(X<0||Y<0||X>=w||Y>=h||s[Y*w+X])continue;s[Y*w+X]=1;if(shut&&M.slowAt(X*2,Y*2))continue;if(!M.blocked(X*2,Y*2))q.push(X,Y)}}return false}`;
await E(`M.slowAt=(x,y)=>{const c=M.cur();return c.m[(y*c.w+x)*4+1]>127}`);
await E("M.go('table')");await sl(200);r.tableTop=await E(`[(${flood})(0,[1530,1215],[1700,700]),(${flood})(0,[1530,1215],[1700,700],1)]`);
await E("M.go('rocky')");await sl(200);r.rockyTop=await E(`[(${flood})(0,[800,850],[680,560]),(${flood})(0,[800,850],[680,560],1)]`);
// walk with the keys: into the rock, up a slope, over the bank and the soft hill
const walk=async(k,x,y,code,ms)=>{await E(`M.go('${k}')`);await sl(150);await E(`M.me.x=${x};M.me.y=${y}`);let slow=0;await E(`window.SL=0;window.TI=setInterval(()=>{if(M.slow())SL+=20},20)`);await key(code,ms);return E('(()=>{clearInterval(TI);return[Math.round(M.me.x),Math.round(M.me.y),SL]})()')};
r.intoRock=await walk('table',1700,1215,'KeyW',2500);r.upSlope=await walk('table',1583,1200,'KeyW',4000);r.rockySlope=await walk('rocky',800,850,'KeyW',3500);r.overSoft=await walk('soft',560,300,'KeyS',4000);r.overBank=await walk('bank',150,1440,'KeyW',1500);
r.fps=await E('(async()=>{let n=0,t=performance.now();while(performance.now()-t<1500){await new Promise(requestAnimationFrame);n++}return n/1.5})()');
await E('M.zoom(1)');await sl(200);await shot('near');for(const k of['table','rocky','soft']){await E(`M.go('${k}')`);await E('M.zoom(-5)');await sl(300);await shot('far_'+k)}await E('M.zoom(1)');await sl(200);await shot('far2');r.sideSlope=await walk('table',2850,745,'KeyA',4500);
await png('full',{x:0,y:0,width:1300,height:await E('document.documentElement.scrollHeight')});
await size(390,844);r.again=await load();await sl(400);r.phoneWidth=await E('document.documentElement.scrollWidth');await png('phone');r.err=err;console.log(JSON.stringify(r));
await S('Browser.close');await sl(1500);try{fs.rmSync(prof,{recursive:true,force:true,maxRetries:5,retryDelay:400})}catch{};process.exit()})().catch(e=>{console.log(e);ch.kill();process.exit(1)})
