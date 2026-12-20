$ErrorActionPreference = 'Continue'
$b = 'C:\Users\Yuki Huynh\Desktop\SAO Mcode Theme\_sources\build2'
$exe = Join-Path $b 'tools\realesrgan\realesrgan-ncnn-vulkan.exe'
$sw = [System.Diagnostics.Stopwatch]::StartNew()

function Resume-Pass2($clip, $total) {
  $p1 = Join-Path $b ('p1_' + $clip)
  $p2 = Join-Path $b ('p2_' + $clip)
  New-Item -ItemType Directory -Force -Path $p2 | Out-Null
  $missing = @()
  for ($i = 1; $i -le $total; $i++) {
    $name = 'f{0:d3}.png' -f $i
    if (-not (Test-Path (Join-Path $p2 $name))) { $missing += $i }
  }
  if ($missing.Count -eq 0) { Write-Output ('p2_' + $clip + ' da du ' + $total + ' frame'); return }
  $rem = Join-Path $b ('p2_' + $clip + '_rest')
  New-Item -ItemType Directory -Force -Path $rem | Out-Null
  foreach ($i in $missing) { Copy-Item -LiteralPath (Join-Path $p1 ('f{0:d3}.png' -f $i)) -Destination $rem -Force }
  Write-Output ('p2_' + $clip + ': xu ly ' + $missing.Count + ' frame con thieu (cu ' + $missing[0] + ')')
  & $exe -i $rem -o $p2 -n realesr-animevideov3 -s 2 -f png
  Write-Output ('p2_' + $clip + ' exit=' + $LASTEXITCODE + ' t=' + [math]::Round($sw.Elapsed.TotalSeconds,1) + 's')
}

Resume-Pass2 2 58
Resume-Pass2 3 26
foreach ($c in @(@(2,58),@(3,26))) {
  $n = (Get-ChildItem -Path (Join-Path $b ('p2_' + $c[0])) -Filter '*.png' -File).Count
  Write-Output ('CHECK p2_' + $c[0] + ' = ' + $n + '/' + $c[1])
}

Write-Output '=== ENCODE ==='
& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $b 'encode.ps1')
Write-Output ('encode exit=' + $LASTEXITCODE)
Write-Output '=== WALL UPSCALE ==='
& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $b 'wall.ps1')
Write-Output ('wall exit=' + $LASTEXITCODE)
Write-Output 'JOB2 DONE'