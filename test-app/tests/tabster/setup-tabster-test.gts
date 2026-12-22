import { destroy } from '@ember/destroyable';
import { focus, render, triggerKeyEvent } from '@ember/test-helpers';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';

import { ToggleGroup } from 'ember-primitives';
import { setupTabster } from 'ember-primitives/tabster';

import type { TestContext } from '@ember/test-helpers';

module('setupTabster', function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(async function (this: TestContext) {
    await setupTabster(this.owner, { setTabsterRoot: false });
    document.querySelector('#ember-testing')?.setAttribute('data-tabster', '{ "root": {} }');
  });

  test('a context can be destroyed before setup finishes', async function (assert) {
    const other = {};
    const setup = setupTabster(other, { setTabsterRoot: false });

    destroy(other);
    await setup;
    assert.step('setup finished');

    await render(
      <template>
        <ToggleGroup as |x|>
          <x.Item @value="a" id="a">a</x.Item>
          <x.Item @value="b" id="b">b</x.Item>
        </ToggleGroup>
      </template>
    );

    await focus('#a');
    await triggerKeyEvent('#a', 'keydown', 'ArrowRight');
    assert.step(`focused:${document.activeElement?.id}`);

    assert.verifySteps(['setup finished', 'focused:b']);
  });
});
