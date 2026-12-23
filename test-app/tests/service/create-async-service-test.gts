import Component from '@glimmer/component';
import { isDestroyed, isDestroying } from '@ember/destroyable';
import { renderSettled } from '@ember/renderer';
import { render, settled } from '@ember/test-helpers';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';

import { createAsyncService } from 'ember-primitives/service';

import type { Sample } from './sample.ts';

class SharedState {
  constructor() {
    SharedState.onCreate?.();
  }

  static onCreate?: () => void;
}

/**
 * Shared between tests on purpose, like a loader defined at module scope in an app.
 */
async function loadSharedState() {
  await Promise.resolve();

  return SharedState;
}

function status(value: unknown) {
  if (!value) return 'pending';
  if (isDestroying(value) || isDestroyed(value)) return 'destroyed';

  return 'live';
}

class UsesSharedState extends Component {
  state = createAsyncService(this, loadSharedState);

  <template>
    <out id="shared">{{status this.state.resolved}}</out>
  </template>
}

module('createAsyncService', function (hooks) {
  setupRenderingTest(hooks);

  test('is singleton', async function (assert) {
    let id = 0;

    class State {
      foo = ++id;

      constructor() {
        assert.step('created');
      }
    }

    let resolve: (v?: any) => any;
    let promise: Promise<State>;

    async function factory() {
      promise = new Promise((r) => {
        resolve = r;
      });
      await promise;

      return State;
    }

    const a = createAsyncService(this, factory);
    const b = createAsyncService(this, factory);

    render(
      <template>
        <out id="a">
          {{a.resolved.foo}}
        </out>

        <out id="b">
          {{b.resolved.foo}}
        </out>
      </template>
    );

    await renderSettled();

    assert.verifySteps([]);

    assert.dom('#a').hasNoText();
    assert.dom('#b').hasNoText();

    // @ts-expect-error
    resolve(null);
    // @ts-expect-error
    await promise;
    await settled();

    assert.verifySteps(['created']);
    assert.dom('#a').hasText('1');
    assert.dom('#b').hasText('1');
  });

  test('is singleton with await import', async function (assert) {
    const { promise: canLoad, resolve: allowLoad } = Promise.withResolvers<void>();

    async function factory() {
      await canLoad;

      const module = await import('./sample.ts');

      return module.Sample;
    }

    const a = createAsyncService(this, factory);
    const b = createAsyncService(this, factory);

    render(
      <template>
        <out id="a">
          {{a.resolved.foo}}
        </out>

        <out id="b">
          {{b.resolved.foo}}
        </out>
      </template>
    );

    await renderSettled();

    assert.verifySteps([]);

    assert.dom('#a').hasNoText();
    assert.dom('#b').hasNoText();

    allowLoad();
    await settled();

    assert.dom('#a').hasText('1');
    assert.dom('#b').hasText('1');
  });

  test('is singleton with await import and new', async function (assert) {
    const { promise: canLoad, resolve: allowLoad } = Promise.withResolvers<void>();

    async function factory(): Promise<() => Sample> {
      await canLoad;

      const module = await import('./sample.ts');

      return () => new module.Sample();
    }

    const a = createAsyncService(this, factory);
    const b = createAsyncService(this, factory);

    render(
      <template>
        <out id="a">
          {{a.resolved.foo}}
        </out>

        <out id="b">
          {{b.resolved.foo}}
        </out>
      </template>
    );

    await renderSettled();

    assert.verifySteps([]);

    assert.dom('#a').hasNoText();
    assert.dom('#b').hasNoText();

    allowLoad();
    await settled();

    assert.dom('#a').hasText('1');
    assert.dom('#b').hasText('1');
  });

  module('across owners', function (hooks) {
    /**
     * Both tests make the same assertions, so whichever runs second
     * checks that the first test's (now destroyed) owner is not reused.
     */
    async function assertFreshInstance(assert: Assert) {
      SharedState.onCreate = () => assert.step('created');

      await render(<template><UsesSharedState /></template>);

      assert.dom('#shared').hasText('live');
      assert.verifySteps(['created']);
    }

    hooks.afterEach(function () {
      SharedState.onCreate = undefined;
    });

    test('first owner gets its own instance', async function (assert) {
      await assertFreshInstance(assert);
    });

    test('second owner gets its own instance', async function (assert) {
      await assertFreshInstance(assert);
    });
  });
});
