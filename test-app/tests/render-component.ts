import { appEmberSatisfies, importSync, macroCondition } from '@embroider/macros';

import type * as Renderer from '@ember/renderer';

/**
 * `undefined` before ember-source 6.8, which does not have `renderComponent`.
 * Use it with `test.if`, so that older versions skip the test.
 */
export const renderComponent = (
  macroCondition(appEmberSatisfies('>=6.8.0'))
    ? (importSync('@ember/renderer') as typeof Renderer).renderComponent
    : undefined
) as typeof Renderer.renderComponent;

export const hasRenderComponent = Boolean(renderComponent);

/**
 * In ember-source 6.8, `destroy()` twice in the same tick throws from inside of the renderer.
 */
export const canDestroyTwiceInOneTick = macroCondition(appEmberSatisfies('>=7.1.0')) ? true : false;
