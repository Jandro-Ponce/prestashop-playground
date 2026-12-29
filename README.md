# PrestaShop Playground

Entorno local **de aprendizaje** (PrestaShop 8.2.9 + PHP 8.1 + MySQL 8.0, tema Classic, datos de demo en español).
No tiene ninguna relación con la tienda de producción de Garhis.

## Arranque

```powershell
cp .env.example .env     # solo la primera vez
docker compose up -d     # la 1ª vez instala PrestaShop solo (~2-3 min)
docker compose logs -f prestashop
```

| Qué | URL |
|---|---|
| Front Office | http://localhost:8080 |
| Back Office | http://localhost:8080/admin-dev |

Credenciales del Back Office (ficticias, solo local): `admin@example.com` / `LocalDemo2026!` (ver `.env`).

## Comandos habituales

```powershell
docker compose stop                  # parar (conserva datos)
docker compose down                  # quitar contenedores (conserva datos)
docker compose down -v               # ¡BORRA BD y archivos! reinstala de cero
docker compose exec -u www-data prestashop php bin/console cache:clear
docker compose exec mysql mysql -uprestashop -plocal_db_2026 prestashop
```

## Dónde está cada cosa

- **Todo PrestaShop** vive en el volumen Docker `prestashop_data` (`/var/www/html` en el contenedor). No está en la carpeta del proyecto a propósito: está dentro de OneDrive y miles de archivos de PHP/caché lo harían lentísimo.
- **Los temas** se editan desde VS Code: [themes/classic/](themes/classic/) y [themes/garhis-base/](themes/garhis-base/) están montados en `/var/www/html/themes/` (bind mounts). Un tema nuevo necesita su línea en `docker-compose.yml` + `docker compose up -d`.
- **Base de datos**: volumen `mysql_data`.

## Temas del proyecto

| Tema | Carpeta | Estado |
|---|---|---|
| `classic` | `themes/classic/` | Original de PrestaShop. **No se toca** (idéntico al de la imagen). |
| `garhis-base` | `themes/garhis-base/` | Tema **hijo** de classic (`parent: classic`). Recrea el diseño **actual** de garhis.es (ANTES). **v1 terminada** (tag `garhis-base-v1`). |
| `garhis-modern` | `themes/garhis-modern/` | Tema hijo de classic, **copia independiente de garhis-base v1** (v`0.1.0`). Idéntico al ANTES hasta que se apruebe una propuesta visual. Editable (montado en Docker). |

Activar un tema: Back Office → Diseño → Tema y logotipo → "Utilizar este tema" en la tarjeta del tema.
**Ojo: activar un tema reaplica los hooks de `global_settings` (los de Classic) y pisa la portada, el pie y la cabecera configurados por los seeds** (el catálogo, los módulos y el resto de la configuración no se tocan). Para cambiar de tema sin perder nada usa **`.\scripts\switch-theme.ps1 -Theme garhis-base|garhis-modern`**: hace copia de la BD, activa el tema, reaplica los seeds (idempotentes) y limpia la caché.

### Cómo funciona un tema hijo
- `config/theme.yml` con `parent: classic` + `assets.use_parent_assets: true` (sin esto no carga el `theme.css` del padre).
- PrestaShop busca cada plantilla primero en el hijo y, si no existe, en el padre. Para cambiar `templates/_partials/footer.tpl` basta con crear ese mismo path en `garhis-base/templates/` (se copia el del padre y se edita). Igual para `modules/<modulo>/...`.
- `assets/css/custom.css` del hijo se carga tras `theme.css`.
- Los `.tpl` de classic no se copian de antemano: el hijo solo contiene lo que sobrescribe.
- Con `parent`, `theme.yml` del hijo se fusiona de forma **superficial** con el del padre: si el hijo define `meta:` o `global_settings:`, reemplaza el bloque entero del padre.

## Flujo de edición del tema (aplica a `garhis-base`)

| Quiero cambiar... | Edito... |
|---|---|
| Estilos | `themes/garhis-base/assets/css/*.css` (registrados en `config/theme.yml`) y `custom.css` (se carga solo) |
| HTML de una zona | `themes/garhis-base/templates/**/*.tpl` (Smarty; copia el de Classic y edita) |
| Plantilla de un módulo | `themes/garhis-base/modules/<modulo>/...` (override de las vistas del módulo) |
| Configuración del tema | `themes/garhis-base/config/theme.yml` (**se cachea**: tras editarlo ejecuta `.\scripts\refresh-theme.ps1`) |

Guardas → recargas el navegador. No hace falta reiniciar nada (salvo `theme.yml`, ver arriba).

Ajustes de desarrollo aplicados (en BD, `ps_configuration`): `PS_SMARTY_FORCE_COMPILE=2` y `PS_SMARTY_CACHE=0`
(recompilar plantillas siempre). Equivale a *Parámetros avanzados → Rendimiento* en el Back Office.
Si se recrea la BD (`down -v`) hay que repetirlo.

> El paquete de Classic **no incluye `_dev/` (SCSS)**, solo el `theme.css` compilado. No edites `theme.css` ni `assets/cache/`:
> usa `custom.css`. El SCSS original está en https://github.com/PrestaShop/classic-theme (se verá más adelante).

## Reproducir el estado de Garhis Base v1

```powershell
docker compose up -d
.\scripts\seed-catalog.ps1            # catálogo ficticio (44 productos, categorías, combinaciones, descuentos) — idempotente
.\scripts\apply-store-config.ps1      # seed/02..06: cabecera, menú, portada, categorías, pie (-Brand demo = sin imágenes originales)
.\scripts\refresh-theme.ps1           # limpia la caché de theme.yml
```
Después, Back Office → Diseño → Tema y logotipo → activar **garhis-base** (o ya queda activo si se restaura la copia de la BD).

- **Copia de la BD**: `.\scripts\db-backup.ps1 -Name x` y `.\scripts\db-restore.ps1`. Los volcados van a `backups/` (ignorado por Git). El tag no contiene datos de PrestaShop: guarda el volcado `backups/garhis-base-v1-*.sql`.
- **Recursos originales de Garhis** (`seed/assets/*-original.*`: logo y hero): solo uso local, **no se versionan**. Sin ellos los seeds usan los placeholders `garhis-demo-*`.
- Capturas locales: `.\scripts\screenshot.ps1 -Path /es/ -Out x.png [-Mobile]`.
- Detalle de cada fase, decisiones y limitaciones: `docs/02-registro-implementacion.md`.

## Notas

- Versión de PrestaShop fijada en `docker-compose.yml`. La versión real de Garhis es desconocida; cuando se sepa, habrá que replicarla.
- Los emails y pagos reales no están configurados: no hay riesgo de enviar nada.
