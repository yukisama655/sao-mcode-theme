// Do thoi gian decode + paint cua lop nen, mo phong DOM/CSS cua app (module 61339).
const PORT = process.argv[2];
const HARNESS = process.argv[3];
const files = process.argv.slice(4);
const sleep = (ms) => new Promise(r => setTimeout(r, ms));
const toUrl = (p) => 'file:///' + p.replace(/\\/g, '/').split('/').map(seg => encodeURIComponent(seg)).join('/');

async function main() {
  let ver = null;
  for (let i = 0; i < 60; i++) {
    try { ver = await (await fetch('http://127.0.0.1:' + PORT + '/json/version')).json(); break; } catch (e) { await sleep(500); }
  }
  if (!ver) { console.log('EDGE_NOT_READY'); process.exit(2); }
  const ws = new WebSocket(ver.webSocketDebuggerUrl);
  let id = 0; const pending = new Map();
  await new Promise(res => ws.addEventListener('open', res));
  ws.addEventListener('message', ev => {
    const m = JSON.parse(ev.data);
    if (m.id && pending.has(m.id)) { pending.get(m.id)(m); pending.delete(m.id); }
  });
  const send = (method, params = {}, sessionId) => new Promise(res => { const i = ++id; pending.set(i, res); ws.send(JSON.stringify({ id: i, method, params, sessionId })); });
  const results = [];
  for (const f of files) {
    for (let round = 1; round <= 2; round++) {
      const created = await send('Target.createTarget', { url: 'about:blank' });
      const targetId = created.result.targetId;
      const att = await send('Target.attachToTarget', { targetId, flatten: true });
      const sessionId = att.result.sessionId;
      let result = null;
      await send('Runtime.enable', {}, sessionId);
      await send('Page.enable', {}, sessionId);
      ws.addEventListener('message', ev => {
        const m = JSON.parse(ev.data);
        if (m.method === 'Runtime.consoleAPICalled') {
          const txt = (m.params.args || []).map(a => a.value !== undefined ? a.value : (a.description || a.type)).join(' ');
          if (txt.startsWith('RESULT ')) { try { result = JSON.parse(txt.slice(7)); } catch (e) {} }
        }
      });
      const url = toUrl(HARNESS) + '?u=' + encodeURIComponent(toUrl(f));
      await send('Page.navigate', { url }, sessionId);
      for (let i = 0; i < 120 && !result; i++) await sleep(100);
      if (result) { result.round = round; result.path = f; results.push(result); }
      else results.push({ round, path: f, error: 'timeout' });
      await send('Target.closeTarget', { targetId });
      await sleep(200);
    }
  }
  console.log('file'.padEnd(46) + 'round  decode   mount   paint');
  for (const r of results) {
    console.log(String(r.path).split('\\').pop().padEnd(46) + String(r.round).padEnd(7) +
      String(r.tDecode ?? '-').padEnd(9) + String(r.tMount ?? '-').padEnd(8) + String(r.tPaint ?? r.error ?? '-'));
  }
  ws.close();
}
main();
