# Popover

Popovers are built with [Floating UI][docs-floating-ui], a set of utilities for making floating elements relate to each other with minimal configuration. The `<Popover>` component uses the [Popover API](https://developer.mozilla.org/en-US/docs/Web/API/Popover_API) for layering, which totally solves z-index and overflow clipping issues, no portals needed.

One thing to note is that the position of the popover can _escape_ the boundary of a [ShadowDom][docs-shadow-dom] -- all demos on this docs site for `ember-primitives` use a `ShadowDom` to allow for isolated CSS usage within the demos.

[docs-floating-ui]: /5-floaty-bits/floating-ui.md
[docs-floating]: https://floating-ui.com/
[docs-popper]: https://popper.js.org/
[docs-shadow-dom]: https://developer.mozilla.org/en-US/docs/Web/API/Web_components/Using_shadow_DOM

<div class="featured-demo">

```gjs live preview
import { Popover } from "ember-primitives";
import { array, hash } from "@ember/helper";
import { loremIpsum } from "lorem-ipsum";

<template>
  <div class="scroll-content" tabindex="0" role="region" aria-label="Scrollable content">
    {{loremIpsum (hash count=1 units="sentence")}}

    <Popover @placement="top" @offsetOptions={{8}} as |p|>
      <div class="hook" {{p.reference}}>
        the hook / anchor of the popover.
        <br />
        it sticks the boundary of this element.
      </div>
      <p.Content class="floatybit">
        The floaty bit here
        <div class="arrow" {{p.arrow}}></div>
      </p.Content>
    </Popover>

    {{loremIpsum (hash count=2 units="paragraphs")}}
  </div>

  <style>
    @scope {
      .floatybit {
        width: max-content;
        position: absolute;
        background: #222;
        color: white;
        font-weight: bold;
        padding: 5px;
        border-radius: 4px;
        border: none;
        font-size: 90%;
        filter: drop-shadow(0 0 0.75rem rgba(0, 0, 0, 0.4));
        z-index: 10;
      }
      .arrow {
        position: absolute;
        background: #222;
        width: 8px;
        height: 8px;
        transform: rotate(45deg);
      }
      .hook {
        padding: 0.5rem;
        border: 1px solid;
        display: inline-block;
        color: black;
      }
      .scroll-content {
        max-height: 150px;
        overflow-y: auto;
        border: 1px solid;
        padding: 0.5rem;
      }
    }
  </style>
</template>
```

</div>

## Flipping

The popover moves to the opposite side when one of these conditions is true:

- The popover overflows the viewport.
- A scroll container clips the reference element.

To use one condition only, set `elementContext` in `@flipOptions`:

- `'floating'` flips only when the popover overflows the viewport.
- `'reference'` flips only when the reference element is clipped.

A sticky site header does not clip anything, so it does not cause a flip. To include the header, add `padding` to `@flipOptions`.

```hbs
<Popover @flipOptions={{hash padding=(hash top=64)}} as |p|>
  ...
</Popover>
```

## CSS anchor positioning

By default, floating elements use [Floating UI](https://floating-ui.com/). To use [CSS anchor positioning](https://developer.mozilla.org/en-US/docs/Web/CSS/CSS_anchor_positioning) instead, set this flag in your Vite config:

```js
export default defineConfig({
  define: {
    "import.meta.env.EMBER_PRIMITIVES_ANCHOR_POSITIONING": "true",
  },
});
```

The flag applies to `<Popover>`, `<Menu>`, `<FloatingUI>`, and `anchorTo`. In development, the browser console shows the browser bugs that affect floating elements. To try it, open [these docs with the flag on](/anchor-positioning/).

<Callout>

With the flag, semver does not apply to floating elements. When browsers fix the bugs below, ember-primitives will remove its workarounds, and floating elements can behave differently in a minor or patch release.

</Callout>

The flag needs these browsers or later:

- Chrome and Edge 132
- Firefox 147
- Safari 26

With the flag, these behaviors change:

- `elementContext` and `fallbackPlacements` in `@flipOptions` do nothing, so the popover always flips for both conditions in [Flipping](#flipping). `@flipOptions` only uses `padding`.
- `@middleware` and `@hideOptions` do nothing, and the `data` block param is always `undefined`. CSS selects the final side, and the browser does not report it.
- After a flip, the popover stays on the new side until that side has no room. Without the flag, the popover goes back as soon as its placement has room.
- A popover with no room on any side moves over its anchor. Without the flag, part of the popover goes outside of the viewport.
- `@strategy="absolute"` flips at the edges of the page, and not at the edges of the viewport.

### Arrows

Add `{{p.arrow}}` to an element inside of `<p.Content>`. The element is centered on the edge of the popover that faces the reference element, and CSS moves it after a flip. So a square with `transform: rotate(45deg)` needs no other styles.

The arrow is measured once, when the popover shows. If the arrow changes size after that, it stays off center until the popover renders again.

Do not use `filter`, `backdrop-filter`, `transform`, or `contain` on the popover content. Each of these makes the content the containing block of the arrow, and then the arrow cannot find the reference element. This is how CSS works in all browsers, and not a browser bug. Use `box-shadow` for a shadow.

### Limits

- A reference element must generate a CSS box. An `<svg>` does, but a shape inside of an `<svg>` does not.
- Firefox does not detect a clip from a `position: fixed` scroll container ([bug 2107220](https://bugzilla.mozilla.org/show_bug.cgi?id=2107220)).
- Firefox does not keep a centered popover inside of the viewport during a scroll in a nested scroll container ([bug 2101099](https://bugzilla.mozilla.org/show_bug.cgi?id=2101099)).

### Browser bugs

ember-primitives has a workaround for each of these bugs:

- Firefox does not move a popover inside of another popover during a scroll until the next layout ([bug 2107205](https://bugzilla.mozilla.org/show_bug.cgi?id=2107205)).
- Safari does not move an arrow during a scroll until the next layout ([bug 336684](https://bugs.webkit.org/show_bug.cgi?id=336684)).

Each workaround adds a scroll listener. A popover with no arrow that is not nested has no scroll listener.

## Disabled button with tooltip

A common pattern is a button that explains _why_ it's disabled. The tooltip appears on hover and focus, and is itself focusable so screen reader users can read the reason.

<div class="featured-demo">

```gjs live preview
import { Popover } from "ember-primitives";

<template>
  <Popover @placement="top" @offsetOptions={{6}} as |p|>
    <button class="fancy-btn" aria-disabled="true" {{p.reference}}>
      Submit
    </button>

    <p.Content class="tooltip">
      You must fill out all required fields before submitting.
      <div class="arrow" {{p.arrow}}></div>
    </p.Content>
  </Popover>

  <style>
    @scope {
      :scope {
        display: flex;
        justify-content: center;
        align-items: center;
      }
      .fancy-btn {
        padding: 0.5rem 1.5rem;
        border-radius: 4px;
        border: 1px solid;
        display: inline-block;
        color: black;
        background: white;
        font-weight: 600;
        cursor: not-allowed;

        &:hover + .tooltip,
        &:focus-visible + .tooltip {
          opacity: 1;
          pointer-events: all;
        }
      }
      .tooltip {
        display: block;
        opacity: 0;
        pointer-events: none;
        transition: opacity 0.15s;
        width: max-content;
        max-width: 260px;
        background: #222;
        color: white;
        font-weight: bold;
        padding: 5px;
        border-radius: 4px;
        border: none;
        font-size: 90%;
        filter: drop-shadow(0 0 0.75rem rgba(0, 0, 0, 0.4));
        z-index: 10;

        &:hover,
        &:focus,
        &:focus-visible {
          opacity: 1;
          pointer-events: all;
        }
      }
      .arrow {
        position: absolute;
        background: #222;
        width: 8px;
        height: 8px;
        transform: rotate(45deg);
      }
    }
  </style>
</template>
```

</div>

The tooltip is always in the DOM (for screen readers) but visually hidden via `opacity: 0`. On hover or focus of the button, CSS transitions it to `opacity: 1`. The tooltip itself is hoverable and focusable, so users can select and copy the text within it — unlike native `title` attributes which don't allow interaction.

## Usage within a header

It's often common to provide popover-using UIs in site headers, such as a settings menu, or navigation.

<div class="featured-demo">

```gjs live preview
import { Popover } from "ember-primitives";
import { hash } from "@ember/helper";
import { loremIpsum } from "lorem-ipsum";
import { tracked } from "@glimmer/tracking";
import { on } from "@ember/modifier";
import { focusTrap } from "ember-focus-trap";

const settings = tracked(false);
const toggleSettings = () => settings.update((open) => !open);

<template>
  <div class="site not-prose">

    <header>
      <span>My App: click settings -&gt;</span>

      <Popover @offsetOptions={{8}} as |p|>
        <button class="hook" {{p.reference}} {{on "click" toggleSettings}}>
          Settings
        </button>

        {{#if settings.value}}
          <p.Content @as="dialog" class="floatybit">

            <ul>
              <li>a</li>
              <li>not so big list</li>
              <li>of</li>
              <li>
                things<br />

                <Popover @placement="left" @offsetOptions={{16}} as |pp|>
                  <button {{pp.reference}}>view profile</button>

                  <pp.Content class="floatybit">
                    View or edit your profile settings
                    <div class="arrow" {{pp.arrow}}></div>
                  </pp.Content>
                </Popover>
              </li>
            </ul>
            <div class="arrow" {{p.arrow}}></div>
          </p.Content>
        {{/if}}
      </Popover>

    </header>

    <div class="main">
      {{loremIpsum (hash count=2 units="paragraphs")}}
    </div>
  </div>

  <style>
    @scope {
      .floatybit {
        width: 200px;
        position: absolute;
        background: #222;
        color: white;
        font-weight: bold;
        padding: 1rem;
        border-radius: 4px;
        font-size: 90%;
        filter: drop-shadow(0 0 0.75rem rgba(0, 0, 0, 0.4));
        z-index: 10;
        border: 1px solid rgba(0, 255, 255, 0.6);
      }
      .floatybit .floatybit {
        background: light-dark(#eee, #1e293b);
        color: light-dark(black, #f1f5f9);
      }
      .floatybit .floatybit .arrow {
        background: light-dark(#eee, #1e293b);
        transform: translateY(-1rem) rotate(45deg);

        &::before {
          background: light-dark(#eee, #1e293b);
          border-top: 1px solid rgba(0, 255, 255, 0.6);
          transform: rotate(45deg) translateY(7px) translateX(-8px);
          border-left: none;
        }
      }
      ul {
        padding-left: 1rem;
        margin: 0;
      }
      .arrow {
        position: absolute;
        background: #222;
        width: 8px;
        height: 8px;
        transform: rotate(45deg);
        border: 1px solid rgba(0, 255, 255, 0.6);

        &::before {
          content: "";
          position: absolute;
          display: block;
          width: 1rem;
          height: 1rem;
          background: #222;
          transform: rotate(45deg);
          border-left: 1px solid rgba(0, 255, 255, 0.6);
        }
      }
      .hook {
        padding: 0.5rem;
        border: 1px solid light-dark(#000, #e2e8f0);
        display: inline-block;
        color: light-dark(black, #f1f5f9);
        background: light-dark(white, #0f172a);
        border-radius: 4px;
      }
      header {
        display: flex;
        justify-content: space-between;
        align-items: center;
        background: light-dark(white, #0f172a);
        color: light-dark(black, #f1f5f9);
        position: sticky;
        top: 0;
        width: 100%;
        padding: 0.25rem 0.5rem;
        box-shadow: 0px 3px 6px #000000aa;
      }
      .main {
        padding: 0.5rem;
        color: light-dark(black, #94a3b8);
      }
      .site {
        max-height: 200px;
        overflow-y: auto;
        border: 1px solid light-dark(#e2e8f0, #1e293b);
        color-scheme: light dark;
      }
      * {
        box-sizing: border-box;
      }
    }
  </style>
</template>
```

</div>

## Install

```hbs live
<SetupInstructions @src="components/popover.gts" @since="0.0.1" />
```

## API Reference

```gjs live no-shadow
import { ComponentSignature } from "kolay";

<template>
  <ComponentSignature
    @package="ember-primitives"
    @module="declarations/components/popover"
    @name="Signature"
  />
</template>
```

## Accessibility

The `Content` of a popover is focusable, so that keyboard (and screenreader) users can interact with the Popover content. Generally this is great for modals, but also extends to things like tooltips, so that folks can copy the content out.

Since a `Popover` isn't an explicit design pattern provided by W3, but instead, `Popover` is a low level primitive that could be used to build the W3 examples of

- [Modal Dialog](https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/examples/dialog/)
- [Date Picker Dialog](https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/examples/datepicker-dialog/)
- [Date Picker Combobox](https://www.w3.org/WAI/ARIA/apg/patterns/combobox/examples/combobox-datepicker/)
- [Select-Only Combobox](https://www.w3.org/WAI/ARIA/apg/patterns/combobox/examples/combobox-select-only/)
- [Menu Button](https://www.w3.org/WAI/ARIA/apg/patterns/menu-button/)
- and more

## Migrating from <= v0.55

The `<Popover>` component now uses the browser's [Popover API](https://developer.mozilla.org/en-US/docs/Web/API/Popover_API) for layering instead of portals.

### Remove `<PortalTargets />`

You no longer need `<PortalTargets />` in your templates. The Popover API promotes floating content to the browser's top layer natively.

```diff
- import { PortalTargets } from 'ember-primitives/components/portal-targets';
- import { Popover } from 'ember-primitives/components/popover';
+ import { Popover } from 'ember-primitives/components/popover';

  <template>
-   <PortalTargets />
    <Popover as |p|>
      <button {{p.reference}}>Toggle</button>
      <p.Content>Floating content</p.Content>
    </Popover>
  </template>
```

### Remove `@inline`

The `@inline` argument has been removed. All popover content now renders inline in the DOM and uses the Popover API for layering. If you were using `@inline={{true}}`, simply remove it.

```diff
- <p.Content @inline={{true}}>
+ <p.Content>
```

### CSS considerations

The `popover` HTML attribute has a browser UA stylesheet that adds default `border`, `padding`, and `overflow` styles to elements with `[popover]`. The component resets `overflow: visible` automatically so arrows aren't clipped, but you may need to set `border: none` on your floating content if you don't want the browser's default `[popover]` border:

```css
.my-popover-content {
  border: none;
}
```
