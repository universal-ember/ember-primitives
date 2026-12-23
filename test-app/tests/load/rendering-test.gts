import { find, render } from '@ember/test-helpers';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';

import { load } from 'ember-primitives/load';

module('Rendering | load', function (hooks) {
  setupRenderingTest(hooks);

  test('it works with no function', async function (assert) {
    const Loader = load(<template>hi</template>);
    const step = (msg: string) => assert.step(msg);

    await render(
      <template>
        <div id="output"><Loader>
            <:loading>
              {{step "loading"}}
            </:loading>
            <:error>
              {{step "error"}}
            </:error>
            <:success as |comp|>
              {{step "success"}}
              <comp />
            </:success>
          </Loader></div>
      </template>
    );

    assert.verifySteps(['success']);
    assert.dom().hasText('hi');
    assert.strictEqual(find('#output')?.innerHTML.trim(), 'hi', 'there are no elements');
  });

  test('it works with no promise', async function (assert) {
    const Loader = load(() => <template>hi</template>);
    const step = (msg: string) => assert.step(msg);

    await render(
      <template>
        <div id="output"><Loader>
            <:loading>
              {{step "loading"}}
            </:loading>
            <:error>
              {{step "error"}}
            </:error>
            <:success as |component|>
              {{step "success"}}
              <component />
            </:success>
          </Loader></div>
      </template>
    );

    assert.verifySteps(['success']);
    assert.dom().hasText('hi');
    assert.strictEqual(find('#output')?.innerHTML.trim(), 'hi', 'there are no elements');
  });

  test('it works with a resolved promise', async function (assert) {
    const Hi = <template>hi</template>;
    const Loader = load(() => Promise.resolve(Hi));
    const step = (msg: string) => assert.step(msg);

    await render(
      <template>
        <div id="output"><Loader>
            <:loading>
              {{step "loading"}}
            </:loading>
            <:error>
              {{step "error"}}
            </:error>
            <:success as |component|>
              {{step "success"}}
              <component />
            </:success>
          </Loader></div>
      </template>
    );

    assert.verifySteps(['loading', 'success']);
    assert.dom().hasText('hi');
    assert.strictEqual(find('#output')?.innerHTML.trim(), 'hi', 'there are no elements');
  });

  test('it works with a promise', async function (assert) {
    const Hi = <template>hi</template>;
    const Loader = load(async () => {
      await Promise.resolve();

      return Hi;
    });

    const step = (msg: string) => assert.step(msg);

    await render(
      <template>
        <div id="output"><Loader>
            <:loading>
              {{step "loading"}}
            </:loading>
            <:error>
              {{step "error"}}
            </:error>
            <:success as |component|>
              {{step "success"}}
              <component />
            </:success>
          </Loader></div>
      </template>
    );

    assert.verifySteps(['loading', 'success']);
    assert.dom().hasText('hi');
    assert.strictEqual(find('#output')?.innerHTML.trim(), 'hi', 'there are no elements');
  });
  test('it renders the resolved component when there is no success block', async function (assert) {
    const Hi = <template>hi</template>;
    const Loader = load(async () => {
      await Promise.resolve();

      return Hi;
    });

    const step = (msg: string) => assert.step(msg);

    await render(
      <template>
        <Loader>
          <:loading>
            {{step "loading"}}
          </:loading>
          <:error>
            {{step "error"}}
          </:error>
        </Loader>
      </template>
    );

    assert.verifySteps(['loading']);
    assert.dom().hasText('hi');
  });
});
