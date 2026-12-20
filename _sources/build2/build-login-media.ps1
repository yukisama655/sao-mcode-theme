$ErrorActionPreference = 'Stop'
$out = 'C:\Users\Yuki Huynh\Desktop\SAO Mcode Theme\_sources\build2\out\login'
$sun = Join-Path $env:TEMP 'wes\kirito-alice-asuna-crossed-swords-sunset-sword-art-online.mp4'
Write-Output '=== CROP LOGIN (x=720 w=1200) ==='
& ffmpeg -y -v error -i $sun -vf 'crop=1200:1080:720:0,eq=contrast=1.05:saturation=1.08:gamma=0.99,unsharp=3:3:0.2' -an -c:v libx264 -crf 21 -preset slow -profile:v high -pix_fmt yuv420p -movflags +faststart (Join-Path $out 'login_crop.mp4')
Write-Output '=== FRAME CHECK t=1 t=5 t=9.5 ==='
& ffmpeg -y -v error -ss 1 -i (Join-Path $out 'login_crop.mp4') -frames:v 1 (Join-Path $out 'lc_t1.png')
& ffmpeg -y -v error -ss 5 -i (Join-Path $out 'login_crop.mp4') -frames:v 1 (Join-Path $out 'lc_t5.png')
& ffmpeg -y -v error -ss 9.5 -i (Join-Path $out 'login_crop.mp4') -frames:v 1 (Join-Path $out 'lc_t95.png')
& ffmpeg -y -v error -i (Join-Path $out 'login_crop.mp4') -filter_complex "[0:v]select='eq(n\,30)+eq(n\,150)+eq(n\,285)',scale=560:-1,tile=3x1" -frames:v 1 (Join-Path $out 'lc_sheet.png')
Write-Output '=== WEBP VARIANTS ==='
$wall = 'C:\Users\Yuki Huynh\Desktop\SAO Mcode Theme\wallpapers\kirito-asuna-scene.mp4'
foreach ($q in 46,50,54) {
  $p = Join-Path $out ("wall_q$q.webp")
  & ffmpeg -y -v error -i $wall -vf 'fps=12,scale=1920:-2:flags=lanczos' -c:v libwebp_anim -quality $q -loop 0 -an $p
  $sz = (Get-Item -LiteralPath $p).Length
  Write-Output ("q$q => " + [math]::Round($sz/1MB,2) + ' MB')
}
Write-Output '=== SIZES ==='
Get-ChildItem -LiteralPath $out | Select-Object Name,Length | Format-Table -AutoSize | Out-String