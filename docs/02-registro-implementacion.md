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
