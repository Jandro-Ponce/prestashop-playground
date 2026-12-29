# Genera imágenes placeholder (800x800 JPG) para cada producto de seed/products.csv.
# Son 100% sintéticas: color por categoría + nombre + "DEMO". No se descarga nada.
# Salida: seed/images/<REF>.jpg (ignorada por Git; se regenera con este script).
. "$PSScriptRoot\_common.ps1"
Add-Type -AssemblyName System.Drawing

$out = Join-Path $Root 'seed\images'
New-Item -ItemType Directory -Force $out | Out-Null

# Color de fondo por prefijo de referencia
$palette = @{
    MTG = '#B5651D'; PKM = '#E3B505'; OPC = '#B0282E'; LRC = '#6A4C93'; OTC = '#1B998B'
    ACC = '#4B6584'; JM = '#2E8B57'; MRC = '#C2528B'; FNK = '#1363A1'; TRN = '#1F1F2E'
}
$label = @{
    MTG = 'MAGIC TCG'; PKM = 'POKEMON TCG'; OPC = 'ONE PIECE TCG'; LRC = 'LORCANA TCG'; OTC = 'OTROS TCG'
    ACC = 'ACCESORIOS'; JM = 'JUEGOS DE MESA'; MRC = 'MERCHANDISING'; FNK = 'FUNKO'; TRN = 'TORNEO'
}

function New-Brush($hex) { New-Object Drawing.SolidBrush ([Drawing.ColorTranslator]::FromHtml($hex)) }

$rows = Import-Csv (Join-Path $Root 'seed\products.csv') -Delimiter ';' -Encoding UTF8
foreach ($r in $rows) {
    $prefix = ($r.ref -split '-')[0]
    $bmp = New-Object Drawing.Bitmap 800, 800
    $g = [Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAlias'
    $base = [Drawing.ColorTranslator]::FromHtml($palette[$prefix])
    $rect = New-Object Drawing.Rectangle 0, 0, 800, 800
    $grad = New-Object Drawing.Drawing2D.LinearGradientBrush $rect, $base, ([Drawing.Color]::FromArgb(255, [int]($base.R * .55), [int]($base.G * .55), [int]($base.B * .55))), 60
    $g.FillRectangle($grad, $rect)
    # "carta" decorativa
    $card = New-Object Drawing.Rectangle 230, 120, 340, 480
    $g.FillRectangle((New-Brush '#FFFFFF'), $card)
    $g.DrawRectangle((New-Object Drawing.Pen ([Drawing.Color]::FromArgb(255, 30, 30, 30)), 6), $card)
    $inner = New-Object Drawing.Rectangle 250, 140, 300, 300
    $g.FillRectangle((New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(110, $base.R, $base.G, $base.B))), $inner)

    $fmt = New-Object Drawing.StringFormat; $fmt.Alignment = 'Center'; $fmt.LineAlignment = 'Center'
    $fLabel = New-Object Drawing.Font 'Segoe UI', 26, ([Drawing.FontStyle]::Bold)
    $fName = New-Object Drawing.Font 'Segoe UI', 22, ([Drawing.FontStyle]::Bold)
    $fSmall = New-Object Drawing.Font 'Segoe UI', 18
    $white = New-Brush '#FFFFFF'; $dark = New-Brush '#1E1E1E'

    $g.DrawString($label[$prefix], $fLabel, $dark, (New-Object Drawing.RectangleF 230, 460, 340, 60), $fmt)
    $g.DrawString($r.ref, $fSmall, $dark, (New-Object Drawing.RectangleF 230, 520, 340, 40), $fmt)
    # Nombre recortado, en la parte inferior
    $name = if ($r.name.Length -gt 70) { $r.name.Substring(0, 67) + '...' } else { $r.name }
    $g.DrawString($name, $fName, $white, (New-Object Drawing.RectangleF 40, 625, 720, 130), $fmt)
    $g.DrawString('DEMO', $fSmall, $white, (New-Object Drawing.RectangleF 600, 20, 180, 40), $fmt)

    $bmp.Save((Join-Path $out "$($r.ref).jpg"), [Drawing.Imaging.ImageFormat]::Jpeg)
    $g.Dispose(); $bmp.Dispose()
}
"Imágenes generadas: $((Get-ChildItem $out -Filter *.jpg).Count) en $out"
