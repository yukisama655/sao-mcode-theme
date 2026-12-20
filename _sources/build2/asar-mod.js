const fs=require('fs');
const f='C:\\Users\\Yuki Huynh\\AppData\\Local\\Temp\\asar-wall\\out___next__static__chunks__app__(pages)__(mavis)__archon__page-0547d667f5f245df.js';
const c=fs.readFileSync(f,'utf8');
function mod(id){const key=id+':function(';const i=c.indexOf(key);if(i<0)return null;let j=c.indexOf('},',i);let depth=0;let k=i;
// naive: find matching by scanning braces
let start=c.indexOf('{',i);let d=0;let p=start;let inStr=null;let esc=false;
for(;p<c.length;p++){const ch=c[p];
 if(esc){esc=false;continue;}
 if(ch==='\\'){esc=true;continue;}
 if(inStr){if(ch===inStr)inStr=null;continue;}
 if(ch==='"'||ch==="'"||ch==='`'){inStr=ch;continue;}
 if(ch==='{'){d++;}
 else if(ch==='}'){d--;if(d===0){return c.slice(start,p+1);}}
}
return null;}
for(const id of ['99523']){const m=mod(id);console.log('=== module '+id+' len '+(m?m.length:0)+' ===');console.log(m?m.slice(0,6000):'NOT FOUND');}
