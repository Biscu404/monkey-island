const {chromium}=require('playwright');(async()=>{const b=await chromium.launch({args:['--mute-audio']});const p=await b.newPage({viewport:{width:1280,height:720}});
p.on('pageerror',e=>console.log('ERR',e.message));await p.goto('http://127.0.0.1:8791/');await p.waitForFunction('window.M',{timeout:20000});await p.addStyleTag({content:'#bar{display:none!important}'});
for(const a of JSON.parse(process.argv[2])){await p.evaluate(a=>{if(a.f!==undefined)return M.go(a.f)},a);await p.evaluate(a=>M.set(a.x,a.y,a.z||3,a.p??true,a.r??true),a);await p.waitForTimeout(700);await p.screenshot({path:'D:/Monkey Island/art-lab/forests/check/'+a.n+'.png'})}
await b.close()})()
