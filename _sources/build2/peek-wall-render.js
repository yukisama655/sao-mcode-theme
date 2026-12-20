const fs=require('fs');
const p=process.argv[2];
const s=fs.readFileSync(p,'utf8');
const keys=['wallpaper-video','imageUrl','wallpaper-image','data-wallpaper'];
for(const k of keys){let i=0,n=0;while((i=s.indexOf(k,i))!==-1&&n<3){console.log('=== '+k+' @'+i+' ===');console.log(s.slice(Math.max(0,i-700),i+700));i+=k.length;n++;}}