const fs=require('fs'),path=require('path');
const asar=process.env.LOCALAPPDATA+'\\Programs\\MiniMax Code\\resources\\app.asar';
function walk(node,prefix,acc){for(const k of Object.keys(node.files||{})){const n=node.files[k];const p=prefix?prefix+'/'+k:k;if(n.files)walk(n,p,acc);else acc.push({p:p,off:n.offset,size:n.size});}return acc;}
const fd=fs.openSync(asar,'r');const hb=Buffer.alloc(16);fs.readSync(fd,hb,0,16,0);
const hsize=hb.readUInt32LE(12);const hbuf=Buffer.alloc(hsize);fs.readSync(fd,hbuf,0,hsize,16);
const header=JSON.parse(hbuf.toString('utf8'));const files=walk(header,'',[]);const dataStart=16+hsize;
function read(f){try{const b=Buffer.alloc(f.size);fs.readSync(fd,b,0,f.size,dataStart+Number(f.off));return b.toString('utf8');}catch(e){return 'ERR '+e.message;}}
for(const f of files){if(!/dist\/preload\.js$/.test(f.p))continue;const c=read(f);
 fs.writeFileSync(path.join(process.env.LOCALAPPDATA+'\\Temp\\asar-wall','preload.js'),c,'utf8');
 console.log('saved preload len='+c.length);
 for(const kw of ['mcodeAppearance','reducedMotion','getAppearance']){let p=0,n=0;while((p=c.indexOf(kw,p))>=0&&n<4){console.log('### '+kw+' @'+p);console.log(c.slice(Math.max(0,p-400),p+600).replace(/\n/g,' '));p+=kw.length;n++;}}}
fs.closeSync(fd);