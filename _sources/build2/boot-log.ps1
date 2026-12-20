# Doc timeline boot cua MiniMax Code tu log app.
# Dung: powershell -NoProfile -ExecutionPolicy Bypass -File .\boot-log.ps1 [-Last 10]
#
# Muc tieu: do 'ready elapsedMs' (do app tu quyet - day la TRAN cua moi boot overlay)
# va 'end ... elapsedMs' (tong thoi gian overlay thuc te).
param([int]$Last = 10)
$ErrorActionPreference = 'Stop'
$logDir = Join-Path $env:APPDATA 'MiniMax Agent\logs'
$files = Get-ChildItem -Path $logDir -Filter 'main-*.log' -File | Sort-Object LastWriteTime
if (-not $files) { Write-Output 'Khong tim thay log app.'; exit 1 }
$boots = @()
$cur = $null
foreach ($f in $files) {
  foreach ($line in Get-Content -LiteralPath $f.FullName) {
    if ($line -match '\[PluginBoot\] shown ') {
      if ($cur) { $boots += $cur }
      $cur = [ordered]@{ file = $f.Name; shown = ''; firstFrame = ''; ready = ''; end = ''; reason = '' }
      if ($line -match '\[(?<ts>\d{4}-\d{2}-\d{2} [\d:.]+)\]') { $cur.shown = $Matches.ts }
    }
    elseif ($cur -and $line -match '\[PluginBoot\] first-frame') {
      if ($line -match '\[(?<ts>\d{4}-\d{2}-\d{2} [\d:.]+)\]') { $cur.firstFrame = $Matches.ts }
    }
    elseif ($cur -and $line -match '\[PluginBoot\] ready elapsedMs=(?<ms>\d+)') {
      $cur.ready = $Matches.ms
    }
    elseif ($cur -and $line -match '\[PluginBoot\] end reason=(?<reason>[\w-]+).*elapsedMs=(?<ms>\d+)') {
      $cur.reason = $Matches.reason
      $cur.end = $Matches.ms
    }
  }
}
if ($cur) { $boots += $cur }
$boots = @($boots | Select-Object -Last $Last)
Write-Output ('Boot gan nhat: ' + $boots.Count)
Write-Output ''
Write-Output ('{0,-22} {1,-12} {2,-10} {3,-10} {4}' -f 'shown', 'firstFrame', 'ready(ms)', 'overlay(ms)', 'reason')
foreach ($b in $boots) {
  $ff = $b.firstFrame
  if ($ff -and $b.shown) {
    $d = ([datetime]::ParseExact($ff, 'yyyy-MM-dd HH:mm:ss.fff', $null) - [datetime]::ParseExact($b.shown, 'yyyy-MM-dd HH:mm:ss.fff', $null)).TotalMilliseconds
    $ff = [string][math]::Round($d)
  }
  Write-Output ('{0,-22} {1,-12} {2,-10} {3,-10} {4}' -f $b.shown, $ff, $b.ready, $b.end, $b.reason)
}
Write-Output ''
Write-Output 'ready(ms) = do app tu chuan bien (TRAN cua moi boot overlay).'
Write-Output 'overlay(ms) = tong thoi gian overlay thuc te do plugin giu.'
