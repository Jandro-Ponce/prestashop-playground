# Cambia el tema activo y REAPLICA la disposición de módulos/hooks de la tienda.
# Motivo: al activar un tema, PrestaShop reaplica los hooks de global_settings (los de Classic, heredados por los temas hijos)
# y pisa lo configurado en seed/02..06 (portada, selectores de idioma/moneda, pie...). Los seeds son idempotentes.
# Uso: .\scripts\switch-theme.ps1 -Theme garhis-modern     (classic | garhis-base | garhis-modern)
param([Parameter(Mandatory)][ValidateSet('classic', 'garhis-base', 'garhis-modern')][string]$Theme, [switch]$NoSeeds)
. "$PSScriptRoot\_common.ps1"
& "$PSScriptRoot\db-backup.ps1" -Name "pre-switch-$Theme" | Out-Null
cmd /c "docker compose exec -T -u www-data prestashop php bin/console prestashop:theme:enable $Theme 2>&1"
if (-not $NoSeeds -and $Theme -ne 'classic') { & "$PSScriptRoot\apply-store-config.ps1" -SkipBackup | Out-Null }
& "$PSScriptRoot\refresh-theme.ps1" -Theme $Theme
Invoke-Sql "select theme_name from ps_shop;"
