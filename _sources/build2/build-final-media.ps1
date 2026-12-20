$ErrorActionPreference = 'Stop'
$boot = 'C:\Users\Yuki Huynh\Desktop\SAO Mcode Theme\pages\boot'
$wall = 'C:\Users\Yuki Huynh\Desktop\SAO Mcode Theme\wallpapers'
$out = 'C:\Users\Yuki Huynh\Desktop\SAO Mcode Theme\_sources\build2\out\login'
$sun = Join-Path $env:TEMP 'wes\kirito-alice-asuna-crossed-swords-sunset-sword-art-online.mp4'
Write-Output '=== LOGIN CLIP 1130x1080 @ x=790 (Kirito + Asuna, khong Alice) ==='
& ffmpeg -y -v error -i $sun -vf 'crop=1130:1080:790:0,eq=contrast=1.05:saturation=1.08:gamma=0.99,unsharp=3:3:0.25' -an -c:v libx264 -crf 21 -preset slow -profile:v high -pix_fmt yuv420p -movflags +faststart (Join-Path $out 'login_final.mp4')
& ffmpeg -y -v error -ss 5.0 -i (Join-Path $out 'login_final.mp4') -frames:v 1 -q:v 3 (Join-Path $out 'login_final.jpg')
Copy-Item -LiteralPath (Join-Path $out 'login_final.mp4') -Destination (Join-Path $boot 'login.mp4') -Force
Copy-Item -LiteralPath (Join-Path $out 'login_final.jpg') -Destination (Join-Path $boot 'login.jpg') -Force
Write-Output '=== WALLPAPER DONG (animated webp 1920x1080 12fps q46) ==='
& ffmpeg -y -v error -i (Join-Path $wall 'kirito-asuna-scene.mp4') -vf 'fps=12,scale=1920:-2:flags=lanczos' -c:v libwebp_anim -quality 46 -loop 0 -an (Join-Path $wall 'kirito-asuna-motion.webp')
Write-Output '=== SIZES ==='
Get-ChildItem -LiteralPath $boot -File | Select-Object Name,Length | Format-Table -AutoSize | Out-String
Get-ChildItem -LiteralPath $wall -File | Select-Object Name,Length | Format-Table -AutoSize | Out-String