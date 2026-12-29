# CLAUDE.md — PrestaShop Playground (preparación del proyecto Garhis)

## Propósito
Entorno local de **aprendizaje** de PrestaShop. El objetivo real futuro es el **rediseño visual** de https://garhis.es
(tienda de TCG de Valencia, PrestaShop, tema `garhis-theme`, versión de PS desconocida), conservando backend, datos,
módulos, URLs y SEO. Aún no hay accesos a Garhis.

## Reglas
- **Nunca** acceder ni modificar la tienda de producción de Garhis. Esta carpeta es independiente.
- No versionar credenciales, `.env`, volcados SQL ni datos personales. Credenciales locales ficticias.
- No editar `theme.css` ni `assets/cache/` (compilados). Usar `custom.css` y plantillas `.tpl`.
- No eliminar ni modificar archivos ajenos a la tarea (p. ej. `.qodo/`).
- No reconstruir el frontend con React/Next ni migrar de CMS: el enfoque es tema Smarty + CSS.
- Nueva funcionalidad = fuera de alcance de Garhis (se presupuesta aparte).

## Usuario
Desarrollador backend (NestJS/TS/TypeORM/Postgres/Docker). No explicar programación, Git o BD básicos;
sí PrestaShop, PHP, Smarty, módulos, hooks y temas. Windows 10 + PowerShell + VS Code. Idioma: español.
Trabajar paso a paso, verificar cada fase, explicar qué se crea y por qué, documentar decisiones.

## Stack local
- `prestashop/prestashop:8.2.9-8.1-apache` (PS 8.2.9, PHP 8.1), `mysql:8.0`, Docker Compose.
- Front http://localhost:8080 · Back http://localhost:8080/admin-dev · ver `.env` (ficticio).
- PS en volumen Docker `prestashop_data` (no en OneDrive, por rendimiento). Montados (bind) para editar: `themes/classic` (no tocar), `themes/garhis-base` y `themes/garhis-modern`.

## Decisiones tomadas
- Versión de imagen fijada (no `latest`) para reproducibilidad. Existe PS 9.x en Docker Hub, pero Garhis parece ser 1.7/8.
- Bind mount solo del tema, no de todo PS: OneDrive + miles de archivos = lento.
- `PS_SMARTY_FORCE_COMPILE=2` y `PS_SMARTY_CACHE=0` en BD para ver cambios de `.tpl` al instante (con 0 no se recompilaba).
- Classic empaquetado no trae `_dev/`/SCSS; para SCSS usar el repo `PrestaShop/classic-theme` (Node 20 disponible vía Docker).
- El HTML del tema se comprime: los comentarios `<!-- -->` no aparecen en la salida.

- Tres temas previstos: `classic` (intacto, verificado por hash contra la imagen), `garhis-base` (hijo de classic, **v1 terminada**, tag `garhis-base-v1`), `garhis-modern` (**creado v0.1.0** como copia exacta de garhis-base v1; sin cambios de diseño hasta que el usuario apruebe una propuesta visual).
- `garhis-base` es tema hijo (no copia): mínimo código propio, aprende la herencia y se parece a cómo Garhis probablemente derivó de Classic. Si la auditoría real muestra que `garhis-theme` es una copia, se reevaluará.
- Nunca dejar archivos de prueba en `themes/classic/`.

## Garhis Base v1 — lo que hay que saber
- Fases 0–9 documentadas en `docs/02-registro-implementacion.md`. Seeds reproducibles en `seed/` + `scripts/` (ver README).
- `theme.yml` se cachea en `config/themes/garhis-base/*.json`: tras editarlo, `scripts/refresh-theme.ps1`.
- Las capturas con Edge usan perfil nuevo cada vez (el perfil persistente cacheaba CSS).
- Recursos originales de Garhis (`seed/assets/*-original.*`) **no se versionan** (.gitignore). No acceder a garhis.es (devuelve 429); referencia = ficheros guardados y capturas del usuario.
- Activar un tema (`prestashop:theme:enable`) reaplica los hooks de Classic y pierde la disposición de los seeds: cambia de tema SIEMPRE con `scripts/switch-theme.ps1`. Está montado también `themes/garhis-modern` en Docker.
- El tag Git no incluye datos de PrestaShop: hay volcado en `backups/` (local).

## Siguientes pasos (histórico de la Fase 4)
1. Tour del Back Office y gestión de productos/categorías. 2. Estructura de carpetas. 3. Colores y estilos (`custom.css`).
4. Cabecera. 5. Footer. 6. Home. 7. Tarjetas de producto. 8. Ficha de producto. 9. Child theme. 10. Export/import de tema.
11. Comprobar que carrito, checkout y módulos siguen funcionando.
