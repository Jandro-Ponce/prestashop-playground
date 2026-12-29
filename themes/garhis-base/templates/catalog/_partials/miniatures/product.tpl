{**
 * Garhis Base - tarjeta de producto (override de Classic: catalog/_partials/miniatures/product.tpl).
 * Replica el marcado de garhis.es [C]: .producto > article.producto_container con imagen, vista rápida (hover),
 * formulario "Añadir a la cesta" DENTRO de la tarjeta, título y precio.
 *
 * Se mantienen las piezas que necesita el JS nativo de PrestaShop:
 *  - article.js-product-miniature con data-id-product / data-id-product-attribute (vista rápida, listados AJAX)
 *  - a.quick-view[data-link-action="quickview"]
 *  - button[data-button-action="add-to-cart"] dentro de un <form> con token, id_product, id_product_attribute, qty
 *  - .thumbnail-container: blockwishlist (JS) añade ahí el corazón; aquí lo lleva .producto_favorito
 *}
{block name='product_miniature_item'}
<div class="producto js-product" itemprop="itemListElement" itemscope itemtype="http://schema.org/ListItem">
  <meta itemprop="position" content="{if isset($position)}{$position}{else}0{/if}" />
  <article class="producto_container js-product-miniature" data-id-product="{$product.id_product}" data-id-product-attribute="{$product.id_product_attribute}" itemprop="item" itemscope itemtype="http://schema.org/Product">
    {include file='catalog/_partials/product-flags.tpl'}

    <div class="producto_favorito thumbnail-container"></div>

    <div class="producto_imagen">
      {block name='product_thumbnail'}
        {if $product.cover}
          <a href="{$product.url}" class="producto_imagen_link">
            <img class="producto_imagen_img"
              src="{$product.cover.bySize.home_default.url}"
              alt="{if !empty($product.cover.legend)}{$product.cover.legend}{else}{$product.name|truncate:30:'...'}{/if}"
              loading="lazy"
              data-full-size-image-url="{$product.cover.large.url}"
              width="{$product.cover.bySize.home_default.width}"
              height="{$product.cover.bySize.home_default.height}" />
          </a>
        {else}
          <a href="{$product.url}" class="producto_imagen_link">
            <img class="producto_imagen_img"
              src="{$urls.no_picture_image.bySize.home_default.url}"
              alt="{$product.name|truncate:30:'...'}"
              loading="lazy"
              width="{$urls.no_picture_image.bySize.home_default.width}"
              height="{$urls.no_picture_image.bySize.home_default.height}" />
          </a>
        {/if}
      {/block}
    </div>

    <div class="producto_descripcion">
      {block name='quick_view'}
        <div class="producto_vista-rapida{if !$product.main_variants} no-variants{/if} hidden-sm-down">
          <a class="producto_vista-rapida_link quick-view js-quick-view" href="#" data-link-action="quickview">
            <i class="material-icons search">&#xE8B6;</i> {l s='Quick view' d='Shop.Theme.Actions'}
          </a>
        </div>
      {/block}

      {* Botón de compra dentro de la tarjeta: funcionalidad nativa del carrito (CartController, vía JS del núcleo). *}
      {block name='product_add_to_cart'}
        <form class="producto_formulario" action="{$urls.pages.cart}" method="post">
          <input type="hidden" name="token" value="{$static_token}">
          <input type="hidden" name="id_product" value="{$product.id_product}">
          <input type="hidden" name="id_product_attribute" value="{$product.id_product_attribute}">
          <input type="hidden" name="id_customization" value="0">
          <input type="hidden" name="qty" value="{if $product.minimal_quantity > 0}{$product.minimal_quantity}{else}1{/if}">
          <div class="product-add-to-cart">
            <div class="add">
              <button class="btn btn-primary add-to-cart" data-button-action="add-to-cart" type="submit"
                {if !$product.add_to_cart_url || $product.customizable == 2 || $product.quantity < 1 && !$product.allow_oosp} disabled{/if}>
                {l s='Añadir a la cesta' d='Shop.Theme.Garhis'}
              </button>
            </div>
            {if $product.availability == 'last_remaining_items'}
              <span class="producto_disponibilidad"><span class="producto_disponibilidad--pocos">{l s='Quedan %quantity% en stock' sprintf=['%quantity%' => $product.quantity] d='Shop.Theme.Garhis'}</span></span>
            {elseif $product.availability == 'unavailable' && !empty($product.availability_message)}
              <span class="producto_disponibilidad"><span class="producto_disponibilidad--agotado">{$product.availability_message}</span></span>
            {/if}
          </div>
        </form>
      {/block}

      {block name='product_name'}
        {if $page.page_name == 'index'}
          <h3 class="producto_descripcion_titulo h3 product-title" itemprop="name"><a href="{$product.url}" itemprop="url" content="{$product.url}">{$product.name|truncate:30:'...'}</a></h3>
        {else}
          <h2 class="producto_descripcion_titulo h3 product-title" itemprop="name"><a href="{$product.url}" itemprop="url" content="{$product.url}">{$product.name|truncate:30:'...'}</a></h2>
        {/if}
      {/block}

      {block name='product_price_and_shipping'}
        {if $product.show_price}
          <div class="product-price-and-shipping">
            {if $product.has_discount}
              {hook h='displayProductPriceBlock' product=$product type="old_price"}
              <span class="regular-price" aria-label="{l s='Regular price' d='Shop.Theme.Catalog'}">{$product.regular_price}</span>
              {if $product.discount_type === 'percentage'}
                <span class="discount-percentage discount-product">{$product.discount_percentage}</span>
              {elseif $product.discount_type === 'amount'}
                <span class="discount-amount discount-product">{$product.discount_amount_to_display}</span>
              {/if}
            {/if}
            {hook h='displayProductPriceBlock' product=$product type="before_price"}
            <span class="price" aria-label="{l s='Price' d='Shop.Theme.Catalog'}">
              {capture name='custom_price'}{hook h='displayProductPriceBlock' product=$product type='custom_price' hook_origin='products_list'}{/capture}
              {if '' !== $smarty.capture.custom_price}{$smarty.capture.custom_price nofilter}{else}{$product.price}{/if}
            </span>
            {hook h='displayProductPriceBlock' product=$product type='unit_price'}
            {hook h='displayProductPriceBlock' product=$product type='weight'}
            <div itemprop="offers" itemscope itemtype="http://schema.org/Offer" class="invisible">
              <meta itemprop="priceCurrency" content="{$currency.iso_code}" />
              <meta itemprop="price" content="{$product.price_amount}" />
            </div>
          </div>
        {/if}
      {/block}

      {block name='product_reviews'}
        {hook h='displayProductListReviews' product=$product}
      {/block}
    </div>
  </article>
</div>
{/block}
