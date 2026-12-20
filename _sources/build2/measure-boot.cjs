// Do timeline boot: thoi gian den tung moc, theo deviceScaleFactor (1 = 1080p, 2 = 4K).
const fs = require('fs');
const PORT = process.argv[2];
const PAGE = process.argv[3];
const MOCK = fs.readFileSync(process.argv[4], 'utf8');
const DPR = Number(process.argv[5] || 1);
const WAIT_MS = Number(process.argv[6] || 20000);
const sleep = (ms) => new Promise(r => setTimeout(r, ms));
async function main() {
  let ver = null;
  for (let i = 0; i < 60; i++) {
    try { ver = await (await fetch('http://127.0.0.1:' + PORT + '/json/version')).json(); break; } catch (e) { await sleep(500); }
  }
  if (!ver) { console.log('EDGE_NOT_READY'); process.exit(2); }
  const ws = new WebSocket(ver.webSocketDebuggerUrl);
  let id = 0; const pending = new Map(); const marks = [];
  await new Promise(res => ws.addEventListener('open', res));
  ws.addEventListener('message', ev => {
    const m = JSON.parse(ev.data);
    if (m.id && pending.has(m.id)) { pending.get(m.id)(m); pending.delete(m.id); }
    else if (m.method === 'Runtime.consoleAPICalled') {
      const txt = (m.params.args || []).map(a => a.value !== undefined ? a.value : (a.description || a.type)).join(' ');
      marks.push({ t: Date.now(), txt });
    }
    else if (m.method === 'Runtime.exceptionThrown') {
      marks.push({ t: Date.now(), txt: 'EXCEPTION ' + (m.params.exceptionDetails && m.params.exceptionDetails.text) });
    }
  });
  const send = (method, params = {}, sessionId) => new Promise(res => { const i = ++id; pending.set(i, res); ws.send(JSON.stringify({ id: i, method, params, sessionId })); });
  const created = await send('Target.createTarget', { url: 'about:blank' });
  const targetId = created.result.targetId;
  const att = await send('Target.attachToTarget', { targetId, flatten: true });
  const sessionId = att.result.sessionId;
  await send('Runtime.enable', {}, sessionId);
  await send('Page.enable', {}, sessionId);
  await send('Emulation.setDeviceMetricsOverride', { width: 1920, height: 1080, deviceScaleFactor: DPR, mobile: false }, sessionId);
  await send('Page.addScriptToEvaluateOnNewDocument', { source: MOCK }, sessionId);
  const t0 = Date.now();
  await send('Page.navigate', { url: PAGE }, sessionId);
  await sleep(WAIT_MS);
  const ev = await send('Runtime.evaluate', { expression: 'JSON.stringify({ dismissedRel: window.__dismissedAt ? (window.__dismissedAt - ' + t0 + ') : null })', returnByValue: true }, sessionId);
  const state = ev.result && ev.result.result ? ev.result.result.value : '{}';
  console.log('=== DPR=' + DPR + ' pixW=' + (1920 * DPR) + ' (' + (1920 * DPR >= 2800 ? '4K' : '1080p') + ') ===');
  for (const mk of marks) console.log('  +' + String(mk.t - t0).padStart(6) + 'ms  ' + mk.txt);
  console.log('  ' + state);
  await send('Target.closeTarget', { targetId });
  ws.close();
}
main();