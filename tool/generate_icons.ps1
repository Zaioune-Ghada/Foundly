# Regenerates every launcher/app icon from assets/images/logo.png.
#
#   .\tool\generate_icons.ps1
#
# Uses the pin + QR emblem (the top part of the logo) on a white square, which
# stays readable at 48 px. Android, web, iOS and macOS icons are all rewritten.

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing
Set-Location (Split-Path -Parent $PSScriptRoot)

$logoPath = (Resolve-Path "assets\images\logo.png").Path
$logo = New-Object System.Drawing.Bitmap($logoPath)

# ---- remove the "Foundly" wordmark, keep the pin + ring emblem ----
# The wordmark letters start around 56% of the height; the pin tip ends just
# above the x-height letters, so mask by region instead of a straight crop.
$wordTop = [int]($logo.Height * 0.557)      # ascenders (F, d, l) start here
$xLeft = [int]($logo.Width * 0.177)         # "F" right edge
$xRight = [int]($logo.Width * 0.702)        # "d" left edge
$xHeight = [int]($logo.Height * 0.632)      # o/u/n tops start here

$r = New-Object System.Drawing.Rectangle(0, 0, $logo.Width, $logo.Height)
$data = $logo.LockBits($r, [System.Drawing.Imaging.ImageLockMode]::ReadWrite,
  [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$stride = $data.Stride
$bytes = New-Object byte[] ($stride * $logo.Height)
[System.Runtime.InteropServices.Marshal]::Copy($data.Scan0, $bytes, 0, $bytes.Length)
for ($y = 0; $y -lt $logo.Height; $y++) {
  for ($x = 0; $x -lt $logo.Width; $x++) {
    $drop = ($y -ge $xHeight) -or ($y -ge $wordTop -and ($x -lt $xLeft -or $x -gt $xRight))
    if ($drop) { $bytes[$y * $stride + $x * 4 + 3] = 0 }
    elseif ($bytes[$y * $stride + $x * 4 + 3] -lt 170) { $bytes[$y * $stride + $x * 4 + 3] = 0 }
  }
}
[System.Runtime.InteropServices.Marshal]::Copy($bytes, 0, $data.Scan0, $bytes.Length)
$logo.UnlockBits($data)

# ---- locate the emblem (alpha bounding box) ----
$minX = $logo.Width; $minY = $logo.Height; $maxX = 0; $maxY = 0
for ($y = 0; $y -lt $logo.Height; $y++) {
  for ($x = 0; $x -lt $logo.Width; $x++) {
    if ($logo.GetPixel($x, $y).A -gt 24) {
      if ($x -lt $minX) { $minX = $x }
      if ($y -lt $minY) { $minY = $y }
      if ($x -gt $maxX) { $maxX = $x }
      if ($y -gt $maxY) { $maxY = $y }
    }
  }
}
if ($maxX -le $minX) { throw "Could not find the emblem in the logo." }

$pad = 6
$minX = [Math]::Max(0, $minX - $pad); $minY = [Math]::Max(0, $minY - $pad)
$maxX = [Math]::Min($logo.Width - 1, $maxX + $pad); $maxY = [Math]::Min($logo.Height - 1, $maxY + $pad)
$rect = New-Object System.Drawing.Rectangle($minX, $minY, ($maxX - $minX + 1), ($maxY - $minY + 1))
$emblem = $logo.Clone($rect, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
Write-Output ("emblem crop: {0}x{1}" -f $emblem.Width, $emblem.Height)

$white = [System.Drawing.Color]::White

function New-Icon {
  param(
    [string]$Path,
    [int]$Size,
    [double]$Fill = 0.84,
    [bool]$OpaqueOnly = $false
  )
  $format = if ($OpaqueOnly) {
    [System.Drawing.Imaging.PixelFormat]::Format24bppRgb
  } else {
    [System.Drawing.Imaging.PixelFormat]::Format32bppArgb
  }
  $bmp = New-Object System.Drawing.Bitmap($Size, $Size, $format)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.Clear($white)
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality

  $target = $Size * $Fill
  $ratio = [Math]::Min($target / $emblem.Width, $target / $emblem.Height)
  $dw = [int][Math]::Round($emblem.Width * $ratio)
  $dh = [int][Math]::Round($emblem.Height * $ratio)
  $dx = [int](($Size - $dw) / 2)
  $dy = [int](($Size - $dh) / 2)
  $g.DrawImage($emblem, $dx, $dy, $dw, $dh)
  $g.Dispose()

  $dir = Split-Path -Parent $Path
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
  $full = Join-Path (Get-Location) $Path
  $tmp = Join-Path $env:TEMP ("foundly-icon-" + [guid]::NewGuid().ToString("N") + ".png")
  $ms = New-Object System.IO.MemoryStream
  $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
  [System.IO.File]::WriteAllBytes($tmp, $ms.ToArray())
  $ms.Dispose()
  if (Test-Path $full) { Remove-Item $full -Force -ErrorAction SilentlyContinue }
  Copy-Item $tmp $full -Force
  Remove-Item $tmp -Force
  $ms.Dispose()
  $bmp.Dispose()
  Write-Output ("  {0} ({1}px)" -f $Path, $Size)
}

Write-Output "Android launcher icons"
New-Icon "android\app\src\main\res\mipmap-mdpi\ic_launcher.png"    48
New-Icon "android\app\src\main\res\mipmap-hdpi\ic_launcher.png"    72
New-Icon "android\app\src\main\res\mipmap-xhdpi\ic_launcher.png"   96
New-Icon "android\app\src\main\res\mipmap-xxhdpi\ic_launcher.png"  144
New-Icon "android\app\src\main\res\mipmap-xxxhdpi\ic_launcher.png" 192

Write-Output "Web icons"
New-Icon "web\icons\Icon-192.png" 192
New-Icon "web\icons\Icon-512.png" 512
New-Icon "web\icons\Icon-maskable-192.png" 192 0.56
New-Icon "web\icons\Icon-maskable-512.png" 512 0.56
New-Icon "web\favicon.png" 64 0.9

Write-Output "iOS icons"
$ios = "ios\Runner\Assets.xcassets\AppIcon.appiconset"
New-Icon "$ios\Icon-App-20x20@1x.png"  20 0.84 $true
New-Icon "$ios\Icon-App-20x20@2x.png"  40 0.84 $true
New-Icon "$ios\Icon-App-20x20@3x.png"  60 0.84 $true
New-Icon "$ios\Icon-App-29x29@1x.png"  29 0.84 $true
New-Icon "$ios\Icon-App-29x29@2x.png"  58 0.84 $true
New-Icon "$ios\Icon-App-29x29@3x.png"  87 0.84 $true
New-Icon "$ios\Icon-App-40x40@1x.png"  40 0.84 $true
New-Icon "$ios\Icon-App-40x40@2x.png"  80 0.84 $true
New-Icon "$ios\Icon-App-40x40@3x.png" 120 0.84 $true
New-Icon "$ios\Icon-App-60x60@2x.png" 120 0.84 $true
New-Icon "$ios\Icon-App-60x60@3x.png" 180 0.84 $true
New-Icon "$ios\Icon-App-76x76@1x.png"  76 0.84 $true
New-Icon "$ios\Icon-App-76x76@2x.png" 152 0.84 $true
New-Icon "$ios\Icon-App-83.5x83.5@2x.png" 167 0.84 $true
New-Icon "$ios\Icon-App-1024x1024@1x.png" 1024 0.84 $true

Write-Output "macOS icons"
$mac = "macos\Runner\Assets.xcassets\AppIcon.appiconset"
New-Icon "$mac\app_icon_16.png"   16 0.84
New-Icon "$mac\app_icon_32.png"   32 0.84
New-Icon "$mac\app_icon_64.png"   64 0.84
New-Icon "$mac\app_icon_128.png" 128 0.84
New-Icon "$mac\app_icon_256.png" 256 0.84
New-Icon "$mac\app_icon_512.png" 512 0.84
New-Icon "$mac\app_icon_1024.png" 1024 0.84

$emblem.Dispose()
$logo.Dispose()
Write-Output "Done."
