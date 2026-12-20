$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$src = Join-Path $repo '_sources\login-crossed-swords.mp4'
$out = Join-Path $PSScriptRoot 'out\login'

# Soi mep trai cua source tai nhieu thoi diem, de tim x toi thuong Alice bien mat
# ma Kirito van con nguyen vai.
$xs = 700, 720, 740, 760, 780, 800
foreach ($t in 0.5, 4, 8) {
  foreach ($x in $xs) {
    $dest = Join-Path $out ("edge_x{0}_t{1}.png" -f $x, $t)
    & ffmpeg -y -v error -ss $t -i $src -vf "crop=120:1080:$x:0,scale=480:-2" -frames:v 1 $dest
  }
}

# Sheet: moi cot la 1 moc crop, moi hang la 1 thoi diem
foreach ($t in 0.5, 4, 8) {
  $dest = Join-Path $out ("edge_sheet_t{0}.png" -f $t)
  & ffmpeg -y -v error -ss $t -i $src -vf "crop=120:1080:700:0,scale=480:-2,drawgrid=w=40:h=720:t=2:c=red@0.7" -frames:v 1 $dest
}

Write-Output 'DONE'
