import EmberRouter from '@ember/routing/router';
import { click, visit } from '@ember/test-helpers';
import { module, test } from 'qunit';
import { setupApplicationTest } from 'ember-qunit';

import { properLinks } from 'ember-primitives/proper-links';
import { scrollRestoration } from 'ember-primitives/scroll-restoration';

/**
 * This app compiles legacy decorators,
 * so these tests pass the arguments that a standard class decorator receives.
 */
const context = {
  kind: 'class',
  name: 'Router',
  metadata: {},
  addInitializer() {},
};

function createRouter() {
  return class Router extends EmberRouter {
    location = 'none';
    rootURL = '/';
  };
}

module('Standard decorators | router', function (hooks) {
  setupApplicationTest(hooks);

  function addLink(href) {
    const link = document.createElement('a');

    link.href = href;
    link.id = 'link';
    document.querySelector('#ember-testing').append(link);
  }

  async function assertHandled(assert, owner, Router) {
    Router.map(function () {
      this.route('foo');
    });

    owner.unregister('router:main');
    owner.register('router:main', Router);

    await visit('/');
    addLink('/foo');
    await click('#link');

    assert.strictEqual(owner.lookup('service:router').currentURL, '/foo');
  }

  test('@properLinks', async function (assert) {
    await assertHandled(assert, this.owner, properLinks(createRouter(), context));
  });

  test('@properLinks with options', async function (assert) {
    const decorator = properLinks({ ignore: ['/bar'] });

    await assertHandled(assert, this.owner, decorator(createRouter(), context));
  });

  test('@properLinks with @scrollRestoration', async function (assert) {
    const Router = scrollRestoration(createRouter(), context);

    await assertHandled(assert, this.owner, properLinks(Router, context));
  });
});
