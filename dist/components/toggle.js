import { fn } from '@ember/helper';
import { on } from '@ember/modifier';
import { cell } from 'ember-resources';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

// import Component from '@glimmer/component';

function isPressed(pressed, value, isPressed) {
  if (value === undefined) return Boolean(pressed);
  if (!isPressed) return Boolean(pressed);
  return isPressed(value);
}
function toggle(pressed, onChange, value) {
  pressed.toggle();
  onChange?.(value, pressed.current);
}
const Toggle = setComponentTemplate(precompileTemplate("{{#let (cell (isPressed @pressed @value @isPressed)) as |pressed|}}\n  <button type=\"button\" aria-pressed=\"{{pressed.current}}\" {{on \"click\" (fn toggle pressed @onChange @value)}} ...attributes>\n    {{yield pressed.current}}\n  </button>\n{{/let}}", {
  strictMode: true,
  scope: () => ({
    cell,
    isPressed,
    on,
    fn,
    toggle
  })
}), templateOnly());

export { Toggle, Toggle as default };
//# sourceMappingURL=toggle.js.map
