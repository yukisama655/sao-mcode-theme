$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$dst = Join-Path $env:USERPROFILE '.minimax\plugins\sao-theme'

node (Join-Path $PSScriptRoot 'verify-boot.js')
node --check (Join-Path $PSScriptRoot 'out\boot-script.js')
Write-Output 'NODE_CHECK_OK'

$ab = [System.IO.File]::ReadAllBytes((Join-Path $repo 'appearance\appearance.json'))
$pb = [System.IO.File]::ReadAllBytes((Join-Path $repo '.minimax-plugin\plugin.json'))
$aj = [System.Text.Encoding]::UTF8.GetString($ab) | ConvertFrom-Json
$pj = [System.Text.Encoding]::UTF8.GetString($pb) | ConvertFrom-Json
Write-Output ('JSON_OK version=' + $pj.version + ' appearanceBOM=' + ($ab[0] -eq 239) + ' pluginBOM=' + ($pb[0] -eq 239))
Write-Output ('WALLPAPERS=' + (($aj.wallpapers | ForEach-Object { $_.id + ':' + $_.kind }) -join ', '))
Write-Output ('SETTINGS=' + (($aj.settings | ForEach-Object { $_.key + '=' + $_.default }) -join ', '))
Write-Output ('PLUGIN_SKILLS=' + ($pj.skills -join ', '))
foreach ($sk in $pj.skills) { if (-not (Test-Path -LiteralPath (Join-Path $repo $sk))) { Write-Output ('SKILL_MISSING ' + $sk) } }

$src = @()
foreach ($root in @('.minimax-plugin', 'appearance', 'pages', 'wallpapers', 'skills')) {
  $src += Get-ChildItem -LiteralPath (Join-Path $repo $root) -Recurse -File
}
foreach ($icon in @('icon.png', 'icon-dark.png')) {
  $src += Get-Item -LiteralPath (Join-Path $repo $icon)
}
$installed = Get-ChildItem -LiteralPath $dst -Recurse -File
Write-Output ('REPO_PKG=' + $src.Count + ' file / ' + [math]::Round((($src | Measure-Object Length -Sum).Sum)/1MB,2) + ' MB')
Write-Output ('INSTALLED=' + $installed.Count + ' file / ' + [math]::Round((($installed | Measure-Object Length -Sum).Sum)/1MB,2) + ' MB')

$diff = 0
foreach ($f in $src) {
  $rel = $f.FullName.Substring($repo.Length).TrimStart([char]92)
  $target = Join-Path $dst $rel
  if (-not (Test-Path -LiteralPath $target)) { Write-Output ('MISSING ' + $rel); $diff++ }
  elseif ((Get-Item -LiteralPath $target).Length -ne $f.Length) { Write-Output ('SIZE_DIFF ' + $rel); $diff++ }
}
foreach ($f in $installed) {
  $rel = $f.FullName.Substring($dst.Length).TrimStart([char]92)
  if (-not (Test-Path -LiteralPath (Join-Path $repo $rel))) { Write-Output ('STALE ' + $rel); $diff++ }
}
Write-Output ('PKG_DIFF=' + $diff)
