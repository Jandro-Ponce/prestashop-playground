{**
 * Garhis Base - listado de productos (override de Classic: catalog/_partials/productlist.tpl).
 * Estructura de garhis.es [C]: .productos > .productos_container > .producto (flex, sin la rejilla .row de Bootstrap).
 * Lo usan la portada (ps_newproducts / ps_featuredproducts), categorías, búsqueda y productos relacionados.
 *}
<div class="productos"{if !empty($cssClass)} data-list-class="{$cssClass}"{/if} itemscope itemtype="http://schema.org/ItemList">
  <div class="productos_container">
    {foreach from=$products item="product" key="position"}
      {include file="catalog/_partials/miniatures/product.tpl" product=$product position=$position}
    {/foreach}
  </div>
</div>
