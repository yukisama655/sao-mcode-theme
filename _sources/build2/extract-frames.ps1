$ErrorActionPreference = 'Stop'
# Tach frame tu 3 GIF nguon -> _sources/build2/in1, in2, in3
# Ket qua da verify: hash tung file f%03d.png khop 100% voi in1/in2/in3 da co.
#   clip1 gif-1.gif      500x277 24 frame -> crop 12px tren -> 500x265
#   clip2 pinA-*.gif     600x338 58 frame -> giu nguyen
#   clip3 tumblr-3.gif   500x281 26 frame -> crop 18px tren -> 500x263
$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$b = $PSScriptRoot
$src = Join-Path $repo '_sources'

$clips = @(
  @{ n = 1; gif = 'gif-1.gif';               crop = 'crop=500:265:0:12' },
  @{ n = 2; gif = 'pinA-38632509300800669.gif'; crop = 'crop=600:338:0:0' },
  @{ n = 3; gif = 'tumblr-3.gif';             crop = 'crop=500:263:0:18' }
)

foreach ($c in $clips) {
  $in = Join-Path $b ('in' + $c.n)
  if (Test-Path -LiteralPath $in) { Remove-Item -LiteralPath $in -Recurse -Force }
  New-Item -ItemType Directory -Force -Path $in | Out-Null
  $inGif = Join-Path $src $c.gif
  if (-not (Test-Path -LiteralPath $inGif)) { throw ('Khong tim thay nguon: ' + $inGif) }
  & ffmpeg -y -v error -i $inGif -vf $c.crop (Join-Path $in 'f%03d.png')
  if ($LASTEXITCODE -ne 0) { throw ('ffmpeg tach frame clip' + $c.n + ' loi') }
  $cnt = (Get-ChildItem -LiteralPath $in -Filter '*.png' -File).Count
  Write-Output ('clip' + $c.n + ' -> in' + $c.n + ' : ' + $cnt + ' frame')
}
Write-Output 'EXTRACT DONE'
