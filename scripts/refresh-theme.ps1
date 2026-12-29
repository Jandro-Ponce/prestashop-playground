# Tras editar theme.yml (assets, hooks...) PrestaShop sigue usando su copia cacheada en
# config/themes/<tema>/shop1.json. Este script la borra y limpia la caché de Symfony.
# Para cambios solo en .tpl o .css NO hace falta.
param([string]$Theme = "garhis-base")   # tema cuya copia cacheada de theme.yml se borra
. "$PSScriptRoot\_common.ps1"
cmd /c "docker compose exec -T prestashop sh -c ""rm -f config/themes/$Theme/*.json"" >nul 2>&1"
cmd /c "docker compose exec -T -u www-data prestashop php bin/console cache:clear >nul 2>&1"
"Caché del tema $Theme limpiada"
