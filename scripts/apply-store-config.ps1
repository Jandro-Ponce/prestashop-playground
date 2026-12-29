# Aplica la configuración de tienda "de Back Office" de seed/02-store-config.php (idempotente).
param([switch]$SkipBackup)
. "$PSScriptRoot\_common.ps1"
if (-not $SkipBackup) { & "$PSScriptRoot\db-backup.ps1" -Name pre-config }
if (-not (Test-Path (Join-Path $Root 'seed\assets\garhis-demo-logo.png'))) { & "$PSScriptRoot\New-DemoLogo.ps1" }
Copy-SeedToContainer
docker compose exec -T -u www-data prestashop php /tmp/seed/02-store-config.php
if ($LASTEXITCODE -ne 0) { throw 'apply-store-config falló' }
cmd /c "docker compose exec -T -u www-data prestashop php bin/console cache:clear >nul 2>&1"
