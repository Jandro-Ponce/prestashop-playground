# Genera un hero PLACEHOLDER (no es la imagen de Garhis) en seed/assets/garhis-demo-hero.png (1376x768 como el original [C]).
. "$PSScriptRoot\_common.ps1"
Add-Type -AssemblyName System.Drawing
$dest = Join-Path $Root 'seed\assets'
New-Item -ItemType Directory -Force $dest | Out-Null
$w = 1376; $h = 768
$bmp = New-Object Drawing.Bitmap $w, $h
$g = [Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'
$rect = New-Object Drawing.Rectangle 0, 0, $w, $h
$grad = New-Object Drawing.Drawing2D.LinearGradientBrush $rect, ([Drawing.ColorTranslator]::FromHtml('#00182A')), ([Drawing.ColorTranslator]::FromHtml('#1363A1')), 35
$g.FillRectangle($grad, $rect)
$orange = New-Object Drawing.SolidBrush ([Drawing.ColorTranslator]::FromHtml('#F2994A'))
$g.FillEllipse((New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(60, 242, 153, 74))), 880, -120, 700, 700)
$g.FillEllipse((New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(40, 255, 255, 255))), 1000, 380, 520, 520)
$fBig = New-Object Drawing.Font 'Segoe UI Black', 120, ([Drawing.FontStyle]::Bold), ([Drawing.GraphicsUnit]::Pixel)
$fSub = New-Object Drawing.Font 'Segoe UI Semibold', 40, ([Drawing.FontStyle]::Regular), ([Drawing.GraphicsUnit]::Pixel)
$white = New-Object Drawing.SolidBrush ([Drawing.Color]::White)
$g.DrawString('GARHIS', $fBig, $white, 90, 250)
$g.FillRectangle($orange, 98, 400, 360, 10)
$g.DrawString('IMAGEN DE DEMOSTRACION (PLACEHOLDER)', $fSub, $white, 94, 425)
$bmp.Save((Join-Path $dest 'garhis-demo-hero.png'), [Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
"Hero generado: $(Join-Path $dest 'garhis-demo-hero.png')"