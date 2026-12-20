$ErrorActionPreference = 'Stop'
$b = 'C:\Users\Yuki Huynh\Desktop\SAO Mcode Theme\_sources\build2'
$exe = Join-Path $b 'tools\realesrgan\realesrgan-ncnn-vulkan.exe'
$src = 'C:\Users\Yuki Huynh\Desktop\SAO Mcode Theme\_sources\pinB-586945763982755001.jpg'
$w1 = Join-Path $b 'wall_p1'
$w2 = Join-Path $b 'wall_p2'
New-Item -ItemType Directory -Force -Path $w1 | Out-Null
New-Item -ItemType Directory -Force -Path $w2 | Out-Null
$sw = [System.Diagnostics.Stopwatch]::StartNew()
& $exe -i $src -o $w1 -n realesrgan-x4plus-anime -s 4 -f png
Write-Output ('pass1 exit=' + $LASTEXITCODE + ' t=' + [math]::Round($sw.Elapsed.TotalSeconds,1))
Get-ChildItem $w1 | ForEach-Object { Write-Output ('  ' + $_.Name + ' ' + [math]::Round($_.Length/1MB,2) + ' MB') }
& $exe -i $w1 -o $w2 -n realesrgan-x4plus-anime -s 2 -f png
Write-Output ('pass2 exit=' + $LASTEXITCODE + ' t=' + [math]::Round($sw.Elapsed.TotalSeconds,1))
Get-ChildItem $w2 | ForEach-Object { Write-Output ('  ' + $_.Name + ' ' + [math]::Round($_.Length/1MB,2) + ' MB') }
Write-Output 'WALL UPSCALE DONE'