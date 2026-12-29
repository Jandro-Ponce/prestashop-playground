<?php
/**
 * Fase 6: listado de categoría. Idempotente.
 * BO: Módulos > ps_categorytree > Configurar ("Categoría raíz" = Categoría actual).
 * garhis.es [C] muestra en la columna izquierda la categoría ACTUAL como título y sus hijas debajo.
 */
require '/var/www/html/config/config.inc.php';
function say(string $m): void { echo $m . PHP_EOL; }

Configuration::updateValue('BLOCK_CATEG_ROOT_CATEGORY', 1);   // 0 = Inicio, 1 = categoría actual, 2 = categoría padre
Configuration::updateValue('BLOCK_CATEG_MAX_DEPTH', 2);        // el real muestra hijas y nietas (p. ej. TCG > Magic > Bundle) [C]
say('ps_categorytree: raíz = categoría actual, profundidad 2');

Tools::clearSmartyCache();
Cache::clean('*');
say('OK');
