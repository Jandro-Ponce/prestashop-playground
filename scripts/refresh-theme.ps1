# Tras editar theme.yml (assets, hooks...) PrestaShop sigue usando su copia cacheada en
# config/themes/<tema>/shop1.json. Este script la borra y limpia la caché de Symfony.
# Para cambios solo en .tpl o .css NO hace falta.
. "$PSScriptRoot\_common.ps1"
cmd /c "docker compose exec -T prestashop sh -c ""rm -f config/themes/garhis-base/*.json"" >nul 2>&1"
cmd /c "docker compose exec -T -u www-data prestashop php bin/console cache:clear >nul 2>&1"
"Caché del tema garhis-base limpiada"
