# Cai plugin 'SAO Theme' vao MiniMax Code.
# Chay: powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
$ErrorActionPreference = "Stop"

$src = Split-Path -Parent $MyInvocation.MyCommand.Path
$dst = Join-Path $env:USERPROFILE ".minimax\plugins\sao-theme"

if (-not (Test-Path -LiteralPath $src)) { throw "Khong tim thay thu muc nguon: $src" }
if (-not (Test-Path -LiteralPath (Join-Path $src ".minimax-plugin"))) { throw "Thu muc nay khong phai plugin sao-theme (thieu .minimax-plugin)." }

Write-Host "=== 1. Sao luu ban cu ==="
if (Test-Path -LiteralPath $dst) {
    # Backup ra NGOAI thu muc plugins: app quet thu muc plugins de list plugin,
    # ban backup nam trong do se bi hash lai moi lan khoi dong -> cham publish ngoai hinh.
    $backupRoot = Join-Path $env:USERPROFILE ".minimax\plugin-backups"
    New-Item -ItemType Directory -Force -Path $backupRoot | Out-Null
    $backup = Join-Path $backupRoot "sao-theme-$(Get-Date -Format yyyyMMdd-HHmmss)"
    Copy-Item -LiteralPath $dst -Destination $backup -Recurse -Force
    Write-Host "  Da sao luu: $backup"
} else {
    Write-Host "  Chua co ban cu, bo qua."
}

Write-Host "=== 2. Xoa noi dung cu (file rac cua phien ban truoc) ==="
foreach ($it in @(".minimax-plugin", "appearance", "pages", "wallpapers", "skills")) {
    $target = Join-Path $dst $it
    if (Test-Path -LiteralPath $target) {
        Remove-Item -LiteralPath $target -Recurse -Force
        Write-Host "  da xoa $it"
    }
}
foreach ($it in @("icon.png", "icon-dark.png")) {
    $target = Join-Path $dst $it
    if (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target -Force }
}

Write-Host "=== 3. Copy plugin vao thu muc plugins ==="
New-Item -ItemType Directory -Force -Path $dst | Out-Null
foreach ($it in @(".minimax-plugin", "appearance", "pages", "wallpapers", "skills", "icon.png", "icon-dark.png")) {
    $from = Join-Path $src $it
    if (-not (Test-Path -LiteralPath $from)) { Write-Host "  THIEU: $it - bo qua"; continue }
    Copy-Item -LiteralPath $from -Destination $dst -Recurse -Force
    Write-Host "  da copy $it"
}

$all = Get-ChildItem -LiteralPath $dst -Recurse -Force -File
Write-Host ("=== Xong. Tong " + [math]::Round((($all | Measure-Object -Property Length -Sum).Sum)/1MB,2) + " MB, " + $all.Count + " file ===")
Write-Host "Mo MiniMax Code > plugin SAO Theme de chon theme, anh nen, man khoi dong, roi khoi dong lai app."
