import { render } from '@ember/test-helpers';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';

import { Scroller } from 'ember-primitives/components/scroller';

import { audit } from '../axe.ts';

module('<Scroller> | axe', function (hooks) {
  setupRenderingTest(hooks);

  test('has no axe violations when the content overflows', async function (assert) {
    await render(
      <template>
        <Scroller
          role="region"
          aria-label="Messages"
          style="overflow: auto; width: 100px; height: 100px;"
        >
          <p style="width: 400px; height: 400px;">Long content</p>
        </Scroller>
      </template>
    );

    await audit(assert);
  });
});
