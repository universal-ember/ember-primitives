# Proper Links

Enables usage of plain `<a>` tags.
You no longer need to use a component to have single-page-app navigation 🎉.

## Install

```hbs live
<SetupInstructions @src="proper-links.ts" @since="0.0.1" />
```

## Setup

import `properLinks` and apply it to your Router.

```diff
  // app/router.js
  import EmberRouter from "@ember/routing/router";

  import config from "docs-app/config/environment";
+ import { properLinks } from "ember-primitives/proper-links";

+ @properLinks
  export default class Router extends EmberRouter {
    location = config.locationType;
    rootURL = config.rootURL;
  }
```

## Example

Once `@properLinks` is installed and setup, you can use plain `<a>` tags for navigation like this

```gjs live preview
<template>
  <nav id="example" style="display: flex; gap: 0.5rem">
    <a href="/">Home</a>
    <a href="#example">Link using a hash</a>
    <a href="/4-routing/link">Link docs</a>
    <a href="/4-routing/external-link">ExternalLink docs</a>
    <a href="https://developer.mozilla.org">MDN ➚</a>
  </nav>
</template>
```

## Links with a hash

A link to another page can have a hash, such as `/4-routing/link#example`.
The router drops the hash during a transition, so `@properLinks` puts it back on the URL when the transition ends.

`@properLinks` does not scroll.
Add [`@scrollRestoration`](/4-routing/scroll-restoration) to scroll to the element for the hash, to start new pages at the top, and to restore the position on back and forward.

```js
import { properLinks } from "ember-primitives/proper-links";
import { scrollRestoration } from "ember-primitives/scroll-restoration";

@properLinks
@scrollRestoration
export default class Router extends EmberRouter {}
```
