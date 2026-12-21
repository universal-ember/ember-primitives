/** eslint-disable @typescript-eslint/ban-ts-comment */
import { assert as debugAssert } from '@ember/debug';
import { run } from '@ember/runloop';
import { find, render, settled } from '@ember/test-helpers';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';

import { Portal, PORTALS, PortalTargets } from 'ember-primitives';
import { findNearestTarget, PortalTarget } from 'ember-primitives/components/portal-targets';
import { TrackedObject } from 'tracked-built-ins';

module('Rendering | <PortalTargets>', function (hooks) {
  setupRenderingTest(hooks);

  test('just divs', async function (assert) {
    await render(<template><PortalTargets /></template>);

    for (const name of Object.values(PORTALS)) {
      assert.dom(`[data-portal-name="${name}"]`).exists();
    }
  });
});

module('Rendering | findNearestTarget', function (hooks) {
  setupRenderingTest(hooks);

  module('Incorrect usages', function () {
    test('no args are passed', async function (assert) {
      assert.throws(() => {
        // @ts-expect-error intentionally incorrect for js usage simulation
        findNearestTarget();
      }, /first argument to/);
    });

    test('first arg is not an element', async function (assert) {
      assert.throws(() => {
        // @ts-expect-error intentionally incorrect for js usage simulation
        findNearestTarget(2);
      }, /first argument to/);
    });

    test('second arg is missing', async function (assert) {
      assert.throws(() => {
        // @ts-expect-error intentionally incorrect for js usage simulation
        findNearestTarget(document.body);
      }, /second argument to/);
    });

    test('second arg is not a string', async function (assert) {
      assert.throws(() => {
        // @ts-expect-error intentionally incorrect for js usage simulation
        findNearestTarget(document.body, 2);
      }, /second argument to/);
    });

    test('second arg, representing the target name, is not in the DOM', async function (assert) {
      await render(
        <template>
          <div id="origin"></div>
        </template>
      );

      const origin = find('#origin');

      assert.throws(() => {
        debugAssert(`[BUG]`, origin);
        findNearestTarget(origin, PORTALS.popover);
      }, /Could not find element by the given name/);
    });
  });

  test('finds root targets', async function (assert) {
    await render(
      <template>
        <PortalTargets />

        <div id="origin"></div>
      </template>
    );

    const origin = find('#origin');

    debugAssert(`[BUG]`, origin);
    assert.ok(findNearestTarget(origin, PORTALS.popover));
  });

  test('finds nested targets', async function (assert) {
    await render(
      <template>
        <div id="root">
          <PortalTargets />
        </div>

        <div id="pretend-modal">
          <PortalTargets />
          <div id="origin"></div>
        </div>
      </template>
    );

    const origin = find('#origin');
    const nestedTarget = find(`#pretend-modal [data-portal-name=${PORTALS.popover}]`);

    debugAssert(`[BUG]: origin`, origin);
    debugAssert(`[BUG]: nestedTarget`, nestedTarget);
    assert.strictEqual(findNearestTarget(origin, PORTALS.popover), nestedTarget);
  });

  test('not fooled by siling portal targets 1', async function (assert) {
    await render(
      <template>
        <div id="root">
          <PortalTargets />
        </div>

        <div id="pretend-modal">
          <PortalTargets />
          <div id="origin"></div>
        </div>

        <div>
          <PortalTargets />
          <div></div>
        </div>
      </template>
    );

    const origin = find('#origin');
    const nestedTarget = find(`#pretend-modal [data-portal-name=${PORTALS.popover}]`);

    debugAssert(`[BUG]: origin`, origin);
    debugAssert(`[BUG]: nestedTarget`, nestedTarget);
    assert.strictEqual(findNearestTarget(origin, PORTALS.popover), nestedTarget);
  });

  test('not fooled by siling portal targets 2', async function (assert) {
    await render(
      <template>
        <div id="root">
          <PortalTargets />
        </div>

        <div>
          <PortalTargets />
          <div></div>
        </div>

        <div id="pretend-modal">
          <PortalTargets />
          <div id="origin"></div>
        </div>
      </template>
    );

    const origin = find('#origin');
    const nestedTarget = find(`#pretend-modal [data-portal-name=${PORTALS.popover}]`);

    debugAssert(`[BUG]: origin`, origin);
    debugAssert(`[BUG]: nestedTarget`, nestedTarget);
    assert.strictEqual(findNearestTarget(origin, PORTALS.popover), nestedTarget);
  });

  test('nested modals, the worst UX', async function (assert) {
    await render(
      <template>
        <div id="root">
          <PortalTargets />
        </div>

        <div>
          <PortalTargets />
          <div id="pretend-modal">
            <PortalTargets />
            <div id="origin"></div>
          </div>
        </div>
      </template>
    );

    const origin = find('#origin');
    const nestedTarget = find(`#pretend-modal [data-portal-name=${PORTALS.popover}]`);

    debugAssert(`[BUG]: origin`, origin);
    debugAssert(`[BUG]: nestedTarget`, nestedTarget);
    assert.strictEqual(findNearestTarget(origin, PORTALS.popover), nestedTarget);
  });
});

module('Rendering | <PortalTarget>', function (hooks) {
  setupRenderingTest(hooks);

  test('unmounting one of two same-name targets keeps the other registered', async function (assert) {
    const state = new TrackedObject({ showFirst: true, showPortal: false });

    await render(
      <template>
        {{#if state.showFirst}}
          <PortalTarget @name="shared" id="first" />
        {{/if}}
        <PortalTarget @name="shared" id="second" />

        {{#if state.showPortal}}
          <Portal @to="shared">content</Portal>
        {{/if}}
      </template>
    );

    state.showFirst = false;
    await settled();

    state.showPortal = true;
    await settled();

    assert.dom('#second').hasText('content');
  });

  test('a target that mounts and unmounts in the same tick does not capture later portals', async function (assert) {
    const state = new TrackedObject({ showTarget: false, showPortal: false });

    await render(
      <template>
        {{#if state.showTarget}}
          <PortalTarget @name={{PORTALS.popover}} />
        {{/if}}

        <PortalTargets />

        {{#if state.showPortal}}
          <Portal @to={{PORTALS.popover}}>content</Portal>
        {{/if}}
      </template>
    );

    /**
     * Each `run` renders synchronously, so the target is inserted and
     * destroyed before any microtask runs.
     */
    // eslint-disable-next-line ember/no-runloop
    run(() => (state.showTarget = true));
    // eslint-disable-next-line ember/no-runloop
    run(() => (state.showTarget = false));
    await settled();

    state.showPortal = true;
    await settled();

    assert.dom(`[data-portal-name="${PORTALS.popover}"]`).hasText('content');
  });
});
