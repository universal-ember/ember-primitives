import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { assert } from "@ember/debug";
import { on } from "@ember/modifier";

import { modifier as eModifier } from "ember-modifier";
/**
 * temp
 * https://github.com/tracked-tools/tracked-toolbox/issues/38
 */
// eslint-disable-next-line @typescript-eslint/ban-ts-comment
// @ts-expect-error
import { localCopy } from "tracked-toolbox";

import type { TOC } from "@ember/component/template-only";
import type { ModifierLike } from "@glint/template";

interface RegisterSignature {
  Element: HTMLDialogElement;
  Args: { Named: { open: boolean | undefined } };
}

export const DialogElement: TOC<{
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
  Blocks: { default: [] };
}> = <template>
  <dialog ...attributes {{on "close" @onClose}} {{@register open=@open}}>
    {{yield}}
  </dialog>
</template>;

export interface ModalDialogArgs {
  open?: boolean;
  onClose?: (returnValue: string) => void;
}

/**
 * The state and behavior of a modal `<dialog>`, shared by `<Modal>` and `<Drawer>`.
 * Each subclass supplies its own template, so that it can yield the element
 * under its own name.
 */
export abstract class ModalDialogBase<
  S extends { Args: ModalDialogArgs; Blocks: object },
> extends Component<S> {
  /**
   * The component name used in development assertion messages.
   */
  protected abstract readonly componentName: string;

  // eslint-disable-next-line @typescript-eslint/no-unsafe-call
  @localCopy("args.open") declare _isOpen: boolean;

  get isOpen() {
    /**
     * Always fallback to false (closed)
     */
    return this._isOpen ?? false;
  }
  set isOpen(val: boolean) {
    this._isOpen = val;
  }

  #lastIsOpen = false;
  refocus = eModifier((element) => {
    assert(`focusOnClose is only valid on a HTMLElement`, element instanceof HTMLElement);

    if (!this.isOpen && this.#lastIsOpen) {
      element.focus();
    }

    this.#lastIsOpen = this.isOpen;
  });

  @tracked declare dialogElement: HTMLDialogElement | undefined;

  register = eModifier<RegisterSignature>((element, _, { open }) => {
    /** The `open` attribute shows a non-modal dialog, only `showModal` is modal. */
    if (open && !element.open) {
      element.showModal();
    } else if (open === false && element.open) {
      element.close();
    }

    /**
     * This is very sad.
     *
     * But we need the element to be 'root state'
     * so that when we read things like "isOpen",
     * when the dialog is finally rendered, all the
     * downstream properties render.
     *
     * This has to be an async / delayed a bit, so that
     * the tracking frame can exit, and we don't infinite loop
     */
    void (async () => {
      await Promise.resolve();

      this.dialogElement = element;
    })();
  });

  /**
   * Closes the dialog -- this will throw an error in development if the dialog element was not rendered
   */
  close = () => {
    assert(
      `Cannot call \`close\` on <${this.componentName}> without rendering the dialog element.`,
      this.dialogElement,
    );

    /**
     * If the element is already closed, don't run all this again
     */
    if (!this.dialogElement.hasAttribute("open")) {
      return;
    }

    /**
     * removes the `open` attribute
     * handleClose will be called because the dialog has bound the `close` event.
     */
    this.dialogElement.close();
  };

  /**
   * @internal
   *
   * handles the <dialog> element's native close behavior.
   * listened to via addEventListener('close', ...);
   */
  handleClose = () => {
    assert(
      `Cannot call \`handleClose\` on <${this.componentName}> without rendering the dialog element. This is likely a bug in ember-primitives. Please open an issue <3`,
      this.dialogElement,
    );

    this.isOpen = false;
    this.args.onClose?.(this.dialogElement.returnValue);
    /**
     * the return value ends up staying... which is annoying
     */
    this.dialogElement.returnValue = "";
  };

  /**
   * Opens the dialog -- this will throw an error in development if the dialog element was not rendered
   */
  open = () => {
    assert(
      `Cannot call \`open\` on <${this.componentName}> without rendering the dialog element.`,
      this.dialogElement,
    );

    /**
     * If the element is already open, don't run all this again
     */
    if (this.dialogElement.hasAttribute("open")) {
      return;
    }

    /**
     * adds the `open` attribute
     */
    this.dialogElement.showModal();
    this.isOpen = true;
  };
}
