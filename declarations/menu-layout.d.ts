import type { TOC } from '@ember/component/template-only';
import type { ComponentLike, WithBoundArgs } from '@glint/template';
declare const Toggle: TOC<{
    Args: {
        toggle: ComponentLike<{
            Blocks: {
                default: [];
            };
        }>;
    };
}>;
/**
 * The element that scrolls the page.
 *
 * The mobile menu wrapper scrolls, not the document,
 * so pass this to `@scrollRestoration` as `element`.
 */
export declare function scrollElement(): Element | null;
export declare const ResponsiveMenuLayout: TOC<{
    Blocks: {
        content: [];
        header: [toggle: WithBoundArgs<typeof Toggle, 'toggle'>];
    };
}>;
export {};
//# sourceMappingURL=menu-layout.d.ts.map