$ErrorActionPreference = 'Stop'
# Encode 3 canh chien 4K + 1080p + poster tu khung p2_* (sau 2 pass Real-ESRGAN).
#   4K   : CRF 20, tu nang CRF len <= 15.5 MB (gioi han 16 MiB/file cua plugin)
#   1080p: CRF 21
#   fps  : clip1 100/7, clip2 100/4, clip3 100/10 (khop thoi luong goc)
# Ket qua da verify: hash scene-1/2/4K + 1080p + poster KHAOP TUYET DOI voi file da ship.
$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$dest = Join-Path $repo 'pages\boot'
$MAX  = 15.5MB
$clips = @(
  @{ n = 1; fps = '100/7';  nframes = 24 },
  @{ n = 2; fps = '100/4';  nframes = 58 },
  @{ n = 3; fps = '100/10'; nframes = 26 }
)
$vf4k = 'scale=3840:2160:force_original_aspect_ratio=increase:flags=lanczos,crop=3840:2160,unsharp=5:5:0.25:3:3:0.0,fps=30,format=yuv420p'
$vf1k = 'scale=1920:1080:force_original_aspect_ratio=increase:flags=lanczos,crop=1920:1080,unsharp=5:5:0.25:3:3:0.0,fps=30,format=yuv420p'
$sw = [System.Diagnostics.Stopwatch]::StartNew()
foreach ($c in $clips) {
  $src = Join-Path $PSScriptRoot ('p2_' + $c.n)
  $cnt = (Get-ChildItem -Path $src -Filter '*.png' -File).Count
  if ($cnt -ne $c.nframes) { throw ('p2_' + $c.n + ' can ' + $cnt + ' frame, can ' + $c.nframes) }

  # ---- 4K: tang CRF neu vuot nguong 15.5MB ----
  $crf = 20
  $out4k = Join-Path $dest ('scene-' + $c.n + '-4k.mp4')
  while ($true) {
    & ffmpeg -y -v error -framerate $c.fps -start_number 1 -i (Join-Path $src 'f%03d.png') -vf $vf4k -c:v libx264 -preset slow -crf $crf -tune animation -profile:v high -level 5.1 -g 60 -bf 2 -movflags +faststart -an $out4k
    if ($LASTEXITCODE -ne 0) { throw ('ffmpeg 4K scene-' + $c.n + ' loi') }
    $sz = (Get-Item $out4k).Length
    Write-Output ('scene-' + $c.n + '-4k  crf=' + $crf + '  ' + [math]::Round($sz/1MB,2) + ' MB')
    if ($sz -le $MAX -or $crf -ge 23) { break }
    $crf++
  }

  # ---- 1080p ----
  $out1k = Join-Path $dest ('scene-' + $c.n + '-1080p.mp4')
  & ffmpeg -y -v error -framerate $c.fps -start_number 1 -i (Join-Path $src 'f%03d.png') -vf $vf1k -c:v libx264 -preset slow -crf 21 -tune animation -profile:v high -level 4.1 -g 60 -bf 2 -movflags +faststart -an $out1k
  if ($LASTEXITCODE -ne 0) { throw ('ffmpeg 1080p scene-' + $c.n + ' loi') }
  Write-Output ('scene-' + $c.n + '-1080p  crf=21  ' + [math]::Round((Get-Item $out1k).Length/1MB,2) + ' MB')

  # ---- poster 1920x1080 tu frame dau ----
  $poster = Join-Path $dest ('scene-' + $c.n + '.jpg')
  & ffmpeg -y -v error -i (Join-Path $src 'f001.png') -vf 'scale=1920:1080:force_original_aspect_ratio=increase:flags=lanczos,crop=1920:1080' -q:v 3 $poster
  if ($LASTEXITCODE -ne 0) { throw ('ffmpeg poster scene-' + $c.n + ' loi') }
  Write-Output ('scene-' + $c.n + '.jpg poster  ' + [math]::Round((Get-Item $poster).Length/1KB,0) + ' KB')
  Write-Output ('  --- elapsed ' + [math]::Round($sw.Elapsed.TotalSeconds,1) + 's ---')
}
Write-Output 'ENCODE DONE'
