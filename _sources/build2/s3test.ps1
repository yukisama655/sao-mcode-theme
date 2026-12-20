$ErrorActionPreference='Continue'
$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$b=Join-Path $repo '_sources\build2'
$out=Join-Path $b 'out'
$src=Join-Path $b 'p2_3'
$base='scale=3840:2160:force_original_aspect_ratio=increase:flags=lanczos,crop=3840:2160'

# A: unsharp manh hon (0.55) + contrast/saturation nhe
& ffmpeg -y -v error -framerate 100/10 -start_number 1 -i (Join-Path $src 'f%03d.png') -vf ($base + ',unsharp=5:5:0.55:5:5:0.0,eq=contrast=1.06:saturation=1.12,fps=30,format=yuv420p') -c:v libx264 -preset slow -crf 20 -tune animation -profile:v high -level 5.1 -g 60 -bf 2 -movflags +faststart -an (Join-Path $out 's3_sharp.mp4')
Write-Output ('A exit=' + $LASTEXITCODE + ' ' + [math]::Round((Get-Item (Join-Path $out 's3_sharp.mp4')).Length/1MB,2) + ' MB')

# B: unsharp rat + hue/sat + vignette nhe
& ffmpeg -y -v error -framerate 100/10 -start_number 1 -i (Join-Path $src 'f%03d.png') -vf ($base + ',unsharp=7:7:0.75:7:7:0.0,eq=contrast=1.10:saturation=1.18:gamma=0.98,fps=30,format=yuv420p') -c:v libx264 -preset slow -crf 19 -tune animation -profile:v high -level 5.1 -g 60 -bf 2 -movflags +faststart -an (Join-Path $out 's3_sharp2.mp4')
Write-Output ('B exit=' + $LASTEXITCODE + ' ' + [math]::Round((Get-Item (Join-Path $out 's3_sharp2.mp4')).Length/1MB,2) + ' MB')

# crop 1:1 cung vung de so sanh voi ban hien tai
foreach ($v in @('s3_sharp','s3_sharp2')) {
  & ffmpeg -y -v error -ss 1.2 -i (Join-Path $out ($v + '.mp4')) -frames:v 1 -vf 'crop=900:900:900:400,scale=700:700' (Join-Path $out ($v + '_crop.png'))
}
& ffmpeg -y -v error -ss 1.2 -i (Join-Path $repo 'pages\boot\scene-3-4k.mp4') -frames:v 1 -vf 'crop=900:900:900:400,scale=700:700' (Join-Path $out 's3_cur_crop.png')
& ffmpeg -y -v error -i (Join-Path $out 's3_cur_crop.png') -i (Join-Path $out 's3_sharp_crop.png') -i (Join-Path $out 's3_sharp2_crop.png') -filter_complex '[0:v][1:v][2:v]hstack=inputs=3' (Join-Path $out 's3_cmp.png')
Write-Output 'S3 TEST DONE'