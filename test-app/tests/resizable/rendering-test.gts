import { tracked } from '@glimmer/tracking';
import { render, settled, triggerEvent, triggerKeyEvent } from '@ember/test-helpers';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';

import { Resizable, ResizableHandle as Handle, ResizablePanel as Panel } from 'ember-primitives';

/**
 * The #ember-testing container is scaled, so assertions are made in
 * "visual" pixels (getBoundingClientRect) relative to other measurements,
 * never against hard-coded layout sizes.
 */
function widthOf(selector: string): number {
  const element = document.querySelector(selector);

  if (!element) throw new Error(`Could not find ${selector}`);

  return element.getBoundingClientRect().width;
}

function heightOf(selector: string): number {
  const element = document.querySelector(selector);

  if (!element) throw new Error(`Could not find ${selector}`);

  return element.getBoundingClientRect().height;
}

async function drag(selector: string, options: { from: number; to: number; axis?: 'x' | 'y' }) {
  const axis = options.axis ?? 'x';
  const start =
    axis === 'x' ? { clientX: options.from, clientY: 0 } : { clientX: 0, clientY: options.from };
  const end =
    axis === 'x' ? { clientX: options.to, clientY: 0 } : { clientX: 0, clientY: options.to };

  await triggerEvent(selector, 'pointerdown', { button: 0, pointerId: 1, ...start });
  await triggerEvent(selector, 'pointermove', { pointerId: 1, ...end });
  await triggerEvent(selector, 'pointerup', { pointerId: 1, ...end });
}

const TOLERANCE = 3;

function closeTo(actual: number, expected: number): boolean {
  return Math.abs(actual - expected) < TOLERANCE;
}

module('Rendering | <Resizable>', function (hooks) {
  setupRenderingTest(hooks);

  module('two panels, default sizes', function (hooks) {
    hooks.beforeEach(async function () {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
            </Resizable>
          </div>
        </template>
      );
    });

    test('panels split the space evenly', async function (assert) {
      const a = widthOf('[data-test-a]');
      const b = widthOf('[data-test-b]');

      assert.ok(a > 0, `a (${a}px) is visible`);
      assert.ok(closeTo(a, b), `a (${a}px) and b (${b}px) are the same size`);
    });

    test('the handle implements the window-splitter pattern', async function (assert) {
      assert.dom('[data-test-handle]').hasAttribute('role', 'separator');
      assert.dom('[data-test-handle]').hasAttribute('tabindex', '0');
      assert.dom('[data-test-handle]').hasAria('orientation', 'vertical');
      assert.dom('[data-test-handle]').hasAria('valuenow', '50');
      assert.dom('[data-test-handle]').hasAria('valuemin', '0');
      assert.dom('[data-test-handle]').hasAria('valuemax', '100');

      const panelId = document.querySelector('[data-test-a]')?.getAttribute('id');

      assert.ok(
        panelId?.startsWith('ember-primitives__resizable__panel--'),
        `the panel has a generated id (${panelId})`
      );
      assert.dom('[data-test-handle]').hasAria('controls', `${panelId}`);
    });

    test('the panel id is component-owned and cannot be overridden', async function (assert) {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel id="custom" data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
            </Resizable>
          </div>
        </template>
      );

      const panelId = document.querySelector('[data-test-a]')?.getAttribute('id');

      assert.notStrictEqual(panelId, 'custom', 'the generated id wins');
      assert.dom('[data-test-handle]').hasAria('controls', `${panelId}`);
    });

    test('dragging the handle resizes both panels', async function (assert) {
      const aBefore = widthOf('[data-test-a]');
      const bBefore = widthOf('[data-test-b]');

      await drag('[data-test-handle]', { from: 200, to: 250 });

      const a = widthOf('[data-test-a]');
      const b = widthOf('[data-test-b]');

      assert.ok(closeTo(a, aBefore + 50), `a grew by 50px (${aBefore}px -> ${a}px)`);
      assert.ok(closeTo(b, bBefore - 50), `b shrank by 50px (${bBefore}px -> ${b}px)`);
    });

    test('arrow keys resize the panels', async function (assert) {
      await triggerKeyEvent('[data-test-handle]', 'keydown', 'ArrowRight');

      assert.dom('[data-test-handle]').hasAria('valuenow', '51');

      await triggerKeyEvent('[data-test-handle]', 'keydown', 'ArrowLeft');
      await triggerKeyEvent('[data-test-handle]', 'keydown', 'ArrowLeft');

      assert.dom('[data-test-handle]').hasAria('valuenow', '49');
    });

    test('shift+arrow resizes in coarse steps', async function (assert) {
      await triggerKeyEvent('[data-test-handle]', 'keydown', 'ArrowRight', { shiftKey: true });

      assert.dom('[data-test-handle]').hasAria('valuenow', '60');
    });

    test('up/down arrows do nothing in a horizontal group', async function (assert) {
      await triggerKeyEvent('[data-test-handle]', 'keydown', 'ArrowUp');
      await triggerKeyEvent('[data-test-handle]', 'keydown', 'ArrowDown');

      assert.dom('[data-test-handle]').hasAria('valuenow', '50');
    });

    test('Home and End move the boundary to the extremes', async function (assert) {
      await triggerKeyEvent('[data-test-handle]', 'keydown', 'Home');

      assert.dom('[data-test-handle]').hasAria('valuenow', '0');

      await triggerKeyEvent('[data-test-handle]', 'keydown', 'End');

      assert.dom('[data-test-handle]').hasAria('valuenow', '100');
    });
  });

  module('three panels', function (hooks) {
    hooks.beforeEach(async function () {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
              <Handle data-test-handle-2 />
              <Panel data-test-c>c</Panel>
            </Resizable>
          </div>
        </template>
      );
    });

    test('each handle describes the panel immediately before it', async function (assert) {
      const panelB = document.querySelector('[data-test-b]')?.getAttribute('id');

      assert.ok(panelB, 'the middle panel has a generated id');
      assert.dom('[data-test-handle-2]').hasAria('controls', `${panelB}`);
      assert.dom('[data-test-handle]').hasAria('valuenow', '33');
      assert.dom('[data-test-handle-2]').hasAria('valuenow', '33');
    });

    test('dragging a handle only affects its two adjacent panels', async function (assert) {
      const aBefore = widthOf('[data-test-a]');
      const bBefore = widthOf('[data-test-b]');
      const cBefore = widthOf('[data-test-c]');

      await drag('[data-test-handle-2]', { from: 300, to: 250 });

      assert.strictEqual(widthOf('[data-test-a]'), aBefore, 'a is untouched');
      assert.ok(closeTo(widthOf('[data-test-b]'), bBefore - 50), 'b shrank');
      assert.ok(closeTo(widthOf('[data-test-c]'), cBefore + 50), 'c grew');
    });
  });

  module('drag lifecycle', function () {
    test('drag state is set while dragging and cleaned up afterwards', async function (assert) {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
            </Resizable>
          </div>
        </template>
      );

      await triggerEvent('[data-test-handle]', 'pointerdown', {
        button: 0,
        pointerId: 1,
        clientX: 250,
        clientY: 0,
      });

      assert.dom('[data-test-handle]').hasAttribute('data-resizing');
      assert.strictEqual(document.body.style.cursor, 'col-resize', 'body cursor is set');

      await triggerEvent('[data-test-handle]', 'pointerup', { pointerId: 1 });

      assert.dom('[data-test-handle]').doesNotHaveAttribute('data-resizing');
      assert.strictEqual(document.body.style.cursor, '', 'body cursor is restored');
    });

    test('pointercancel also ends the drag', async function (assert) {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
            </Resizable>
          </div>
        </template>
      );

      await triggerEvent('[data-test-handle]', 'pointerdown', {
        button: 0,
        pointerId: 1,
        clientX: 250,
        clientY: 0,
      });
      await triggerEvent('[data-test-handle]', 'pointercancel', { pointerId: 1 });

      assert.dom('[data-test-handle]').doesNotHaveAttribute('data-resizing');
      assert.strictEqual(document.body.style.cursor, '', 'body cursor is restored');

      // pointermove after cancel does nothing
      const before = widthOf('[data-test-a]');

      await triggerEvent('[data-test-handle]', 'pointermove', {
        pointerId: 1,
        clientX: 400,
        clientY: 0,
      });

      assert.strictEqual(widthOf('[data-test-a]'), before, 'no resize after cancel');
    });

    test('non-primary buttons do not start a drag', async function (assert) {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
            </Resizable>
          </div>
        </template>
      );

      await triggerEvent('[data-test-handle]', 'pointerdown', {
        button: 2,
        pointerId: 1,
        clientX: 250,
        clientY: 0,
      });

      assert.dom('[data-test-handle]').doesNotHaveAttribute('data-resizing');
    });

    test('removing the handle mid-drag ends the drag', async function (assert) {
      class State {
        @tracked showHandle = true;
      }

      const state = new State();

      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel data-test-a>a</Panel>
              {{#if state.showHandle}}
                <Handle data-test-handle />
              {{/if}}
              <Panel data-test-b>b</Panel>
            </Resizable>
          </div>
        </template>
      );

      await triggerEvent('[data-test-handle]', 'pointerdown', {
        button: 0,
        pointerId: 1,
        clientX: 250,
        clientY: 0,
      });

      state.showHandle = false;
      await settled();

      assert.strictEqual(document.body.style.cursor, '', 'body cursor is restored');
      assert.strictEqual(document.body.style.userSelect, '', 'body user-select is restored');

      state.showHandle = true;
      await settled();

      const before = widthOf('[data-test-a]');

      await drag('[data-test-handle]', { from: 250, to: 300 });

      assert.ok(widthOf('[data-test-a]') > before, 'a new drag resizes the panels');
    });

    test('lostpointercapture ends the drag', async function (assert) {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
            </Resizable>
          </div>
        </template>
      );

      await triggerEvent('[data-test-handle]', 'pointerdown', {
        button: 0,
        pointerId: 1,
        clientX: 250,
        clientY: 0,
      });
      await triggerEvent('[data-test-handle]', 'lostpointercapture', { pointerId: 1 });

      assert.dom('[data-test-handle]').doesNotHaveAttribute('data-resizing');
      assert.strictEqual(document.body.style.cursor, '', 'body cursor is restored');
    });
  });

  module('constraints', function () {
    test('minSize and maxSize are respected while dragging', async function (assert) {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel @minSize={{20}} @maxSize={{60}} data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
            </Resizable>
          </div>
        </template>
      );

      const total = widthOf('[data-test-a]') + widthOf('[data-test-b]');

      await drag('[data-test-handle]', { from: 300, to: -1000 });

      let a = widthOf('[data-test-a]');

      assert.ok(closeTo(a, total * 0.2), `a stopped at its minSize (${a}px of ${total}px)`);
      assert.dom('[data-test-handle]').hasAria('valuenow', '20');

      await drag('[data-test-handle]', { from: 0, to: 1000 });

      a = widthOf('[data-test-a]');

      assert.ok(closeTo(a, total * 0.6), `a stopped at its maxSize (${a}px of ${total}px)`);
      assert.dom('[data-test-handle]').hasAria('valuenow', '60');
    });

    test('sizes that do not sum to 100 are normalized', async function (assert) {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel @size={{40}} data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel @size={{40}} data-test-b>b</Panel>
              <Handle data-test-handle-2 />
              <Panel @size={{40}} data-test-c>c</Panel>
            </Resizable>
          </div>
        </template>
      );

      assert.dom('[data-test-handle]').hasAria('valuenow', '33');
      assert.dom('[data-test-handle-2]').hasAria('valuenow', '33');
    });

    test('End respects the following panel’s minSize', async function (assert) {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel @minSize={{30}} data-test-b>b</Panel>
            </Resizable>
          </div>
        </template>
      );

      await triggerKeyEvent('[data-test-handle]', 'keydown', 'End');

      assert.dom('[data-test-handle]').hasAria('valuenow', '70');
    });

    test('size sets the initial layout', async function (assert) {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel @size={{30}} data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
            </Resizable>
          </div>
        </template>
      );

      assert.dom('[data-test-handle]').hasAria('valuenow', '30');
    });

    test('a minSize in pixels is respected while dragging', async function (assert) {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel @minSize="150px" data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
            </Resizable>
          </div>
        </template>
      );

      // 150px of the 500px that the two panels share (the handle is 8px)
      assert.dom('[data-test-handle]').hasAria('valuemin', '30');

      await drag('[data-test-handle]', { from: 300, to: -1000 });

      const a = document.querySelector<HTMLElement>('[data-test-a]')?.offsetWidth;

      assert.strictEqual(a, 150, 'a stopped at its minSize');
      assert.dom('[data-test-handle]').hasAria('valuenow', '30');

      await triggerKeyEvent('[data-test-handle]', 'keydown', 'ArrowLeft');

      assert.dom('[data-test-handle]').hasAria('valuenow', '30', 'the keyboard stops there too');
    });

    test('a minSize in pixels holds when the group gets smaller', async function (assert) {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;" data-test-container>
            <Resizable>
              <Panel @minSize="150px" @size={{40}} data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
            </Resizable>
          </div>
        </template>
      );

      assert.strictEqual(
        document.querySelector<HTMLElement>('[data-test-a]')?.offsetWidth,
        200,
        'a starts at 40%'
      );

      const container = document.querySelector<HTMLElement>('[data-test-container]');

      if (!container) throw new Error('Could not find the container');

      container.style.width = '258px';

      assert.strictEqual(
        document.querySelector<HTMLElement>('[data-test-a]')?.offsetWidth,
        150,
        'a keeps 150px, not 40% of 250px'
      );
    });

    test('a minSize in pixels follows the orientation', async function (assert) {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 200px; height: 508px;">
            <Resizable @orientation="vertical">
              <Panel @minSize="150px" data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
            </Resizable>
          </div>
        </template>
      );

      await drag('[data-test-handle]', { from: 300, to: -1000, axis: 'y' });

      assert.strictEqual(
        document.querySelector<HTMLElement>('[data-test-a]')?.offsetHeight,
        150,
        'a stopped at its minSize'
      );
      assert.dom('[data-test-handle]').hasAria('valuemin', '30');
    });
  });

  module('collapsible', function () {
    test('Enter collapses and restores the preceding panel', async function (assert) {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              {{! the border makes the collapsed panel measure > 0px,
                  which must not confuse collapse-state detection }}
              <Panel @collapsible={{true}} style="border: 2px solid" data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
            </Resizable>
          </div>
        </template>
      );

      await triggerKeyEvent('[data-test-handle]', 'keydown', 'Enter');

      assert.dom('[data-test-handle]').hasAria('valuenow', '0');
      assert.dom('[data-test-a]').hasAttribute('data-collapsed');
      assert.ok(widthOf('[data-test-a]') < 5, 'panel is visually collapsed');

      await triggerKeyEvent('[data-test-handle]', 'keydown', 'Enter');

      assert.dom('[data-test-handle]').hasAria('valuenow', '50');
      assert.dom('[data-test-a]').doesNotHaveAttribute('data-collapsed');

      // and again, to assure the toggle keeps working
      await triggerKeyEvent('[data-test-handle]', 'keydown', 'Enter');

      assert.dom('[data-test-a]').hasAttribute('data-collapsed');
    });

    test('dragging far past the minSize collapses; a small overshoot holds at minSize', async function (assert) {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel @collapsible={{true}} @minSize={{20}} data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
            </Resizable>
          </div>
        </template>
      );

      const total = widthOf('[data-test-a]') + widthOf('[data-test-b]');

      // a small overshoot past minSize holds at minSize (20%)
      await drag('[data-test-handle]', { from: total / 2, to: total * 0.15 });

      assert.dom('[data-test-handle]').hasAria('valuenow', '20');
      assert.dom('[data-test-a]').doesNotHaveAttribute('data-collapsed');

      // dragging well past half the minSize snaps closed
      await drag('[data-test-handle]', { from: total * 0.2, to: 0 });

      assert.dom('[data-test-handle]').hasAria('valuenow', '0');
      assert.dom('[data-test-a]').hasAttribute('data-collapsed');

      // dragging further closed keeps it collapsed (no snap back open)
      await drag('[data-test-handle]', { from: 0, to: -50 });

      assert.dom('[data-test-handle]').hasAria('valuenow', '0');
      assert.dom('[data-test-a]').hasAttribute('data-collapsed');

      // dragging back open past the minSize expands again
      await drag('[data-test-handle]', { from: 0, to: total * 0.4 });

      assert.dom('[data-test-handle]').hasAria('valuenow', '40');
      assert.dom('[data-test-a]').doesNotHaveAttribute('data-collapsed');
    });

    test('@collapsed collapses and restores a panel after the handle', async function (assert) {
      class State {
        @tracked closed = false;
      }

      const state = new State();

      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel
                @collapsible={{true}}
                @collapsed={{state.closed}}
                @size={{30}}
                data-test-b
              ><button type="button">in b</button></Panel>
            </Resizable>
          </div>
        </template>
      );

      const total = widthOf('[data-test-a]') + widthOf('[data-test-b]');

      assert.ok(closeTo(widthOf('[data-test-b]'), total * 0.3), 'b starts at its @size');

      state.closed = true;
      await settled();

      assert.dom('[data-test-b]').hasAttribute('data-collapsed').hasAttribute('inert');
      assert.ok(widthOf('[data-test-b]') < 5, 'b is visually collapsed');
      assert.ok(closeTo(widthOf('[data-test-a]'), total), 'a takes the space of b');
      assert.dom('[data-test-handle]').hasAria('valuenow', '100');

      state.closed = false;
      await settled();

      assert.dom('[data-test-b]').doesNotHaveAttribute('data-collapsed');
      assert.dom('[data-test-b]').doesNotHaveAttribute('inert');
      assert.ok(closeTo(widthOf('[data-test-b]'), total * 0.3), 'b gets its size back');
    });

    test('@collapsed on the first render starts the panel at 0', async function (assert) {
      class State {
        @tracked closed = true;
      }

      const state = new State();

      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel
                @collapsible={{true}}
                @collapsed={{state.closed}}
                @size={{25}}
                data-test-a
              >a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
            </Resizable>
          </div>
        </template>
      );

      const total = widthOf('[data-test-a]') + widthOf('[data-test-b]');

      assert.dom('[data-test-a]').hasAttribute('data-collapsed');
      assert.dom('[data-test-handle]').hasAria('valuenow', '0');

      state.closed = false;
      await settled();

      assert.dom('[data-test-handle]').hasAria('valuenow', '25');
      assert.ok(closeTo(widthOf('[data-test-a]'), total * 0.25), 'a opens at its @size');
    });

    test('@onCollapsedChange reports Enter and drags, not @collapsed', async function (assert) {
      class State {
        @tracked closed = false;
      }

      const state = new State();
      const changed = (collapsed: boolean) => assert.step(`collapsed: ${collapsed}`);

      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel
                @collapsible={{true}}
                @collapsed={{state.closed}}
                @onCollapsedChange={{changed}}
                @minSize={{20}}
                data-test-a
              >a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
            </Resizable>
          </div>
        </template>
      );

      const total = widthOf('[data-test-a]') + widthOf('[data-test-b]');

      await triggerKeyEvent('[data-test-handle]', 'keydown', 'Enter');
      await triggerKeyEvent('[data-test-handle]', 'keydown', 'Enter');
      await drag('[data-test-handle]', { from: total / 2, to: 0 });

      state.closed = false;
      await settled();
      state.closed = true;
      await settled();

      assert.verifySteps(['collapsed: true', 'collapsed: false', 'collapsed: true']);
      assert.dom('[data-test-a]').hasAttribute('data-collapsed');
    });

    test('a collapsed panel drops its minSize in pixels', async function (assert) {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel @collapsible={{true}} @minSize="150px" data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
            </Resizable>
          </div>
        </template>
      );

      await triggerKeyEvent('[data-test-handle]', 'keydown', 'Enter');

      assert.dom('[data-test-a]').hasAttribute('data-collapsed');
      assert.strictEqual(document.querySelector<HTMLElement>('[data-test-a]')?.offsetWidth, 0);

      await triggerKeyEvent('[data-test-handle]', 'keydown', 'Enter');

      assert.dom('[data-test-a]').doesNotHaveAttribute('data-collapsed');
      assert.strictEqual(document.querySelector<HTMLElement>('[data-test-a]')?.offsetWidth, 250);
    });

    test('Enter does nothing when the panel is not collapsible', async function (assert) {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
            </Resizable>
          </div>
        </template>
      );

      await triggerKeyEvent('[data-test-handle]', 'keydown', 'Enter');

      assert.dom('[data-test-handle]').hasAria('valuenow', '50');
    });
  });

  module('vertical orientation', function () {
    test('panels stack and resize along the y-axis', async function (assert) {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 200px; height: 408px;">
            <Resizable @orientation="vertical">
              <Panel data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
            </Resizable>
          </div>
        </template>
      );

      assert.dom('[data-test-handle]').hasAria('orientation', 'horizontal');

      const aBefore = heightOf('[data-test-a]');
      const bBefore = heightOf('[data-test-b]');

      assert.ok(closeTo(aBefore, bBefore), `a (${aBefore}px) and b (${bBefore}px) split evenly`);

      await drag('[data-test-handle]', { from: 200, to: 250, axis: 'y' });

      const a = heightOf('[data-test-a]');

      assert.ok(closeTo(a, aBefore + 50), `a grew by 50px (${aBefore}px -> ${a}px)`);
    });

    test('orientation may change while rendered; panels keep their sizes', async function (assert) {
      class State {
        @tracked orientation: 'horizontal' | 'vertical' = 'horizontal';
      }

      const state = new State();

      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 408px;">
            <Resizable @orientation={{state.orientation}}>
              <Panel data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
            </Resizable>
          </div>
        </template>
      );

      await triggerKeyEvent('[data-test-handle]', 'keydown', 'ArrowRight', { shiftKey: true });

      assert.dom('[data-test-handle]').hasAria('orientation', 'vertical');
      assert.dom('[data-test-handle]').hasAria('valuenow', '60');

      state.orientation = 'vertical';
      await settled();

      assert.dom('.ember-primitives__resizable').hasAttribute('data-orientation', 'vertical');
      assert.dom('[data-test-handle]').hasAria('orientation', 'horizontal');
      assert.dom('[data-test-handle]').hasAria('valuenow', '60', 'sizes survive the flip');

      const a = heightOf('[data-test-a]');
      const b = heightOf('[data-test-b]');

      assert.ok(closeTo(a / (a + b), 0.6), `a keeps its 60% share (${a}px of ${a + b}px)`);
    });
  });

  module('nesting', function () {
    test('an inner group resizes independently of the outer group', async function (assert) {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 408px;">
            <Resizable>
              <Panel data-test-left>left</Panel>
              <Handle data-test-outer-handle />
              <Panel data-test-right>
                <Resizable @orientation="vertical">
                  <Panel data-test-top>top</Panel>
                  <Handle data-test-inner-handle />
                  <Panel data-test-bottom>bottom</Panel>
                </Resizable>
              </Panel>
            </Resizable>
          </div>
        </template>
      );

      const topBefore = heightOf('[data-test-top]');
      const bottomBefore = heightOf('[data-test-bottom]');
      const leftBefore = widthOf('[data-test-left]');

      assert.ok(
        closeTo(topBefore, bottomBefore),
        `top (${topBefore}px) and bottom (${bottomBefore}px) split evenly`
      );

      await drag('[data-test-inner-handle]', { from: 200, to: 150, axis: 'y' });

      const top = heightOf('[data-test-top]');

      assert.ok(closeTo(top, topBefore - 50), `top shrank by 50px (${topBefore}px -> ${top}px)`);
      assert.strictEqual(
        widthOf('[data-test-left]'),
        leftBefore,
        'the outer group was not affected'
      );
    });
  });

  module('dynamic panels', function () {
    test('a panel added to a full group takes an equal share', async function (assert) {
      class State {
        @tracked showThird = false;
      }

      const state = new State();

      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
              {{#if state.showThird}}
                <Handle data-test-handle-2 />
                <Panel data-test-c>c</Panel>
              {{/if}}
            </Resizable>
          </div>
        </template>
      );

      assert.dom('[data-test-handle]').hasAria('valuenow', '50');

      state.showThird = true;
      await settled();

      assert.dom('[data-test-handle]').hasAria('valuenow', '33');
      assert.dom('[data-test-handle-2]').hasAria('valuenow', '33');

      const a = widthOf('[data-test-a]');
      const c = widthOf('[data-test-c]');

      assert.ok(closeTo(a, c), `a (${a}px) and c (${c}px) are the same size`);
    });

    test('removing a panel gives its space back proportionally', async function (assert) {
      class State {
        @tracked showThird = true;
      }

      const state = new State();

      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
              {{#if state.showThird}}
                <Handle data-test-handle-2 />
                <Panel data-test-c>c</Panel>
              {{/if}}
            </Resizable>
          </div>
        </template>
      );

      assert.dom('[data-test-handle]').hasAria('valuenow', '33');

      state.showThird = false;
      await settled();

      assert.dom('[data-test-c]').doesNotExist();
      assert.dom('[data-test-handle]').hasAria('valuenow', '50');

      const a = widthOf('[data-test-a]');
      const b = widthOf('[data-test-b]');

      assert.ok(closeTo(a, b), `a (${a}px) and b (${b}px) split the space again`);
    });

    test('a panel added while another group is removed is laid out', async function (assert) {
      class State {
        @tracked showFirstGroup = true;
        @tracked showThird = false;
      }

      const state = new State();

      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            {{#if state.showFirstGroup}}
              <Resizable>
                <Panel>a</Panel>
                <Handle />
                <Panel>b</Panel>
              </Resizable>
            {{/if}}
            <Resizable>
              <Panel data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
              {{#if state.showThird}}
                <Handle data-test-handle-2 />
                <Panel data-test-c>c</Panel>
              {{/if}}
            </Resizable>
          </div>
        </template>
      );

      state.showFirstGroup = false;
      state.showThird = true;
      await settled();

      assert.dom('[data-test-handle]').hasAria('valuenow', '33');
      assert.dom('[data-test-handle-2]').hasAria('valuenow', '33');
    });
  });

  module('mutation efficiency', function () {
    /**
     * Collects every mutation on the given elements, so tests can
     * assert that uninvolved panels are never touched.
     */
    function recordMutations(selectors: string[], options?: MutationObserverInit) {
      const records: string[] = [];
      const observer = new MutationObserver((mutations) => {
        for (const mutation of mutations) {
          records.push(`${mutation.type}:${mutation.attributeName ?? ''}`);
        }
      });

      for (const selector of selectors) {
        const element = document.querySelector(selector);

        if (!element) throw new Error(`Could not find ${selector}`);

        observer.observe(element, options ?? { attributes: true, childList: true, subtree: true });
      }

      return {
        stop() {
          const pending = observer.takeRecords();

          for (const mutation of pending) {
            records.push(`${mutation.type}:${mutation.attributeName ?? ''}`);
          }

          observer.disconnect();

          return records;
        },
      };
    }

    test('an all-default group mounts without writing any styles', async function (assert) {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
              <Handle data-test-handle-2 />
              <Panel data-test-c>c</Panel>
            </Resizable>
          </div>
        </template>
      );

      // equal shares are what the stylesheet already renders,
      // so no inline styles are needed at all
      assert.dom('[data-test-a]').doesNotHaveAttribute('style');
      assert.dom('[data-test-b]').doesNotHaveAttribute('style');
      assert.dom('[data-test-c]').doesNotHaveAttribute('style');
      assert.dom('[data-test-handle]').hasAria('valuenow', '33');
    });

    test('membership changes that keep shares equal write no styles', async function (assert) {
      class State {
        @tracked showThird = false;
      }

      const state = new State();

      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
              {{#if state.showThird}}
                <Handle data-test-handle-2 />
                <Panel data-test-c>c</Panel>
              {{/if}}
            </Resizable>
          </div>
        </template>
      );

      const spy = recordMutations(['[data-test-a]', '[data-test-b]'], { attributes: true });

      state.showThird = true;
      await settled();

      assert.dom('[data-test-a]').doesNotHaveAttribute('style');
      assert.dom('[data-test-b]').doesNotHaveAttribute('style');
      assert.dom('[data-test-c]').doesNotHaveAttribute('style');
      assert.dom('[data-test-handle]').hasAria('valuenow', '33');
      assert.dom('[data-test-handle-2]').hasAria('valuenow', '33');

      assert.deepEqual(spy.stop(), [], 'existing panels saw zero attribute writes');
    });

    test('a resize only materializes styles for the panels that moved', async function (assert) {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
              <Handle data-test-handle-2 />
              <Panel data-test-c>c</Panel>
            </Resizable>
          </div>
        </template>
      );

      const cBefore = widthOf('[data-test-c]');

      await triggerKeyEvent('[data-test-handle]', 'keydown', 'ArrowRight', { shiftKey: true });

      assert.dom('[data-test-a]').hasAttribute('style');
      assert.dom('[data-test-b]').hasAttribute('style');
      assert.dom('[data-test-c]').doesNotHaveAttribute('style');
      assert.strictEqual(widthOf('[data-test-c]'), cBefore, 'c still renders the same size');
      assert.dom('[data-test-handle]').hasAria('valuenow', '43');
    });

    test('panels not adjacent to the dragged handle are never touched', async function (assert) {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
              <Handle data-test-handle-2 />
              <Panel style="min-width: 200px" data-test-c>c</Panel>
            </Resizable>
          </div>
        </template>
      );

      const spy = recordMutations(['[data-test-c]']);

      await drag('[data-test-handle]', { from: 100, to: 130 });
      await drag('[data-test-handle]', { from: 130, to: 110 });

      assert.deepEqual(spy.stop(), [], 'panel c saw zero mutations during the drags');
    });

    test('keyboard resizes do not touch non-adjacent panels', async function (assert) {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
              <Handle data-test-handle-2 />
              <Panel style="min-width: 200px" data-test-c>c</Panel>
            </Resizable>
          </div>
        </template>
      );

      const spy = recordMutations(['[data-test-c]']);

      await triggerKeyEvent('[data-test-handle]', 'keydown', 'ArrowRight');
      await triggerKeyEvent('[data-test-handle]', 'keydown', 'ArrowRight');

      assert.deepEqual(spy.stop(), [], 'panel c saw zero mutations');
    });

    test('resizing a nested group does not touch the outer group', async function (assert) {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 408px;">
            <Resizable>
              <Panel data-test-left>left</Panel>
              <Handle data-test-outer-handle />
              <Panel data-test-right>
                <Resizable @orientation="vertical">
                  <Panel data-test-top>top</Panel>
                  <Handle data-test-inner-handle />
                  <Panel data-test-bottom>bottom</Panel>
                </Resizable>
              </Panel>
            </Resizable>
          </div>
        </template>
      );

      // the right panel contains the inner group, so only observe its
      // own attributes (not its subtree)
      const spy = recordMutations(
        ['[data-test-left]', '[data-test-right]', '[data-test-outer-handle]'],
        {
          attributes: true,
        }
      );

      await drag('[data-test-inner-handle]', { from: 200, to: 150, axis: 'y' });

      assert.deepEqual(spy.stop(), [], 'the outer group was never touched');
    });

    test('interactions that change nothing write nothing', async function (assert) {
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel @minSize={{20}} data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
            </Resizable>
          </div>
        </template>
      );

      // pin the boundary at panel a's minSize
      await drag('[data-test-handle]', { from: 250, to: -1000 });

      const spy = recordMutations(['[data-test-a]', '[data-test-b]']);

      // Enter on a non-collapsible panel is a no-op
      await triggerKeyEvent('[data-test-handle]', 'keydown', 'Enter');

      // dragging further past the limit changes nothing
      await drag('[data-test-handle]', { from: 0, to: -500 });

      assert.deepEqual(spy.stop(), [], 'no writes for no-op interactions');
    });

    test('content changes inside a panel do not relayout the group', async function (assert) {
      class State {
        @tracked split = false;
      }

      const state = new State();
      const onOuterLayout = () => assert.step('outer-layout');

      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable @onLayoutChange={{onOuterLayout}}>
              <Panel data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
              <Handle data-test-handle-2 />
              <Panel data-test-c>
                {{#if state.split}}
                  <Resizable @orientation="vertical">
                    <Panel data-test-inner-a>inner a</Panel>
                    <Handle data-test-inner-handle />
                    <Panel data-test-inner-b>inner b</Panel>
                  </Resizable>
                {{else}}
                  c
                {{/if}}
              </Panel>
            </Resizable>
          </div>
        </template>
      );

      assert.verifySteps(['outer-layout'], 'initial layout');

      // splitting the last panel's *content* does not change the
      // outer group's membership
      state.split = true;
      await settled();

      assert.dom('[data-test-inner-handle]').exists('the nested group rendered');
      assert.verifySteps([], 'no outer relayout for a nested split');

      // resizing the nested group does not affect the outer group either
      await triggerKeyEvent('[data-test-inner-handle]', 'keydown', 'ArrowDown');

      assert.verifySteps([], 'no outer relayout for a nested resize');
    });

    test('splitting the last panel in place: nothing outside it is touched at all', async function (assert) {
      class State {
        @tracked split = false;
      }

      const state = new State();

      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
              <Handle data-test-handle-2 />
              <Panel data-test-c>
                {{#if state.split}}
                  <Resizable @orientation="vertical">
                    <Panel data-test-inner-a>inner a</Panel>
                    <Handle data-test-inner-handle />
                    <Panel data-test-inner-b>inner b</Panel>
                  </Resizable>
                {{else}}
                  c
                {{/if}}
              </Panel>
            </Resizable>
          </div>
        </template>
      );

      /**
       * The strictest form of the guarantee: the split panel only
       * gains children -- every element that survives the split (the
       * other panels, ALL of their contents, both handles, and the
       * split panel's own attributes) sees zero mutation records.
       */
      const survivors = recordMutations([
        '[data-test-a]',
        '[data-test-b]',
        '[data-test-handle]',
        '[data-test-handle-2]',
      ]);
      const splitPanel = recordMutations(['[data-test-c]'], { attributes: true });

      state.split = true;
      await settled();

      assert.dom('[data-test-inner-handle]').exists('the nested group rendered');
      assert.deepEqual(survivors.stop(), [], 'surviving panels and handles saw zero mutations');
      assert.deepEqual(splitPanel.stop(), [], 'the split panel itself only gained children');
    });

    test('replacing the last panel with a split (new elements) leaves survivors untouched', async function (assert) {
      class State {
        @tracked split = false;
      }

      const state = new State();

      // both branches render a trailing handle + panel, but toggling
      // replaces those elements entirely -- the shape a tree-driven
      // {{#each}} produces when a leaf is wrapped in a nested group
      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable>
              <Panel data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
              {{#if state.split}}
                <Handle data-test-handle-2 />
                <Panel data-test-c>
                  <Resizable @orientation="vertical">
                    <Panel data-test-inner-a>inner a</Panel>
                    <Handle data-test-inner-handle />
                    <Panel data-test-inner-b>inner b</Panel>
                  </Resizable>
                </Panel>
              {{else}}
                <Handle data-test-handle-2 />
                <Panel data-test-c>c</Panel>
              {{/if}}
            </Resizable>
          </div>
        </template>
      );

      const survivors = recordMutations(['[data-test-a]', '[data-test-b]', '[data-test-handle]']);

      state.split = true;
      await settled();

      assert.dom('[data-test-inner-handle]').exists('the nested group rendered');
      assert.dom('[data-test-handle-2]').hasAria('valuenow', '33', 'the new handle is wired up');
      assert.deepEqual(survivors.stop(), [], 'surviving panels and handle saw zero mutations');
    });
  });

  module('@onLayoutChange', function () {
    test('reports sizes when the layout changes', async function (assert) {
      let latest: number[] = [];
      const onLayoutChange = (sizes: number[]) => {
        latest = sizes;
        assert.step('layout-changed');
      };

      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable @onLayoutChange={{onLayoutChange}}>
              <Panel data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
            </Resizable>
          </div>
        </template>
      );

      assert.verifySteps(['layout-changed'], 'initial layout is reported');

      await triggerKeyEvent('[data-test-handle]', 'keydown', 'ArrowRight');

      assert.verifySteps(['layout-changed'], 'keyboard resize is reported');
      assert.deepEqual(
        latest.map((size) => Math.round(size)),
        [51, 49]
      );
    });

    test('drags past a limit do not re-report unchanged sizes', async function (assert) {
      const onLayoutChange = () => assert.step('layout-changed');

      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable @onLayoutChange={{onLayoutChange}}>
              <Panel @minSize={{20}} data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
            </Resizable>
          </div>
        </template>
      );

      assert.verifySteps(['layout-changed'], 'initial layout');

      await triggerEvent('[data-test-handle]', 'pointerdown', {
        button: 0,
        pointerId: 1,
        clientX: 250,
        clientY: 0,
      });
      await triggerEvent('[data-test-handle]', 'pointermove', {
        pointerId: 1,
        clientX: -1000,
        clientY: 0,
      });

      assert.dom('[data-test-handle]').hasAria('valuenow', '20');
      assert.verifySteps(['layout-changed'], 'hitting the limit is reported once');

      // further movement past the limit changes nothing
      await triggerEvent('[data-test-handle]', 'pointermove', {
        pointerId: 1,
        clientX: -2000,
        clientY: 0,
      });
      await triggerEvent('[data-test-handle]', 'pointermove', {
        pointerId: 1,
        clientX: -3000,
        clientY: 0,
      });
      await triggerEvent('[data-test-handle]', 'pointerup', { pointerId: 1 });

      assert.verifySteps([], 'no re-reports while pinned at the limit');
    });

    test('panels added mid-drag are included in subsequent reports', async function (assert) {
      class State {
        @tracked showThird = false;
      }

      const state = new State();

      let latest: number[] = [];
      const onLayoutChange = (sizes: number[]) => (latest = sizes);

      await render(
        <template>
          {{! template-lint-disable no-inline-styles }}
          <div style="width: 508px; height: 200px;">
            <Resizable @onLayoutChange={{onLayoutChange}}>
              <Panel data-test-a>a</Panel>
              <Handle data-test-handle />
              <Panel data-test-b>b</Panel>
              {{#if state.showThird}}
                <Handle data-test-handle-2 />
                <Panel data-test-c>c</Panel>
              {{/if}}
            </Resizable>
          </div>
        </template>
      );

      await triggerEvent('[data-test-handle]', 'pointerdown', {
        button: 0,
        pointerId: 1,
        clientX: 250,
        clientY: 0,
      });
      await triggerEvent('[data-test-handle]', 'pointermove', {
        pointerId: 1,
        clientX: 240,
        clientY: 0,
      });

      assert.strictEqual(latest.length, 2, 'two panels reported while dragging');

      state.showThird = true;
      await settled();

      await triggerEvent('[data-test-handle]', 'pointermove', {
        pointerId: 1,
        clientX: 230,
        clientY: 0,
      });
      await triggerEvent('[data-test-handle]', 'pointerup', { pointerId: 1 });

      assert.strictEqual(latest.length, 3, 'the panel added mid-drag is included in reports');
    });
  });
});
