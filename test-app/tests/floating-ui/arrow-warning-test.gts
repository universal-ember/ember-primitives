import { render, settled } from '@ember/test-helpers';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';

import { Popover } from 'ember-primitives';

import { resetTestingContainerDimensions, USE_ANCHOR_POSITIONING } from './test-helpers';

module('<Popover> arrow warning', function (hooks) {
  setupRenderingTest(hooks);

  let warnings: string[] = [];
  let warn = console.warn;

  hooks.beforeEach(function () {
    resetTestingContainerDimensions();
    warnings = [];
    warn = console.warn;
    console.warn = (...args: unknown[]) => warnings.push(String(args[0]));
  });

  hooks.afterEach(function () {
    console.warn = warn;
  });

  test('a filter on the floating element warns only with CSS anchor positioning', async function (assert) {
    await render(
      <template>
        <Popover as |p|>
          <button type="button" {{p.reference}}>Anchor</button>
          <p.Content style="filter: drop-shadow(0 2px 4px black)">
            <div style="width: 8px; height: 8px" {{p.arrow}}></div>
            Content
          </p.Content>
        </Popover>
      </template>
    );

    await new Promise(requestAnimationFrame);
    await new Promise(requestAnimationFrame);
    await settled();

    const arrowWarnings = warnings.filter((message) =>
      message.includes('an arrow cannot find its reference element')
    );

    /**
     * Floating UI places the arrow from its own measurements, so the filter does not break it.
     */
    assert.strictEqual(arrowWarnings.length, USE_ANCHOR_POSITIONING ? 1 : 0);
  });
});
