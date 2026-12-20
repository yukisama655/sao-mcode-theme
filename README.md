# SAO Theme — MiniMax Code

Theme + màn khởi động kiểu *Sword Art Online* cho **MiniMax Code**, dựng lại từ đầu cho màn **4K 27 inch**.

Ba giai đoạn:

1. **Đăng nhập game** — màn client kiểu SAO: tag `AINCRAD · SEASON ONE`, wordmark `SWORD ART ONLINE`, ô `PLAYER NAME` tự gõ tay `KIRITO`, nút `LOG IN`, footer `OPTION · LOG OUT`. Art bên phải là clip **riêng** (cảnh kiếm chéo hoàng hôn) — cố tình *không* dùng lại ảnh nền để không bị trùng hình. Màn này **chờ bạn nhấn Enter** (hoặc click `LOG IN`); nếu không phím nào tới — lúc app còn đang khởi động thì phím hay bị nuốt — thì **tự đi tiếp sau 2,5 giây**.
2. **LINK START + loading** — chữ lớn hiện từng chữ kèm **thanh loading 2 giây** (trạng thái `SYNCING → ESTABLISHING LINK → READY`), rồi ba cảnh chiến 4K nối tiếp, mỗi cảnh phát đúng một lần, cắt chuyển bằng chớp sáng (~5,8s).
3. **Bàn giao** — cảnh cuối tắt bằng chớp sáng trắng rồi **mở thẳng bàn làm việc**, không có màn tối đen ở giữa. Không còn thẻ `SESSION READY`, không còn lưỡi kiếm quét.
4. **Làm việc** — nền mặc định là **ảnh tĩnh 4K** 3840×2160 (Kirito × Asuna giữa đồng hoa lúc hoàng hôn). Có thể đổi sang **WebP động** 1920×1080@12fps (chạy được cả khi Windows đang tắt hiệu ứng chuyển động) hoặc **video gốc** 1920×1080@60fps nếu máy bật animation.

## Yêu cầu

- MiniMax Code có plugin appearance (plugin `schemaVersion: 1`, `appearance` trong manifest)
- Windows 11 (đã kiểm tra trên máy 4K 27", 3840×2160 scale 175%, Intel Iris Xe)
- Video: màn có bề rộng vật lý ≥ 2800px dùng bản 4K; màn nhỏ hoặc khi chọn "Ưu tiên mượt" dùng bản 1080p

## Cài đặt

### Cách 1 — tự động (PowerShell)

Mở PowerShell tại thư mục này rồi chạy:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

Script sẽ:

1. Sao lưu plugin `sao-theme` cũ (nếu có) thành `sao-theme.backup-<thời gian>`
2. Xoá nội dung cũ trong thư mục cài (để không còn file rác của bản trước)
3. Copy plugin vào `%USERPROFILE%\.minimax\plugins\sao-theme`

### Cách 2 — thủ công

Copy các mục `.minimax-plugin`, `appearance`, `pages`, `wallpapers`, `icon.png`, `icon-dark.png` vào:

```
%USERPROFILE%\.minimax\plugins\sao-theme\
```

## Bật theme (cài đặt không tự áp dụng)

Mở link sau (dán vào trình duyệt hoặc Win+R):

```
minimax://plugin/details?name=sao-theme
```

Trong **Plugin settings** của **SAO Theme**:

- **Theme**: `SAO Deep Dive` → Apply (theme chỉ có mode tối nên MiniMax Code sẽ khoá ở dark mode khi áp dụng)
- **Wallpaper**: chọn một trong ba mục —
  - `Kirito × Asuna — Đồng hoa hoàng hôn (4K tĩnh)` → **mặc định**, 3840×2160
  - `Kirito × Asuna — Aincrad (động, WebP)` → chạy được kể cả khi Windows tắt animation
  - `Kirito × Asuna — Aincrad (video 1080p60)` → chỉ chạy khi hệ thống cho phép chuyển động, nếu không app hiện poster tĩnh

  Hoặc đổi nền bằng script (tiện hơn, không cần mở UI):

  ```powershell
  powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\set-wallpaper.ps1 -List
  powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\set-wallpaper.ps1 -ItemId kirito-asuna-hill
  ```
- **Startup screen**: `Màn khởi động SAO (đăng nhập → LINK START → 3 cảnh chiến)` → bật
- **Tuỳ chọn**:
  - *Màn khởi động*: Đầy đủ / Rút gọn (không có cảnh chiến) / Tắt
  - *Hiệu ứng chớp sáng*: bật/tắt (tự tắt nếu hệ thống đang bật giảm chuyển động)
  - *Chất lượng video*: Tự động theo màn hình / Ưu tiên mượt (luôn 1080p)
  - *Hiệu ứng chuyển động*: Theo hệ thống / Luôn đầy đủ / Rút gọn — xem mục bên dưới

Sau đó **khởi động lại MiniMax Code** để xem màn khởi động.

## Bên trong có gì

| Đường dẫn | Nội dung |
|---|---|
| `.minimax-plugin/plugin.json` | metadata plugin (`sao-theme`, v2.4.3) |
| `appearance/appearance.json` | theme `sao-deep-dive`, 3 wallpaper, page `boot`, 4 settings |
| `pages/boot/index.html` | màn khởi động: HTML + CSS + JS inline, nói với app qua `window.mcodeAppearance` |
| `pages/boot/login.mp4`, `login.jpg` | art màn đăng nhập (cảnh kiếm chéo hoàng hôn, crop bỏ Alice) |
| `pages/boot/scene-{1,2,3}-4k.mp4` | 3 cảnh chiến 3840×2160 (H.264, 30fps, không audio) |
| `pages/boot/scene-{1,2,3}-1080p.mp4` | 3 cảnh bản 1920×1080 cho màn nhỏ / chế độ mượt |
| `pages/boot/scene-{1,2,3}.jpg` | poster từng cảnh (1920×1080) |
| `wallpapers/kirito-asuna-4k.jpg` | nền mặc định: **ảnh tĩnh 3840×2160** (1,3 MB) |
| `wallpapers/kirito-asuna-motion.webp` | nền **động** 1920×1080@12fps, WebP animation, lặp vô hạn (7,25 MB) |
| `wallpapers/kirito-asuna-scene.mp4` | nền dạng video 1920×1080@60fps, 11s lặp, H.264 yuv420p (5,37 MB) |
| `wallpapers/kirito-asuna-poster.jpg` | poster của nền dạng video |
| `icon.png`, `icon-dark.png` | icon theo category `Design & Sites` |
| `install.ps1` | cài/cập nhật plugin vào `~/.minimax/plugins/sao-theme` (backup + xoá bản cũ) |
| `scripts/set-wallpaper.ps1` | đổi nền đang dùng theo id (có backup, check id, `-List` in danh sách) |
| `demo/index.html` | bản demo HTML 3 giai đoạn đã duyệt (không cài vào app) |
| `_sources/` | media gốc (gif/jpg nguồn), không cài vào app |

## Ghi chú kỹ thuật

- **Nguồn & phóng nét:** ba clip gốc chỉ rộng 500–600px (clip 1: 500×277 1,68s; clip 2: 600×338 2,32s; clip 3: 500×281 2,6s). Clip 1 và 3 có watermark ở góc trên phải nên đã crop dải trên (12px / 18px) trước khi phóng nét. Frame được phóng **Real-ESRGAN animevideov3 2 pass** (pass 1 `×4`: 500px → 2000px, pass 2 `×2` trên output pass 1: → 4000/4800px),
  rồi Lanczos + unsharp nhẹ lên **3840×2160**; encode H.264 CRF 20 4K / CRF 21 1080p, `-tune animation`, 30fps, không audio.
  Đo bằng biến thiên Laplacian trên crop 900×900 của cùng chuỗi khung hình: bản **1 pass** (Lanczos thuần) = 16,6, bản **2 pass** = 134,9 — nét hơn ~8×.
  **Cảnh 3** nguồn gốc là GIF 500×280 đã motion blur sẵn (không có bản cao hơn), nên được grade thêm (`unsharp=7:7:0.75` + `eq=contrast=1.10:saturation=1.18`) và tăng tốc 2,6s → 1,8s để vệt mờ đọc thành speed-line.
- **Art màn đăng nhập:** nguồn là clip cảnh kiếm chéo lúc hoàng hôn (1920×1080, 10,5s) có 3 nhân vật — Alice, Kirito, Asuna. Đã crop `1140:1080:748:0` để bỏ hẳn Alice, giữ nguyên vai và cả hai tay giơ kiếm chéo của Kirito. Encode H.264 CRF 21, `+faststart`.
- **Nền mặc định (4K tĩnh):** ảnh Kirito × Asuna giữa đồng hoa lúc hoàng hôn, lấy từ Pinterest `pin/968344357404053923` (bản `originals` 1920×1080), nâng **Real-ESRGAN `realesrgan-x4plus-anime -s 4`** → 7680×4320 → Lanczos về **3840×2160** + `unsharp=5:5:0.25`, xuất JPG `-q:v 2` (1,3 MB).
- **Nền dạng video (tuỳ chọn):** dùng **video gốc 1920×1080@60fps, 11s** của tác phẩm (Wallpaper Engine, Steam workshop 3463520581), **không AI-upscale** — nét vẽ giữ nguyên so với bản gốc 1200×675. Mặc định **blur 0** / dim 24 / reading surface 60. Poster = frame đầu. Bật bằng `scripts/set-wallpaper.ps1 -ItemId kirito-asuna-hill`.
- **Vì sao nền bị đứng thành ảnh tĩnh (đã xác nhận từ source app, không phải suy đoán):** renderer chỉ render `<video>` khi `reducedMotion === false`; `reducedMotion` đọc `SPI_GETCLIENTAREAANIMATION` của Windows. Trên máy này Windows đang **tắt animation** → app cố ý chỉ hiện poster. **Cách vòng:** thêm wallpaper dạng `image` là **WebP động** — đã đo bằng Edge headless, animated WebP vẫn chạy kể cả khi `prefers-reduced-motion: reduce`.
- **Vì sao nền của plugin hiện muộn sau khi đã vào bàn làm việc (đo 20/12):** app **không** gửi phần `plugin` của snapshot (chứa nền + theme) cho renderer lúc khởi động — `PluginAppearanceService` chỉ publish sau khi runtime sẵn sàng và service poll trúng nhịp 3s. Đo được 2 lần: app `ready` 12:09:02.144 → overlay gỡ 12:09:06.290 → app ghi `v2/appearance-cache/index.json` (lúc publish) lúc **12:09:09**; lần 16:13: ready 16:14:05.292 → overlay gỡ 16:14:09.260 → publish **16:14:13**. **Không phải do file nền**: decode ảnh 4K trong Chromium chỉ ~50ms, `contentDigest` của cả gói 56MB chỉ 75ms. **Cách đúng: dùng nền của chính app** — *MiniMax Code → Settings → Appearance → Add wallpaper* → chọn `SAO-wallpaper-4k.jpg`. Nền đó nằm trong desktop config + IndexedDB nên **có sẵn từ snapshot đầu tiên**, không phụ thuộc vòng poll của plugin; app sẽ tự bỏ lựa chọn nền của plugin (mục *Wallpaper* trong plugin settings vẫn còn để đổi lại). Trong plugin settings chỉnh *Blur 0 · Dim 24 · Reading surface 60* cho khớp với nền của plugin.
- **Bản backup của plugin không được nằm trong `~/.minimax/plugins/`:** app quét thư mục đó để lập danh sách plugin và hash lại từng file; 11 bản backup (~480MB) làm vòng `requestList()` chậm thêm ~0,8s → nền publish càng muộn. `install.ps1` (v2.4.3) ghi backup ra `~/.minimax/plugin-backups/`.
- **Phím Enter không phải lúc nào cũng tới (đo 20/12):** trang boot là một `WebContentsView` phủ lên cửa sổ app. Lúc app còn khởi động, renderer chính giành focus và phím bị nuốt — log app cho thấy Enter chỉ tới ở ~9s sau khi màn hình hiện. Trang boot tự giành lại focus mỗi 300ms và có đường **tự đi tiếp sau 2,5s**, nên boot không bao giờ bị treo. Đồng thời trang **không chờ app `ready`** trước khi vào cảnh chiến (app ghi nhớ `dismiss()` gọi sớm và bỏ overlay ngay khi ready) → overlay ngắn lại từ ~16,7s còn ~10,8s.
- **Chuyển cảnh:** chớp sáng trắng phủ toàn màn hình bật ~95ms trước khi cảnh hết, cắt sang cảnh kế dưới nền chớp, tắt chớp khi cảnh mới đã có frame (`readyState >= 3`). Không crossfade hai video 4K cùng lúc. Hai thẻ `<video>` luân phiên, preload cảnh kế, giải phóng decoder sau khi cắt.
- **Nhánh lỗi:** cảnh nào không có frame/không phát được thì bị bỏ qua và chạy tiếp cảnh sau; cả ba hỏng thì vào thẳng giao diện.
- **Giảm chuyển động (quan trọng):** nếu Windows đang **tắt animation** (Settings → Accessibility → Visual effects → *Animation effects* = Off, hoặc *Animate controls and elements inside windows* = Off) thì app báo `reducedMotion=true`. Mặc định plugin đặt *Hiệu ứng chuyển động* = **Luôn đầy đủ** nên 3 cảnh chiến vẫn phát đủ; chớp sáng bị tắt cho an toàn. Nếu muốn bám hệ thống thì đổi sang *Theo hệ thống* — lúc đó chỉ hiện màn đăng nhập tĩnh 0,9s. Đo trên máy này: `SPI_GETCLIENTAREAANIMATION=0` → `prefers-reduced-motion: reduce` = true.
- **Kích thước gói:** 20 file, ~56,2 MB (giới hạn plugin local: 16 MiB/file, 64 MiB/toàn gói); file lớn nhất 14,05 MB (scene-2-4k).
- **Bàn giao:** cảnh 3 kết thúc bằng chớp sáng trắng → `battle.hidden = true` → chớp tắt (240ms) → `dismiss()` → bàn làm việc hiện thẳng, **không có màn tối đen** ở giữa.


## Dựng lại media từ nguồn

Toàn bộ media trong plugin đều dựng lại được từ `_sources/`. Quy trình đã được **kiểm chứng bằng hash**: dựng lại rồi so SHA-256 với bản đã đóng gói — 11/11 artifact khớp tuyệt đối.

| Bước | Script | Kết quả |
|---|---|---|
| 1 | `_sources/build2/extract-frames.ps1` | 3 GIF → `in1/` (24) `in2/` (58) `in3/` (26), crop watermark |
| 2 | `_sources/build2/upscale-frames.ps1` | Real-ESRGAN 2 pass (×4 rồi ×2) → `p1_*`, `p2_*` |
| 3 | `_sources/build2/encode.ps1` | 3 cảnh chiến 4K + 1080p + poster |
| 4 | `_sources/build2/s3final.ps1` | scene 3 grade riêng (tốc tới 1,8 s) |
| 5 | `_sources/build2/build-login.ps1` | `login.mp4` + `login.jpg` |
| 6 | `_sources/build2/build-wallpaper.ps1` | 4 wallpaper (tĩnh 4K / video / poster / WebP động) |
| 7 | `_sources/build2/verify-package.ps1` | `node --check`, JSON, `PKG_DIFF=0` |

Chạy một lệnh cho toàn bộ:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\_sources\build2\build-all.ps1
```

**Cần Real-ESRGAN** (ncnn-vulkan, bản 20220424) cho bước 2 và cho ảnh nền tĩnh 4K ở bước 6: giải nén vào `_sources/build2/tools/realesrgan/` sao cho có `realesrgan-ncnn-vulkan.exe` và thư mục `models/` cạnh nó. Binary + model **không** có trong repo (94 MB) — tải lại từ
[Real-ESRGAN-ncnn-vulkan 20220424](https://github.com/xinntao/Real-ESRGAN-ncnn-vulkan/releases/tag/20220424).

Các bước còn lại chỉ cần `ffmpeg`.

> Agent nào đọc repo này: mở `skills/sao-theme-media/SKILL.md` trước — đó là bản hướng dẫn đầy đủ kèm các tham số đã chốt, các bẫy đã gặp và cách so sánh file nhị phân đúng cách.

## Bản quyền

Mã nguồn của theme (trang boot, appearance, install) do **Yuki Huynh** viết.
Ảnh nền lấy từ [Wallpaper Engine](https://www.wallpaperengine.space/wallpaper/kirito-asuna-aincrad) (workshop 3463520581, tác giả Asuki). Hình ảnh/clip lấy từ *Sword Art Online* (thuộc về các chủ sở hữu tác phẩm tương ứng) và các bài đăng Pinterest/Tumblr; phong cách HUD màn khởi động tham khảo từ dự án [antigravity-custom-theme-mod](https://github.com/furinamikuvn/antigravity-custom-theme-mod). Repo này để **dùng cá nhân / học tập**, không dùng để phát hành thương mại.
