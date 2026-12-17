# SAO Mcode Theme

Theme + màn khởi động kiểu Sword Art Online cho **MiniMax Code**, chuẩn bị sẵn cho màn **4K 144Hz**.

![Màn khởi động](pages/boot/g1.jpg)

## Yêu cầu

- MiniMax Code **3.1.27** trở lên (plugin `schemaVersion: 1`)
- Windows 11
- Màn 4K: tự động dùng bản 4K. Màn nhỏ: tự động dùng bản 1080p — không cần chọn tay.

## Cài đặt

### Cách 1 — tự động (PowerShell)

Mở PowerShell tại thư mục này rồi chạy:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

Script sẽ:

1. Sao lưu plugin `sao-boot` cũ (nếu có) thành `sao-boot.backup-<thời gian>`
2. Copy theme vào `%USERPROFILE%\.minimax\plugins\sao-boot`

### Cách 2 — thủ công

Copy toàn bộ nội dung thư mục này (kể cả thư mục `.minimax-plugin`) vào:

```
%USERPROFILE%\.minimax\plugins\sao-boot\
```

### Sau khi cài

**Khởi động lại MiniMax Code.** Màn khởi động chỉ hiện lúc launch, và theme + ảnh nền cũng cần app đọc lại.

## Bên trong có gì

| Đường dẫn | Nội dung |
|---|---|
| `.minimax-plugin/plugin.json` | metadata của plugin |
| `appearance/appearance.json` | theme tối SAO, ảnh nền, tuỳ chọn màn khởi động |
| `pages/boot/index.html` | màn khởi động: LINK START rồi 3 cảnh chiến full màn hình, chuyển cảnh bằng chớp sáng cắt qua nền đen |
| `pages/boot/*-4k.mp4` | 3 cảnh chiến bản 4K — 3840×2160 |
| `pages/boot/*-1080p.mp4` | 3 cảnh chiến bản 1080p cho màn nhỏ / máy yếu |
| `pages/boot/*.jpg` | poster của từng cảnh + ảnh nền ngân hà sao 4K |
| `wallpapers/kirito-asuna.jpg` | ảnh nền tĩnh 4K của ứng dụng (3840×2160, không nội suy) |

## Tuỳ chọn trong app

Mở **Settings → Appearance**:

- **Màn khởi động**: `Đầy đủ` (LINK START + 3 cảnh chiến) / `Rút gọn` (chỉ LINK START) / `Tắt`
- **Hiệu ứng chớp sáng**: bật/tắt vệt sáng và sương mù khi chuyển cảnh
- **Chất lượng video**: `Tự động theo màn hình` (4K trên màn ≥ 2800px) / `Ưu tiên mượt` (luôn 1080p — dùng khi máy không decode phần cứng được 4K)

> Nếu Windows đang bật *"Giảm chuyển động"*, màn khởi động tự tắt animation — hình ảnh vẫn hiện.

## Ghi chú

- Ảnh nền là **ảnh tĩnh**, không phải video: một khung hình 3840×2160 chụp trực tiếp từ màn 4K.
- Toàn bộ nội dung đã được kiểm tra trên MiniMax Code 3.1.27, màn 4K 144Hz (3840×2160, scale 175%).

## Bản quyền

Mã nguồn của theme (CSS/JS màn khởi động, metadata) do **Yuki Huynh** viết.
Các hình ảnh và clip trong `pages/boot/` cùng `wallpapers/` lấy từ **Wallpaper Engine** (cảnh Sword Art Online), thuộc sở hữu của chủ sở hữu tác giả tương ứng. Repo này để **dùng cá nhân / học tập**, không dùng để phát hành thương mại.
