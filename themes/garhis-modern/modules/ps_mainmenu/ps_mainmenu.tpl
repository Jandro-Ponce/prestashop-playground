{assign var=_counter value=0}
{function name="menu" nodes=[] depth=0 parent=null}
    {if $nodes|count}
      {*
       * GARHIS-BASE: garhis.es sobrescribe esta plantilla añadiendo clases BEM "menu-personalizado__*".
       * Se replica su comportamiento real [C], incluida su rareza: hay clase BEM en los niveles
       * 0, 1 y 3 (menu-principal, submenu-1, submenu-2) pero NO en el nivel 2.
       * No se replican sus atributos id/data-depth duplicados (HTML inválido sin efecto visual).
       *}
      {assign var=_bem value=''}
      {if $depth === 0}{assign var=_bem value='menu-personalizado__menu-principal'}
      {elseif $depth === 1}{assign var=_bem value='menu-personalizado__submenu-1'}
      {elseif $depth === 3}{assign var=_bem value='menu-personalizado__submenu-2'}
      {/if}
      <ul class="top-menu{if $_bem} {$_bem}{/if}" {if $depth == 0}id="top-menu"{/if} data-depth="{$depth}">
        {foreach from=$nodes item=node}
            <li class="{$node.type}{if $node.current} current {/if}{if $_bem} {$_bem}__opcion{/if}" id="{$node.page_identifier}">
            {assign var=_counter value=$_counter+1}
              <a
                class="{if $depth >= 0}dropdown-item{/if}{if $depth === 1} dropdown-submenu{/if}{if $_bem} {$_bem}__link{/if}"
                href="{$node.url}" data-depth="{$depth}"
                {if $node.open_in_new_window} target="_blank" {/if}
              >
                {if $node.children|count}
                  {* Cannot use page identifier as we can have the same page several times *}
                  {assign var=_expand_id value=10|mt_rand:100000}
                  <span class="float-xs-right hidden-md-up">
                    <span data-target="#top_sub_menu_{$_expand_id}" data-toggle="collapse" class="navbar-toggler collapse-icons">
                      <i class="material-icons add">&#xE313;</i>
                      <i class="material-icons remove">&#xE316;</i>
                    </span>
                  </span>
                {/if}
                {$node.label}
              </a>
              {if $node.children|count}
              <div {if $depth === 0} class="popover sub-menu js-sub-menu collapse menu-personalizado__desplegado"{else} class="collapse"{/if} id="top_sub_menu_{$_expand_id}">
                {menu nodes=$node.children depth=$node.depth parent=$node}
              </div>
              {/if}
            </li>
        {/foreach}
      </ul>
    {/if}
{/function}

<div class="menu js-top-menu position-static hidden-sm-down menu-personalizado" id="_desktop_top_menu">
    {menu nodes=$menu.children}
    <div class="clearfix"></div>
</div>
