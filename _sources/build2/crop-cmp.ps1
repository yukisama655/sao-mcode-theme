$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$out = Join-Path $PSScriptRoot 'out\login'
$sun = Join-Path $repo '_sources\login-crossed-swords.mp4'
Write-Output '=== A: crop 1340@580 (Alice o duoi mep) ==='
& ffmpeg -y -v error -ss 5.0 -i $sun -vf 'crop=1340:1080:580:0,scale=760:-1' -frames:v 1 (Join-Path $out 'cA.png')
Write-Output '=== B: crop 1140@748 (bo Alice, giu Kirito+Asuna) ==='
& ffmpeg -y -v error -ss 5.0 -i $sun -vf 'crop=1140:1080:748:0,scale=760:-1' -frames:v 1 (Join-Path $out 'cB.png')
Write-Output '=== C: full 1920 ==='
& ffmpeg -y -v error -ss 5.0 -i $sun -vf 'scale=760:-1' -frames:v 1 (Join-Path $out 'cC.png')
& ffmpeg -y -v error -i (Join-Path $out 'cA.png') -i (Join-Path $out 'cB.png') -i (Join-Path $out 'cC.png') -filter_complex "[0:v][1:v][2:v]vstack=3" -frames:v 1 (Join-Path $out 'crop_cmp.png')
Get-Item -LiteralPath (Join-Path $out 'crop_cmp.png') | Select-Object Name,Length | Format-Table -AutoSize | Out-String