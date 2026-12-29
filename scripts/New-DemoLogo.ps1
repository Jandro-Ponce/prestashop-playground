# Genera un logotipo PLACEHOLDER (no es el logo de Garhis) en seed/assets/garhis-demo-logo.png.
# Solo texto "GARHIS" + "DEMO LOCAL" con la paleta de marca. Se versiona (es pequeño y propio).
. "$PSScriptRoot\_common.ps1"
Add-Type -AssemblyName System.Drawing

$dest = Join-Path $Root 'seed\assets'
New-Item -ItemType Directory -Force $dest | Out-Null
$w = 560; $h = 170
$bmp = New-Object Drawing.Bitmap $w, $h
$g = [Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'
$g.Clear([Drawing.Color]::Transparent)

$night = [Drawing.ColorTranslator]::FromHtml('#00182A')
$blue = [Drawing.ColorTranslator]::FromHtml('#1363A1')
$fMain = New-Object Drawing.Font 'Segoe UI Black', 86, ([Drawing.FontStyle]::Bold), ([Drawing.GraphicsUnit]::Pixel)
$fSub = New-Object Drawing.Font 'Segoe UI Semibold', 26, ([Drawing.FontStyle]::Regular), ([Drawing.GraphicsUnit]::Pixel)
$g.DrawString('GARHIS', $fMain, (New-Object Drawing.SolidBrush $night), 6, 8)
$g.FillRectangle((New-Object Drawing.SolidBrush $blue), 14, 128, 520, 8)
$g.DrawString('TIENDA DE DEMOSTRACION LOCAL', $fSub, (New-Object Drawing.SolidBrush $blue), 12, 138)
$bmp.Save((Join-Path $dest 'garhis-demo-logo.png'), [Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
"Logo generado: $(Join-Path $dest 'garhis-demo-logo.png')"
