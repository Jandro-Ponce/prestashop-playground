# Registro de implementación del ANTES (`garhis-base`)

Cada fase termina en un commit. Etiquetas: **[C]** confirmado · **[S]** suposición · **[?]** desconocido.
Plan de referencia: [01-analisis-y-plan-garhis-actual.md](01-analisis-y-plan-garhis-actual.md).

## Fase 0 — Línea base y catálogo de demostración

### Decisiones y hallazgos
- **Orden por defecto: NO es "ventas".** [C] En `/113-trading-card-games` sin `?order=` los 21 IDs de producto son estrictamente descendentes (9702, 9701, 9686…) y el desplegable muestra "Elige" (ninguna opción activa). [S] Equivale a *fecha de alta descendente* (novedades primero). Una sola página como evidencia; se intentó contrastar con `?order=…` pero el servidor respondió **429** y no se insistió. → `PS_PRODUCTS_ORDER_BY=2` (fecha de alta), `PS_PRODUCTS_ORDER_WAY=1` (descendente). Nuestro desplegable también muestra "Elegir" sin opción activa, igual que el real.
- **21 productos/página.** [C] "Mostrando 1-21 de 341 artículos".
- **La instalación no traía impuestos.** Tablas de impuestos vacías: los precios salían sin IVA y los productos apuntaban a un grupo inexistente. Se carga la sección `taxes` del paquete oficial `localization/es.xml` (IVA 21/10/4 %) con la API `LocalizationPack`. Los productos usan "ES Standard rate (21%)". Precio de ejemplo: 139,95 € "Impuestos incluidos".
- **Jerarquía real del menú** (corrige una lectura imprecisa del análisis): [C] 5 entradas de nivel 0 — *Productos* (agrupa 9 categorías: Funko, Figuras, Merchandising, Trading Card Games, Moda Friki, Leer también mola, Juegos de mesa, Juguetes, Desafía tu paladar), *Funko* (22 hijos), *Universos* (9), *Trading Card Games* (9) y *Ofertas Frikis* (enlace a productos rebajados). 164 enlaces, profundidad máxima 3. En el árbol de categorías real, TCG cuelga de *Productos*.

### Catálogo (44 productos, 25 categorías, 30 combinaciones)
Datos en `seed/*.csv`, cargados por `seed/seed-catalog.php` con la API de PrestaShop. Todo ficticio: nombres de set, referencias, precios y descripciones. Nombres de juegos solo en categorías (nombres públicos de categoría). Imágenes: placeholders generados (`scripts/New-DemoImages.ps1`), sin material de garhis.es.

| Cubre | Ejemplos |
|---|---|
| Paginación (21/pág.) | TCG = 36 productos → 21 + 15 |
| Descuentos (5) | -10 %, -15 %, -20 % |
| "Nuevo" | `date_add` determinista: ~13 de 36 en las últimas 3 semanas |
| Stock: agotado / pocos / normal | p. ej. `MTG-BN-002` (0), `OPC-STR-02` (3) |
| Variantes (idioma, color, medidas, fecha×hora) | `PKM-BST-01` (ES/EN/JP), `TRN-001` (torneo, 4 combinaciones) |
| Preventa | `PKM-COL-01` (disponible 20/02/2027) |
| Nombres largos (truncado) | `MTG-CD-001`, `JM-EST-02` |

Reproducible: `.\scripts\seed-catalog.ps1` (copia de seguridad previa → imágenes → importador). **Idempotente**: se ejecutó dos veces y los recuentos no variaron (44 productos, 30 combinaciones, 44 imágenes, 0 referencias duplicadas). El importador retira antes el catálogo de demo original de PrestaShop (referencias `demo_*` y 3 categorías de demo).

### Ficheros
`seed/00-config.sql`, `seed/categories.csv`, `seed/products.csv`, `seed/combinations.csv`, `seed/seed-catalog.php`, `scripts/_common.ps1`, `scripts/apply-config.ps1`, `scripts/db-backup.ps1`, `scripts/db-restore.ps1`, `scripts/seed-catalog.ps1`, `scripts/New-DemoImages.ps1`, `scripts/screenshot.ps1`; `.gitignore` (ignora `seed/images/` y `backups/`; permite `seed/*.sql`).

### Configuración en PrestaShop (BD local)
Productos por página 21 · orden por fecha de alta desc. · plantillas Smarty en modo desarrollo · impuestos de España. Tema activo: `garhis-base` (lo activaste tú).

### Verificación realizada
Listado TCG (21+15, 3.ª página vacía), búsqueda ("booster" 5, "pokemon" 8, "funda" 2, "commander" 3), ficha con selector de idioma, **añadir al carrito** (success, contador en cabecera), carrito, login, contacto y mi cuenta responden 200.

### Cómo comprobarlo visualmente
http://localhost:8080/es/21-trading-card-games (paginación, "Nuevo", "-20 %") · http://localhost:8080/es/play-booster-sobres-/20-play-booster-caja-36-sobres-eclipse-de-valdoria.html (variantes).

### Limitaciones
El orden por defecto es una inferencia de una sola página. El menú está vacío hasta la fase 3.

## Fase 1 — Tokens y tipografía

### Decisiones y hallazgos
- **Noto Sans autoalojada** con los archivos oficiales: paquete npm `@fontsource/noto-sans` 6.0.1 (redistribuye los archivos de Google Fonts / Noto Project) y su licencia **OFL-1.1** (`assets/fonts/noto-sans/OFL.txt`). [C] Garhis declara 4 variantes (400, 700, 400 cursiva, 700 cursiva); se replican exactamente, solo subconjuntos `latin` y `latin-ext` con sus `unicode-range` oficiales (8 archivos, 273 KB). Sin variante 600/500: igual que Garhis, el navegador las resuelve a 400/700.
- **Nuestro Classic 8.2.9 no es el Classic de Garhis**: fuente Manrope y primario `#24b9d7`, frente a Noto Sans y `#2fb5d2`. Por eso no se heredan "gratis". [C] (CSS de ambos)
- **Color primario generado, no escrito a mano.** Classic 8.2 tiene `#24b9d7` fijo en 60 sitios. `scripts/Build-PrimaryColor.ps1` lee `classic/theme.css` (solo lectura) y emite las mismas reglas con las declaraciones de color sustituidas por variables (65 reglas, respeta `@media`). Sustituye los 60 usos y los tonos de hover/active (`#1d93ab→#2592a9`, `#198195→#1e788c`). [S] Los valores de hover/active de Garhis se toman de su `.btn-primary:hover/:active`.
- **Tokens de marca** en `:root` (`base.css`): `--garhis-night #00182A`, `--garhis-blue #1363A1`, `--garhis-orange #F2994A`, primarios, neutros y fuente.
- **Gotcha de PrestaShop**: el `theme.yml` se cachea ya parseado en `config/themes/<tema>/shop1.json`. Tras editar `theme.yml` hay que borrar ese JSON (y vaciar caché) o el cambio no se aplica.
- Los CSS se registran en `theme.yml` (`assets.css.all`, prioridades 900/910/920) y `custom.css` se sigue cargando solo, al final.

### Ficheros
`themes/garhis-base/config/theme.yml` (registro de CSS) · `assets/css/fonts.css`, `base.css`, `primary-color.css` (generado) · `assets/fonts/noto-sans/*.woff2` + `OFL.txt` · `scripts/Build-PrimaryColor.ps1`.

### Configuración en PrestaShop
Ninguna nueva. (Se borró `config/themes/garhis-base/shop1.json`, caché del tema.)

### Cómo comprobarlo
Abrir http://localhost:8080/es/21-trading-card-games : la tipografía es Noto Sans (más "abierta" que Manrope) y los enlaces/etiquetas "NUEVO"/subcategorías usan el cian `#2fb5d2`. En DevTools → Computed, `font-family` del `body` empieza por "Noto Sans" y en la pestaña Network aparecen `noto-sans-latin-*.woff2` con 200. Classic (cambiando el tema en el BO) conserva Manrope.

### Limitaciones
- Los detalles de Classic 1.7/8.0 distintos de fuente y color (espaciados, bordes, tamaños de título) aún no se igualan; se tratan en cada fase por componente.
- Sin capturas de la web real para comparar tonos: los colores salen del CSS, no de una medición visual.

## Fase 2 — Cabecera

### Decisiones y hallazgos
- **Las personalizaciones de cabecera de Garhis son pocas y concretas** [C]: se extrajeron del CSS público con un parser de llaves que conserva el `@media` de cada regla (importa: p. ej. la barra azul solo existe a partir de 767 px; entre 575 y 766 px la barra es blanca con icono de menú). `header.css` reproduce esos valores y esos tramos; el resto es la cabecera de Classic (misma estructura HTML).
- **Lo que se resolvió por configuración (Back Office), no por código**: teléfono de la tienda → `ps_contactinfo` ya imprime "Llámenos: teléfono" (confirmado leyendo `nav.tpl`); retirar los selectores de idioma y moneda de `displayNav2` (garhis.es no los muestra); logotipo. Se aplican con `seed/02-store-config.php` para que sea reproducible, y cada bloque indica en qué pantalla del BO se haría a mano.
- **Lo que sí exigió código (override de plantilla de módulo)**: "Registrarse" enlazando a `mi-cuenta` (Classic: "Iniciar sesión" → `authentication?back=`) y el contador del carrito sin paréntesis. El texto no se puede cambiar con CSS. Overrides mínimos: copia exacta de la plantilla de Classic + 2 líneas comentadas con `GARHIS-BASE`.
- **Datos ficticios**: teléfono `+34 900 000 000`, nombre de tienda "Garhis (demo local)", y un **logotipo placeholder propio** (texto "GARHIS" + "tienda de demostración local", generado con `scripts/New-DemoLogo.ps1`). No se usa el logo real.
- [S] El hover de los enlaces de la barra (`#2fb5d2`) y la posición del buscador "en segunda línea" dependen de que haya menú (fase 3); se revisará entonces. El buscador va a ancho completo en tablet horizontal como en la web real, pero sin menú no se puede juzgar aún su aspecto.
- **Solape de 1 px** entre los tramos 575–766 y 766–991 de la web real (ambos incluyen 766): aquí el segundo empieza en 767.

### Ficheros
`themes/garhis-base/assets/css/header.css` · `config/theme.yml` (registra header.css) · `modules/ps_customersignin/ps_customersignin.tpl` · `modules/ps_shoppingcart/ps_shoppingcart.tpl` · `seed/02-store-config.php` · `seed/assets/garhis-demo-logo.png` · `scripts/apply-store-config.ps1`, `New-DemoLogo.ps1`, `refresh-theme.ps1` · `scripts/_common.ps1` (`Copy-SeedToContainer`) · `scripts/screenshot.ps1` (móvil a 500 px: ancho mínimo de Edge headless).

### Configuración en PrestaShop
`PS_SHOP_PHONE`, `PS_SHOP_NAME`, logos (`PS_LOGO`, `_MAIL`, `_INVOICE`), `ps_languageselector` y `ps_currencyselector` desligados del hook `displayNav2` (reversible en Diseño → Posiciones). Copia previa: `backups/pre-config-*.sql` (local, no versionada).

### Verificación
"Llámenos" con enlace `tel:`; "Registrarse" → `/es/mi-cuenta`; sin selector de idioma/moneda; añadir al carrito por AJAX actualiza el contador (0 → 1) y la plantilla de refresco del módulo devuelve el contador sin paréntesis; login, mi cuenta, carrito y contacto → 200. Capturas locales a 1440, 900 y 500 px revisadas.

### Cómo comprobarlo visualmente
http://localhost:8080/es/ en escritorio: barra azul con "Llámenos: +34 900 000 000", "Registrarse" y "Carrito" con el número en un círculo blanco; logo y buscador debajo con la lupa a la izquierda. Estrecha la ventana por debajo de 767 px: la barra pasa a blanca con icono de menú azul; por debajo de 575 px la cabecera es la compacta de móvil.

### Limitaciones
Sin capturas reales no he podido comparar proporciones de logo ni tipografía de la barra; solo se aplicaron valores del CSS. El menú (fase 3) aún no existe, así que el espacio central de la cabecera está vacío.

## Fase 3 — Menú principal

### Decisiones y hallazgos
- **El menú real es un override de `ps_mainmenu` con clases BEM** `menu-personalizado__*` [C]. Se replica en `modules/ps_mainmenu/ps_mainmenu.tpl` (copia de Classic + cambios mínimos de clase, marcados `GARHIS-BASE`).
- **Rareza replicada a propósito [C]**: la clase BEM se aplica solo en los niveles 0 (`menu-principal`), 1 (`submenu-1`) y 3 (`submenu-2`); el nivel 2 conserva las clases de Classic. Se extrajo contando `<a>/<ul>/<li>` por `data-depth` en el HTML real y se comprobó que nuestro HTML produce las mismas proporciones (5 enlaces de nivel 0, 4 paneles `desplegado`, BEM en 0/1/3, ninguno en 2).
- **No replicado**: los atributos `id` y `data-depth` duplicados que emite la plantilla real (HTML inválido; los navegadores ignoran el segundo y no hay efecto visual).
- **Estructura de entradas (BO, no código)**: Productos, Funko, Universos y Trading Card Games como categorías, y **Ofertas Frikis** como enlace personalizado a `productos-rebajados?order=product.price.desc`. Se aplica con `seed/03-menu.php` (clase `Ps_MenuTopLinks` del módulo, no `MenuTopLinks`: se renombró). En el BO: Diseño → Menú principal.
- **Los CSS reales del menú son 8 reglas** (todas ≥575 px, con `!important` necesarios porque Classic usa `#header .header-top a[data-depth="0"]`, más específico) + 1 regla móvil. El resto de diferencias con Classic 8.2.9 en el CSS del menú (popover, tether…) son del Classic *antiguo*, no personalizaciones de Garhis; no se tocan.
- El CSS real contiene un error de codificación (`content:"â¡"`); aquí se escribe la flecha correcta (`\27A1`, ➡). Visual: la flecha tras los elementos de nivel 1 es la intención original.
- Nuestro árbol tiene menos categorías que el real (25 frente a ~160), así que los paneles son más pequeños. La profundidad (4 niveles: Productos → Trading Card Games → Magic → Play Booster) sí reproduce el patrón 0/1/2/3.

### Ficheros
`themes/garhis-base/modules/ps_mainmenu/ps_mainmenu.tpl` · `assets/css/menu.css` · `config/theme.yml` (registra menu.css) · `seed/03-menu.php` · `scripts/apply-store-config.ps1` (ahora ejecuta en orden todos los `seed/0N-*.php`).

### Configuración en PrestaShop
`MOD_BLOCKTOPMENU_ITEMS = CAT<Productos>,CAT<Funko>,CAT<Universos>,CAT<TCG>,LNK<Ofertas Frikis>` + 1 enlace personalizado (`ps_linksmenutop`). La caché del menú (`var/cache/<env>/ps_mainmenu`) se vacía con `cache:clear`.

### Cómo comprobarlo
http://localhost:8080/es/ → bajo el logo: PRODUCTOS · FUNKO · UNIVERSOS · TRADING CARD GAMES · OFERTAS FRIKIS en azul noche. Pasa el ratón por *Productos* o *Trading Card Games*: aparece el panel con cursiva y la flecha azul en el nivel 1. En DevTools → Elements, las clases `menu-personalizado__*` aparecen en los `<ul>/<li>/<a>` de niveles 0, 1 y 3.

### Limitaciones
- **No he podido capturar el estado hover** (el panel desplegable) con Edge headless; está verificado por HTML y por las reglas CSS, no visualmente. Pendiente de comprobación a ojo.
- **Posición del buscador**: a 1440 px nuestro buscador queda en la misma fila que el menú; las notas previas lo describen "en segunda línea" en la web real. A 900 px sí baja de línea. Sin captura de escritorio real no puedo decidir cuál es fiel [?].
- Menú móvil (icono hamburguesa y acordeón) no revisado visualmente.

## Fase 4 — Portada (home)

### Decisiones y hallazgos
- **Estructura real de la home [C]** (HTML público): imagen hero (`<p><img class="img-fluid">`, 1376×768, subida por CMS) + `<section>` con `<h1>` y párrafo con **estilos en línea** + sección "Últimas llegadas en productos de merchandising." (subtítulo `.section-subtitle`, 8 productos) + sección "Productos populares en figuras de colección." (8 productos). Sin slider, banner, ofertas ni más vendidos.
- Todo ello se resuelve con **módulos nativos**: `ps_customtext` (hero + h1), `ps_newproducts` y `ps_featuredproducts`. Solo hay código en las plantillas de las dos secciones (override en el tema para título + subtítulo; Classic no tiene subtítulo).
- **Hero ficticio**: `scripts/New-DemoHero.ps1` genera `seed/assets/garhis-demo-hero.png` (placeholder con la paleta de marca; no se usa la imagen real de Garhis). El `seed` la copia a `img/cms/`.
- **Texto**: el h1 es el real [C]; el párrafo y el subtítulo de "populares" son textos propios de demo [S] (el subtítulo de "Últimas llegadas" sí es el real).
- `ps_featuredproducts` toma productos de la categoría Inicio, que tras sustituir el catálogo demo quedó vacía → el seed asocia 8 productos a Inicio (equivale a "Catálogo → Productos → Asociar a Inicio").
- Las tarjetas siguen siendo las de Classic: su markup `.producto*` llega en la Fase 5.

### Ficheros
`seed/04-home.php` · `scripts/New-DemoHero.ps1` · `seed/assets/garhis-demo-hero.png` · `themes/garhis-base/modules/ps_newproducts/views/templates/hook/ps_newproducts.tpl` · `…/ps_featuredproducts/views/templates/hook/ps_featuredproducts.tpl` · `assets/css/home.css` · `config/theme.yml` (registra home.css).

### Configuración en PrestaShop
Hook `displayHome`: `ps_customtext`(1) → `ps_newproducts`(2) → `ps_featuredproducts`(3); retirados `ps_imageslider`, `ps_banner`, `ps_specials`, `ps_bestsellers` (Diseño → Posiciones). `NEW_PRODUCTS_NBR=8`, `HOME_FEATURED_NBR=8`, `HOME_FEATURED_CAT=2`. Texto de portada en `ps_info_lang` (BO: módulo Bloque de texto personalizado).

### Cómo comprobarlo
http://localhost:8080/es/ → imagen hero, recuadro con el h1, y dos secciones con título en mayúsculas centrado, subtítulo y 8 tarjetas cada una (en la segunda aparecen descuentos −20 % / −10 %). Verificado por HTTP (200, sin carrusel, 2 secciones, 16 miniaturas) y captura a 1440 px.

### Limitaciones
- Anchos y espaciados de la home real sin captura: usé los de Classic ([?] hasta la auditoría de la Fase 9).
- El pie "Todas las novedades" / "Todos los productos" se mantiene como en Classic; no confirmado en la web real (el HTML real contiene 2 `all-product-link`, sin verificar su posición).
- El seed solo se ha probado reejecutando 04 de forma aislada; es idempotente (no duplica hooks ni asociaciones).

## Fase 4b — Recursos originales (logo y hero) y ajustes de la portada

### Decisiones
- El usuario aportó el **logo original** (`seed/assets/garhis-logo-original.jpg`, 225×225) y el **hero original** (`garhis-hero-original.jpg`, 1376×768). Son **solo para uso local**: `.gitignore` excluye `seed/assets/*-original.*`, así que no entran en el repositorio.
- `seed/02-store-config.php` (logo → `PS_LOGO`, `PS_LOGO_MAIL`, `PS_LOGO_INVOICE`) y `seed/04-home.php` (hero → `img/cms/`) usan el original **si existe**; si no, o con `-Brand demo`, el placeholder. Los scripts `New-Demo*.ps1` solo escriben `garhis-demo-*`, nunca los originales. Las dimensiones `width/height` del `<img>` del hero se leen del fichero (`getimagesize`).
  - Volver al placeholder: `.\scripts\apply-store-config.ps1 -SkipBackup -Brand demo`.
- Logo cuadrado: se añadió `width:auto;height:auto` a las reglas del logo en `header.css` (los atributos `width/height` del `<img>` lo deformaban al limitar solo `max-height`).
- **Captura de escritorio de la web real (aportada por el usuario) — hallazgos [C]**: el buscador va en la **misma fila que el menú** (queda resuelto lo pendiente de la Fase 3); la portada sobre fondo blanco, sin "tarjeta" alrededor; hero y recuadro h1 al ancho completo del contenedor; título de sección en negrita y subtítulo a la izquierda en gris; etiqueta "NUEVO" en **verde** y botón de añadir a la cesta en **barra turquesa** al pie de la tarjeta (se aplicará en la Fase 5); **banda de PayPal** bajo la cabecera (módulo de terceros: no se replica; se valorará con un banner nativo `ps_banner` propio).
- Las capturas locales usan ahora un perfil de Edge nuevo cada vez (`screenshot.ps1`): el perfil persistente cacheaba el CSS y ocultaba los cambios.

### Cómo comprobarlo
http://localhost:8080/es/ — logo cuadrado nítido, hero a ancho completo sin marco gris, en escritorio y a 500 px.

## Fase 5 — Tarjeta de producto

### Decisiones y hallazgos
- **Marcado de garhis.es [C]**: `.producto > article.producto_container.js-product-miniature` con `.producto_imagen`, `.producto_descripcion` (vista rápida en hover, **formulario "Añadir a la cesta" dentro de la tarjeta**, título, precio), `.producto_favorito` y `ul.product-flags`. Lista: `.productos > .productos_container`. Se replica en dos overrides del tema: `templates/catalog/_partials/miniatures/product.tpl` y `templates/catalog/_partials/productlist.tpl` (este último es el que usan portada, categorías, búsqueda y relacionados, así que una sola plantilla cubre todos los listados).
- **Funcionalidad nativa conservada**: el botón usa `data-button-action="add-to-cart"` dentro de un `<form>` con `token`, `id_product`, `id_product_attribute`, `qty` → el JS del núcleo lo envía por AJAX al `CartController` (sin código propio; se abre el modal del carrito). Se envía `id_product_attribute` (la combinación por defecto del listado) y la cantidad mínima. Vista rápida: `a.quick-view[data-link-action=quickview]` + `data-id-product` en el `article`. Botón deshabilitado si el producto no se puede añadir (sin stock sin pedidos, personalizable) con el gris `#E0E0E0` real. Se evitan los `id` duplicados que emite la plantilla real.
- **Lista de deseos**: el JS de `blockwishlist` añade el corazón dentro de `.thumbnail-container` de cada `.js-product-miniature`. El `div.producto_favorito` lleva también esa clase (neutralizada en CSS) para que el módulo funcione sin tocarlo.
- **Disponibilidad**: `producto_disponibilidad--pocos` (naranja) / `--agotado` (gris) con el mensaje nativo de PrestaShop ("Últimas unidades en stock"); el real dice "Quedan N en stock" [C], texto que depende de la configuración de stock/traducción [S].
- **Etiquetas [C]**: Nuevo `#27AE60`, descuento `#EB5757`, preventa `#F2994A`; fila horizontal arriba a la izquierda, 13 px.
- **Medidas [C]**: tarjeta 250×360 px (margen 5), imagen 175 px (≥575 px) / 220 px (móvil); vista rápida de 3 rem con `opacity:0` que aparece al pasar el ratón; botón de 42 px a ancho completo.
- **Desviación [S]**: en la imagen uso `object-fit: contain` a altura fija (el real usa `height:auto`, que desborda con imágenes cuadradas). Las imágenes del catálogo demo son cuadradas y muestran márgenes blancos.
- Títulos truncados a 30 caracteres como en Classic (`truncate:30`); el CSS capitaliza como Classic. El real muestra el título tal cual está en BD.

### Ficheros
`themes/garhis-base/templates/catalog/_partials/productlist.tpl` · `…/miniatures/product.tpl` · `assets/css/product-card.css` · `config/theme.yml` (registra product-card.css).

### Configuración en PrestaShop
Ninguna adicional (usa módulos nativos ya instalados: carrito, `blockwishlist`, vista rápida).

### Cómo comprobarlo
- Portada http://localhost:8080/es/ : tarjetas 250 px con etiqueta verde, corazón, barra turquesa "Añadir a la cesta" bajo la imagen, título y precio. Pasa el ratón sobre la zona entre la imagen y el botón: "Vista rápida".
- Pulsa el botón: el contador del carrito sube y se abre el modal.
- Búsqueda `?s=booster` y categorías usan la misma tarjeta.
- Verificado por HTTP: añadir desde tarjeta (producto simple y con combinación, `success=true` y `id_product_attribute` correcto), carrito 200, búsqueda (5 tarjetas), categoría (200). Captura 1440 px.

### Limitaciones
- Sin captura real de la tarjeta a tamaño completo no puedo afinar el recorte de imagen ni el hueco de 3 rem de la vista rápida [?].
- La hover de vista rápida y el modal del carrito no se han comprobado visualmente (solo HTML/CSS).
- Móvil: comprobado el CSS, no una captura de la rejilla completa (la ventana mínima de Edge headless es 500×900).

## Fase 6 — Listado de categoría

### Decisiones y hallazgos
- **Columna izquierda [C]**: el real sustituye el bloque de categorías por uno propio: `div.block-categories.categorias` con la categoría **actual** como título (`.categorias_actual`, mayúsculas, 1,5 rem) y sus hijas (`categorias_opcion_nivel-1`, nietas `…-nivel-2`) con +/− en azul `#1363A1`. Se replica en `modules/ps_categorytree/views/templates/hook/ps_categorytree.tpl` (copia de Classic + clases). Config nativa: raíz = categoría actual, profundidad 2 (`seed/05-category.php`; BO: ps_categorytree → Configurar).
- **Sin recuadro "Subcategorías"**: el HTML real no lo emite → override de `catalog/listing/category.tpl` que vacía el bloque `subcategory_list` (el resto es Classic).
- **Cabecera de categoría oculta [C]**: el CSS real tiene `.block-category{display:none}` (título y descripción están en el HTML pero no se ven). Se replica el CSS; se conserva el `<h1>` de Classic (el real usa `<p class="h1">`, peor para SEO: desviación consciente [S]).
- **CSS [C]** (`assets/css/category.css`): paginación sin sombra con flechas azules, selector de orden con borde de 0,2 rem, filtros (`#search_filters`, botón de filtros móvil con fondo `rgba(19,99,161,.1)`), `#wrapper{padding-top:1rem}`.
- **Orden por defecto**: el real muestra "Elige" y ordena por novedad (inferido), igual que aquí (`PS_PRODUCTS_ORDER_BY=2`, `WAY=1`; ver Fase 0). Las opciones del desplegable son las nativas.
- **Portada**: el enlace "Todas las novedades/productos" pasa a botón oscuro centrado (`section .all-product-link` real, adaptado a `.featured-products`).

### Ficheros
`themes/garhis-base/modules/ps_categorytree/…/ps_categorytree.tpl` · `templates/catalog/listing/category.tpl` · `assets/css/category.css` · `assets/css/home.css` · `seed/05-category.php` · `config/theme.yml`.

### Cómo comprobarlo
http://localhost:8080/es/21-trading-card-games : "TRADING CARD GAMES" y sus hijas a la izquierda (Magic con "+" azul), "Hay 36 productos", selector "Ordenar por: Elige", rejilla de 3 columnas con la tarjeta de la Fase 5. Paginación al final (21 + 15). Verificado: 21 tarjetas en la primera página, sin bloque de subcategorías, búsqueda y Funko 200.

### Limitaciones
- Facetas (ps_facetedsearch) sin configurar: el real tampoco mostraba filtros en la captura analizada.
- Desplegable de orden y paginación revisados por HTML/CSS, no con captura de su estado abierto.

## Fase 7 — Pie de página

### Decisiones y hallazgos
- **Estructura real [C]**: `.footer_before` (banda `#1363A1`: mensaje "¡SÍGUENOS EN NUESTRAS REDES SOCIALES!" + newsletter + redes) · `.footer-container` (`#00182A`; columnas de enlaces Productos / Soporte / Sobre Garhis, "Su cuenta", datos de la tienda con logo; debajo, 3 bloques de reaseguro) · `.footer_legal` (línea del copyright). Se replica con un override de `_partials/footer.tpl` y de `modules/ps_contactinfo/ps_contactinfo.tpl` (añade el logo `.footer_logo`); el resto son módulos nativos configurados.
- **Módulos nativos**: `ps_emailsubscription` + `ps_socialfollow` (displayFooterBefore), `ps_linklist` (3 bloques en displayFooter), `ps_customeraccountlinks`, `ps_contactinfo`, `blockreassurance` (displayFooterAfter).
- **Gotcha**: `blockreassurance` viene con el pie desactivado (`PSR_HOOK_FOOTER=0`): hay que ponerlo a 1 (BO: Reaseguro → Posición en el pie). Sus iconos nativos se guardan como `/modules/...` (con `//modules/...`, como los dejó la instalación, el JS no los carga y salen invisibles).
- **Contenido ficticio**: las páginas CMS se renombran como las del pie real ("Envíos y devoluciones", "Aviso legal", "Condiciones generales", "Política de Privacidad y Cookies", "Garhis tienda Friki en Valencia") y se crea "Eventos y Torneos"; **el texto de todas es de demostración** (no se copia el de garhis.es). Dirección/e-mail de la tienda ficticios (`info@garhis.local`). Enlaces de redes: los perfiles públicos que figuran en el HTML de garhis.es [C].
- **Quitado del pie**: lista de deseos (el real no la tiene) y el reaseguro de `displayFooterBefore`.
- **Aproximaciones [S]**: iconos de reaseguro del pack nativo (el real usa PNG propios) invertidos a blanco sobre el fondo oscuro; el cuadro blanco del newsletter es el de Classic (el CSS real solo muestra que el contenedor es transparente, no el estilo del cuadro [?]); icono TikTok sin sprite en Classic (círculo vacío).

### Ficheros
`templates/_partials/footer.tpl` · `modules/ps_contactinfo/ps_contactinfo.tpl` · `assets/css/footer.css` · `seed/06-footer.php` · `config/theme.yml`.

### Cómo comprobarlo
Final de http://localhost:8080/es/ : banda azul, bloque oscuro con columnas, tres reaseguros blancos y línea "© 2026 - Software Ecommerce desarrollado por PrestaShop™". En móvil (<768 px) las columnas son acordeones.

## Fase 8 — Revisión responsive

- Capturas a 500 px (mínimo de Edge headless) de portada completa y pie; 1440 px de portada, categoría y pie. Tramos del CSS real aplicados: cabecera (575/767/991), tarjeta (575) y pie (574).
- Móvil: tarjeta a una columna con imagen de 220 px, sin "vista rápida", corazón y etiquetas visibles; pie en acordeón; hero e h1 a ancho completo.
- Corrección durante la revisión: logo cuadrado deformado (Fase 4b) y CSS cacheado en el perfil de Edge de las capturas.
- **Sin verificar [?]**: menú hamburguesa desplegado, panel hover del menú, vista rápida y modal del carrito, ficha de producto y checkout en móvil (no hay captura real con la que comparar). La ficha de producto y el checkout siguen siendo los de Classic (no se rediseñan en Garhis Base).

## Fase 9 — Auditoría ANTES/DESPUÉS y cierre de Garhis Base v1

### Referencias usadas
Capturas reales aportadas por el usuario (escritorio: portada, categoría "Trading Card Games", "Productos", pie; móvil: portada). No se accedió a garhis.es.

### Comparación y ajustes aplicados
| Zona | Diferencia detectada | Acción |
|---|---|---|
| Fondo | La web real es **blanca** en todas las páginas (Classic: gris `#f6f6f6` con "tarjeta"). | `#wrapper` blanco sin sombra en todo el sitio. |
| Buscador | Caja **blanca con borde fino** y placeholder "¿Qué buscas?"; el nuestro era gris relleno. | `header.css` + override de `ps_searchbar.tpl`. |
| Cabecera | Logo pegado (~8 px) bajo la barra azul. | `margin-top:0` del logo ≥992 px. |
| Tarjeta | El botón "Añadir a la cesta" va **pegado a la imagen**; "Quedan N en stock" en naranja y negrita. | La vista rápida pasa a superponerse a la imagen (no ocupa hueco); texto propio "Quedan N en stock". |
| Columna izquierda | Título de categoría **en negrita** y hijas con **línea separadora** fina. | `category.css`. |
| Categoría "Productos" | Muestra un recuadro con descripción (en TCG no). | `.block-category` oculto salvo que la descripción lleve un `div` con estilos (seed 05 lo pone en "Productos"). PrestaShop purifica `<section>`: se usa `<div>`. |
| Portada | El párrafo del bloque es gris. | Color `#7a7a7a`. |
| Pie | Columnas en el mismo orden que el real (Productos / Soporte arriba, Sobre Garhis debajo); "Su cuenta" con enlaces de cuenta aun sin sesión; placeholder "Tu correo electrónico" y botón "Suscribir". | El orden de `ps_linklist` lo marca `link_block_shop.position` (el seed ya lo escribe); overrides de `ps_customeraccountlinks` y `ps_emailsubscription`. |

### Diferencias conocidas que se aceptan (no se replican)
- **Banda de PayPal** bajo la cabecera: módulo de terceros (decisión del usuario).
- **Facetas** ("Filtrado por": categorías, franquicia, precio): no configuradas en el laboratorio.
- **Banderas de idioma** en las tarjetas y **"My blog comments"** del pie (módulos de terceros).
- Iconos de reaseguro: los del real son PNG propios en negro (casi ilegibles sobre el fondo azul noche); aquí se usan los nativos en blanco, **más legibles** (mejora consciente).
- Imágenes de producto, textos CMS, dirección y e-mail son **ficticios**. Logo y hero son los originales aportados (solo uso local, no versionados). Las redes sociales apuntan a los perfiles públicos (decisión del usuario).
- Tipo de título de categoría (`<p class="h1">` real vs `<h1>` aquí) y tarjetas de estilo exacto de `Nuevo` con bandera de idioma no replicadas.

### Verificación funcional (HTTP, curl/PowerShell)
- Menú: 5 enlaces de nivel 0 con BEM (`menu-personalizado__*`), todos 200.
- Búsqueda: página (`s=magic` → 7 tarjetas; `booster` → 5) y autocompletado JSON (`poke` → 8).
- Ficha de producto: 200, con variantes y botón nativo; añadir desde ficha (qty 2) y desde tarjeta (simple y con combinación): `success=true`.
- Carrito: lista las líneas; `/es/pedido`, `/es/mi-cuenta`, `/es/iniciar-sesion`, `/es/contactenos`, novedades, ofertas, CMS: 200.
- Responsive: capturas a 1440 px y 500 px de portada, categoría y pie (acordeón del pie y tarjeta a una columna en móvil).
- Sin revisar visualmente (limitación de Edge headless): estado hover del menú, menú hamburguesa desplegado, modal del carrito, ficha en móvil.

### Cierre
- **Classic intacto**: 264 ficheros, hash SHA-256 idéntico a la copia de la imagen `prestashop/prestashop:8.2.9-8.1-apache`; `git diff` de `themes/classic` desde el commit inicial = vacío.
- **Recursos originales no versionados**: `git ls-files` no contiene ningún `*-original.*` (ignorados por `.gitignore`).
- **Copia de seguridad**: `backups/garhis-base-v1-<fecha>.sql` (volcado completo de la BD local) y `backups/garhis-base-v1-assets/` (logo y hero originales). Ignorados por Git: el tag **no** incluye datos de PrestaShop. Restaurar: `.\scripts\db-restore.ps1`.
- Tag Git: `garhis-base-v1`. **Garhis Modern no se ha creado**: se espera a que el usuario defina la línea de diseño.

---

# Garhis Modern — creación del tema (v0.1.0)

Objetivo: tener un tema `garhis-modern` **independiente** donde rediseñar, partiendo de Garhis Base v1 (tag `garhis-base-v1`, commit `59ac69b`). **No hay ningún cambio de diseño todavía.**

## Qué se hizo
1. Comprobado: repositorio limpio y tag `garhis-base-v1` sobre `HEAD`.
2. Copia de `themes/garhis-base/` → `themes/garhis-modern/` (40 ficheros; comprobada idéntica por hash antes de editar).
3. `config/theme.yml`: `name: garhis-modern`, `display_name: Garhis Modern`, `version: 0.1.0`, **`parent: classic`** (se mantiene Classic como padre; no es hijo de garhis-base). El `id: garhis-base` que aparece en la lista de CSS es solo el identificador del asset `base.css` (tokens), no una referencia al tema: se deja igual para no introducir cambios. Solo el comentario de `custom.css` se actualizó.
4. `docker-compose.yml`: nuevo bind mount `./themes/garhis-modern:/var/www/html/themes/garhis-modern` (editable desde VS Code); contenedor recreado (`docker compose up -d`), datos intactos (volúmenes).
5. `scripts/refresh-theme.ps1` admite `-Theme`; nuevo `scripts/switch-theme.ps1` (ver "Hallazgo").

## Comprobaciones
- **Back Office** (Diseño → Tema y logotipo, comprobado iniciando sesión con curl y leyendo la página): aparecen **Classic**, **Garhis Base** y **Garhis Modern**, cada uno con su `preview.png`.
- **Mismo aspecto**: con Garhis Modern activo se compararon 9 páginas (portada, categoría con y sin descripción, búsqueda, ficha, CMS, contacto, login, carrito) con las capturadas con Base: HTML idéntico tras normalizar ids aleatorios del menú, tokens y la ruta del tema (**0 líneas distintas**), y capturas de portada y categoría a 1440 px con **0 píxeles distintos**. El CSS servido sale de `/themes/garhis-modern/`.
- **Copias de seguridad**: `backups/pre-garhis-modern-20261229-213219.sql` (antes de empezar) y `backups/pre-switch-garhis-base-*.sql` (antes de volver a Base).
- **Instantánea de la BD** antes/después (hooks por módulo y posición, módulos activos con versión, hash de toda `ps_configuration`, nº de productos/categorías/combinaciones/precios específicos/imágenes/CMS/bloques de enlaces/stock y hash de productos, categorías y enlaces del pie).

## Hallazgo: cambiar de tema SÍ pierde la disposición de hooks
Al ejecutar `prestashop:theme:enable garhis-modern` (equivale a "Utilizar este tema" del BO) cambiaron **solo los hooks**: se reaplicaron los de Classic (volvieron `ps_imageslider`, `ps_banner`, `ps_specials`, `ps_bestsellers` en la portada, `ps_languageselector`/`ps_currencyselector` en `displayNav2`, el reaseguro en `displayFooterBefore` y la lista de deseos en el pie). Motivo: los temas hijos heredan `global_settings` de Classic y PrestaShop los aplica al activar.
- **No se vio afectado**: catálogo (44 productos, 27 categorías, 30 combinaciones, 5 descuentos, 44 imágenes, stock), CMS, bloques de enlaces del pie, módulos instalados/activos, ni un solo valor de `ps_configuration` (salvo los contadores de caché CSS/JS, que sube PrestaShop al limpiar cachés).
- **Solución**: los seeds `02`–`06` son idempotentes y reponen la disposición en ~10 s. `scripts/switch-theme.ps1 -Theme <tema>` encadena: copia de la BD → `theme:enable` → seeds → limpieza de caché. Probado de Modern a Base: la instantánea final es idéntica a la inicial y las 4 páginas comparadas son iguales a las de referencia.
- Alternativa descartada: declarar `global_settings` en el `theme.yml` de Modern. Sustituiría el bloque entero de Classic (tipos de imagen, módulos a habilitar…) y no serviría para Base, que no se debe modificar.

## Estado al terminar
Tema activo: **garhis-base**. Classic y garhis-base sin cambios (`git status` de ambas carpetas vacío; Classic sigue siendo idéntico a la imagen). Modern es una copia: cualquier edición posterior solo en `themes/garhis-modern/`.

## Limitaciones
- Cambiar de tema desde el BO (botón) sin usar el script pierde los hooks hasta repetir los seeds.
- El estado visual "hover/modal/menú móvil" sigue sin revisarse (ver Fase 9).
