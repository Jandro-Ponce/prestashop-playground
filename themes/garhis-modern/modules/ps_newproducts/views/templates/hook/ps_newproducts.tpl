{**
 * Garhis Base - sección "Últimas llegadas" de la portada (override de Classic).
 * Título y subtítulo tomados de garhis.es [C]. Subtítulo = párrafo .section-subtitle.
 *}
<section class="featured-products clearfix mt-3">
  <h2 class="h2 products-section-title text-uppercase">
    {l s='Últimas llegadas en productos de merchandising.' d='Shop.Theme.Garhis'}
  </h2>
  <p class="section-subtitle">
    {l s='Explora nuestras últimas llegadas con figuras de colección y productos exclusivos de franquicias populares. Cada semana actualizamos nuestro catálogo para garantizar que siempre encuentres artículos de merchandising únicos y de calidad, perfectos para ampliar tu colección.' d='Shop.Theme.Garhis'}
  </p>
  {include file="catalog/_partials/productlist.tpl" products=$products productClass="col-xs-12 col-sm-6 col-lg-4 col-xl-3"}
  <a class="all-product-link float-xs-left float-md-right h4" href="{$allNewProductsLink}">
    {l s='All new products' d='Shop.Theme.Catalog'}<i class="material-icons">&#xE315;</i>
  </a>
</section>
