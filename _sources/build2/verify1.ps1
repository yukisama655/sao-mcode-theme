$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
Write-Output '=== 1. TRICH + NODE --CHECK ==='
$html = Get-Content -LiteralPath (Join-Path $repo 'pages\boot\index.html') -Raw
$m = [regex]::Match($html, '(?s)<script>(.*?)</script>')
if (-not $m.Success) { throw 'khong tim thay script' }
$js = Join-Path $repo '_sources\build2\out\boot-check.js'
[System.IO.File]::WriteAllText($js, $m.Groups[1].Value, (New-Object System.Text.UTF8Encoding($false)))
& node --check $js
if ($LASTEXITCODE -ne 0) { throw 'node --check FAIL' }
Write-Output 'node --check OK'
Write-Output '=== 2. PARSE JSON (khong BOM, khong comment) ==='
foreach ($f in @('appearance\appearance.json','.minimax-plugin\plugin.json')) {
  $p = Join-Path $repo $f
  $bytes = [System.IO.File]::ReadAllBytes($p)
  $bom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
  $txt = [System.IO.File]::ReadAllText($p)
  $null = $txt | ConvertFrom-Json
  Write-Output ($f + ' -> JSON OK, BOM=' + $bom)
  if ($bom) { throw 'BOM trong ' + $f }
}
Write-Output '=== 3. GIOI HAN GOI (16MiB/file, 64MiB/total) ==='
$files = Get-ChildItem -LiteralPath $repo -Recurse -File | Where-Object { $_.FullName -notlike '*_sources*' -and $_.FullName -notlike '*demo*' -and $_.FullName -notlike '*\.git\*' }
$sum = ($files | Measure-Object -Property Length -Sum).Sum
Write-Output ('total = ' + [math]::Round($sum/1MB,2) + ' MB, files = ' + $files.Count)
$files | Sort-Object Length -Descending | Select-Object -First 8 @{n='MB';e={[math]::Round($_.Length/1MB,2)}}, @{n='rel';e={$_.FullName.Substring($repo.Length+1)}} | Format-Table -AutoSize | Out-String