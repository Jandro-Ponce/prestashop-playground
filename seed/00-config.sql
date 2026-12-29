-- Configuración de la tienda local para reproducir el listado de Garhis (ANTES).
-- Idempotente: se puede ejecutar las veces que se quiera.
-- Se aplica con: .\scripts\apply-config.ps1

-- Listado de categoría: 21 productos por página (confirmado en garhis.es: "Mostrando 1-21 de 341").
UPDATE ps_configuration SET value='21' WHERE name='PS_PRODUCTS_PER_PAGE';

-- Orden por defecto: "Fecha de alta" DESCENDENTE (novedades primero).
-- Inferido de garhis.es: los 21 IDs de /113-trading-card-games sin ?order= son
-- estrictamente descendentes y el desplegable muestra "Elige" (ninguna opción activa).
-- NO es "ventas". 2 = Product add date; way 1 = Descending.
UPDATE ps_configuration SET value='2' WHERE name='PS_PRODUCTS_ORDER_BY';
UPDATE ps_configuration SET value='1' WHERE name='PS_PRODUCTS_ORDER_WAY';

-- Desarrollo: recompilar plantillas Smarty siempre y sin caché Smarty.
UPDATE ps_configuration SET value='2' WHERE name='PS_SMARTY_FORCE_COMPILE';
UPDATE ps_configuration SET value='0' WHERE name='PS_SMARTY_CACHE';
