const fs=require('fs');
const repo='C:\\Users\\Yuki Huynh\\Desktop\\SAO Mcode Theme';
function edit(rel, reps){
  const p=repo+'\\'+rel; let c=fs.readFileSync(p,'utf8'); const failed=[];
  for(const [o,n] of reps){ if(c.indexOf(o)<0){failed.push(o.slice(0,50));continue;} c=c.replace(o,n); }
  fs.writeFileSync(p,c,'utf8');
  console.log(rel+' -> '+(failed.length?('FAILED: '+failed.join(' | ')):'ok'));
}
const A1 = '- **Thời gian intro trong `pages/boot/index.html`:** splash 950 → LINK START 1450 → connect 2350 → welcome 1050 = **5,8s**; cảnh 1/2/3 = 1,68 / 2,32 / 2,6s (khớp `ms` trong `buildClips` chỉ là fallback). Sửa CSS/JS phải giữ hai bên khớp.';
const A2 = '- **Thời gian intro trong `pages/boot/index.html` (v2.2.0):** splash 700 → LINK START 1200 → connect 1200 → welcome 1000 = **4,1s**; cảnh 1/2/3 = 1,68 / 2,32 / **1,9**s (tổng 5,9s).\n  Hằng số nằm trong object `T` + mảng `CLIP_MS` đầu script; **AGENTS.md và code phải khớp nhau** khi sửa.\n  Bàn giao sang app: ngoặc HUD 620ms → sáng quét 560ms → +160ms → fade 420ms → `dismiss()`.';
const A3 = '- **Chớp trước khi hết cảnh ~95ms**';
const A4 = '- **Cảnh 3 bị mờ là do NGUỒN, không do encode:** clip gốc là GIF 500×280 **đã motion blur sẵn** (đã thử cả 5 biến thể tumblr — tất cả 500×280, không có bản cao hơn).\n  Cách xử lý đã chọn (19/12): grade `unsharp=7:7:0.75` + `eq=contrast=1.10:saturation=1.18:gamma=0.98` + `setpts=0.73*PTS` (2,6s → 1,9s) để vệt mờ thành speed-line.\n  Đo lapVar: bản 1-pass 273,5 → bản 2-pass 914,7 (cao nhất trong 3 cảnh) → cảnh 3 **không mờ hơn về cấu trúc**, chỉ nội dung nguồn mềm.\n- **Chớp trước khi hết cảnh ~95ms**';
const R1 = '2. **Chiến đấu** — ba cảnh nối tiếp, mỗi cảnh phát đúng một lần, cắt chuyển bằng chớp sáng (~6,6s), mỗi lúc chỉ phát một video.';
const R2 = '2. **Chiến đấu** — ba cảnh nối tiếp, mỗi cảnh phát đúng một lần, cắt chuyển bằng chớp sáng (~5,9s), mỗi lúc chỉ phát một video.\n3. **Bàn giao** — ngoặc HUD *LINK ESTABLISHED* + một sáng quét ngang, rồi mờ sang màn làm việc.';
edit('AGENTS.md', [[A1,A2],[A3,A4]]);
edit('README.md', [[R1,R2]]);