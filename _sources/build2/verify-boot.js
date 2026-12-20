const fs = require('fs');
const path = require('path');
const src = fs.readFileSync(path.join(__dirname, '..', '..', 'pages', 'boot', 'index.html'), 'utf8');
const m = src.match(/<script>([\s\S]*?)<\/script>/);
if (!m) { console.error('NO_SCRIPT'); process.exit(1); }
const out = path.join(__dirname, 'out', 'boot-script.js');
fs.writeFileSync(out, m[1], 'utf8');
console.log('EXTRACTED ' + out);