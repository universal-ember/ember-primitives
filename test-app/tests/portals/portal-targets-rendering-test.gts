/** eslint-disable @typescript-eslint/ban-ts-comment */
import { assert as debugAssert } from '@ember/debug';
import { renderComponent } from '@ember/renderer';
import { find, getRootElement, render, settled } from '@ember/test-helpers';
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

  /**
   * The exact contents of each element, without Ember's marker comments and template whitespace.
   * `everywhere` is all the text on the page, so content in an unexpected place shows up too.
   */
  function contentsOf(selectors: Record<string, string>) {
    const contents: Record<string, string | undefined> = {
      everywhere: getRootElement().textContent?.trim(),
    };

    for (const [key, selector] of Object.entries(selectors)) {
      contents[key] =
        find(selector)
          ?.innerHTML.replace(/<!--.*?-->/g, '')
          .replace(/\s*(<[^>]+>)\s*/g, '$1')
          .trim() ?? 'not in the DOM';
    }

    return contents;
  }

  test('unmounting one of two same-name targets keeps the other registered', async function (assert) {
    const state = new TrackedObject({ showFirst: true, showPortal: false });
    const contents = () => contentsOf({ first: '#first', second: '#second' });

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

    assert.deepEqual(contents(), { first: '', second: '', everywhere: '' }, 'both are mounted');

    state.showPortal = true;
    await settled();

    assert.deepEqual(
      contents(),
      { first: 'content', second: '', everywhere: 'content' },
      'the first target wins while it is mounted'
    );

    state.showPortal = false;
    await settled();

    assert.deepEqual(contents(), { first: '', second: '', everywhere: '' }, 'the portal is gone');

    state.showFirst = false;
    await settled();

    assert.deepEqual(
      contents(),
      { first: 'not in the DOM', second: '', everywhere: '' },
      'only the second target is left, and it is empty'
    );

    state.showPortal = true;
    await settled();

    assert.deepEqual(
      contents(),
      { first: 'not in the DOM', second: 'content', everywhere: 'content' },
      'the second target is still registered'
    );
  });

  test('a target that mounts and unmounts in the same tick does not capture later portals', async function (assert) {
    const state = new TrackedObject({ showPortal: false });
    const contents = () =>
      contentsOf({
        control: '#control',
        first: '#first',
        second: '#second',
        fallback: `[data-portal-name="${PORTALS.popover}"]`,
      });

    await render(
      <template>
        <div id="control"></div>
        <div id="first"></div>
        <div id="second"></div>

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
      const into = find(`#${name}`);

      debugAssert(`[BUG]: ${name}`, into);

      return renderComponent(
        <template><PortalTarget @name={{PORTALS.popover}} {{recordOrder name}} /></template>,
        { into, owner: this.owner }
      );
    };

    const empty = { control: '', first: '', second: '', fallback: '', everywhere: '' };
    const target = '<div></div>';

    assert.deepEqual(contents(), empty, 'nothing is mounted');

    /**
     * Given: a target that stays mounted here does capture the portal.
     * Without this, the end result could be right only because of where the targets are.
     */
    const control = mountTarget('control');

    await settled();
    assert.verifySteps(['control: registration runs']);
    assert.deepEqual(contents(), { ...empty, control: target }, 'the control target is mounted');

    state.showPortal = true;
    await settled();
    assert.deepEqual(
      contents(),
      { ...empty, control: '<div>content</div>', everywhere: 'content' },
      'the control target captures the portal'
    );

    state.showPortal = false;
    await settled();
    control.destroy();
    await settled();
    assert.verifySteps(['control: torn down']);
    assert.deepEqual(contents(), empty, 'the control target and its content are gone');

    /**
     * When: a target is torn down before its registration runs.
     *
     * The first `destroy` schedules a teardown flush, and the second joins it.
     * That flush is queued before the second target's registration.
     */
    const first = mountTarget('first');

    assert.deepEqual(contents(), { ...empty, first: target }, 'the first target is mounted');
    first.destroy();

    const second = mountTarget('second');

    assert.deepEqual(
      contents(),
      { ...empty, first: target, second: target },
      'the second target is mounted, and the first is waiting for its teardown'
    );
    second.destroy();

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
    assert.deepEqual(contents(), empty, 'both targets are gone, and there is no content yet');

    /**
     * Then: a later portal ignores it.
     */
    state.showPortal = true;
    await settled();

    assert.deepEqual(
      contents(),
      { ...empty, fallback: 'content', everywhere: 'content' },
      'the portal renders in the default target only'
    );
  });
});
