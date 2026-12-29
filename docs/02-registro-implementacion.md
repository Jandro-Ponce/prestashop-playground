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
