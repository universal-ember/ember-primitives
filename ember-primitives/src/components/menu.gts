import Component from "@glimmer/component";
import { registerDestructor } from "@ember/destroyable";
import { hash } from "@ember/helper";
import { on } from "@ember/modifier";
import { guidFor } from "@ember/object/internals";

import Modifier, { type ArgsFor, modifier as eModifier } from "ember-modifier";
import { cell } from "ember-resources";
import { getTabster, getTabsterAttribute, MoverDirections, setTabsterAttribute } from "tabster";

import { Link, type Signature as LinkSignature } from "./link.gts";
import { Popover, type Signature as PopoverSignature } from "./popover.gts";

import type { TOC } from "@ember/component/template-only";
import type Owner from "@ember/owner";
import type { WithBoundArgs } from "@glint/template";

type Cell<V> = ReturnType<typeof cell<V>>;
type LinkArgs = LinkSignature["Args"];
type PopoverArgs = PopoverSignature["Args"];
type PopoverBlockParams = PopoverSignature["Blocks"]["default"][0];

const TABSTER_CONFIG_CONTENT = getTabsterAttribute(
  {
    mover: {
      direction: MoverDirections.Both,
      cyclic: true,
    },
    deloser: {},
  },
  true,
);

const TABSTER_CONFIG_TRIGGER = {
  deloser: {},
};

export interface Signature {
  Args: PopoverArgs;
  Blocks: {
    default: [
      {
        arrow: PopoverBlockParams["arrow"];
        trigger: WithBoundArgs<
          typeof trigger,
          "triggerElement" | "contentId" | "isOpen" | "setReference"
        >;
        Trigger: WithBoundArgs<typeof Trigger, "triggerModifier">;
        Content: WithBoundArgs<
          typeof Content,
          "triggerElement" | "contentId" | "isOpen" | "PopoverContent"
        >;
        isOpen: boolean;
      },
    ];
  };
}

export interface SeparatorSignature {
  Element: HTMLDivElement;
  Blocks: { default: [] };
}

const Separator: TOC<SeparatorSignature> = <template>
  <div role="separator" ...attributes>
    {{yield}}
  </div>
</template>;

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
function focusOnHover(e: PointerEvent) {
  const item = e.currentTarget;

  if (item instanceof HTMLElement) {
    item?.focus();
  }
}

export interface DisabledItemSignature {
  Element: HTMLButtonElement;
  Blocks: { default: [] };
}

/**
 * Stays focusable and in the arrow-key order, so that screen reader users
 * can find the item and hear that it is unavailable.
 * The `disabled` attribute would remove it from both.
 */
const DisabledItem: TOC<DisabledItemSignature> = <template>
  <button
    type="button"
    role="menuitem"
    aria-disabled="true"
    {{on "pointermove" focusOnHover}}
    ...attributes
  >
    {{yield}}
  </button>
</template>;

interface PrivateItemSignature {
  Element: HTMLButtonElement;
  Args: {
    onSelect?: (event: Event) => void;
    toggle: () => void;
    /**
     * Renders a `DisabledItem` instead.
     * `@onSelect` is not called, and a click does not close the menu.
     */
    disabled?: boolean;
  };
  Blocks: { default: [] };
}

export interface ItemSignature {
  Element: PrivateItemSignature["Element"];
  Args: Omit<PrivateItemSignature["Args"], "toggle">;
  Blocks: PrivateItemSignature["Blocks"];
}

const Item: TOC<PrivateItemSignature> = <template>
  {{#if @disabled}}
    <DisabledItem ...attributes>{{yield}}</DisabledItem>
  {{else}}
    {{! @glint-expect-error }}
    {{#let (if @onSelect (modifier on "click" @onSelect)) as |maybeClick|}}
      <button
        type="button"
        role="menuitem"
        {{! @glint-expect-error }}
        {{maybeClick}}
        {{on "click" @toggle}}
        {{on "pointermove" focusOnHover}}
        ...attributes
      >
        {{yield}}
      </button>
    {{/let}}
  {{/if}}
</template>;

interface LinkItemArgs extends LinkArgs {
  toggle: () => void;
  /**
   * Renders a `DisabledItem` instead, with no link.
   */
  disabled?: boolean;
}

interface PrivateLinkItemSignature {
  /**
   * A `<button>` when `@disabled` is `true`.
   */
  Element: HTMLAnchorElement | HTMLButtonElement;
  Args: LinkItemArgs;
  Blocks: { default: [] };
}

export interface LinkItemSignature {
  Element: PrivateLinkItemSignature["Element"];
  Args: Omit<LinkItemArgs, "toggle">;
  Blocks: PrivateLinkItemSignature["Blocks"];
}

const LinkItem: TOC<PrivateLinkItemSignature> = <template>
  {{#if @disabled}}
    <DisabledItem ...attributes>{{yield}}</DisabledItem>
  {{else}}
    <Link
      role="menuitem"
      @href={{@href}}
      @includeActiveQueryParams={{@includeActiveQueryParams}}
      @activeOnSubPaths={{@activeOnSubPaths}}
      {{on "click" @toggle}}
      {{on "pointermove" focusOnHover}}
      ...attributes
    >
      {{yield}}
    </Link>
  {{/if}}
</template>;

const installContent = eModifier<{
  Element: HTMLElement;
  Args: {
    Named: {
      isOpen: Cell<boolean>;
      triggerElement: Cell<HTMLElement>;
    };
  };
}>((element, _: [], { isOpen, triggerElement }) => {
  // Focus first focusable element when the popover opens.
  // The toggle event fires natively after showPopover() completes.
  // https://developer.mozilla.org/en-US/docs/Web/API/HTMLElement/toggle_event
  function onToggle(e: ToggleEvent) {
    if (e.newState !== "open") return;

    const tabster = getTabster(window);
    const firstFocusable = tabster?.focusable.findFirst({
      container: element,
    });

    firstFocusable?.focus();
  }

  element.addEventListener("toggle", onToggle as EventListener);

  // listen for "outside" clicks
  function onDocumentClick(e: MouseEvent) {
    if (
      isOpen.current &&
      e.target &&
      !element.contains(e.target as HTMLElement) &&
      !triggerElement.current?.contains(e.target as HTMLElement)
    ) {
      isOpen.current = false;
    }
  }

  // listen for the escape key
  function onDocumentKeydown(e: KeyboardEvent) {
    if (isOpen.current && e.key === "Escape") {
      /** Otherwise the same key press also closes a `<dialog>` around the menu. */
      e.preventDefault();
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
  function onFocusout(e: FocusEvent) {
    const next = e.relatedTarget as Node | null;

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
    element.removeEventListener("toggle", onToggle as EventListener);
    document.removeEventListener("click", onDocumentClick);
    document.removeEventListener("keydown", onDocumentKeydown);
    document.removeEventListener("mouseup", onDocumentMouseup);
    trigger?.removeEventListener("mousedown", onTriggerMousedown);
    element.removeEventListener("focusout", onFocusout);
  };
});

interface PrivateContentSignature {
  Element: HTMLDivElement;
  Args: {
    triggerElement: Cell<HTMLElement>;
    contentId: string;
    isOpen: Cell<boolean>;
    PopoverContent: PopoverBlockParams["Content"];
  };
  Blocks: {
    default: [
      {
        Item: WithBoundArgs<typeof Item, "toggle">;
        DisabledItem: typeof DisabledItem;
        LinkItem: WithBoundArgs<typeof LinkItem, "toggle">;
        Separator: typeof Separator;
      },
    ];
  };
}

export interface ContentSignature {
  Element: PrivateContentSignature["Element"];
  Blocks: PrivateContentSignature["Blocks"];
}

const Content: TOC<PrivateContentSignature> = <template>
  {{#if @isOpen.current}}
    <@PopoverContent
      id={{@contentId}}
      role="menu"
      aria-labelledby={{@triggerElement.current.id}}
      data-tabster={{TABSTER_CONFIG_CONTENT}}
      tabindex="0"
      {{installContent isOpen=@isOpen triggerElement=@triggerElement}}
      ...attributes
    >
      {{yield
        (hash
          Item=(component Item toggle=@isOpen.toggle)
          DisabledItem=DisabledItem
          LinkItem=(component LinkItem toggle=@isOpen.toggle)
          Separator=Separator
        )
      }}
    </@PopoverContent>
  {{/if}}
</template>;

interface PrivateTriggerModifierSignature {
  Element: HTMLElement;
  Args: {
    Named: {
      triggerElement: Cell<HTMLElement>;
      isOpen: Cell<boolean>;
      contentId: string;
      setReference: PopoverBlockParams["setReference"];
      stopPropagation?: boolean;
      preventDefault?: boolean;
    };
  };
}

export interface TriggerModifierSignature {
  Element: PrivateTriggerModifierSignature["Element"];
}

/**
 * Opening and closing only updates the open state attributes.
 * The click listener, the id, and the floating-ui reference are set up once per element,
 * because `setReference` rebuilds the floating modifier and restarts its `autoUpdate`.
 */
class TriggerModifier extends Modifier<PrivateTriggerModifierSignature> {
  #element?: HTMLElement;
  #named?: PrivateTriggerModifierSignature["Args"]["Named"];

  #onClick = (event: MouseEvent) => {
    if (!this.#named) return;

    const { stopPropagation, preventDefault, isOpen } = this.#named;

    if (stopPropagation) {
      event.stopPropagation();
    }

    if (preventDefault) {
      event.preventDefault();
    }

    isOpen.toggle();
  };

  constructor(owner: Owner, args: ArgsFor<PrivateTriggerModifierSignature>) {
    super(owner, args);

    registerDestructor(this, () => {
      this.#element?.removeEventListener("click", this.#onClick);
    });
  }

  modify(element: HTMLElement, _: [], named: PrivateTriggerModifierSignature["Args"]["Named"]) {
    this.#named = named;

    const { triggerElement, isOpen, contentId, setReference } = named;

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

interface PrivateTriggerSignature {
  Element: HTMLButtonElement;
  Args: {
    triggerModifier: WithBoundArgs<
      typeof trigger,
      "triggerElement" | "contentId" | "isOpen" | "setReference"
    >;
    stopPropagation?: boolean;
    preventDefault?: boolean;
  };
  Blocks: { default: [] };
}

export interface TriggerSignature {
  Element: PrivateTriggerSignature["Element"];
  Blocks: PrivateTriggerSignature["Blocks"];
}

const Trigger: TOC<PrivateTriggerSignature> = <template>
  <button
    type="button"
    {{@triggerModifier stopPropagation=@stopPropagation preventDefault=@preventDefault}}
    ...attributes
  >
    {{yield}}
  </button>
</template>;

const IsOpen = () => cell<boolean>(false);
const TriggerElement = () => cell<HTMLElement>();

export class Menu extends Component<Signature> {
  contentId = guidFor(this);

  <template>
    {{#let (IsOpen) (TriggerElement) as |isOpen triggerEl|}}
      <Popover
        @flipOptions={{@flipOptions}}
        @middleware={{@middleware}}
        @offsetOptions={{@offsetOptions}}
        @placement={{@placement}}
        @shiftOptions={{@shiftOptions}}
        @strategy={{@strategy}}
        as |p|
      >
        {{#let
          (modifier
            trigger
            triggerElement=triggerEl
            isOpen=isOpen
            contentId=this.contentId
            setReference=p.setReference
          )
          as |triggerModifier|
        }}
          {{yield
            (hash
              trigger=triggerModifier
              Trigger=(component Trigger triggerModifier=triggerModifier)
              Content=(component
                Content
                PopoverContent=p.Content
                isOpen=isOpen
                triggerElement=triggerEl
                contentId=this.contentId
              )
              arrow=p.arrow
              isOpen=isOpen.current
            )
          }}
        {{/let}}
      </Popover>
    {{/let}}
  </template>
}

export default Menu;
