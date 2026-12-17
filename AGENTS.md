# AGENTS.md — SAO Mcode Theme

Plugin **appearance** cho MiniMax Code: theme tối kiểu SAO + màn khởi động
(LINK START → 3 cảnh chiến → bàn giao sang giao diện app).

## Cấu trúc

| Đường dẫn | Vai trò |
|---|---|
| `.minimax-plugin/plugin.json` | metadata plugin (version ở đây) |
| `appearance/appearance.json` | theme, wallpaper, trang `pages`, và settings `mode` / `flashes` / `quality` |
| `pages/boot/index.html` | toàn bộ màn khởi động: HTML + CSS + JS inline, không phụ thuộc ngoài |
| `pages/boot/g{1,2,3}-{4k,1080p}.mp4` | 3 clip chiến đấu |
| `pages/boot/*.jpg`, `wallpapers/` | poster + ảnh nền tĩnh 4K |

## Lệnh verify

Không có test tự động. Thứ tự kiểm tra:

1. `node --check` trên phần `<script>` của `pages/boot/index.html` (file tạm, xoá sau).
2. `Get-Content -Raw appearance/appearance.json | ConvertFrom-Json` — file này **phải** là JSON hợp lệ.
3. `powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1` — copy sang
   `%USERPROFILE%\.minimax\plugins\sao-boot`, tự backup bản cũ.
4. **Restart MiniMax Code**, xem màn khởi động.

## Quy tắc đã đo được (đừng vô hiệu hoá)

- **Thời lượng transition trong CSS và hằng `T` trong JS phải khớp nhau.**
  `T = { flash, hold, cutOut, cutIn, fade, dim, out }` — mỗi giá trị là thời gian
  chờ sau khi bật class tương ứng. Lệch là hiệu ứng bị cắt giữa chừng → cảm giác "khựng".
- **Không re-encode clip bằng `fps=30`.** Đo thật: `g1-4k` tăng 10.99→13.72MB và
  thời gian decode CPU tăng 4.1s→5.2s (vì nhân bản frame). File gốc đã tối ưu sẵn:
  H.264 High, GOP bình thường (g1-4k: 3 keyframe/91 packet), decode **~10× nhanh hơn
  thời gian thực** (g1-4k 0.66s cho 6.37s video) → media **không** phải nút thắt.
- **Không ghép 3 clip bằng `concat -c copy`.** File gốc có DTS âm và timebase
  `1/12800` → concat sinh DTS không đơn điệu, hình ảnh sai từ cảnh thứ 2.
- **Chỉ fade video vào khi `readyState >= 3`** (đã có frame thật), nếu không sẽ
  "hop den" đúng tại điểm chuyển cảnh.
- **Chuyển cảnh dùng cắt qua nền đen + chớp sáng**, không crossfade: crossfade làm GPU
  blend hai lớp video 4K cùng lúc.
- Không thêm dependency, không tạo file build/dist; plugin là file tĩnh + `install.ps1`.

## Ghi chú môi trường đã kiểm tra

Máy test: Windows 11, màn 4K 144Hz (3840×2160, scale 175%), GPU Intel Iris Xe (iGPU).
Decode 4K mềm vẫn nhanh hơn thời gian thực ~10× nên chỉ giảm tải decode khi cần.
