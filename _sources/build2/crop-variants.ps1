$ErrorActionPreference = 'Stop'
$out = 'C:\Users\Yuki Huynh\Desktop\SAO Mcode Theme\_sources\build2\out\login'
$sun = Join-Path $env:TEMP 'wes\kirito-alice-asuna-crossed-swords-sunset-sword-art-online.mp4'
$vars = @{ 'A' = 'crop=1140:640:790:0'; 'B' = 'crop=1140:640:790:440'; 'C' = 'crop=1140:640:760:200' }
foreach ($k in @('A','B','C')) {
  & ffmpeg -y -v error -ss 5.0 -i $sun -vf ($vars[$k] + ',scale=760:-1') -frames:v 1 (Join-Path $out ("var_$k.png"))
}
& ffmpeg -y -v error -i (Join-Path $out 'var_A.png') -i (Join-Path $out 'var_B.png') -i (Join-Path $out 'var_C.png') -filter_complex "[0:v][1:v][2:v]vstack=3" -frames:v 1 (Join-Path $out 'var_sheet.png')
Write-Output '=== START EDGE 9361 ==='
$edge = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'
$ud = Join-Path $env:LOCALAPPDATA 'Temp\edge-p10'
Start-Process -FilePath $edge -ArgumentList @('--headless=new','--disable-gpu','--hide-scrollbars','--no-first-run','--no-default-browser-check','--disable-extensions','--autoplay-policy=no-user-gesture-required','--remote-debugging-port=9361',("--user-data-dir=" + $ud),'--window-size=1920,1080','about:blank')
Start-Sleep -Seconds 6
try { (Invoke-WebRequest -Uri 'http://127.0.0.1:9361/json/version' -UseBasicParsing -TimeoutSec 5).StatusCode } catch { 'EDGE_NOT_UP' }