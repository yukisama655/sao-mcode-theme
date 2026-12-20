const fs=require('fs');
const asar='C:\\Users\\Yuki Huynh\\AppData\\Local\\Programs\\MiniMax Code\\resources\\app.asar';
function walk(node,prefix,acc){for(const k of Object.keys(node.files||{})){const n=node.files[k];const p=prefix?prefix+'/'+k:k;if(n.files)walk(n,p,acc);else acc.push({p,off:n.offset,size:n.size,unpacked:!!n.unpacked});}return acc;}
const fd=fs.openSync(asar,'r');
const hb=Buffer.alloc(16);fs.readSync(fd,hb,0,16,0);
const hsize=hb.readUInt32LE(12);
const hbuf=Buffer.alloc(hsize);fs.readSync(fd,hbuf,0,hsize,16);
const header=JSON.parse(hbuf.toString('utf8'));
const files=walk(header,'',[]);
const dataStart=16+hsize;
let hits=[];
for(const f of files){
  if(!/\.(js|css|html)$/i.test(f.p)) continue;
  if(f.size>4*1024*1024) continue;
  let content='';
  if(f.unpacked){try{content=fs.readFileSync('C:\\Users\\Yuki Huynh\\AppData\\Local\\Programs\\MiniMax Code\\resources\\app.asar.unpacked\\'+f.p,'utf8');}catch(e){continue;}}
  else{try{const b=Buffer.alloc(f.size);fs.readSync(fd,b,0,f.size,dataStart+Number(f.off));content=b.toString('utf8');}catch(e){continue;}}
  if(/wallpaper/i.test(content)) hits.push({p:f.p,size:f.size,unpacked:f.unpacked});
}
fs.closeSync(fd);
console.log(JSON.stringify(hits,null,1));
