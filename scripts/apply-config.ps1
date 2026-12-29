# Aplica seed/00-config.sql y limpia la caché de PrestaShop.
. "$PSScriptRoot\_common.ps1"
Invoke-Sql (Get-Content (Join-Path $Root 'seed\00-config.sql') -Raw -Encoding UTF8)
cmd /c "docker compose exec -T -u www-data prestashop php bin/console cache:clear >nul 2>&1"
Invoke-Sql "select name,value from ps_configuration where name in ('PS_PRODUCTS_PER_PAGE','PS_PRODUCTS_ORDER_BY','PS_PRODUCTS_ORDER_WAY','PS_SMARTY_FORCE_COMPILE','PS_SMARTY_CACHE') order by name;"
