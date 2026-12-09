# Scroll Restoration

Keeps the scroll position correct between page visits in a single-page app.

Without it, the page keeps the scroll position of the previous page.
A visit to a new page can start in the middle of the page, and the back button does not return to the old position.

With `@scrollRestoration`:

- a visit to a new page scrolls to the top
- a URL with a hash, such as `/docs#install`, scrolls to the element with that id
- back and forward scroll to the position the page had before
- a change to only the query params does not scroll

## Install

```hbs live
<SetupInstructions @src="scroll-restoration.ts" @since="0.67.0" />
```

## Setup

Import `scrollRestoration` and apply it to your Router.

```diff
  // app/router.js
  import EmberRouter from "@ember/routing/router";

  import config from "my-app/config/environment";
+ import { scrollRestoration } from "ember-primitives/scroll-restoration";

+ @scrollRestoration
  export default class Router extends EmberRouter {
    location = config.locationType;
    rootURL = config.rootURL;
  }
```

## With `@properLinks`

`@scrollRestoration` and [`@properLinks`](/4-routing/proper-links) are separate, and you can use one without the other.
Most apps use both, in any order.

```js
import { properLinks } from "ember-primitives/proper-links";
import { scrollRestoration } from "ember-primitives/scroll-restoration";

@properLinks
@scrollRestoration
export default class Router extends EmberRouter {}
```

`@properLinks` makes a plain `<a>` transition in the app, and it keeps the hash of the link on the URL.
`@scrollRestoration` then scrolls to the element for that hash.

```hbs
<a href="/docs/install#requirements">Requirements</a>
```

Without `@properLinks`, a transition that starts from the router, such as `router.transitionTo`, drops the hash, and the page starts at the top.

## A page that scrolls inside a container

By default, the document scrolls.
If your layout scrolls inside an element, return that element from `element`.

```js
@scrollRestoration({
  element: () => document.querySelector("[data-main-scroll-container]"),
})
export default class Router extends EmberRouter {}
```

## Content that loads after the transition

The saved position can be further down than a short page.
If a page shows a loading state first, the browser cannot scroll to the saved position yet.

Set `manual: true`, and render `{{restoreScroll}}` after the content loads.
The scroll position changes when `{{restoreScroll}}` renders.

```js
@scrollRestoration({ manual: true })
export default class Router extends EmberRouter {}
```

```gjs
import { restoreScroll } from "ember-primitives/scroll-restoration";

<template>
  {{#if @model.isLoaded}}
    <Content />
    {{restoreScroll}}
  {{else}}
    Loading...
  {{/if}}
</template>
```

If one template shows each page, pass the page content to `{{restoreScroll}}`.
It runs again when the value changes, and not when the value stays the same.

```hbs
{{restoreScroll @page}}
```

On back and forward, if the user scrolls, touches, clicks, or types before `{{restoreScroll}}` renders, the saved position is not used.
A new page always starts at the top, or at its hash target.

`{{restoreScroll}}` does nothing when the router has no scroll restoration, so a shared layout can render it for all apps.

## How positions are saved

- The position is saved before each transition, and when the page unloads.
- Each history entry has its own position. With `location = "history"`, two visits to one URL have different positions.
- Positions are kept in `sessionStorage`, so they last through a reload, and are cleared when the tab closes.
- Only the last 50 positions are kept.

## Without a decorator

`setupScrollRestoration` takes the router service, and the same options.

```js
import Route from "@ember/routing/route";
import { service } from "@ember/service";
import { setupScrollRestoration } from "ember-primitives/scroll-restoration";

export default class ApplicationRoute extends Route {
  @service router;

  constructor(...args) {
    super(...args);
    setupScrollRestoration(this.router, { manual: true });
  }
}
```

## API Reference

<APIDocs @declaration="scroll-restoration" @name="Options" />
<APIDocs @declaration="scroll-restoration" @name="scrollRestoration" />
<APIDocs @declaration="scroll-restoration" @name="setupScrollRestoration" />

### `restoreScroll`

Applies the scroll position of the current visit. Only needed with `manual: true`.

Pass the page content as `content`, so that the helper runs again when the content changes.

```gjs live no-shadow
import { HelperSignature } from "kolay";

<template>
  <HelperSignature
    @package="ember-primitives"
    @module="declarations/scroll-restoration"
    @name="RestoreScrollSignature"
  />
</template>
```
