# Drawer

For a drawer or bottom sheet, we recommend [ember-mobile-drawer](https://github.com/nickschot/ember-mobile-drawer).

<Callout>

This page is a short introduction. Refer to [the ember-mobile-drawer README](https://github.com/nickschot/ember-mobile-drawer#readme) for all options, and to [the playground](https://nickschot.github.io/ember-mobile-drawer/) for more examples.

If you only need a native `<dialog>` without gestures, use [Drawer (vanilla)](/5-floaty-bits/drawer-vanilla.md).

</Callout>

## Features

* Touch and pen drag gestures with spring animations
* Snap points in pixels, percentages, or the height of the content
* Placement at the bottom, top, left, or right
* Modal by default, with an optional non-modal mode
* Optional iOS theme
* Test helpers to open, close, and drag drawers

## Install

```hbs live
<SetupInstructions @name="ember-mobile-drawer" />
```

Import the base styles one time, for example in `app/app.ts`. The drawer does not work without them.

```js
import 'ember-mobile-drawer/styles.css';
```

## Example

Drag the sheet on a touch device, or with touch emulation in the developer tools of your browser. The drawer does not drag with a mouse.

The drawer uses `position: fixed`. If an ancestor has a `transform` or `will-change: transform`, render the drawer in a [Portal](/5-floaty-bits/portal.md). The content wrapper of ember-mobile-menu is one such ancestor.

<div class="featured-demo">

```gjs live preview no-shadow
import 'ember-mobile-drawer/styles.css';

import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { fn } from '@ember/helper';
import { on } from '@ember/modifier';
import { MobileDrawer } from 'ember-mobile-drawer';
import { Portal } from 'ember-primitives/components/portal';

const SNAP_POINTS = [0, '50%', '100%'];

export default class Demo extends Component {
  @tracked active = 0;

  setActive = (index) => (this.active = index);

  <template>
    <button type="button" {{on "click" (fn this.setActive 1)}}>Open Drawer</button>

    <Portal @to="body" @append={{true}}>
      <MobileDrawer
        @snapPoints={{SNAP_POINTS}}
        @activeSnapPoint={{this.active}}
        @onSnapPointChange={{this.setActive}}
        aria-labelledby="drawer-title"
        class="demo-drawer not-prose"
        as |drawer|
      >
        <drawer.Grabber class="grabber" data-mobile-drawer-pinned />
        <div class="content">
          <h2 id="drawer-title">Example Drawer</h2>
          <p>Drag the sheet, or use the buttons.</p>
          <button type="button" {{on "click" drawer.open}}>Expand</button>
          <button type="button" {{on "click" drawer.close}}>Close</button>
        </div>
      </MobileDrawer>
    </Portal>

    <style>
      .demo-drawer {
        --mobile-drawer-radius: 1rem;

        .grabber {
          position: sticky;
          top: 0;
          display: block;
          width: 100%;
          padding: 0.75rem 0;
          border: none;
          background: var(--mobile-drawer-background, Canvas);

          &::before {
            content: "";
            display: block;
            width: 3rem;
            height: 0.25rem;
            margin: 0 auto;
            border-radius: 1rem;
            background: GrayText;
          }
        }

        .content {
          padding: 0 1rem 1rem;
        }

        h2 {
          font-size: 1.5rem;
        }
      }
    </style>
  </template>
}
```

</div>

## Accessibility

A modal drawer traps focus and makes the rest of the page inert. The <kbd>esc</kbd> key closes it, and focus returns to the element that had focus before.

Give each modal drawer a name with `aria-labelledby` or `aria-label`. Always include a close button, because the grabber does not close the drawer.

## Resources

- [Playground](https://nickschot.github.io/ember-mobile-drawer/)
- [GitHub Repository](https://github.com/nickschot/ember-mobile-drawer)
- [NPM Package](https://www.npmjs.com/package/ember-mobile-drawer)
