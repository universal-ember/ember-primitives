// I reject this lint

import EmberRouter from '@ember/routing/router';

import config from 'docs-app/config/environment';
import { properLinks } from 'ember-primitives/proper-links';
import { scrollRestoration } from 'ember-primitives/scroll-restoration';
import { addRoutes } from 'kolay';

import { scrollElement } from '@universal-ember/docs-support';

@properLinks({
  ignore: ['/tests'],
})
/**
 * kolay pages load after the transition,
 * so PageLayout renders restoreScroll once the content is on the page.
 */
@scrollRestoration({ manual: true, element: scrollElement })
export default class Router extends EmberRouter {
  location = config.locationType;
  rootURL = config.rootURL;
}

Router.map(function () {
  addRoutes(this);
});
