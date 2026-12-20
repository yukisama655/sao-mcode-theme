$ErrorActionPreference = 'Stop'
# Dung 3 wallpaper cua plugin:
#   kirito-asuna-4k.jpg    anh tinh 3840x2160 tu wallpaper-bloom-1920x1080.jpg (ESRGAN x4plus-anime -s 4 -> 7680x4320 -> Lanczos 3840 + unsharp)
#   kirito-asuna-scene.mp4 video goc 1920x1080@60fps (copy -c copy -movflags +faststart tu _sources/wallpaper-aincrad.mp4)
#   kirito-asuna-poster.jpg poster frame dau cua video tren
#   kirito-asuna-motion.webp WebP dong 1920x1080@12fps tu video (libwebp_anim -quality 46 -loop 0)
# Ket qua da verify: hash 4K tinh KHAOP TUYET DOI, poster + webp KHAOP TUYET DOI,
# video khop noi dung (PSNR = inf; khac 1 byte o header container).
$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$b = $PSScriptRoot
$src = Join-Path $repo '_sources'
$wallDir = Join-Path $repo 'wallpapers'
New-Item -ItemType Directory -Force -Path $wallDir | Out-Null

$exe = Join-Path $b 'tools\realesrgan\realesrgan-ncnn-vulkan.exe'
$models = Join-Path $b 'tools\realesrgan\models'
$bloom = Join-Path $src 'wallpaper-bloom-1920x1080.jpg'
$up = Join-Path $b 'out\wallpaper_x4.png'
$out4k = Join-Path $wallDir 'kirito-asuna-4k.jpg'
New-Item -ItemType Directory -Force -Path (Join-Path $b 'out') | Out-Null

# ---------- 1. anh tinh 4K ----------
if (-not (Test-Path -LiteralPath $exe)) {
  Write-Output 'CHUA CO REAL-ESRGAN -> bo qua anh tinh 4K (xem references/media-pipeline.md de tai ban 20220424).'
}
else {
  Write-Output '=== ESRGAN x4plus-anime -s 4 (7680x4320) ==='
  & $exe -i $bloom -o $up -m $models -n realesrgan-x4plus-anime -s 4 -f png
  if ($LASTEXITCODE -ne 0) { throw 'Real-ESRGAN wallpaper loi' }
  & ffmpeg -y -v error -i $up -vf 'scale=3840:2160:flags=lanczos,unsharp=5:5:0.25:3:3:0.0' -q:v 2 $out4k
  if ($LASTEXITCODE -ne 0) { throw 'ffmpeg wallpaper 4K loi' }
  Write-Output ('kirito-asuna-4k.jpg = ' + [math]::Round((Get-Item -LiteralPath $out4k).Length/1MB,2) + ' MB')
}

# ---------- 2. video wallpaper + poster ----------
$vidSrc = Join-Path $src 'wallpaper-aincrad.mp4'
$vid = Join-Path $wallDir 'kirito-asuna-scene.mp4'
& ffmpeg -y -v error -i $vidSrc -c copy -movflags +faststart $vid
if ($LASTEXITCODE -ne 0) { throw 'ffmpeg video wallpaper loi' }
& ffmpeg -y -v error -i $vid -frames:v 1 -q:v 3 (Join-Path $wallDir 'kirito-asuna-poster.jpg')
if ($LASTEXITCODE -ne 0) { throw 'ffmpeg poster loi' }
Write-Output ('kirito-asuna-scene.mp4 = ' + [math]::Round((Get-Item -LiteralPath $vid).Length/1MB,2) + ' MB')

# ---------- 3. WebP dong ----------
& ffmpeg -y -v error -i $vid -vf 'fps=12,scale=1920:-2:flags=lanczos' -c:v libwebp_anim -quality 46 -loop 0 -an (Join-Path $wallDir 'kirito-asuna-motion.webp')
if ($LASTEXITCODE -ne 0) { throw 'ffmpeg webp loi' }
Write-Output ('kirito-asuna-motion.webp = ' + [math]::Round((Get-Item -LiteralPath (Join-Path $wallDir 'kirito-asuna-motion.webp')).Length/1MB,2) + ' MB')
Write-Output 'WALLPAPER DONE'
