# ember-primitives

With `ember-primitives` you only ship as much JS to your users as you need. Import whatever you want.

## Install

```hbs live
<SetupInstructions />
```

While installation is recommended, you are welcome to copy any implementation to your codebase, and most docs pages have a one-off command to help automate this, enabling you to own the code you ship to your users.

## Compatibility

- ember-source 7.1+, or older with [the `element` polyfill](#ember-older-than-71)
- Glint 1.0+
- TypeScript 4.8+
- ember-auto-import 2.6+
- embroider 3.0+

### Ember older than 7.1

`ember-primitives` uses the `element` keyword, which is built in from ember-source 7.1. For older versions, install `ember-element-helper`, and add its template transform to `babel-plugin-ember-template-compilation`:

```js
// babel.config.mjs
export default {
  plugins: [
    [
      "babel-plugin-ember-template-compilation",
      { transforms: ["ember-element-helper/template-transform" /* ... */] },
    ],
    // ...
  ],
};
```

Apps that do not build with Vite also need a webpack rule. See the README of [`ember-element-helper`](https://github.com/emberjs/ember-element-helper).

### CSS Compatibility

- [Open Props](https://open-props.style/)
- [Tailwind](https://tailwindcss.com/)
- [Tachyons](https://tachyons.io/)
- [Bootstrap](https://getbootstrap.com/)
- [Bulma](https://bulma.io/)
- [water.css](https://watercss.kognise.dev/)
- and more!
  (everything is supported)

### Design System Compatibility

- [Carbon, by IBM](https://github.com/carbon-design-system/carbon)
- [Comet, by Discovery Education](https://comet.discoveryeducation.com/)
- [Fundamental, by SAP](https://sap.github.io/fundamental-styles)
- [GOV.UK, by the UK Government](https://design-system.service.gov.uk/)
- [Liquid Oxygen](https://liquid.emd.design/liquid/)
- [PatternFly, by Red Hat](https://www.patternfly.org)
- [Primer, by GitHub](https://primer.style/)
- [Protocol, by Mozilla](https://protocol.mozilla.org/)
- [Toucan, by CrowdStrike](https://github.com/CrowdStrike/tailwind-toucan-base/)
- [Spectrum, by Adobe](https://opensource.adobe.com/spectrum-css/)
- [Vanilla, by Canonical](https://vanillaframework.io/)
- and more!
  (if your design system has standalone CSS, then it is compatible!)
