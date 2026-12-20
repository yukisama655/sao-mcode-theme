$ErrorActionPreference = 'Stop'
$boot = 'C:\Users\Yuki Huynh\Desktop\SAO Mcode Theme\pages\boot'
$out = 'C:\Users\Yuki Huynh\Desktop\SAO Mcode Theme\_sources\build2\out\login'
$sun = Join-Path $env:TEMP 'wes\kirito-alice-asuna-crossed-swords-sunset-sword-art-online.mp4'
Write-Output '=== LOGIN CLIP crop=1140:1080:748:0 (mep Alice, Kirito+Asuna tron ven) ==='
& ffmpeg -y -v error -i $sun -vf 'crop=1140:1080:748:0,eq=contrast=1.06:saturation=1.10:gamma=0.99,unsharp=3:3:0.25' -an -c:v libx264 -crf 21 -preset slow -profile:v high -pix_fmt yuv420p -movflags +faststart (Join-Path $out 'login_v3.mp4')
& ffmpeg -y -v error -ss 5.0 -i (Join-Path $out 'login_v3.mp4') -frames:v 1 -q:v 3 (Join-Path $out 'login_v3.jpg')
Copy-Item -LiteralPath (Join-Path $out 'login_v3.mp4') -Destination (Join-Path $boot 'login.mp4') -Force
Copy-Item -LiteralPath (Join-Path $out 'login_v3.jpg') -Destination (Join-Path $boot 'login.jpg') -Force
Write-Output '=== CHECK FRAME t=5 ==='
& ffmpeg -y -v error -ss 5.0 -i (Join-Path $boot 'login.mp4') -frames:v 1 (Join-Path $out 'v3_check.png')
Get-Item -LiteralPath (Join-Path $boot 'login.mp4'),(Join-Path $boot 'login.jpg') | Select-Object Name,Length | Format-Table -AutoSize | Out-String