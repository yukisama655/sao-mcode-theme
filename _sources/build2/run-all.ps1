$ErrorActionPreference = 'Continue'
$b = 'C:\Users\Yuki Huynh\Desktop\SAO Mcode Theme\_sources\build2'
$deadline = (Get-Date).AddMinutes(40)
while ((Get-Date) -lt $deadline) {
  $c2 = (Get-ChildItem -Path (Join-Path $b 'p2_2') -Filter '*.png' -File -ErrorAction SilentlyContinue).Count
  $c3 = (Get-ChildItem -Path (Join-Path $b 'p2_3') -Filter '*.png' -File -ErrorAction SilentlyContinue).Count
  if ($c2 -ge 58 -and $c3 -ge 26) { Write-Output 'PASS2 COMPLETE'; break }
  Start-Sleep -Seconds 30
}
Write-Output '=== ENCODE ==='
& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $b 'encode.ps1')
Write-Output ('encode exit=' + $LASTEXITCODE)
Write-Output '=== WALLPAPER UPSCALE ==='
& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $b 'wall.ps1')
Write-Output ('wall exit=' + $LASTEXITCODE)
Write-Output 'JOB DONE'