Add-Type -AssemblyName System.Drawing

$size = 1024
$bitmap = New-Object System.Drawing.Bitmap($size, $size)
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$graphics.Clear([System.Drawing.Color]::FromArgb(81, 71, 217))

# Background gradient
$rect = New-Object System.Drawing.Rectangle(0, 0, $size, $size)
$gradient = New-Object System.Drawing.Drawing2D.LinearGradientBrush($rect, [System.Drawing.Color]::FromArgb(81,71,217), [System.Drawing.Color]::FromArgb(140,62,200), 45)
$graphics.FillRectangle($gradient, $rect)

# Decorative circles
$graphics.FillEllipse((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(24,255,255,255))), 694, 86, 232, 232)
$graphics.FillEllipse((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(20,246,196,83))), -10, 698, 304, 304)

# Wallet
$white = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(251,250,255))
$gold = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(246,196,83))
$purple = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(109,69,211), 34)
$purple.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
$purple.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
$purple.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
function Fill-RoundedRect {
    param($g, $brush, [int]$x, [int]$y, [int]$width, [int]$height, [int]$radius)
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $diameter = $radius * 2
    $path.AddArc($x, $y, $diameter, $diameter, 180, 90)
    $path.AddArc($x + $width - $diameter, $y, $diameter, $diameter, 270, 90)
    $path.AddArc($x + $width - $diameter, $y + $height - $diameter, $diameter, $diameter, 0, 90)
    $path.AddArc($x, $y + $height - $diameter, $diameter, $diameter, 90, 90)
    $path.CloseFigure()
    $g.FillPath($brush, $path)
    $path.Dispose()
}
Fill-RoundedRect $graphics $white 245 303 533 487 70
Fill-RoundedRect $graphics $white 245 423 599 368 80
$graphics.FillRectangle($gold, 694, 504, 150, 123)
$graphics.FillEllipse((New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(109,69,211))), 745, 552, 26, 26)

# Upward performance line
$points = [System.Drawing.Point[]]@(
    (New-Object System.Drawing.Point(389,571)),
    (New-Object System.Drawing.Point(455,505)),
    (New-Object System.Drawing.Point(505,555)),
    (New-Object System.Drawing.Point(632,428))
)
$graphics.DrawLines($purple, $points)
$graphics.DrawLine($purple, 560, 428, 632, 428)
$graphics.DrawLine($purple, 632, 428, 632, 500)

$target = Join-Path $PSScriptRoot '..\Assets.xcassets\AppIcon.appiconset\AppIcon-1024.png'
$bitmap.Save($target, [System.Drawing.Imaging.ImageFormat]::Png)
$graphics.Dispose()
$bitmap.Dispose()
Write-Output "Saved $target"
