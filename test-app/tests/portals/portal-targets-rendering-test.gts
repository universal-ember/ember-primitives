/** eslint-disable @typescript-eslint/ban-ts-comment */
import { assert as debugAssert } from '@ember/debug';
import { renderComponent } from '@ember/renderer';
import { find, render, settled } from '@ember/test-helpers';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';

import { modifier } from 'ember-modifier';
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

    assert.dom('#first').exists('first target is mounted');

    state.showFirst = false;
    await settled();

    assert.dom('#first').doesNotExist('first target is removed');

    state.showPortal = true;
    await settled();

    assert.dom('#second').hasText('content');
  });

  test('a target that mounts and unmounts in the same tick does not capture later portals', async function (assert) {
    const state = new TrackedObject({ showPortal: false });

    await render(
      <template>
        <PortalTargets />

        {{#if state.showPortal}}
          <Portal @to={{PORTALS.popover}}>content</Portal>
        {{/if}}
      </template>
    );

    /**
     * Registration waits one microtask. This waits the same amount from the same
     * element, so the steps show if the teardown ran before the registration.
     */
    const recordOrder = modifier((_: Element, [name]: [string]) => {
      void Promise.resolve().then(() => assert.step(`${name}: registration runs`));

      return () => assert.step(`${name}: torn down`);
    });

    const mountTarget = (name: string) => {
      const into = document.createElement('div');
      const result = renderComponent(
        <template><PortalTarget @name={{PORTALS.popover}} {{recordOrder name}} /></template>,
        { into, owner: this.owner }
      );

      return { into, destroy: () => result.destroy() };
    };

    /**
     * The first `destroy` schedules a teardown flush, and the second joins it.
     * That flush is queued before the second target's registration, so the
     * second target is torn down before it registers.
     */
    const first = mountTarget('first');

    assert.dom('div', first.into).exists({ count: 1 }, 'first target is mounted');
    first.destroy();

    const second = mountTarget('second');

    assert.dom('div', second.into).exists({ count: 1 }, 'second target is mounted');
    second.destroy();

    assert.verifySteps([], 'nothing has registered or been torn down yet');

    await settled();

    assert.verifySteps(
      [
        'first: registration runs',
        'first: torn down',
        'second: torn down',
        'second: registration runs',
      ],
      'the second target is torn down before its registration runs'
    );
    assert.dom('div', first.into).doesNotExist('first target is removed');
    assert.dom('div', second.into).doesNotExist('second target is removed');

    const defaultTarget = `[data-portal-name="${PORTALS.popover}"]`;

    assert.dom(defaultTarget).hasNoText('nothing is portaled yet');

    state.showPortal = true;
    await settled();

    assert.dom(defaultTarget).hasText('content', 'the portal renders in the default target');
  });
});
