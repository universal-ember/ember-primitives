import { render } from '@ember/test-helpers';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';

import { ExternalLink } from 'ember-primitives/components/external-link';

import { audit } from '../axe.ts';

module('<ExternalLink> | axe', function (hooks) {
  setupRenderingTest(hooks);

  test('has no axe violations', async function (assert) {
    await render(
      <template>
        <ExternalLink href="https://developer.mozilla.org">MDN</ExternalLink>
      </template>
    );

    await audit(assert);
  });
});
