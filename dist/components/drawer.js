import { hash } from '@ember/helper';
import { M as ModalDialogBase, D as DialogElement } from '../modal-dialog-DGzAECjK.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';

class DrawerDialog extends ModalDialogBase {
  componentName = "Drawer";
  /**
  * The `<dialog>` element under the name this class has always exposed it as.
  */
  get drawerElement() {
    return this.dialogElement;
  }
  static {
    setComponentTemplate(precompileTemplate("{{yield (hash isOpen=this.isOpen open=this.open close=this.close focusOnClose=this.refocus Drawer=(component DialogElement open=@open onClose=this.handleClose register=this.register))}}", {
      strictMode: true,
      scope: () => ({
        hash,
        DialogElement
      })
    }), this);
  }
}
const Drawer = DrawerDialog;

export { Drawer, DrawerDialog as default };
//# sourceMappingURL=drawer.js.map
