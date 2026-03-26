Add-Type -AssemblyName System.Drawing

function New-HexColor {
  param(
    [Parameter(Mandatory = $true)]
    [string]$Hex,
    [int]$Alpha = 255
  )

  $clean = $Hex.TrimStart('#')
  if ($clean.Length -ne 6) {
    throw "Hex colors must be 6 digits: $Hex"
  }

  return [System.Drawing.Color]::FromArgb(
    $Alpha,
    [Convert]::ToInt32($clean.Substring(0, 2), 16),
    [Convert]::ToInt32($clean.Substring(2, 2), 16),
    [Convert]::ToInt32($clean.Substring(4, 2), 16)
  )
}

function Use-HighQualityGraphics {
  param([System.Drawing.Graphics]$Graphics)

  $Graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $Graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $Graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $Graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
  $Graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
}

function Add-ShadowLayers {
  param(
    [System.Drawing.Graphics]$Graphics,
    [System.Drawing.Drawing2D.GraphicsPath]$Path,
    [System.Drawing.Color]$Color,
    [double]$OffsetX,
    [double]$OffsetY,
    [int]$Layers = 5
  )

  for ($layer = $Layers; $layer -ge 1; $layer--) {
    $shadowPath = $Path.Clone()
    $matrix = New-Object System.Drawing.Drawing2D.Matrix
    $matrix.Translate(
      [single]($OffsetX * $layer),
      [single]($OffsetY * $layer)
    )
    $shadowPath.Transform($matrix)

    $alpha = [Math]::Min(255, [Math]::Round(($Color.A / $Layers) * $layer))
    $shadowBrush = New-Object System.Drawing.SolidBrush(
      [System.Drawing.Color]::FromArgb(
        [int]$alpha,
        $Color.R,
        $Color.G,
        $Color.B
      )
    )
    $Graphics.FillPath($shadowBrush, $shadowPath)

    $shadowBrush.Dispose()
    $matrix.Dispose()
    $shadowPath.Dispose()
  }
}

function New-GradientBrush {
  param(
    [System.Drawing.RectangleF]$Bounds,
    [System.Drawing.Color]$TopColor,
    [System.Drawing.Color]$MidColor,
    [System.Drawing.Color]$BottomColor
  )

  $brush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    $Bounds,
    $TopColor,
    $BottomColor,
    90.0
  )

  $blend = New-Object System.Drawing.Drawing2D.ColorBlend
  $blend.Colors = [System.Drawing.Color[]]@(
    $TopColor,
    $MidColor,
    $BottomColor
  )
  $blend.Positions = [single[]]@(0.0, 0.45, 1.0)
  $brush.InterpolationColors = $blend

  return $brush
}

function Draw-GoldPath {
  param(
    [System.Drawing.Graphics]$Graphics,
    [System.Drawing.Drawing2D.GraphicsPath]$Path,
    [System.Drawing.RectangleF]$Bounds,
    [double]$OutlineWidth = 4.0,
    [double]$HighlightWidth = 1.8
  )

  Add-ShadowLayers `
    -Graphics $Graphics `
    -Path $Path `
    -Color (New-HexColor '#120A05' 70) `
    -OffsetX 1.4 `
    -OffsetY 2.2 `
    -Layers 5

  $fillBrush = New-GradientBrush `
    -Bounds $Bounds `
    -TopColor (New-HexColor '#F8D57A') `
    -MidColor (New-HexColor '#D9A042') `
    -BottomColor (New-HexColor '#8E5317')
  $Graphics.FillPath($fillBrush, $Path)

  $outlinePen = New-Object System.Drawing.Pen((New-HexColor '#7A420D'), [single]$OutlineWidth)
  $outlinePen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
  $Graphics.DrawPath($outlinePen, $Path)

  $highlightPen = New-Object System.Drawing.Pen((New-HexColor '#FFF1BA' 168), [single]$HighlightWidth)
  $highlightPen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
  $Graphics.DrawPath($highlightPen, $Path)

  $fillBrush.Dispose()
  $outlinePen.Dispose()
  $highlightPen.Dispose()
}

function Add-CenteredTextPath {
  param(
    [System.Drawing.Drawing2D.GraphicsPath]$Path,
    [string]$Text,
    [string]$FontName,
    [System.Drawing.FontStyle]$Style,
    [single]$EmSize,
    [System.Drawing.RectangleF]$Bounds
  )

  $family = New-Object System.Drawing.FontFamily($FontName)
  $format = New-Object System.Drawing.StringFormat
  $format.Alignment = [System.Drawing.StringAlignment]::Center
  $format.LineAlignment = [System.Drawing.StringAlignment]::Center
  $Path.AddString(
    $Text,
    $family,
    [int]$Style,
    $EmSize,
    $Bounds,
    $format
  )

  $format.Dispose()
  $family.Dispose()
}

function Add-Backdrop {
  param(
    [System.Drawing.Graphics]$Graphics,
    [int]$Width,
    [int]$Height
  )

  $bgRect = [System.Drawing.Rectangle]::new(0, 0, $Width, $Height)
  $bgBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    $bgRect,
    (New-HexColor '#322D2C'),
    (New-HexColor '#1F1A19'),
    90.0
  )
  $Graphics.FillRectangle($bgBrush, $bgRect)
  $bgBrush.Dispose()

  $centerGlowRect = [System.Drawing.RectangleF]::new(
    [single]($Width * 0.16),
    [single]($Height * 0.08),
    [single]($Width * 0.68),
    [single]($Height * 0.62)
  )
  $centerGlowBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    $centerGlowRect,
    (New-HexColor '#A86A2B' 70),
    (New-HexColor '#1F1A19' 0),
    90.0
  )
  $Graphics.FillEllipse($centerGlowBrush, $centerGlowRect)
  $centerGlowBrush.Dispose()

  $cornerGlowRect = [System.Drawing.RectangleF]::new(
    [single]($Width * 0.58),
    [single]($Height * 0.54),
    [single]($Width * 0.30),
    [single]($Height * 0.22)
  )
  $cornerGlowBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    $cornerGlowRect,
    (New-HexColor '#F2C26A' 26),
    (New-HexColor '#1F1A19' 0),
    0.0
  )
  $Graphics.FillEllipse($cornerGlowBrush, $cornerGlowRect)
  $cornerGlowBrush.Dispose()

  for ($index = 0; $index -lt 14; $index++) {
    $left = [int]($Width * 0.18) + ($index * 32)
    $top = [int]($Height * 0.16) + (($index % 3) * 20)
    $pen = New-Object System.Drawing.Pen((New-HexColor '#F4D58C' 10), 1)
    $Graphics.DrawLine($pen, $left, $top, $left + 110, $top + 18)
    $pen.Dispose()
  }
}

function Save-TransparentLogo {
  param([string]$OutputPath)

  $width = 1400
  $height = 820
  $bitmap = New-Object System.Drawing.Bitmap($width, $height)
  $graphics = [System.Drawing.Graphics]::FromImage($bitmap)

  Use-HighQualityGraphics -Graphics $graphics
  $graphics.Clear([System.Drawing.Color]::Transparent)

  $monogramPath = New-Object System.Drawing.Drawing2D.GraphicsPath
  Add-CenteredTextPath `
    -Path $monogramPath `
    -Text 'D' `
    -FontName 'Georgia' `
    -Style ([System.Drawing.FontStyle]::Bold -bor [System.Drawing.FontStyle]::Italic) `
    -EmSize 360 `
    -Bounds ([System.Drawing.RectangleF]::new(140, 40, 1120, 430))
  Draw-GoldPath `
    -Graphics $graphics `
    -Path $monogramPath `
    -Bounds $monogramPath.GetBounds() `
    -OutlineWidth 6.5 `
    -HighlightWidth 2.6

  $wordmarkPath = New-Object System.Drawing.Drawing2D.GraphicsPath
  Add-CenteredTextPath `
    -Path $wordmarkPath `
    -Text 'PHOTO STUDIO' `
    -FontName 'Georgia' `
    -Style ([System.Drawing.FontStyle]::Bold) `
    -EmSize 156 `
    -Bounds ([System.Drawing.RectangleF]::new(60, 470, 1280, 220))
  Draw-GoldPath `
    -Graphics $graphics `
    -Path $wordmarkPath `
    -Bounds $wordmarkPath.GetBounds() `
    -OutlineWidth 5.0 `
    -HighlightWidth 2.2

  $bitmap.Save($OutputPath, [System.Drawing.Imaging.ImageFormat]::Png)

  $monogramPath.Dispose()
  $wordmarkPath.Dispose()
  $graphics.Dispose()
  $bitmap.Dispose()
}

function Save-SquareIcon {
  param(
    [string]$OutputPath,
    [int]$Size
  )

  $bitmap = New-Object System.Drawing.Bitmap($Size, $Size)
  $graphics = [System.Drawing.Graphics]::FromImage($bitmap)

  Use-HighQualityGraphics -Graphics $graphics
  Add-Backdrop -Graphics $graphics -Width $Size -Height $Size

  $ringPen = New-Object System.Drawing.Pen((New-HexColor '#F0D28C' 44), [single]($Size * 0.03))
  $graphics.DrawEllipse(
    $ringPen,
    [single]($Size * 0.08),
    [single]($Size * 0.08),
    [single]($Size * 0.84),
    [single]($Size * 0.84)
  )
  $ringPen.Dispose()

  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  Add-CenteredTextPath `
    -Path $path `
    -Text 'D' `
    -FontName 'Georgia' `
    -Style ([System.Drawing.FontStyle]::Bold -bor [System.Drawing.FontStyle]::Italic) `
    -EmSize ([single]($Size * 0.56)) `
    -Bounds ([System.Drawing.RectangleF]::new(
      [single]($Size * 0.10),
      [single]($Size * 0.06),
      [single]($Size * 0.80),
      [single]($Size * 0.72)
    ))

  Draw-GoldPath `
    -Graphics $graphics `
    -Path $path `
    -Bounds $path.GetBounds() `
    -OutlineWidth ($Size * 0.012) `
    -HighlightWidth ($Size * 0.005)

  $tagFont = New-Object System.Drawing.Font(
    'Georgia',
    [single]($Size * 0.082),
    [System.Drawing.FontStyle]::Bold
  )
  $tagBrush = New-GradientBrush `
    -Bounds ([System.Drawing.RectangleF]::new(
      [single]($Size * 0.14),
      [single]($Size * 0.72),
      [single]($Size * 0.72),
      [single]($Size * 0.14)
    )) `
    -TopColor (New-HexColor '#F8D57A') `
    -MidColor (New-HexColor '#D9A042') `
    -BottomColor (New-HexColor '#8E5317')

  $tagShadow = New-Object System.Drawing.SolidBrush((New-HexColor '#120A05' 92))
  $format = New-Object System.Drawing.StringFormat
  $format.Alignment = [System.Drawing.StringAlignment]::Center
  $graphics.DrawString(
    'PHOTO STUDIO',
    $tagFont,
    $tagShadow,
    [single]($Size * 0.50 + ($Size * 0.006)),
    [single]($Size * 0.76 + ($Size * 0.008)),
    $format
  )
  $graphics.DrawString(
    'PHOTO STUDIO',
    $tagFont,
    $tagBrush,
    [single]($Size * 0.50),
    [single]($Size * 0.76),
    $format
  )

  $bitmap.Save($OutputPath, [System.Drawing.Imaging.ImageFormat]::Png)

  $format.Dispose()
  $tagShadow.Dispose()
  $tagBrush.Dispose()
  $tagFont.Dispose()
  $path.Dispose()
  $graphics.Dispose()
  $bitmap.Dispose()
}

$repoRoot = Resolve-Path (Join-Path $PSScriptRoot '..')
$assetsDir = Join-Path $repoRoot 'assets\branding'
$webIconsDir = Join-Path $repoRoot 'web\icons'

New-Item -ItemType Directory -Force -Path $assetsDir | Out-Null
New-Item -ItemType Directory -Force -Path $webIconsDir | Out-Null

Save-TransparentLogo -OutputPath (Join-Path $assetsDir 'd_photo_studio_logo.png')
Save-SquareIcon -OutputPath (Join-Path $assetsDir 'd_monogram.png') -Size 1024
Save-SquareIcon -OutputPath (Join-Path $repoRoot 'web\favicon.png') -Size 128
Save-SquareIcon -OutputPath (Join-Path $webIconsDir 'Icon-192.png') -Size 192
Save-SquareIcon -OutputPath (Join-Path $webIconsDir 'Icon-512.png') -Size 512
Save-SquareIcon -OutputPath (Join-Path $webIconsDir 'Icon-maskable-192.png') -Size 192
Save-SquareIcon -OutputPath (Join-Path $webIconsDir 'Icon-maskable-512.png') -Size 512
