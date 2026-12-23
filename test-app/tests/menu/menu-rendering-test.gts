import { tracked } from '@glimmer/tracking';
import { assert as debugAssert } from '@ember/debug';
import { fn } from '@ember/helper';
import { on } from '@ember/modifier';
import {
  click,
  currentURL,
  find,
  findAll,
  focus,
  render,
  settled,
  triggerEvent,
  triggerKeyEvent,
  visit,
  waitUntil,
} from '@ember/test-helpers';
import { module, test } from 'qunit';
import { setupApplicationTest, setupRenderingTest } from 'ember-qunit';

import { Menu, PortalTargets } from 'ember-primitives';

import { setupRouting, setupTabster } from 'ember-primitives/test-support';

module('Rendering | menu', function (hooks) {
  setupRenderingTest(hooks);
  setupTabster(hooks);

  // due to the way tabster works, we have to wait a bit for the focus to be correctly set
  function waitForFocus(selector: string) {
    return waitUntil(
      function () {
        return document.activeElement === find(selector);
      },
      { timeout: 2000 }
    );
  }

  test('can be opened/closed using the trigger and has correct aria attributes', async function (assert) {
    await render(
      <template>
        <PortalTargets />

        <Menu as |m|>
          <m.Trigger class="trigger">
            Trigger
          </m.Trigger>

          <m.Content class="content" as |c|>
            <c.Item>Item 1</c.Item>
            <c.Item>Item 2</c.Item>
            <c.Separator />
            <c.LinkItem @href="https://emberjs.com">Item 3</c.LinkItem>
          </m.Content>
        </Menu>
      </template>
    );

    assert.dom('.trigger').exists({ count: 1 });
    assert.dom('.trigger').hasTagName('button');
    assert.dom('.trigger').doesNotHaveAttribute('aria-controls');
    assert.dom('.trigger').hasAttribute('aria-haspopup', 'menu');
    assert.dom('.trigger').hasAttribute('aria-expanded', 'false');
    assert.dom('.trigger').hasText('Trigger');
    assert.dom('.content').doesNotExist();

    await click('.trigger');

    assert.dom('.content').exists({ count: 1 });

    const content = find('.content');

    debugAssert(`There must be a content element with id set`, content?.id);

    assert.dom('.trigger').hasAttribute('aria-controls', content.id);
    assert.dom('.trigger').hasAttribute('aria-haspopup', 'menu');
    assert.dom('.trigger').hasAttribute('aria-expanded', 'true');
    assert.dom('.content').hasAttribute('role', 'menu');

    const items = findAll('[role="menuitem"]');

    assert.strictEqual(items.length, 3);
    assert.dom(items[0]).hasText('Item 1');
    assert.dom(items[1]).hasText('Item 2');
    assert.dom(items[2]).hasText('Item 3');
    assert.dom('[role="separator"]').exists({ count: 1 });
    assert.dom(items[0]).isFocused();
    await click('.trigger');

    assert.dom('.trigger').doesNotHaveAttribute('aria-controls');
    assert.dom('.trigger').hasAttribute('aria-expanded', 'false');
    assert.dom('.content').doesNotExist();

    assert.dom('.trigger').isFocused();
  });

  test('can be opened/closed using the trigger and has correct aria attributes (using trigger modifier)', async function (assert) {
    await render(
      <template>
        <PortalTargets />

        <Menu as |m|>
          <button type="button" class="trigger" {{m.trigger}}>
            Trigger
          </button>

          <m.Content class="content" as |c|>
            <c.Item>Item 1</c.Item>
            <c.Item>Item 2</c.Item>
            <c.Separator />
            <c.LinkItem @href="https://emberjs.com">Item 3</c.LinkItem>
          </m.Content>
        </Menu>
      </template>
    );

    assert.dom('.trigger').exists({ count: 1 });
    assert.dom('.trigger').hasTagName('button');
    assert.dom('.trigger').doesNotHaveAttribute('aria-controls');
    assert.dom('.trigger').hasAttribute('aria-haspopup', 'menu');
    assert.dom('.trigger').hasAttribute('aria-expanded', 'false');
    assert.dom('.trigger').hasText('Trigger');
    assert.dom('.content').doesNotExist();

    await click('.trigger');

    assert.dom('.content').exists({ count: 1 });

    const content = find('.content');

    debugAssert(`There must be a content element with id set`, content?.id);

    assert.dom('.trigger').hasAttribute('aria-controls', content.id);
    assert.dom('.trigger').hasAttribute('aria-haspopup', 'menu');
    assert.dom('.trigger').hasAttribute('aria-expanded', 'true');
    assert.dom('.content').hasAttribute('role', 'menu');

    const items = findAll('[role="menuitem"]');

    assert.strictEqual(items.length, 3);
    assert.dom(items[0]).hasText('Item 1');
    assert.dom(items[1]).hasText('Item 2');
    assert.dom(items[2]).hasText('Item 3');
    assert.dom('[role="separator"]').exists({ count: 1 });
    assert.dom(items[0]).isFocused();

    await click('.trigger');

    assert.dom('.trigger').doesNotHaveAttribute('aria-controls');
    assert.dom('.trigger').hasAttribute('aria-expanded', 'false');
    assert.dom('.content').doesNotExist();

    assert.dom('.trigger').isFocused();
  });

  test('can be closed by clicking a menu item', async function (assert) {
    await render(
      <template>
        <PortalTargets />

        <Menu as |m|>
          <m.Trigger class="trigger">
            Trigger
          </m.Trigger>

          <m.Content class="content" as |c|>
            <c.Item>Item 1</c.Item>
          </m.Content>
        </Menu>
      </template>
    );

    assert.dom('.content').doesNotExist();

    await click('.trigger');

    assert.dom('.content').exists({ count: 1 });
    assert.dom('.trigger').hasAttribute('aria-expanded', 'true');

    await click('[role="menuitem"]');

    assert.dom('.trigger').hasAttribute('aria-expanded', 'false');
    assert.dom('.content').doesNotExist();
  });

  test('keyboard navigation works', async function (assert) {
    await render(
      <template>
        <PortalTargets />

        <Menu as |m|>
          <m.Trigger class="trigger">
            Trigger
          </m.Trigger>

          <m.Content class="content" as |c|>
            <c.Item>Item 1</c.Item>
            <c.Item>Item 2</c.Item>
            <c.Separator />
            <c.LinkItem @href="https://emberjs.com">Item 3</c.LinkItem>
          </m.Content>
        </Menu>
      </template>
    );

    await focus('.trigger');

    assert.dom('.trigger').isFocused();

    // the natural triggerKeyEvent doesn't work because
    // we never attached a keydown event. Because the element is a button
    // the browser automatically triggers the click event for us.
    // For that reason, we're using the click helper in our tests and
    // trust that the browser also triggers the click on enter/space
    // await triggerKeyEvent('.trigger', 'keydown', 'Enter');
    assert.dom('.trigger').hasTagName('button');
    await click('.trigger');

    assert.dom('.content').exists({ count: 1 });
    debugAssert(`Cannot use triggerKeyEvent with no activeElement`, document.activeElement);

    const items = findAll('[role="menuitem"]');

    assert.dom(items[0]).isFocused();

    await triggerKeyEvent(document.activeElement, 'keydown', 'ArrowDown');

    assert.dom(items[1]).isFocused();
    await triggerKeyEvent(document.activeElement, 'keydown', 'ArrowRight');

    assert.dom(items[2]).isFocused();

    await triggerKeyEvent(document.activeElement, 'keydown', 'ArrowDown');

    assert.dom(items[0]).isFocused();
    await triggerKeyEvent(document.activeElement, 'keydown', 'Escape');

    assert.dom('.content').doesNotExist();

    await waitForFocus('.trigger');

    assert.dom('.trigger').isFocused();
  });

  test('selection works', async function (assert) {
    function select(value: string) {
      assert.step(value);
    }

    await render(
      <template>
        <PortalTargets />

        <Menu as |m|>
          <m.Trigger class="trigger">
            Trigger
          </m.Trigger>

          <m.Content class="content" as |c|>
            <c.Item @onSelect={{fn select "1"}}>Item 1</c.Item>
            <c.Item @onSelect={{fn select "2"}}>Item 2</c.Item>
            <c.Separator />
            <c.Item @onSelect={{fn select "3"}}>Item 3</c.Item>
          </m.Content>
        </Menu>
      </template>
    );

    await focus('.trigger');

    assert.dom('.trigger').isFocused();

    // the natural triggerKeyEvent doesn't work because
    // we never attached a keydown event. Because the element is a button
    // the browser automatically triggers the click event for us.
    // For that reason, we're using the click helper in our tests and
    // trust that the browser also triggers the click on enter/space
    // await triggerKeyEvent('.trigger', 'keydown', 'Enter');
    assert.dom('.trigger').hasTagName('button');
    await click('.trigger');

    assert.dom('.content').exists({ count: 1 });

    const items = findAll('[role="menuitem"]');

    assert.dom(items[0]).isFocused();

    // using click here for the same reason as above
    await click(items[0] as HTMLElement);

    assert.dom('.content').doesNotExist();

    assert.verifySteps(['1']);

    await waitForFocus('.trigger');

    assert.dom('.trigger').isFocused();
  });

  test('a disabled item does not close the menu', async function (assert) {
    function select(value: string) {
      assert.step(value);
    }

    await render(
      <template>
        <Menu as |m|>
          <m.Trigger class="trigger">Trigger</m.Trigger>

          <m.Content class="content" as |c|>
            <c.Item @onSelect={{fn select "1"}}>Item 1</c.Item>
            <c.DisabledItem>Item 2</c.DisabledItem>
          </m.Content>
        </Menu>
      </template>
    );

    await click('.trigger');

    const items = findAll('[role="menuitem"]');

    assert.dom(items[0]).doesNotHaveAria('disabled');
    assert.dom(items[1]).hasAria('disabled', 'true');
    assert.dom(items[1]).doesNotHaveAttribute('disabled');

    await click(items[1] as HTMLElement);

    assert.verifySteps([]);
    assert.dom('.content').exists();
    assert.dom('.trigger').hasAria('expanded', 'true');
  });

  test('a disabled item stays in the arrow key order', async function (assert) {
    await render(
      <template>
        <Menu as |m|>
          <m.Trigger class="trigger">Trigger</m.Trigger>

          <m.Content class="content" as |c|>
            <c.Item>Item 1</c.Item>
            <c.DisabledItem>Item 2</c.DisabledItem>
            <c.Item>Item 3</c.Item>
          </m.Content>
        </Menu>
      </template>
    );

    await click('.trigger');

    const items = findAll('[role="menuitem"]');

    assert.dom(items[0]).isFocused();

    debugAssert(`Cannot use triggerKeyEvent with no activeElement`, document.activeElement);
    await triggerKeyEvent(document.activeElement, 'keydown', 'ArrowDown');

    assert.dom(items[1]).isFocused();

    await triggerEvent(items[2] as HTMLElement, 'pointermove');
    await triggerEvent(items[1] as HTMLElement, 'pointermove');

    assert.dom(items[1]).isFocused();
  });

  test('Item with @disabled does not select until it is enabled', async function (assert) {
    class State {
      @tracked disabled = true;
    }

    const state = new State();

    function select(value: string) {
      assert.step(value);
    }

    await render(
      <template>
        <Menu as |m|>
          <m.Trigger class="trigger">Trigger</m.Trigger>

          <m.Content class="content" as |c|>
            <c.Item @disabled={{state.disabled}} @onSelect={{fn select "1"}}>Item 1</c.Item>
          </m.Content>
        </Menu>
      </template>
    );

    await click('.trigger');

    assert.dom('[role="menuitem"]').hasAria('disabled', 'true');

    await click('[role="menuitem"]');

    assert.verifySteps([]);
    assert.dom('.content').exists();

    state.disabled = false;
    await settled();

    assert.dom('[role="menuitem"]').doesNotHaveAria('disabled');

    await click('[role="menuitem"]');

    assert.verifySteps(['1']);
    assert.dom('.content').doesNotExist();
  });

  test('LinkItem with @disabled renders no link and does not close the menu', async function (assert) {
    await render(
      <template>
        <Menu as |m|>
          <m.Trigger class="trigger">Trigger</m.Trigger>

          <m.Content class="content" as |c|>
            <c.LinkItem @href="/" @disabled={{true}} class="link">Item 1</c.LinkItem>
          </m.Content>
        </Menu>
      </template>
    );

    await click('.trigger');

    assert.dom('.link').hasTagName('button');
    assert.dom('.link').hasAria('disabled', 'true');
    assert.dom('.link').hasAttribute('role', 'menuitem');
    assert.dom('.link').doesNotHaveAttribute('href');

    await click('.link');

    assert.dom('.content').exists();
  });

  test('clicking outside closes the content', async function (assert) {
    await render(
      <template>
        <PortalTargets />

        <div id="outside-element"></div>

        <Menu as |m|>
          <m.Trigger class="trigger">
            Trigger
          </m.Trigger>

          <m.Content class="content" as |c|>
            <c.Item>Item 1</c.Item>
            <c.Item>Item 2</c.Item>
            <c.Separator />
            <c.LinkItem @href="https://emberjs.com">Item 3</c.LinkItem>
          </m.Content>
        </Menu>
      </template>
    );

    await click('.trigger');

    assert.dom('.content').exists({ count: 1 });

    await click('#outside-element');

    assert.dom('.content').doesNotExist();

    await waitForFocus('.trigger');

    assert.dom('.trigger').isFocused();
  });

  test('moving pointer hover item focuses it', async function (assert) {
    await render(
      <template>
        <PortalTargets />

        <Menu as |m|>
          <m.Trigger class="trigger">
            Trigger
          </m.Trigger>

          <m.Content class="content" as |c|>
            <c.Item>Item 1</c.Item>
            <c.Item>Item 2</c.Item>
            <c.Separator />
            <c.LinkItem @href="https://emberjs.com">Item 3</c.LinkItem>
          </m.Content>
        </Menu>
      </template>
    );

    await click('.trigger');

    assert.dom('.content').exists({ count: 1 });

    const items = findAll('[role="menuitem"]');

    assert.dom(items[0]).isFocused();

    await triggerEvent(items[2] as HTMLElement, 'pointermove');
    assert.dom(items[2]).isFocused();
  });

  test('yielded isOpen has correct value', async function (assert) {
    await render(
      <template>
        <PortalTargets />

        <Menu as |m|>
          <m.Trigger class="trigger">
            {{if m.isOpen "open" "closed"}}
          </m.Trigger>

          <m.Content class="content" as |c|>
            <c.Item>Item 1</c.Item>
            <c.Item>Item 2</c.Item>
            <c.Separator />
            <c.Item>Item 3</c.Item>
          </m.Content>
        </Menu>
      </template>
    );

    assert.dom('.trigger').hasText('closed');

    await click('.trigger');

    assert.dom('.trigger').hasText('open');
  });

  test('using stopPropagation={{true}} stops the click event from bubbling (trigger component)', async function (assert) {
    let didReachParent = false;

    function parentClick() {
      didReachParent = true;
    }

    await render(
      <template>
        <PortalTargets />

        {{! template-lint-disable no-invalid-interactive }}
        <div {{on "click" parentClick}}>
          <Menu as |m|>
            <m.Trigger class="trigger" @stopPropagation={{true}}>
              Trigger
            </m.Trigger>

            <m.Content class="content" as |c|>
              <c.Item>Item 1</c.Item>
              <c.Item>Item 2</c.Item>
              <c.Separator />
              <c.Item>Item 3</c.Item>
            </m.Content>
          </Menu>
        </div>
      </template>
    );

    await click('.trigger');

    assert.dom('.content').exists({ count: 1 });
    assert.notOk(didReachParent);
  });

  test('using stopPropagation={{true}} stops the click event from bubbling (trigger modifier)', async function (assert) {
    let didReachParent = false;

    function parentClick() {
      didReachParent = true;
    }

    await render(
      <template>
        <PortalTargets />

        {{! template-lint-disable no-invalid-interactive }}
        <div {{on "click" parentClick}}>
          <Menu as |m|>
            <button type="button" class="trigger" {{m.trigger stopPropagation=true}}>
              Trigger
            </button>

            <m.Content class="content" as |c|>
              <c.Item>Item 1</c.Item>
              <c.Item>Item 2</c.Item>
              <c.Separator />
              <c.Item>Item 3</c.Item>
            </m.Content>
          </Menu>
        </div>
      </template>
    );

    await click('.trigger');

    assert.dom('.content').exists({ count: 1 });
    assert.notOk(didReachParent);
  });

  test('using stopPropagation={{false}} allows the click event to bubble (trigger component)', async function (assert) {
    let didReachParent = false;

    function parentClick() {
      didReachParent = true;
    }

    await render(
      <template>
        <PortalTargets />

        {{! template-lint-disable no-invalid-interactive }}
        <div {{on "click" parentClick}}>
          <Menu as |m|>
            <m.Trigger class="trigger" @stopPropagation={{false}}>
              Trigger
            </m.Trigger>

            <m.Content class="content" as |c|>
              <c.Item>Item 1</c.Item>
              <c.Item>Item 2</c.Item>
              <c.Separator />
              <c.Item>Item 3</c.Item>
            </m.Content>
          </Menu>
        </div>
      </template>
    );

    await click('.trigger');

    assert.dom('.content').exists({ count: 1 });
    assert.ok(didReachParent);
  });

  test('using stopPropagation={{false}} allows the click event to bubble (trigger modifier)', async function (assert) {
    let didReachParent = false;

    function parentClick() {
      didReachParent = true;
    }

    await render(
      <template>
        <PortalTargets />

        {{! template-lint-disable no-invalid-interactive }}
        <div {{on "click" parentClick}}>
          <Menu as |m|>
            <button type="button" class="trigger" {{m.trigger stopPropagation=false}}>
              Trigger
            </button>

            <m.Content class="content" as |c|>
              <c.Item>Item 1</c.Item>
              <c.Item>Item 2</c.Item>
              <c.Separator />
              <c.Item>Item 3</c.Item>
            </m.Content>
          </Menu>
        </div>
      </template>
    );

    await click('.trigger');

    assert.dom('.content').exists({ count: 1 });
    assert.ok(didReachParent);
  });

  test('using preventDefault={{true}} calls preventDefault() on the event (trigger component)', async function (assert) {
    let wasDefaultPrevented = false;

    function parentClick(ev: MouseEvent) {
      wasDefaultPrevented = ev.defaultPrevented;
    }

    await render(
      <template>
        <PortalTargets />

        {{! template-lint-disable no-invalid-interactive }}
        <div {{on "click" parentClick}}>
          <Menu as |m|>
            <m.Trigger class="trigger" @preventDefault={{true}}>
              Trigger
            </m.Trigger>

            <m.Content class="content" as |c|>
              <c.Item>Item 1</c.Item>
              <c.Item>Item 2</c.Item>
              <c.Separator />
              <c.Item>Item 3</c.Item>
            </m.Content>
          </Menu>
        </div>
      </template>
    );

    await click('.trigger');

    assert.dom('.content').exists({ count: 1 });
    assert.ok(wasDefaultPrevented);
  });

  test('using preventDefault={{true}} calls preventDefault() on the event (trigger modifier)', async function (assert) {
    let wasDefaultPrevented = false;

    function parentClick(ev: MouseEvent) {
      wasDefaultPrevented = ev.defaultPrevented;
    }

    await render(
      <template>
        <PortalTargets />

        {{! template-lint-disable no-invalid-interactive }}
        <div {{on "click" parentClick}}>
          <Menu as |m|>
            <button type="button" class="trigger" {{m.trigger preventDefault=true}}>
              Trigger
            </button>

            <m.Content class="content" as |c|>
              <c.Item>Item 1</c.Item>
              <c.Item>Item 2</c.Item>
              <c.Separator />
              <c.Item>Item 3</c.Item>
            </m.Content>
          </Menu>
        </div>
      </template>
    );

    await click('.trigger');

    assert.dom('.content').exists({ count: 1 });
    assert.ok(wasDefaultPrevented);
  });

  test('using preventDefault={{false}} does not call preventDefault() on the event (trigger component)', async function (assert) {
    let wasDefaultPrevented = false;

    function parentClick(ev: MouseEvent) {
      wasDefaultPrevented = ev.defaultPrevented;
    }

    await render(
      <template>
        <PortalTargets />

        {{! template-lint-disable no-invalid-interactive }}
        <div {{on "click" parentClick}}>
          <Menu as |m|>
            <m.Trigger class="trigger" @preventDefault={{false}}>
              Trigger
            </m.Trigger>

            <m.Content class="content" as |c|>
              <c.Item>Item 1</c.Item>
              <c.Item>Item 2</c.Item>
              <c.Separator />
              <c.Item>Item 3</c.Item>
            </m.Content>
          </Menu>
        </div>
      </template>
    );

    await click('.trigger');

    assert.dom('.content').exists({ count: 1 });
    assert.notOk(wasDefaultPrevented);
  });

  test('using preventDefault={{false}} does not call preventDefault() on the event (trigger modifier)', async function (assert) {
    let wasDefaultPrevented = false;

    function parentClick(ev: MouseEvent) {
      wasDefaultPrevented = ev.defaultPrevented;
    }

    await render(
      <template>
        <PortalTargets />

        {{! template-lint-disable no-invalid-interactive }}
        <div {{on "click" parentClick}}>
          <Menu as |m|>
            <button type="button" class="trigger" {{m.trigger preventDefault=false}}>
              Trigger
            </button>

            <m.Content class="content" as |c|>
              <c.Item>Item 1</c.Item>
              <c.Item>Item 2</c.Item>
              <c.Separator />
              <c.Item>Item 3</c.Item>
            </m.Content>
          </Menu>
        </div>
      </template>
    );

    await click('.trigger');

    assert.dom('.content').exists({ count: 1 });
    assert.notOk(wasDefaultPrevented);
  });

  test('Escape belongs to the open menu', async function (assert) {
    const listener = (event: Event) => assert.step(`cancelled: ${event.defaultPrevented}`);

    await render(
      <template>
        <Menu as |m|>
          <m.Trigger class="trigger">Actions</m.Trigger>
          <m.Content class="content" as |c|>
            <c.Item>Item</c.Item>
          </m.Content>
        </Menu>
      </template>
    );

    await click('.trigger');

    window.addEventListener('keydown', listener);
    await triggerKeyEvent('.content', 'keydown', 'Escape');
    window.removeEventListener('keydown', listener);

    assert.verifySteps(['cancelled: true']);
    assert.dom('.content').doesNotExist();
  });

  test('the menu is named by its trigger', async function (assert) {
    await render(
      <template>
        <Menu as |m|>
          <m.Trigger class="trigger">Actions</m.Trigger>
          <m.Content class="content" as |c|>
            <c.Item>Item</c.Item>
          </m.Content>
        </Menu>
      </template>
    );

    await click('.trigger');

    assert.dom('.content').hasAria('labelledby', find('.trigger')?.id ?? 'no id');
  });

  test('the trigger keeps an id it was given', async function (assert) {
    await render(
      <template>
        <Menu as |m|>
          <m.Trigger id="mine" class="trigger">Actions</m.Trigger>
          <m.Content class="content" as |c|>
            <c.Item>Item</c.Item>
          </m.Content>
        </Menu>
      </template>
    );

    await click('.trigger');

    assert.dom('.content').hasAria('labelledby', 'mine');
  });

  test('opening and closing only updates the open state on the trigger', async function (assert) {
    await render(
      <template>
        <PortalTargets />

        <Menu as |m|>
          <button type="button" class="trigger" {{m.trigger}}>Trigger</button>

          <m.Content class="content" as |c|>
            <c.Item>Item</c.Item>
          </m.Content>
        </Menu>
      </template>
    );

    const triggerEl = find('.trigger');

    debugAssert('There must be a trigger', triggerEl);

    /**
     * The click listener, the id, the tabster attribute and the floating-ui
     * reference are set up once per element; a toggle writes only the open state.
     */
    const observer = new MutationObserver((records) => {
      for (const record of records) {
        assert.step(
          `${record.attributeName}=${triggerEl.getAttribute(record.attributeName ?? '')}`
        );
      }
    });

    observer.observe(triggerEl, {
      attributeFilter: ['id', 'aria-haspopup', 'aria-controls', 'aria-expanded', 'data-tabster'],
    });

    for (let i = 0; i < 2; i++) {
      await click('.trigger');
      assert.dom('.content').exists();
      assert.dom('.trigger').hasAria('expanded', 'true');

      await click('.trigger');
      assert.dom('.content').doesNotExist();
      assert.dom('.trigger').hasAria('expanded', 'false');
    }

    observer.disconnect();

    const contentId = triggerEl.id.replace(/__trigger$/, '');

    assert.verifySteps([
      `aria-controls=${contentId}`,
      'aria-expanded=true',
      'aria-controls=null',
      'aria-expanded=false',
      `aria-controls=${contentId}`,
      'aria-expanded=true',
      'aria-controls=null',
      'aria-expanded=false',
    ]);
  });
});

module('Application | menu', function (hooks) {
  setupApplicationTest(hooks);
  setupTabster(hooks);

  test('clicking a menu link item navigates and closes the menu', async function (assert) {
    setupRouting(this.owner, function () {
      this.route('foo');
    });

    this.owner.register(
      'template:application',
      <template>
        <PortalTargets />

        <Menu as |m|>
          <m.Trigger class="trigger">
            Trigger
          </m.Trigger>

          <m.Content class="content" as |c|>
            <c.LinkItem @href="/foo">Foo</c.LinkItem>
          </m.Content>
        </Menu>
      </template>
    );

    await visit('/');

    assert.dom('.trigger').hasAttribute('aria-expanded', 'false');
    assert.dom('.content').doesNotExist();

    await click('.trigger');

    assert.strictEqual(currentURL(), '/');
    assert.dom('.trigger').hasAttribute('aria-expanded', 'true');
    assert.dom('.content').hasText('Foo');

    await click('[role="menuitem"]');

    assert.strictEqual(currentURL(), '/foo');
    assert.dom('.trigger').hasAttribute('aria-expanded', 'false');
    assert.dom('.content').doesNotExist();
  });
});
