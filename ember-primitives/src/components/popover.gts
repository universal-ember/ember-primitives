import { hash } from "@ember/helper";

import { element } from "ember-element-helper";
import { modifier as eModifier } from "ember-modifier";

import { FloatingUI } from "../floating-ui.ts";
import { FLOATING_ANCHOR, REFERENCE_ANCHOR } from "../floating-ui/position.ts";

import type { Signature as FloatingUiComponentSignature } from "../floating-ui/component.gts";
import type { Signature as HookSignature } from "../floating-ui/modifier.ts";
import type { TOC } from "@ember/component/template-only";
import type { ModifierLike, WithBoundArgs } from "@glint/template";

export interface Signature {
  Args: {
    /**
     * Controls when and where the popover flips.
     *
     * `elementContext` defaults to `'both'`, so the popover flips when it overflows
     * the viewport, and when a scroll container clips its reference element.
     *
     * This argument is forwarded to the `<FloatingUI>` component.
     */
    flipOptions?: HookSignature["Args"]["Named"]["flipOptions"];
    /**
     * The distance between the popover and its reference element.
     *
     * This argument is forwarded to the `<FloatingUI>` component.
     */
    offsetOptions?: HookSignature["Args"]["Named"]["offsetOptions"];
    /**
     * Where to place the popover. The default is 'bottom'.
     *
     * Possible values are
     * - top
     * - bottom
     * - right
     * - left
     *
     * And may optionally have `-start` or `-end` added to adjust position along the side.
     *
     * This argument is forwarded to the `<FloatingUI>` component.
     */
    placement?: `${"top" | "bottom" | "left" | "right"}${"" | "-start" | "-end"}`;
    /**
     * Controls the distance to keep from the viewport edges.
     *
     * This argument is forwarded to the `<FloatingUI>` component.
     */
    shiftOptions?: HookSignature["Args"]["Named"]["shiftOptions"];
    /**
     * CSS position property, either `fixed` or `absolute`.
     *
     * This argument is forwarded to the `<FloatingUI>` component.
     */
    strategy?: HookSignature["Args"]["Named"]["strategy"];
  };
  Blocks: {
    default: [
      {
        reference: FloatingUiComponentSignature["Blocks"]["default"][0];
        setReference: FloatingUiComponentSignature["Blocks"]["default"][2]["setReference"];
        Content: WithBoundArgs<typeof Content, "floating">;
        arrow: ModifierLike<{ Element: HTMLElement }>;
      },
    ];
  };
}

const showPopover = eModifier<{ Element: Element }>((element) => {
  const el = element as HTMLElement;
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
      /* already hidden */
    }
  };
});

function getElementTag(tagName: undefined | string) {
  return tagName || "div";
}

/**
 * Content uses `popover="manual"` + `showPopover()` to promote
 * the element to the browser's top layer. This escapes all ancestor
 * overflow clipping and stacking contexts — the same guarantee that
 * portalling provided, but using the browser's native mechanism.
 */
const Content: TOC<{
  Element: HTMLDivElement;
  Args: {
    floating: ModifierLike<{ Element: HTMLElement }>;
    /**
     * By default the popover content is wrapped in a div.
     * You may change this by supplying the name of an element here.
     *
     * For example:
     * ```gjs
     * <Popover as |p|>
     *  <p.Content @as="dialog">
     *    this is now focus trapped
     *  </p.Content>
     * </Popover>
     * ```
     */
    as?: string;
  };
  Blocks: { default: [] };
}> = <template>
  {{#let (element (getElementTag @as)) as |El|}}
    {{! @glint-ignore
          https://github.com/tildeio/ember-element-helper/issues/91
          https://github.com/typed-ember/glint/issues/610
    }}
    <El popover="manual" {{showPopover}} {{@floating}} ...attributes>
      {{yield}}
    </El>
  {{/let}}
</template>;

function arrowInset(start: string, center: string, end: string) {
  const floating = `var(${FLOATING_ANCHOR})`;
  const reference = `var(${REFERENCE_ANCHOR})`;

  return `clamp(anchor(${floating} ${start}), anchor(${reference} ${center}), anchor(${floating} ${end}))`;
}

/**
 * The reference is outside of the popover on the side that faces it.
 * So the center of the reference, clamped to the edges of the popover,
 * is the point on the edge that faces the reference, for every placement.
 *
 * This is `fixed`, because `absolute` makes the popover the containing block,
 * and an element can only anchor to what is inside of its containing block.
 *
 * Browsers only track scrolling for the `position-anchor` of an element.
 */
const arrow = eModifier<{ Element: HTMLElement }>((element) => {
  element.style.setProperty("position-anchor", `var(${REFERENCE_ANCHOR})`);

  Object.assign(element.style, {
    position: "fixed",
    translate: "-50% -50%",
    right: "auto",
    bottom: "auto",
    left: arrowInset("left", "center", "right"),
    top: arrowInset("top", "center", "bottom"),
  });
});

function flipOptions(options: HookSignature["Args"]["Named"]["flipOptions"]) {
  return {
    elementContext: "both" as const,
    ...options,
  };
}

export const Popover: TOC<Signature> = <template>
  <FloatingUI
    @placement={{@placement}}
    @strategy={{@strategy}}
    @flipOptions={{flipOptions @flipOptions}}
    @shiftOptions={{@shiftOptions}}
    @offsetOptions={{@offsetOptions}}
    as |reference floating extra|
  >
    {{yield
      (hash
        reference=reference
        setReference=extra.setReference
        Content=(component Content floating=floating)
        arrow=arrow
      )
    }}
  </FloatingUI>
</template>;

export default Popover;
