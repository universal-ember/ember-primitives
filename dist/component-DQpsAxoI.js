import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { hash } from '@ember/helper';
import { modifier } from 'ember-modifier';
import { assert } from '@ember/debug';
import { flip, detectOverflow, autoUpdate, computePosition, offset, shift, hide } from '@floating-ui/dom';
import { macroCondition, isDevelopingApp } from '@embroider/macros';
import { precompileTemplate } from '@ember/template-compilation';
import { setComponentTemplate } from '@ember/component';
import { g, i } from 'decorator-transforms/runtime';

/**
 * An app opts in to CSS anchor positioning with Vite's `define`:
 *
 *   define: { 'import.meta.env.EMBER_PRIMITIVES_ANCHOR_POSITIONING': 'true' }
 *
 * Without it, floating elements use Floating UI.
 *
 * Bundlers other than Vite can leave `import.meta.env` undefined.
 */
const flag = import.meta.env?.EMBER_PRIMITIVES_ANCHOR_POSITIONING;
const USE_ANCHOR_POSITIONING = flag === true || flag === 'true';
let hasWarned = false;

/**
 * Each of these browser bugs moves or hides a floating element at the wrong time.
 */
function warnAboutBrowserBugs() {
  if (macroCondition(isDevelopingApp())) {
    if (!USE_ANCHOR_POSITIONING || hasWarned) return;
    hasWarned = true;
    console.warn(['ember-primitives: CSS anchor positioning is on, and these browser bugs affect floating elements:', '', '- Firefox: an anchor inside of another floating element does not follow a scroll until the next layout. ember-primitives forces a layout on each scroll for nested floating elements. https://bugzilla.mozilla.org/show_bug.cgi?id=2107205', '- Firefox: a floating element centered on its anchor does not flip during a scroll in a nested scroll container. https://bugzilla.mozilla.org/show_bug.cgi?id=2101099', '- Firefox: a `position: fixed` scroll container that clips the anchor does not cause a flip or a hide. https://bugzilla.mozilla.org/show_bug.cgi?id=2107220', '- WebKit: an arrow does not follow a scroll until the next layout. ember-primitives forces a layout on each scroll for floating elements with an arrow. https://bugs.webkit.org/show_bug.cgi?id=336684'].join('\n'));
  }
}
const CONTAINING_BLOCK_PROPERTIES = ['filter', 'backdrop-filter', 'transform', 'perspective', 'contain'];
const warnedFloatingElements = new WeakSet();

/**
 * Each of these properties makes the floating element the containing block of the arrow.
 * The reference element is then outside of that block, so the browser ignores the anchor of the arrow.
 */
function warnAboutArrowContainingBlock(floating) {
  if (macroCondition(isDevelopingApp())) {
    /**
     * Floating UI places the arrow with numbers from its own measurements, so a containing block does not move it.
     */
    if (!USE_ANCHOR_POSITIONING || warnedFloatingElements.has(floating)) return;
    const style = getComputedStyle(floating);
    const property = CONTAINING_BLOCK_PROPERTIES.find(name => {
      const value = style.getPropertyValue(name);
      return value !== '' && value !== 'none' && value !== 'normal';
    });
    if (!property) return;
    warnedFloatingElements.add(floating);
    console.warn(`ember-primitives: an arrow cannot find its reference element, because its floating element has \`${property}: ${style.getPropertyValue(property)}\`. ` + `Remove \`${property}\` from the floating element. For a shadow, use \`box-shadow\`.`, floating);
  }
}

/**
 * Custom properties on the floating element.
 * The position rules and the arrow read these.
 */
const REFERENCE_ANCHOR = '--ember-primitives-reference-anchor';
const FLOATING_ANCHOR = '--ember-primitives-floating-anchor';
const GAP = '--ember-primitives-gap';
const SKID = '--ember-primitives-skid';
const FLIP_PADDING = '--ember-primitives-flip-padding-';
const SHIFT_PADDING = '--ember-primitives-shift-padding-';
const ARROW_PREFIX = '--ember-primitives-arrow-';
const ARROW_HALF_WIDTH = '--ember-primitives-arrow-half-width';
const ARROW_HALF_HEIGHT = '--ember-primitives-arrow-half-height';
const ANCHORED = 'data-ember-primitives-anchored';
const ARROW = 'data-ember-primitives-arrow';
const SIDES = ['top', 'right', 'bottom', 'left'];
const OPPOSITE = {
  top: 'bottom',
  right: 'left',
  bottom: 'top',
  left: 'right'
};
function sideOf(placement) {
  return placement.split('-')[0];
}
function alignmentOf(placement) {
  return placement.split('-')[1];
}
function isVertical(side) {
  return side === 'top' || side === 'bottom';
}
function paddingOf(padding, side) {
  return typeof padding === 'number' ? padding : padding?.[side];
}
function placementsOn(side, alignment) {
  if (alignment === 'start') return [`${side}-start`, `${side}-end`];
  if (alignment === 'end') return [`${side}-end`, `${side}-start`];
  return [side, `${side}-start`, `${side}-end`];
}

/**
 * The placements to try, best first.
 *
 * Native shift does not follow a scroll, and fallbacks do.
 * So the other alignments on the same side come before the opposite side.
 */
function placementsFor(placement, isReferenceClipped) {
  const side = sideOf(placement);
  const alignment = alignmentOf(placement);
  const near = placementsOn(side, alignment);
  const far = placementsOn(OPPOSITE[side], alignment);
  return isReferenceClipped ? far.concat(near) : near.concat(far);
}

/**
 * - `position-area` spans the whole cross axis, so that width
 *   does not depend on the size of the reference.
 * - `margin` makes the gap, because Chrome does not flip
 *   on scroll when an inset in the scroll direction is not `auto`.
 */
function declarationsFor(placement) {
  const side = sideOf(placement);
  const alignment = alignmentOf(placement);
  const vertical = isVertical(side);
  const crossStart = vertical ? 'left' : 'top';
  const crossEnd = vertical ? 'right' : 'bottom';
  const span = vertical ? {
    start: 'span-right',
    end: 'span-left'
  } : {
    start: 'span-bottom',
    end: 'span-top'
  };
  const margin = {
    top: '0',
    right: '0',
    bottom: '0',
    left: '0'
  };
  margin[OPPOSITE[side]] = `var(${GAP})`;
  margin[side] = `var(${FLIP_PADDING}${side})`;

  /**
   * anchor-center centers the margin box, which moves the element by half of the margin.
   */
  if (alignment === 'end') {
    margin[crossEnd] = `calc(var(${SKID}) * -1)`;
  } else {
    margin[crossStart] = alignment ? `var(${SKID})` : `calc(var(${SKID}) * 2)`;
  }
  const crossArea = alignment ? span[alignment] : 'span-all';
  const crossSelf = {
    start: vertical ? 'left' : 'start',
    end: vertical ? 'right' : 'end'
  };
  const mainSelf = {
    top: 'end',
    bottom: 'start',
    left: 'right',
    right: 'left'
  };
  const crossValue = alignment ? crossSelf[alignment] : 'anchor-center';
  const inset = name => {
    if (name === side || name === OPPOSITE[side]) return 'auto';
    return `var(${SHIFT_PADDING}${name}, auto)`;
  };
  return {
    'position-area': vertical ? `${side} ${crossArea}` : `${crossArea} ${side}`,
    'align-self': vertical ? mainSelf[side] : crossValue,
    'justify-self': vertical ? crossValue : mainSelf[side],
    margin: `${margin.top} ${margin.right} ${margin.bottom} ${margin.left}`,
    top: inset('top'),
    right: inset('right'),
    bottom: inset('bottom'),
    left: inset('left')
  };
}

/**
 * The arrow has the same margin box as the floating element.
 *
 * So the browser flips both at the same time, for any cause.
 * Inherited styles do not work here, because Firefox does not
 * update descendants when a scroll selects a fallback.
 *
 * The arrow only uses the reference for its position,
 * because Firefox resolves any other anchor at its unscrolled position.
 * `anchor-size()` of the floating element is safe, because a scroll does not change size.
 */
function arrowDeclarationsFor(placement) {
  const declarations = declarationsFor(placement);
  const side = sideOf(placement);
  const alignment = alignmentOf(placement);
  const vertical = isVertical(side);
  const floating = `var(${FLOATING_ANCHOR})`;
  const mainSize = vertical ? 'height' : 'width';
  const crossSize = vertical ? 'width' : 'height';
  const mainHalf = `var(${vertical ? ARROW_HALF_HEIGHT : ARROW_HALF_WIDTH}, 0px)`;
  const crossHalf = `var(${vertical ? ARROW_HALF_WIDTH : ARROW_HALF_HEIGHT}, 0px)`;
  const margin = {
    top: '0',
    right: '0',
    bottom: '0',
    left: '0'
  };
  margin[OPPOSITE[side]] = `calc(var(${GAP}) - ${mainHalf})`;
  margin[side] = `calc(anchor-size(${floating} ${mainSize}) - ${mainHalf} + var(${FLIP_PADDING}${side}))`;
  if (alignment) {
    const crossNear = alignment === 'start' ? vertical ? 'left' : 'top' : vertical ? 'right' : 'bottom';
    const crossFar = OPPOSITE[crossNear];
    const center = `min(anchor-size(${crossSize}), anchor-size(${floating} ${crossSize})) / 2`;
    margin[crossNear] = `calc(${center} - ${crossHalf})`;
    margin[crossFar] = `calc(anchor-size(${floating} ${crossSize}) - ${center} - ${crossHalf})`;
  }
  return {
    'position-area': declarations['position-area'],
    'align-self': declarations['align-self'],
    'justify-self': declarations['justify-self'],
    margin: `${margin.top} ${margin.right} ${margin.bottom} ${margin.left}`
  };
}
function ruleNameFor(placement) {
  return `--ember-primitives-${placement}`;
}
function arrowRuleNameFor(placement) {
  return `--ember-primitives-arrow-rule-${placement}`;
}
function rule(name, declarations) {
  const body = Object.entries(declarations).map(([property, value]) => `${property}: ${value};`).join(' ');
  return `@position-try ${name} { ${body} }`;
}
let sheet;

/**
 * One rule for each placement, and custom properties hold the spacing.
 * So the sheet never changes, and elements have nothing to clean up.
 *
 * :where(), so that any width from the app has precedence.
 *
 * The sheet is made on first use, so that an app without the flag does not pay for it.
 */
function getSheet() {
  if (sheet) return sheet;
  const placements = SIDES.flatMap(side => placementsOn(side));
  sheet = new CSSStyleSheet();
  sheet.replaceSync([`:where([${ANCHORED}]) { width: max-content; max-width: 100vw; }`].concat(placements.map(p => rule(ruleNameFor(p), declarationsFor(p)))).concat(placements.map(p => rule(arrowRuleNameFor(p), arrowDeclarationsFor(p)))).join('\n'));
  return sheet;
}
let nextName = 0;
const anchorNames = new WeakMap();
const pendingAnchorNames = new Map();

/**
 * A read of the computed style after a write makes the browser compute the styles of the page again.
 * A render that adds many floating elements would do that once for each element,
 * so all reads happen first, then all writes.
 */
function applyAnchorNames() {
  const pending = Array.from(pendingAnchorNames);
  pendingAnchorNames.clear();
  const existing = pending.map(([element]) => getComputedStyle(element).getPropertyValue('anchor-name'));
  pending.forEach(([element, name], index) => {
    const names = existing[index];
    element.style.setProperty('anchor-name', !names || names === 'none' ? name : `${names}, ${name}`);
  });
}

/**
 * The name is set in a microtask, before the browser renders.
 * An `anchor-name` from the app's CSS stays.
 */
function anchorNameFor(element) {
  let name = anchorNames.get(element);
  if (!name) {
    name = `--ember-primitives-anchor-${nextName++}`;
    anchorNames.set(element, name);
    if (pendingAnchorNames.size === 0) queueMicrotask(applyAnchorNames);
    pendingAnchorNames.set(element, name);
  }
  return name;
}
function rootsOf(element) {
  let root = element.getRootNode();
  const roots = [root];
  while (root instanceof ShadowRoot) {
    root = root.host.getRootNode();
    roots.push(root);
  }
  return roots;
}

/**
 * Until the next layout, a browser can leave an element behind during a scroll:
 *
 * - Firefox does not follow a reference inside of another floating element.
 *   https://bugzilla.mozilla.org/show_bug.cgi?id=2107205
 * - WebKit does not move an arrow, which is `fixed` inside of the floating element.
 *   https://bugs.webkit.org/show_bug.cgi?id=336684
 *
 * A change to the gap that is too small to see causes that layout.
 *
 * A scroll event does not leave a shadow root, so each root needs a listener.
 */
function layoutOnScroll(floating, reference, gap) {
  const roots = rootsOf(reference);
  let isNudged = false;
  const onScroll = () => {
    isNudged = !isNudged;
    floating.style.setProperty(GAP, isNudged ? `calc(${gap}px + 0.001px)` : `${gap}px`);
  };
  for (const root of roots) {
    root.addEventListener('scroll', onScroll, {
      capture: true,
      passive: true
    });
  }
  return () => {
    for (const root of roots) {
      root.removeEventListener('scroll', onScroll, {
        capture: true
      });
    }
  };
}
function setupFloating(floating, reference, layout) {
  const {
    offsetOptions,
    flipOptions,
    shiftOptions
  } = layout;
  const {
    style
  } = floating;
  const root = floating.getRootNode();
  const referenceName = anchorNameFor(reference);
  const anchorSheet = getSheet();
  if (!root.adoptedStyleSheets.includes(anchorSheet)) {
    root.adoptedStyleSheets.push(anchorSheet);
  }
  floating.setAttribute(ANCHORED, '');
  style.setProperty('position-anchor', referenceName);
  style.setProperty(REFERENCE_ANCHOR, referenceName);
  style.setProperty(FLOATING_ANCHOR, anchorNameFor(floating));
  const mainAxis = typeof offsetOptions === 'number' ? offsetOptions : offsetOptions?.mainAxis;
  const crossAxis = typeof offsetOptions === 'number' ? 0 : offsetOptions?.crossAxis;
  style.setProperty(GAP, `${mainAxis ?? 0}px`);
  style.setProperty(SKID, `${crossAxis ?? 0}px`);
  for (const side of SIDES) {
    const shift = paddingOf(shiftOptions?.padding, side);
    style.setProperty(`${FLIP_PADDING}${side}`, `${paddingOf(flipOptions?.padding, side) ?? 0}px`);
    style.setProperty(`${SHIFT_PADDING}${side}`, shift === undefined ? 'auto' : `${shift}px`);
  }
  let stop;
  let isActive = true;

  /**
   * Child modifiers run first, so an outer floating element has no attribute yet.
   */
  void Promise.resolve().then(() => {
    if (isActive && (reference.closest(`[${ANCHORED}]`) || floating.querySelector(`[${ARROW}]`))) {
      stop = layoutOnScroll(floating, reference, mainAxis ?? 0);
    }
  });
  return () => {
    isActive = false;
    stop?.();
  };
}
function applyPlacements(floating, placements) {
  const [first] = placements;
  if (!first) return;
  const {
    style
  } = floating;
  for (const [property, value] of Object.entries(declarationsFor(first))) {
    style.setProperty(property, value);
  }
  for (const [property, value] of Object.entries(arrowDeclarationsFor(first))) {
    style.setProperty(`${ARROW_PREFIX}${property}`, value);
  }
  const fallbacks = placements.slice(1);
  style.setProperty('position-try-fallbacks', fallbacks.map(ruleNameFor).join(', '));
  style.setProperty(`${ARROW_PREFIX}position-try-fallbacks`, fallbacks.map(arrowRuleNameFor).join(', '));
}

/**
 * This is `fixed`, because `absolute` makes the popover the containing block,
 * and an element can only anchor to what is inside of its containing block.
 */
function applyArrow(arrow) {
  const {
    style
  } = arrow;
  arrow.setAttribute(ARROW, '');
  style.setProperty('position', 'fixed');
  style.setProperty('inset', 'auto');
  style.setProperty('position-anchor', `var(${REFERENCE_ANCHOR})`);
  for (const property of ['position-area', 'align-self', 'justify-self', 'margin', 'position-try-fallbacks']) {
    style.setProperty(property, `var(${ARROW_PREFIX}${property})`);
  }
  observeArrowSize(arrow);
  return () => arrowObserver?.unobserve(arrow);
}
let arrowObserver;

/**
 * Child modifiers run first, so the popover is not open yet and the arrow has no size.
 * The observer reports the size when the popover shows, and then stops,
 * so that a page with many open popovers has nothing to observe on each frame.
 * An arrow that changes size later keeps its first size until the popover renders again.
 *
 * All arrows share one observer. `borderBoxSize` is from the observer,
 * so the callback does not force a layout for each arrow.
 */
function observeArrowSize(arrow) {
  arrowObserver ??= new ResizeObserver(entries => {
    const sized = entries.flatMap(entry => {
      const target = entry.target;
      const size = entry.borderBoxSize[0];
      if (!size || size.inlineSize === 0 || size.blockSize === 0) return [];

      /**
       * The sizes go on the floating element, because that is where
       * the custom properties that use them resolve.
       */
      const floating = target.closest(`[${ANCHORED}]`);
      return floating ? [{
        target,
        size,
        floating
      }] : [];
    });

    /**
     * The warning reads the computed style, so all reads come before the writes, as in `applyAnchorNames`.
     */
    for (const {
      floating
    } of sized) {
      warnAboutArrowContainingBlock(floating);
    }
    for (const {
      target,
      size,
      floating
    } of sized) {
      floating.style.setProperty(ARROW_HALF_WIDTH, `${size.inlineSize / 2}px`);
      floating.style.setProperty(ARROW_HALF_HEIGHT, `${size.blockSize / 2}px`);
      arrowObserver?.unobserve(target);
    }
  });
  arrowObserver.observe(arrow, {
    box: 'border-box'
  });
}

/**
 * The rects of an entry can differ by a fraction of a pixel with nothing clipped.
 */
const TOLERANCE = 1;

/**
 * A reference can already be clipped on one side when a clip starts on another side.
 * Only the visible ratio changes then, so a threshold at 1 alone does not report it.
 */
const THRESHOLDS = /* @__PURE__ */Array.from({
  length: 21
}, (_, index) => index / 20);
function isClippedOn(entry, side) {
  const {
    boundingClientRect: full,
    intersectionRect: visible
  } = entry;
  return Math.abs(full[side] - visible[side]) > TOLERANCE;
}
const clipListeners = new Map();
const lastClipEntries = new WeakMap();
let clipObserver;

/**
 * All floating elements share one observer, because each observer has its own cost
 * on each frame, and a page can have many floating elements.
 */
function observeClip(reference, listener) {
  clipObserver ??= new IntersectionObserver(entries => {
    for (const entry of entries) {
      lastClipEntries.set(entry.target, entry);
      for (const each of clipListeners.get(entry.target) ?? []) {
        each(entry);
      }
    }
  }, {
    threshold: THRESHOLDS
  });
  let listeners = clipListeners.get(reference);
  if (listeners) {
    /**
     * The observer only reports a reference once when it starts to observe it.
     */
    const last = lastClipEntries.get(reference);
    if (last) listener(last);
  } else {
    listeners = new Set();
    clipListeners.set(reference, listeners);
    clipObserver.observe(reference);
  }
  listeners.add(listener);
  return () => {
    listeners.delete(listener);
    if (listeners.size > 0) return;
    clipListeners.delete(reference);
    lastClipEntries.delete(reference);
    clipObserver?.unobserve(reference);
  };
}

/**
 * The `anchorTo` modifier for apps that opt in to CSS anchor positioning.
 */
const anchorTo$1 = /* @__PURE__ */modifier((floatingElement, [_referenceElement], {
  strategy = 'fixed',
  offsetOptions = 0,
  placement = 'bottom',
  flipOptions,
  shiftOptions
}) => {
  warnAboutBrowserBugs();
  const referenceElement = typeof _referenceElement === 'string' ? document.querySelector(_referenceElement) : _referenceElement;
  assert('no reference element defined', referenceElement instanceof HTMLElement || referenceElement instanceof SVGElement);
  assert('no floating element defined', floatingElement instanceof HTMLElement || _referenceElement instanceof SVGElement);
  assert('reference and floating elements cannot be the same element', floatingElement !== _referenceElement);
  assert('SVG reference elements must be an <svg>, because shapes inside of an <svg> cannot be anchors', !(referenceElement instanceof SVGElement) || referenceElement instanceof SVGSVGElement);
  const side = sideOf(placement);
  const style = floatingElement.style;
  style.setProperty('position', strategy);
  floatingElement.setAttribute('data-placement', placement);
  const stopChainWorkaround = setupFloating(floatingElement, referenceElement, {
    offsetOptions,
    flipOptions,
    shiftOptions
  });
  applyPlacements(floatingElement, placementsFor(placement, false));
  let isClipped = false;

  /**
   * CSS has no way to flip for a clipped reference, because a floating element
   * only knows about its containing block. An observer knows about every clip.
   */
  const stopObserving = observeClip(referenceElement, entry => {
    style.setProperty('visibility', entry.isIntersecting ? '' : 'hidden');
    const next = isClippedOn(entry, side);
    if (next === isClipped) return;
    isClipped = next;
    applyPlacements(floatingElement, placementsFor(placement, isClipped));
  });

  /**
   * in the function-modifier manager, teardown of the previous modifier
   * occurs before setup of the next
   * https://github.com/ember-modifier/ember-modifier/blob/main/ember-modifier/src/-private/function-based/modifier-manager.ts#L58
   */
  return () => {
    stopObserving();
    stopChainWorkaround();
  };
});

function exposeMetadata() {
  return {
    name: 'metadata',
    fn: data => {
      // https://floating-ui.com/docs/middleware#always-return-an-object
      return {
        data
      };
    }
  };
}
async function detectOverflowOfBoth(state, options) {
  const floating = await detectOverflow(state, {
    ...options,
    elementContext: 'floating'
  });
  const reference = await detectOverflow(state, {
    ...options,
    elementContext: 'reference'
  });
  return {
    top: Math.max(floating.top, reference.top),
    right: Math.max(floating.right, reference.right),
    bottom: Math.max(floating.bottom, reference.bottom),
    left: Math.max(floating.left, reference.left)
  };
}

/**
 * Two separate flip middleware can disagree and reset each other in a loop,
 * so `'both'` feeds the combined overflow into a single flip.
 */
function flipTo(options = {}) {
  const {
    elementContext,
    ...flipOptions
  } = options;
  if (elementContext !== 'both') {
    return flip({
      ...flipOptions,
      elementContext
    });
  }
  const middleware = flip(flipOptions);
  return {
    ...middleware,
    fn: state => middleware.fn({
      ...state,
      platform: {
        ...state.platform,
        detectOverflow: detectOverflowOfBoth
      }
    })
  };
}

const floatingUiAnchorTo = /* @__PURE__ */modifier((floatingElement, [_referenceElement], {
  strategy = 'fixed',
  offsetOptions = 0,
  placement = 'bottom',
  flipOptions,
  shiftOptions,
  hideOptions,
  middleware = [],
  setData
}) => {
  const referenceElement = typeof _referenceElement === 'string' ? document.querySelector(_referenceElement) : _referenceElement;
  assert('no reference element defined', referenceElement instanceof HTMLElement || referenceElement instanceof SVGElement);
  assert('no floating element defined', floatingElement instanceof HTMLElement || _referenceElement instanceof SVGElement);
  assert('reference and floating elements cannot be the same element', floatingElement !== _referenceElement);
  assert('@middleware must be an array of one or more objects', Array.isArray(middleware));
  Object.assign(floatingElement.style, {
    position: strategy,
    top: '0',
    left: '0'
  });
  let isTornDown = false;
  const update = async () => {
    const {
      middlewareData,
      x,
      y
    } = await computePosition(referenceElement, floatingElement, {
      middleware: [offset(offsetOptions), flipTo(flipOptions), shift(shiftOptions), ...middleware, hide({
        ...hideOptions,
        strategy: 'referenceHidden'
      }), hide({
        ...hideOptions,
        strategy: 'escaped'
      }), exposeMetadata()],
      placement,
      strategy
    });

    /**
     * computePosition can resolve after teardown, when the element and the owner of setData are gone.
     */
    if (isTornDown) return;
    const referenceHidden = middlewareData.hide?.referenceHidden;
    Object.assign(floatingElement.style, {
      top: `${y}px`,
      left: `${x}px`,
      margin: 0,
      visibility: referenceHidden ? 'hidden' : 'visible'
    });

    // eslint-disable-next-line @typescript-eslint/no-unsafe-argument
    void setData?.(middlewareData['metadata']);
  };
  void update();

  // eslint-disable-next-line @typescript-eslint/no-misused-promises
  const cleanup = autoUpdate(referenceElement, floatingElement, update);

  /**
   * in the function-modifier manager, teardown of the previous modifier
   * occurs before setup of the next
   * https://github.com/ember-modifier/ember-modifier/blob/main/ember-modifier/src/-private/function-based/modifier-manager.ts#L58
   */
  return () => {
    isTornDown = true;
    cleanup();
  };
});

/**
 * A modifier to apply to the _floating_ element.
 * This is what will anchor to the reference element.
 *
 * Example
 * ```gjs
 * import { anchorTo } from 'ember-primitives/floating-ui';
 *
 * <template>
 *   <button id="my-button"> ... </button>
 *   <menu {{anchorTo "#my-button"}}> ... </menu>
 * </template>
 * ```
 *
 * With `import.meta.env.EMBER_PRIMITIVES_ANCHOR_POSITIONING`, this uses CSS anchor positioning.
 * It then ignores these arguments:
 * - `middleware`
 * - `hideOptions`
 * - `setData`
 * - `elementContext` and `fallbackPlacements` in `flipOptions`
 * - an `offsetOptions` function
 */
const anchorTo = USE_ANCHOR_POSITIONING ? anchorTo$1 : floatingUiAnchorTo;

const ref = modifier((element, positional) => {
  const fn = positional[0];
  fn(element);
});
/**
 * A component that provides no DOM and yields two modifiers for creating
 * creating floating uis, such as menus, popovers, tooltips, etc.
 * This component currently uses [Floating UI](https://floating-ui.com/)
 * but will be switching to [CSS Anchor Positioning](https://developer.mozilla.org/en-US/docs/Web/CSS/CSS_anchor_positioning) when that lands.
 *
 * Example usage:
 * ```gjs
 * import { FloatingUI } from 'ember-primitives/floating-ui';
 *
 * <template>
 *   <FloatingUI as |reference floating|>
 *     <button {{reference}}> ... </button>
 *     <menu {{floating}}> ... </menu>
 *   </FloatingUI>
 * </template>
 * ```
 */
class FloatingUI extends Component {
  static {
    g(this.prototype, "reference", [tracked], function () {
      return undefined;
    });
  }
  #reference = (i(this, "reference"), void 0);
  static {
    g(this.prototype, "data", [tracked], function () {
      return undefined;
    });
  }
  #data = (i(this, "data"), void 0);
  setData = data => this.data = data;
  setReference = element => {
    this.reference = element;
  };
  static {
    setComponentTemplate(precompileTemplate("{{#let (modifier anchorTo flipOptions=@flipOptions hideOptions=@hideOptions middleware=@middleware offsetOptions=@offsetOptions placement=@placement shiftOptions=@shiftOptions strategy=@strategy setData=this.setData) as |prewiredAnchorTo|}}\n  {{#let (if this.reference (modifier prewiredAnchorTo this.reference)) as |floating|}}\n    {{!-- @glint-nocheck -- Excessively deep, possibly infinite --}}\n    {{yield (modifier ref this.setReference) floating (hash setReference=this.setReference data=this.data)}}\n  {{/let}}\n{{/let}}", {
      strictMode: true,
      scope: () => ({
        anchorTo,
        ref,
        hash
      })
    }), this);
  }
}

export { FloatingUI as F, USE_ANCHOR_POSITIONING as U, anchorTo as a, applyArrow as b };
//# sourceMappingURL=component-DQpsAxoI.js.map
