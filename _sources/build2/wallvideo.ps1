$ErrorActionPreference = 'Continue'
$b = 'C:\Users\Yuki Huynh\Desktop\SAO Mcode Theme\_sources\build2'
$repo = 'C:\Users\Yuki Huynh\Desktop\SAO Mcode Theme'
$out = Join-Path $b 'out'
New-Item -ItemType Directory -Force -Path $out | Out-Null
$src = Get-ChildItem -Path (Join-Path $b 'wall_p2') -Filter '*.png' -File | Select-Object -First 1
if (-not $src) { throw 'wall_p2 khong co anh' }
Write-Output ('nguon: ' + $src.FullName)

& ffmpeg -y -v error -i $src.FullName -vf 'scale=4800:2700:flags=lanczos' -q:v 2 (Join-Path $b 'wall_zoom_src.jpg')
Write-Output ('src 4800x2700 exit=' + $LASTEXITCODE)

$zoom = "scale='iw*(1+0.05*(1-cos(2*PI*t/24)))':'ih*(1+0.05*(1-cos(2*PI*t/24)))':eval=frame,crop=3840:2160,unsharp=5:5:0.25:3:3:0,fps=30,format=yuv420p"
& ffmpeg -y -v error -framerate 30 -loop 1 -i (Join-Path $b 'wall_zoom_src.jpg') -t 24 -vf $zoom -c:v libx264 -preset slow -crf 24 -tune animation -profile:v high -level 5.1 -g 60 -bf 2 -movflags +faststart -an (Join-Path $out 'wall-zoom-4k.mp4')
Write-Output ('video 4K exit=' + $LASTEXITCODE + ' size=' + [math]::Round((Get-Item (Join-Path $out 'wall-zoom-4k.mp4')).Length/1MB,2) + ' MB')

& ffmpeg -y -v error -i (Join-Path $b 'wall_zoom_src.jpg') -vf 'scale=3840:2160:flags=lanczos' -q:v 3 (Join-Path $repo 'wallpapers\kirito-asuna-4k.jpg')
Write-Output ('poster exit=' + $LASTEXITCODE + ' size=' + [math]::Round((Get-Item (Join-Path $repo 'wallpapers\kirito-asuna-4k.jpg')).Length/1MB,2) + ' MB')
Write-Output 'WALLVIDEO DONE'