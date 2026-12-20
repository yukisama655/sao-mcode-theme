$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$src = Join-Path $repo '_sources\login-crossed-swords.mp4'
$out = Join-Path $PSScriptRoot 'out\login'
$raws = @()
foreach ($t in 0.2, 1, 2.5, 4, 5.5, 7, 8.5, 10) {
  $raw = Join-Path $out ('raw_t' + $t + '.raw')
  & ffmpeg -y -v error -ss $t -i $src -vf 'format=rgb32' -frames:v 1 -f rawvideo $raw
  $raws += $raw
}
$node = Join-Path $PSScriptRoot 'analyze-edge.js'
& node $node @raws
Write-Output 'DONE'