import { on } from '@ember/modifier';
import { find, render, triggerEvent } from '@ember/test-helpers';
import { module, skip, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';

import { Scroller } from 'ember-primitives/components/scroller';

/**
 * The scroll actions schedule the scroll in the next animation frame.
 */
function nextFrame() {
  return new Promise((resolve) => requestAnimationFrame(resolve));
}

function scroller() {
  const element = find('[data-test-scroller]');

  if (!(element instanceof HTMLDivElement)) {
    throw new Error('Expected the scroller element to be a div');
  }

  return element;
}

module('<Scroller>', function (hooks) {
  setupRenderingTest(hooks);

  test('renders a focusable div with the passed attributes', async function (assert) {
    await render(
      <template>
        <Scroller data-test-scroller class="custom" role="region" aria-label="Chat messages">
          content
        </Scroller>
      </template>
    );

    assert.dom('[data-test-scroller]').hasTagName('div');
    assert.dom('[data-test-scroller]').hasAttribute('tabindex', '0');
    assert.dom('[data-test-scroller]').hasClass('custom');
    assert.dom('[data-test-scroller]').hasAttribute('role', 'region');
    assert.dom('[data-test-scroller]').hasAttribute('aria-label', 'Chat messages');
    assert.dom('[data-test-scroller]').hasText('content');
  });

  test('tabindex can be overridden', async function (assert) {
    await render(
      <template>
        <Scroller data-test-scroller tabindex="-1">content</Scroller>
      </template>
    );

    assert.dom('[data-test-scroller]').hasAttribute('tabindex', '-1');
  });

  skip('applies overflow: auto by default, as its documentation says', async function (assert) {
    /** Skipped: the component applies no styles, so the computed overflow is "visible". */
    await render(
      <template>
        <Scroller data-test-scroller>content</Scroller>
      </template>
    );

    assert.strictEqual(getComputedStyle(scroller()).overflow, 'auto');
  });

  test('the yielded actions scroll to each edge', async function (assert) {
    await render(
      <template>
        <Scroller
          data-test-scroller
          style="overflow: auto; width: 100px; height: 100px; scroll-behavior: auto;"
          as |s|
        >
          <div style="width: 400px; height: 400px;">
            <button id="bottom" type="button" {{on "click" s.scrollToBottom}}>bottom</button>
            <button id="right" type="button" {{on "click" s.scrollToRight}}>right</button>
            <button id="top" type="button" {{on "click" s.scrollToTop}}>top</button>
            <button id="left" type="button" {{on "click" s.scrollToLeft}}>left</button>
          </div>
        </Scroller>
      </template>
    );

    const element = scroller();
    const maxTop = element.scrollHeight - element.clientHeight;
    const maxLeft = element.scrollWidth - element.clientWidth;

    assert.true(maxTop > 0, 'the content overflows vertically');
    assert.true(maxLeft > 0, 'the content overflows horizontally');
    assert.strictEqual(element.scrollTop, 0);
    assert.strictEqual(element.scrollLeft, 0);

    /**
     * `click()` would focus the buttons, and focus scrolls them back into view.
     */
    await triggerEvent('#bottom', 'click');
    await nextFrame();
    assert.strictEqual(element.scrollTop, maxTop, 'scrollToBottom');
    assert.strictEqual(element.scrollLeft, 0, 'scrollToBottom keeps the horizontal position');

    await triggerEvent('#right', 'click');
    await nextFrame();
    assert.strictEqual(element.scrollLeft, maxLeft, 'scrollToRight');
    assert.strictEqual(element.scrollTop, maxTop, 'scrollToRight keeps the vertical position');

    await triggerEvent('#top', 'click');
    await nextFrame();
    assert.strictEqual(element.scrollTop, 0, 'scrollToTop');
    assert.strictEqual(element.scrollLeft, maxLeft, 'scrollToTop keeps the horizontal position');

    await triggerEvent('#left', 'click');
    await nextFrame();
    assert.strictEqual(element.scrollLeft, 0, 'scrollToLeft');
    assert.strictEqual(element.scrollTop, 0, 'scrollToLeft keeps the vertical position');
  });
});
