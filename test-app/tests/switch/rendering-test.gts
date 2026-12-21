import { click, render } from '@ember/test-helpers';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';

import { Switch } from 'ember-primitives/components/switch';

module('Switch', function (hooks) {
  setupRenderingTest(hooks);

  test('it yields only 3 things', async function (assert) {
    let keys: any = [];
    const capture = (obj: any) => (keys = Object.keys(obj));

    await render(
      <template>
        <Switch as |s|>
          {{! @glint-expect-error }}
          {{capture s}}
        </Switch>
      </template>
    );
    assert.deepEqual(keys, ['isChecked', 'Control', 'Label']);
  });

  test('togglin', async function (assert) {
    const capture = (x: boolean) => assert.step(String(x));

    await render(
      <template>
        <Switch as |s|>
          {{capture s.isChecked}}
          <s.Control />
          <s.Label>hi</s.Label>
        </Switch>
      </template>
    );

    assert.verifySteps(['false']);

    await click('[role=switch]');
    assert.verifySteps(['true']);

    await click('[role=switch]');
    assert.verifySteps(['false']);
  });

  test('@onChange is called with (checked: boolean, event: Event)', async function (assert) {
    const calls: Array<[boolean, Event]> = [];
    const handleChange = (checked: boolean, event: Event) => calls.push([checked, event]);

    await render(
      <template>
        <Switch @onChange={{handleChange}} as |s|>
          <s.Control />
        </Switch>
      </template>
    );

    await click('[role=switch]');
    assert.strictEqual(calls.length, 1, 'onChange called once');
    assert.true(calls[0]?.[0], 'first arg is new checked state (true)');
    assert.ok(calls[0]?.[1] instanceof Event, 'second arg is an Event');
  });

  test('@onChange without @checked still updates the state', async function (assert) {
    const handleChange = (checked: boolean) => assert.step(`onChange:${checked}`);
    const capture = (x: boolean) => assert.step(`isChecked:${x}`);

    await render(
      <template>
        <Switch @onChange={{handleChange}} as |s|>
          {{capture s.isChecked}}
          <s.Control />
        </Switch>
      </template>
    );

    assert.verifySteps(['isChecked:false']);

    await click('[role=switch]');
    assert.verifySteps(['onChange:true', 'isChecked:true']);
    assert.dom('[role=switch]').isChecked().hasAttribute('data-state', 'on');

    await click('[role=switch]');
    assert.verifySteps(['onChange:false', 'isChecked:false']);
    assert.dom('[role=switch]').isNotChecked().hasAttribute('data-state', 'off');
  });

  test('the native checked state is the only state', async function (assert) {
    await render(
      <template>
        <Switch @checked={{true}} as |s|>
          <s.Control aria-label="Wifi" />
        </Switch>
      </template>
    );

    assert.dom('[role="switch"]').isChecked();
    assert.dom('[role="switch"]').hasAria('label', 'Wifi');
    assert.dom('[role="switch"]').doesNotHaveAria('checked');
  });
});
