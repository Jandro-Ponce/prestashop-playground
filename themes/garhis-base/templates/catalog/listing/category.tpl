{**
 * Garhis Base - listado de categoría (override de Classic).
 * Único cambio: se vacía el bloque 'subcategory_list'. garhis.es [C] no muestra el recuadro "Subcategorías"
 * (la navegación entre subcategorías va en el bloque de categorías de la columna izquierda).
 *}
{extends file='catalog/listing/product-list.tpl'}

{block name='product_list_header'}
    {include file='catalog/_partials/category-header.tpl' listing=$listing category=$category}
{/block}

{block name='subcategory_list'}{/block}

{block name='product_list_footer'}
    {include file='catalog/_partials/category-footer.tpl' listing=$listing category=$category}
{/block}
