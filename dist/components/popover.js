import { hash } from '@ember/helper';
import { arrow } from '@floating-ui/dom';
import { element } from 'ember-element-helper';
import { modifier } from 'ember-modifier';
import { cell } from 'ember-resources';
import { F as FloatingUI, U as USE_ANCHOR_POSITIONING, b as applyArrow } from '../component-iRu82zdZ.js';
import '@ember/debug';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import templateOnly from '@ember/component/template-only';

const showPopover = modifier(element => {
  const el = element;
  let removed = false;
  // Reset [popover] UA overflow default that clips arrows positioned outside
  el.style.setProperty("overflow", "visible");
  const show = () => {
    if (removed) return;
    // Don't promote to top layer if already inside a popover — the parent
    // popover already handles layering. Adding both to the top layer causes
    // stacking issues where the parent renders on top of the child.
    if (el.parentElement?.closest("[popover]")) {
      el.removeAttribute("popover");
      // <dialog> elements are hidden by default — ensure they're visible
      // when opting out of the top layer.
      if (el instanceof HTMLDialogElement) {
        el.setAttribute("open", "");
      }
    } else if (el.isConnected) {
      el.showPopover();
    }
  };
  /**
  * Content can render into an element that joins the document later in the
  * same render, such as an `{{#in-element}}` target that a later modifier
  * attaches. The browser refuses to show a popover outside the document,
  * and the parent popover check needs the real ancestors, so wait for it.
  */
  if (el.isConnected) {
    show();
  } else {
    queueMicrotask(show);
  }
  return () => {
    removed = true;
    try {
      el.hidePopover();
    } catch {
      /* already hidden */}
  };
});
function getElementTag(tagName) {
  return tagName || "div";
}
/**
 * Content uses `popover="manual"` + `showPopover()` to promote
 * the element to the browser's top layer. This escapes all ancestor
 * overflow clipping and stacking contexts — the same guarantee that
 * portalling provided, but using the browser's native mechanism.
 */
const Content = setComponentTemplate(precompileTemplate("{{#let (element (getElementTag @as)) as |El|}}\n  {{!-- @glint-ignore\n        https://github.com/tildeio/ember-element-helper/issues/91\n        https://github.com/typed-ember/glint/issues/610\n  --}}\n  <El popover=\"manual\" {{showPopover}} {{@floating}} ...attributes>\n    {{yield}}\n  </El>\n{{/let}}", {
  strictMode: true,
  scope: () => ({
    element,
    getElementTag,
    showPopover
  })
}), templateOnly());
const arrowSides = {
  top: "bottom",
  right: "left",
  bottom: "top",
  left: "right"
};
const attachArrow = /* @__PURE__ */modifier((element, _, named) => {
  if (element === named.arrowElement.current) {
    if (!named.data) return;
    if (!named.data.middlewareData) return;
    const {
      arrow
    } = named.data.middlewareData;
    const {
      placement
    } = named.data;
    if (!arrow) return;
    if (!placement) return;
    const {
      x: arrowX,
      y: arrowY
    } = arrow;
    const otherSide = placement.split("-")[0];
    const staticSide = arrowSides[otherSide];
    Object.assign(named.arrowElement.current.style, {
      left: arrowX != null ? `${arrowX}px` : "",
      top: arrowY != null ? `${arrowY}px` : "",
      right: "",
      bottom: "",
      [staticSide]: "-4px"
    });
    return;
  }
  void (async () => {
    await Promise.resolve();
    named.arrowElement.set(element);
  })();
});
/**
 * With CSS anchor positioning, the arrow places itself, and needs no Floating UI middleware.
 */
const anchoredArrow = /* @__PURE__ */modifier(element => applyArrow(element));
/**
 * These are module-level choices, so that a build with the flag does not include Floating UI.
 */
const arrowModifier = USE_ANCHOR_POSITIONING ? anchoredArrow : attachArrow;
const ArrowElement = () => cell();
function maybeAddArrow(middleware, element) {
  const result = [...(middleware || [])];
  if (element) {
    result.push(arrow({
      element
    }));
  }
  return result;
}
const middlewareWithArrow = USE_ANCHOR_POSITIONING ? middleware => middleware : maybeAddArrow;
function flipOptions(options) {
  return {
    elementContext: "both",
    ...options
  };
}
const Popover = setComponentTemplate(precompileTemplate("{{#let (ArrowElement) as |arrowElement|}}\n  <FloatingUI @placement={{@placement}} @strategy={{@strategy}} @middleware={{middlewareWithArrow @middleware arrowElement.current}} @flipOptions={{flipOptions @flipOptions}} @shiftOptions={{@shiftOptions}} @offsetOptions={{@offsetOptions}} as |reference floating extra|>\n    {{yield (hash reference=reference setReference=extra.setReference Content=(component Content floating=floating) data=extra.data arrow=(modifier arrowModifier arrowElement=arrowElement data=extra.data))}}\n  </FloatingUI>\n{{/let}}", {
  strictMode: true,
  scope: () => ({
    ArrowElement,
    FloatingUI,
    middlewareWithArrow,
    flipOptions,
    hash,
    Content,
    arrowModifier
  })
}), templateOnly());

export { Popover, Popover as default };
//# sourceMappingURL=popover.js.map
