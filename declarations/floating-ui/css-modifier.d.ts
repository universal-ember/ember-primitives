import type { FlipOptions, OffsetOptions, Placement, ShiftOptions } from './position.ts';
type Strategy = 'fixed' | 'absolute';
export interface Signature {
    /**
     *
     */
    Element: HTMLElement;
    Args: {
        Positional: [
            /**
             * What do use as the reference element.
             * Can be a selector or element instance.
             *
             * The element must generate a CSS box.
             * An `<svg>` does, but shapes inside of an `<svg>` do not.
             *
             * Example:
             * ```gjs
             * import { anchorTo } from 'ember-primitives/floating-ui';
             *
             * <template>
             *   <div id="reference">...</div>
             *   <div {{anchorTo "#reference"}}> ... </div>
             * </template>
             * ```
             */
            referenceElement: string | HTMLElement | SVGElement
        ];
        Named: {
            /**
             * This is the type of CSS position property to use.
             * By default this is 'fixed', but can also be 'absolute'.
             *
             * With 'absolute', the floating element flips at the edges of the page,
             * and not at the edges of the viewport.
             */
            strategy?: Strategy;
            /**
             * The distance between the floating element and the reference element.
             * An object can also move the floating element along the reference element.
             */
            offsetOptions?: OffsetOptions;
            /**
             * Where to place the floating element relative to its reference element.
             * The default is 'bottom'.
             */
            placement?: Placement;
            /**
             * Controls the distance that a flip keeps from the viewport edges.
             */
            flipOptions?: FlipOptions;
            /**
             * Controls the distance that the floating element keeps
             * from the viewport edges when it moves along the reference element.
             */
            shiftOptions?: ShiftOptions;
        };
    };
}
/**
 * The `anchorTo` modifier for apps that opt in to CSS anchor positioning.
 */
export declare const anchorTo: import("ember-modifier").FunctionBasedModifier<{
    Element: HTMLElement;
    Args: {
        Named: {
            /**
             * This is the type of CSS position property to use.
             * By default this is 'fixed', but can also be 'absolute'.
             *
             * With 'absolute', the floating element flips at the edges of the page,
             * and not at the edges of the viewport.
             */
            strategy?: Strategy;
            /**
             * The distance between the floating element and the reference element.
             * An object can also move the floating element along the reference element.
             */
            offsetOptions?: OffsetOptions;
            /**
             * Where to place the floating element relative to its reference element.
             * The default is 'bottom'.
             */
            placement?: Placement;
            /**
             * Controls the distance that a flip keeps from the viewport edges.
             */
            flipOptions?: FlipOptions;
            /**
             * Controls the distance that the floating element keeps
             * from the viewport edges when it moves along the reference element.
             */
            shiftOptions?: ShiftOptions;
        };
        Positional: [referenceElement: string | HTMLElement | SVGElement];
    };
}>;
export {};
//# sourceMappingURL=css-modifier.d.ts.map