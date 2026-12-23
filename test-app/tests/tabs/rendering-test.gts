import { tracked } from '@glimmer/tracking';
import { click, find, focus, render, rerender, triggerKeyEvent } from '@ember/test-helpers';
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';

import { screen } from '@testing-library/dom';
import { Tabs } from 'ember-primitives/components/tabs';

import { setupTabster } from 'ember-primitives/test-support';

import { hasRenderComponent, renderComponent } from '../render-component.ts';

import type { TestContext } from '@ember/test-helpers';

module('Rendering | <Tabs>', function (hooks) {
  setupRenderingTest(hooks);
  setupTabster(hooks);

  test('it renders correctly (basic args-only)', async function (assert) {
    await render(
      <template>
        <Tabs @label="the label" as |Tab|>
          <Tab @label="Banana" @content="something about bananas" />
          <Tab @label="Apple" @content="something about apples" />
          <Tab @label="Orange" @content="something about oranges" />
        </Tabs>
      </template>
    );

    assert.dom().containsText('the label');
    assert.dom().containsText('Banana');
    assert.dom().containsText('Apple');
    assert.dom().containsText('Orange');
    assert.dom().containsText('something about bananas');
    assert.dom().doesNotContainText('something about apples');
    assert.dom().doesNotContainText('something about oranges');
  });

  test.if(
    'the panel is in the first render',
    hasRenderComponent,
    function (this: TestContext, assert) {
      /**
       * renderComponent renders synchronously, so a panel from a later render is not here yet.
       * A server render has only the first render, and rehydration deletes what that render does not have.
       */
      const into = document.createElement('div');
      const result = renderComponent(
        <template>
          <Tabs as |Tab|>
            <Tab @label="Banana" @content="something about bananas" />
            <Tab @label="Apple" @content="something about apples" />
          </Tabs>
        </template>,
        { into, owner: this.owner }
      );

      const tab = into.querySelector('[role="tab"][aria-selected="true"]');
      const panel = into.querySelector('[role="tabpanel"]');

      assert.dom(panel).hasText('something about bananas');
      assert.dom(panel).hasAttribute('aria-labelledby', tab?.id ?? '');
      assert.dom(tab).hasAttribute('aria-controls', panel?.id ?? '');

      result.destroy();
    }
  );

  module('@activationMode: automatic', function () {
    test('keyboard focus selects the tab', async (assert) => {
      await render(
        <template>
          <Tabs @activationMode="automatic" as |Tab|>
            <Tab @label="Banana" />
            <Tab @label="Apple" />
            <Tab @label="Orange" />
          </Tabs>
        </template>
      );

      const s = '[aria-selected="true"]';

      assert.dom(s).hasText('Banana');

      await focus(s);
      assert.ok(document.activeElement);
      assert.dom(document.activeElement).hasAttribute('aria-selected', 'true');

      await triggerKeyEvent(window, 'keydown', 'ArrowRight');
      assert.dom(document.activeElement).hasText('Apple');
      assert.dom(s).hasText('Apple');
    });

    test('clicking selects the tab', async (assert) => {
      await render(
        <template>
          <Tabs @activationMode="automatic" as |Tab|>
            <Tab @label="Banana" />
            <Tab @label="Apple" />
            <Tab @label="Orange" />
          </Tabs>
        </template>
      );

      assert.dom('[aria-selected="true"]').hasText('Banana');

      await click('button:nth-of-type(2)');
      assert.dom('[aria-selected="true"]').hasText('Apple');
    });
  });

  module('@activationMode: manual', () => {
    test('keyboard focus does not select the tab', async (assert) => {
      await render(
        <template>
          <Tabs @activationMode="manual" as |Tab|>
            <Tab @label="Banana" />
            <Tab @label="Apple" />
            <Tab @label="Orange" />
          </Tabs>
        </template>
      );

      const s = '[aria-selected="true"]';

      assert.dom(s).hasText('Banana');

      await focus(s);
      assert.ok(document.activeElement);
      assert.dom(document.activeElement).hasAttribute('aria-selected', 'true');

      await triggerKeyEvent(window, 'keydown', 'ArrowRight');
      assert.dom(document.activeElement).hasAttribute('aria-selected', 'false');
      assert.dom(document.activeElement).hasText('Apple');
      assert.dom(s).hasText('Banana', 'Panel is unchanged');
    });

    test('clicking selects the tab', async (assert) => {
      await render(
        <template>
          <Tabs @activationMode="manual" as |Tab|>
            <Tab @label="Banana" />
            <Tab @label="Apple" />
            <Tab @label="Orange" />
          </Tabs>
        </template>
      );

      assert.dom('[aria-selected="true"]').hasText('Banana');

      await click('button:nth-of-type(2)');
      assert.dom('[aria-selected="true"]').hasText('Apple');
    });
  });

  module('@activeTab', () => {
    test('with no value, the selected tab is the first tab', async (assert) => {
      await render(
        <template>
          <Tabs as |Tab|>
            <Tab @label="Banana" @value="1" />
            <Tab @label="Apple" @value="2" />
            <Tab @label="Orange" @value="3" />
          </Tabs>
        </template>
      );

      assert.dom('[aria-selected="true"]').hasText('Banana');
      assert.dom('[data-active]').hasAttribute('data-active', '1');
    });

    test('initial tab can be non-first', async (assert) => {
      await render(
        <template>
          <Tabs @activeTab="The Apple" as |Tab|>
            <Tab @label="Banana" />
            <Tab @label="Apple" @value="The Apple" />
            <Tab @label="Orange" />
          </Tabs>
        </template>
      );

      assert.dom('[aria-selected="true"]').hasText('Apple');
      assert.dom('[data-active]').hasAttribute('data-active', 'The Apple');
    });

    test('with invalid value, nothing is selected', async (assert) => {
      await render(
        <template>
          <Tabs @activeTab="Does not Exist" as |Tab|>
            <Tab @label="Banana" />
            <Tab @label="Apple" @value="The Apple" />
            <Tab @label="Orange" />
          </Tabs>
        </template>
      );

      assert.dom('[aria-selected="true"]').doesNotExist();
      assert.dom('[data-active]').hasAttribute('data-active', 'Does not Exist');
    });

    test('a tab with @value shows its panel', async (assert) => {
      await render(
        <template>
          <Tabs @activeTab="b" as |Tab|>
            <Tab @value="a" @label="A" @content="panel a" />
            <Tab @value="b" @label="B" @content="panel b" />
            <Tab @value="c" as |Label Content|>
              <Label>C</Label>
              <Content>panel c</Content>
            </Tab>
          </Tabs>
        </template>
      );

      assert.dom('[role="tabpanel"]').exists({ count: 1 });
      assert.dom('[role="tabpanel"]').hasText('panel b');

      await click(screen.getByText('C'));

      assert.dom('[role="tabpanel"]').exists({ count: 1 });
      assert.dom('[role="tabpanel"]').hasText('panel c');
    });

    test('with no value, the first tab with @value shows its panel', async (assert) => {
      await render(
        <template>
          <Tabs as |Tab|>
            <Tab @value="a" @label="A" @content="panel a" />
            <Tab @value="b" @label="B" @content="panel b" />
          </Tabs>
        </template>
      );

      assert.dom('[role="tabpanel"]').exists({ count: 1 });
      assert.dom('[role="tabpanel"]').hasText('panel a');
    });

    test('a change to @activeTab after a click selects the new tab', async (assert) => {
      class State {
        @tracked activeTab = 'a';
      }

      const state = new State();
      const record = (x: string, y: string | null) => assert.step(`change: ${x}, ${y}`);

      await render(
        <template>
          <Tabs @activeTab={{state.activeTab}} @onChange={{record}} as |Tab|>
            <Tab @value="a" @label="A" @content="panel a" />
            <Tab @value="b" @label="B" @content="panel b" />
            <Tab @value="c" @label="C" @content="panel c" />
          </Tabs>
        </template>
      );

      await click(screen.getByText('B'));
      assert.verifySteps(['change: b, a']);
      assert.dom('[aria-selected="true"]').hasText('B');
      assert.dom('[data-active]').hasAttribute('data-active', 'b');

      state.activeTab = 'c';
      await rerender();

      assert.dom('[aria-selected="true"]').hasText('C');
      assert.dom('[role="tabpanel"]').hasText('panel c');
      assert.dom('[data-active]').hasAttribute('data-active', 'c');

      state.activeTab = 'a';
      await rerender();

      assert.dom('[aria-selected="true"]').hasText('A');
      assert.dom('[role="tabpanel"]').hasText('panel a');
      assert.dom('[data-active]').hasAttribute('data-active', 'a');
      assert.verifySteps([]);
    });
  });

  module('@onChange', () => {
    test('when first called, there is no previous', async (assert) => {
      const record = (x: string, y: string | null) =>
        assert.step(`isNull @ 1:${String(!x)}, 2:${String(!y)}`);

      await render(
        <template>
          <Tabs @onChange={{record}} as |Tab|>
            <Tab @label="Banana" />
            <Tab @label="Apple" />
            <Tab @label="Orange" />
          </Tabs>
        </template>
      );

      assert.verifySteps([]);

      // Selects non-first
      await click(screen.getByText('Apple'));
      assert.verifySteps(['isNull @ 1:false, 2:true']);

      // Re-selects first
      await click(screen.getByText('Banana'));
      assert.verifySteps(['isNull @ 1:false, 2:false']);
    });
  });

  module('@label', () => {
    test('string', async (assert) => {
      await render(<template><Tabs @label="the label" /></template>);

      assert.dom().containsText('the label');
    });

    test('component', async (assert) => {
      const CustomLabel = <template>my custom label</template>;

      await render(<template><Tabs @label={{CustomLabel}} /></template>);

      assert.dom().containsText('my custom label');
    });
  });

  module('Tab.Label', () => {
    test('block content', async (assert) => {
      await render(
        <template>
          <Tabs as |Tab|>
            <Tab.Label>it worked</Tab.Label>
          </Tabs>
        </template>
      );

      assert.dom().containsText('it worked');
    });

    test('block content takes precedence over the @label', async (assert) => {
      await render(
        <template>
          <Tabs @label="nope" as |Tab|>
            <Tab.Label>it worked</Tab.Label>
          </Tabs>
        </template>
      );

      assert.dom().containsText('it worked');
      assert.dom().doesNotContainText('nope');
    });
  });

  module('Tab', () => {
    for (const scenario of [
      { name: 'string', value: 'Banana' },
      { name: 'component', value: <template>Banana</template> },
    ]) {
      test(`@label: ${scenario.name}`, async (assert) => {
        await render(
          <template>
            <Tabs as |Tab|>
              <Tab @label={{scenario.value}} @content="something about bananas" />
              <Tab @label="Apple" @content="something about apples" />
              <Tab @label="Orange" @content="something about oranges" />
            </Tabs>
          </template>
        );

        assert.dom('[aria-selected="true"]').exists({ count: 1 });
        assert.dom('[aria-selected="true"]').hasText('Banana');
        assert.dom('[role="tabpanel"]').exists({ count: 1 });
        assert.dom().containsText('something about bananas');
        assert.dom().doesNotContainText('something about apples');
        assert.dom().doesNotContainText('something about oranges');

        // Selects non-first
        await click(screen.getByText('Apple'));
        assert.dom('[aria-selected="true"]').exists({ count: 1 });
        assert.dom('[aria-selected="true"]').hasText('Apple');
        assert.dom('[role="tabpanel"]').exists({ count: 1 });
        assert.dom().doesNotContainText('something about bananas');
        assert.dom().containsText('something about apples');
        assert.dom().doesNotContainText('something about oranges');

        // Re-selects first
        await click(screen.getByText('Banana'));
        assert.dom('[aria-selected="true"]').exists({ count: 1 });
        assert.dom('[aria-selected="true"]').hasText('Banana');
        assert.dom('[role="tabpanel"]').exists({ count: 1 });
        assert.dom().containsText('something about bananas');
        assert.dom().doesNotContainText('something about apples');
        assert.dom().doesNotContainText('something about oranges');
      });

      test(`@content: ${scenario.name}`, async (assert) => {
        await render(
          <template>
            <Tabs as |Tab|>
              <Tab @label="Banana" @content={{scenario.value}} />
              <Tab @label="Apple" @content="something about apples" />
              <Tab @label="Orange" @content="something about oranges" />
            </Tabs>
          </template>
        );

        assert.dom('[aria-selected="true"]').exists({ count: 1 });
        assert.dom('[aria-selected="true"]').hasText('Banana');
        assert.dom('[role="tabpanel"]').exists({ count: 1 });
        assert.dom('[role="tabpanel"]').containsText('Banana');
        assert.dom('[role="tabpanel"]').doesNotContainText('something about apples');
        assert.dom('[role="tabpanel"]').doesNotContainText('something about oranges');

        // Selects non-first
        await click(screen.getByText('Apple'));
        assert.dom('[aria-selected="true"]').exists({ count: 1 });
        assert.dom('[aria-selected="true"]').hasText('Apple');
        assert.dom('[role="tabpanel"]').exists({ count: 1 });
        assert.dom('[role="tabpanel"]').doesNotContainText('Banana');
        assert.dom('[role="tabpanel"]').containsText('something about apples');
        assert.dom('[role="tabpanel"]').doesNotContainText('something about oranges');

        // Re-selects first
        await click(screen.getByText('Banana'));
        assert.dom('[aria-selected="true"]').exists({ count: 1 });
        assert.dom('[aria-selected="true"]').hasText('Banana');
        assert.dom('[role="tabpanel"]').exists({ count: 1 });
        assert.dom('[role="tabpanel"]').containsText('Banana');
        assert.dom('[role="tabpanel"]').doesNotContainText('something about apples');
        assert.dom('[role="tabpanel"]').doesNotContainText('something about oranges');
      });
    }

    test('@value', async (assert) => {
      const record = (x: string, y: string | null) => assert.step(`change: ${x}, ${y}`);

      await render(
        <template>
          <Tabs @onChange={{record}} as |Tab|>
            <Tab @value="a" @label="Banana" />
            <Tab @value="b" @label="Apple" />
            <Tab @value="c" @label="Orange" />
          </Tabs>
        </template>
      );

      assert.verifySteps([]);

      // Selects non-first
      await click(screen.getByText('Apple'));
      assert.verifySteps(['change: b, null']);

      // Re-selects first
      await click(screen.getByText('Banana'));
      assert.verifySteps(['change: a, b']);
    });

    test('default block', async (assert) => {
      await render(
        <template>
          <Tabs as |Tab|>
            <Tab @label="Banana">
              something about bananas
            </Tab>
            <Tab @label="Apple">
              something about apples
            </Tab>
            <Tab @label="Orange">
              something about oranges
            </Tab>
          </Tabs>
        </template>
      );

      assert.dom('[aria-selected="true"]').exists({ count: 1 });
      assert.dom('[aria-selected="true"]').hasText('Banana');
      assert.dom('[role="tabpanel"]').exists({ count: 1 });
      assert.dom('[role="tabpanel"]').containsText('something about bananas');
      assert.dom('[role="tabpanel"]').doesNotContainText('something about apples');
      assert.dom('[role="tabpanel"]').doesNotContainText('something about oranges');

      // Selects non-first
      await click(screen.getByText('Apple'));
      assert.dom('[aria-selected="true"]').exists({ count: 1 });
      assert.dom('[aria-selected="true"]').hasText('Apple');
      assert.dom('[role="tabpanel"]').exists({ count: 1 });
      assert.dom('[role="tabpanel"]').doesNotContainText('something about bananas');
      assert.dom('[role="tabpanel"]').containsText('something about apples');
      assert.dom('[role="tabpanel"]').doesNotContainText('something about oranges');

      // Re-selects first
      await click(screen.getByText('Banana'));
      assert.dom('[aria-selected="true"]').exists({ count: 1 });
      assert.dom('[aria-selected="true"]').hasText('Banana');
      assert.dom('[role="tabpanel"]').exists({ count: 1 });
      assert.dom('[role="tabpanel"]').containsText('something about bananas');
      assert.dom('[role="tabpanel"]').doesNotContainText('something about apples');
      assert.dom('[role="tabpanel"]').doesNotContainText('something about oranges');
    });

    test('explicit Label and Content components', async (assert) => {
      await render(
        <template>
          <Tabs as |Tab|>
            <Tab as |Label Content|>
              <Label>Banana</Label>
              <Content>something about bananas</Content>
            </Tab>
            <Tab as |Label Content|>
              <Label>Apple</Label>
              <Content>something about apples</Content>
            </Tab>
            <Tab as |Label Content|>
              <Label>Orange</Label>
              <Content>something about oranges</Content>
            </Tab>
          </Tabs>
        </template>
      );

      assert.dom('[aria-selected="true"]').exists({ count: 1 });
      assert.dom('[aria-selected="true"]').hasText('Banana');
      assert.dom('[role="tabpanel"]').exists({ count: 1 });
      assert.dom('[role="tabpanel"]').containsText('something about bananas');
      assert.dom('[role="tabpanel"]').doesNotContainText('something about apples');
      assert.dom('[role="tabpanel"]').doesNotContainText('something about oranges');

      // Selects non-first
      await click(screen.getByText('Apple'));
      assert.dom('[aria-selected="true"]').exists({ count: 1 });
      assert.dom('[aria-selected="true"]').hasText('Apple');
      assert.dom('[role="tabpanel"]').exists({ count: 1 });
      assert.dom('[role="tabpanel"]').doesNotContainText('something about bananas');
      assert.dom('[role="tabpanel"]').containsText('something about apples');
      assert.dom('[role="tabpanel"]').doesNotContainText('something about oranges');

      // Re-selects first
      await click(screen.getByText('Banana'));
      assert.dom('[aria-selected="true"]').exists({ count: 1 });
      assert.dom('[aria-selected="true"]').hasText('Banana');
      assert.dom('[role="tabpanel"]').exists({ count: 1 });
      assert.dom('[role="tabpanel"]').containsText('something about bananas');
      assert.dom('[role="tabpanel"]').doesNotContainText('something about apples');
      assert.dom('[role="tabpanel"]').doesNotContainText('something about oranges');
    });
  });

  test('only the selected tab is the default for keyboard entry', async (assert) => {
    await render(
      <template>
        <Tabs @activeTab="b" as |Tab|>
          <Tab @value="a" @label="A" />
          <Tab @value="b" @label="B" />
        </Tabs>
      </template>
    );

    assert.dom('[role="tab"][data-tabster*="isDefault"]').exists({ count: 1 });
    assert.dom('[role="tab"][data-tabster*="isDefault"]').hasText('B');

    await click('[aria-selected="false"]');

    assert.dom('[role="tab"][data-tabster*="isDefault"]').exists({ count: 1 });
    assert.dom('[role="tab"][data-tabster*="isDefault"]').hasText('A');
  });

  module('accessibility', function () {
    test('link tabs report which one is selected', async (assert) => {
      await render(
        <template>
          <Tabs @label="Pages" @activeTab="b" as |Tab|>
            <Tab @value="a" as |T C|>
              <T.Link href="#a" id="a">A</T.Link>
              <C>panel a</C>
            </Tab>
            <Tab @value="b" as |T C|>
              <T.Link href="#b" id="b">B</T.Link>
              <C>panel b</C>
            </Tab>
          </Tabs>
        </template>
      );

      assert.dom('[role="tab"][aria-selected="true"]').hasText('B');
      assert.dom('[role="tab"][aria-selected="false"]').hasText('A');
    });

    test('a panel with no focusable content can still be reached', async (assert) => {
      await render(
        <template>
          <Tabs as |Tab|>
            <Tab @label="A" @content="text only" />
          </Tabs>
        </template>
      );

      assert.dom('[role="tabpanel"]').hasAttribute('tabindex', '0');
    });
  });
});
