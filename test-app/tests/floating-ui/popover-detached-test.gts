import { render } from '@ember/test-helpers';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';

import { modifier } from 'ember-modifier';
import { Popover } from 'ember-primitives';

module('<Popover /> | content in a detached element', function (hooks) {
  setupRenderingTest(hooks);

  test('shows once the element joins the document in the same render', async function (assert) {
    /**
     * Like a window that renders into a slot before its container attaches the slot.
     */
    const detached = document.createElement('div');
    const attach = modifier((element: Element) => {
      element.append(detached);
    });

    await render(
      <template>
        {{#in-element detached insertBefore=null}}
          <Popover as |p|>
            <button type="button" {{p.reference}}>reference</button>
            <p.Content id="detached-content">content</p.Content>
          </Popover>
        {{/in-element}}
        <div {{attach}}></div>
      </template>
    );

    const content = document.querySelector('#detached-content');

    assert.true(content?.isConnected, 'the content is in the document');
    assert.true(content?.matches(':popover-open'), 'the content is in the top layer');
  });
});
