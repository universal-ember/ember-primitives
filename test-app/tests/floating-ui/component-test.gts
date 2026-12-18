import { render } from '@ember/test-helpers';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';

import { FloatingUI } from 'ember-primitives/floating-ui';

import { resetTestingContainerDimensions, USE_ANCHOR_POSITIONING } from './test-helpers';

/**
 * These tests read the Floating UI `data`, which CSS anchor positioning does not have.
 */
module.if('floating-ui (strict mode)', !USE_ANCHOR_POSITIONING, function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(function () {
    resetTestingContainerDimensions();
  });

  test('it renders', async function (assert) {
    await render(
      <template>
        <FloatingUI as |reference floating util|>
          <div id="hook" {{reference}} style="width: 200px; height: 40px">
            {{util.data.rects.reference.width}}
            {{util.data.rects.reference.height}}
          </div>
          <div id="loop" {{floating}} style="width: 200px; height: 400px">
            {{util.data.rects.floating.width}}
            {{util.data.rects.floating.height}}
          </div>
        </FloatingUI>
      </template>
    );

    assert.dom('#hook').hasText('200 40', 'reference element has expected dimensions');
    assert.dom('#loop').hasText('200 400', 'floating element has expected dimensions');
    assert.dom('#loop').hasAttribute('style');
    assert.dom('#loop').hasStyle({
      position: 'fixed',
      top: '40px',
      left: '0px',
    });
  });
});
