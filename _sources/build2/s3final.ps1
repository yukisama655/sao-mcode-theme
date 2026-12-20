$ErrorActionPreference = 'Stop'
# Scene 3 CAN gia rieng: nguon GIF 500x280 da motion blur san, khong co ban cao hon.
# Grade: unsharp manh + tang contrast/saturation + toc toi 0.73 (2.6s -> 1.8s) de vet mo doc thanh speed-line.
# Ket qua da verify: hash scene-3-4k.mp4, scene-3-1080p.mp4, scene-3.jpg KHAOP TUYET DOI voi file da ship.
$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$src = Join-Path $PSScriptRoot 'p2_3'
$dest = Join-Path $repo 'pages\boot'
$MAX = 15.5MB
$sw = [System.Diagnostics.Stopwatch]::StartNew()

$grade = 'unsharp=7:7:0.75:7:7:0.0,eq=contrast=1.10:saturation=1.18:gamma=0.98,setpts=0.73*PTS'
$vf4k = 'scale=3840:2160:force_original_aspect_ratio=increase:flags=lanczos,crop=3840:2160,' + $grade + ',fps=30,format=yuv420p'
$vf1k = 'scale=1920:1080:force_original_aspect_ratio=increase:flags=lanczos,crop=1920:1080,' + $grade + ',fps=30,format=yuv420p'

$cnt = (Get-ChildItem -Path $src -Filter '*.png' -File).Count
if ($cnt -ne 26) { throw ('p2_3 can ' + $cnt + ' frame, can 26') }

# ---- 4K: tu nang CRF neu vuot 15.5MB ----
$crf = 20
$out4k = Join-Path $dest 'scene-3-4k.mp4'
while ($true) {
  & ffmpeg -y -v error -framerate 100/10 -start_number 1 -i (Join-Path $src 'f%03d.png') -vf $vf4k -c:v libx264 -preset slow -crf $crf -tune animation -profile:v high -level 5.1 -g 60 -bf 2 -movflags +faststart -an $out4k
  if ($LASTEXITCODE -ne 0) { throw 'ffmpeg 4K scene-3 loi' }
  $sz = (Get-Item $out4k).Length
  Write-Output ('scene-3-4k  crf=' + $crf + '  ' + [math]::Round($sz/1MB,2) + ' MB')
  if ($sz -le $MAX -or $crf -ge 23) { break }
  $crf++
}

# ---- 1080p ----
& ffmpeg -y -v error -framerate 100/10 -start_number 1 -i (Join-Path $src 'f%03d.png') -vf $vf1k -c:v libx264 -preset slow -crf 21 -tune animation -profile:v high -level 4.1 -g 60 -bf 2 -movflags +faststart -an (Join-Path $dest 'scene-3-1080p.mp4')
if ($LASTEXITCODE -ne 0) { throw 'ffmpeg 1080p scene-3 loi' }
Write-Output ('scene-3-1080p  crf=21  ' + [math]::Round((Get-Item (Join-Path $dest 'scene-3-1080p.mp4')).Length/1MB,2) + ' MB')

# ---- poster tu frame dau cua video 4K ----
& ffmpeg -y -v error -i $out4k -frames:v 1 -q:v 3 (Join-Path $dest 'scene-3.jpg')
if ($LASTEXITCODE -ne 0) { throw 'ffmpeg poster scene-3 loi' }
Write-Output 'S3 DONE t=' + [math]::Round($sw.Elapsed.TotalSeconds,1) + 's'
