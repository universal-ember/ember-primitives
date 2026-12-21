import "./resizable.css";

import Component from "@glimmer/component";
import { on } from "@ember/modifier";

import { modifier } from "ember-modifier";

import { Consume, Provide } from "../dom-context.gts";
import { GroupState, onCollapsedChange } from "./resizable/state.ts";

import type { Orientation } from "./resizable/state.ts";
import type { TOC } from "@ember/component/template-only";

export type { Orientation };

export interface PanelSignature {
  Element: HTMLDivElement;
  Args: {
    /**
     * The smallest size this panel may be resized to.
     * A number is a percent of the group. A string such as `"240px"` is a size in pixels,
     * which the panel keeps also when the window gets smaller.
     *
     * Defaults to 0.
     */
    minSize?: number | `${number}px`;
    /**
     * The largest size (in % of the group) this panel may be resized to.
     * Defaults to 100.
     */
    maxSize?: number;
    /**
     * The initial size (in % of the group).
     * Panels without a size share the remaining space equally.
     */
    size?: number;
    /**
     * When true, pressing Enter on the handle after this panel
     * collapses the panel to 0 (and restores it on the next press),
     * and dragging well past `@minSize` snaps it closed.
     *
     * While collapsed, the panel has a `data-collapsed` attribute.
     */
    collapsible?: boolean;
    /**
     * Collapses (`true`) or restores (`false`) a `@collapsible` panel,
     * as Enter on its handle does. Use it for a button that shows and hides a sidebar.
     *
     * Any panel can use it, not only the one before a handle:
     * the panel after it takes the space, or the one before it when it is the last panel.
     * Only a change of the value does something, so Enter and drags still work.
     */
    collapsed?: boolean;
    /**
     * Called when a user collapses or restores the panel with Enter or a drag.
     * Not called for a change of `@collapsed`.
     */
    onCollapsedChange?: (collapsed: boolean) => void;
  };
  Blocks: {
    default: [];
  };
}

/**
 * A resizable region within a `<Resizable>` group.
 *
 * Panels declare their constraints as data attributes, so the group
 * discovers them with DOM queries -- there is no registration, and a
 * Panel may contain another `<Resizable>` to nest layouts.
 */
let panelId = 0;

function nextPanelId(): string {
  return `ember-primitives__resizable__panel--${panelId++}`;
}

function percentOf(size: number | string | undefined): number | undefined {
  return typeof size === "number" ? size : undefined;
}

function pixelsOf(size: number | string | undefined): string | undefined {
  return typeof size === "string" ? size : undefined;
}

/**
 * The last `@collapsed` value of each panel.
 * A render with the same value does not undo an Enter or a drag.
 */
const lastCollapsed = new WeakMap<HTMLElement, boolean | undefined>();

const collapse = modifier<{
  Element: HTMLElement;
  Args: {
    Positional: [
      state: GroupState,
      collapsed: boolean | undefined,
      onChange: ((collapsed: boolean) => void) | undefined,
    ];
  };
}>((element, [state, collapsed, onChange]) => {
  onCollapsedChange(element, onChange);

  if (collapsed !== undefined && collapsed !== lastCollapsed.get(element)) {
    state.setCollapsed(element, collapsed);
  }

  lastCollapsed.set(element, collapsed);
});

export const Panel: TOC<PanelSignature> = <template>
  <Consume @key={{GroupState}} as |ctx|>
    <div
      class="ember-primitives__resizable__panel"
      data-min-size={{percentOf @minSize}}
      data-min-length={{pixelsOf @minSize}}
      data-max-size={{@maxSize}}
      data-size={{@size}}
      data-collapsible={{if @collapsible "true"}}
      {{collapse ctx.data @collapsed @onCollapsedChange}}
      ...attributes
      {{! after ...attributes: the id is component-owned (the handles'
          aria-controls depends on it being present and unique) }}
      id={{(nextPanelId)}}
    >
      {{yield}}
    </div>
  </Consume>
</template>;

export interface HandleSignature {
  Element: HTMLDivElement;
  Blocks: {
    default: [];
  };
}

function onPointerDown(state: GroupState) {
  return (event: PointerEvent) => state.startDrag(event.currentTarget as HTMLElement, event);
}

function onKeyDown(state: GroupState) {
  return (event: KeyboardEvent) => state.handleKeyDown(event.currentTarget as HTMLElement, event);
}

/**
 * The draggable (and keyboard-operable) divider between two Panels.
 *
 * Follows the WAI-ARIA window-splitter pattern, and controls the Panel
 * immediately before it. Finds its group via DOM context, so it must be
 * rendered inside a `<Resizable>`.
 *
 * Give each handle an accessible name (e.g. `aria-label="Resize sidebar"`).
 */
export const Handle: TOC<HandleSignature> = <template>
  <Consume @key={{GroupState}} as |ctx|>
    <div
      class="ember-primitives__resizable__handle"
      role="separator"
      tabindex="0"
      data-orientation={{ctx.data.orientation}}
      {{on "pointerdown" (onPointerDown ctx.data)}}
      {{on "keydown" (onKeyDown ctx.data)}}
      ...attributes
    >
      {{yield}}
    </div>
  </Consume>
</template>;

export interface Signature {
  Element: HTMLDivElement;
  Args: {
    /**
     * Which direction the panels are laid out in.
     *
     * `horizontal` (the default) places panels side-by-side (resizing along the x-axis),
     * `vertical` stacks them (resizing along the y-axis).
     *
     * May be changed while rendered; panels keep their sizes.
     */
    orientation?: Orientation;
    /**
     * Called with the panels' sizes (percentages, in document order)
     * whenever the layout changes.
     *
     * Useful for persisting the layout.
     */
    onLayoutChange?: (sizes: number[]) => void;
  };
  Blocks: {
    default: [];
  };
}

/**
 * A group of resizable panels, separated by draggable handles.
 *
 * Render `<Panel>` and `<Handle>` components inside -- they are their
 * own imports, and find the group via DOM context / DOM queries.
 *
 * Groups can be nested (a `<Resizable>` inside a Panel) to build
 * tree-shaped tiling layouts, i3 / tmux style.
 */
export class Resizable extends Component<Signature> {
  state = new GroupState({
    orientation: () => this.args.orientation,
    onLayoutChange: () => this.args.onLayoutChange,
  });

  attach = modifier((element: HTMLElement) => this.state.attach(element));

  <template>
    <div
      class="ember-primitives__resizable"
      data-orientation={{this.state.orientation}}
      {{this.attach}}
      ...attributes
    >
      <Provide @data={{this.state}} @key={{GroupState}}>
        {{yield}}
      </Provide>
    </div>
  </template>
}
