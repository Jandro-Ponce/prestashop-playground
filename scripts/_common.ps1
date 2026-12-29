# Utilidades comunes. Uso: . "$PSScriptRoot\_common.ps1"
$ErrorActionPreference = 'Stop'
$Root = Split-Path $PSScriptRoot -Parent
Set-Location $Root

# Carga .env (clave=valor) en un hashtable
$Env_ = @{}
Get-Content (Join-Path $Root '.env') | Where-Object { $_ -match '^\s*[^#=\s]+=' } | ForEach-Object {
    $k, $v = $_ -split '=', 2
    $Env_[$k.Trim()] = $v.Trim()
}

# Copia la carpeta seed/ a /tmp/seed del contenedor de PrestaShop (propietario www-data).
function Copy-SeedToContainer {
    $cid = (docker compose ps -q prestashop)
    cmd /c "docker compose exec -T prestashop rm -rf /tmp/seed >nul 2>&1"
    docker cp (Join-Path $Root 'seed') "${cid}:/tmp/seed"
    cmd /c "docker compose exec -T prestashop chown -R www-data:www-data /tmp/seed"
}

# Ejecuta SQL (texto por stdin) contra la BD local.
function Invoke-Sql([string]$Sql) {
    $ErrorActionPreference = 'Continue'   # PS 5.1 trata el stderr de mysql como error
    $Sql | docker compose exec -T mysql mysql "-u$($Env_.DB_USER)" "-p$($Env_.DB_PASSWD)" --default-character-set=utf8mb4 $Env_.DB_NAME 2>&1 |
        Where-Object { "$_" -notmatch 'Using a password on the command line' }
}
