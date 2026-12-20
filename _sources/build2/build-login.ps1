$ErrorActionPreference = 'Stop'
# Dung clip + poster man dang nhap:
#   crop=1140:1080:748:0  -> bo Alice, giu vai + hai tay gio kiem cheo cua Kirito
#   eq=contrast=1.06:saturation=1.10:gamma=0.99 + unsharp=3:3:0.25
#   H.264 CRF 21 preset slow, profile high, yuv420p, +faststart
#   poster = frame tai ss 5.0, -q:v 3
# Ket qua da verify: hash login.mp4 va login.jpg KHAOP TUYET DOI voi thu muc plugin da ship.
# Nguon lay tu _sources/login-crossed-swords.mp4 (trung voi file goc trong %TEMP%\wes, do bang PSNR = inf).
$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$boot = Join-Path $repo 'pages\boot'
$src = Join-Path $repo '_sources\login-crossed-swords.mp4'
if (-not (Test-Path -LiteralPath $src)) { throw ('Khong tim thay nguon login: ' + $src) }

& ffmpeg -y -v error -i $src -vf 'crop=1140:1080:748:0,eq=contrast=1.06:saturation=1.10:gamma=0.99,unsharp=3:3:0.25' -an -c:v libx264 -crf 21 -preset slow -profile:v high -pix_fmt yuv420p -movflags +faststart (Join-Path $boot 'login.mp4')
if ($LASTEXITCODE -ne 0) { throw 'ffmpeg login.mp4 loi' }
& ffmpeg -y -v error -ss 5.0 -i (Join-Path $boot 'login.mp4') -frames:v 1 -q:v 3 (Join-Path $boot 'login.jpg')
if ($LASTEXITCODE -ne 0) { throw 'ffmpeg login.jpg loi' }
Get-Item -LiteralPath (Join-Path $boot 'login.mp4'),(Join-Path $boot 'login.jpg') | ForEach-Object { Write-Output ($_.Name + ' = ' + [math]::Round($_.Length/1MB,2) + ' MB') }
Write-Output 'LOGIN DONE'
