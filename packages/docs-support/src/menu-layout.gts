// @ts-expect-error - no types are provided for ember-mobile-menu
import MenuWrapper from 'ember-mobile-menu/components/mobile-menu-wrapper';

import { Menu } from './icons.gts';
import { SideNav } from './side-nav.gts';

import type { TOC } from '@ember/component/template-only';
import type { ComponentLike, WithBoundArgs } from '@glint/template';

const Toggle: TOC<{
  Args: {
    toggle: ComponentLike<{ Blocks: { default: [] } }>;
  };
}> = <template>
  <@toggle>
    <Menu style="width: 1.5rem; height: 1.5rem; stroke: #64748b;" />
  </@toggle>
</template>;

/**
 * The element that scrolls the page.
 *
 * The mobile menu wrapper scrolls, not the document,
 * so pass this to `@scrollRestoration` as `element`.
 */
export function scrollElement(): Element | null {
  return document.querySelector('.mobile-menu-wrapper');
}

export const ResponsiveMenuLayout: TOC<{
  Blocks: {
    content: [];
    header: [toggle: WithBoundArgs<typeof Toggle, 'toggle'>];
  };
}> = <template>
  <MenuWrapper as |mmw|>
    <mmw.MobileMenu @mode="push" @maxWidth={{300}} as |mm|>
      <SideNav @onClick={{mm.actions.close}} />
    </mmw.MobileMenu>

    <mmw.Content>
      {{yield (component Toggle toggle=mmw.Toggle) to="header"}}

      <div class="outer-content">
        <SideNav />

        <main class="page-main">
          {{yield to="content"}}
        </main>
      </div>
    </mmw.Content>
  </MenuWrapper>

  <style scoped>
    .page-main {
      position: relative;
      display: grid;
      /**
       * A content-sized track collapses in Firefox when the content sizes
       * itself from the container, such as a table with column resizing.
       */
      grid-template-columns: minmax(0, 1fr);
      flex: 1 1 auto;
      width: 100%;
      margin-left: auto;
      margin-right: auto;
      max-width: 88rem;
    }
  </style>
</template>;
