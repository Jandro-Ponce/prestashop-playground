{**
 * Garhis Base - pie de página (override de Classic: _partials/footer.tpl).
 * Estructura de garhis.es [C]: .footer_before (mensaje + newsletter + redes) · .footer-container · .footer_legal.
 * El mensaje de "síguenos" va dentro de la fila de displayFooterBefore, antes de los módulos (newsletter, redes).
 *}
<div class="footer_before">
  <div class="container">
    <div class="row">
      <div class="mensaje">
        <h4 class="mensaje_titulo">{l s='¡SÍGUENOS EN NUESTRAS REDES SOCIALES!' d='Shop.Theme.Garhis'}</h4>
        <p class="mensaje_texto">{l s='Y NO TE PIERDAS LAS NOVEDADES DE LA TIENDA' d='Shop.Theme.Garhis'}</p>
      </div>
      {block name='hook_footer_before'}
        {hook h='displayFooterBefore'}
      {/block}
    </div>
  </div>
</div>
<div class="footer-container">
  <div class="container">
    <div class="row">
      {block name='hook_footer'}
        {hook h='displayFooter'}
      {/block}
    </div>
    <div class="row">
      {block name='hook_footer_after'}
        {hook h='displayFooterAfter'}
      {/block}
    </div>
  </div>
</div>
<div class="footer_legal">
  <div class="container">
    <div class="row">
      <div class="col-md-12">
        <p class="text-sm-center">
          {block name='copyright_link'}
            <a class="_blank" href="https://www.prestashop-project.org/" target="_blank" rel="noopener noreferrer nofollow">
              {l s='%copyright% %year% - Ecommerce software by %prestashop%' sprintf=['%prestashop%' => 'PrestaShop™', '%year%' => 'Y'|date, '%copyright%' => '©'] d='Shop.Theme.Global'}
            </a>
          {/block}
        </p>
      </div>
    </div>
  </div>
</div>
