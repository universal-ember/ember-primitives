export default scenarios();

function scenarios() {
  return {
    scenarios: [
      compat(polyfillElement(emberSource("~5.8.0"))),
      compat(polyfillElement(emberSource("~5.12.0"))),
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
  return extend(scenario, {
    env: { POLYFILL_ELEMENT: true },
    devDependencies: {
      // The first version with the Babel plugin
      "ember-element-helper": "^1.1.0",
    },
  });
}

/**
 * Before 6.1, ember-source is not a v2 addon, so it needs a compat build.
 */
function compat(scenario) {
  return extend(scenario, {
    env: { ENABLE_COMPAT_BUILD: true },
    devDependencies: {
      "@embroider/compat": "^4.1.0",
      "ember-auto-import": "^2.10.0",
      "ember-cli": "^5.12.0",
    },
    files: {
      "ember-cli-build.js": `const EmberApp = require("ember-cli/lib/broccoli/ember-app");
const { compatBuild } = require("@embroider/compat");

module.exports = async function (defaults) {
  const { buildOnce } = await import("@embroider/vite");

  return compatBuild(new EmberApp(defaults), buildOnce);
};
`,
    },
  });
}

function extend(scenario, { env, devDependencies, files }) {
  return {
    ...scenario,
    env: { ...scenario.env, ...env },
    files: { ...scenario.files, ...files },
    npm: {
      devDependencies: { ...scenario.npm.devDependencies, ...devDependencies },
    },
  };
}
