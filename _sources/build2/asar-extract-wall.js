const fs=require('fs'),path=require('path');
const asar='C:\\Users\\Yuki Huynh\\AppData\\Local\\Programs\\MiniMax Code\\resources\\app.asar';
const outDir='C:\\Users\\Yuki Huynh\\AppData\\Local\\Temp\\asar-wall';
fs.mkdirSync(outDir,{recursive:true});
function walk(node,prefix,acc){for(const k of Object.keys(node.files||{})){const n=node.files[k];const p=prefix?prefix+'/'+k:k;if(n.files)walk(n,p,acc);else acc.push({p,off:n.offset,size:n.size,unpacked:!!n.unpacked});}return acc;}
const fd=fs.openSync(asar,'r');
const hb=Buffer.alloc(16);fs.readSync(fd,hb,0,16,0);
const hsize=hb.readUInt32LE(12);
const hbuf=Buffer.alloc(hsize);fs.readSync(fd,hbuf,0,hsize,16);
const header=JSON.parse(hbuf.toString('utf8'));
const files=walk(header,'',[]);
const dataStart=16+hsize;
function read(f){if(f.unpacked){try{return fs.readFileSync('C:\\Users\\Yuki Huynh\\AppData\\Local\\Programs\\MiniMax Code\\resources\\app.asar.unpacked\\'+f.p,'utf8');}catch(e){return '';}}try{const b=Buffer.alloc(f.size);fs.readSync(fd,b,0,f.size,dataStart+Number(f.off));return b.toString('utf8');}catch(e){return '';}}
const targets=files.filter(f=>/archon\/page-|plugin-appearance\/(service|cache|protocol|config)\.js|desktop-appearance\.js|plugin-appearance\.js$/.test(f.p));
for(const f of targets){const c=read(f);if(!c)continue;const safe=f.p.replace(/[\\/]/g,'__');fs.writeFileSync(path.join(outDir,safe),c,'utf8');}
fs.closeSync(fd);
console.log(JSON.stringify(targets.map(f=>f.p)));
