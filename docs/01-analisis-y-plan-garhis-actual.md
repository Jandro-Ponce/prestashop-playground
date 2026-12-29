# Garhis actual (ANTES): análisis y plan de recreación

Estado: **borrador para aprobación**. No se ha implementado nada de la recreación.
Fecha del análisis: 2026-12-29. Tema destino: `garhis-base` (hijo de `classic`).

## 0. Método y límites

- Solo peticiones **GET** a páginas y CSS públicos de https://garhis.es (home, `/113-trading-card-games`, `/content/8-eventos-y-torneos` y `theme-8b0742122.css`). Sin login, sin carrito, sin escrituras.
- El análisis es del **HTML y CSS servidos**, no de capturas de pantalla: no he visto la web renderizada. Proporciones, espaciados y comportamiento responsive/JS están **sin verificar visualmente**. Pendiente: una pasada con capturas (escritorio y móvil) antes de dar la recreación por fiel.
- Los archivos descargados viven fuera del repo (scratchpad de la sesión), no se versionan.
- Etiquetas: **[C]** confirmado en el HTML/CSS público · **[S]** suposición · **[?]** desconocido.

## 1. Lo que se ha confirmado

### 1.1 Plataforma y tema
- **[C]** PrestaShop con tema `garhis-theme`. `body` con clases `layout-full-width page-index`, ids `#header #wrapper #footer`, igual que Classic.
- **[C]** Bootstrap `v4.0.0-alpha.5`, el mismo que trae nuestro Classic 8.2.9. Mismas clases (`float-xs-right`, `hidden-sm-down`, `col-xs-12`...). **Esto hace viable el enfoque hijo-de-Classic.**
- **[C]** Iconos Material Icons; tipografía **Noto Sans** (`@font-face` propio en su CSS). Cabeceras CSS combinadas/minificadas en `assets/cache/` (CCC activo).
- **[?]** Versión exacta de PrestaShop. **[S]** El tema parte de un Classic **anterior** al 8.2 (ver 1.2).

### 1.2 Diferencias entre su Classic y el nuestro (relevante)
| | Garhis | Nuestro Classic 8.2.9 |
|---|---|---|
| Fuente | Noto Sans | Manrope |
| Color primario (`.btn-primary`) | `#2fb5d2` | `#24b9d7` |
| Estructura/clases | Classic 1.7/8.0 + BS4 alpha.5 | idéntica base |

Consecuencia: hay que **fijar explícitamente** fuente y colores en `garhis-base`; no se heredan "gratis".

### 1.3 Identidad visual (del CSS propio de Garhis)
| Uso | Valor | Dónde |
|---|---|---|
| Azul noche | `#00182A` | texto de menú, títulos de producto, `h1` de ficha, footer, botones "Ver todos" |
| Azul de marca | `#1363A1` | barra superior `.header-nav`, banda `footer_before`, iconos de menú móvil, paginación |
| Naranja | `#F2994A` | disponibilidad "pocos" |
| Blanco / grises | `#fff`, `#f6f6f6`, `#7a7a7a`, `#232323` | fondos y texto Classic |
| Botón primario | `#2fb5d2` (Classic sin tocar) | "Añadir a la cesta" |

> Las notas previas proponían `#0F172A / #175E91 / #E53935`. **No coinciden** con los colores reales. Se usan los reales para el ANTES. (Los de la propuesta pueden servir para `garhis-modern`.)

### 1.4 Cabecera
- **[C]** Orden: `.header-nav` (fondo `#1363A1`: "Llámenos: +34 …" a la izquierda; "Registrarse" y "Carrito (n)" a la derecha) → `.header-top` con logo en `col-md-2` (JPG) y a su derecha `col-md-10` con menú + buscador.
- **[C]** Buscador `#search_widget` (módulo `ps_searchbar`), placeholder "¿Qué buscas?", **debajo del menú**, no destacado.
- **[C]** Menú `#_desktop_top_menu` con **clases BEM propias** `menu-personalizado__menu-principal__link`, etc. Es un **override de `ps_mainmenu`**. 5 entradas de primer nivel: Productos, Funko, Universos, Trading Card Games, Ofertas Frikis; submenús desplegables de hasta 3 niveles (~160 categorías en el HTML). Estilos: nivel 1 `font-weight:lighter`, nivel 2 cursiva con flecha `➡` en `#1363A1`.
- **[C]** Móvil: bloques `_mobile_*` y icono `#menu-icon` en `#1363A1`.

### 1.5 Portada
Contenido real servido hoy (**no coincide del todo con las notas previas**):
1. **[C]** Imagen hero a ancho completo (1376×768) subida como contenido CMS (`/img/cms/…`).
2. **[C]** Bloque de texto con **estilos inline**: `<h1>` "Tienda de merchandising para coleccionistas.", párrafo, borde 1px y radio 10px, máx. 1200px.
3. **[C]** Sección "Últimas llegadas en productos de merchandising." (8 productos) con subtítulo.
4. **[C]** Sección "Productos populares en figuras de colección." (8 productos).
5. **[C]** Footer: banda azul con newsletter + redes → bloque azul noche con enlaces (Productos, Soporte, Sobre Garhis, Su cuenta, Información de la tienda) y contacto → `blockreassurance` (3 iconos) → aviso legal.
- **[?]** No he visto en el HTML de hoy preguntas frecuentes ni "más vendidos", que sí se mencionaban antes. Puede haber cambiado o estar en otra versión/idioma.

### 1.6 Tarjeta de producto (**no es la de Classic**)
- **[C]** Markup propio: `.producto > article.producto_container > .producto_imagen / .producto_descripcion`, con microdatos schema.org, favorito (`blockwishlist`), "Vista rápida" y **formulario "Añadir a la cesta" dentro de la propia tarjeta** (botón ancho completo).
- **[C]** Tamaño fijo: `.producto{min-width:250px;height:360px;margin:5px}`, imagen 175px (escritorio). Título en MAYÚSCULAS truncado con "…" (`ETIQUETAS ADHESIVAS DC...`), color `#00182A`. Flag "Nuevo".
- **[C]** Esto implica un **override** de `catalog/_partials/miniatures/product.tpl` y de `ps_featuredproducts`/`ps_newproducts`.

### 1.7 Catálogo (`/113-trading-card-games`)
- **[C]** `layout-left-column`: columna izquierda (`col-md-3`) con árbol de categorías (One Piece TCG, Pokemon TCG, Magic…, Disney Lorcana TCG, Accesorios Juego Organizado…) y contenido `col-md-9`.
- **[C]** "Hay 341 productos", 21 por página, orden "Ventas en orden decreciente", ordenaciones por nombre/precio/referencia.
- **[C]** `#search_filters_wrapper` existe pero sin facetas visibles en esa categoría (**[S]** `ps_facetedsearch` instalado pero sin filtros configurados ahí).

### 1.8 Eventos y torneos
- **[C]** Es una **página CMS** (`/content/8-…`). **[S]** Entradas de torneo = productos con combinaciones (según notas previas, no verificado aquí).

### 1.9 Módulos (por su HTML)
**[C]** `ps_searchbar`, `ps_shoppingcart`, `ps_customersignin`, `ps_contactinfo`, `ps_mainmenu` (override), `blockwishlist`, `blockreassurance`, newsletter y social en el footer, `ps_checkout`. Nuestra instalación **ya tiene** todos los equivalentes nativos salvo `ps_checkout` y el blog (`ets_blog`, de terceros; **fuera de alcance**).

## 2. Suposiciones y desconocidos (no dar por hechos)
- **[?]** Versión real de PS y de PHP; si `garhis-theme` es copia o hijo; qué overrides de módulos tiene más allá de `ps_mainmenu` y las miniaturas.
- **[S]** Los textos y 'fotos' de Garhis se reproducen **con contenido de relleno propio**: no se copian imágenes, logo ni textos con copyright de garhis.es.
- **[S]** El CSS compilado público incluye cambios que no podemos atribuir a un archivo concreto (todo va en `custom.css` y overrides, no replicamos su estructura de archivos).
- **[?]** Comportamiento del menú (hover vs. click), carruseles, vista rápida y animaciones: requieren inspeccionar el JS o capturar vídeo.
- **[?]** Logo exacto (tamaño real, formato): se usará un logo placeholder.

## 3. Qué requiere código y qué se configura desde el Back Office

| Elemento | Back Office | CSS (`custom.css`) | Plantilla / override (Smarty) |
|---|---|---|---|
| Logo, favicon | **Sí** (Diseño → Tema y logotipo) | tamaño | — |
| Colores, tipografía, botones | — | **Sí** (variables + reglas) | — (`@font-face` Noto Sans en assets) |
| Teléfono "Llámenos" | **Sí** (`ps_contactinfo`) | estilo | — |
| Barra superior azul, carrito, "Registrarse" | texto: traducciones | **Sí** | opcional |
| Buscador | `ps_searchbar` ya activo | posición y estilo | `header.tpl` si hay que reordenar |
| Menú principal (5 entradas, 3 niveles, BEM) | **Sí**: entradas y categorías en `ps_mainmenu` | **Sí** | **Sí**: override `modules/ps_mainmenu/ps_mainmenu.tpl` con clases `menu-personalizado__*` |
| Hero + texto de portada | **Sí**: `ps_customtext` o CMS (HTML con estilos inline) | estilos | — |
| Secciones de productos de portada | **Sí**: `ps_newproducts`/`ps_featuredproducts` (nº productos) | — | títulos/subtítulos propios → override de `.tpl` del módulo |
| **Tarjeta de producto** | — | **Sí** | **Sí**: override `catalog/_partials/miniatures/product.tpl` (+ formulario añadir a la cesta) |
| Listado de categoría (sidebar, orden, 21/página) | **Sí**: productos por página y orden por defecto | **Sí** | mínimo |
| Ficha de producto | datos de producto | **Sí** | solo si hay cambios estructurales (fase posterior) |
| Footer (banda newsletter/social, columnas, reassurance) | **Sí**: `ps_emailsubscription`, `ps_socialfollow`, `ps_linklist`, `ps_contactinfo`, `blockreassurance`, hooks | **Sí** | `footer.tpl` para la banda `footer_before` si hace falta |
| Banderas "Nuevo", "Oferta", stock | **Sí** (datos y config) | estilo | — |
| Página Eventos | **Sí**: página CMS | — | — |
| Carrito/checkout | — | retoques mínimos | **no tocar** en esta fase |

Regla: lo posible por Back Office **se hace por Back Office y se documenta**; la configuración vive en la BD, **no en Git**, así que hay que **registrarla en el repositorio** (ver 4, fase 0) para reproducirla.

## 4. Plan de trabajo (cada fase = 1 commit revisable)

0. **Línea base reproducible.** Fijar en BD: productos por página 21, orden por defecto "ventas". Documentar la configuración del BO en `docs/` (los datos de BD no se versionan).
1. **Tokens y tipografía.** Noto Sans (autoalojada, licencia OFL) y variables CSS con la paleta real (§1.3). Botón primario `#2fb5d2`.
2. **Cabecera.** Barra azul superior, teléfono, logo, buscador bajo el menú. CSS + ajustes mínimos de `header.tpl` si es imprescindible.
3. **Menú.** Override de `ps_mainmenu.tpl` con las clases BEM y estilos de niveles (§1.4). Requiere las categorías demo (§5).
4. **Portada.** Hero + bloque de texto (`ps_customtext`), dos secciones de productos con sus títulos.
5. **Tarjeta de producto.** Override de `product.tpl` + CSS (360px, imagen 175px, botón en tarjeta, título en mayúsculas truncado, flag "Nuevo", favorito).
6. **Listado de categoría.** Sidebar, cabecera de orden, rejilla y paginación.
7. **Footer.** Banda azul de newsletter+social, bloque azul noche, reassurance, legal.
8. **Responsive.** Revisión móvil/tablet con capturas, ajuste de `#menu-icon` y `_mobile_*`.
9. **Auditoría ANTES/DESPUÉS.** Capturas comparativas de la web real vs. local (mismas rutas), lista de diferencias aceptadas. Tag Git `garhis-base-v1`.

Fuera de esta fase: ficha de producto en profundidad, checkout, blog, `ps_checkout`, rediseño (`garhis-modern`).

Criterios de "hecho" por fase: la home, categoría, ficha y carrito siguen respondiendo 200, Classic sigue idéntico al original (hash), y el diff solo toca `themes/garhis-base`.

## 5. Catálogo de demostración propuesto

Objetivo: reproducir los **retos reales** del diseño (nombres largos truncados, ediciones/idiomas, flags, stock bajo/agotado, descuentos, paginación de 21, menú de 3 niveles), sin copiar productos, imágenes ni marcas comerciales de Garhis. Todos los nombres, SKUs y precios son **ficticios**; las imágenes son **placeholders generados** (script) con el nombre y la categoría.

### Árbol de categorías (refleja la estructura real, solo nombres públicos de categoría)
```
Inicio
├─ Productos
│  ├─ Merchandising: Lámparas · Cuadernos y papelería · Alfombrillas
│  └─ Juegos de mesa: Cartas y party · Estrategia · Accesorios
├─ Funko
│  ├─ Disney · Marvel · Anime (Naruto, Dragon Ball) · Videojuegos · Cine
├─ Universos  (Marvel · DC Comics · Anime · Videojuegos)
├─ Trading Card Games
│  ├─ One Piece TCG · Pokémon TCG · Magic The Gathering TCG
│  │   └─ Play Booster (sobres) · Bundle · Collectors
│  ├─ Disney Lorcana TCG
│  └─ Accesorios juego organizado (fundas, deckboxes, carpetas)
└─ Ofertas Frikis  (categoría de productos con descuento)
```
(Las categorías demo de PrestaShop —Clothes, Art…— se desactivan para no ensuciar el menú; **no se borran**.)

### Productos (~64, para forzar paginación de 21)
| Bloque | Cantidad | Qué cubre |
|---|---:|---|
| Sobres/boosters TCG (por juego) | 18 | Variante **idioma** (ES/EN/JP) y **edición**; nombres largos; stock 0 en algunos |
| Mazos / bundles / cajas | 8 | Precios altos (40–180 €), packs |
| Accesorios TCG (fundas, deckbox, carpeta) | 10 | Variante **color/tamaño** |
| Funko POP (ficticios, "Figura POP Demo …") | 10 | Flag "Nuevo", cantidad baja |
| Merchandising (lámparas, cuadernos, alfombrillas) | 10 | Títulos largos (truncado), 2 con descuento |
| Juegos de mesa | 6 | Descuento, precio reducido |
| **Entrada de torneo** | 2 | Combinaciones **día × hora** y plazas limitadas (patrón crítico del cliente real) |
| **Preventa** | 2 | Fecha de disponibilidad futura |

Situaciones forzadas: ≥6 productos "Nuevo", ≥6 con precio tachado (descuento %), 4 con stock ≤3 ("pocos"), 3 agotados, 3 con nombres de >60 caracteres, 1 con 6 combinaciones.

### Cómo se cargaría
Un **CSV de importación** + un script que genera las imágenes placeholder, ambos versionados en `seed/` (sin datos personales). Se importa desde Back Office → Parámetros avanzados → Importar (así se aprende el flujo) o por script. Reversible: se hace dump previo de la BD.

## 6. Riesgos
- **Fidelidad visual limitada** sin capturas ni inspección del JS (§0). Mitigación: fase 9 con capturas.
- **Config en BD, no en Git**: puede divergir. Mitigación: documentar en `docs/` y exportar la configuración clave.
- **`garhis-theme` desconocido**: el ANTES es una aproximación por ingeniería inversa del HTML/CSS público, no el código real.
- Derechos: no copiar imágenes/logos de garhis.es.

## 7. Decisiones que necesito de ti
1. ¿Apruebas el orden de fases y la fase 0 (21 productos/página, orden por ventas)?
2. ¿Catálogo demo en **CSV + script de imágenes placeholder** (recomendado) o prefieres crearlo a mano desde el BO como práctica?
3. ¿Quieres que la tarjeta replique el **botón "Añadir a la cesta" dentro de la tarjeta** tal cual (es parte del ANTES), aunque en `garhis-modern` lo cambiemos?
4. ¿Puedes darme **capturas** de la web real (home, categoría, móvil) para la fase de fidelidad? Si no, trabajo solo con HTML/CSS y lo marco como limitación.
5. ¿Autoalojamos **Noto Sans** (OFL) para que funcione sin internet?
