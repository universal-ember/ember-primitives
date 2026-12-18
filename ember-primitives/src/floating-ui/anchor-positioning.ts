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
    if (hasWarned) return;

    hasWarned = true;

    console.warn(
      [
        'ember-primitives: CSS anchor positioning is on, and these browser bugs affect floating elements:',
        '',
        '- Firefox: an anchor inside of another floating element does not follow a scroll until the next layout. ember-primitives forces a layout on each scroll for nested floating elements.',
        '- Firefox: a floating element centered on its anchor does not flip during a scroll in a nested scroll container. https://bugzilla.mozilla.org/show_bug.cgi?id=2101099',
        '- Firefox: a `position: fixed` scroll container that clips the anchor does not cause a flip or a hide.',
        '- WebKit: an arrow does not follow a scroll until the next layout. ember-primitives forces a layout on each scroll for floating elements with an arrow.',
      ].join('\n')
    );
  }
}
