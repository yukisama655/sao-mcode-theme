const fs = require('fs');
const PORT = process.argv[2];
const PAGE = process.argv[3];
const MOCK = fs.readFileSync(process.argv[4], 'utf8');
const PAIRS = process.argv.slice(5).map(s => (s.indexOf('=') >= 0 ? s.split('=') : [s.replace('enter@',''), 'enter@' + s]));
const sleep = (ms) => new Promise(r => setTimeout(r, ms));
async function main() {
  let ver = null;
  for (let i = 0; i < 60; i++) {
    try { ver = await (await fetch('http://127.0.0.1:' + PORT + '/json/version')).json(); break; } catch (e) { await sleep(500); }
  }
  if (!ver) { console.log('EDGE_NOT_READY'); process.exit(2); }
  const ws = new WebSocket(ver.webSocketDebuggerUrl);
  let id = 0; const pending = new Map(); const logs = [];
  await new Promise(res => ws.addEventListener('open', res));
  ws.addEventListener('message', ev => {
    const m = JSON.parse(ev.data);
    if (m.id && pending.has(m.id)) { pending.get(m.id)(m); pending.delete(m.id); }
    else if (m.method === 'Runtime.consoleAPICalled') {
      const txt = (m.params.args || []).map(a => a.value !== undefined ? a.value : (a.description || a.type)).join(' ');
      logs.push('[console] ' + txt);
    }
    else if (m.method === 'Runtime.exceptionThrown') {
      logs.push('[exception] ' + JSON.stringify(m.params.exceptionDetails && m.params.exceptionDetails.text));
    }
  });
  const send = (method, params = {}, sessionId) => new Promise(res => { const i = ++id; pending.set(i, res); ws.send(JSON.stringify({ id: i, method, params, sessionId })); });
  const created = await send('Target.createTarget', { url: 'about:blank' });
  const targetId = created.result.targetId;
  const att = await send('Target.attachToTarget', { targetId, flatten: true });
  const sessionId = att.result.sessionId;
  await send('Runtime.enable', {}, sessionId);
  await send('Page.enable', {}, sessionId);
  await send('Emulation.setDeviceMetricsOverride', { width: 1920, height: 1080, deviceScaleFactor: 1, mobile: false }, sessionId);
  await send('Page.addScriptToEvaluateOnNewDocument', { source: MOCK }, sessionId);
  await send('Page.navigate', { url: PAGE }, sessionId);
  const t0 = Date.now();
  for (const [msStr, out] of PAIRS) {
    const target = Number(msStr);
    while (Date.now() - t0 < target) { await sleep(100); }
    if (String(out).startsWith('enter@')) {
      const ev = await send('Runtime.evaluate', { expression: "window.dispatchEvent(new KeyboardEvent('keydown',{key:'Enter',bubbles:true,cancelable:true}))" }, sessionId);
      console.log('ENTER at ' + msStr + 'ms');
      continue;
    }
    const r = await send('Page.captureScreenshot', { format: 'png' }, sessionId);
    if (r.result && r.result.data) { fs.writeFileSync(out, Buffer.from(r.result.data, 'base64')); console.log('shot ' + out + ' @' + msStr + 'ms'); }
    else console.log('shot FAILED ' + out);
    const ev = await send('Runtime.evaluate', { expression: 'JSON.stringify({ dismissedAt: window.__dismissedAt || null, dismissedRel: window.__dismissedAt ? (window.__dismissedAt - ' + t0 + ') : null, stageHidden: !!document.getElementById("stage").hidden, veilClass: document.getElementById("veil").className })' }, sessionId);
    if (ev.result && ev.result.result) console.log('  state ' + ev.result.result.value);
  }
  await send('Target.closeTarget', { targetId });
  console.log('--- CONSOLE ---');
  for (const l of logs) console.log(l);
  ws.close();
}
main();