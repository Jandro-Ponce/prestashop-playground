<?php
/**
 * Fase 4: portada. Idempotente.
 *
 * En el Back Office se haría en:
 *  - Diseño > Posiciones (hook displayHome): quitar/reordenar módulos.
 *  - Módulos > ps_customtext > Configurar: bloque de texto de portada (imagen + h1 + párrafo).
 *  - Módulos > ps_newproducts / ps_featuredproducts > Configurar: nº de productos.
 *
 * Estructura de garhis.es [C]: imagen hero (CMS) + bloque h1 con estilos en línea
 * + sección "Últimas llegadas" (8 productos) + sección "Productos populares" (8 productos).
 * Sin slider, sin banner, sin "ofertas" ni "más vendidos" en la portada.
 */
require '/var/www/html/config/config.inc.php';

$ctx = Context::getContext();
$ctx->shop = new Shop(1);
Shop::setContext(Shop::CONTEXT_SHOP, 1);
$ctx->language = new Language((int) Configuration::get('PS_LANG_DEFAULT'));
$ctx->employee = new Employee(1);
function say(string $m): void { echo $m . PHP_EOL; }

// 1) Imagen hero -> img/cms/ (BO: Diseño > Páginas CMS / gestor de imágenes; la real vive en /img/cms/).
//    Hero ORIGINAL de Garhis si existe (seed/assets/garhis-hero-original.jpg: solo uso local, no versionado);
//    si no, o con GARHIS_BRAND=demo, el placeholder. Los originales nunca se sobrescriben.
$useOriginal = getenv('GARHIS_BRAND') !== 'demo' && is_file(__DIR__ . '/assets/garhis-hero-original.jpg');
$heroFile = $useOriginal ? 'garhis-hero-original.jpg' : 'garhis-demo-hero.png';
$heroSrc = __DIR__ . '/assets/' . $heroFile;
if (!is_file($heroSrc)) { say('ERROR: falta ' . $heroSrc . ' (scripts/New-DemoHero.ps1)'); exit(1); }
@mkdir(_PS_IMG_DIR_ . 'cms', 0755, true);
copy($heroSrc, _PS_IMG_DIR_ . 'cms/' . $heroFile);
[$heroW, $heroH] = getimagesize($heroSrc);   // proporciones reales -> width/height evitan saltos de layout
say("Hero copiado a img/cms/$heroFile ({$heroW}x{$heroH})" . ($useOriginal ? ' (original)' : ' (placeholder)'));

// 2) Bloque de texto de portada (ps_customtext). HTML con estilos en línea, como el original [C].
$html = '<p><img class="img-fluid" src="' . __PS_BASE_URI__ . 'img/cms/' . $heroFile . '" alt="" width="' . $heroW . '" height="' . $heroH . '" /></p>'
    . '<section style="max-width:1200px;margin:20px auto 24px auto;padding:18px;border:1px solid rgba(0,0,0,.08);border-radius:10px;text-align:center;">'
    . '<h1 style="font-size:28px;line-height:1.25;margin:0 0 8px 0;font-weight:800;text-align:center;">Tienda de merchandising para coleccionistas.</h1>'
    . '<p style="margin:0;line-height:1.7;text-align:center;">Bienvenidos a la tienda de demostración local de merchandising y juegos de cartas coleccionables. '
    . 'Aquí hay productos ficticios: figuras de colección, cartas Magic, Pokémon, juegos de mesa y accesorios para probar el diseño.</p>'
    . '</section>';
$idInfo = (int) Db::getInstance()->getValue('SELECT id_info FROM ' . _DB_PREFIX_ . 'info ORDER BY id_info ASC');
if (!$idInfo) { say('ERROR: ps_customtext sin bloque (¿módulo instalado?)'); exit(1); }
foreach (Language::getIDs(false) as $idLang) {
    Db::getInstance()->update('info_lang', ['text' => pSQL($html, true)], 'id_info = ' . $idInfo . ' AND id_lang = ' . (int) $idLang);
}
say("ps_customtext (id_info=$idInfo) actualizado");

// 3) Hooks de displayHome: customtext, newproducts, featuredproducts (en ese orden). Resto fuera.
$idHook = (int) Hook::getIdByName('displayHome');
$keep = ['ps_customtext' => 1, 'ps_newproducts' => 2, 'ps_featuredproducts' => 3];
$rows = Db::getInstance()->executeS('SELECT hm.id_module, m.name FROM ' . _DB_PREFIX_ . 'hook_module hm JOIN ' . _DB_PREFIX_ . 'module m ON m.id_module = hm.id_module WHERE hm.id_hook = ' . $idHook);
foreach ($rows as $r) {
    if (!isset($keep[$r['name']])) {
        $mod = Module::getInstanceByName($r['name']);
        if ($mod && $mod->unregisterHook($idHook)) { say('  displayHome: quitado ' . $r['name']); }
    }
}
foreach ($keep as $name => $pos) {
    $mod = Module::getInstanceByName($name);
    if ($mod && !Hook::isModuleRegisteredOnHook($mod, 'displayHome', 1)) { $mod->registerHook('displayHome'); }
    Db::getInstance()->update('hook_module', ['position' => $pos], 'id_hook = ' . $idHook . ' AND id_module = ' . (int) $mod->id);
}
say('displayHome: customtext(1) > newproducts(2) > featuredproducts(3)');

// 4) 8 productos por sección [C]. Destacados = categoría Inicio (2).
Configuration::updateValue('NEW_PRODUCTS_NBR', 8);
Configuration::updateValue('HOME_FEATURED_NBR', 8);
Configuration::updateValue('HOME_FEATURED_CAT', 2);
// "Nuevo" = 20 días (valor por defecto) → el catálogo ficticio tiene ~13 productos nuevos.
say('Config: NEW_PRODUCTS_NBR=8, HOME_FEATURED_NBR=8, HOME_FEATURED_CAT=2');

// 5) Productos destacados: ps_featuredproducts toma los de la categoría configurada (Inicio).
//    Asegura que haya ≥8 asociados a Inicio (equivale a "Catálogo > Productos > Asociar a Inicio" en BO).
$n = (int) Db::getInstance()->getValue('SELECT COUNT(*) FROM ' . _DB_PREFIX_ . 'category_product WHERE id_category = 2');
say("Productos en categoría Inicio: $n");
if ($n < 8) {
    $ids = Db::getInstance()->executeS('SELECT id_product FROM ' . _DB_PREFIX_ . 'product WHERE active = 1 AND id_product NOT IN (SELECT id_product FROM ' . _DB_PREFIX_ . 'category_product WHERE id_category = 2) ORDER BY (id_product * 7) % 13, id_product LIMIT ' . (8 - $n));
    foreach ($ids as $i) {
        $p = new Product((int) $i['id_product']);
        $p->addToCategories([2]);
    }
    say('Asociados a Inicio: ' . count($ids));
}

Tools::clearSmartyCache();
Tools::clearCache();
Cache::clean('*');
say('OK');
