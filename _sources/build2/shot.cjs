const fs = require('fs');
const PORT = process.argv[2];
const PAGE = process.argv[3];
const MOCK = fs.readFileSync(process.argv[4], 'utf8');
const PAIRS = process.argv.slice(5).map(s => s.split('='));
const sleep = (ms) => new Promise(r => setTimeout(r, ms));
async function main() {
  let ver = null;
  for (let i = 0; i < 60; i++) {
    try { ver = await (await fetch('http://127.0.0.1:' + PORT + '/json/version')).json(); break; } catch (e) { await sleep(500); }
  }
  if (!ver) { console.log('EDGE_NOT_READY'); process.exit(2); }
  const ws = new WebSocket(ver.webSocketDebuggerUrl);
  let id = 0; const pending = new Map(); let events = [];
  await new Promise(res => ws.addEventListener('open', res));
  ws.addEventListener('message', ev => {
    const m = JSON.parse(ev.data);
    if (m.id && pending.has(m.id)) { pending.get(m.id)(m); pending.delete(m.id); }
    else if (m.method) events.push(m);
  });
  const send = (method, params = {}, sessionId) => new Promise(res => { const i = ++id; pending.set(i, res); ws.send(JSON.stringify({ id: i, method, params, sessionId })); });
  const created = await send('Target.createTarget', { url: 'about:blank' });
  if (!created.result) { console.log('CREATE_TARGET_FAIL ' + JSON.stringify(created).slice(0,300)); process.exit(3); }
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
    while (Date.now() - t0 < target) { await sleep(120); }
    const r = await send('Page.captureScreenshot', { format: 'png' }, sessionId);
    if (r.result && r.result.data) { fs.writeFileSync(out, Buffer.from(r.result.data, 'base64')); console.log('shot ' + out + ' @' + msStr + 'ms'); }
    else console.log('shot FAILED ' + out);
  }
  await send('Target.closeTarget', { targetId });
  ws.close();
}
main();