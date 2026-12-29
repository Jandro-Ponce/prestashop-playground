# Restaura una copia de backups/. Uso: .\scripts\db-restore.ps1 backups\archivo.sql
param([Parameter(Mandatory)][string]$File)
. "$PSScriptRoot\_common.ps1"
$f = (Resolve-Path $File).Path
cmd /c "type `"$f`" | docker compose exec -T mysql mysql -uroot -p$($Env_.DB_ROOT_PASSWORD) --default-character-set=utf8mb4 $($Env_.DB_NAME) 2>nul"
if ($LASTEXITCODE -ne 0) { throw "La restauración falló" }
cmd /c "docker compose exec -T -u www-data prestashop php bin/console cache:clear >nul 2>&1"
"Restaurado: $f"
