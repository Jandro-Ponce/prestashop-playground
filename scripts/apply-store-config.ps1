# Aplica la configuración de tienda "de Back Office" de seed/0N-*.php (idempotente), en orden.
# (02 = cabecera, 03 = menú, ...). El catálogo (seed-catalog.php) va aparte: .\scripts\seed-catalog.ps1
param([switch]$SkipBackup, [ValidateSet('original', 'demo')][string]$Brand = 'original')  # -Brand demo = logo/hero placeholder
. "$PSScriptRoot\_common.ps1"
if (-not $SkipBackup) { & "$PSScriptRoot\db-backup.ps1" -Name pre-config }
if (-not (Test-Path (Join-Path $Root 'seed\assets\garhis-demo-logo.png'))) { & "$PSScriptRoot\New-DemoLogo.ps1" }
Copy-SeedToContainer
foreach ($f in (Get-ChildItem (Join-Path $Root 'seed') -Filter '*.php' | Where-Object { $_.Name -match '^(0[2-9]|[1-9]\d)-' } | Sort-Object Name)) {
    "--- $($f.Name)"
    docker compose exec -T -u www-data -e GARHIS_BRAND=$Brand prestashop php "/tmp/seed/$($f.Name)"
    if ($LASTEXITCODE -ne 0) { throw "$($f.Name) falló" }
}
cmd /c "docker compose exec -T -u www-data prestashop php bin/console cache:clear >nul 2>&1"
