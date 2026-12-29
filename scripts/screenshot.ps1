# Captura una página LOCAL con Edge headless.
# Uso: .\scripts\screenshot.ps1 -Path /es/ -Out C:\ruta\home.png [-Width 1440 -Height 1000] [-Mobile]
# Solo admite localhost (nunca capturamos garhis.es desde aquí).
param(
    [string]$Path = '/es/',
    [Parameter(Mandatory)][string]$Out,
    [int]$Width = 1440,
    [int]$Height = 1000,
    [switch]$Mobile
)
$edge = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'
if ($Mobile) { $Width = 500; if (-not $PSBoundParameters.ContainsKey("Height")) { $Height = 900 } }   # 500 px = ancho mínimo de la ventana headless de Edge (tramo móvil <= 574 px)
$url = "http://localhost:8080$Path"
$profile = Join-Path $env:TEMP ('ps-edge-profile-' + [guid]::NewGuid().ToString('N').Substring(0,8))   # perfil nuevo: evita CSS cacheado
New-Item -ItemType Directory -Force (Split-Path $Out) | Out-Null
if (Test-Path $Out) { Remove-Item $Out -Force }
$args_ = @('--headless=new', '--disable-gpu', '--hide-scrollbars', "--user-data-dir=$profile",
    "--window-size=$Width,$Height", '--virtual-time-budget=6000', "--screenshot=$Out", $url)
if ($Mobile) { $args_ += '"--user-agent=Mozilla/5.0 (iPhone; CPU iPhone OS 16_0 like Mac OS X) AppleWebKit/605.1.15 Mobile/15E148"' }
$p = Start-Process $edge -ArgumentList $args_ -PassThru -WindowStyle Hidden
if (-not $p.WaitForExit(60000)) { $p.Kill() }
if (Test-Path $Out) { "OK: $Out" } else { throw "No se generó la captura de $url" }
