import { tracked } from '@glimmer/tracking';
import { renderSettled } from '@ember/renderer';
import { findAll, render, settled } from '@ember/test-helpers';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';

import { IncrementalEach } from 'ember-primitives';

module('Rendering | IncrementalEach', function (hooks) {
  setupRenderingTest(hooks);

  test('renders every item across batches by the time we settle', async function (assert) {
    const items = Array.from({ length: 25 }, (_, i) => `item-${i}`);

    await render(
      <template>
        <ul>
          <IncrementalEach @items={{items}} @batchSize={{10}} as |item|>
            <li class="row">{{item}}</li>
          </IncrementalEach>
        </ul>
      </template>
    );

    assert.strictEqual(findAll('.row').length, 25, 'all items rendered after settle');
  });

  test('default batch size is 50', async function (assert) {
    const items = Array.from({ length: 60 }, (_, i) => i);

    await render(
      <template>
        <IncrementalEach @items={{items}} as |item|>
          <span class="row">{{item}}</span>
        </IncrementalEach>
      </template>
    );

    assert.strictEqual(findAll('.row').length, 60, 'renders all items by the time we settle');
  });

  test('yields item and index', async function (assert) {
    const items = ['a', 'b', 'c'];

    await render(
      <template>
        <IncrementalEach @items={{items}} @batchSize={{10}} as |item index|>
          <span class="row" data-index={{index}}>{{item}}</span>
        </IncrementalEach>
      </template>
    );

    const rows = findAll('.row');

    assert.strictEqual(rows.length, 3);
    assert.strictEqual(rows[0]?.textContent, 'a');
    assert.strictEqual(rows[0]?.getAttribute('data-index'), '0');
    assert.strictEqual(rows[2]?.textContent, 'c');
    assert.strictEqual(rows[2]?.getAttribute('data-index'), '2');
  });

  test('an empty collection renders nothing', async function (assert) {
    const items: string[] = [];

    await render(
      <template>
        <IncrementalEach @items={{items}} as |item|>
          <span class="row">{{item}}</span>
        </IncrementalEach>
      </template>
    );

    assert.strictEqual(findAll('.row').length, 0);
  });

  test('replacing @items restarts rendering with the new collection', async function (assert) {
    class State {
      @tracked items: string[] = Array.from({ length: 3 }, (_, i) => `a-${i}`);
    }

    const state = new State();

    await render(
      <template>
        <IncrementalEach @items={{state.items}} @batchSize={{5}} as |item|>
          <span class="row">{{item}}</span>
        </IncrementalEach>
      </template>
    );

    assert.strictEqual(findAll('.row').length, 3, 'initial collection rendered');

    state.items = Array.from({ length: 7 }, (_, i) => `b-${i}`);
    await settled();

    assert.strictEqual(findAll('.row').length, 7, 'new collection rendered');
    assert.dom('.row').hasText('b-0', 'first row belongs to the new collection');
  });

  test('changing tracked state on one item only re-renders that item', async function (assert) {
    class Row {
      @tracked label: string;
      constructor(label: string) {
        this.label = label;
      }
    }

    const a = new Row('A');
    const b = new Row('B');
    const c = new Row('C');
    const items = [a, b, c];
    const trace = (label: string) => assert.step(`render:${label}`);

    await render(
      <template>
        <IncrementalEach @items={{items}} @batchSize={{10}} as |row|>
          {{trace row.label}}
          <span class="row">{{row.label}}</span>
        </IncrementalEach>
      </template>
    );

    assert.verifySteps(
      ['render:A', 'render:B', 'render:C'],
      'each yield runs once on initial render'
    );

    b.label = 'B-mutated';
    await settled();

    assert.verifySteps(['render:B-mutated'], 'only the mutated yield re-runs');
    assert.dom('.row:nth-of-type(2)').hasText('B-mutated');
  });

  test('@initial="sync" (default) commits the first batch on the initial paint', async function (assert) {
    const items = Array.from({ length: 25 }, (_, i) => `item-${i}`);

    // Kick off render but don't await its full settle. `renderSettled`
    // resolves after the next Glimmer render commit — under
    // `@initial="sync"` (the default) that commit already includes the
    // first batch.
    render(
      <template>
        <IncrementalEach @items={{items}} @batchSize={{10}} as |item|>
          <span class="row">{{item}}</span>
        </IncrementalEach>
      </template>
    );

    await renderSettled();
    assert.strictEqual(findAll('.row').length, 10, 'first batch visible on first paint');

    await settled();
    assert.strictEqual(findAll('.row').length, 25, 'remaining batches fill in');
  });

  test('@initial="lazy" leaves the first paint empty', async function (assert) {
    const items = Array.from({ length: 25 }, (_, i) => `item-${i}`);

    render(
      <template>
        <IncrementalEach @items={{items}} @batchSize={{10}} @initial="lazy" as |item|>
          <span class="row">{{item}}</span>
        </IncrementalEach>
      </template>
    );

    await renderSettled();
    assert.strictEqual(
      findAll('.row').length,
      0,
      'no rows on the first paint when @initial="lazy"'
    );

    await settled();
    assert.strictEqual(findAll('.row').length, 25, 'all items rendered once settled');
  });

  test('@initial="sync" applies to @items swaps too', async function (assert) {
    class State {
      @tracked items: string[] = Array.from({ length: 3 }, (_, i) => `a-${i}`);
    }

    const state = new State();

    await render(
      <template>
        <IncrementalEach @items={{state.items}} @batchSize={{2}} as |item|>
          <span class="row">{{item}}</span>
        </IncrementalEach>
      </template>
    );

    state.items = Array.from({ length: 5 }, (_, i) => `b-${i}`);
    await renderSettled();

    const labels = findAll('.row').map((el) => el.textContent);

    assert.deepEqual(
      labels,
      ['b-0', 'b-1'],
      'first batch of the new collection visible immediately, no stale rows'
    );

    await settled();
    assert.strictEqual(findAll('.row').length, 5, 'remaining batches fill in');
  });

  test('quickly replacing @items between renders ends up on the final collection', async function (assert) {
    class State {
      @tracked items: string[] = ['a-0', 'a-1', 'a-2', 'a-3', 'a-4'];
    }

    const state = new State();

    await render(
      <template>
        <IncrementalEach @items={{state.items}} @batchSize={{2}} as |item|>
          <span class="row">{{item}}</span>
        </IncrementalEach>
      </template>
    );

    // Swap to a second collection, let exactly one render flush, then
    // swap again without giving the idle queue a chance to drain. Any
    // stale idle callback from `a-*` or `b-*` that survives the swap
    // would push wrong items into `c-*` once settled.
    state.items = ['b-0', 'b-1', 'b-2'];
    await renderSettled();
    state.items = ['c-0', 'c-1', 'c-2', 'c-3'];
    await settled();

    const labels = findAll('.row').map((el) => el.textContent);

    assert.deepEqual(labels, ['c-0', 'c-1', 'c-2', 'c-3'], 'only the final collection renders');
  });

  test('@onDone fires once after the final batch lands', async function (assert) {
    const items = Array.from({ length: 25 }, (_, i) => `item-${i}`);
    const onDone = () => assert.step('done');

    await render(
      <template>
        <IncrementalEach @items={{items}} @batchSize={{10}} @onDone={{onDone}} as |item|>
          <span class="row">{{item}}</span>
        </IncrementalEach>
      </template>
    );

    assert.strictEqual(findAll('.row').length, 25);
    assert.verifySteps(['done'], '@onDone fires exactly once');
  });

  test('@onDone does not fire for an empty collection', async function (assert) {
    const items: string[] = [];
    const onDone = () => assert.step('done');

    await render(
      <template>
        <IncrementalEach @items={{items}} @onDone={{onDone}} as |item|>
          <span class="row">{{item}}</span>
        </IncrementalEach>
      </template>
    );

    assert.verifySteps([], 'no @onDone for an empty array');
  });

  test('@onDone fires again on every @items swap', async function (assert) {
    class State {
      @tracked items: string[] = ['a-0', 'a-1', 'a-2'];
    }

    const state = new State();
    const onDone = () => assert.step(`done:${state.items[0]}`);

    await render(
      <template>
        <IncrementalEach @items={{state.items}} @batchSize={{2}} @onDone={{onDone}} as |item|>
          <span class="row">{{item}}</span>
        </IncrementalEach>
      </template>
    );

    assert.verifySteps(['done:a-0'], 'fires after the first collection finishes');

    state.items = ['b-0', 'b-1'];
    await settled();

    assert.verifySteps(['done:b-0'], 'fires again for the new collection');
  });

  test('stops scheduling batches after the last batch renders', async function (assert) {
    const items = Array.from({ length: 10 }, (_, i) => `item-${i}`);

    class TracedIncrementalEach extends IncrementalEach<string> {
      tick = (() => {
        const tick = this.tick;

        return () => {
          tick();
          assert.step(`tick:${this.i}`);
        };
      })();
    }

    await render(
      <template>
        <TracedIncrementalEach @items={{items}} @batchSize={{2}} as |item|>
          <span class="row">{{item}}</span>
        </TracedIncrementalEach>
      </template>
    );

    /**
     * The test waiter closes when the last batch lands, so `settled()` alone
     * would not see extra idle callbacks scheduled after that point.
     */
    for (let n = 0; n < 20; n++) {
      await new Promise((resolve) => requestIdleCallback(resolve, { timeout: 10 }));
      await settled();
    }

    assert.strictEqual(findAll('.row').length, 10);
    assert.verifySteps(['tick:0', 'tick:1', 'tick:2', 'tick:3', 'tick:4'], 'one tick per batch');
  });
});
