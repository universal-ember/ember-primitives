import { render } from '@ember/test-helpers';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';

import { Shadowed } from 'ember-primitives';

import { findShadow } from 'ember-primitives/test-support';

module('Rendering | <Shadowed @includeStyles>', function (hooks) {
  setupRenderingTest(hooks);

  let style: HTMLStyleElement;
  let icon: HTMLLinkElement;

  hooks.beforeEach(function () {
    style = document.createElement('style');
    style.textContent = '.from-head-style { color: rgb(1, 2, 3); }';
    icon = document.createElement('link');
    icon.rel = 'icon';
    icon.href = '/favicon-for-shadowed-test.ico';
    document.head.append(style, icon);
  });

  hooks.afterEach(function () {
    style.remove();
    icon.remove();
  });

  test('copies <style> tags and skips non-stylesheet links', async function (assert) {
    await render(
      <template>
        <Shadowed @includeStyles={{true}}>
          <p class="from-head-style">in shadow</p>
        </Shadowed>
      </template>
    );

    const shadowRoot = findShadow()?.shadowRoot;
    const css = Array.from(
      shadowRoot?.querySelectorAll('style') ?? [],
      (el) => el.textContent ?? ''
    ).join('\n');

    assert.true(css.includes('.from-head-style'), 'the <style> from <head> is copied');
    assert.false(css.includes('favicon-for-shadowed-test'), 'the icon <link> is not imported');

    const paragraph = shadowRoot?.querySelector('.from-head-style');
    const color = paragraph ? getComputedStyle(paragraph).color : undefined;

    assert.strictEqual(color, 'rgb(1, 2, 3)', 'the copied style applies');
  });
});
