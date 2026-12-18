import { find, render, settled, waitUntil } from '@ember/test-helpers';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';

import { Popover } from 'ember-primitives';

/**
 * The `toggle` event of a popover comes in a task after `showPopover()`.
 */
async function toggled() {
  await new Promise((resolve) => setTimeout(resolve));
  await settled();
}

function content() {
  const element = find('#closed-content');

  if (!(element instanceof HTMLElement)) throw new Error('No content');

  return element;
}

function reference() {
  const element = find('#closed-reference');

  if (!(element instanceof HTMLElement)) throw new Error('No reference');

  return element;
}

/**
 * The content is below the reference, so its top is the bottom of the reference.
 */
function isBelowReference() {
  return (
    Math.abs(content().getBoundingClientRect().top - reference().getBoundingClientRect().bottom) < 1
  );
}

module('<Popover /> | closed content', function (hooks) {
  setupRenderingTest(hooks);

  test('content is open while it renders, by default', async function (assert) {
    await render(
      <template>
        <Popover as |p|>
          <button id="closed-reference" type="button" {{p.reference}}>reference</button>
          <p.Content id="closed-content">content</p.Content>
        </Popover>
      </template>
    );

    assert.true(content().matches(':popover-open'));
    await waitUntil(isBelowReference);
    assert.true(isBelowReference(), 'it is placed below its reference');
  });

  test('with @open={{false}}, the content is placed each time it opens', async function (assert) {
    await render(
      <template>
        <div style="padding: 2rem">
          <Popover as |p|>
            <button id="closed-reference" type="button" {{p.reference}}>reference</button>
            <p.Content id="closed-content" @open={{false}}>content</p.Content>
          </Popover>
        </div>
      </template>
    );

    assert.false(content().matches(':popover-open'), 'it is closed');

    content().showPopover();
    await toggled();
    await waitUntil(isBelowReference);
    assert.true(isBelowReference(), 'it is placed below its reference when it opens');

    content().hidePopover();
    await toggled();

    const top = content().style.top;

    reference().style.marginTop = '100px';
    window.dispatchEvent(new Event('resize'));
    await toggled();

    assert.strictEqual(content().style.top, top, 'while it is closed, a resize does not place it');

    content().showPopover();
    await toggled();
    await waitUntil(isBelowReference);
    assert.true(isBelowReference(), 'it follows the reference when it opens again');
  });
});
