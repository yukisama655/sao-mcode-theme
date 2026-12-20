# AGENTS.md — SAO Theme (MiniMax Code)

Plugin appearance cho MiniMax Code: theme tối + nền động + màn khởi động kiểu **game client SAO**
(màn đăng nhập → LINK START → 3 cảnh chiến 4K → tối hẳn rồi mở bàn làm việc).
Plugin name: `sao-theme`, version ở `.minimax-plugin/plugin.json`.

## Cấu trúc

| Đường dẫn | Vai trò |
|---|---|
| `.minimax-plugin/plugin.json` | manifest (name `sao-theme`; version ở đây) |
| `appearance/appearance.json` | theme `sao-deep-dive` (dark-only), **3 wallpaper** (`kirito-asuna-4k` = ảnh tĩnh 4K, `kirito-asuna-motion` = WebP động, `kirito-asuna-hill` = video + poster), page boot, settings `mode` / `flashes` / `quality` / `motion` |
| `pages/boot/index.html` | màn khởi động: HTML+CSS+JS inline; nói với app qua `window.mcodeAppearance` |
| `pages/boot/login.mp4`, `login.jpg` | art **màn đăng nhập** (cảnh kiếm chéo hoàng hôn, crop bỏ Alice; 1140×1080, 2,72 MB) |
| `pages/boot/scene-{1,2,3}-4k.mp4`, `-1080p.mp4` | 3 cảnh chiến (H.264, 30fps, không audio) |
| `pages/boot/scene-{1,2,3}.jpg` | poster 1920×1080 |
| `wallpapers/kirito-asuna-4k.jpg` | **nền mặc định**: ảnh tĩnh 3840×2160 (đồng hoa hoàng hôn, nâng nét Real-ESRGAN, 1,3 MB) |
| `wallpapers/kirito-asuna-motion.webp` | nền dạng **ảnh động WebP** 1920×1080@12fps, 131 frame, lặp vô hạn (7,25 MB) |
| `wallpapers/kirito-asuna-scene.mp4`, `kirito-asuna-poster.jpg` | nền dạng **video** 1920×1080@60fps (11s lặp) + poster frame đầu |
| `install.ps1` | copy plugin sang `%USERPROFILE%\.minimax\plugins\sao-theme`, backup bản cũ, **xoá nội dung cũ trước khi copy** (tránh file rác) |
| `scripts/set-wallpaper.ps1` | đổi nền đang dùng theo id (`-ItemId kirito-asuna-4k` / `kirito-asuna-motion` / `kirito-asuna-hill`); `-List` in danh sách. **Giữ nguyên cách cài nền video.** |
| `skills/sao-theme-media/SKILL.md` | **skill tái hiện media** cho agent: tách frame → ESRGAN 2 pass → encode → login → wallpaper → install + verify. Khai báo trong `plugin.json` (`skills`) → trong session có plugin này thì skill hiện tên `sao-theme:sao-theme-media` |
| `demo/index.html` | bản demo HTML 3 giai đoạn đã được duyệt (không cài vào app) |
| `_sources/` | **nguồn gốc media + script dựng** (không cài vào app, nhưng **đã push** lên GitHub); file trung gian và binary tool thì ignore |

## Lệnh verify

Không có test tự động. Thứ tự:

1. Trích `<script>` của `pages/boot/index.html` rồi `node --check`.
2. Parse JSON: `appearance/appearance.json`, `.minimax-plugin/plugin.json` (không BOM, không comment).
   File `.md` trong repo phải là **LF**: `lint-skill.js` dùng regex JS nên không parse được frontmatter có `\r` (`frontmatter.name is missing`). Repo có `.gitattributes` ép `*.md text eol=lf` — đừng xoá file này.
3. `powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1` — copy sang `sao-theme`, backup bản cũ.
4. Chạy `_sources/build2/verify-package.ps1` — in `NODE_CHECK_OK`, `JSON_OK`, `PLUGIN_SKILLS=`, `PKG_DIFF=0` (0 = gói đã cài khớp repo từng byte).
5. Mở thẳng `pages/boot/index.html` trong Edge (không có `mcodeAppearance` thì dùng nhánh fallback) hoặc mock `window.mcodeAppearance` qua CDP: đo `getSettings → onProgress/onReady → dismiss`.
6. Trong app: `plugin_list` phải thấy `sao-theme` local, enabled; cache `v2/appearance-cache/index.json` có page boot + theme. Chọn theme/nền/khởi động trong plugin settings (`minimax://plugin/details?name=sao-theme`), rồi **restart MiniMax Code**.

## Quy tắc đã đo được (đừng vô hiệu hoá)

- **Giới hạn gói local V1:** ≤ 16 MiB mỗi file, ≤ 64 MiB toàn bộ plugin cài, ≤ 1024 file. Gói hiện tại (v2.6.0): **21 file / 57,44 MB** (thêm `skills/sao-theme-media/SKILL.md`).
  Encode hiện tại: 4K CRF 20 `-tune animation` (5,54 + 14,05 + **8,56** MB — cảnh 3 grade 2 tầng unsharp + tăng tốc),
  1080p CRF 21 (2,32 + 5,46 + **3,33** MB), poster 1080p (~0,33 MB × 3), login 2,72 + poster 0,15 MB,
  nền tĩnh 4K 1,3 MB, nền WebP động 7,25 MB, nền video 5,37 + poster 0,18 MB. CRF 17 cho scene-2 tới 28,4 MB (vượt 16 MB/file) —
  đừng hạ CRF sâu; script tự nâng CRF đến mức ≤ 15,5 MB/file.
- **Nền tĩnh là do APP, không phải lỗi plugin:** renderer chỉ phát `<video>` khi `reducedMotion === false`.
  `reducedMotion` đọc từ `SPI_GETCLIENTAREAANIMATION` của Windows. Máy này đang **tắt animation** → app cố ý chỉ render poster.
  **Cách vòng đã verify:** dùng wallpaper dạng `image` là **WebP động** — Edge render CSS background động kể cả khi
  `prefers-reduced-motion: reduce` (đo bằng 2 screenshot SHA256 khác nhau). Mục `kirito-asuna-hill` (video) giữ lại làm
  lựa chọn thứ hai cho máy bật animation. **Đừng xoá mục WebP.**
- **Nền mặc định (v2.4.0) là ảnh tĩnh 4K:** `wallpapers/kirito-asuna-4k.jpg` (3840×2160) — nguồn Pinterest
  `i.pinimg.com/originals/e2/5e/36/e25e3636b4f036c00b2fc22e2dcc262b.jpg` (1920×1080), nâng `realesrgan-x4plus-anime -s 4`
  → 7680×4320 → Lanczos 3840×2160 + `unsharp=5:5:0.25`, `-q:v 2` → 1,3 MB.
- **CÁCH CÀI NỀN VIDEO (đừng quên):** `scripts/set-wallpaper.ps1 -ItemId kirito-asuna-hill` (nền video) hoặc
  `-ItemId kirito-asuna-motion` (WebP động). Script sửa `pluginAppearance.selections.wallpaper` trong config app,
  tự backup và check id hợp lệ; `-List` in ra các id. **Nhớ:** nền `video` chỉ chạy khi app báo `reducedMotion=false`
  (Windows bật animation) — máy này đang tắt nên chỉ thấy poster.
- **Thời gian intro trong `pages/boot/index.html` (v2.4.3):** màn đăng nhập gõ tay `KIRITO` (~0,41s) →
  **chờ Enter / click `LOG IN`, tự đi tiếp sau 2500ms** (`T.waitEnter`) → **LINK START + thanh loading 2000ms** →
  cảnh 1/2/3 = 1,68 / 2,32 / **1,8**s (tổng 5,8s) → chớp sáng tắt, `battle.hidden = true` → `dismiss()`.
  Hằng số nằm trong object `T` (`load: 2000`, `waitEnter: 2500`) + mảng `CLIP_MS` đầu script;
  **AGENTS.md và code phải khớp nhau** khi sửa.
- **Bàn giao sang app (đổi 20/12 lần 2):** **đã bỏ hẳn veil đen** theo yêu cầu người dùng. Cảnh 3 kết thúc bằng chớp sáng trắng,
  chớp tắt (240ms) → **settle** → `battle.hidden = true` → `dismiss()` → bàn làm việc hiện thẳng. Không còn `.veil` trong DOM/CSS.
  (Bản trước có veil đen 520→260→380→`dismiss()`→520 — đã bỏ, **đừng thêm lại**.)
- **NỀN + THEME CỦA PLUGIN TỚI MUỘN SAU KHI ĐÃ VÀO BÀN LÀM VIỆC — nguyên nhân & cách xử lý (đo 20/12, v2.4.3):**
  App **không** gửi phần `plugin` của snapshot (chứa **nền + theme**) cho renderer lúc khởi động.
  `PluginAppearanceService` chỉ publish sau khi runtime sẵn sàng và service poll trúng nhịp 3s:
  `start()` → `tick()` → `requestList()` → `buildIndex()` → `publish()` → `broadcastAppearance()`
  → `emitDesktopAppearanceCommitted()` → preload nhận `DESKTOP_APPEARANCE_CHANGED`.
  Đo được 2 lần: app `ready` 12:09:02.144 → overlay gỡ 12:09:06.290 → app ghi
  `%USERPROFILE%\.minimax\v2\appearance-cache\index.json` (lúc publish) lúc **12:09:09** (ready+6,9s);
  lần 16:13: ready 16:14:05.292 → overlay gỡ 16:14:09.260 → publish **16:14:13** (ready+7,7s).
  ⇒ nền của plugin luôn tới **sau** bàn làm việc vài giây. **Không phải do file nền:** decode ảnh 4K
  trong Chromium chỉ **~50ms**, `contentDigest` của gói 56MB chỉ **75ms** (khớp đúng digest của app).
  **ĐÃ THỬ VÀ ĐÃ BỎ (v2.4.2):** giữ overlay thêm (settle 7,5s tính từ `ready`) — không ăn: publish vẫn
  tới sau mốc đó, và sự kiện `appearance` **không** phải tín hiệu (payload không chứa nền, app chỉ gửi
  khi payload đổi) nên thoát sớm bị đánh lừa; chỉ làm boot dài thêm. **CÁCH ĐÚNG: dùng nền CỦA CHÍNH APP**
  (`Settings → Appearance → Add wallpaper`) — nền đó nằm trong desktop config + IndexedDB nên có sẵn từ
  snapshot đầu tiên, không phụ thuộc vòng poll của plugin. Khi app có nền riêng thì nó **xoá**
  `pluginAppearance.selections.wallpaper` → plugin không còn publish nền nữa.
- **KHÔNG để bản backup của plugin nằm trong `~/.minimax/plugins/` (đo 20/12):** app quét thư mục này để
  lập danh sách plugin và **hash lại từng file** (`contentDigest`). 11 bản backup (~480MB) làm vòng
  `requestList()` chậm thêm ~0,8s → publish ngoạn hình tới muộn hơn. `install.ps1` (v2.4.3) ghi backup
  ra `~/.minimax/plugin-backups/` thay vì nằm trong thư mục plugins.
- **Màn đăng nhập kiểu game client (20/12):** panel bên trái (tag `AINCRAD · SEASON ONE`, wordmark `SWORD ART ONLINE`,
  ô `PLAYER NAME` gõ tay `KIRITO`, nút `LOG IN`, footer `OPTION · LOG OUT`), art bên phải. Art là **file riêng**
  `login.mp4` (cảnh kiếm chéo hoàng hôn) — **không dùng lại ảnh wallpaper**, nếu không người dùng thấy trùng hình.
- **Crop art login:** source 1920×1080 có 3 nhân vật (Alice – Kirito – Asuna). Dùng `crop=1140:1080:748:0` để bỏ hẳn Alice
  mà giữ vai + cả hai tay giơ kiếm chéo của Kirito. Mảng xanh ở vai trái Kirito là **tay trái cầm kiếm của chính Kirito**, không phải Alice.
- **KHÔNG đưa chữ MINIMAX CODE vào nội dung hiển thị** của màn khởi động (người dùng yêu cầu 19/12 — nhìn quê mùa). Setup là SAO: nhân vật = Kirito × Asuna, tiêu đề = SWORD ART ONLINE / LINK START.
- **Chỉ fade video vào khi `readyState >= 3`** (canplay). Nếu không sẽ "họp đen" giữa cảnh.
- **Chỉ một lớp video hiện tại; cắt bằng chớp sáng** (`#flash`: trắng khi `flashes=true`, nền tối khi tắt) — không crossfade 2 video 4K. Hai thẻ video `v0/v1` luân phiên: preload cảnh kế vào thẻ rỗng, `cancelRelease` trước khi gán src mới, giải phóng decoder ~420ms sau khi cắt.
- **Cảnh 3 bị mờ là do NGUỒN, không do encode:** clip gốc là GIF 500×281 **đã motion blur sẵn** (đã thử cả 5 biến thể tumblr — tất cả 500×280; `_sources/hires/tumblr_*_720.mp4` và `1080.mp4` là stub 14 byte, `540` và `1280` là cùng một file 500×280 → không có bản cao hơn).
  Grade hiện tại (đổi 20/12, chọn bằng lapVar + so 1:1): `unsharp=5:5:0.70:5:5:0.0` + `unsharp=13:13:0.50:13:13:0.0` + `eq=contrast=1.12:saturation=1.20:gamma=0.98` + `setpts=0.73*PTS` (2,6s → 1,9s) — 2 tầng unsharp (nhoe + ngoang rộng) thay cho 1 tầng `unsharp=7:7:0.75` cũ.
  lapVar 1080p (vùng `600x600+600+250`, trung bình 54 frame): bản cũ **1695** → bản mới **2566** (×1,51). Đã thử và **loại**: `hqdn3d` trước unsharp (1905, mất nét) và làm nét khung nguồn 500px trước khi upscale (3624 nhưng biến texture nền thành nhiễu — over-process); CRF 18 chỉ +0,6% lapVar nhưng +3 MB → không đáng.
  Poster `scene-3.jpg` resize 1920×1080 cho khớp scene-1/2 (trước đó là 3840×2160).
  Đo lapVar: bản 1-pass 273,5 → bản 2-pass 914,7 (cao nhất trong 3 cảnh) → cảnh 3 **không mờ hơn về cấu trúc**, chỉ nội dung nguồn mềm.
- **Chớp trước khi hết cảnh ~95ms** (`waitSceneEnd` đặt timer `ms - 95`); khi `ended` mà chớp chưa bật thì bật và chờ ~85ms trước khi đổi cảnh.
- **Chớp sáng tắt khi hệ thống báo giảm chuyển động** (`S.flashes = flashes && !sysReduced`, đo 20/12) — trên máy này `sysReduced=true` nên mặc định **không có chớp sáng**.
- **Nhịp cảnh: mỗi cảnh phát đúng 1 lần** (người dùng chốt 19/12 — không lặp vòng; đừng bật lại `loop`).
- **`body.reduced` tắt mọi animation/transition.** Khi `appearance.reducedMotion` (hoặc `prefers-reduced-motion` lúc mở standalone) bật: không chớp, không 3 cảnh, chỉ màn đăng nhập tĩnh 0,9s rồi fade + `dismiss()`. **Máy test có `SPI_GETCLIENTAREAANIMATION=0` (Windows tắt animation) → app luôn báo `reducedMotion=true`.** Vì vậy có setting `motion` (`system` / `full` / `reduced`): `full` ép hiện đủ 3 cảnh chiến dù hệ thống tắt animation. Đừng xoá setting này nếu chưa hỏi người dùng.
- **`mode`:** `off` → `dismiss()` ngay; `short` → đăng nhập → Enter → LINK START rồi vào thẳng (không cảnh chiến);
  `full` → đăng nhập → Enter → LINK START → cảnh 1 → 2 → 3 → chớp → ẩn battle → `dismiss()`.
- **Màn đăng nhập chờ Enter (đo được 20/12):** `waitForStart()` nghe `keydown` Enter/NumpadEnter/Space **và** click nút
  `LOG IN` (nút là `<button>` thật). **Enter KHÔNG phải lúc nào cũng tới:** lúc app còn khởi động, renderer chính
  giành focus và phím bị nuốt — log app cho thấy Enter chỉ tới ở ~9s sau khi màn hình hiện.
  Vì vậy: (1) có **focus guard** (`window.focus()` mỗi 300ms cho tới khi bắt đầu), (2) có fallback **2500ms**
  (`T.waitEnter`) tự đi tiếp. **Đừng bỏ fallback**, nếu không app kẹt ở màn đăng nhập.
- **KHÔNG chờ app `ready` trước khi vào cảnh chiến (đo 20/12):** `BootSequence.dismiss()` ghi nhớ dismiss gọi trước
  `ready` và bỏ overlay ngay khi app ready. Chờ ready trước cảnh chiến làm overlay kéo dài thêm ~5,8s
  (đo được trong app: overlay 16,7s → còn 10,8s sau khi bỏ chờ ready).
- **TRẦN của mọi boot overlay là `ready` của app (đo 20/12):** log app cho thấy `ready elapsedMs` = 4,7 / 5,2 / 6,3 /
  7,7 / 10,5 / 20,5s (biến động lớn theo tải máy). App giữ overlay tới lúc đó → **plugin không thể làm boot
  nhanh hơn mức này**; muốn cắt thì phải cắt nội dung của chính trang boot.
- **4K KHÔNG làm chậm trang boot (đo 20/12):** DPR 1 (1080p) `dismiss` 10.742ms vs DPR 2 (4K) 10.724ms → **đừng
  đổi setting `quality` để tối ưu boot**, không có lợi ích nào đo được.
- **`onProgress` chỉ ghi stage vào biến nội bộ**, không hiện chữ — bỏ HUD giả theo yêu cầu 19/12.
- **`Esc` và nút SKIP:** gọi `skipNow()` → `closeOut()` (tối → `dismiss()` → mở veil). Host cũng tự xử lý Esc.
- **Theme chỉ có mode dark** → app khoá dark mode khi áp dụng (ghi rõ trong README).
- Trang boot chạy trong sandbox: không mạng, không CDN; mọi tài nguyên dùng đường dẫn tương đối trong `pages/boot/`.
- **Không tự áp dụng theme/nền/boot thay người dùng** — cài xong chỉ đưa link `minimax://plugin/details?name=sao-theme`.
- **App không tự bật theme/nền.** State nằm ở `AppData\Roaming\MiniMax Agent\minimax-agent-config.json`:
  `pluginAppearance.selections.wallpaper = {pluginKey, itemId}` và `config.appearance.themePackId`.
  `themePackId` của theme plugin = `plugin:` + sha256(`theme\0<pluginKey>\0<itemId>`) cắt 32 hex
  (sao-theme@local/sao-deep-dive → `plugin:0fc70dfa3d004b7e0c1b75ef831ca086`).
  Wallpaper chỉ hiện trong plugin settings, **không** có trong Settings → Appearance.
  **Khi xoá/đổi tên plugin, phải trỏ `selections.wallpaper` sang plugin mới** — nếu không app rơi về wallpaper rỗng
  và không hiện gì (đã xảy ra: `sao-boot@local`/`kirito-asuna` → phải là `sao-theme@local`/...).
  **Đổi `itemId` wallpaper trong config là đủ** — lúc khởi động app tự dựng lại cache unit từ khai báo trong plugin
  (`service.js` → `resolveWallpaper`), không cần xoá cache thủ công.

## Quy trình dựng media (đã verify bằng hash — đọc `skills/sao-theme-media/SKILL.md`)

**Các script dựng nằm trong `_sources/build2/`, tự resolve đường dẫn tương đối (chạy được từ máy khác, không hardcode đường dẫn máy cũ):**

| Script | Việc |
|---|---|
| `extract-frames.ps1` | tách frame từ 3 GIF → `in1/` (24) `in2/` (58) `in3/` (26), crop watermark 12px (clip1) / 18px (clip3) |
| `upscale-frames.ps1` | Real-ESRGAN 2 pass: `p1_*` (×4) → `p2_*` (×2) |
| `encode.ps1` | `p2_*` → `scene-{1,2,3}-4k.mp4` / `-1080p.mp4` + poster; 4K CRF 20 tự tăng tới ≤ 15,5 MB |
| `s3final.ps1` | scene 3 grade riêng (`setpts=0.73` → 1,8 s) |
| `build-login.ps1` | `login.mp4` + `login.jpg` (crop `1140:1080:748:0`) |
| `build-wallpaper.ps1` | 4 wallpaper: ảnh tĩnh 4K / video / poster / WebP động |
| `build-all.ps1` | chạy đúng thứ tự toàn bộ 7 bước |
| `verify-package.ps1` | `node --check` + JSON + `PKG_DIFF` |

**ĐÃ VERIFY (dựng lại rồi so hash, không phải so mắt):**

- **11/11 artifact khớp SHA-256 tuyệt đối** với bản đã đóng gói: `scene-1/2/3` (4K + 1080p + poster) + `login.mp4` + `login.jpg` + `kirito-asuna-4k.jpg` + `kirito-asuna-scene.mp4` + `kirito-asuna-poster.jpg` + `kirito-asuna-motion.webp`.
- **3 nguồn GIF → frame**: hash từng file `f%03d.png` khớp tuyệt đối với `in1/in2/in3` đã có (0/108 lệch).
- **Real-ESRGAN 2 pass**: `p1_1/f001.png` và `p2_1/f001.png` dựng lại → PSNR = **inf** (khớp từng pixel).
- **Tham số đã chốt (đừng sửa):** clip login crop `1140:1080:748:0` + `eq=contrast=1.06:saturation=1.10:gamma=0.99` + `unsharp=3:3:0.25` — lệch 2px là mất ~18 dB PSNR; grade `eq=contrast=1.05:saturation=1.08` (bản cũ) sai.
- **Nguồn nền 4K**: `_sources/wallpaper-bloom-1920x1080.jpg` → ESRGAN `realesrgan-x4plus-anime -s 4` → 7680×4320 → Lanczos 3840×2160 + `unsharp=5:5:0.25` → `-q:v 2`.
- **Nguồn nền video**: `_sources/wallpaper-aincrad.mp4` → `-c copy -movflags +faststart`; **không** AI-upscale (giữ nét vẽ gốc).
- **So sánh file nhị phân**: dùng `git hash-object <file>` vs `git rev-parse HEAD:<file>` — redirect `>` của PowerShell 5.1 làm hỏng file nhị phân và báo sai lệch.

**ĐÃ XOÁ (script cũ, sai hoặc chết — đừng gọi lại):** `build-final-media.ps1` (crop sai 1130@790), `wall.ps1` (Real-ESRGAN truyền output là thư mục → lỗi "inputpath and outputpath"), `wallvideo.ps1` / `finalize.ps1` / `finalize.js` / `wp.js` (định nghĩa wallpaper video kiểu v2.2.0 — không còn dùng), `build-login-media*.ps1` / `build-login-v3.ps1` / `build-login-final.ps1` (biến thể thử nghiệm), `run-all*.ps1` (thay bằng `build-all.ps1`).

## Ghi chú môi trường / quy trình dựng media

- Máy test: Windows 11, 4K 3840×2160 scale 175% (viewport CSS ~2194×1234, DPR 1.75 → `pixW=3840` → chọn bản 4K), Intel Iris Xe.
- Nguồn: `_sources/gif-1.gif` (500×277, 24 frame), `_sources/pinA-38632509300800669.gif` (600×338, 58 frame),
  `_sources/tumblr-3.gif` (500×281, 26 frame), `_sources/pinB-586945763982755001.jpg` (1200×675).
- Crop watermark trước khi phóng: clip 1 cắt 12px trên, clip 3 cắt 18px trên, clip 2 giữ nguyên.
- Phóng nét: Real-ESRGAN ncnn-vulkan (bản 20220424) **2 pass**: pass 1 `realesr-animevideov3 -s 4` (500px → 2000px),
  pass 2 `-s 2` trên output pass 1 (→ 4000px / 4800px) rồi mới ffmpeg Lanczos → 3840×2160 + `unsharp=5:5:0.25`,
  `fps=30`, `-tune animation`. Ảnh nền: `realesrgan-x4plus-anime -s 4` rồi `-s 2`.
  **Một pass là KHÔNG đủ:** đo bằng biến thiên Laplacian trên crop 900×900 của cùng chuỗi khung hình (23-24 frame) —
  bản 1 pass (Lanczos thuần) = **16,6**, bản 2 pass = **134,9** (CRF 24) / **141,4** (CRF 20): nét hơn ~8×.
  Tốc độ pass 2 trên Iris Xe: ~8,6 s/frame (4000×2120), ~16 s/frame (4800×2704).
  Công cụ ở `_sources/build2/tools/realesrgan` — **đã push lên GitHub** (binary + model 94 MB, BSD-3-Clause,
  file `LICENSE` đi kèm) nên clone về là dựng được ngay, không phải tải thêm. **Repo bật
  `git sparse-checkout` loại thư mục này khỏi working tree** (binary nằm trong git, không nằm trên ổ);
  muốn lấy lại thì `git sparse-checkout set "/*"` — `git checkout` KHÔNG có tác dụng khi exclusion còn bật.
  Bản gốc: `realesrgan-ncnn-vulkan` 20220424, model đặt trong `_sources/build2/tools/realesrgan/models/`.
  Dựng lại: `_sources/build2/encode.ps1` (4K + 1080p + poster, tự nâng CRF nếu vượt 15,5 MB), `_sources/build2/s3final.ps1` (scene 3) và `_sources/build2/build-wallpaper.ps1` (nền).
- **Wallpaper WebP động:** `ffmpeg -i wallpapers/kirito-asuna-scene.mp4 -vf 'fps=12,scale=1920:-2:flags=lanczos'
  -c:v libwebp_anim -quality 46 -loop 0 -an wallpapers/kirito-asuna-motion.webp` → 131 frame, 7,25 MB.
- Trang boot standalone: khi không có `mcodeAppearance` sẽ dùng mặc định `mode=full`, `quality=auto`, `ready` sau 800ms, không gọi được `dismiss` — chỉ để xem thử, không phải trạng thái chạy thật.
- Lần đo **20/12 (v2.4.1)** trên Edge headless (1920×1080, mock `mcodeAppearance` {mode:full, flashes:true, quality:auto,
  motion:full}): **không nhấn gì** → console `bat dau (timeout)` → `dismiss()` lúc **10,78s**;
  **nhấn Enter lúc 1,5s** → console `bat dau (enter)` → `dismiss()` lúc **9,71s**.
  Cả 3 cảnh chiến đều phát đủ, console không có exception. Ở DPR 2 (pixW 3840) chọn đúng `scene-*-4k.mp4`.
- **Đo trong app thật (20/12 11:25, v2.4.1):** `ready` 6.278s, overlay thật **12.285s** (lần trước 11:20 của
  bản cũ hơn: `ready` 7.701s, overlay 16.739s).
- **Công cụ đo (dùng cho mọi lần tối ưu sau):** `_sources/build2/boot-log.ps1` in timeline boot từ log app
  (`ready` = trần của app, `overlay` = tổng thời gian thật); `_sources/build2/measure-boot.cjs` đo timeline
  trang boot (tham số DPR để so 1080p vs 4K); `_sources/build2/list-locales.js` in ra danh sách ngôn ngữ app
  đóng gói — app **chỉ có `runtime-i18n/en.js` + `runtime-i18n/zh-Hans.js`, không có tiếng Việt**
  (nhưng trang boot là HTML của plugin nên chữ trên đó kiểm soát được).
