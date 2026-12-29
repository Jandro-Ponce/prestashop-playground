# Genera themes/garhis-base/assets/css/primary-color.css
#
# Classic 8.2.9 trae el cian primario (#24b9d7) escrito a mano en ~50 reglas de theme.css.
# Garhis (Classic más antiguo) usaba #2fb5d2. En vez de reescribirlas a mano, se recorre
# theme.css de classic (solo LECTURA) y se emite, para cada regla afectada, la MISMA regla
# con únicamente las declaraciones de color sustituidas por variables de base.css.
# Respeta los @media. Reejecutable: .\scripts\Build-PrimaryColor.ps1
. "$PSScriptRoot\_common.ps1"

$map = [ordered]@{
    '#24b9d7' = 'var(--garhis-primary)'          # color primario de Classic 8.2
    '#1d93ab' = 'var(--garhis-primary-hover)'    # hover
    '#198195' = 'var(--garhis-primary-active)'   # active
    '#18798d' = 'var(--garhis-primary-active)'
    '#1a8196' = 'var(--garhis-primary-active)'
}
$css = Get-Content (Join-Path $Root 'themes\classic\assets\css\theme.css') -Raw -Encoding UTF8

# Divide el CSS en bloques de primer nivel contando llaves.
function Split-TopLevel([string]$s) {
    $blocks = New-Object Collections.Generic.List[string]
    $depth = 0; $start = 0
    for ($i = 0; $i -lt $s.Length; $i++) {
        $ch = $s[$i]
        if ($ch -eq '{') { $depth++ }
        elseif ($ch -eq '}') { $depth--; if ($depth -eq 0) { $blocks.Add($s.Substring($start, $i - $start + 1).Trim()); $start = $i + 1 } }
        elseif ($ch -eq ';' -and $depth -eq 0) { $start = $i + 1 }   # @charset / @import
    }
    $blocks
}

# De una regla "sel{a:b;c:d}" devuelve "sel{...}" solo con las declaraciones que usan colores del mapa.
function Convert-Rule([string]$rule) {
    $open = $rule.IndexOf('{'); if ($open -lt 0) { return $null }
    $sel = $rule.Substring(0, $open).Trim()
    $body = $rule.Substring($open + 1).TrimEnd('}')
    if ($body -match 'url\(') { return $null }
    $kept = foreach ($d in ($body -split ';')) {
        $dd = $d.Trim(); if (-not $dd) { continue }
        $hit = $false; $new = $dd
        foreach ($k in $map.Keys) { if ($new -match [regex]::Escape($k)) { $new = $new -replace [regex]::Escape($k), $map[$k]; $hit = $true } }
        if ($hit) { $new }
    }
    if (-not $kept) { return $null }
    $lines = ($kept | ForEach-Object { "  $_;" }) -join "`n"
    "$sel {`n$lines`n}"
}

$out = New-Object Text.StringBuilder
[void]$out.AppendLine(@'
/*
 * GENERADO por scripts/Build-PrimaryColor.ps1 a partir de themes/classic/assets/css/theme.css.
 * NO EDITAR A MANO: se pierde al regenerar. Cambia el color en base.css (--garhis-primary).
 * Sustituye el cian de Classic 8.2 (#24b9d7) por el primario de Garhis (#2fb5d2).
 */
'@)
$n = 0
foreach ($b in (Split-TopLevel $css)) {
    if ($b.StartsWith('@media')) {
        $o = $b.IndexOf('{')
        $head = $b.Substring(0, $o).Trim()
        $inner = $b.Substring($o + 1, $b.Length - $o - 2)
        $rules = foreach ($r in (Split-TopLevel $inner)) { $c = Convert-Rule $r; if ($c) { $c } }
        if ($rules) { [void]$out.AppendLine("$head {"); foreach ($r in $rules) { [void]$out.AppendLine(($r -split "`n" | ForEach-Object { "  $_" }) -join "`n"); $n++ }; [void]$out.AppendLine('}') }
    }
    elseif (-not $b.StartsWith('@')) {
        $c = Convert-Rule $b; if ($c) { [void]$out.AppendLine($c); $n++ }
    }
}
$dest = Join-Path $Root 'themes\garhis-base\assets\css\primary-color.css'
[IO.File]::WriteAllText($dest, $out.ToString(), (New-Object Text.UTF8Encoding $false))
"Reglas emitidas: $n  ->  $dest"
