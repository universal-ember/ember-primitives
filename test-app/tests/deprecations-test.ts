import { deprecate } from '@ember/debug';
import { module, test } from 'qunit';

module('Deprecations', function () {
  test('throw', function (assert) {
    assert.throws(
      () =>
        deprecate('this is deprecated', false, {
          id: 'test-app.deprecations-throw',
          for: 'test-app',
          since: { available: '0.0.0', enabled: '0.0.0' },
          until: '1.0.0',
        }),
      /this is deprecated/
    );
  });
});
