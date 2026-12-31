import Helper from '@ember/component/helper';
import { assert } from '@ember/debug';
import { registerDestructor } from '@ember/destroyable';
import { getOwner } from '@ember/owner';
import { renderSettled } from '@ember/renderer';

import type { Newable } from './type-utils.ts';
import type Owner from '@ember/owner';
import type EmberRouter from '@ember/routing/router';
import type RouterService from '@ember/routing/router-service';

export interface Options {
  /**
   * Returns the element that scrolls the page.
   *
   * Defaults to `document.scrollingElement`.
   * Pass this when the page scrolls inside a container.
   */
  element?: () => Element | null | undefined;

  /**
   * When `true`, the scroll position changes only when `{{restoreScroll}}` renders.
   *
   * Use this when page content loads after the transition ends,
   * for example a route that renders a loading state and then the content.
   * Render `{{restoreScroll}}` next to the content, after it loads.
   *
   * Defaults to `false`: the scroll position changes after the next render.
   */
  manual?: boolean;
}

type RouteChange = 'routeWillChange' | 'routeDidChange';

/**
 * The router service and the router both fit.
 */
interface RouterLike {
  currentURL: string | null;
  on(name: RouteChange, callback: () => void): unknown;
  off(name: RouteChange, callback: () => void): unknown;
}

/**
 * A saved position from an earlier visit,
 * or a visit that starts at the hash target or the top.
 */
type Target = { top: number } | 'start';

const STORAGE_KEY = 'ember-primitives:scroll-restoration';

/**
 * Enough for a long back-button session,
 * and small enough for sessionStorage.
 */
const LIMIT = 50;

const INTERACTIONS = ['wheel', 'touchstart', 'keydown', 'pointerdown'] as const;

const instances = new WeakMap<Owner, ScrollMemory>();

export function scrollRestoration(
  options: Options
): <Instance extends object, Klass = { new (...args: any[]): Instance }>(klass: Klass) => Klass;

export function scrollRestoration<
  Instance extends object,
  Klass = { new (...args: any[]): Instance },
>(klass: Klass): Klass;
/**
 * @internal
 */
export function scrollRestoration<
  Instance extends object,
  Klass = { new (...args: any[]): Instance },
>(options: Options, klass: Klass): Klass;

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
export function scrollRestoration<
  Instance extends object,
  Klass = { new (...args: any[]): Instance },
>(
  ...args: [Options] | [Klass] | [Options, Klass] | [Klass, ClassDecoratorContext]
): Klass | ((klass: Klass) => Klass) {
  let options: Options = {};

  let klass: undefined | Klass = undefined;

  if (args.length === 2) {
    if (typeof args[0] === 'function') {
      /**
       * Standard decorators receive the class and a context.
       */
      klass = args[0];
    } else {
      options = args[0] as Options;
      klass = args[1] as Klass;
    }
  } else if (args.length === 1) {
    if (typeof args[0] === 'object') {
      const given = args[0] as Options;

      return (klass: Klass) => scrollRestoration(given, klass);
    } else {
      klass = args[0];
    }
  }

  assert(`klass was not defined. possibile incorrect arity given to scrollRestoration`, klass);

  return class RouterWithScrollRestoration extends (klass as unknown as Newable<EmberRouter>) {
    /**
     * SAFETY: the args go to super unchanged.
     */
    constructor(...args: any[]) {
      // eslint-disable-next-line @typescript-eslint/no-unsafe-argument
      super(...args);

      setupScrollRestoration(this, options);
    }
  } as unknown as Klass;
}

/**
 * Manage the scroll position without a decorator.
 *
 * Pass the router service, or the router itself.
 * The listeners are removed when the router is destroyed.
 */
export function setupScrollRestoration(router: RouterLike, options: Options = {}) {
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

export interface RestoreScrollSignature {
  Args: {
    Positional: [
      /**
       * The page content, or any value that changes when the content changes.
       *
       * The scroll position is applied again each time this value changes.
       * Optional: without it, the position is applied when the helper renders.
       */
      content?: unknown,
    ];
  };
  /**
   * Nothing to render: the effect is the scroll position.
   */
  Return: undefined;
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
export class restoreScroll extends Helper<RestoreScrollSignature> {
  #last: unknown[] | undefined;

  compute(positional: [content?: unknown]): undefined {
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
  #router: RouterService;
  #options: Options;
  #positions = new Map<string, number>();

  /**
   * The key of the history entry on screen.
   * It is read after each transition, because on back and forward
   * the browser changes `history.state` before the router sees the change.
   */
  #currentKey: string | undefined;
  #currentPath: string | undefined;

  #isTraversal = false;
  #pending: Target | undefined;
  #hasInput = false;
  #previousRestoration: History['scrollRestoration'];

  constructor(router: RouterService, options: Options) {
    this.#router = router;
    this.#options = options;
    this.#positions = read();

    const navigation = performance.getEntriesByType('navigation')[0] as
      | PerformanceNavigationTiming
      | undefined;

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
  #anchor(): Element | null {
    const fromRouter = (this.#router.currentURL ?? '').split('#')[1];
    const hash = fromRouter ?? window.location.hash.slice(1);

    if (!hash) return null;

    return document.getElementById(decode(hash));
  }

  #element(): Element | null | undefined {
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
      this.#schedule({ top: saved });
    } else {
      this.#schedule('start');
    }
  };

  #schedule(target: Target) {
    this.#cancel();
    this.#pending = target;

    for (const name of INTERACTIONS) {
      window.addEventListener(name, this.#onInput, { capture: true, passive: true });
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
      window.removeEventListener(name, this.#onInput, { capture: true });
    }
  }
}

/**
 * The history location of Ember puts a unique id on each history entry.
 * Other locations have no entry identity, so the URL is the key.
 */
function entryKey(url: string): string {
  const state: unknown = window.history.state;

  if (state && typeof state === 'object' && 'uuid' in state && typeof state.uuid === 'string') {
    return state.uuid;
  }

  return url;
}

function decode(hash: string): string {
  try {
    return decodeURIComponent(hash);
  } catch {
    return hash;
  }
}

function sameValues(a: unknown[], b: unknown[]): boolean {
  if (a.length !== b.length) return false;

  return a.every((value, index) => Object.is(value, b[index]));
}

function read(): Map<string, number> {
  try {
    const raw = sessionStorage.getItem(STORAGE_KEY);

    if (!raw) return new Map();

    return new Map(Object.entries(JSON.parse(raw) as Record<string, number>));
  } catch {
    return new Map();
  }
}

function write(positions: Map<string, number>) {
  try {
    sessionStorage.setItem(STORAGE_KEY, JSON.stringify(Object.fromEntries(positions)));
  } catch {
    /**
     * Storage can be full or blocked.
     * The positions still work until the next reload.
     */
  }
}
