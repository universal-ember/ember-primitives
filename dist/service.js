import { assert } from '@ember/debug';
import { getPromiseState } from 'reactiveweb/get-promise-state';
import { createStore } from './store.js';
import { findOwner } from './utils.js';

/**
 * Instantiates a class once per application instance.
 *
 *
 */
function createService(context, theClass) {
  const owner = findOwner(context);
  assert(`Could not find owner / application instance. Cannot create a instance tied to the application lifetime without the application`, owner);
  return createStore(owner, theClass);
}

/**
 * owner => { loader => promise function }
 *
 * Keyed by owner so that each application instance (and each test) gets its own service.
 */
const promiseCache = new WeakMap();

/**
 * Lazily instantiate a service.
 *
 * This is a replacement / alternative API for ember's `@service` decorator from `@ember/service`.
 *
 * For example
 * ```js
 * import { service } from 'ember-primitives/service';
 *
 * const loader = () => {
 *   let module = await import('./foo/file/with/class.js');
 *   return () => new module.MyState();
 * }
 *
 * class Demo extends Component {
 *   state = createAsyncService(this, loader);
 * }
 * ```
 *
 * The important thing is for repeat usage of `createAsyncService` the second parameter,
 * (loader in this case), must be shared between all usages.
 *
 * This is an alternative to using `createStore` inside an await'd component,
 * or a component rendered with [`getPromiseState`](https://reactive.nullvoxpopuli.com/functions/get-promise-state.getPromiseState.html)
 * ```
 */
function createAsyncService(context, theClass) {
  const owner = findOwner(context);
  assert(`Could not find owner / application instance. Cannot create a instance tied to the application lifetime without the application`, owner);
  let cache = promiseCache.get(owner);
  if (!cache) {
    cache = new WeakMap();
    promiseCache.set(owner, cache);
  }
  let existing = cache.get(theClass);
  if (!existing) {
    existing = async () => {
      const result = await theClass();

      // Pay no attention to the lies, I don't know what the right type is here
      return createStore(owner, result);
    };
    cache.set(theClass, existing);
  }

  // Pay no attention to the TS inference crime here
  return getPromiseState(existing);
}

export { createAsyncService, createService };
//# sourceMappingURL=service.js.map
