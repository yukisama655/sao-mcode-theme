$ErrorActionPreference = 'Stop'
$out = 'C:\Users\Yuki Huynh\Desktop\SAO Mcode Theme\_sources\build2\out\login'
$sun = Join-Path $env:TEMP 'wes\kirito-alice-asuna-crossed-swords-sunset-sword-art-online.mp4'
$f = Join-Path $out 'grid_src.png'
& ffmpeg -y -v error -ss 5.0 -i $sun -frames:v 1 $f
# ve duong doc: moi 100px 1 duong mong; moi 500px 1 duong dam hon
$parts = @()
for ($x = 100; $x -lt 1920; $x += 100) {
  $c = if ($x % 500 -eq 0) { 'red' } else { 'lime' }
  $w = if ($x % 500 -eq 0) { 3 } else { 1 }
  $parts += "drawbox=x=$x`:y=0`:w=$w`:h=1080`:color=$c`:t=fill"
}
$fc = $parts -join ','
& ffmpeg -y -v error -i $f -vf "$fc,scale=1280:-1" -frames:v 1 (Join-Path $out 'grid.png')
Get-Item -LiteralPath (Join-Path $out 'grid.png') | Select-Object Name,Length | Format-Table -AutoSize | Out-String