<?php
/**
 * Carga el catálogo de demostración desde los CSV de esta carpeta.
 *
 *   - Idempotente: productos identificados por `reference`, categorías por nombre+padre,
 *     atributos por nombre. Repetirlo NO crea duplicados (actualiza precio/nombre/categorías).
 *   - Combinaciones, imágenes: solo se crean si el producto todavía no las tiene.
 *   - Usa la API de PrestaShop (clases Product, Category...), no SQL directo,
 *     salvo para fijar date_add (la API lo sobrescribe en add()).
 *   - Primero retira el catálogo de demo original de PrestaShop (referencias demo_*).
 *
 * Se ejecuta con: .\scripts\seed-catalog.ps1   (copia seed/ al contenedor y lo lanza)
 */
define('SEED_DIR', __DIR__);
require '/var/www/html/config/config.inc.php';

$ctx = Context::getContext();
$ctx->shop = new Shop(1);
Shop::setContext(Shop::CONTEXT_SHOP, 1);
$ctx->language = new Language((int) Configuration::get('PS_LANG_DEFAULT'));
$ctx->currency = new Currency((int) Configuration::get('PS_CURRENCY_DEFAULT'));
$ctx->employee = new Employee(1);

const VAT = 1.21;          // IVA 21 %
const HOME = 2;

$langs = array_map(fn($l) => (int) $l['id_lang'], Language::getLanguages(false));
function L(string $text): array { global $langs; return array_fill_keys($langs, $text); }
function say(string $m): void { echo $m . PHP_EOL; }

function readCsv(string $file): array {
    $h = fopen(SEED_DIR . '/' . $file, 'r');
    $head = fgetcsv($h, 0, ';');
    $head[0] = preg_replace('/^\xEF\xBB\xBF/', '', $head[0]);
    $rows = [];
    while (($r = fgetcsv($h, 0, ';')) !== false) {
        if ($r === [null] || count($r) < count($head)) { continue; }
        $rows[] = array_combine($head, array_slice($r, 0, count($head)));
    }
    fclose($h);
    return $rows;
}

$stats = ['purged_products' => 0, 'purged_categories' => 0, 'cat_new' => 0, 'prod_new' => 0,
          'prod_upd' => 0, 'combos' => 0, 'images' => 0, 'discounts' => 0];

/* ---------- 0. Impuestos de España ----------
 * La instalación automática no crea impuestos: sin esto los precios salen SIN IVA.
 * Se carga solo la sección "taxes" del paquete oficial localization/es.xml (idempotente). */
function taxGroupId(string $name): int {
    return (int) Db::getInstance()->getValue("SELECT id_tax_rules_group FROM " . _DB_PREFIX_ . "tax_rules_group WHERE name='" . pSQL($name) . "'");
}
const TAX_GROUP_NAME = 'ES Standard rate (21%)';
if (!taxGroupId(TAX_GROUP_NAME)) {
    $pack = new LocalizationPack();
    $ok = $pack->loadLocalisationPack(file_get_contents(_PS_ROOT_DIR_ . '/localization/es.xml'), ['taxes'], false, 'ES');
    say('Impuestos ES cargados: ' . ($ok ? 'sí' : 'NO ' . implode('; ', $pack->getErrors())));
}
$taxGroup = taxGroupId(TAX_GROUP_NAME);
if (!$taxGroup) { say('ERROR: no existe el grupo de IVA ' . TAX_GROUP_NAME); exit(1); }

/* ---------- 1. Retirar el catálogo de demo original ---------- */
$demoIds = Db::getInstance()->executeS("SELECT id_product FROM " . _DB_PREFIX_ . "product WHERE reference LIKE 'demo\\_%'");
foreach ($demoIds ?: [] as $row) {
    (new Product((int) $row['id_product']))->delete();
    $stats['purged_products']++;
}
$demoCats = ['Clothes', 'Accesorios', 'Art', 'Ropa', 'Accessories'];   // hijas directas de Inicio en la demo
foreach ($demoCats as $name) {
    $f = Category::searchByNameAndParentCategoryId((int) $langs[0], $name, HOME);
    if ($f && (int) $f['id_category'] > HOME) {
        (new Category((int) $f['id_category']))->delete();
        $stats['purged_categories']++;
    }
}

/* ---------- 2. Categorías ---------- */
$cat = [];  // key => id_category
foreach (readCsv('categories.csv') as $row) {
    $parentId = $row['parent'] !== '' ? $cat[$row['parent']] : HOME;
    $found = Category::searchByNameAndParentCategoryId($langs[0], $row['name'], $parentId);
    if ($found && !empty($found['id_category'])) {
        $cat[$row['key']] = (int) $found['id_category'];
        continue;
    }
    $c = new Category();
    $c->name = L($row['name']);
    $c->link_rewrite = L(Tools::str2url($row['name']));
    $c->description = L('<p>Categoría de demostración.</p>');
    $c->id_parent = $parentId;
    $c->active = 1;
    $c->add();
    $cat[$row['key']] = (int) $c->id;
    $stats['cat_new']++;
}
Category::regenerateEntireNtree();

/* ---------- 3. Atributos ---------- */
function attrGroup(string $name): int {
    global $langs;
    foreach (AttributeGroup::getAttributesGroups($langs[0]) as $g) {
        if (mb_strtolower($g['name']) === mb_strtolower($name) && $g['group_type'] === 'select') { return (int) $g['id_attribute_group']; }
    }
    $g = new AttributeGroup();
    $g->name = L($name); $g->public_name = L($name);
    $g->group_type = 'select'; $g->is_color_group = 0; $g->position = AttributeGroup::getHigherPosition() + 1;
    $g->add();
    return (int) $g->id;
}
function attrValue(int $groupId, string $value): int {
    global $langs;
    foreach (AttributeGroup::getAttributes($langs[0], $groupId) as $a) {
        if (mb_strtolower($a['name']) === mb_strtolower($value)) { return (int) $a['id_attribute']; }
    }
    $a = new ProductAttribute();
    $a->id_attribute_group = $groupId; $a->name = L($value);
    $a->add();
    return (int) $a->id;
}

/* ---------- 4. Productos ---------- */
$combosByRef = [];
foreach (readCsv('combinations.csv') as $c) { $combosByRef[$c['ref']][] = $c; }

$now = new DateTimeImmutable('now');
$i = 0;
foreach (readCsv('products.csv') as $row) {
    $i++;
    $ref = $row['ref'];
    $keys = explode('|', $row['categories']);
    $catIds = array_map(fn($k) => $cat[$k], $keys);
    $net = round((float) $row['price'] / VAT, 6);

    $id = (int) Product::getIdByReference($ref);
    $isNew = $id === 0;
    $p = $isNew ? new Product() : new Product($id);

    $p->reference = $ref;
    $p->name = L($row['name']);
    $p->link_rewrite = L(Tools::str2url($row['name']));
    $p->description_short = L('<p>' . htmlspecialchars($row['name']) . '. Producto ficticio de demostración.</p>');
    $p->description = L('<p>' . htmlspecialchars($row['name']) . '.</p><p>Esta ficha forma parte del catálogo de demostración del entorno local. '
        . 'Los datos, precios e imágenes son ficticios y no corresponden a ningún producto real.</p>');
    $p->price = $net;
    $p->id_tax_rules_group = $taxGroup;
    $p->id_category_default = $catIds[0];
    $p->active = 1;
    $p->redirect_type = '404';
    $p->visibility = 'both';
    $p->available_for_order = 1;
    $p->show_price = 1;
    $p->condition = 'new';
    $p->minimal_quantity = 1;
    $p->weight = 0.1;
    if (str_starts_with($row['note'], 'preorder:')) {
        $p->available_date = substr($row['note'], 9);
        $p->available_later = L('Preventa: disponible el ' . date('d/m/Y', strtotime($p->available_date)));
    }
    $isNew ? $p->add() : $p->update();
    $id = (int) $p->id;
    $p->updateCategories($catIds);
    $isNew ? $stats['prod_new']++ : $stats['prod_upd']++;

    // Fecha de alta determinista (mezcla de "Nuevo" <=20 días y antiguos) -> el orden por defecto es reproducible.
    $daysOld = (($i * 17) % 53) + 1;
    $date = $now->modify("-{$daysOld} days")->setTime(10, 0)->modify("+{$i} minutes")->format('Y-m-d H:i:s');
    Db::getInstance()->update('product', ['date_add' => pSQL($date)], 'id_product=' . $id);
    Db::getInstance()->update('product_shop', ['date_add' => pSQL($date)], 'id_product=' . $id);

    // Combinaciones (solo si no existen)
    if (isset($combosByRef[$ref])) {
        if (!$p->hasAttributes()) {
            $first = true; $n = 0;
            foreach ($combosByRef[$ref] as $c) {
                $attrIds = [];
                foreach (explode('|', $c['attributes']) as $pair) {
                    [$g, $v] = explode('=', $pair, 2);
                    $attrIds[] = attrValue(attrGroup($g), $v);
                }
                $impactNet = round((float) $c['impact'] / VAT, 6);
                $n++;
                $idPa = $p->addAttribute($impactNet, 0, 0, 0, [], $ref . '-' . $n, '', $first, null, null, 1);
                (new Combination((int) $idPa))->setAttributes($attrIds);
                StockAvailable::setQuantity($id, (int) $idPa, (int) $c['qty']);
                $first = false;
                $stats['combos']++;
            }
        }
    } else {
        StockAvailable::setQuantity($id, 0, (int) $row['qty']);
    }
    // Preventa: permitir pedidos aunque no haya stock
    StockAvailable::setProductOutOfStock($id, str_starts_with($row['note'], 'preorder:') ? 1 : 0);

    // Descuento por porcentaje (se recrea siempre -> sin duplicados)
    SpecificPrice::deleteByProductId($id);
    if ((float) $row['discount'] > 0) {
        $sp = new SpecificPrice();
        $sp->id_product = $id; $sp->id_product_attribute = 0;
        $sp->id_shop = 0; $sp->id_shop_group = 0; $sp->id_currency = 0; $sp->id_country = 0;
        $sp->id_group = 0; $sp->id_customer = 0; $sp->id_cart = 0;
        $sp->price = -1; $sp->from_quantity = 1;
        $sp->reduction = (float) $row['discount'] / 100; $sp->reduction_type = 'percentage'; $sp->reduction_tax = 1;
        $sp->from = '0000-00-00 00:00:00'; $sp->to = '0000-00-00 00:00:00';
        $sp->add();
        $stats['discounts']++;
    }

    // Imagen (solo si no tiene)
    $img = SEED_DIR . '/images/' . $ref . '.jpg';
    if (!Image::getCover($id) && is_file($img)) {
        $image = new Image();
        $image->id_product = $id;
        $image->position = Image::getHighestPosition($id) + 1;
        $image->cover = true;
        $image->legend = L($row['name']);
        $image->add();
        $image->associateTo([1]);
        $dest = $image->getPathForCreation();
        ImageManager::resize($img, $dest . '.jpg');
        foreach (ImageType::getImagesTypes('products') as $t) {
            ImageManager::resize($img, $dest . '-' . stripslashes($t['name']) . '.jpg', (int) $t['width'], (int) $t['height']);
        }
        $stats['images']++;
    }
    Product::updateDefaultAttribute($id);
}

/* ---------- 5. Índice de búsqueda ---------- */
Search::indexation(true);

say(json_encode($stats, JSON_UNESCAPED_UNICODE));
say('Productos en BD: ' . (int) Db::getInstance()->getValue('SELECT COUNT(*) FROM ' . _DB_PREFIX_ . 'product'));
