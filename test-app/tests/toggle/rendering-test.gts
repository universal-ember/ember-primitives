import { click, render } from '@ember/test-helpers';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';

import { Toggle } from 'ember-primitives';

module('Rendering | <Toggle>', function (hooks) {
  setupRenderingTest(hooks);

  test('it toggles without arguments', async function (assert) {
    await render(
      <template>
        <Toggle>bold</Toggle>
      </template>
    );

    assert.dom('button').hasAria('pressed', 'false');

    await click('button');
    assert.dom('button').hasAria('pressed', 'true');

    await click('button');
    assert.dom('button').hasAria('pressed', 'false');
  });

  test('@onChange without @pressed still updates the state', async function (assert) {
    const handleChange = (value: unknown, pressed: boolean) =>
      assert.step(`onChange:${String(value)}:${String(pressed)}`);

    await render(
      <template>
        <Toggle @value="bold" @onChange={{handleChange}} as |pressed|>
          {{if pressed "on" "off"}}
        </Toggle>
      </template>
    );

    assert.dom('button').hasAria('pressed', 'false').hasText('off');

    await click('button');
    assert.dom('button').hasAria('pressed', 'true').hasText('on');

    await click('button');
    assert.dom('button').hasAria('pressed', 'false').hasText('off');

    assert.verifySteps(['onChange:bold:true', 'onChange:bold:false']);
  });
});
