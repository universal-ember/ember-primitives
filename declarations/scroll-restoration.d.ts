import Helper from '@ember/component/helper';
export interface Options {
    /**
     * Returns the element that scrolls the page.
     *
     * Defaults to `document.scrollingElement`.
     * Pass this when the page scrolls inside a container.
     */
    element?: () => Element | null | undefined;
    /**
     * When `true`, the scroll position changes only when `{{restoreScroll}}` renders.
     *
     * Use this when page content loads after the transition ends,
     * for example a route that renders a loading state and then the content.
     * Render `{{restoreScroll}}` next to the content, after it loads.
     *
     * Defaults to `false`: the scroll position changes after the next render.
     */
    manual?: boolean;
}
type RouteChange = 'routeWillChange' | 'routeDidChange';
/**
 * The router service and the router both fit.
 */
interface RouterLike {
    currentURL: string | null;
    on(name: RouteChange, callback: () => void): unknown;
    off(name: RouteChange, callback: () => void): unknown;
}
export declare function scrollRestoration(options: Options): <Instance extends object, Klass = {
    new (...args: any[]): Instance;
}>(klass: Klass) => Klass;
export declare function scrollRestoration<Instance extends object, Klass = {
    new (...args: any[]): Instance;
}>(klass: Klass): Klass;
/**
 * @internal
 */
export declare function scrollRestoration<Instance extends object, Klass = {
    new (...args: any[]): Instance;
}>(options: Options, klass: Klass): Klass;
/**
 * Manage the scroll position without a decorator.
 *
 * Pass the router service, or the router itself.
 * The listeners are removed when the router is destroyed.
 */
export declare function setupScrollRestoration(router: RouterLike, options?: Options): void;
export interface RestoreScrollSignature {
    Args: {
        Positional: [
            /**
             * The page content, or any value that changes when the content changes.
             *
             * The scroll position is applied again each time this value changes.
             * Optional: without it, the position is applied when the helper renders.
             */
            content?: unknown
        ];
    };
    /**
     * Nothing to render: the effect is the scroll position.
     */
    Return: undefined;
}
/**
 * Applies the scroll position of the current visit.
 *
 * Only needed with `manual: true`.
 * Render it after the page content, so the page is tall enough to scroll.
 *
 * Pass the page content, so that it runs again when the content changes.
 *
 * Does nothing when the router has no scroll restoration.
 *
 * ```gjs
 * import { restoreScroll } from 'ember-primitives/scroll-restoration';
 *
 * <template>
 *   <Content />
 *   {{restoreScroll}}
 * </template>
 * ```
 */
export declare class restoreScroll extends Helper<RestoreScrollSignature> {
    #private;
    compute(positional: [content?: unknown]): undefined;
}
export {};
//# sourceMappingURL=scroll-restoration.d.ts.map