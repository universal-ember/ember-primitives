# Changelog 






## Release (2026-12-23)

* ember-primitives 0.71.0 (minor)
* @universal-ember/docs-support 0.10.5 (patch)

#### :rocket: Enhancement
* `ember-primitives`
  * [#917](https://github.com/universal-ember/ember-primitives/pull/917) [BREAKING] Use the built-in element keyword, drop ember-element-helper - consumers prior to ember-source 7.1 can use ember-element-helper's babel-plugin/polyfill ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :house: Internal
* `ember-primitives`
  * [#918](https://github.com/universal-ember/ember-primitives/pull/918) Fix tests on Ember 7.5+ ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-12-23)

* ember-primitives 0.70.2 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#913](https://github.com/universal-ember/ember-primitives/pull/913) Listen to the router service in scroll restoration ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-12-23)

* ember-primitives 0.70.1 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#911](https://github.com/universal-ember/ember-primitives/pull/911) Fix ember-primitives dependencies and test-support types path ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#898](https://github.com/universal-ember/ember-primitives/pull/898) Fix PortalTarget registration when targets unmount ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#892](https://github.com/universal-ember/ember-primitives/pull/892) Do not save system or other-tab color schemes as the preference ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#890](https://github.com/universal-ember/ember-primitives/pull/890) Fix Tabs panels for @value tabs and @activeTab changes after a click ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#889](https://github.com/universal-ember/ember-primitives/pull/889) Keep the slider's native input on the shown value ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#888](https://github.com/universal-ember/ember-primitives/pull/888) Fix Rating onChange toggle value, total, and fractional steps ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#886](https://github.com/universal-ember/ember-primitives/pull/886) Resizable: end a drag when its handle or group goes away ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#902](https://github.com/universal-ember/ember-primitives/pull/902) Apply a Zoetrope gap or offset of 0 ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#899](https://github.com/universal-ember/ember-primitives/pull/899) Skip setupTabster when the context is destroyed during the import ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#891](https://github.com/universal-ember/ember-primitives/pull/891) Render the loaded component when load has no success block ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#893](https://github.com/universal-ember/ember-primitives/pull/893) Cache createAsyncService per owner ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#894](https://github.com/universal-ember/ember-primitives/pull/894) Resolve relative Link hrefs against the current page ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#895](https://github.com/universal-ember/ember-primitives/pull/895) Ignore extra whitespace in bodyClass ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#896](https://github.com/universal-ember/ember-primitives/pull/896) Show suggestions when emit finds no matching file ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#897](https://github.com/universal-ember/ember-primitives/pull/897) Stop IncrementalEach ticks after the last batch ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#900](https://github.com/universal-ember/ember-primitives/pull/900) Install the ResizeObserver onerror wrapper once and keep the handler result ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#901](https://github.com/universal-ember/ember-primitives/pull/901) Progress: treat a max of 0 as invalid ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#906](https://github.com/universal-ember/ember-primitives/pull/906) Shadowed: copy only stylesheets and <style> tags with @includeStyles ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#903](https://github.com/universal-ember/ember-primitives/pull/903) Fix OTP test waiters and let <Submit> yield its block ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#904](https://github.com/universal-ember/ember-primitives/pull/904) Set up the menu trigger once per element ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#905](https://github.com/universal-ember/ember-primitives/pull/905) anchorTo: pass hideOptions to the hide middleware and skip updates after teardown ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#907](https://github.com/universal-ember/ember-primitives/pull/907) Remove dead code and stale turbo inputs ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#908](https://github.com/universal-ember/ember-primitives/pull/908) Share the modal dialog logic between Modal and Drawer ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#910](https://github.com/universal-ember/ember-primitives/pull/910) CommandPalette: ignore keydown events without a key ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#887](https://github.com/universal-ember/ember-primitives/pull/887) Keep Toggle and Switch state in sync when @onChange is passed ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-12-21)

* ember-primitives 0.70.0 (minor)
* @universal-ember/docs-support 0.10.4 (patch)

#### :rocket: Enhancement
* `ember-primitives`
  * [#883](https://github.com/universal-ember/ember-primitives/pull/883) Resizable: @minSize in pixels ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-12-18)

* @universal-ember/docs-support 0.10.3 (patch)

#### :bug: Bug Fix
* `@universal-ember/docs-support`
  * [#881](https://github.com/universal-ember/ember-primitives/pull/881) docs-support: fix the page column collapsing in Firefox ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :memo: Documentation
* `@universal-ember/docs-support`
  * [#796](https://github.com/universal-ember/ember-primitives/pull/796) style(docs): restyle home page ([@olenderhub](https://github.com/olenderhub))

#### Committers: 2
- Hubert Olender ([@olenderhub](https://github.com/olenderhub))
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-12-18)

* ember-primitives 0.69.1 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#879](https://github.com/universal-ember/ember-primitives/pull/879) Check the anchor positioning flag in its development warnings ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#877](https://github.com/universal-ember/ember-primitives/pull/877) Read styles before writing them when many floating elements render ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-12-18)

* ember-primitives 0.69.0 (minor)
* @universal-ember/docs-support 0.10.2 (patch)

#### :rocket: Enhancement
* `ember-primitives`
  * [#841](https://github.com/universal-ember/ember-primitives/pull/841) Add CSS anchor positioning behind a flag ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-12-17)

* ember-primitives 0.68.2 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#873](https://github.com/universal-ember/ember-primitives/pull/873) Popover: show content once it is in the document ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-12-11)

* ember-primitives 0.68.1 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#871](https://github.com/universal-ember/ember-primitives/pull/871) Menu: close the menu when focus leaves it ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-12-11)

* ember-primitives 0.68.0 (minor)
* @universal-ember/docs-support 0.10.1 (patch)

#### :rocket: Enhancement
* `ember-primitives`
  * [#869](https://github.com/universal-ember/ember-primitives/pull/869) Resizable: @collapsed and @onCollapsedChange on Panel ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-12-09)

* ember-primitives 0.67.0 (minor)
* @universal-ember/docs-support 0.10.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`, `@universal-ember/docs-support`
  * [#866](https://github.com/universal-ember/ember-primitives/pull/866) Add ember-primitives/scroll-restoration ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-12-04)

* ember-primitives 0.66.0 (minor)
* @universal-ember/docs-support 0.9.19 (patch)

#### :rocket: Enhancement
* `ember-primitives`
  * [#864](https://github.com/universal-ember/ember-primitives/pull/864) Update ember-element-helper to 1.0 ([@johanrd](https://github.com/johanrd))

#### Committers: 1
- Johan Røed ([@johanrd](https://github.com/johanrd))

## Release (2026-11-25)

* ember-primitives 0.65.0 (minor)
* @universal-ember/docs-support 0.9.18 (patch)

#### :rocket: Enhancement
* `ember-primitives`
  * [#862](https://github.com/universal-ember/ember-primitives/pull/862) Support @disabled on Menu Item and LinkItem ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#861](https://github.com/universal-ember/ember-primitives/pull/861) Add DisabledItem to Menu ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-11-20)

* ember-primitives 0.64.3 (patch)
* @universal-ember/docs-support 0.9.17 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#860](https://github.com/universal-ember/ember-primitives/pull/860) Render tab panels in the first render ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :memo: Documentation
* `@universal-ember/docs-support`
  * [#859](https://github.com/universal-ember/ember-primitives/pull/859) docs: use tracked() instead of cell() ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* `ember-primitives`, `@universal-ember/docs-support`
  * [#855](https://github.com/universal-ember/ember-primitives/pull/855) Use ember-source 7.4 by default in docs and tests ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :house: Internal
* `ember-primitives`, `@universal-ember/docs-support`
  * [#855](https://github.com/universal-ember/ember-primitives/pull/855) Use ember-source 7.4 by default in docs and tests ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-11-07)

* ember-primitives 0.64.2 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#835](https://github.com/universal-ember/ember-primitives/pull/835) Flip Popover when the popover or its anchor overflows ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-11-06)

* ember-primitives 0.64.1 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#851](https://github.com/universal-ember/ember-primitives/pull/851) Slider: put the pointer target under the visual thumb ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-11-06)

* ember-primitives 0.64.0 (minor)
* @universal-ember/docs-support 0.9.16 (patch)

#### :rocket: Enhancement
* `ember-primitives`
  * [#849](https://github.com/universal-ember/ember-primitives/pull/849) Add FileDrop and DocumentFileDrop ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-11-02)

* ember-primitives 0.63.1 (patch)
* @universal-ember/docs-support 0.9.15 (patch)
* which-heading-do-i-need 0.4.2 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#847](https://github.com/universal-ember/ember-primitives/pull/847) CommandPalette: lowercase private args, so Ember 5 and 6 can build it ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :house: Internal
* `@universal-ember/docs-support`, `which-heading-do-i-need`
  * [#845](https://github.com/universal-ember/ember-primitives/pull/845) Fix Deploy Preview failures on Turbo cache hits ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-10-30)

* ember-primitives 0.63.0 (minor)
* @universal-ember/docs-support 0.9.14 (patch)

#### :rocket: Enhancement
* `ember-primitives`
  * [#818](https://github.com/universal-ember/ember-primitives/pull/818) OTP: support paste and browser autofill ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#823](https://github.com/universal-ember/ember-primitives/pull/823) CommandPalette: announce the number of results ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :bug: Bug Fix
* `ember-primitives`
  * [#819](https://github.com/universal-ember/ember-primitives/pull/819) Tabs: expose selection on link tabs and make panels reachable ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#820](https://github.com/universal-ember/ember-primitives/pull/820) Switch: remove aria-checked and fix the element type ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#821](https://github.com/universal-ember/ember-primitives/pull/821) Menu: name the menu with its trigger ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#825](https://github.com/universal-ember/ember-primitives/pull/825) Rating: give Range the scale of the rating ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#814](https://github.com/universal-ember/ember-primitives/pull/814) Rating: keep the value of a readonly rating ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#813](https://github.com/universal-ember/ember-primitives/pull/813) Zoetrope: do not trap Tab on a slide ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#815](https://github.com/universal-ember/ember-primitives/pull/815) Modal and Drawer: open modally with @open ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#817](https://github.com/universal-ember/ember-primitives/pull/817) Slider: announce the tick value, not its index ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#822](https://github.com/universal-ember/ember-primitives/pull/822) Link: set aria-current on the active link ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#826](https://github.com/universal-ember/ember-primitives/pull/826) Zoetrope: respect prefers-reduced-motion ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#827](https://github.com/universal-ember/ember-primitives/pull/827) Menu: Escape closes only the menu inside a dialog ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#828](https://github.com/universal-ember/ember-primitives/pull/828) Tabs: Tab enters the tablist on the selected tab ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#812](https://github.com/universal-ember/ember-primitives/pull/812) Accordion: report the expanded state to screen readers ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :memo: Documentation
* `ember-primitives`
  * [#829](https://github.com/universal-ember/ember-primitives/pull/829) Docs: say where accessible names go ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-08-19)

* ember-primitives 0.62.0 (minor)
* @universal-ember/docs-support 0.9.13 (patch)

#### :rocket: Enhancement
* `ember-primitives`
  * [#799](https://github.com/universal-ember/ember-primitives/pull/799) Add `<CommandPalette>`, Add `<Dialog>` -- [Breaking]: `<Modal>` was previously aliased to `<Dialog>` and is now _just_ `<Modal>` ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))

#### :bug: Bug Fix
* `@universal-ember/docs-support`
  * [#790](https://github.com/universal-ember/ember-primitives/pull/790) docs-support: side-nav highlight for extension-suffixed URLs ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))
  * [#797](https://github.com/universal-ember/ember-primitives/pull/797) fix(docs-support): stop double-prefixing SideNav links with rootURL ([@patricklx](https://github.com/patricklx))

#### :house: Internal
* `ember-primitives`
  * [#802](https://github.com/universal-ember/ember-primitives/pull/802) Fix ci ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* Other
  * [#800](https://github.com/universal-ember/ember-primitives/pull/800) Fix CI: stop running `pnpm install` next to builds ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))
  * [#798](https://github.com/universal-ember/ember-primitives/pull/798) docs(contributor): contributors readme action update ([@github-actions[bot]](https://github.com/apps/github-actions))
* `@universal-ember/docs-support`
  * [#794](https://github.com/universal-ember/ember-primitives/pull/794) docs-app: preview the unreleased kolay (docs() + apiDocs() plugin split) ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))

#### Committers: 4
- @NullVoxPopuli's reduced-access machine account for AI usage ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))
- GitHub Actions [Bot] ([@github-actions](https://github.com/apps/github-actions))
- Patrick Pircher ([@patricklx](https://github.com/patricklx))
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-07-20)

* ember-primitives 0.61.1 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#783](https://github.com/universal-ember/ember-primitives/pull/783) Resizable: query the DOM once per interaction, not once per layer ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))

#### :memo: Documentation
* [#789](https://github.com/universal-ember/ember-primitives/pull/789) docs(contributor): contributors readme action update ([@github-actions[bot]](https://github.com/apps/github-actions))
* [#784](https://github.com/universal-ember/ember-primitives/pull/784) docs: unify install instructions across all pages via SetupInstructions `@since` ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))

#### :house: Internal
* [#785](https://github.com/universal-ember/ember-primitives/pull/785) Fix Deploy Preview: opt in to fork PR checkout under actions/checkout@v7 ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))

#### Committers: 2
- @NullVoxPopuli's reduced-access machine account for AI usage ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))
- GitHub Actions [Bot] ([@github-actions](https://github.com/apps/github-actions))

## Release (2026-07-20)

* ember-primitives 0.61.0 (minor)
* @universal-ember/docs-support 0.9.12 (patch)

#### :rocket: Enhancement
* `ember-primitives`
  * [#778](https://github.com/universal-ember/ember-primitives/pull/778) Add <Resizable> panel-group component ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))

#### :house: Internal
* [#782](https://github.com/universal-ember/ember-primitives/pull/782) docs(contributor): contributors readme action update ([@github-actions[bot]](https://github.com/apps/github-actions))
* [#779](https://github.com/universal-ember/ember-primitives/pull/779) Fix flaky {{onResize}} tests ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))

#### Committers: 2
- @NullVoxPopuli's reduced-access machine account for AI usage ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))
- GitHub Actions [Bot] ([@github-actions](https://github.com/apps/github-actions))

## Release (2026-07-13)

* ember-primitives 0.60.1 (patch)
* which-heading-do-i-need 0.4.1 (patch)

#### :bug: Bug Fix
* `which-heading-do-i-need`
  * [#776](https://github.com/universal-ember/ember-primitives/pull/776) which-heading-do-i-need: nested sections are not heading context; heading-less boundaries are transparent ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))

#### Committers: 1
- @NullVoxPopuli's reduced-access machine account for AI usage ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))

## Release (2026-07-03)

* ember-primitives 0.60.0 (minor)
* @universal-ember/docs-support 0.9.11 (patch)
* which-heading-do-i-need 0.4.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`
  * [#654](https://github.com/universal-ember/ember-primitives/pull/654) New component: `<Slider>` (supports range, multiple thumbs, etc) ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* `which-heading-do-i-need`
  * [#761](https://github.com/universal-ember/ember-primitives/pull/761) Use more strict type for heading level ([@bertdeblock](https://github.com/bertdeblock))

#### :bug: Bug Fix
* `ember-primitives`
  * [#772](https://github.com/universal-ember/ember-primitives/pull/772) Slider ergonomics: ship the structural CSS with the component ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))

#### :memo: Documentation
* [#763](https://github.com/universal-ember/ember-primitives/pull/763) docs(contributor): contributors readme action update ([@github-actions[bot]](https://github.com/apps/github-actions))
* [#756](https://github.com/universal-ember/ember-primitives/pull/756) docs(contributor): contributors readme action update ([@github-actions[bot]](https://github.com/apps/github-actions))

#### :house: Internal
* `ember-primitives`
  * [#773](https://github.com/universal-ember/ember-primitives/pull/773) Slider: replace adopted-stylesheet modifier with a static CSS import ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))
  * [#755](https://github.com/universal-ember/ember-primitives/pull/755) Add eslint-plugin-compat to lint addon source against supported browsers ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))
* `ember-primitives`, `which-heading-do-i-need`
  * [#757](https://github.com/universal-ember/ember-primitives/pull/757) Prepare Release ([@github-actions[bot]](https://github.com/apps/github-actions))
* Other
  * [#758](https://github.com/universal-ember/ember-primitives/pull/758) Update demo ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 4
- @NullVoxPopuli's reduced-access machine account for AI usage ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))
- Bert De Block ([@bertdeblock](https://github.com/bertdeblock))
- GitHub Actions [Bot] ([@github-actions](https://github.com/apps/github-actions))
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-06-01)

* ember-primitives 0.59.2 (patch)
* which-heading-do-i-need 0.3.0 (minor)

#### :rocket: Enhancement
* `which-heading-do-i-need`
  * [#761](https://github.com/universal-ember/ember-primitives/pull/761) Use more strict type for heading level ([@bertdeblock](https://github.com/bertdeblock))

#### :memo: Documentation
* [#763](https://github.com/universal-ember/ember-primitives/pull/763) docs(contributor): contributors readme action update ([@github-actions[bot]](https://github.com/apps/github-actions))
* [#756](https://github.com/universal-ember/ember-primitives/pull/756) docs(contributor): contributors readme action update ([@github-actions[bot]](https://github.com/apps/github-actions))

#### :house: Internal
* Other
  * [#758](https://github.com/universal-ember/ember-primitives/pull/758) Update demo ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* `ember-primitives`
  * [#755](https://github.com/universal-ember/ember-primitives/pull/755) Add eslint-plugin-compat to lint addon source against supported browsers ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))

#### Committers: 4
- @NullVoxPopuli's reduced-access machine account for AI usage ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))
- Bert De Block ([@bertdeblock](https://github.com/bertdeblock))
- GitHub Actions [Bot] ([@github-actions](https://github.com/apps/github-actions))
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-05-24)

* ember-primitives 0.59.1 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#747](https://github.com/universal-ember/ember-primitives/pull/747) Polyfill requestIdleCallback for Safari ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))

#### :house: Internal
* [#748](https://github.com/universal-ember/ember-primitives/pull/748) Convert IncrementalEach docs demo to a class component ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))

#### Committers: 1
- @NullVoxPopuli's reduced-access machine account for AI usage ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))

## Release (2026-05-24)

* ember-primitives 0.59.0 (minor)
* @universal-ember/docs-support 0.9.10 (patch)

#### :rocket: Enhancement
* `ember-primitives`
  * [#743](https://github.com/universal-ember/ember-primitives/pull/743) Improve `<IncrementalEach>` performance, update docs ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :bug: Bug Fix
* `ember-primitives`
  * [#744](https://github.com/universal-ember/ember-primitives/pull/744) Fix TS errors in IncrementalEach splitIntoBuckets ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))

#### :memo: Documentation
* `ember-primitives`
  * [#743](https://github.com/universal-ember/ember-primitives/pull/743) Improve `<IncrementalEach>` performance, update docs ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 2
- @NullVoxPopuli's reduced-access machine account for AI usage ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-05-23)

* ember-primitives 0.58.0 (minor)
* @universal-ember/docs-support 0.9.9 (patch)

#### :rocket: Enhancement
* `ember-primitives`
  * [#740](https://github.com/universal-ember/ember-primitives/pull/740) Add IncrementalEach: render large lists a batch at a time ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))

#### :house: Internal
* `ember-primitives`
  * [#737](https://github.com/universal-ember/ember-primitives/pull/737) Fix internal types ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 2
- @NullVoxPopuli's reduced-access machine account for AI usage ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-04-26)

* ember-primitives 0.57.0 (minor)
* @universal-ember/docs-support 0.9.8 (patch)

#### :rocket: Enhancement
* `ember-primitives`
  * [#727](https://github.com/universal-ember/ember-primitives/pull/727) Update tracked-toolbox to v3 ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))

#### Committers: 1
- @NullVoxPopuli's reduced-access machine account for AI usage ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))

## Release (2026-04-20)

* ember-primitives 0.56.0 (minor)
* @universal-ember/docs-support 0.9.7 (patch)

#### :rocket: Enhancement
* `ember-primitives`
  * [#722](https://github.com/universal-ember/ember-primitives/pull/722) Replace portals with Popover API for layering ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))

#### Committers: 1
- @NullVoxPopuli's reduced-access machine account for AI usage ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))

## Release (2026-04-10)

* ember-primitives 0.55.2 (patch)
* @universal-ember/docs-support 0.9.6 (patch)
* which-heading-do-i-need 0.2.7 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#721](https://github.com/universal-ember/ember-primitives/pull/721) Prevent color scheme update if local preference is set ([@evoactivity](https://github.com/evoactivity))

#### :memo: Documentation
* [#698](https://github.com/universal-ember/ember-primitives/pull/698) docs(contributor): contributors readme action update ([@github-actions[bot]](https://github.com/apps/github-actions))

#### :house: Internal
* `ember-primitives`, `@universal-ember/docs-support`, `which-heading-do-i-need`
  * [#719](https://github.com/universal-ember/ember-primitives/pull/719) Update devdeps ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* Other
  * [#720](https://github.com/universal-ember/ember-primitives/pull/720) Fix Deploy: Production wrangler install failure ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))
  * [#718](https://github.com/universal-ember/ember-primitives/pull/718) Fix deploy preview comments on fork PRs ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))
  * [#717](https://github.com/universal-ember/ember-primitives/pull/717) Upgrade all CI actions to latest versions ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))
  * [#716](https://github.com/universal-ember/ember-primitives/pull/716) Fix deploy-preview concurrency group to be per-PR ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))
  * [#707](https://github.com/universal-ember/ember-primitives/pull/707) Hoist ember-primitives to fix transitive dep resolution ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))
  * [#706](https://github.com/universal-ember/ember-primitives/pull/706) Fix headRepository owner lookup in deploy preview ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))
  * [#705](https://github.com/universal-ember/ember-primitives/pull/705) Fix deploy preview workflow_dispatch by resolving PR info upfront ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))
  * [#704](https://github.com/universal-ember/ember-primitives/pull/704) Move injected deps sync to _syncPnpm (runs after builds) ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))
  * [#703](https://github.com/universal-ember/ember-primitives/pull/703) Fix injected deps sync when turbo replays cached builds ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))
  * [#702](https://github.com/universal-ember/ember-primitives/pull/702) Fix injected deps sync when turbo replays cached builds ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))
  * [#701](https://github.com/universal-ember/ember-primitives/pull/701) Fix deploy preview checkout for fork PRs ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))
* `ember-primitives`
  * [#713](https://github.com/universal-ember/ember-primitives/pull/713) Upgrade pnpm from 10.30.3 to 10.33.0 ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))

#### Committers: 4
- @NullVoxPopuli's reduced-access machine account for AI usage ([@NullVoxPopuli-ai-agent](https://github.com/NullVoxPopuli-ai-agent))
- GitHub Actions [Bot] ([@github-actions](https://github.com/apps/github-actions))
- Liam ([@evoactivity](https://github.com/evoactivity))
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-04-04)

* ember-primitives 0.55.1 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#695](https://github.com/universal-ember/ember-primitives/pull/695) Give glint/template peer dep semver range ([@bendemboski](https://github.com/bendemboski))

#### Committers: 1
- Ben Demboski ([@bendemboski](https://github.com/bendemboski))

## Release (2026-03-23)

* ember-primitives 0.55.0 (minor)
* @universal-ember/docs-support 0.9.5 (patch)

#### :rocket: Enhancement
* `ember-primitives`
  * [#689](https://github.com/universal-ember/ember-primitives/pull/689) Implement storage event listener for color scheme ([@evoactivity](https://github.com/evoactivity))

#### Committers: 1
- Liam ([@evoactivity](https://github.com/evoactivity))

## Release (2026-03-15)

* ember-primitives 0.54.0 (minor)
* @universal-ember/docs-support 0.9.4 (patch)

#### :rocket: Enhancement
* `ember-primitives`
  * [#684](https://github.com/universal-ember/ember-primitives/pull/684) Simplify event handling in proper-links.ts ([@evoactivity](https://github.com/evoactivity))

#### :house: Internal
* Other
  * [#680](https://github.com/universal-ember/ember-primitives/pull/680) Add '--isolated' argument to chrome-devtools command ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#677](https://github.com/universal-ember/ember-primitives/pull/677) Delete push-dist because this repo publishes more than one package ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* `@universal-ember/docs-support`
  * [#679](https://github.com/universal-ember/ember-primitives/pull/679) Eject tailwind ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#675](https://github.com/universal-ember/ember-primitives/pull/675) Tailwind 4 ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 2
- Liam Potter ([@evoactivity](https://github.com/evoactivity))
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-02-24)

* ember-primitives 0.53.1 (patch)
* @universal-ember/docs-support 0.9.3 (patch)
* which-heading-do-i-need 0.2.6 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#674](https://github.com/universal-ember/ember-primitives/pull/674) Fix Switch `@onChange` argument order — pass `(checked: boolean, event: Event)` ([@Copilot](https://github.com/apps/copilot-swe-agent))

#### :memo: Documentation
* [#670](https://github.com/universal-ember/ember-primitives/pull/670) Fix missing @package in CommentQuery causing a11y test failures ([@Copilot](https://github.com/apps/copilot-swe-agent))
* [#669](https://github.com/universal-ember/ember-primitives/pull/669) Remove manifest-fetching script from test HTML ([@Copilot](https://github.com/apps/copilot-swe-agent))
* [#665](https://github.com/universal-ember/ember-primitives/pull/665) Clarify Portal CSS selector support and PortalTargets defaults ([@Copilot](https://github.com/apps/copilot-swe-agent))
* [#648](https://github.com/universal-ember/ember-primitives/pull/648) Draggable Switch Demo ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :house: Internal
* `@universal-ember/docs-support`
  * [#667](https://github.com/universal-ember/ember-primitives/pull/667) Re enable a11y testing ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* Other
  * [#666](https://github.com/universal-ember/ember-primitives/pull/666) Add context7.json with URL and public key ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* `ember-primitives`, `@universal-ember/docs-support`, `which-heading-do-i-need`
  * [#661](https://github.com/universal-ember/ember-primitives/pull/661) Upgrade random deps / internal infra ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 2
- Copilot [Bot] ([@copilot-swe-agent](https://github.com/apps/copilot-swe-agent))
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-01-14)

* ember-primitives 0.53.0 (minor)
* @universal-ember/docs-support 0.9.2 (patch)
* which-heading-do-i-need 0.2.5 (patch)

#### :rocket: Enhancement
* `ember-primitives`
  * [#646](https://github.com/universal-ember/ember-primitives/pull/646) Switch needs configurable thumb ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :memo: Documentation
* Other
  * [#643](https://github.com/universal-ember/ember-primitives/pull/643) Add release-versions ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#644](https://github.com/universal-ember/ember-primitives/pull/644) Update popover styles ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* `ember-primitives`, `@universal-ember/docs-support`, `which-heading-do-i-need`
  * [#641](https://github.com/universal-ember/ember-primitives/pull/641) Upgrade Kolay, the docs system our docs use ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :house: Internal
* `ember-primitives`, `@universal-ember/docs-support`, `which-heading-do-i-need`
  * [#641](https://github.com/universal-ember/ember-primitives/pull/641) Upgrade Kolay, the docs system our docs use ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-01-12)

* ember-primitives 0.52.0 (minor)
* @universal-ember/docs-support 0.9.1 (patch)

#### :rocket: Enhancement
* `ember-primitives`
  * [#637](https://github.com/universal-ember/ember-primitives/pull/637) Create standalone Separator component with @as argument for dynamic element tags ([@Copilot](https://github.com/apps/copilot-swe-agent))

#### Committers: 1
- Copilot [Bot] ([@copilot-swe-agent](https://github.com/apps/copilot-swe-agent))

## Release (2026-01-10)

* ember-primitives 0.51.0 (minor)
* @universal-ember/docs-support 0.9.0 (minor)
* which-heading-do-i-need 0.2.4 (patch)

#### :rocket: Enhancement
* `ember-primitives`
  * [#630](https://github.com/universal-ember/ember-primitives/pull/630) Add Drawer component ([@Copilot](https://github.com/apps/copilot-swe-agent))
* `ember-primitives`, `@universal-ember/docs-support`
  * [#633](https://github.com/universal-ember/ember-primitives/pull/633) Add Breadcrumb component ([@Copilot](https://github.com/apps/copilot-swe-agent))

#### :memo: Documentation
* [#628](https://github.com/universal-ember/ember-primitives/pull/628) Document offcanvas sidebar using ember-mobile-menu ([@Copilot](https://github.com/apps/copilot-swe-agent))

#### :house: Internal
* Other
  * [#639](https://github.com/universal-ember/ember-primitives/pull/639) Update release-plan ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#635](https://github.com/universal-ember/ember-primitives/pull/635) Add Copilot instructions for ember-primitives repository ([@Copilot](https://github.com/apps/copilot-swe-agent))
* `ember-primitives`, `@universal-ember/docs-support`, `which-heading-do-i-need`
  * [#631](https://github.com/universal-ember/ember-primitives/pull/631) Add dev command ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#618](https://github.com/universal-ember/ember-primitives/pull/618) Bring in docs-support to ember-primitives' monorepo ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 2
- Copilot [Bot] ([@copilot-swe-agent](https://github.com/apps/copilot-swe-agent))
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-01-03)

* ember-primitives 0.50.1 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#616](https://github.com/universal-ember/ember-primitives/pull/616) Improve color-scheme sync when debugging in devtools ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2026-01-03)

* ember-primitives 0.50.0 (minor)
* which-heading-do-i-need 0.2.3 (patch)

#### :rocket: Enhancement
* `ember-primitives`
  * [#610](https://github.com/universal-ember/ember-primitives/pull/610) Half-ratings ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#611](https://github.com/universal-ember/ember-primitives/pull/611) Add CLI tool to eject code into a person's project ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :house: Internal
* Other
  * [#613](https://github.com/universal-ember/ember-primitives/pull/613) Upgrade ember-repl, ref: https://github.com/emberjs/ember.js/issues/21023 ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* `ember-primitives`, `which-heading-do-i-need`
  * [#612](https://github.com/universal-ember/ember-primitives/pull/612) Update intetrnal deps ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-12-31)

* ember-primitives 0.49.0 (minor)
* which-heading-do-i-need 0.2.2 (patch)

#### :rocket: Enhancement
* `ember-primitives`
  * [#607](https://github.com/universal-ember/ember-primitives/pull/607) add `<InViewport>` component and `viewport()` singleton for optimized rendering based on viewport visibility ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :house: Internal
* Other
  * [#608](https://github.com/universal-ember/ember-primitives/pull/608) Add recommended extensions for VS Code ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* `ember-primitives`, `which-heading-do-i-need`
  * [#602](https://github.com/universal-ember/ember-primitives/pull/602) Upgrade Kolay ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-12-19)

* ember-primitives 0.48.2 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#600](https://github.com/universal-ember/ember-primitives/pull/600) Move menu toggle to the items ([@barryofguilder](https://github.com/barryofguilder))

#### :memo: Documentation
* [#596](https://github.com/universal-ember/ember-primitives/pull/596) docs(contributor): contributors readme action update ([@github-actions[bot]](https://github.com/apps/github-actions))

#### Committers: 2
- Jason Barry ([@barryofguilder](https://github.com/barryofguilder))
- [@github-actions[bot]](https://github.com/apps/github-actions)

## Release (2025-12-10)

* ember-primitives 0.48.1 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#593](https://github.com/universal-ember/ember-primitives/pull/593) Update link helper to use `event.currentTarget` ([@barryofguilder](https://github.com/barryofguilder))

#### Committers: 1
- Jason Barry ([@barryofguilder](https://github.com/barryofguilder))

## Release (2025-12-08)

* ember-primitives 0.48.0 (minor)
* which-heading-do-i-need 0.2.1 (patch)

#### :rocket: Enhancement
* `ember-primitives`
  * [#590](https://github.com/universal-ember/ember-primitives/pull/590) Add the LinkItem to the Menu component ([@barryofguilder](https://github.com/barryofguilder))

#### :memo: Documentation
* `which-heading-do-i-need`
  * [#588](https://github.com/universal-ember/ember-primitives/pull/588) Add REPL to docs (first page) ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 2
- Jason Barry ([@barryofguilder](https://github.com/barryofguilder))
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-12-05)

* ember-primitives 0.47.1 (patch)
* which-heading-do-i-need 0.2.0 (minor)

#### :rocket: Enhancement
* `which-heading-do-i-need`
  * [#587](https://github.com/universal-ember/ember-primitives/pull/587) getSectionHeadingLevel: support a `startAt` option to better support fragment rendering customization ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :bug: Bug Fix
* `which-heading-do-i-need`
  * [#586](https://github.com/universal-ember/ember-primitives/pull/586) Heading / getSectionHeadingLevel: Support rendering into off screen fragements ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :memo: Documentation
* [#584](https://github.com/universal-ember/ember-primitives/pull/584) Add Vue example for which-heading-do-i-need ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-12-04)

* ember-primitives 0.47.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`
  * [#582](https://github.com/universal-ember/ember-primitives/pull/582) Improved service: support dynamic loading, await import services, explicit service RFC, better TS support -- eliminates the need to have a large number of services loaded when the app boots ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :memo: Documentation
* [#578](https://github.com/universal-ember/ember-primitives/pull/578) Add svelte docs for heading level ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-12-01)

* ember-primitives 0.46.0 (minor)
* which-heading-do-i-need 0.1.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`, `which-heading-do-i-need`
  * [#573](https://github.com/universal-ember/ember-primitives/pull/573) Extract the heading utility to its own package ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :memo: Documentation
* `ember-primitives`
  * [#570](https://github.com/universal-ember/ember-primitives/pull/570) Docs updates (document testing utilities) ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-11-24)

* ember-primitives 0.45.1 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#568](https://github.com/universal-ember/ember-primitives/pull/568) Heading: allow automatic heading selection when headings are nested in other elements ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-11-23)

* ember-primitives 0.45.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`
  * [#564](https://github.com/universal-ember/ember-primitives/pull/564) Heading: add more elements to auto-leveling detection, supporting usage in qunit testing, and in general just be more robust ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#565](https://github.com/universal-ember/ember-primitives/pull/565) Make `<Shadowed>` sync (no more modifier, no more reactive need) | Also add test utilities for working with shadow roots ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :bug: Bug Fix
* `ember-primitives`
  * [#567](https://github.com/universal-ember/ember-primitives/pull/567) Bundle per-component entrypoints / hides the little helper files that some of the more complex components have  ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#566](https://github.com/universal-ember/ember-primitives/pull/566) Eliminate accidentally importable nested index files ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-11-21)

* ember-primitives 0.44.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`
  * [#560](https://github.com/universal-ember/ember-primitives/pull/560) Automatic Heading ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-11-21)

* ember-primitives 0.43.1 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#561](https://github.com/universal-ember/ember-primitives/pull/561) Default to dom-context's provider using an element, allow customization of the element tag, and add an option to disable it. ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :house: Internal
* [#559](https://github.com/universal-ember/ember-primitives/pull/559) Test against TS 5.9 ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* [#557](https://github.com/universal-ember/ember-primitives/pull/557) Add ember 6.8 to try matrix ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-11-20)

* ember-primitives 0.43.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`
  * [#555](https://github.com/universal-ember/ember-primitives/pull/555) Implement dom context without extra elements ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-11-19)

* ember-primitives 0.42.1 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#553](https://github.com/universal-ember/ember-primitives/pull/553) Fix color scheme preference bug ([@evoactivity](https://github.com/evoactivity))

#### Committers: 1
- Liam Potter ([@evoactivity](https://github.com/evoactivity))

## Release (2025-11-16)

* ember-primitives 0.42.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`
  * [#552](https://github.com/universal-ember/ember-primitives/pull/552) New util: `resizeObserver()` -- Extract and export the resize observer from `onResize`) ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-11-06)

* ember-primitives 0.41.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`
  * [#542](https://github.com/universal-ember/ember-primitives/pull/542) New Component: Tabs ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :memo: Documentation
* [#535](https://github.com/universal-ember/ember-primitives/pull/535) docs(contributor): contributors readme action update ([@github-actions[bot]](https://github.com/apps/github-actions))

#### :house: Internal
* Other
  * [#545](https://github.com/universal-ember/ember-primitives/pull/545) Upgrade pnpm ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* `ember-primitives`
  * [#544](https://github.com/universal-ember/ember-primitives/pull/544) Glint v2 everywhere ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#543](https://github.com/universal-ember/ember-primitives/pull/543) Aggressive dep updates ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#541](https://github.com/universal-ember/ember-primitives/pull/541) Upgrade addon-dev to v8 ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#540](https://github.com/universal-ember/ember-primitives/pull/540) Update glint packages for the library ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 2
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)
- [@github-actions[bot]](https://github.com/apps/github-actions)

## Release (2025-08-24)

* ember-primitives 0.40.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`
  * [#525](https://github.com/universal-ember/ember-primitives/pull/525) Implement DOMContext (`<Provide>` & `<Consume>`) ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-08-24)

* ember-primitives 0.39.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`
  * [#520](https://github.com/universal-ember/ember-primitives/pull/520) Support all portal behaviors ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :memo: Documentation
* [#524](https://github.com/universal-ember/ember-primitives/pull/524) More Portal docs ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-08-20)

* ember-primitives 0.38.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`
  * [#521](https://github.com/universal-ember/ember-primitives/pull/521) createStore ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-08-15)

* ember-primitives 0.37.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`
  * [#514](https://github.com/universal-ember/ember-primitives/pull/514) Improvements to portals (pattern for ember-wormhole migration, elemnt support, @append support) ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :memo: Documentation
* [#506](https://github.com/universal-ember/ember-primitives/pull/506) Remove globalThis hack ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :house: Internal
* `ember-primitives`
  * [#515](https://github.com/universal-ember/ember-primitives/pull/515) Update lints ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-07-20)

* ember-primitives 0.36.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`
  * [#504](https://github.com/universal-ember/ember-primitives/pull/504) the `load()` function returns a component that can dynamically load a component (for bundle splitting) ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-07-11)

* ember-primitives 0.35.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`
  * [#502](https://github.com/universal-ember/ember-primitives/pull/502) New utility component: In-head ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-06-30)

* ember-primitives 0.34.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`
  * [#496](https://github.com/universal-ember/ember-primitives/pull/496) Update QP utility for generating an href with an updated queryParam ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-06-29)

* ember-primitives 0.33.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`
  * [#494](https://github.com/universal-ember/ember-primitives/pull/494) Add query-param utils ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :memo: Documentation
* [#488](https://github.com/universal-ember/ember-primitives/pull/488) Add doc to use external trigger with Modal ([@pulien](https://github.com/pulien))
* [#479](https://github.com/universal-ember/ember-primitives/pull/479) Update docs-support again ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* [#477](https://github.com/universal-ember/ember-primitives/pull/477) Docs support upgrade ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :house: Internal
* Other
  * [#495](https://github.com/universal-ember/ember-primitives/pull/495) Widen test support ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* `ember-primitives`
  * [#487](https://github.com/universal-ember/ember-primitives/pull/487) Mass upgrades ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 2
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)
- [@pulien](https://github.com/pulien)

## Release (2025-05-09)

* ember-primitives 0.32.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`
  * [#475](https://github.com/universal-ember/ember-primitives/pull/475) New util: {{onResize}} modifier ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-05-07)

* ember-primitives 0.31.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`
  * [#474](https://github.com/universal-ember/ember-primitives/pull/474) Update dependencies ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#472](https://github.com/universal-ember/ember-primitives/pull/472) Add new helper: bodyClass ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-05-07)

* ember-primitives 0.30.1 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#471](https://github.com/universal-ember/ember-primitives/pull/471) Remove unneeded peers ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-04-05)

ember-primitives 0.30.0 (minor)

#### :rocket: Enhancement
* `docs-app`, `ember-primitives`, `test-app`
  * [#444](https://github.com/universal-ember/ember-primitives/pull/444) Rating ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* Other
  * [#455](https://github.com/universal-ember/ember-primitives/pull/455) [Breaking]: Require babel-plugin-ember-template-compilation 2.4.0+ ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :house: Internal
* `@nullvoxpopuli/dev`, `docs-app`, `ember-primitives`, `test-app`
  * [#454](https://github.com/universal-ember/ember-primitives/pull/454) Upgrade more deps ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* `docs-app`, `ember-primitives`, `test-app`
  * [#453](https://github.com/universal-ember/ember-primitives/pull/453) Upgrade some deps ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-03-20)

ember-primitives 0.29.0 (minor)

#### :rocket: Enhancement
* `docs-app`, `ember-primitives`
  * [#445](https://github.com/universal-ember/ember-primitives/pull/445) Use visually-hidden as an attribute on any element ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* `docs-app`, `ember-primitives`, `test-app`
  * [#443](https://github.com/universal-ember/ember-primitives/pull/443) VisuallyHidden ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :bug: Bug Fix
* `ember-primitives`
  * [#448](https://github.com/universal-ember/ember-primitives/pull/448) Add CSS exports ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :house: Internal
* `docs-app`, `ember-primitives`, `test-app`
  * [#441](https://github.com/universal-ember/ember-primitives/pull/441) Upgrade deps ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-03-09)

ember-primitives 0.28.1 (patch)

#### :bug: Bug Fix
* `docs-app`, `ember-primitives`, `test-app`
  * [#438](https://github.com/universal-ember/ember-primitives/pull/438) Add focusOnClose modifier for the modal button ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2025-03-09)

ember-primitives 0.28.0 (minor)

#### :rocket: Enhancement
* `docs-app`, `ember-primitives`, `test-app`
  * [#436](https://github.com/universal-ember/ember-primitives/pull/436) Create `<Key>`, `<KeyCombo>` ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :bug: Bug Fix
* `@nullvoxpopuli/dev`, `docs-app`, `ember-primitives`, `test-app`
  * [#437](https://github.com/universal-ember/ember-primitives/pull/437) Upgrade lint dependencies, widen ember-source peer ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :house: Internal
* `@nullvoxpopuli/dev`, `docs-app`, `ember-primitives`, `test-app`
  * [#437](https://github.com/universal-ember/ember-primitives/pull/437) Upgrade lint dependencies, widen ember-source peer ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2024-12-15)

ember-primitives 0.27.2 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#420](https://github.com/universal-ember/ember-primitives/pull/420) Widen @glint/template range to include unstable ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2024-11-22)

ember-primitives 0.27.1 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#415](https://github.com/universal-ember/ember-primitives/pull/415) Remove included app styles ([@evoactivity](https://github.com/evoactivity))

#### :memo: Documentation
* `docs-app`
  * [#411](https://github.com/universal-ember/ember-primitives/pull/411) Make tabster loading parallel ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#410](https://github.com/universal-ember/ember-primitives/pull/410) Try to make font loading faster ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#412](https://github.com/universal-ember/ember-primitives/pull/412) Use published version of docs-support ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* `@nullvoxpopuli/dev`, `docs-app`, `ember-primitives`, `test-app`
  * [#401](https://github.com/universal-ember/ember-primitives/pull/401) Use components from docs-support ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 2
- Liam Potter ([@evoactivity](https://github.com/evoactivity))
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2024-11-13)

ember-primitives 0.27.0 (minor)

#### :rocket: Enhancement
* `docs-app`, `ember-primitives`, `test-app`
  * [#407](https://github.com/universal-ember/ember-primitives/pull/407) [Breaking] Make tabster not required. new import for setting up tabster, and it's async. ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2024-11-12)

ember-primitives 0.26.2 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#406](https://github.com/universal-ember/ember-primitives/pull/406) Fix peerDependency range for ember-source. Was accidentally bumped to >= 5.12, should be >= 4.12 ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#397](https://github.com/universal-ember/ember-primitives/pull/397) Fix zoetrope exports ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :memo: Documentation
* `docs-app`
  * [#399](https://github.com/universal-ember/ember-primitives/pull/399) Load types file for zoetrope api reference ([@evoactivity](https://github.com/evoactivity))

#### :house: Internal
* `ember-primitives`
  * [#398](https://github.com/universal-ember/ember-primitives/pull/398) Prepare Release ([@github-actions[bot]](https://github.com/apps/github-actions))

#### Committers: 3
- Liam Potter ([@evoactivity](https://github.com/evoactivity))
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)
- [@github-actions[bot]](https://github.com/apps/github-actions)

## Release (2024-11-04)

ember-primitives 0.26.1 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#397](https://github.com/universal-ember/ember-primitives/pull/397) Fix zoetrope exports ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :memo: Documentation
* `docs-app`
  * [#399](https://github.com/universal-ember/ember-primitives/pull/399) Load types file for zoetrope api reference ([@evoactivity](https://github.com/evoactivity))

#### Committers: 2
- Liam Potter ([@evoactivity](https://github.com/evoactivity))
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2024-11-04)

ember-primitives 0.26.0 (minor)

#### :rocket: Enhancement
* `docs-app`, `ember-primitives`, `test-app`
  * [#394](https://github.com/universal-ember/ember-primitives/pull/394) Zoetrope component ([@evoactivity](https://github.com/evoactivity))

#### :memo: Documentation
* `docs-app`
  * [#388](https://github.com/universal-ember/ember-primitives/pull/388) Update index.gts ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 2
- Liam Potter ([@evoactivity](https://github.com/evoactivity))
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2024-10-16)

ember-primitives 0.25.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`, `test-app`
  * [#385](https://github.com/universal-ember/ember-primitives/pull/385) add preventDefault arg to menu trigger ([@miguelcobain](https://github.com/miguelcobain))

#### Committers: 1
- Miguel Andrade ([@miguelcobain](https://github.com/miguelcobain))

## Release (2024-10-16)

ember-primitives 0.24.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`, `test-app`
  * [#383](https://github.com/universal-ember/ember-primitives/pull/383) add stopPropagation arg to menu trigger ([@miguelcobain](https://github.com/miguelcobain))
* `docs-app`, `ember-primitives`, `test-app`
  * [#380](https://github.com/universal-ember/ember-primitives/pull/380) [Breaking] Document and solidify the public API of FloatingUI ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* `ember-primitives`
  * [#372](https://github.com/universal-ember/ember-primitives/pull/372) Upgrade tabster ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :house: Internal
* `@nullvoxpopuli/dev`, `docs-app`, `ember-primitives`, `test-app`
  * [#384](https://github.com/universal-ember/ember-primitives/pull/384) Upgrade more devdeps ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#382](https://github.com/universal-ember/ember-primitives/pull/382) Upgrade dev deps ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 2
- Miguel Andrade ([@miguelcobain](https://github.com/miguelcobain))
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2024-10-03)

ember-primitives 0.23.1 (patch)

#### :house: Internal
* Other
  * [#370](https://github.com/universal-ember/ember-primitives/pull/370) Update release-plan ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* `docs-app`, `ember-primitives`, `test-app`
  * [#364](https://github.com/universal-ember/ember-primitives/pull/364) Upgrade test-helpers to v4 ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* `docs-app`
  * [#357](https://github.com/universal-ember/ember-primitives/pull/357) Page Updates ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2024-08-15)

ember-primitives 0.23.0 (minor)

#### :rocket: Enhancement
* `docs-app`, `ember-primitives`, `test-app`
  * [#355](https://github.com/universal-ember/ember-primitives/pull/355) Update should-handle-link, documentation ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :memo: Documentation
* `docs-app`, `ember-primitives`, `test-app`
  * [#355](https://github.com/universal-ember/ember-primitives/pull/355) Update should-handle-link, documentation ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2024-08-15)

ember-primitives 0.22.0 (minor)

#### :rocket: Enhancement
* `docs-app`, `ember-primitives`
  * [#354](https://github.com/universal-ember/ember-primitives/pull/354) Add hero layout ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2024-08-12)

ember-primitives 0.21.1 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#352](https://github.com/universal-ember/ember-primitives/pull/352) Add layout export (for StickyFooter) -- this was missing, but mentioned in the docs ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2024-06-28)

ember-primitives 0.21.0 (minor)

#### :rocket: Enhancement
* `docs-app`, `ember-primitives`, `test-app`
  * [#336](https://github.com/universal-ember/ember-primitives/pull/336) Support hash-only transitions in proper-links ([@mmun](https://github.com/mmun))
  * [#325](https://github.com/universal-ember/ember-primitives/pull/325) Upgrade form-data-utils ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :memo: Documentation
* `docs-app`
  * [#331](https://github.com/universal-ember/ember-primitives/pull/331) fix broken links in proper-links.md ([@johanrd](https://github.com/johanrd))

#### :house: Internal
* Other
  * [#335](https://github.com/universal-ember/ember-primitives/pull/335) Re-roll lock, pin macros ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* `docs-app`, `test-app`
  * [#334](https://github.com/universal-ember/ember-primitives/pull/334) Get app watching working ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 3
- Martin Muñoz ([@mmun](https://github.com/mmun))
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)
- [@johanrd](https://github.com/johanrd)

## Release (2024-06-06)

ember-primitives 0.20.0 (minor)

#### :rocket: Enhancement
* `docs-app`, `ember-primitives`
  * [#321](https://github.com/universal-ember/ember-primitives/pull/321) Consume form-data-utils ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2024-05-24)

ember-primitives 0.19.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`, `test-app`
  * [#316](https://github.com/universal-ember/ember-primitives/pull/316) [Breaking]: Remove app-re-exports so that auto-import (classic) apps don't pull in the whole library ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2024-05-24)

ember-primitives 0.18.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`
  * [#317](https://github.com/universal-ember/ember-primitives/pull/317) Export Link Compute Functions ([@rtablada](https://github.com/rtablada))

#### Committers: 1
- Ryan Tablada ([@rtablada](https://github.com/rtablada))

## Release (2024-05-18)

ember-primitives 0.17.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`, `test-app`
  * [#312](https://github.com/universal-ember/ember-primitives/pull/312) Add Support for @activeOnSubPaths to Link component ([@rtablada](https://github.com/rtablada))
* `docs-app`, `ember-primitives`, `test-app`
  * [#313](https://github.com/universal-ember/ember-primitives/pull/313) New `<form>` utility: `dataFromEvent` ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :memo: Documentation
* `docs-app`, `ember-primitives`
  * [#314](https://github.com/universal-ember/ember-primitives/pull/314) Better docs for form util ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* `docs-app`
  * [#307](https://github.com/universal-ember/ember-primitives/pull/307) Dynamic Shiki Color Scheme ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#304](https://github.com/universal-ember/ember-primitives/pull/304) Fix scrolling and fix shadows in light mode  ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#300](https://github.com/universal-ember/ember-primitives/pull/300) Update docs app design ([@miguelcobain](https://github.com/miguelcobain))
* `@nullvoxpopuli/dev`, `docs-app`
  * [#303](https://github.com/universal-ember/ember-primitives/pull/303) Better nav (ember-mobile-menu, etc) ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* `@nullvoxpopuli/dev`, `docs-app`, `ember-primitives`, `test-app`
  * [#257](https://github.com/universal-ember/ember-primitives/pull/257) Start using Kolay ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :house: Internal
* `ember-primitives`
  * [#298](https://github.com/universal-ember/ember-primitives/pull/298) add simple link helper ([@miguelcobain](https://github.com/miguelcobain))

#### Committers: 3
- Miguel Andrade ([@miguelcobain](https://github.com/miguelcobain))
- Ryan Tablada ([@rtablada](https://github.com/rtablada))
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2024-04-19)

ember-primitives 0.16.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`
  * [#294](https://github.com/universal-ember/ember-primitives/pull/294) export menu signatures ([@miguelcobain](https://github.com/miguelcobain))
* `docs-app`, `ember-primitives`, `test-app`
  * [#293](https://github.com/universal-ember/ember-primitives/pull/293) use trigger modifier ([@miguelcobain](https://github.com/miguelcobain))

#### :house: Internal
* `docs-app`, `ember-primitives`, `test-app`
  * [#292](https://github.com/universal-ember/ember-primitives/pull/292) remove babel-plugin-ember-template-compilation overrides ([@miguelcobain](https://github.com/miguelcobain))

#### Committers: 1
- Miguel Andrade ([@miguelcobain](https://github.com/miguelcobain))

## Release (2024-04-18)

ember-primitives 0.15.0 (minor)

#### :rocket: Enhancement
* `docs-app`, `ember-primitives`, `test-app`
  * [#286](https://github.com/universal-ember/ember-primitives/pull/286) Implement Menu ([@miguelcobain](https://github.com/miguelcobain))
  * [#289](https://github.com/universal-ember/ember-primitives/pull/289) Injest all of ember-velcro as a new optional import: `ember-primitives/floating-ui` ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :bug: Bug Fix
* `test-app`
  * [#291](https://github.com/universal-ember/ember-primitives/pull/291) fix floating-ui tests ([@miguelcobain](https://github.com/miguelcobain))
* `ember-primitives`, `test-app`
  * [#290](https://github.com/universal-ember/ember-primitives/pull/290) fix velcro types ([@miguelcobain](https://github.com/miguelcobain))

#### Committers: 2
- Miguel Andrade ([@miguelcobain](https://github.com/miguelcobain))
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2024-03-19)

ember-primitives 0.14.0 (minor)

#### :rocket: Enhancement
* `docs-app`, `ember-primitives`, `test-app`
  * [#279](https://github.com/universal-ember/ember-primitives/pull/279) [ToggleGroup]: Support `@type=multi`, allowing multiple toggles to be active at once. ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2024-03-18)

ember-primitives 0.13.0 (minor)

#### :rocket: Enhancement
* `docs-app`, `ember-primitives`, `test-app`
  * [#258](https://github.com/universal-ember/ember-primitives/pull/258) [ToggleGroup]: New component ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2024-03-14)

ember-primitives 0.12.0 (minor)

#### :rocket: Enhancement
* `docs-app`, `ember-primitives`
  * [#271](https://github.com/universal-ember/ember-primitives/pull/271) Add `<Scroller />` ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2024-03-11)

ember-primitives 0.11.4 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#270](https://github.com/universal-ember/ember-primitives/pull/270) Fix shadowroot styles, include all <link> tags available on document when includeStyles is true ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2024-02-09)

ember-primitives 0.11.3 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#255](https://github.com/universal-ember/ember-primitives/pull/255) [OTP] makes backspace stay in current input unless it's empty ([@evoactivity](https://github.com/evoactivity))

#### Committers: 1
- Liam Potter ([@evoactivity](https://github.com/evoactivity))

## Release (2024-02-05)

ember-primitives 0.11.2 (patch)

#### :bug: Bug Fix
* `ember-primitives`, `test-app`
  * [#252](https://github.com/universal-ember/ember-primitives/pull/252) [Shadowed]: Add support for ember-source 5.6 ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2024-02-04)

ember-primitives 0.11.1 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#248](https://github.com/universal-ember/ember-primitives/pull/248) [OTP] Trigger an input event for backspace ([@evoactivity](https://github.com/evoactivity))

#### :memo: Documentation
* `docs-app`
  * [#244](https://github.com/universal-ember/ember-primitives/pull/244) [Docs]: Explain how body-lock works with <Modal> ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :house: Internal
* `ember-primitives`, `test-app`
  * [#246](https://github.com/universal-ember/ember-primitives/pull/246) Unify with the v2 addon blueprint, using extensions in the imports and stuch ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 2
- Liam Potter ([@evoactivity](https://github.com/evoactivity))
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2024-02-03)

ember-primitives 0.11.0 (minor)

#### :rocket: Enhancement
* `ember-primitives`
  * [#241](https://github.com/universal-ember/ember-primitives/pull/241) [OTP]: Disable autocomplete on the input fields ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* `ember-primitives`, `test-app`
  * [#239](https://github.com/universal-ember/ember-primitives/pull/239) [OTP]: add better correction behavior when using both mouse and keyboard ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :bug: Bug Fix
* `ember-primitives`, `test-app`
  * [#243](https://github.com/universal-ember/ember-primitives/pull/243) [OTP]: Fix issue with backspace repeating faster than the otp input logic could keep up with (by keeping up with it) ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#240](https://github.com/universal-ember/ember-primitives/pull/240) [OTP]: Resolve pasting and focus state issues ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#239](https://github.com/universal-ember/ember-primitives/pull/239) [OTP]: add better correction behavior when using both mouse and keyboard ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :house: Internal
* `test-app`
  * [#242](https://github.com/universal-ember/ember-primitives/pull/242) [Avatar] Fix flaky test ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* `docs-app`
  * [#237](https://github.com/universal-ember/ember-primitives/pull/237) Upgrade repl ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2024-02-02)

ember-primitives 0.10.4 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#235](https://github.com/universal-ember/ember-primitives/pull/235) fix prepack command so types are shipped ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## Release (2024-02-02)

ember-primitives 0.10.3 (patch)

#### :house: Internal
* `@nullvoxpopuli/dev`, `docs-api`, `docs-app`, `ember-primitives`, `test-app`
  * [#234](https://github.com/universal-ember/ember-primitives/pull/234) Upgrade build dependencies ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
  * [#233](https://github.com/universal-ember/ember-primitives/pull/233) Upgrade types-related dependencies ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* `@nullvoxpopuli/dev`, `docs-app`, `ember-primitives`, `test-app`
  * [#231](https://github.com/universal-ember/ember-primitives/pull/231) Upgrade lint deps ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)
## Release (2024-01-19)

ember-primitives 0.10.2 (patch)

#### :bug: Bug Fix
* `ember-primitives`
  * [#202](https://github.com/universal-ember/ember-primitives/pull/202) Fix issue where the progress component had an internal glint ignore ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### :house: Internal
* `docs-app`, `ember-primitives`, `test-app`
  * [#209](https://github.com/universal-ember/ember-primitives/pull/209)  Eslint plugin ember alpha v12 testing ([@NullVoxPopuli](https://github.com/NullVoxPopuli))
* `docs-app`
  * [#203](https://github.com/universal-ember/ember-primitives/pull/203) Use released version of ember-headless-form ([@NullVoxPopuli](https://github.com/NullVoxPopuli))

#### Committers: 1
- [@NullVoxPopuli](https://github.com/NullVoxPopuli)

## 0.10.1

### Patch Changes

- 40981d8: it turns out that colorScheme's onUpdate wasn't possible to have as a don't-worry-about-cleanup thing because the GarbageCollector over-eagerly cleaned up the function, and the callback wouldn't get executed. So now, onUpdate is removed, and the colorScheme object has on.update and off.update.

## 0.10.0

### Minor Changes

- 3515f4d: Improvements to `ember-primitives/color-scheme`

  - fix a bug with `setColorScheme`
  - new method, `onUpdate`, which can be used to synchronize external systems,
    like graphics or charting systems that need to sync with the broader site theme.

## 0.9.0

### Minor Changes

- 155f0bc: New component: Accordion -- see docs for more information

### Patch Changes

- c8baa6e: Extract common utils to another library which will be reactive utility focused
- 3cfc238: Switch to reactive-primitives to reactiveweb (same library)

## 0.8.1

### Patch Changes

- 535b4be: Declare css imports as side-effects

## 0.8.0

### Minor Changes

- 4352415: Add new component, `<StickyFooter>`. see documentation for details.

## 0.7.0

### Minor Changes

- 73c231d: New component: Avatar -- see docs for details

## 0.6.0

### Minor Changes

- 4ba80e6: Two new components: `<OTP>` and `<OTPInput>`

  To use:

  ```gjs
  import { OTP } from 'ember-primitives';
  import { cell } from 'ember-resources';

  const submittedCode = cell();
  const handleSubmit = ({ code }) => submittedCode.current = code;

  <template>
    <pre>submitted: {{submittedCode}}</pre>

    <OTP @onSubmit={{handleSubmit}} as |x|>
      <x.Input class="fields" />
      <br>
      <x.Submit>Submit</x.Submit>
      <x.Reset>Reset</x.Reset>
    </OTP>
  </template>
  ```

  the reset button is optional.

  For more information, see the docs for

  - [OTP](https://ember-primitives.pages.dev/3-components/one-time-password)
  - [OTPInput](https://ember-primitives.pages.dev/3-components/one-time-password-input)

### Patch Changes

- 9f4fc3e: Declare @glint/template as an optional peer dependency

## 0.5.0

### Minor Changes

- 996898d: Add a new component: `<Form>`!

  This is a very light form, in that it only wraps the `<form>` element, and binds to the input and change events to the form, thus allowing you to not need to wire up event listeners to any inputs.

## 0.4.0

### Minor Changes

- b7cccdc: For `<Popover>`, provide an escape hatch on `<Content>` so that folks can opt out of portaling, if their CSS or middleware is misbehaving. This should be a last resort, however, as portalling can help solve layering and z-index issues across the whole application -- see https://ember-primitives.pages.dev/5-floaty-bits/portal for a demo.
- b7cccdc: For portals, set style to display:contents; so that when rendered, they do not take up space or shift anything visually

## 0.3.0

### Minor Changes

- c043045: Add new component, <ProgressBar />. see docs for details

## 0.2.0

### Minor Changes

- ef7306f: Link now exposes an `isActive` property on the yielded data, as well as provides a data-active attribute on the generated `<a>` element
- 2c7696d: Add a loosemode template-registry for Glint users not yet using gjs/gts

## 0.1.0

### Minor Changes

- 5921fb4: Drop support for Ember 4.8. It could still be supported through @embroider/macros, but I don't have the energy for that right now. If someone wanted to submit a PR, that'd be ligit -- however, the gap between 4.8 and 4.12 is very small, and folks should just use latest 4.x if they can"

### Patch Changes

- 7267ccb: @properLinks
  - needs to support both QueryParams and the hash
  - supports custom rootURL
  - internally: adding tests for all of this as well

## 0.0.9

### Patch Changes

- 59c02c3: Fix peers so that this library is compatible with all the next majors

## 0.0.8

### Patch Changes

- 79b0e5f: Fix issue where <Link> did not fallback to browser-behavior like @properLinks does

## 0.0.7

### Patch Changes

- fec2dc4: Add dialog component

## 0.0.6

### Patch Changes

- 644c6ba: Add iframe utilities for checking if the current frame is in an iframe or not. Also added documentation, and fixed the docs-renderer for rendering the comment block next to functions

## 0.0.5

### Patch Changes

- d72fb6e: Update proper-links to be compat with TS 5.1

## 0.0.4

### Patch Changes

- 78406fc: Add Popover, PortalTargets, and Portal

## 0.0.3

### Patch Changes

- 5f505a7: Add Toggle component, see: https://ember-primitives.pages.dev/3-components/toggle

## 0.0.2

### Patch Changes

- 1430a90: Remove extraneous span from ExternalLink

## 0.0.1

### Patch Changes

- 23bfdb6: initial pre-alpha
