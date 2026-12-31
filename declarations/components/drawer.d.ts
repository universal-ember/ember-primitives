import { DialogElement, ModalDialogBase } from './-private/modal-dialog';
import type { ModifierLike, WithBoundArgs } from "@glint/template";
export interface Signature {
    Args: {
        /**
         * Optionally set the open state of the drawer
         * The state will still be managed internally,
         * so this does not need to be a maintained value, but whenever it changes,
         * the drawer element will reflect that change accordingly.
         */
        open?: boolean;
        /**
         * When the drawer is closed, this function will be called
         * and the drawer's `returnValue` will be passed.
         *
         * This can be used to determine which button was clicked to close the drawer
         *
         * Note though that this value is only populated when using
         * `<form method='dialog'>`
         */
        onClose?: (returnValue: string) => void;
    };
    Blocks: {
        default: [
            {
                /**
                 * Represents the open state of the drawer element.
                 */
                isOpen: boolean;
                /**
                 * Closes the drawer element
                 * Will throw an error if `Drawer` is not rendered.
                 */
                close: () => void;
                /**
                 * Opens the drawer element.
                 * Will throw an error if `Drawer` is not rendered.
                 */
                open: () => void;
                /**
                 * This modifier should be applied to the button that opens the Drawer so that it can be re-focused when the drawer closes.
                 *
                 * Example:
                 *
                 * ```gjs
                 * <template>
                 *   <Drawer as |d|>
                 *     <button {{d.focusOnClose}} {{on "click" d.open}}>Open</button>
                 *
                 *     <d.Drawer>...</d.Drawer>
                 *   </Drawer>
                 * </template>
                 * ```
                 */
                focusOnClose: ModifierLike<{
                    Element: HTMLElement;
                }>;
                /**
                 * This is the `<dialog>` element (with some defaults pre-wired).
                 * This is required to be rendered.
                 */
                Drawer: WithBoundArgs<typeof DialogElement, "onClose" | "register" | "open">;
            }
        ];
    };
}
declare class DrawerDialog extends ModalDialogBase<Signature> {
    protected readonly componentName = "Drawer";
    /**
     * The `<dialog>` element under the name this class has always exposed it as.
     */
    get drawerElement(): HTMLDialogElement | undefined;
}
export declare const Drawer: typeof DrawerDialog;
export default DrawerDialog;
//# sourceMappingURL=drawer.d.ts.map