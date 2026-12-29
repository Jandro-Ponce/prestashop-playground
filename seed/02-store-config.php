<?php
/**
 * Configuración de la tienda local que normalmente se haría desde el Back Office,
 * en forma de script para que sea reproducible. Idempotente.
 *
 * Se ejecuta con: .\scripts\apply-store-config.ps1
 * Cada bloque indica DÓNDE se haría a mano en el Back Office.
 */
define('SEED_DIR', __DIR__);
require '/var/www/html/config/config.inc.php';

$ctx = Context::getContext();
$ctx->shop = new Shop(1);
Shop::setContext(Shop::CONTEXT_SHOP, 1);
$ctx->language = new Language((int) Configuration::get('PS_LANG_DEFAULT'));
$ctx->employee = new Employee(1);
function say(string $m): void { echo $m . PHP_EOL; }

/* ---- Fase 2: cabecera ---- */

// BO: Configuración de la tienda > Contacto > Datos de la tienda (teléfono). TELÉFONO FICTICIO.
// Con teléfono, ps_contactinfo muestra "Llámenos: <teléfono>" en la barra superior (como garhis.es).
Configuration::updateValue('PS_SHOP_PHONE', '+34 900 000 000');
Configuration::updateValue('PS_SHOP_NAME', 'Garhis (demo local)');
say('Teléfono y nombre de tienda configurados');

// BO: Diseño > Posiciones. garhis.es no muestra selector de idioma ni de moneda en la barra superior.
foreach (['ps_languageselector', 'ps_currencyselector'] as $name) {
    $m = Module::getInstanceByName($name);
    if ($m && Hook::isModuleRegisteredOnHook($m, 'displayNav2', 1)) {
        $m->unregisterHook('displayNav2');
        say("$name retirado de displayNav2");
    }
}

// BO: Diseño > Tema y logotipo > Logotipo de la cabecera.
// Logo ORIGINAL de Garhis si existe (seed/assets/garhis-logo-original.jpg: solo uso local, no versionado);
// si no existe, o con GARHIS_BRAND=demo, logo placeholder propio. Los originales nunca se sobrescriben.
$useOriginal = getenv('GARHIS_BRAND') !== 'demo' && is_file(SEED_DIR . '/assets/garhis-logo-original.jpg');
$logoFile = $useOriginal ? 'garhis-logo-original.jpg' : 'garhis-demo-logo.png';
$logoSrc = SEED_DIR . '/assets/' . $logoFile;
if (is_file($logoSrc)) {
    copy($logoSrc, _PS_IMG_DIR_ . $logoFile);
    Configuration::updateValue('PS_LOGO', $logoFile);
    Configuration::updateValue('PS_LOGO_MAIL', $logoFile);
    Configuration::updateValue('PS_LOGO_INVOICE', $logoFile);
    say('Logo establecido: ' . $logoFile . ($useOriginal ? ' (original)' : ' (placeholder)'));
}
Tools::clearSmartyCache();
Media::clearCache();
say('OK');
