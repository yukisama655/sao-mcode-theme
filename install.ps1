# Cai dat theme "SAO Mcode Theme" vao MiniMax Code.
# Chay: powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
$ErrorActionPreference = "Stop"

$src = Split-Path -Parent $MyInvocation.MyCommand.Path
$dst = Join-Path $env:USERPROFILE ".minimax\plugins\sao-boot"

if (-not (Test-Path -LiteralPath $src)) { throw "Khong tim thay thu muc nguon: $src" }
if (-not (Test-Path -LiteralPath (Join-Path $src ".minimax-plugin"))) { throw "Thu muc nay khong phai theme sao-boot (thieu .minimax-plugin)." }

Write-Host "=== 1. Sao luu ban cu ==="
if (Test-Path -LiteralPath $dst) {
    $backup = "$dst.backup-$(Get-Date -Format yyyyMMdd-HHmmss)"
    Copy-Item -LiteralPath $dst -Destination $backup -Recurse -Force
    Write-Host "  Da sao luu: $backup"
} else {
    Write-Host "  Chua co ban cu, bo qua."
}

Write-Host "=== 2. Copy theme vao plugin ==="
New-Item -ItemType Directory -Force -Path $dst | Out-Null
foreach ($it in @(".minimax-plugin", "appearance", "pages", "wallpapers", "icon.png", "icon-dark.png")) {
    $from = Join-Path $src $it
    if (-not (Test-Path -LiteralPath $from)) { Write-Host "  THIEU: $it - bo qua"; continue }
    Copy-Item -LiteralPath $from -Destination $dst -Recurse -Force
    Write-Host "  da copy $it"
}

Write-Host "=== 3. Don file video nen khong dung ==="
foreach ($f in @("wallpapers\bg.mp4", "wallpapers\bg-1080p.mp4", "wallpapers\poster.jpg", "wallpapers\poster-1080p.jpg")) {
    $p = Join-Path $dst $f
    if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Force; Write-Host "  da xoa $f" }
}

$all = Get-ChildItem -LiteralPath $dst -Recurse -Force -File
Write-Host ("=== Xong. Tong " + [math]::Round((($all | Measure-Object -Property Length -Sum).Sum)/1MB,2) + " MB, " + $all.Count + " file ===")
Write-Host "KHOI DONG LAI MiniMax Code de ap dung theme va man khoi dong."
