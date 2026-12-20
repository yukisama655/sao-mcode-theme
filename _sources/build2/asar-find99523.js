const fs=require('fs'),path=require('path');
const asar=process.env.LOCALAPPDATA+'\\Programs\\MiniMax Code\\resources\\app.asar';
function walk(node,prefix,acc){for(const k of Object.keys(node.files||{})){const n=node.files[k];const p=prefix?prefix+'/'+k:k;if(n.files)walk(n,p,acc);else acc.push({p:p,off:n.offset,size:n.size});}return acc;}
const fd=fs.openSync(asar,'r');
const hb=Buffer.alloc(16);fs.readSync(fd,hb,0,16,0);
const hsize=hb.readUInt32LE(12);
const hbuf=Buffer.alloc(hsize);fs.readSync(fd,hbuf,0,hsize,16);
const header=JSON.parse(hbuf.toString('utf8'));
const files=walk(header,'',[]);
const dataStart=16+hsize;
const outDir=process.env.LOCALAPPDATA+'\\Temp\\asar-wall';
fs.mkdirSync(outDir,{recursive:true});
const found=[];
for(const f of files){
  if(!/^out\/_next\/static\/chunks\//.test(f.p)) continue;
  if(!/\.js$/.test(f.p)) continue;
  let c='';
  try{const b=Buffer.alloc(f.size);fs.readSync(fd,b,0,f.size,dataStart+Number(f.off));c=b.toString('utf8');}catch(e){continue;}
  if(c.indexOf('99523:function(')>=0 || c.indexOf('wallpaper-backdrop-video')>=0){
    const safe=f.p.replace(/[\\/]/g,'__');
    fs.writeFileSync(path.join(outDir,safe),c,'utf8');
    found.push(f.p);
  }
}
fs.closeSync(fd);
console.log(JSON.stringify(found,null,1));