import { isDevelopingApp, macroCondition } from '@embroider/macros';

/**
 * An app opts in to CSS anchor positioning with Vite's `define`:
 *
 *   define: { 'import.meta.env.EMBER_PRIMITIVES_ANCHOR_POSITIONING': 'true' }
 *
 * Without it, floating elements use Floating UI.
 *
 * Bundlers other than Vite can leave `import.meta.env` undefined.
 */
const flag: unknown = import.meta.env?.EMBER_PRIMITIVES_ANCHOR_POSITIONING;

export const USE_ANCHOR_POSITIONING = flag === true || flag === 'true';

let hasWarned = false;

/**
 * Each of these browser bugs moves or hides a floating element at the wrong time.
 */
export function warnAboutBrowserBugs() {
  if (macroCondition(isDevelopingApp())) {
    if (!USE_ANCHOR_POSITIONING || hasWarned) return;

    hasWarned = true;

    console.warn(
      [
        'ember-primitives: CSS anchor positioning is on, and these browser bugs affect floating elements:',
        '',
        '- Firefox: an anchor inside of another floating element does not follow a scroll until the next layout. ember-primitives forces a layout on each scroll for nested floating elements. https://bugzilla.mozilla.org/show_bug.cgi?id=2107205',
        '- Firefox: a floating element centered on its anchor does not flip during a scroll in a nested scroll container. https://bugzilla.mozilla.org/show_bug.cgi?id=2101099',
        '- Firefox: a `position: fixed` scroll container that clips the anchor does not cause a flip or a hide. https://bugzilla.mozilla.org/show_bug.cgi?id=2107220',
        '- WebKit: an arrow does not follow a scroll until the next layout. ember-primitives forces a layout on each scroll for floating elements with an arrow. https://bugs.webkit.org/show_bug.cgi?id=336684',
      ].join('\n')
    );
  }
}

const CONTAINING_BLOCK_PROPERTIES = [
  'filter',
  'backdrop-filter',
  'transform',
  'perspective',
  'contain',
] as const;

const warnedFloatingElements = new WeakSet<HTMLElement>();

/**
 * Each of these properties makes the floating element the containing block of the arrow.
 * The reference element is then outside of that block, so the browser ignores the anchor of the arrow.
 */
export function warnAboutArrowContainingBlock(floating: HTMLElement) {
  if (macroCondition(isDevelopingApp())) {
    /**
     * Floating UI places the arrow with numbers from its own measurements, so a containing block does not move it.
     */
    if (!USE_ANCHOR_POSITIONING || warnedFloatingElements.has(floating)) return;

    const style = getComputedStyle(floating);
    const property = CONTAINING_BLOCK_PROPERTIES.find((name) => {
      const value = style.getPropertyValue(name);

      return value !== '' && value !== 'none' && value !== 'normal';
    });

    if (!property) return;

    warnedFloatingElements.add(floating);

    console.warn(
      `ember-primitives: an arrow cannot find its reference element, because its floating element has \`${property}: ${style.getPropertyValue(property)}\`. ` +
        `Remove \`${property}\` from the floating element. For a shadow, use \`box-shadow\`.`,
      floating
    );
  }
}
