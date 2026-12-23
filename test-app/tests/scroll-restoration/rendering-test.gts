import Controller from '@ember/controller';
import Router from '@ember/routing/router';
import { click, find, getDeprecations, settled, triggerEvent, visit } from '@ember/test-helpers';
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';

import { properLinks } from 'ember-primitives/proper-links';
import {
  restoreScroll,
  scrollRestoration,
  setupScrollRestoration,
} from 'ember-primitives/scroll-restoration';
import { cell } from 'ember-resources';
import RouteTemplate from 'ember-route-template';

import { getRouter } from 'ember-primitives/test-support';

import type Owner from '@ember/owner';
import type { Options } from 'ember-primitives/scroll-restoration';

const STORAGE_KEY = 'ember-primitives:scroll-restoration';

function scroller(): HTMLElement {
  const element = find('[data-scroller]');

  if (!(element instanceof HTMLElement)) {
    throw new Error('The scroller is not rendered');
  }

  return element;
}

function targetOffset(): number {
  const target = find('#target');

  if (!target) {
    throw new Error('The target is not rendered');
  }

  return target.getBoundingClientRect().top - scroller().getBoundingClientRect().top;
}

/**
 * Real history traversal: the browser changes `history.state`,
 * then fires popstate, then the router transitions.
 */
async function traverse(direction: 'back' | 'forward') {
  const popped = new Promise((resolve) =>
    window.addEventListener('popstate', resolve, { once: true })
  );

  history[direction]();
  await popped;
  await settled();
}

/**
 * A link click: the router updates the URL after the transition ends.
 */
async function go(owner: Owner, url: string) {
  await getRouter(owner).transitionTo(url);
  await settled();
}

function manualLayout(ready: { current: boolean }) {
  return RouteTemplate(
    <template>
      <div data-scroller style="height: 100px; overflow: auto;">
        <div style="height: 5000px;">
          {{outlet}}
          {{#if ready.current}}
            {{restoreScroll}}
          {{/if}}
        </div>
      </div>
    </template>
  );
}

function setup(owner: Owner, options: Options = {}) {
  /**
   * The history location updates the URL after the transition ends,
   * as in an app.
   */
  @properLinks
  @scrollRestoration({ element: () => find('[data-scroller]'), ...options })
  class TestRouter extends Router {
    location = 'history';
    rootURL = '/';
  }

  TestRouter.map(function () {
    this.route('foo');
    this.route('bar');
  });

  owner.register('router:main', TestRouter);
}

module('scroll-restoration', function (hooks) {
  setupApplicationTest(hooks);

  let testPageURL = '';

  hooks.beforeEach(function () {
    testPageURL = location.href;
    sessionStorage.removeItem(STORAGE_KEY);

    this.owner.register(
      'template:application',
      RouteTemplate(
        <template>
          <div data-scroller style="height: 100px; overflow: auto;">
            <a href="/bar#target">bar target</a>
            <div style="height: 5000px;">
              {{outlet}}
              <p id="target" style="margin-top: 3000px;">target</p>
            </div>
          </div>
        </template>
      )
    );
  });

  hooks.afterEach(function () {
    history.replaceState(null, '', testPageURL);
    sessionStorage.removeItem(STORAGE_KEY);
  });

  test('a new visit scrolls to the top', async function (assert) {
    setup(this.owner);

    await visit('/foo');
    scroller().scrollTo(0, 500);

    await go(this.owner, '/bar');

    assert.strictEqual(scroller().scrollTop, 0);
  });

  test('does not use the deprecated events of the router', async function (assert) {
    setup(this.owner);

    await visit('/foo');

    const evented = getDeprecations().filter(({ options }) => options?.id === 'deprecate-evented');

    assert.deepEqual(evented, []);
  });

  test('back and forward scroll to the saved position', async function (assert) {
    setup(this.owner);

    await visit('/foo');
    scroller().scrollTo(0, 500);

    await go(this.owner, '/bar');
    scroller().scrollTo(0, 200);

    await traverse('back');
    assert.strictEqual(scroller().scrollTop, 500, 'back to /foo');

    await traverse('forward');
    assert.strictEqual(scroller().scrollTop, 200, 'forward to /bar');
  });

  test('the positions are saved to sessionStorage', async function (assert) {
    setup(this.owner);

    await visit('/foo');
    scroller().scrollTo(0, 500);

    await go(this.owner, '/bar');

    const saved = JSON.parse(sessionStorage.getItem(STORAGE_KEY) ?? '{}') as Record<string, number>;

    assert.deepEqual(Object.values(saved), [500]);
  });

  test('a visit to a URL with a hash scrolls to its element', async function (assert) {
    setup(this.owner);

    await visit('/foo');
    await visit('/bar#target');

    assert.ok(Math.abs(targetOffset()) < 2, `the target is at the top (${targetOffset()}px)`);
  });

  test('a click on a link with a hash scrolls to its element', async function (assert) {
    setup(this.owner);

    await visit('/foo');
    await click('a');

    assert.strictEqual(`${location.pathname}${location.hash}`, '/bar#target');
    assert.ok(Math.abs(targetOffset()) < 2, `the target is at the top (${targetOffset()}px)`);
  });

  test('a hash that is not valid scrolls to the top', async function (assert) {
    setup(this.owner);

    await visit('/foo');
    scroller().scrollTo(0, 500);

    await visit('/bar#100%');

    assert.strictEqual(scroller().scrollTop, 0);
  });

  test('setupScrollRestoration works with the router service', async function (assert) {
    class TestRouter extends Router {
      location = 'history';
      rootURL = '/';
    }

    TestRouter.map(function () {
      this.route('foo');
      this.route('bar');
    });

    this.owner.register('router:main', TestRouter);
    setupScrollRestoration(getRouter(this.owner), { element: () => find('[data-scroller]') });

    await visit('/foo');
    scroller().scrollTo(0, 500);

    await go(this.owner, '/bar');

    assert.strictEqual(scroller().scrollTop, 0);
  });

  test('restoreScroll does nothing without scroll restoration', async function (assert) {
    this.owner.register(
      'template:application',
      RouteTemplate(<template>{{restoreScroll}}{{outlet}}</template>)
    );

    await visit('/');

    assert.dom().exists('the page renders');
  });

  test('a change to only the query params does not scroll', async function (assert) {
    this.owner.register(
      'controller:foo',
      class extends Controller {
        queryParams = ['sort'];
      }
    );

    setup(this.owner);

    await visit('/foo');
    scroller().scrollTo(0, 500);

    await go(this.owner, '/foo?sort=name');

    assert.strictEqual(scroller().scrollTop, 500);
  });

  test('manual: the position changes when restoreScroll renders', async function (assert) {
    const ready = cell(true);

    this.owner.register(
      'template:application',
      RouteTemplate(
        <template>
          <div data-scroller style="height: 100px; overflow: auto;">
            <div style="height: 5000px;">
              {{outlet}}
              {{#if ready.current}}
                {{restoreScroll}}
              {{/if}}
            </div>
          </div>
        </template>
      )
    );

    setup(this.owner, { manual: true });

    await visit('/foo');
    scroller().scrollTo(0, 500);

    ready.current = false;
    await go(this.owner, '/bar');

    assert.strictEqual(scroller().scrollTop, 500, 'unchanged before restoreScroll renders');

    ready.current = true;
    await settled();

    assert.strictEqual(scroller().scrollTop, 0, 'at the top after restoreScroll renders');
  });

  test('manual: restoreScroll that renders with the new page', async function (assert) {
    this.owner.register('template:bar', RouteTemplate(<template>{{restoreScroll}}</template>));

    setup(this.owner, { manual: true });

    await visit('/foo');
    scroller().scrollTo(0, 500);

    await go(this.owner, '/bar');

    assert.strictEqual(scroller().scrollTop, 0);
  });

  test('manual: restoreScroll runs again when its argument changes', async function (assert) {
    const content = cell('foo');
    const loading = cell(false);
    /**
     * Like a loader that keeps the previous page while the next one loads.
     */
    const latest = (_isLoading: boolean, value: string) => value;

    this.owner.register(
      'template:application',
      RouteTemplate(
        <template>
          <div data-scroller style="height: 100px; overflow: auto;">
            <div style="height: 5000px;">
              {{outlet}}
              {{restoreScroll (latest loading.current content.current)}}
            </div>
          </div>
        </template>
      )
    );

    setup(this.owner, { manual: true });

    await visit('/foo');
    scroller().scrollTo(0, 500);

    await go(this.owner, '/bar');

    loading.current = true;
    await settled();

    assert.strictEqual(scroller().scrollTop, 500, 'unchanged while the old content is shown');

    content.current = 'bar';
    await settled();

    assert.strictEqual(scroller().scrollTop, 0, 'at the top when the new content renders');
  });

  test('manual: user input cancels the restore of a saved position', async function (assert) {
    const ready = cell(true);

    this.owner.register('template:application', manualLayout(ready));
    setup(this.owner, { manual: true });

    await visit('/foo');
    scroller().scrollTo(0, 500);

    await go(this.owner, '/bar');

    ready.current = false;
    await traverse('back');

    scroller().scrollTo(0, 300);
    await triggerEvent(scroller(), 'wheel');

    ready.current = true;
    await settled();

    assert.strictEqual(scroller().scrollTop, 300);
  });

  test('manual: user input does not cancel the scroll to the top of a new page', async function (assert) {
    const ready = cell(true);

    this.owner.register('template:application', manualLayout(ready));
    setup(this.owner, { manual: true });

    await visit('/foo');
    scroller().scrollTo(0, 500);

    ready.current = false;
    await go(this.owner, '/bar');

    scroller().scrollTo(0, 300);
    await triggerEvent(scroller(), 'wheel');

    ready.current = true;
    await settled();

    assert.strictEqual(scroller().scrollTop, 0);
  });
});
