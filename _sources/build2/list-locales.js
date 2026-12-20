const fs = require('fs');
const file = process.argv[2];
const fd = fs.openSync(file, 'r');
const head = Buffer.alloc(16);
fs.readSync(fd, head, 0, 16, 0);
const size = head.readUInt32LE(12);
const buf = Buffer.alloc(size);
fs.readSync(fd, buf, 0, size, 16);
fs.closeSync(fd);
const header = JSON.parse(buf.toString('utf8'));
const names = [];
function walk(node, prefix) {
  for (const key of Object.keys(node.files || {})) {
    const child = node.files[key];
    if (child.files) walk(child, prefix + key + '/');
    else names.push(prefix + key);
  }
}
walk(header, '');
const re = /(?:^|\/)([a-z]{2}(?:[-_][A-Za-z]{2,4})?)\.(ts|cjs|mts|js|mjs|json)$/;
const found = new Set();
for (const n of names) {
  const m = n.match(re);
  if (m) found.add(m[1]);
}
console.log('TOTAL_FILES=' + names.length);
console.log('LOCALES=' + [...found].sort().join(', '));
console.log('--- file locale gan voi app UI ---');
for (const n of names.filter(x => /i18n|locale|translations/i.test(x)).slice(0, 40)) console.log('  ' + n);