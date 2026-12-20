// Do bang pixel RGB thu de tim mep trai cua Alice (vang) va mep phai cua Kirito (ao xanh den)
const fs = require('fs');
const W = 1920, H = 1080;
function load(file) {
  const b = fs.readFileSync(file);
  const out = new Uint8Array(W * H * 3);
  let off = 0;
  for (let y = 0; y < H; y++) {
    for (let x = 0; x < W; x++) {
      const px = b.readUInt32LE(off); off += 4;
      out[(y * W + x) * 3 + 0] = px & 255;
      out[(y * W + x) * 3 + 1] = (px >> 8) & 255;
      out[(y * W + x) * 3 + 2] = (px >> 16) & 255;
    }
  }
  return out;
}
function analyze(file, label) {
  const d = load(file);
  const alice = new Array(W).fill(0);
  const kirito = new Array(W).fill(0);
  for (let y = 0; y < H; y++) {
    for (let x = 0; x < W; x++) {
      const i = (y * W + x) * 3;
      const r = d[i], g = d[i + 1], bl = d[i + 2];
      // Alice: toc vang / ao vang: R,G cao, B thap, sat manh
      if (r > 170 && g > 130 && bl < 130 && (r - bl) > 70) alice[x]++;
      // Kirito: ao xanh den / xanh teal: toi, B > R
      if (r < 70 && g < 95 && bl < 130 && bl > r + 12) kirito[x]++;
    }
  }
  const lastAlice = alice.reduce((m, v, x) => (x >= 600 && x <= 900 && v > 25 ? x : m), 0);
  let firstKirito = 0;
  for (let x = 700; x <= 1000; x++) { if (kirito[x] > 40) { firstKirito = x; break; } }
  console.log(label + ' lastAliceCol=' + lastAlice + ' firstKiritoCol=' + firstKirito + ' gap=' + (firstKirito - lastAlice));
}
for (const f of process.argv.slice(2)) {
  const label = f.replace(/^.*[\\\\/]/, '').replace(/\.raw$/, '');
  analyze(f, label);
}