<?php
/**
 * Fase 3: entradas del menú principal (módulo ps_mainmenu). Idempotente.
 *
 * En el Back Office se haría en: Diseño > Menú principal (ps_mainmenu > Configurar).
 * Estructura de garhis.es [C]: 5 entradas de nivel 0 —
 *   Productos (categoría), Funko (categoría), Universos (categoría),
 *   Trading Card Games (categoría) y "Ofertas Frikis" (enlace a productos rebajados).
 */
require '/var/www/html/config/config.inc.php';

$ctx = Context::getContext();
$ctx->shop = new Shop(1);
Shop::setContext(Shop::CONTEXT_SHOP, 1);
$ctx->language = new Language((int) Configuration::get('PS_LANG_DEFAULT'));
$ctx->employee = new Employee(1);
$idLang = (int) $ctx->language->id;
function say(string $m): void { echo $m . PHP_EOL; }

/** Busca una categoría por nombre bajo un padre (null = Inicio). */
function findCat(string $name, int $parent): int {
    global $idLang;
    $f = Category::searchByNameAndParentCategoryId($idLang, $name, $parent);
    return $f ? (int) $f['id_category'] : 0;
}
$productos = findCat('Productos', 2);
$funko = $productos ? findCat('Funko', $productos) : 0;
$universos = findCat('Universos', 2);
$tcg = $productos ? findCat('Trading Card Games', $productos) : 0;
if (!$productos || !$funko || !$universos || !$tcg) { say('ERROR: faltan categorías; ejecuta antes seed-catalog.ps1'); exit(1); }

// Enlace personalizado "Ofertas Frikis" -> productos rebajados (ordenados por precio desc., como la web real)
require_once _PS_MODULE_DIR_ . 'ps_mainmenu/ps_menutoplinks.class.php';
$label = 'Ofertas Frikis';
$linkId = 0;
foreach (Ps_MenuTopLinks::gets($idLang, null, 1) as $l) {
    if ($l['label'] === $label) { $linkId = (int) $l['id_linksmenutop']; }
}
if (!$linkId) {
    $labels = []; $links = [];
    foreach (Language::getLanguages(false) as $lang) {
        $labels[(int) $lang['id_lang']] = $label;
        $links[(int) $lang['id_lang']] = $ctx->link->getPageLink('prices-drop', true, (int) $lang['id_lang']) . '?order=product.price.desc';
    }
    Ps_MenuTopLinks::add($links, $labels, 0, 1);
    foreach (Ps_MenuTopLinks::gets($idLang, null, 1) as $l) {
        if ($l['label'] === $label) { $linkId = (int) $l['id_linksmenutop']; }
    }
}

$items = "CAT{$productos},CAT{$funko},CAT{$universos},CAT{$tcg},LNK{$linkId}";
Configuration::updateValue('MOD_BLOCKTOPMENU_ITEMS', $items);
// La caché del menú (var/cache/<env>/ps_mainmenu) se vacía con bin/console cache:clear.
say("Menú configurado: $items");
