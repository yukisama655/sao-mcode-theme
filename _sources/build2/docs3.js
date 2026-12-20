const fs=require('fs');
const repo='C:\\Users\\Yuki Huynh\\Desktop\\SAO Mcode Theme';
function edit(rel, reps){
  const p=repo+'\\'+rel; let c=fs.readFileSync(p,'utf8'); const failed=[];
  for(const [o,n] of reps){ if(c.indexOf(o)<0){failed.push(o.slice(0,50));continue;} c=c.replace(o,n); }
  fs.writeFileSync(p,c,'utf8');
  console.log(rel+' -> '+(failed.length?('FAILED: '+failed.join(' | ')):'ok'));
}
edit('AGENTS.md', [
 ['cảnh 1/2/3 = 1,68 / 2,32 / **1,9**s (tổng 5,9s).', 'cảnh 1/2/3 = 1,68 / 2,32 / **1,8**s (tổng 5,8s).'],
 ['  Encode hiện tại (v2.2.0): 4K CRF 20 `-tune animation` (5,54 + 14,05 + 9,07 MB), 1080p CRF 21 (2,32 + 5,46 + 3,72 MB),\n  poster 1080p (~0,33 MB × 3), nền video 5,37 MB + poster 0,18 MB → tổng ~48 MB / 17 file.',
  '  Encode hiện tại (v2.2.0): 4K CRF 20 `-tune animation` (5,54 + 14,05 + **7,36** MB — cảnh 3 đã grade + tăng tốc), 1080p CRF 21 (2,32 + 5,46 + **2,96** MB),\n  poster 1080p (~0,33 MB × 3), nền video 5,37 MB + poster 0,18 MB → tổng **45,81 MB / 17 file**.'],
]);
edit('README.md', [
 ['- **Kích thước gói:** 17 file, ~48 MB (giới hạn plugin local: 16 MiB/file, 64 MiB/toàn gói); file lớn nhất 14,05 MB (scene-2-4k).',
  '- **Kích thước gói:** 17 file, ~45,8 MB (giới hạn plugin local: 16 MiB/file, 64 MiB/toàn gói); file lớn nhất 14,05 MB (scene-2-4k).'],
 ['  Đo bằng biến thiên Laplacian trên crop 900×900 của cùng chuỗi khung hình: bản **1 pass** (Lanczos thuần) = 16,6, bản **2 pass** = 134,9 — nét hơn ~8×.',
  '  Đo bằng biến thiên Laplacian trên crop 900×900 của cùng chuỗi khung hình: bản **1 pass** (Lanczos thuần) = 16,6, bản **2 pass** = 134,9 — nét hơn ~8×.\n  **Cảnh 3** nguồn gốc là GIF 500×280 đã motion blur sẵn (không có bản cao hơn), nên được grade thêm (`unsharp=7:7:0.75` + `eq=contrast=1.10:saturation=1.18`) và tăng tốc 2,6s → 1,8s để vệt mờ đọc thành speed-line.'],
]);