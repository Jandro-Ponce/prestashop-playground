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

// Descripción de la categoría 'Productos' con el recuadro de estilos en línea que usa garhis.es [C] (texto de demostración).
$idLang = (int) Configuration::get('PS_LANG_DEFAULT');
$cat = Category::searchByNameAndParentCategoryId($idLang, 'Productos', 2);
if ($cat) {
    $c = new Category((int) $cat['id_category']);
    $desc = '<div style="max-width:1200px;margin:0 auto 24px auto;padding:18px;border:1px solid rgba(0,0,0,.08);border-radius:10px;text-align:center;"><h2 style="font-size:28px;line-height:1.25;margin:0 0 8px 0;font-weight:800;">Productos coleccionables y merchandising de demostración.</h2><p style="margin:0;line-height:1.7;">Texto de demostración de la tienda local: figuras, cartas, juegos de mesa y accesorios ficticios para probar el diseño.</p></div>';
    foreach (Language::getIDs(false) as $l) { $c->description[$l] = $desc; }
    $c->save();
    say('Descripción de la categoría Productos actualizada');
}

Tools::clearSmartyCache();
Cache::clean('*');
say('OK');
