$ErrorActionPreference = 'Stop'
# Nang net 2 pass bang Real-ESRGAN (realesr-animevideov3).
#   pass 1: -s 4  (500px  -> 2000px, 600px -> 2400px)
#   pass 2: -s 2  tren output pass 1 (-> 4000px / 4800px)
# Ket qua da verify: p1_*/p2_* tao ra KHAOP TUYET DOI voi thu muc trung gian da co.
# Note: -m la THU MUC model, -n la TEN model. Dat -m sai -> "unknown model dir type".
$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$b = $PSScriptRoot
$exe = Join-Path $b 'tools\realesrgan\realesrgan-ncnn-vulkan.exe'
$models = Join-Path $b 'tools\realesrgan\models'

if (-not (Test-Path -LiteralPath $exe)) {
  throw ('Khong tim thay Real-ESRGAN tai: ' + $exe + '. Tai ban 20220424 vao _sources/build2/tools/realesrgan/ (xem references/media-pipeline.md).')
}
if (-not (Test-Path -LiteralPath $models)) { throw ('Khong tim thay thu muc model: ' + $models) }

$clips = @(
  @{ n = 1; total = 24 },
  @{ n = 2; total = 58 },
  @{ n = 3; total = 26 }
)

$sw = [System.Diagnostics.Stopwatch]::StartNew()
foreach ($c in $clips) {
  $in = Join-Path $b ('in' + $c.n)
  $p1 = Join-Path $b ('p1_' + $c.n)
  $p2 = Join-Path $b ('p2_' + $c.n)
  if (-not (Test-Path -LiteralPath $in)) { throw ('Chua tach frame: ' + $in + ' (chay extract-frames.ps1 truoc)') }
  $have = (Get-ChildItem -LiteralPath $in -Filter '*.png' -File).Count
  if ($have -ne $c.total) { throw ('in' + $c.n + ' co ' + $have + ' frame, can ' + $c.total) }

  # ---- pass 1: -s 4 ----
  if (-not (Test-Path -LiteralPath $p1) -or (Get-ChildItem -LiteralPath $p1 -Filter '*.png' -File).Count -ne $c.total) {
    if (Test-Path -LiteralPath $p1) { Remove-Item -LiteralPath $p1 -Recurse -Force }
    New-Item -ItemType Directory -Force -Path $p1 | Out-Null
    Write-Output ('=== pass1 clip' + $c.n + ' (-s 4) ===')
    & $exe -i $in -o $p1 -m $models -n realesr-animevideov3 -s 4 -f png
    if ($LASTEXITCODE -ne 0) { throw ('Real-ESRGAN pass1 clip' + $c.n + ' loi') }
  }
  else { Write-Output ('pass1 clip' + $c.n + ' da du, bo qua') }

  # ---- pass 2: -s 2 tren output pass 1 ----
  if (-not (Test-Path -LiteralPath $p2) -or (Get-ChildItem -LiteralPath $p2 -Filter '*.png' -File).Count -ne $c.total) {
    if (Test-Path -LiteralPath $p2) { Remove-Item -LiteralPath $p2 -Recurse -Force }
    New-Item -ItemType Directory -Force -Path $p2 | Out-Null
    Write-Output ('=== pass2 clip' + $c.n + ' (-s 2) ===')
    & $exe -i $p1 -o $p2 -m $models -n realesr-animevideov3 -s 2 -f png
    if ($LASTEXITCODE -ne 0) { throw ('Real-ESRGAN pass2 clip' + $c.n + ' loi') }
  }
  else { Write-Output ('pass2 clip' + $c.n + ' da du, bo qua') }
  Write-Output ('  --- elapsed ' + [math]::Round($sw.Elapsed.TotalSeconds,1) + 's ---')
}
Write-Output 'UPSCALE DONE'
