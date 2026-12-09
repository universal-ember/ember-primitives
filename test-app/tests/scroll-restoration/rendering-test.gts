import Controller from '@ember/controller';
import { find, settled, triggerEvent, visit } from '@ember/test-helpers';
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';

import { restoreScroll, setupScrollRestoration } from 'ember-primitives/scroll-restoration';
import { cell } from 'ember-resources';

import { getRouter, setupRouting } from 'ember-primitives/test-support';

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

/**
 * The browser fires popstate before the router sees a back or forward visit.
 */
async function back(url: string) {
  window.dispatchEvent(new PopStateEvent('popstate'));
  await visit(url);
}

function setup(owner: Owner, options: Options = {}) {
  setupRouting(owner, function () {
    this.route('foo');
    this.route('bar');
  });

  setupScrollRestoration(getRouter(owner), { element: () => find('[data-scroller]'), ...options });
}

module('scroll-restoration', function (hooks) {
  setupApplicationTest(hooks);

  hooks.beforeEach(function () {
    sessionStorage.removeItem(STORAGE_KEY);

    this.owner.register(
      'template:application',
      <template>
        <div data-scroller style="height: 100px; overflow: auto;">
          <div style="height: 5000px;">
            {{outlet}}
            <p id="target" style="margin-top: 3000px;">target</p>
          </div>
        </div>
      </template>
    );
  });

  hooks.afterEach(function () {
    sessionStorage.removeItem(STORAGE_KEY);
  });

  test('a new visit scrolls to the top', async function (assert) {
    setup(this.owner);

    await visit('/foo');
    scroller().scrollTo(0, 500);

    await visit('/bar');

    assert.strictEqual(scroller().scrollTop, 0);
  });

  test('back and forward scroll to the saved position', async function (assert) {
    setup(this.owner);

    await visit('/foo');
    scroller().scrollTo(0, 500);

    await visit('/bar');
    scroller().scrollTo(0, 200);

    await back('/foo');
    assert.strictEqual(scroller().scrollTop, 500, 'back to /foo');

    await back('/bar');
    assert.strictEqual(scroller().scrollTop, 200, 'forward to /bar');
  });

  test('the positions are saved to sessionStorage', async function (assert) {
    setup(this.owner);

    await visit('/foo');
    scroller().scrollTo(0, 500);

    await visit('/bar');

    const saved = JSON.parse(sessionStorage.getItem(STORAGE_KEY) ?? '{}') as Record<string, number>;

    assert.strictEqual(saved['/foo'], 500);
  });

  test('a hash scrolls to its element', async function (assert) {
    setup(this.owner);

    await visit('/foo');
    await visit('/bar#target');

    const target = find('#target');

    assert.ok(target, 'the target exists');

    const offset =
      (target?.getBoundingClientRect().top ?? 0) - scroller().getBoundingClientRect().top;

    assert.ok(Math.abs(offset) < 2, `the target is at the top of the scroller (${offset}px)`);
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

    await visit('/foo?sort=name');

    assert.strictEqual(scroller().scrollTop, 500);
  });

  test('manual: the position changes when restoreScroll renders', async function (assert) {
    const ready = cell(true);

    this.owner.register(
      'template:application',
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

    setup(this.owner, { manual: true });

    await visit('/foo');
    scroller().scrollTo(0, 500);

    ready.current = false;
    await visit('/bar');

    assert.strictEqual(scroller().scrollTop, 500, 'unchanged before restoreScroll renders');

    ready.current = true;
    await settled();

    assert.strictEqual(scroller().scrollTop, 0, 'at the top after restoreScroll renders');
  });

  test('manual: user input before restoreScroll renders cancels the restore', async function (assert) {
    const ready = cell(true);

    this.owner.register(
      'template:application',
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

    setup(this.owner, { manual: true });

    await visit('/foo');
    scroller().scrollTo(0, 500);

    ready.current = false;
    await visit('/bar');

    scroller().scrollTo(0, 300);
    await triggerEvent(scroller(), 'wheel');

    ready.current = true;
    await settled();

    assert.strictEqual(scroller().scrollTop, 300);
  });
});
