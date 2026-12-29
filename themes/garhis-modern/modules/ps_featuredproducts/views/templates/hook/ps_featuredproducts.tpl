{**
 * Garhis Base - sección "Productos populares" de la portada (override de Classic).
 * Título y subtítulo tomados de garhis.es [C] (texto del subtítulo: adaptado, no verificado palabra por palabra [S]).
 *}
<section class="featured-products clearfix">
  <h2 class="h2 products-section-title text-uppercase">
    {l s='Productos populares en figuras de colección.' d='Shop.Theme.Garhis'}
  </h2>
  <p class="section-subtitle">
    {l s='Descubre los productos más populares de nuestra tienda: figuras de colección, cartas y artículos de franquicias que más se llevan nuestros clientes.' d='Shop.Theme.Garhis'}
  </p>
  {include file="catalog/_partials/productlist.tpl" products=$products cssClass="row" productClass="col-xs-12 col-sm-6 col-lg-4 col-xl-3"}
  <a class="all-product-link float-xs-left float-md-right h4" href="{$allProductsLink}">
    {l s='All products' d='Shop.Theme.Catalog'}<i class="material-icons">&#xE315;</i>
  </a>
</section>
