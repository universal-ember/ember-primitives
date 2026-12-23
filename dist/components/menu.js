import Component from '@glimmer/component';
import { registerDestructor } from '@ember/destroyable';
import { hash } from '@ember/helper';
import { on } from '@ember/modifier';
import { guidFor } from '@ember/object/internals';
import Modifier, { modifier } from 'ember-modifier';
import { cell } from 'ember-resources';
import { getTabsterAttribute, MoverDirections, getTabster, setTabsterAttribute } from 'tabster';
import { Link } from './link.js';
import { Popover } from './popover.js';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

const TABSTER_CONFIG_CONTENT = getTabsterAttribute({
  mover: {
    direction: MoverDirections.Both,
    cyclic: true
  },
  deloser: {}
}, true);
const TABSTER_CONFIG_TRIGGER = {
  deloser: {}
};
const Separator = setComponentTemplate(precompileTemplate("<div role=\"separator\" ...attributes>\n  {{yield}}\n</div>", {
  strictMode: true
}), templateOnly());
/**
 * We focus items on `pointerMove` to achieve the following:
 *
 * - Mouse over an item (it focuses)
 * - Leave mouse where it is and use keyboard to focus a different item
 * - Wiggle mouse without it leaving previously focused item
 * - Previously focused item should re-focus
 *
 * If we used `mouseOver`/`mouseEnter` it would not re-focus when the mouse
 * wiggles. This is to match native menu implementation.
 */
function focusOnHover(e) {
  const item = e.currentTarget;
  if (item instanceof HTMLElement) {
    item?.focus();
  }
}
/**
 * Stays focusable and in the arrow-key order, so that screen reader users
 * can find the item and hear that it is unavailable.
 * The `disabled` attribute would remove it from both.
 */
const DisabledItem = setComponentTemplate(precompileTemplate("<button type=\"button\" role=\"menuitem\" aria-disabled=\"true\" {{on \"pointermove\" focusOnHover}} ...attributes>\n  {{yield}}\n</button>", {
  strictMode: true,
  scope: () => ({
    on,
    focusOnHover
  })
}), templateOnly());
const Item = setComponentTemplate(precompileTemplate("{{#if @disabled}}\n  <DisabledItem ...attributes>{{yield}}</DisabledItem>\n{{else}}\n  {{!-- @glint-expect-error --}}\n  {{#let (if @onSelect (modifier on \"click\" @onSelect)) as |maybeClick|}}\n    <button type=\"button\" role=\"menuitem\" {{!-- @glint-expect-error --}} {{maybeClick}} {{on \"click\" @toggle}} {{on \"pointermove\" focusOnHover}} ...attributes>\n      {{yield}}\n    </button>\n  {{/let}}\n{{/if}}", {
  strictMode: true,
  scope: () => ({
    DisabledItem,
    on,
    focusOnHover
  })
}), templateOnly());
const LinkItem = setComponentTemplate(precompileTemplate("{{#if @disabled}}\n  <DisabledItem ...attributes>{{yield}}</DisabledItem>\n{{else}}\n  <Link role=\"menuitem\" @href={{@href}} @includeActiveQueryParams={{@includeActiveQueryParams}} @activeOnSubPaths={{@activeOnSubPaths}} {{on \"click\" @toggle}} {{on \"pointermove\" focusOnHover}} ...attributes>\n    {{yield}}\n  </Link>\n{{/if}}", {
  strictMode: true,
  scope: () => ({
    DisabledItem,
    Link,
    on,
    focusOnHover
  })
}), templateOnly());
const installContent = modifier((element, _, {
  isOpen,
  triggerElement
}) => {
  // Focus first focusable element when the popover opens.
  // The toggle event fires natively after showPopover() completes.
  // https://developer.mozilla.org/en-US/docs/Web/API/HTMLElement/toggle_event
  function onToggle(e) {
    if (e.newState !== "open") return;
    const tabster = getTabster(window);
    const firstFocusable = tabster?.focusable.findFirst({
      container: element
    });
    firstFocusable?.focus();
  }
  element.addEventListener("toggle", onToggle);
  // listen for "outside" clicks
  function onDocumentClick(e) {
    if (isOpen.current && e.target && !element.contains(e.target) && !triggerElement.current?.contains(e.target)) {
      isOpen.current = false;
    }
  }
  // listen for the escape key
  function onDocumentKeydown(e) {
    if (isOpen.current && e.key === "Escape") {
      /** Otherwise the same key press also closes a `<dialog>` around the menu. */e.preventDefault();
      isOpen.current = false;
    }
  }
  /**
  * A press on the trigger moves focus to it before the click toggles the menu.
  * The click must do the closing, or it opens the menu again.
  */
  let pressingTrigger = false;
  function onTriggerMousedown() {
    pressingTrigger = true;
  }
  function onDocumentMouseup() {
    pressingTrigger = false;
  }
  /**
  * Focus that leaves the menu closes it, as Tab and Shift+Tab do in the APG menu pattern.
  * Tabster moves focus on Tab and stops the keydown event, so a key listener does not see it.
  */
  function onFocusout(e) {
    const next = e.relatedTarget;
    if (!isOpen.current || !next || element.contains(next)) return;
    if (pressingTrigger && triggerElement.current?.contains(next)) return;
    isOpen.current = false;
  }
  const trigger = triggerElement.current;
  document.addEventListener("click", onDocumentClick);
  document.addEventListener("keydown", onDocumentKeydown);
  document.addEventListener("mouseup", onDocumentMouseup);
  trigger?.addEventListener("mousedown", onTriggerMousedown);
  element.addEventListener("focusout", onFocusout);
  return () => {
    element.removeEventListener("toggle", onToggle);
    document.removeEventListener("click", onDocumentClick);
    document.removeEventListener("keydown", onDocumentKeydown);
    document.removeEventListener("mouseup", onDocumentMouseup);
    trigger?.removeEventListener("mousedown", onTriggerMousedown);
    element.removeEventListener("focusout", onFocusout);
  };
});
const Content = setComponentTemplate(precompileTemplate("{{#if @isOpen.current}}\n  <@PopoverContent id={{@contentId}} role=\"menu\" aria-labelledby={{@triggerElement.current.id}} data-tabster={{TABSTER_CONFIG_CONTENT}} tabindex=\"0\" {{installContent isOpen=@isOpen triggerElement=@triggerElement}} ...attributes>\n    {{yield (hash Item=(component Item toggle=@isOpen.toggle) DisabledItem=DisabledItem LinkItem=(component LinkItem toggle=@isOpen.toggle) Separator=Separator)}}\n  </@PopoverContent>\n{{/if}}", {
  strictMode: true,
  scope: () => ({
    TABSTER_CONFIG_CONTENT,
    installContent,
    hash,
    Item,
    DisabledItem,
    LinkItem,
    Separator
  })
}), templateOnly());
/**
 * Opening and closing only updates the open state attributes.
 * The click listener, the id, and the floating-ui reference are set up once per element,
 * because `setReference` rebuilds the floating modifier and restarts its `autoUpdate`.
 */
class TriggerModifier extends Modifier {
  #element;
  #named;
  #onClick = event => {
    if (!this.#named) return;
    const {
      stopPropagation,
      preventDefault,
      isOpen
    } = this.#named;
    if (stopPropagation) {
      event.stopPropagation();
    }
    if (preventDefault) {
      event.preventDefault();
    }
    isOpen.toggle();
  };
  constructor(owner, args) {
    super(owner, args);
    registerDestructor(this, () => {
      this.#element?.removeEventListener("click", this.#onClick);
    });
  }
  modify(element, _, named) {
    this.#named = named;
    const {
      triggerElement,
      isOpen,
      contentId,
      setReference
    } = named;
    if (this.#element !== element) {
      this.#element?.removeEventListener("click", this.#onClick);
      this.#element = element;
      element.setAttribute("aria-haspopup", "menu");
      setTabsterAttribute(element, TABSTER_CONFIG_TRIGGER);
      element.addEventListener("click", this.#onClick);
      if (!element.id) {
        element.id = `${contentId}__trigger`;
      }
      triggerElement.current = element;
      setReference(element);
    }
    if (isOpen.current) {
      element.setAttribute("aria-controls", contentId);
      element.setAttribute("aria-expanded", "true");
    } else {
      element.removeAttribute("aria-controls");
      element.setAttribute("aria-expanded", "false");
    }
  }
}
const trigger = TriggerModifier;
const Trigger = setComponentTemplate(precompileTemplate("<button type=\"button\" {{@triggerModifier stopPropagation=@stopPropagation preventDefault=@preventDefault}} ...attributes>\n  {{yield}}\n</button>", {
  strictMode: true
}), templateOnly());
const IsOpen = () => cell(false);
const TriggerElement = () => cell();
class Menu extends Component {
  contentId = guidFor(this);
  static {
    setComponentTemplate(precompileTemplate("{{#let (IsOpen) (TriggerElement) as |isOpen triggerEl|}}\n  <Popover @flipOptions={{@flipOptions}} @middleware={{@middleware}} @offsetOptions={{@offsetOptions}} @placement={{@placement}} @shiftOptions={{@shiftOptions}} @strategy={{@strategy}} as |p|>\n    {{#let (modifier trigger triggerElement=triggerEl isOpen=isOpen contentId=this.contentId setReference=p.setReference) as |triggerModifier|}}\n      {{yield (hash trigger=triggerModifier Trigger=(component Trigger triggerModifier=triggerModifier) Content=(component Content PopoverContent=p.Content isOpen=isOpen triggerElement=triggerEl contentId=this.contentId) arrow=p.arrow isOpen=isOpen.current)}}\n    {{/let}}\n  </Popover>\n{{/let}}", {
      strictMode: true,
      scope: () => ({
        IsOpen,
        TriggerElement,
        Popover,
        trigger,
        hash,
        Trigger,
        Content
      })
    }), this);
  }
}

export { Menu, Menu as default };
//# sourceMappingURL=menu.js.map
