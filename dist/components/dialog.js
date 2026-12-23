import Component from '@glimmer/component';
import { hash } from '@ember/helper';
import { modifier } from 'ember-modifier';
import { M as ModalDialogBase, D as DialogElement } from '../modal-dialog-DGzAECjK.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';

class ModalDialog extends ModalDialogBase {
  componentName = "Dialog";
  static {
    setComponentTemplate(precompileTemplate("{{yield (hash isOpen=this.isOpen open=this.open close=this.close focusOnClose=this.refocus Dialog=(component DialogElement open=@open onClose=this.handleClose register=this.register))}}", {
      strictMode: true,
      scope: () => ({
        hash,
        DialogElement
      })
    }), this);
  }
}
/**
 * A modal `<dialog>` around whatever you put in it, and the two things needed
 * to drive it.
 *
 * ```gjs
 * <Dialog as |d|>
 *   <CommandPalette @onSelect={{d.close}} @onOpen={{d.open}} @hotkey="mod+k" />
 * </Dialog>
 * ```
 *
 * The element is here, so a trigger cannot be: whatever opens this either
 * lives inside it, or is a key combination. For a dialog opened by a button
 * beside it, use `<Modal>`, which hands you the element to place.
 *
 * <kbd>Escape</kbd> closes it and focus returns to whatever opened it, which
 * is the `<dialog>` element's own behaviour. Set `closedby` to change which
 * actions dismiss it.
 */
class Dialog extends Component {
  /**
  * A plain field rather than tracked state: it is read when somebody calls
  * `open` or `close`, never while rendering, so nothing has to settle in a
  * second pass.
  */
  #element;
  register = modifier(element => {
    this.#element = element;
    return () => {
      this.#element = undefined;
    };
  });
  /**
  * `showModal` on an open dialog, and `close` on a closed one, are both
  * no-ops per spec, so neither needs guarding here.
  */
  open = () => {
    this.#element?.showModal();
  };
  close = () => {
    this.#element?.close();
  };
  static {
    setComponentTemplate(precompileTemplate("<dialog {{this.register}} ...attributes>\n  {{yield (hash open=this.open close=this.close)}}\n</dialog>", {
      strictMode: true,
      scope: () => ({
        hash
      })
    }), this);
  }
}
const Modal = ModalDialog;

export { Dialog, Modal, ModalDialog as default };
//# sourceMappingURL=dialog.js.map
