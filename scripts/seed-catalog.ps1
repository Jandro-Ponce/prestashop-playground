# Carga (o recarga, sin duplicar) el catálogo de demostración.
# Hace copia de seguridad previa, genera imágenes placeholder si faltan y ejecuta seed/seed-catalog.php.
param([switch]$SkipBackup)
. "$PSScriptRoot\_common.ps1"

if (-not $SkipBackup) { & "$PSScriptRoot\db-backup.ps1" -Name pre-catalogo }
if (-not (Test-Path (Join-Path $Root 'seed\images\MTG-PB-001.jpg'))) { & "$PSScriptRoot\New-DemoImages.ps1" }

Copy-SeedToContainer
docker compose exec -T -u www-data prestashop php /tmp/seed/seed-catalog.php
if ($LASTEXITCODE -ne 0) { throw 'El importador falló (la copia de seguridad previa está en backups/)' }
cmd /c "docker compose exec -T -u www-data prestashop php bin/console cache:clear >nul 2>&1"
