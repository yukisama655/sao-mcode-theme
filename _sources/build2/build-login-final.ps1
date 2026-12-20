$ErrorActionPreference = 'Stop'
$boot = 'C:\Users\Yuki Huynh\Desktop\SAO Mcode Theme\pages\boot'
$out = 'C:\Users\Yuki Huynh\Desktop\SAO Mcode Theme\_sources\build2\out\login'
$sun = Join-Path $env:TEMP 'wes\kirito-alice-asuna-crossed-swords-sunset-sword-art-online.mp4'
Write-Output '=== LOGIN CLIP 820x1080 @ x=790 (Kirito + Asuna) ==='
& ffmpeg -y -v error -i $sun -vf 'crop=820:1080:790:0,eq=contrast=1.06:saturation=1.10:gamma=0.99,unsharp=3:3:0.25' -an -c:v libx264 -crf 21 -preset slow -profile:v high -pix_fmt yuv420p -movflags +faststart (Join-Path $out 'login_final.mp4')
& ffmpeg -y -v error -ss 5.0 -i (Join-Path $out 'login_final.mp4') -frames:v 1 -q:v 3 (Join-Path $out 'login_final.jpg')
Copy-Item -LiteralPath (Join-Path $out 'login_final.mp4') -Destination (Join-Path $boot 'login.mp4') -Force
Copy-Item -LiteralPath (Join-Path $out 'login_final.jpg') -Destination (Join-Path $boot 'login.jpg') -Force
& ffprobe -v error -select_streams v:0 -show_entries stream=width,height,r_frame_rate -show_entries format=duration -of default=noprint_wrappers=1 (Join-Path $boot 'login.mp4')
Get-ChildItem -LiteralPath $boot -Filter 'login*' | Select-Object Name,Length | Format-Table -AutoSize | Out-String