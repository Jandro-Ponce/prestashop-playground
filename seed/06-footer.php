<?php
/**
 * Fase 7: pie de página. Idempotente.
 *
 * En el Back Office:
 *  - Diseño > Posiciones (displayFooterBefore / displayFooter / displayFooterAfter)
 *  - Diseño > Páginas (CMS) y Diseño > Lista de enlaces (ps_linklist)
 *  - Módulos > ps_socialfollow, ps_contactinfo (Preferencias > Tienda > Contacto), blockreassurance
 *
 * Estructura de garhis.es [C]: banda azul (mensaje + newsletter + redes) · bloque oscuro con 3 columnas de enlaces
 * (Productos / Soporte / Sobre Garhis) + "Su cuenta" + datos de la tienda con logo · 3 reaseguros · línea legal.
 * Los TEXTOS de las páginas CMS son de demostración (no se copian los de garhis.es).
 */
require '/var/www/html/config/config.inc.php';

$ctx = Context::getContext();
$ctx->shop = new Shop(1);
Shop::setContext(Shop::CONTEXT_SHOP, 1);
$ctx->language = new Language((int) Configuration::get('PS_LANG_DEFAULT'));
$ctx->employee = new Employee(1);
$idLang = (int) $ctx->language->id;
$langs = Language::getIDs(false);
function say(string $m): void { echo $m . PHP_EOL; }

// 1) Redes sociales (ps_socialfollow): perfiles públicos que aparecen en el HTML de garhis.es [C].
$social = [
    'FACEBOOK' => 'https://www.facebook.com/p/Garhis-100064064372248/',
    'TWITTER' => 'https://twitter.com/garhis_regalos',
    'YOUTUBE' => 'https://www.youtube.com/channel/UCmNR07K00ZxuY4mBsFIAvrw',
    'PINTEREST' => 'https://pinterest.com',
    'INSTAGRAM' => 'https://www.instagram.com/garhis_regalosfrikis/',
    'TIKTOK' => 'https://www.tiktok.com/@garhis',
];
foreach ($social as $k => $v) { Configuration::updateValue('BLOCKSOCIAL_' . $k, $v); }
say('Redes sociales configuradas: ' . count($social));

// 2) Páginas CMS (placeholder). Se renombran las 5 de demo y se crea "Eventos y Torneos".
$cmsDefs = [
    1 => ['Envíos y devoluciones', 'envios-y-devoluciones'],
    2 => ['Aviso legal', 'aviso-legal'],
    3 => ['Condiciones generales', 'condiciones-generales'],
    4 => ['Garhis tienda Friki en Valencia', 'garhis-tienda-friki-en-valencia'],
    5 => ['Política de Privacidad y Cookies', 'politica-de-privacidad-y-cookies'],
];
$demoText = '<p>Contenido de demostración de la tienda local. Sustituir por el texto real en la tienda definitiva.</p>';
foreach ($cmsDefs as $id => [$title, $rewrite]) {
    $cms = new CMS($id);
    if (!Validate::isLoadedObject($cms)) { continue; }
    foreach ($langs as $l) {
        $cms->meta_title[$l] = $title;
        $cms->head_seo_title[$l] = $title;
        $cms->link_rewrite[$l] = $rewrite;
        $cms->content[$l] = $demoText;
    }
    $cms->save();
}
$idEvents = (int) Db::getInstance()->getValue('SELECT c.id_cms FROM ' . _DB_PREFIX_ . 'cms_lang c WHERE c.meta_title = \'Eventos y Torneos\' AND c.id_lang = ' . $idLang);
if (!$idEvents) {
    $cms = new CMS();
    $cms->id_cms_category = 1;
    $cms->active = 1;
    $cms->indexation = 1;
    foreach ($langs as $l) {
        $cms->meta_title[$l] = 'Eventos y Torneos';
        $cms->head_seo_title[$l] = 'Eventos y Torneos';
        $cms->link_rewrite[$l] = 'eventos-y-torneos';
        $cms->content[$l] = $demoText;
        $cms->meta_description[$l] = '';
        $cms->meta_keywords[$l] = '';
    }
    $cms->add();
    $idEvents = (int) $cms->id;
}
say("Páginas CMS listas (Eventos y Torneos = $idEvents)");

// 3) Bloques de enlaces del pie (ps_linklist) en displayFooter: Productos / Soporte / Sobre Garhis.
$idHookFooter = (int) Hook::getIdByName('displayFooter');
$blocks = [
    ['Productos', ['cms' => [false], 'product' => ['prices-drop', 'new-products', 'best-sales'], 'static' => [false]]],
    ['Soporte', ['cms' => ['1', '2', '3', '5'], 'product' => [false], 'static' => ['sitemap']]],
    ['Sobre Garhis', ['cms' => ['4', (string) $idEvents], 'product' => [false], 'static' => ['contact', 'stores']]],
];
$existing = Db::getInstance()->executeS('SELECT id_link_block FROM ' . _DB_PREFIX_ . 'link_block WHERE id_hook = ' . $idHookFooter . ' ORDER BY position, id_link_block');
foreach ($blocks as $i => [$name, $content]) {
    $lb = isset($existing[$i]) ? new PrestaShop\Module\LinkList\Model\LinkBlock((int) $existing[$i]['id_link_block']) : new PrestaShop\Module\LinkList\Model\LinkBlock();
    $lb->id_hook = $idHookFooter;
    $lb->position = $i;
    $lb->content = json_encode($content);
    foreach ($langs as $l) { $lb->name[$l] = $name; $lb->custom_content[$l] = json_encode([]); }
    $lb->save();
}
// El orden real lo marca link_block_shop.position (no link_block.position)
foreach (Db::getInstance()->executeS('SELECT id_link_block FROM ' . _DB_PREFIX_ . 'link_block WHERE id_hook = ' . $idHookFooter . ' ORDER BY id_link_block') as $i => $r) {
    Db::getInstance()->update('link_block_shop', ['position' => $i], 'id_link_block = ' . (int) $r['id_link_block']);
    Db::getInstance()->update('link_block', ['position' => $i], 'id_link_block = ' . (int) $r['id_link_block']);
}
say('Bloques de enlaces del pie: ' . count($blocks));

// 4) Datos de la tienda (ps_contactinfo) — FICTICIOS.
Configuration::updateValue('PS_SHOP_ADDR1', 'Calle de la Demostración 1');
Configuration::updateValue('PS_SHOP_CODE', '46000');
Configuration::updateValue('PS_SHOP_CITY', 'Valencia');
Configuration::updateValue('PS_SHOP_COUNTRY_ID', (int) Country::getByIso('ES'));
Configuration::updateValue('PS_SHOP_EMAIL', 'info@garhis.local');
Configuration::updateValue('PS_CONTACT_INFO_DISPLAY_EMAIL', 1);
say('Datos de la tienda (ficticios) actualizados');

// 5) Reaseguro (blockreassurance): 3 bloques como en garhis.es [C]. Iconos del pack nativo [S] (el real usa PNG propios).
$reas = [
    1 => ['Envío Gratuito', 'En compras superiores a 250€ en Península.', 'parcel.svg', 0, 0],
    2 => ['Política de envío y devoluciones', '', 'carrier.svg', 1, 1],
    3 => ['Atención al cliente', '', 'support.svg', 0, 0],
];
foreach ($reas as $id => [$title, $desc, $icon, $typeLink, $idCms]) {
    Db::getInstance()->update('psreassurance', [
        'icon' => '/modules/blockreassurance/views/img/reassurance/pack2/' . $icon,
        'type_link' => $typeLink ?: null,
        'id_cms' => $idCms ?: null,
        'status' => 1,
        'position' => $id,
    ], 'id_psreassurance = ' . (int) $id, 0, true);
    foreach ($langs as $l) {
        Db::getInstance()->update('psreassurance_lang', ['title' => pSQL($title), 'description' => pSQL($desc)], 'id_psreassurance = ' . (int) $id . ' AND id_lang = ' . (int) $l);
    }
}
Configuration::updateValue('PSR_HOOK_FOOTER', 1);   // 1 = mostrar en el pie (hook displayFooterAfter); por defecto está desactivado
say('Reaseguro: 3 bloques, visible en el pie');

// 6) Hooks: reaseguro solo en displayFooterAfter; sin lista de deseos en el pie (el real no la tiene).
$mod = Module::getInstanceByName('blockreassurance');
$idHookBefore = (int) Hook::getIdByName('displayFooterBefore');
if ($mod && Hook::isModuleRegisteredOnHook($mod, 'displayFooterBefore', 1)) { $mod->unregisterHook($idHookBefore); say('blockreassurance retirado de displayFooterBefore'); }
$wl = Module::getInstanceByName('blockwishlist');
if ($wl && Hook::isModuleRegisteredOnHook($wl, 'displayFooter', 1)) { $wl->unregisterHook($idHookFooter); say('blockwishlist retirado de displayFooter'); }

Tools::clearSmartyCache();
Cache::clean('*');
say('OK');
