$ErrorActionPreference = 'Stop'
$out = 'C:\Users\Yuki Huynh\Desktop\SAO Mcode Theme\_sources\build2\out\login'
$sun = Join-Path $env:TEMP 'wes\kirito-alice-asuna-crossed-swords-sunset-sword-art-online.mp4'
Write-Output '=== LOGIN CLIP: crop 1140x1080 @ x=790 (Kirito+Asuna, bo Alice) ==='
& ffmpeg -y -v error -i $sun -vf 'crop=1140:1080:790:0,eq=contrast=1.05:saturation=1.08:gamma=0.99,unsharp=3:3:0.25' -an -c:v libx264 -crf 21 -preset slow -profile:v high -pix_fmt yuv420p -movflags +faststart (Join-Path $out 'login_panel.mp4')
& ffmpeg -y -v error -ss 5.0 -i (Join-Path $out 'login_panel.mp4') -frames:v 1 -q:v 3 (Join-Path $out 'login_panel.jpg')
Write-Output '=== FRAMES ==='
& ffmpeg -y -v error -i (Join-Path $out 'login_panel.mp4') -filter_complex "[0:v]select='eq(n\,30)+eq(n\,160)+eq(n\,290)',scale=520:-1,tile=3x1" -frames:v 1 (Join-Path $out 'panel_sheet.png')
Write-Output '=== SIZES ==='
Get-ChildItem -LiteralPath $out -Filter 'login_panel*' | Select-Object Name,Length | Format-Table -AutoSize | Out-String