$ErrorActionPreference = 'Stop'
# Chay tron bo pipeline dung media cho plugin sao-theme, theo dung thu tu.
#   1. extract-frames.ps1  : tach frame tu 3 GIF nguon -> in1/in2/in3
#   2. upscale-frames.ps1  : Real-ESRGAN 2 pass -> p1_* -> p2_*
#   3. encode.ps1          : p2_* -> scene-{1,2,3}-4k/-1080p.mp4 + poster
#   4. s3final.ps1         : scene 3 grade rieng (deblur + toc toi 1.8s)
#   5. build-login.ps1     : login.mp4 + login.jpg
#   6. build-wallpaper.ps1 : 4 wallpaper
#   7. verify-package.ps1  : kiem tra goi plugin + PKG_DIFF
# Buoc 2 va phan anh 4K cua buoc 6 can Real-ESRGAN (xem README). Cac buoc khac chi can ffmpeg.
$repo = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$b = $PSScriptRoot

$steps = @(
  @{ name = 'extract-frames'; file = 'extract-frames.ps1' },
  @{ name = 'upscale-frames'; file = 'upscale-frames.ps1' },
  @{ name = 'encode';         file = 'encode.ps1' },
  @{ name = 's3final';        file = 's3final.ps1' },
  @{ name = 'build-login';    file = 'build-login.ps1' },
  @{ name = 'build-wallpaper';file = 'build-wallpaper.ps1' },
  @{ name = 'verify-package'; file = 'verify-package.ps1' }
)

foreach ($s in $steps) {
  Write-Output ''
  Write-Output ('========== ' + $s.name + ' ==========')
  & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $b $s.file)
  if ($LASTEXITCODE -ne 0) { throw ('Buoc ' + $s.name + ' that bai (exit ' + $LASTEXITCODE + ')') }
}
Write-Output ''
Write-Output 'BUILD ALL DONE'
