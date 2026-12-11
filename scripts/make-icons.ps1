# Draws the PNG icons (the same design as icon.svg): powershell -File scripts/make-icons.ps1
Add-Type -AssemblyName System.Drawing
$root = Split-Path $PSScriptRoot -Parent

function New-RoundRect([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
  $p = New-Object System.Drawing.Drawing2D.GraphicsPath
  $d = 2 * $r
  $p.AddArc($x, $y, $d, $d, 180, 90)
  $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
  $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
  $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
  $p.CloseFigure()
  return $p
}

# size: pixels; rounded: corners on the background; scale: tile size relative to icon.svg (1 = the same)
function Save-Icon([string]$name, [int]$size, [bool]$rounded, [float]$scale) {
  $bmp = New-Object System.Drawing.Bitmap $size, $size
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = 'AntiAlias'
  $g.Clear([System.Drawing.Color]::Transparent)
  $u = $size / 64.0
  $bg = New-Object System.Drawing.SolidBrush ([System.Drawing.ColorTranslator]::FromHtml('#161b22'))
  if ($rounded) { $g.FillPath($bg, (New-RoundRect 0 0 $size $size (14 * $u))) } else { $g.FillRectangle($bg, 0, 0, $size, $size) }
  # tiles around the centre, scaled
  $tiles = @(@(14, 14, '#6ea8fe'), @(34, 14, '#f59e0b'), @(14, 34, '#3fb950'), @(34, 34, '#f778ba'))
  foreach ($t in $tiles) {
    $x = (32 + ($t[0] - 32) * $scale) * $u
    $y = (32 + ($t[1] - 32) * $scale) * $u
    $w = 16 * $scale * $u
    $b = New-Object System.Drawing.SolidBrush ([System.Drawing.ColorTranslator]::FromHtml($t[2]))
    $g.FillPath($b, (New-RoundRect $x $y $w $w (4 * $scale * $u)))
  }
  $bmp.Save((Join-Path $root $name), [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose(); $bmp.Dispose()
}

Save-Icon 'icon-192.png' 192 $true 1.0
Save-Icon 'icon-512.png' 512 $true 1.0
Save-Icon 'icon-maskable-512.png' 512 $false 0.8   # tiles kept inside the maskable safe zone
Save-Icon 'apple-touch-icon.png' 180 $false 1.0    # iOS rounds the corners itself
