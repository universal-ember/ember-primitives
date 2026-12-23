import Helper from '@ember/component/helper';
import { assert } from '@ember/debug';
import { registerDestructor } from '@ember/destroyable';
import { getOwner } from '@ember/owner';
import { renderSettled } from '@ember/renderer';

/**
 * The router service and the router both fit.
 */

/**
 * A saved position from an earlier visit,
 * or a visit that starts at the hash target or the top.
 */

const STORAGE_KEY = 'ember-primitives:scroll-restoration';

/**
 * Enough for a long back-button session,
 * and small enough for sessionStorage.
 */
const LIMIT = 50;
const INTERACTIONS = ['wheel', 'touchstart', 'keydown', 'pointerdown'];
const instances = new WeakMap();

/**
 * @internal
 */

/**
 * Router decorator that manages the scroll position between page visits.
 *
 * - A visit to a new page scrolls to the top.
 * - A visit to a URL with a hash scrolls to the element with that id.
 * - Back and forward navigation scroll to where the page was before.
 * - A change to only the query params does not scroll.
 *
 * ```js
 * import EmberRouter from '@ember/routing/router';
 * import { scrollRestoration } from 'ember-primitives/scroll-restoration';
 *
 * @scrollRestoration
 * export default class Router extends EmberRouter {}
 * ```
 */
function scrollRestoration(...args) {
  let options = {};
  let klass = undefined;
  if (args.length === 2) {
    options = args[0];
    klass = args[1];
  } else if (args.length === 1) {
    if (typeof args[0] === 'object') {
      const given = args[0];
      return klass => scrollRestoration(given, klass);
    } else {
      klass = args[0];
    }
  }
  assert(`klass was not defined. possibile incorrect arity given to scrollRestoration`, klass);
  return class RouterWithScrollRestoration extends klass {
    /**
     * SAFETY: the args go to super unchanged.
     */
    constructor(...args) {
      // eslint-disable-next-line @typescript-eslint/no-unsafe-argument
      super(...args);
      setupScrollRestoration(this, options);
    }
  };
}

/**
 * Manage the scroll position without a decorator.
 *
 * Pass the router service, or the router itself.
 * The listeners are removed when the router is destroyed.
 */
function setupScrollRestoration(router, options = {}) {
  const owner = getOwner(router);
  assert('setupScrollRestoration requires a router with an owner', owner);

  /**
   * `on` and `off` are deprecated on the router, but not on the router service.
   */
  const instance = new ScrollMemory(owner.lookup('service:router'), options);
  instances.set(owner, instance);
  registerDestructor(router, () => {
    instance.destroy();
    if (instances.get(owner) === instance) {
      instances.delete(owner);
    }
  });
}
/**
 * Applies the scroll position of the current visit.
 *
 * Only needed with `manual: true`.
 * Render it after the page content, so the page is tall enough to scroll.
 *
 * Pass the page content, so that it runs again when the content changes.
 *
 * Does nothing when the router has no scroll restoration.
 *
 * ```gjs
 * import { restoreScroll } from 'ember-primitives/scroll-restoration';
 *
 * <template>
 *   <Content />
 *   {{restoreScroll}}
 * </template>
 * ```
 */
class restoreScroll extends Helper {
  #last;
  compute(positional) {
    /**
     * An argument can be invalidated and keep its value,
     * for example while a loader still shows the previous page.
     */
    if (this.#last && sameValues(this.#last, positional)) return;
    this.#last = Array.from(positional);
    const owner = getOwner(this);
    assert('restoreScroll requires an owner', owner);
    const instance = instances.get(owner);

    /**
     * A shared layout can render this helper in an app
     * that does not use scroll restoration.
     */
    if (!instance) return;
    void renderSettled().then(() => instance.restore());
    return undefined;
  }
}
class ScrollMemory {
  #router;
  #options;
  #positions = new Map();

  /**
   * The key of the history entry on screen.
   * It is read after each transition, because on back and forward
   * the browser changes `history.state` before the router sees the change.
   */
  #currentKey;
  #currentPath;
  #isTraversal = false;
  #pending;
  #hasInput = false;
  #previousRestoration;
  constructor(router, options) {
    this.#router = router;
    this.#options = options;
    this.#positions = read();
    const navigation = performance.getEntriesByType('navigation')[0];

    /**
     * A reload or a back/forward visit to another site and back
     * loads the app again on an entry that we saw before.
     */
    this.#isTraversal = navigation?.type === 'reload' || navigation?.type === 'back_forward';
    this.#previousRestoration = window.history.scrollRestoration;
    window.history.scrollRestoration = 'manual';
    window.addEventListener('popstate', this.#onPopState);
    window.addEventListener('pagehide', this.#save);
    router.on('routeWillChange', this.#save);
    router.on('routeDidChange', this.#onDidChange);
  }
  destroy() {
    window.removeEventListener('popstate', this.#onPopState);
    window.removeEventListener('pagehide', this.#save);
    this.#router.off('routeWillChange', this.#save);
    this.#router.off('routeDidChange', this.#onDidChange);
    this.#cancel();
    window.history.scrollRestoration = this.#previousRestoration;
  }
  restore() {
    const target = this.#pending;
    this.#cancel();
    if (!target) return;
    const element = this.#element();
    if (!element) return;
    if (target !== 'start') {
      element.scrollTo(0, target.top);
      return;
    }
    const anchor = this.#anchor();
    if (anchor) {
      anchor.scrollIntoView();
      return;
    }
    element.scrollTo(0, 0);
  }

  /**
   * The hash is read late, because `@properLinks` puts the hash
   * back on the URL after the transition ends.
   */
  #anchor() {
    const fromRouter = (this.#router.currentURL ?? '').split('#')[1];
    const hash = fromRouter ?? window.location.hash.slice(1);
    if (!hash) return null;
    return document.getElementById(decode(hash));
  }
  #element() {
    if (this.#options.element) {
      return this.#options.element();
    }
    return document.scrollingElement;
  }
  #onPopState = () => {
    this.#isTraversal = true;
  };
  #save = () => {
    /**
     * A restore that waits for content means the scroll position
     * on screen is not the position the user chose.
     */
    if (this.#pending && !this.#hasInput) return;
    const key = this.#currentKey;
    const element = this.#element();
    if (!key || !element) return;
    this.#positions.delete(key);
    this.#positions.set(key, element.scrollTop);
    for (const oldest of this.#positions.keys()) {
      if (this.#positions.size <= LIMIT) break;
      this.#positions.delete(oldest);
    }
    write(this.#positions);
  };
  #onDidChange = () => {
    const url = this.#router.currentURL ?? '';
    const path = url.split(/[?#]/)[0];
    const key = entryKey(url);
    const isTraversal = this.#isTraversal;
    const previousPath = this.#currentPath;
    this.#isTraversal = false;
    this.#currentKey = key;
    this.#currentPath = path;
    if (previousPath !== undefined && previousPath === path) return;
    const saved = this.#positions.get(key);
    if (isTraversal && saved !== undefined) {
      this.#schedule({
        top: saved
      });
    } else {
      this.#schedule('start');
    }
  };
  #schedule(target) {
    this.#cancel();
    this.#pending = target;
    for (const name of INTERACTIONS) {
      window.addEventListener(name, this.#onInput, {
        capture: true,
        passive: true
      });
    }
    if (!this.#options.manual) {
      void renderSettled().then(() => this.restore());
    }
  }
  #onInput = () => {
    /**
     * A new page always starts at its start,
     * because the position on screen belongs to the previous page.
     */
    if (this.#pending === 'start') {
      this.#hasInput = true;
      return;
    }

    /**
     * A user who scrolls or types before the old position comes back
     * has moved on, and a late jump would undo that.
     */
    this.#cancel();
  };
  #cancel() {
    this.#pending = undefined;
    this.#hasInput = false;
    for (const name of INTERACTIONS) {
      window.removeEventListener(name, this.#onInput, {
        capture: true
      });
    }
  }
}

/**
 * The history location of Ember puts a unique id on each history entry.
 * Other locations have no entry identity, so the URL is the key.
 */
function entryKey(url) {
  const state = window.history.state;
  if (state && typeof state === 'object' && 'uuid' in state && typeof state.uuid === 'string') {
    return state.uuid;
  }
  return url;
}
function decode(hash) {
  try {
    return decodeURIComponent(hash);
  } catch {
    return hash;
  }
}
function sameValues(a, b) {
  if (a.length !== b.length) return false;
  return a.every((value, index) => Object.is(value, b[index]));
}
function read() {
  try {
    const raw = sessionStorage.getItem(STORAGE_KEY);
    if (!raw) return new Map();
    return new Map(Object.entries(JSON.parse(raw)));
  } catch {
    return new Map();
  }
}
function write(positions) {
  try {
    sessionStorage.setItem(STORAGE_KEY, JSON.stringify(Object.fromEntries(positions)));
  } catch {
    /**
     * Storage can be full or blocked.
     * The positions still work until the next reload.
     */
  }
}

export { restoreScroll, scrollRestoration, setupScrollRestoration };
//# sourceMappingURL=scroll-restoration.js.map
