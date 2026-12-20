$ErrorActionPreference = 'Continue'
$b = 'C:\Users\Yuki Huynh\Desktop\SAO Mcode Theme\_sources\build2'
$repo = 'C:\Users\Yuki Huynh\Desktop\SAO Mcode Theme'
$out = Join-Path $b 'out'

Write-Output '=== wait wall_p2 (hien thi duoc neu job chua xong) ==='
$deadline = (Get-Date).AddMinutes(40)
while ((Get-Date) -lt $deadline) {
  $f = Get-ChildItem -Path (Join-Path $b 'wall_p2') -Filter '*.png' -File -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($f) { Write-Output ('wall_p2 co: ' + $f.Name + ' ' + [math]::Round($f.Length/1MB,1) + ' MB'); break }
  Start-Sleep -Seconds 20
}
if (-not $f) { throw 'wall_p2 khong sanh duoc' }

Write-Output '=== WALL VIDEO ==='
& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $b 'wallvideo.ps1')
Write-Output ('wallvideo exit=' + $LASTEXITCODE)

$vid = Join-Path $out 'wall-zoom-4k.mp4'
$target = Join-Path $repo 'wallpapers\kirito-asuna-zoom-4k.mp4'
$crf = 24
Copy-Item -LiteralPath $vid -Destination $target -Force
while ($true) {
  $sz = (Get-Item $target).Length
  Write-Output ('wall video crf=' + $crf + ' size=' + [math]::Round($sz/1MB,2) + ' MB')
  if ($sz -le 15.5MB -or $crf -ge 30) { break }
  $crf++
  $zoom = "scale='iw*(1+0.05*(1-cos(2*PI*t/24)))':'ih*(1+0.05*(1-cos(2*PI*t/24)))':eval=frame,crop=3840:2160,unsharp=5:5:0.25:3:3:0,fps=30,format=yuv420p"
  & ffmpeg -y -v error -framerate 30 -loop 1 -i (Join-Path $b 'wall_zoom_src.jpg') -t 24 -vf $zoom -c:v libx264 -preset slow -crf $crf -tune animation -profile:v high -level 5.1 -g 60 -bf 2 -movflags +faststart -an $target
}

Write-Output '=== UPDATE JSON ==='
& node (Join-Path $b 'finalize.js')

Write-Output '=== INSTALL ==='
& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $repo 'install.ps1')

Write-Output '=== FINAL PACKAGE ==='
$dst = 'C:\Users\Yuki Huynh\.minimax\plugins\sao-theme'
$all = Get-ChildItem -LiteralPath $dst -Recurse -File
Write-Output ('file=' + $all.Count + '  total=' + [math]::Round((($all | Measure-Object Length -Sum).Sum)/1MB,2) + ' MB')
$all | Sort-Object Length -Descending | Select-Object -First 8 | ForEach-Object { Write-Output ('  ' + [math]::Round($_.Length/1MB,2) + ' MB  ' + $_.FullName.Substring($dst.Length+1)) }
Write-Output 'FINALIZE DONE'