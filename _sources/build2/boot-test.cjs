const fs = require('fs');
const PORT = process.argv[2];
const PAGE = process.argv[3];
const MOCK = fs.readFileSync(process.argv[4], 'utf8');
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
  const t0 = Date.now();
  const created = await send('Target.createTarget', { url: 'about:blank' });
  const targetId = created.result.targetId;
  const att = await send('Target.attachToTarget', { targetId, flatten: true });
  const sessionId = att.result.sessionId;
  await send('Runtime.enable', {}, sessionId);
  await send('Page.enable', {}, sessionId);
  await send('Log.enable', {}, sessionId);
  await send('Page.addScriptToEvaluateOnNewDocument', { source: MOCK }, sessionId);
  await send('Page.navigate', { url: PAGE }, sessionId);
  const logs = [];
  const end = Date.now() + 21000;
  while (Date.now() < end) {
    await sleep(250);
    for (const e of events.splice(0)) {
      if (e.method === 'Runtime.consoleAPICalled') {
        const txt = (e.params.args || []).map(a => (a.value !== undefined ? a.value : (a.description || a.type))).join(' ');
        logs.push(((Date.now() - t0) / 1000).toFixed(2) + 's [' + e.params.type + '] ' + txt);
      } else if (e.method === 'Runtime.exceptionThrown') {
        logs.push('EXCEPTION ' + JSON.stringify(e.params.exceptionDetails.exception || e.params.exceptionDetails).slice(0, 300));
      } else if (e.method === 'Log.entryAdded' && e.params.entry.level === 'error') {
        logs.push('LOG-ERROR ' + e.params.entry.text);
      }
    }
  }
  console.log(logs.join('\n'));
  const dismissed = await send('Runtime.evaluate', { expression: 'String(!!window.__dismissedAt)' }, sessionId);
  console.log('dismissed=' + (dismissed.result && dismissed.result.result && dismissed.result.result.value));
  await send('Target.closeTarget', { targetId });
  ws.close();
}
main();