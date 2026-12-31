import Component from "@glimmer/component";
import type { TOC } from "@ember/component/template-only";
import type { ModifierLike } from "@glint/template";
interface RegisterSignature {
    Element: HTMLDialogElement;
    Args: {
        Named: {
            open: boolean | undefined;
        };
    };
}
export declare const DialogElement: TOC<{
    Element: HTMLDialogElement;
    Args: {
        /**
         * @internal
         */
        open: boolean | undefined;
        /**
         * @internal
         */
        onClose: () => void;
        /**
         * @internal
         */
        register: ModifierLike<RegisterSignature>;
    };
    Blocks: {
        default: [];
    };
}>;
export interface ModalDialogArgs {
    open?: boolean;
    onClose?: (returnValue: string) => void;
}
/**
 * The state and behavior of a modal `<dialog>`, shared by `<Modal>` and `<Drawer>`.
 * Each subclass supplies its own template, so that it can yield the element
 * under its own name.
 */
export declare abstract class ModalDialogBase<S extends {
    Args: ModalDialogArgs;
    Blocks: object;
}> extends Component<S> {
    #private;
    /**
     * The component name used in development assertion messages.
     */
    protected abstract readonly componentName: string;
    _isOpen: boolean;
    get isOpen(): boolean;
    set isOpen(val: boolean);
    refocus: import("ember-modifier").FunctionBasedModifier<{
        Args: {
            Positional: unknown[];
            Named: import("ember-modifier/-private/signature").EmptyObject;
        };
        Element: Element;
    }>;
    dialogElement: HTMLDialogElement | undefined;
    register: import("ember-modifier").FunctionBasedModifier<{
        Element: HTMLDialogElement;
        Args: {
            Named: {
                open: boolean | undefined;
            };
            Positional: [];
        };
    }>;
    /**
     * Closes the dialog -- this will throw an error in development if the dialog element was not rendered
     */
    close: () => void;
    /**
     * @internal
     *
     * handles the <dialog> element's native close behavior.
     * listened to via addEventListener('close', ...);
     */
    handleClose: () => void;
    /**
     * Opens the dialog -- this will throw an error in development if the dialog element was not rendered
     */
    open: () => void;
}
export {};
//# sourceMappingURL=modal-dialog.d.ts.map