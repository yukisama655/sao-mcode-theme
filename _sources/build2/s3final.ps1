$ErrorActionPreference='Continue'
$repo='C:\Users\Yuki Huynh\Desktop\SAO Mcode Theme'
$b=Join-Path $repo '_sources\build2'
$src=Join-Path $b 'p2_3'
$dest=Join-Path $repo 'pages\boot'
$sw=[System.Diagnostics.Stopwatch]::StartNew()

$grade='unsharp=7:7:0.75:7:7:0.0,eq=contrast=1.10:saturation=1.18:gamma=0.98,setpts=0.73*PTS'
$vf4k='scale=3840:2160:force_original_aspect_ratio=increase:flags=lanczos,crop=3840:2160,' + $grade + ',fps=30,format=yuv420p'
$vf1k='scale=1920:1080:force_original_aspect_ratio=increase:flags=lanczos,crop=1920:1080,' + $grade + ',fps=30,format=yuv420p'

& ffmpeg -y -v error -framerate 100/10 -start_number 1 -i (Join-Path $src 'f%03d.png') -vf $vf4k -c:v libx264 -preset slow -crf 20 -tune animation -profile:v high -level 5.1 -g 60 -bf 2 -movflags +faststart -an (Join-Path $dest 'scene-3-4k.mp4')
Write-Output ('4K exit=' + $LASTEXITCODE + ' ' + [math]::Round((Get-Item (Join-Path $dest 'scene-3-4k.mp4')).Length/1MB,2) + ' MB')
& ffmpeg -y -v error -framerate 100/10 -start_number 1 -i (Join-Path $src 'f%03d.png') -vf $vf1k -c:v libx264 -preset slow -crf 21 -tune animation -profile:v high -level 4.1 -g 60 -bf 2 -movflags +faststart -an (Join-Path $dest 'scene-3-1080p.mp4')
Write-Output ('1080p exit=' + $LASTEXITCODE + ' ' + [math]::Round((Get-Item (Join-Path $dest 'scene-3-1080p.mp4')).Length/1MB,2) + ' MB')
& ffmpeg -y -v error -i (Join-Path $dest 'scene-3-4k.mp4') -frames:v 1 -q:v 3 (Join-Path $dest 'scene-3.jpg')
Write-Output ('poster exit=' + $LASTEXITCODE)
& ffprobe -v error -show_entries 'stream=width,height,r_frame_rate,nb_frames' -show_entries 'format=duration' -of default=nw=1 (Join-Path $dest 'scene-3-4k.mp4')
Write-Output ('S3 DONE t=' + [math]::Round($sw.Elapsed.TotalSeconds,1) + 's')