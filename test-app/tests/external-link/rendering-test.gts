import { render } from '@ember/test-helpers';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';

import { ExternalLink } from 'ember-primitives/components/external-link';

module('<ExternalLink>', function (hooks) {
  setupRenderingTest(hooks);

  test('opens in a new tab without referrer or opener', async function (assert) {
    await render(
      <template>
        <ExternalLink href="https://developer.mozilla.org">MDN</ExternalLink>
      </template>
    );

    assert.dom('a').hasAttribute('href', 'https://developer.mozilla.org');
    assert.dom('a').hasAttribute('target', '_blank');
    assert.dom('a').hasAttribute('rel', 'noreferrer noopener');
    assert.dom('a').hasText('MDN');
  });

  test('passes other attributes to the anchor', async function (assert) {
    await render(
      <template>
        <ExternalLink
          href="https://example.com"
          class="custom"
          data-test-link
          aria-describedby="hint"
        >
          Example
        </ExternalLink>
      </template>
    );

    assert.dom('[data-test-link]').hasTagName('a');
    assert.dom('[data-test-link]').hasClass('custom');
    assert.dom('[data-test-link]').hasAttribute('aria-describedby', 'hint');
    assert.dom('[data-test-link]').hasAttribute('target', '_blank');
  });

  test('without an href, the href is a placeholder', async function (assert) {
    await render(
      <template>
        <ExternalLink>No href</ExternalLink>
      </template>
    );

    assert.dom('a').hasAttribute('href', '##missing##');
  });
});
