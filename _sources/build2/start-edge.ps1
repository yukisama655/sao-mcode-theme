$ErrorActionPreference = 'Continue'
$edge = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'
$ud = Join-Path $env:LOCALAPPDATA 'Temp\edge-p11'
Start-Process -FilePath $edge -ArgumentList @('--headless=new','--disable-gpu','--hide-scrollbars','--no-first-run','--no-default-browser-check','--disable-extensions','--autoplay-policy=no-user-gesture-required','--remote-debugging-port=9362',("--user-data-dir=" + $ud),'--window-size=1920,1080','about:blank')
for ($i=0; $i -lt 30; $i++) {
  Start-Sleep -Seconds 1
  try { $r = Invoke-WebRequest -Uri 'http://127.0.0.1:9362/json/version' -UseBasicParsing -TimeoutSec 2; Write-Output ('UP after ' + $i + 's'); break } catch {}
}
try { (Invoke-WebRequest -Uri 'http://127.0.0.1:9362/json/version' -UseBasicParsing -TimeoutSec 3).Content } catch { 'EDGE_DOWN' }