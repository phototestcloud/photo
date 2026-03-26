Add-Type -AssemblyName System.Drawing

$src = Join-Path $PSScriptRoot "png"
$out = Join-Path $src "all_diagrams.png"

$files = @(
  (Join-Path $src "use_case.png"),
  (Join-Path $src "erd.png"),
  (Join-Path $src "activity.png"),
  (Join-Path $src "sequence_booking.png"),
  (Join-Path $src "sequence_chat.png"),
  (Join-Path $src "sequence_admin_upload.png")
)

$images = @()
foreach ($f in $files) {
  $images += [System.Drawing.Image]::FromFile($f)
}

$margin = 40
$gap = 35
$titleHeight = 70
$width = [int](($images | Measure-Object -Property Width -Maximum).Maximum + ($margin * 2))
$height = [int]($titleHeight + ($margin * 2) + (($images | Measure-Object -Property Height -Sum).Sum) + ($gap * ($images.Count - 1)))

$bmp = New-Object System.Drawing.Bitmap $width, $height
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$g.Clear([System.Drawing.Color]::White)

$titleFont = New-Object System.Drawing.Font("Times New Roman", 24, [System.Drawing.FontStyle]::Bold)
$textSize = $g.MeasureString("SYSTEM DIAGRAMS", $titleFont)
$g.DrawString("SYSTEM DIAGRAMS", $titleFont, [System.Drawing.Brushes]::Black, ($width - $textSize.Width) / 2, 18)

$y = $titleHeight + $margin
foreach ($img in $images) {
  $x = ($width - $img.Width) / 2
  $g.DrawImage($img, $x, $y, $img.Width, $img.Height)
  $y += $img.Height + $gap
}

$bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)

$g.Dispose()
$bmp.Dispose()
$titleFont.Dispose()
foreach ($img in $images) {
  $img.Dispose()
}

Write-Output "Created $out"
