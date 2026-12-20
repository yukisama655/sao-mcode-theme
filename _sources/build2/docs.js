const fs=require('fs');
const repo='C:\\Users\\Yuki Huynh\\Desktop\\SAO Mcode Theme';
function edit(rel, reps){
  const p=repo+'\\'+rel;
  let c=fs.readFileSync(p,'utf8');
  const failed=[];
  for(const [o,n] of reps){ if(c.indexOf(o)<0){failed.push(o.slice(0,45));continue;} c=c.replace(o,n); }
  fs.writeFileSync(p,c,'utf8');
  console.log(rel+' -> '+(failed.length?('FAILED: '+failed.join(' | ')):'ok'));
}
edit('AGENTS.md', [
 ['| `wallpapers/kirito-asuna-4k.jpg` | ảnh nền 3840×2160 |',
  '| `wallpapers/kirito-asuna-scene.mp4`, `wallpapers/kirito-asuna-poster.jpg` | nền dạng **video** 1920×1080@60fps (11s lặp) + poster frame đầu |'],
 ['| `appearance/appearance.json` | theme `sao-deep-dive` (dark-only), wallpaper `kirito-asuna-hill`, page boot, settings `mode` / `flashes` / `quality` |',
  '| `appearance/appearance.json` | theme `sao-deep-dive` (dark-only), wallpaper `kirito-asuna-hill` (video + poster, blur 0), page boot, settings `mode` / `flashes` / `quality` / `motion` |'],
 ['  Encode hiện tại: 4K CRF 24 `-tune animation` (3,44 + 8,13 + 6,16 MB), 1080p CRF 23 (1,44 + 3,48 + 2,50 MB),',
  '  Encode hiện tại (v2.2.0): 4K CRF 20 `-tune animation` (5,54 + 14,05 + 9,07 MB), 1080p CRF 21 (2,32 + 5,46 + 3,72 MB),'],
 ['  poster 1080p (~0,3 MB), nền 4K 0,9 MB → tổng 27,26 MB / 15 file. CRF 17 cho scene-2 tới 28,4 MB (vượt 16 MB/file) — đừng hạ CRF sâu.',
  '  poster 1080p (~0,33 MB × 3), nền video 5,37 MB + poster 0,18 MB → tổng ~48 MB / 17 file. CRF 17 cho scene-2 tới 28,4 MB (vượt 16 MB/file) — đừng hạ CRF sâu; script tự nâng CRF đến mức ≤ 15,5 MB/file.'],
 ['- **Không tự áp dụng theme/nền/boot thay người dùng** — cài xong chỉ đưa link `minimax://plugin/details?name=sao-theme`.',
  '- **Không tự áp dụng theme/nền/boot thay người dùng** — cài xong chỉ đưa link `minimax://plugin/details?name=sao-theme`.',
  '- **Wallpaper video không bị `reducedMotion` chặn:** component vẽ nền của plugin (`out/_next/static/chunks/app/(pages)/(mavis)/archon/page-*.js`, hàm `y`) chỉ tạm dừng video khi `document.hidden`, không kiểm tra `prefers-reduced-motion` (khác màn khởi động).',
  '- MIME `mcode-appearance://` theo đuôi file (`dist/main/modules/plugin-appearance/protocol.js`): `.mp4 → video/mp4`, `.jpg → image/jpeg`, `.webp → image/webp`.',
  '- **KHÔNG AI-upscale ảnh nền.** Real-ESRGAN trên ảnh anime tĩnh làm nét vẽ bị mềm/waxy, bịa texture → trông như bị vẽ lại (người dùng phản ánh 19/12). Nền dùng **video gốc 1920×1080@60fps** của tác phẩm (Wallpaper Engine, Steam workshop 3463520581). Đo 1:1 cùng vùng: video gốc 1080p giữ nét liền mạch, ảnh AI 4K bị mềm → **video gốc thắng**.'],
]);
edit('README.md', [
 ['3. **Làm việc** — ảnh nền tĩnh Kirito × Asuna 3840×2160 hiển thị sau giao diện.',
  '3. **Làm việc** — nền động Kirito × Asuna: video gốc 1920×1080@60fps (11s lặp), không blur, hiển thị sau giao diện.'],
 ['| `wallpapers/kirito-asuna-4k.jpg` | ảnh nền 3840×2160 |',
  '| `wallpapers/kirito-asuna-scene.mp4` | nền động 1920×1080@60fps, 11s lặp, H.264 yuv420p (5,37 MB) |',
  '| `wallpapers/kirito-asuna-poster.jpg` | poster 1920×1080 (frame đầu) |'],
 ['- **Ảnh nền:** pin gốc 1200×675 → **Real-ESRGAN x4plus-anime 2 pass** (`×4` rồi `×2`) → 3840×2160 JPG. Mặc định blur 4 / dim 24 / reading surface 60.',
  '- **Nền:** dùng **video gốc 1920×1080@60fps, 11s** của tác phẩm (Wallpaper Engine, Steam workshop 3463520581), **không AI-upscale** — nét vẽ giữ nguyên so với bản gốc 1200×675. Mặc định **blur 0** / dim 24 / reading surface 60. Poster = frame đầu.'],
 ['- **Kích thước gói:** 15 file, ~27,3 MB (giới hạn plugin local: 16 MiB/file, 64 MiB/toàn gói).',
  '- **Kích thước gói:** 17 file, ~48 MB (giới hạn plugin local: 16 MiB/file, 64 MiB/toàn gói); file lớn nhất 14,05 MB (scene-2-4k).'],
 ['| `appearance/appearance.json` | theme `sao-deep-dive`, wallpaper `kirito-asuna-hill`, page `boot`, 3 settings |',
  '| `appearance/appearance.json` | theme `sao-deep-dive`, wallpaper `kirito-asuna-hill` (video + poster), page `boot`, 4 settings |'],
 ['Hình ảnh/clip lấy từ *Sword Art Online*',
  'Ảnh nền lấy từ [Wallpaper Engine](https://www.wallpaperengine.space/wallpaper/kirito-asuna-aincrad) (workshop 3463520581, tác giả Asuki). Hình ảnh/clip lấy từ *Sword Art Online*'],
]);