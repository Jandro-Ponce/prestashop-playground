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

# Ejecuta SQL (texto por stdin) contra la BD local.
function Invoke-Sql([string]$Sql) {
    $ErrorActionPreference = 'Continue'   # PS 5.1 trata el stderr de mysql como error
    $Sql | docker compose exec -T mysql mysql "-u$($Env_.DB_USER)" "-p$($Env_.DB_PASSWD)" --default-character-set=utf8mb4 $Env_.DB_NAME 2>&1 |
        Where-Object { "$_" -notmatch 'Using a password on the command line' }
}
