# Dat nen (wallpaper) cho MiniMax Code tu plugin 'sao-theme'.
#
# Dung:
#   powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\set-wallpaper.ps1 -ItemId kirito-asuna-4k
#   powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\set-wallpaper.ps1 -List
#
# GHI CHU QUAN TRONG (do 20/12):
#   - 'video' wallpaper CHAY DUOC khi app bao reducedMotion = false.
#     App doc reducedMotion tu SPI_GETCLIENTAREAANIMATION cua Windows.
#     May dang TAT animation => app CHI render poster => nhin nhu anh tinh.
#     Muon video chay: Settings > Accessibility > Visual effects > bat 'Animation effects'.
#     Neu van muon chuyen dong ma Windows tat animation: dung muc 'image' la
#     WebP DONG (kirito-asuna-motion) — da do chay duoc ca khi reduce.
#
param(
  [string]$ItemId = '',
  [string]$PluginKey = 'sao-theme@local'
)

$ErrorActionPreference = 'Stop'

$repo = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$appearance = Join-Path $repo 'appearance\appearance.json'

if (-not (Test-Path -LiteralPath $appearance)) { throw "Khong tim thay appearance.json: $appearance" }
$decl = (Get-Content -Raw -Encoding UTF8 $appearance | ConvertFrom-Json)

Write-Host '=== Cac wallpaper co trong plugin ==='
foreach ($w in $decl.wallpapers) {
  $kind = if ($w.PSObject.Properties.Name -contains 'video') { 'video' } else { 'image' }
  Write-Host ("  {0,-22} {1,-6} {2}" -f $w.id, $kind, $w.label)
}

if (-not $ItemId) {
  Write-Host ''
  Write-Host 'Dung -ItemId <id> de dat nen (xem danh sach tren).'
  exit 0
}

$match = $decl.wallpapers | Where-Object { $_.id -eq $ItemId } | Select-Object -First 1
if (-not $match) { throw "Khong co wallpaper id '$ItemId' trong appearance.json." }

$cfg = Join-Path $env:APPDATA 'MiniMax Agent\minimax-agent-config.json'
if (-not (Test-Path -LiteralPath $cfg)) { throw "Khong tim thay config app: $cfg" }

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$backup = "$cfg.bak-wallpaper-$stamp"
Copy-Item -LiteralPath $cfg -Destination $backup -Force

$raw = Get-Content -Raw -Encoding UTF8 $cfg
$pattern = '("wallpaper"\s*:\s*\{\s*"pluginKey"\s*:\s*")[^"]*("\s*,\s*"itemId"\s*:\s*")[^"]*(")'
$hits = [regex]::Matches($raw, $pattern)
if ($hits.Count -ne 1) { throw "Khong tim duy nhat khoi selections.wallpaper trong config (tim thay $($hits.Count))." }
$updated = [regex]::Replace($raw, $pattern, ('$1' + $PluginKey + '$2' + $ItemId + '$3'), 1)

[System.IO.File]::WriteAllText($cfg, $updated, (New-Object System.Text.UTF8Encoding($false)))

$check = Get-Content -Raw -Encoding UTF8 $cfg | ConvertFrom-Json
$sel = $check.pluginAppearance.selections.wallpaper
Write-Host ''
Write-Host ("Da dat nen: {0}/{1}" -f $sel.pluginKey, $sel.itemId)
Write-Host ("Backup: {0}" -f $backup)

if ($match.PSObject.Properties.Name -contains 'video') {
  Write-Host ''
  Write-Host 'CANH BAO: day la wallpaper VIDEO.'
  Write-Host '  Windows dang tat animation => app chi render poster (nhin nhu anh tinh).'
  Write-Host '  Bat animation: Settings > Accessibility > Visual effects > Animation effects = On'
  Write-Host '  Hoac dung wallpaper image la WebP dong: -ItemId kirito-asuna-motion'
}

Write-Host ''
Write-Host 'Khoi dong lai MiniMax Code de ap dung.'
