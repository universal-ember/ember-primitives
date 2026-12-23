export default scenarios();

function scenarios() {
  return {
    scenarios: [
      polyfillElement(emberSource("~6.4.0")),
      polyfillElement(emberSource("~6.8.0")),
      emberSource("latest"),
      emberSource("beta"),
      emberSource("alpha"),
    ],
  };
}

function emberSource(version) {
  return {
    name: `ember-${version}`,
    npm: {
      devDependencies: {
        "ember-source": `npm:ember-source@${version}`,
      },
    },
  };
}

/**
 * The `element` keyword is built in from ember-source 7.1.
 */
function polyfillElement(scenario) {
  return {
    ...scenario,
    env: { POLYFILL_ELEMENT: true },
    npm: {
      devDependencies: {
        ...scenario.npm.devDependencies,
        // The first version with the template transform
        "ember-element-helper": "^1.1.0",
      },
    },
  };
}
