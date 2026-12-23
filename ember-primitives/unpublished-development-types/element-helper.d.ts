import '@ember/helper';

import type { ComponentLike } from '@glint/template';
import type { DirectInvokable } from '@glint/template/-private/integration';

type ElementFor<TagName extends string> = TagName extends keyof HTMLElementTagNameMap
  ? HTMLElementTagNameMap[TagName]
  : Element;

type InvokableElementHelper = DirectInvokable<{
  <const TagName extends string>(
    tagName: TagName
  ): ComponentLike<{
    Element: ElementFor<TagName>;
    Blocks: { default: [] };
  }>;
}>;

/**
 * Glint types `element` as a keyword, but not (as of @glint/ember-tsc 1.15)
 * as an import from `@ember/helper`. Remove this file once it does.
 */
declare module '@ember/helper' {
  // eslint-disable-next-line @typescript-eslint/no-empty-object-type
  export interface ElementHelper extends InvokableElementHelper {}
}
