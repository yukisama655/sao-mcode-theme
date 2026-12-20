const fs=require('fs');
const PORT=process.argv[2], PAGE=process.argv[3], OUT=process.argv[4];
const sleep=ms=>new Promise(r=>setTimeout(r,ms));
async function main(){
 let ver=null;
 for(let i=0;i<40;i++){try{ver=await (await fetch('http://127.0.0.1:'+PORT+'/json/version')).json();break;}catch(e){await sleep(500);}}
 if(!ver){console.log('EDGE_NOT_READY');process.exit(2);}
 const ws=new WebSocket(ver.webSocketDebuggerUrl);
 let id=0;const pending=new Map();
 await new Promise(res=>ws.addEventListener('open',res));
 ws.addEventListener('message',ev=>{const m=JSON.parse(ev.data);if(m.id&&pending.has(m.id)){pending.get(m.id)(m);pending.delete(m.id);}});
 const send=(method,params={},sessionId)=>new Promise(res=>{const i=++id;pending.set(i,res);ws.send(JSON.stringify({id:i,method,params,sessionId}));});
 const created=await send('Target.createTarget',{url:'about:blank'});
 const targetId=created.result.targetId;
 const att=await send('Target.attachToTarget',{targetId,flatten:true});
 const sid=att.result.sessionId;
 await send('Runtime.enable',{},sid);
 await send('Page.enable',{},sid);
 await send('Emulation.setDeviceMetricsOverride',{width:800,height:450,deviceScaleFactor:1,mobile:false},sid);
 await send('Emulation.setEmulatedMedia',{features:[{name:'prefers-reduced-motion',value:'reduce'}]},sid);
 await send('Page.navigate',{url:PAGE},sid);
 await sleep(1200);
 const a=await send('Page.captureScreenshot',{format:'png'},sid);
 fs.writeFileSync(OUT+'_rm_a.png',Buffer.from(a.result.data,'base64'));
 await sleep(2200);
 const b=await send('Page.captureScreenshot',{format:'png'},sid);
 fs.writeFileSync(OUT+'_rm_b.png',Buffer.from(b.result.data,'base64'));
 console.log('shots done');
 await send('Target.closeTarget',{targetId});
 ws.close();
}
main();